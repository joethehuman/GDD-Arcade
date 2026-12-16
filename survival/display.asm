; $9800 holds the arena, $9c00 the instruction, upgrade and result cards.
; Both maps are prepared in WRAM. Two 576-byte GDMA transfers fit in one
; double-speed blank for a scene swap. No LCD-off flashes during play.
present:
IF DEF(COLLECTION)
    ldh a,[hCardKind]
    and a
    jr z,.game
    ld a,[mode]
    cp PAUSED
    jp z,SendScorecard
    cp PLAY
    jr nz,.prepare
    xor a
    ldh [hCardKind],a
    jr .game
.prepare:
    ; The signed page replaces .card, including its retry preparation.
    xor a
    ld [dockPose],a
    call drawDock
    jp SendScorecard
.game:
ENDC
    ld a,[swapScene]
    and a
    jr z,.normal
    ld b,a
    xor a
    ld [swapScene],a
    ld a,b
    cp 1
    jr z,.card
    cp 3
    jr z,.resume
    ld b,HIGH(floorMap)
    ld c,$18
    call mapDMA
    ld a,1
    ldh [rVBK],a
    ld b,HIGH(floorColors)
    call mapDMA
    xor a
    ldh [rVBK],a
    call bgRamps
.resume:
    call transfer
    call heroColors
    ld a,$93
    ldh [rLCDC],a
    ret
.card:
    ld b,HIGH(cardMap)
    ld c,$1c
    call mapDMA
    ld a,1
    ldh [rVBK],a
    ld b,HIGH(cardColors)
    call mapDMA
    xor a
    ldh [rVBK],a
    ; A fresh dock always begins on the left. Rearm its ten dynamic tiles
    ; during a clear or loss card, never alongside gameplay palette loads.
    ld a,[mode]
    cp PAUSED
    jr z,.showCard
    xor a
    ld [dockPose],a
    call drawDock
.showCard:
    ld a,$99
    ldh [rLCDC],a
    ret
.normal:
    ld a,[mode]
    cp VICTORY
    jr z,.play
    cp PLAY
    ret nz
.play:
    call transfer
    call heroColors
    call drawDock
    call restoreCues
    ld hl,floorMap
    ld de,$9800
    call .bar
    ld hl,floorMap+17*32
    ld de,$9800+17*32
    call .bar
    ld a,[tileCount]
    and a
    jp z,showCues
    ld c,a
    ld hl,edits
.edits:
    ld a,[hl+]
    ld d,a
    ld a,[hl+]
    ld e,a
    ld a,[hl+]
    ld [de],a
    dec c
    jr nz,.edits
    xor a
    ld [tileCount],a
    jp showCues
.bar:
    REPT 20
        ld a,[hl+]
        ld [de],a
        inc de
    ENDR
    ret

mapDMA:
    ld a,b
    ldh [$ff51],a
    xor a
    ldh [$ff52],a
    ld a,c
    ldh [$ff53],a
    xor a
    ldh [$ff54],a
    ld a,MAPLEN/16-1
    ldh [$ff55],a
    ret

heroColors:
    ld a,[heroRamp]
    ld e,a
    ld d,0
    ld hl,HeroRamps
    add hl,de
    ld a,$80
    ldh [rOBPI],a
    REPT 16
        ld a,[hl+]
        ldh [rOBPD],a
    ENDR
    ; On a map swap the full palette has just been sent. Leave the
    ; remaining VBlank to the scene switch. Ordinary ticks have room
    ; for two 15-bit colors, even with a door transfer and cue edits.
    ldh a,[rLY]
    cp 148
    ret nc
    cp 144
    ret c
    ld a,[wave]
    swap a
    ld l,a
    ld h,0
    ld a,[blastStep]
    and a
    jr z,.reward
    cp 6
    ld a,8
    jr c,.light
    ld a,12
    jr .light
.reward:
    ld a,[bossState]
    cp 3
    jr z,.gold
    ld a,[surge]
    and a
    jr z,.light
.gold:
    ld a,4
.light:
    add l
    ld l,a
    ld de,FloorLights
    add hl,de
    FOR ink, 2
        ld a,$80 + 4 + ink*16
        ldh [rBGPI],a
        REPT 2
            ld a,[hl+]
            ldh [rBGPD],a
        ENDR
    ENDR
    ret

setRamps:
    ld hl,initRamps
    jp courtArt
bgRamps:
    ld hl,arenaRamps
    jp courtArt

PUSHS
SECTION "Court palettes", ROMX, BANK[SURVIVAL_ART]
initRamps:
    ld hl,ObjRamps
    ld a,$80
    ldh [rOBPI],a
IF DEF(COLLECTION)
    ; OAM is hidden. Wait out mode 3 for each byte of the initial
    ; object ramps. Interrupts stay off throughout the handoff.
    ld b,64
.ink:
    ldh a,[$ff41]
    and 2
    jr nz,.ink
    ld a,[hl+]
    ldh [rOBPD],a
    dec b
    jr nz,.ink
    ret
ELSE
    REPT 64
        ld a,[hl+]
        ldh [rOBPD],a
    ENDR
ENDC
arenaRamps:
    ld a,[wave]
    ld l,a
    ld h,0
    REPT 6
        add hl,hl
    ENDR
    ld de,BgRamps
    add hl,de
    ld a,$80
    ldh [rBGPI],a
    REPT 64
        ld a,[hl+]
        ldh [rBGPD],a
    ENDR
    ret

POPS

; Queue the tile at pixel BC. A = zero restores the original board tile.
; There can be at most two edits per kill and one per picked up cell.
tileEdit:
    ld [stamp],a
    ld a,c
    and $f8
    ld l,a
    ld h,0
    add hl,hl
    add hl,hl
    ld a,b
    srl a
    srl a
    srl a
    add l
    ld l,a
    ld a,h
    add HIGH(floorMap)
    ld h,a
    ld a,[stamp]
    and a
    jr nz,.store
    ld a,[hl]
    ld [stamp],a
.store:
    ld a,h
    sub HIGH(floorMap)-$98
    ld d,a
    ld e,l
    ld hl,tileCount
    ld a,[hl]
    inc [hl]
    ld b,a
    add a
    add b
    ld l,a
    ld h,HIGH(edits)
    ld [hl],d
    inc l
    ld [hl],e
    inc l
    ld a,[stamp]
    ld [hl],a
    ret
ASSERT MOBS*2+DROPS+2 <= 64 ; one scripted drop can also replace an old tile

makeFloor:
    ; Preset maps and attributes have exactly the same stride in every wave.
    ld hl,boards
    ld de,MAPLEN*2
    ld a,[wave]
    and a
    jr z,.copy
.step:
    add hl,de
    dec a
    jr nz,.step
.copy:
    ld de,floorMap
    BANK_COPY boards, MAPLEN
    ld de,floorColors
    BANK_COPY boards, MAPLEN
    ret

; Animate six shutters and two vents without overwriting XP. Changed frames
; cost ten 16-byte blocks, with no additional OAM.
drawDock:
    ld a,[wave]
    cp DOCK
    ret nz
    ld hl,dockLast
    ld a,[dockPose]
    cp [hl]
    ret z
    ld [hl],a
    ld hl,sendDock
    jp courtArt
PUSHS
SECTION "Court hatch upload", ROMX, BANK[SURVIVAL_ART]
sendDock:
    ld a,[dockPose]
    ld hl,DockFrames
    ld de,160
    and a
    jr z,.send
.seek:
    add hl,de
    dec a
    jr nz,.seek
.send:
    ld a,h
    ldh [$ff51],a
    ld a,l
    ldh [$ff52],a
    ld a,$08
    ldh [$ff53],a
    xor a
    ldh [$ff54],a
    ld a,9
    ldh [$ff55],a
    ret
POPS

hud:
    ld hl,floorMap
    ld a,[heart]
    ld b,a
    ld c,HEARTS
.hp:
    ld a,b
    and a
    ld a,27
    jr z,.empty
    dec b
    dec a
.empty:
    ld [hl+],a
    dec c
    jr nz,.hp
    ld a,[boss]
    and a
    jr nz,.boss
    ld a,[bossDown]
    and a
    jr z,.running
    xor a
    jr .boss
.running:
    xor a
    ld [hl+],a
    ld a,'W'
    ld [hl+],a
    ld a,[wave]
    add '1'
    ld [hl+],a
    xor a
    ld [hl+],a
    call bossRound
    ld a,25
    jr nz,.clock
    ld a,37
.clock:
    ld [hl+],a
    ld a,[seconds]
    ld e,a
    ld d,0
    push hl
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    pop hl
    call printPair
    xor a
    ld [hl+],a
    ld [hl+],a
    jr .score
.boss:
    ld b,a
    ld [hl],37
    and a
    jr z,.bar
    call boltGuard
    jr z,.weak
    ld [hl],34
    jr .bar
.weak:
    ld a,[bossState]
    cp 3
    jr nz,.bar
    call vulnerable
    jr nz,.multiply
    ; Front side during a Keeper recovery. Point to the opening until
    ; Donut reaches it. The target marker itself stays on the shield.
    ld a,[guardFace]
    add 39
    cp 42
    jr nz,.arrow
    ld a,44
.arrow:
    ld [hl],a
    jr .bar
.multiply:
    ld [hl],246
    ld a,[wave]
    cp FINAL
    jr nz,.bar
    inc [hl]
.bar:
    inc hl
    ld a,[wave]
    cp FINAL
    jr z,.champion
    cp DOZER
    ld a,b
    jr nz,.wide
    add a
    jr .wide
.champion:
    ; Round up so even a single surviving point shows a sliver.
    push hl
    ld hl,.health
    ld c,b
    ld b,0
    add hl,bc
    ld a,[hl]
    pop hl
.wide:
    ld b,8
    call gauge
    ; Ordinary points freeze at the bell. Spend those seven cells on
    ; the current cue. Keep the score visible on the pause/results cards.
    ld a,[boss]
    and a
    jr z,.score
    call duelCue
    jr .powers
.score:
    ld hl,floorMap+13
    ld de,score
    call printScore
.powers:
    ld hl,floorMap+17*32
    ld a,[dashWait]
    ld b,a
    and a
    jr nz,.reload
    ; The word is the ready signal. The outlined button and growing
    ; bar replace it on the very first frame of the ability.
    ld a,[dashBuffer]
    and a
    ld a,96
    jr z,.ready
    ; Buffer at zero cooldown means we faced a solid wall. Show a
    ; momentary return arrow while a change of direction can rescue it.
    ld a,35
.ready:
    ld [hl+],a
    ld [hl],'D'
    inc hl
    ld [hl],'A'
    inc hl
    ld [hl],'S'
    inc hl
    ld [hl],'H'
    inc hl
    jr .powerB
.reload:
    ld a,109
    ld [hl+],a
    ld a,64
    sub b
    srl a
    ld b,4
    call gauge
.powerB:
    ld a,[novaWait]
    ld e,a
    and a
    jr z,.nova
    ld a,110
    ld [hl+],a
    ld d,0
    push hl
    ld hl,NovaGauge
    add hl,de
    ld a,[hl]
    pop hl
    ld b,4
    call gauge
    jr .chain
.nova:
    ld a,97
    ld [hl+],a
    ld [hl],'N'
    inc hl
    ld [hl],'O'
    inc hl
    ld [hl],'V'
    inc hl
    ld [hl],'A'
    inc hl
.chain:
    ; Keep the last six cells for the next refill, even mid-chain.
    ; Adjacent buttons leave room for the link count and a live 2x.
    ld a,[chainTime]
    and a
    jr z,.plain
    ld [hl],38
    inc hl
    ld a,[chainSize]
    cp 10
    jr nc,.double
    add '0'
    ld [hl+],a
    ld a,[surge]
    and a
    jr nz,.boost
    ld [hl+],a
    ld [hl+],a
    jr .meter
.double:
    ; Two digits use the compact 2x badge shared with the boss gauge.
    ld e,a
    ld d,0
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    ld hl,floorMap+17*32+11
    call printPair
    ld a,[surge]
    and a
    jr z,.unit
    ld a,[bossPrize]
    and a
    ld a,'>'
    jr nz,.unit
    ld a,246
    jr .unit
.plain:
    ld a,[surge]
    and a
    jr nz,.surge
    ld [hl+],a
    ld [hl+],a
    ld [hl],'B'
    inc hl
    ld a,39
    jr .unit
.surge:
    ld a,[bossPrize]
    and a
    jr nz,.fast
    ld [hl],246
    inc hl
    ld [hl],'P'
    inc hl
    ld [hl],'T'
    inc hl
    ld a,'S'
    jr .unit
.fast:
    ld [hl],105
    inc hl
    ld [hl],'>'
    inc hl
.boost:
    ; In a duel the six gems still accelerate casting and refill B,
    ; but the score multiplier stops. Reserve 2x/3x for actual damage.
    ld a,[bossPrize]
    and a
    jr z,.doubleScore
    ld [hl],'>'
    inc hl
    ld a,'>'
    jr .unit
.doubleScore:
    ld [hl],'X'
    inc hl
    ld a,'2'
.unit:
    ld [hl+],a
.meter:
    ld a,[xp]
    ld b,a
    ld c,6
.xp:
    ld a,b
    and a
    ld a,102
    jr z,.missing
    dec b
    ld a,111
.missing:
    ld [hl+],a
    dec c
    jr nz,.xp
    ret

.health:
    FOR hp, CHAMPION_HP+1
        db (hp*64+CHAMPION_HP-1)/CHAMPION_HP
    ENDR

; A whole approach introduces the boss. The cue then stays put through
; the charge, including the second lock. Show the Keeper's multiplier
; only on the side that actually pays it. Seven bytes per label.
duelCue:
    ld a,[bossState]
    cp 3
    jr z,.star
    and a
    jr z,.arrival
    ld hl,.dodge
    ld a,[wave]
    cp FINAL
    jr nz,.show
    ld hl,.first
    ld a,[doubleCharge]
    and a
    jr z,.show
    ld hl,.second
    jr .show
.star:
    call vulnerable
    ld hl,.behind
    jr z,.show
    ld hl,.double
    ld a,[wave]
    cp FINAL
    jr nz,.show
    ld hl,.triple
    jr .show
.arrival:
    ld hl,.dozer
    ld a,[wave]
    cp DOZER
    jr z,.show
    ld hl,.keeper
    cp KEEPER
    jr z,.show
    ld hl,.champ
.show:
    ld de,floorMap+13
    REPT 7
        ld a,[hl+]
        ld [de],a
        inc de
    ENDR
    ret
.dozer:  db " DOZER "
.keeper: db " KEEPER"
.champ:  db " CHAMP!"
.dodge:  db " DODGE "
.first:  db " RUSH 1"
.second: db " RUSH 2"
.behind: db " BEHIND"
.double: db " HIT X2"
.triple: db " HIT X3"
ASSERT @ - .dozer == 9*7

; Fill B eight-pixel cells, A pixels lit.
gauge:
.loop:
    cp 8
    jr c,.partial
    ld [hl],120
    inc hl
    sub 8
    jr .next
.partial:
    add 112
    ld [hl+],a
    xor a
.next:
    dec b
    jr nz,.loop
    ret

printScore:
    inc de
    inc de
    ld a,[de]
    call printPair
    dec de
    ld a,[de]
    call printPair
    dec de
    ld a,[de]
    call printPair
    ld [hl],'0'
    ret
printPair:
    ld b,a
    swap a
    and 15
    add '0'
    ld [hl+],a
    ld a,b
    and 15
    add '0'
    ld [hl+],a
    ret

; Card scripts encode a row's starting address, color ramp and glyph string.
MACRO ROW
    ASSERT (\1)+STRLEN(\4) <= 20
    dw cardMap+(\2)*32+\1
    db \3,\4,0
ENDM
MACRO GLYPH
    dw cardMap+(\2)*32+\1
    db \3,\4,0
ENDM

makeCard:
IF DEF(COLLECTION)
    ; Shared result layouts. Pending powers still use the rank picker.
    ld a,[mode]
    cp DEAD
    jr nz,.checkClear
    ld hl,score
    jp CourtLoss
.checkClear:
    cp WON
    jr z,.cleared
    cp NEXT
    jr z,.cleared
    cp CHOOSE
    jr nz,.composeCard
    ld a,[sEdit]
    and a
    jr z,.cleared
    call CourtPending
    jr .pick
.cleared:
    ld a,[heart]
    ld b,a
    ld a,[bossPrize]
    ld c,a
    ld a,[mode]
    cp CHOOSE
    ld d,0
    jr nz,.render
    inc d
.render:
    ld hl,score
    call CourtClear
    ld a,[mode]
    cp CHOOSE
    ret nz
.pick:
    ld hl,upgrades
    ld a,[cursor]
    jp CourtPick
.composeCard:
ENDC
    ld hl,cardMap
    ld bc,MAPLEN
    call clear
    ld hl,cardColors
    ld bc,MAPLEN
    ld a,SPLIT
.base:
    ld [hl+],a
    dec bc
    ld a,b
    or c
    ld a,SPLIT
    jr nz,.base
    ld hl,.trim
    call writeCard
    ld a,[mode]
    cp READY
    jp z,.ready
IF DEF(COLLECTION)
    cp POWERS
    jp z,buildCard
    cp WON
    jp z,waveCard
    cp CHOOSE
    jp z,waveCard
    cp NEXT
    jp z,waveCard
ELSE
    cp CHOOSE
    jp z,.choose
ENDC
    cp PAUSED
    jp z,.pause
IF !DEF(COLLECTION)
    cp NEXT
    jr z,.between
ENDC
    cp DEAD
    jr nz,.finishRun
    ld hl,.lose
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+2*32+9],a
    cp '1'
    ld hl,.try
    jr z,.stats
    ld hl,.kept
    jr .stats
.finishRun:
    ld hl,.win
.stats:
    call writeCard
    ld hl,.results
    call writeCard
IF DEF(COLLECTION)
    CARD_SCORE score,cardMap+6*32+11,'0',' '
    CARD_SCORE best,cardMap+8*32+11,'0',' '
ELSE
    ld hl,cardMap+6*32+11
    ld de,score
    call printScore
    ld hl,cardMap+8*32+11
    ld de,best
    call printScore
ENDC
    ld hl,cardMap+12*32+16
    ld a,[bestChain]
    ld e,a
    ld d,0
    push hl
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    pop hl
    call printPair
    ld hl,cardMap+10*32+14
    ld a,[stars+1]
    call printPair
    ld a,[stars]
    call printPair
    jr .finish
IF !DEF(COLLECTION)
.between:
    ld hl,.upNext
    call writeCard
    ld hl,cardMap+4*32+6
    ld de,score
    call printScore
    ld a,[wave]
    add '1'
    ld [cardMap+2*32+8],a
    inc a
    ld [cardMap+6*32+15],a
    ld a,[wave]
    inc a
    jr .lesson
ENDC
.pause:
IF !DEF(COLLECTION)
    ld a,[bossPrize]
    and a
    call nz,pausedPrize
    ld hl,.pauseTitle
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+4*32+12],a
ENDC
    ld a,[wave]
.lesson:
    add a
    ld e,a
    ld d,0
    ld hl,.briefs
    add hl,de
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    jr .compose
.ready:
    ld hl,.help
.compose:
    call writeCard
.finish:
IF DEF(COLLECTION)
    ld a,[mode]
    cp PAUSED
    jr nz,.swap
    ld a,[bossPrize]
    ld de,cardMap+8*32
    ld hl,score
    jp CourtPause
.swap:
ENDC
    ld a,1
    ld [swapScene],a
    ret
IF !DEF(COLLECTION)
.choose:
    ld hl,.choices
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+32+8],a
    ld a,[wave]
    and a
    ld hl,.feed
    jr z,.objective
    cp 1
    ld hl,.dozer
    jr z,.objective
    cp DOCK
    ld hl,.night
    jr z,.objective
    ld hl,.break
.objective:
    call writeCard
.score:
    ld hl,cardMap+2*32+6
    ld de,score
    call printScore
    ld a,[cursor]
    ld b,a
    add a
    add b
    ld b,a
    ld hl,cardMap+5*32+1
    ld de,32
    ld a,b
    and a
    jr z,.pointer
.move:
    add hl,de
    dec b
    jr nz,.move
.pointer:
    ld [hl],62
    ld a,h
    add HIGH(cardColors)-HIGH(cardMap)
    ld h,a
    ld b,18
.glow:
    ld [hl],GOLD
    inc hl
    dec b
    jr nz,.glow
    ld a,[rapid]
    cp 2
    jr c,.fast
    ld hl,.maxFast
    call writeCard
    jr .mongo
.fast:
    and a
    ld hl,.faster
    call nz,writeCard
    ld a,[rapid]
    add '1'
    ld [cardMap+5*32+17],a
.mongo:
    ld a,[mongo]
    cp 2
    jr c,.bite
    ld hl,.maxMongo
    call writeCard
    jr .dash
.bite:
    and a
    ld hl,.twin
    call nz,writeCard
    ld a,[mongo]
    add '1'
    ld [cardMap+8*32+17],a
.dash:
    ld a,[impact]
    cp 2
    jr c,.blast
    ld hl,.maxDash
    call writeCard
    jp .finish
.blast:
    and a
    ld hl,.bigger
    call nz,writeCard
    ld a,[impact]
    add '1'
    ld [cardMap+11*32+17],a
    jp .finish
ENDC
.trim:
    ROW 0,0,LILAC,"____________________"
    ROW 0,17,LILAC,"____________________"
    GLYPH 1,0,GOLD,42
    GLYPH 18,0,GOLD,42
    GLYPH 1,17,GOLD,42
    GLYPH 18,17,GOLD,42
    dw 0
.help:
IF DEF(COLLECTION)
    ROW 1,1,GOLD,"ROYAL COURT CHAOS"
ELSE
    ROW 2,1,GOLD,"ARCADE SURVIVAL"
ENDC
    ROW 1,3,SPLIT,"SURVIVE 20 SECONDS"
    GLYPH 1,5,MINT,22
    ROW 3,5,MINT,"MOVE"
    ROW 9,5,SPLIT,"AUTO CAST"
    GLYPH 1,7,MINT,96
    ROW 3,7,MINT,"DASH"
    GLYPH 11,7,LILAC,97
    ROW 13,7,LILAC,"NOVA"
    ROW 2,8,SPLIT,"BOTH START READY"
    GLYPH 2,10,MINT,21
    ROW 4,10,MINT,"6 REFILL NOVA"
    ROW 1,11,GOLD,"SURGE 2X CASTS+PTS"
    ROW 4,14,LILAC,"START PAUSES"
    GLYPH 4,16,GOLD,96
IF DEF(COLLECTION)
    ROW 6,16,GOLD,"PLAY WAVE 1"
ELSE
    ROW 6,16,GOLD,"GREEN ROOM"
ENDC
    dw 0
IF !DEF(COLLECTION)
.choices:
    ROW 3,1,GOLD,"WAVE 1 CLEAR!"
    ROW 3,4,SPLIT,"PICK A POWER"
    GLYPH 3,5,LILAC,105
    ROW 5,5,MINT,"FAST CAST"
    ROW 4,6,SPLIT,"3 TO 4 PER SEC"
    GLYPH 3,8,ROSE,104
    ROW 5,8,MINT,"MONGO"
    ROW 4,9,SPLIT,"ORBIT AND BITE"
    GLYPH 3,11,GOLD,106
    ROW 5,11,MINT,"DASH BLAST"
    ROW 4,12,SPLIT,"BURST AFTER A"
    ROW 2,14,LILAC,"UP DOWN TO PICK"
    dw 0
.maxFast:
    ROW 15,5,LILAC,"MAX"
    ROW 4,6,LILAC,"6 PER SEC     "
    dw 0
.maxMongo:
    ROW 15,8,LILAC,"MAX"
    ROW 4,9,LILAC,"TWO RAPTORS   "
    dw 0
.maxDash:
    ROW 15,11,LILAC,"MAX"
    ROW 4,12,LILAC,"WIDE 2X BLAST "
    dw 0
.faster:
    ROW 4,6,SPLIT,"4 TO 6 PER SEC"
    dw 0
.twin:
    ROW 4,9,SPLIT,"CLOCKWORK TWIN"
    dw 0
.bigger:
    ROW 4,12,SPLIT,"WIDER 2X BLAST"
    dw 0
.feed:
    GLYPH 3,16,GOLD,96
    ROW 5,16,GOLD,"FEEDING TIME"
    dw 0
.dozer:
    GLYPH 2,16,GOLD,96
    ROW 4,16,GOLD,"BEAT THE DOZER"
    dw 0
.night:
    GLYPH 2,16,GOLD,96
    ROW 4,16,GOLD,"DODGE RUNNERS"
    dw 0
.break:
    GLYPH 4,16,GOLD,96
    ROW 6,16,GOLD,"PEN BREAK"
    dw 0
ENDC
.win:
    ROW 3,2,GOLD,"ARENA CHAMPION!"
    ROW 1,4,MINT,"ALL WAVES CLEARED"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"NEW RUN"
    dw 0
.lose:
    ROW 4,2,ROSE,"WAVE 1 LOST"
    GLYPH 3,14,GOLD,96
    ROW 5,14,GOLD,"RETRY WAVE"
IF DEF(COLLECTION)
    ROW 5,16,SPLIT,"START MAP"
ELSE
    ROW 3,16,SPLIT,"SELECT TO EXIT"
ENDC
    dw 0
.try:
    ROW 2,4,MINT,"NOVA STARTS READY"
    dw 0
.kept:
    ROW 4,4,MINT,"POWERS KEPT"
    dw 0
.results:
    ROW 3,6,SPLIT,"SCORE"
    ROW 3,8,GOLD,"BEST"
    ROW 3,10,MINT,"CRYSTALS"
    ROW 3,12,LILAC,"BEST CHAIN"
    dw 0
IF !DEF(COLLECTION)
.upNext:
    ROW 3,2,GOLD,"WAVE 1 CLEAR!"
    ROW 5,6,LILAC,"NEXT WAVE 1"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"CONTINUE"
    dw 0
ENDC
IF !DEF(COLLECTION)
.pauseTitle:
    ROW 7,2,GOLD,"PAUSE"
    ROW 7,4,LILAC,"WAVE 1"
    GLYPH 6,16,GOLD,96
    ROW 8,16,GOLD,"RESUME"
    dw 0
ENDC
.briefs:
    dw .hintGreen,.hintFeeding,.hintDozer,.hintDock,.hintNight,.hintKeeper,.hintPens,.hintLast,.hintChampion
.hintGreen:
    ROW 5,8,MINT,"GREEN ROOM"
    ROW 2,10,SPLIT,"A DASH    B NOVA"
    ROW 3,11,SPLIT,"6 REFILL NOVA"
IF DEF(COLLECTION)
    ROW 1,12,GOLD,"AND START A SURGE"
    ROW 1,14,LILAC,"2X CASTS AND PTS"
ELSE
    ROW 1,12,GOLD,"SURGE CASTS FASTER"
ENDC
    dw 0
.hintFeeding:
    ROW 4,8,MINT,"FEEDING TIME"
    ROW 1,10,SPLIT,"TURN TO FOOL WASPS"
    ROW 3,11,SPLIT,"BURST THE PACK"
    dw 0
.hintDozer:
    ROW 4,8,MINT,"MURDER DOZER"
    ROW 1,10,SPLIT,"SIDESTEP THE MARK"
    ROW 2,11,SPLIT,"HIT AFTER A CRASH"
    ROW 3,12,GOLD,"2X AT THE STAR"
    dw 0
.hintDock:
    ROW 4,8,MINT,"LOADING DOCK"
    ROW 2,10,SPLIT,"LIT HATCHES OPEN"
    ROW 1,11,SPLIT,"DASH FOR CRYSTALS"
    dw 0
.hintNight:
    ROW 4,8,MINT,"NIGHT SHIFT"
    ROW 1,10,SPLIT,"PALE RUNNERS DASH"
    ROW 1,11,SPLIT,"STEP OFF THE LINE"
    dw 0
.hintKeeper:
    ROW 5,8,MINT,"THE KEEPER"
    ROW 2,10,SPLIT,"SLIP PAST SHIELD"
    ROW 1,11,SPLIT,"FOLLOW THE ARROW"
    ROW 2,12,GOLD,"2X FROM THE REAR"
    dw 0
.hintPens:
    ROW 5,8,MINT,"PEN BREAK"
    ROW 1,10,SPLIT,"TUSKLINGS IN PAIRS"
    ROW 2,11,SPLIT,"WATCH THE FLANK"
    dw 0
.hintLast:
    ROW 5,8,MINT,"LAST CALL"
    ROW 1,10,SPLIT,"WATCH THE ARROWS"
    ROW 1,11,SPLIT,"RISK THE TRAIL FOR"
    ROW 3,12,GOLD,"A FRESH NOVA"
    dw 0
.hintChampion:
    ROW 4,8,MINT,"CHAMPIONSHIP"
    ROW 1,10,SPLIT,"DODGE BOTH RUSHES"
    ROW 1,11,SPLIT,"ARMOR BLOCKS BOLTS"
    ROW 3,12,GOLD,"3X AT THE STAR"
    dw 0

; Keep the amount in the same place relative to the boss explanation,
; and show exactly what was included in SCORE on the collection card.
pausedPrize:
    ld hl,.rules
    call writeCard
    ld a,[bossPrize]
    cp 2
    ld hl,.decay
    jr nz,.rate
    ld hl,.floor
.rate:
    call writeCard
    ld hl,cardMap+5*32+11
    jr prizeDigits
.decay:
    ROW 2,6,SPLIT,"STAR FADES -500"
    dw 0
.floor:
    ROW 3,6,SPLIT,"MINIMUM BONUS"
    dw 0
.rules:
    ROW 5,5,GOLD,"BOSS +0000"
    ROW 1,14,LILAC,"BOSS + HEARTS ONLY"
    dw 0

prizeDigits:
    ld a,[bossPrize]
    ld e,a
    add a
    add a
    add e
    ld e,a
    ld d,0
    push hl
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    pop hl
    jp printPair

writeCard:
    ld a,[hl+]
    ld e,a
    ld a,[hl+]
    ld d,a
    and a
    ret z
    ld a,[hl+]
    ld b,a
.char:
    ld a,[hl+]
    and a
    jr z,writeCard
    ld [de],a
    ld a,d
    add HIGH(cardColors)-HIGH(cardMap)
    ld d,a
    ld a,b
    ld [de],a
    ld a,d
    sub HIGH(cardColors)-HIGH(cardMap)
    ld d,a
    inc de
    jr .char
