; $9800 holds the arena, $9c00 the pause, upgrade and result cards.
; Both maps are prepared in WRAM. Two 576-byte GDMA transfers fit in one
; double-speed blank for a scene swap. No LCD-off flashes during play.
present:
IF DEF(COLLECTION)
    ldh a,[hCardKind]
    and a
    jr z,.game
    ld a,[mode]
    cp PAUSED
    jr z,.controls
    cp PLAY
    jr nz,.prepare
    xor a
    ldh [hCardKind],a
    ; Resume retains the floor and any live cues. Other returns reload
    ; all eight ramps with the arena, including the Nova meter.
    ld a,[swapScene]
    cp 3
    ld hl,novaRamp
    call z,courtArt
    jr .game
.prepare:
    ; The signed page replaces .card, including its retry preparation.
    xor a
    ld [dockPose],a
    call drawDock
.controls:
    ; The signed page uses BG 7 for gold keys with cream labels.
    ld hl,ActionColors
    ld a,$80+LILAC*8
    ldh [rBGPI],a
    REPT 8
        ld a,[hl+]
        ldh [rBGPD],a
    ENDR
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
    ld a,[barTint]
    and a
    call nz,tintBars
    call drawDock
    call restoreCues
    ; A heart is the only drop which changes the floor's attribute.
    ; Undo old hazard marks first. New marks cache the updated cell.
    ld a,[heartInk]
    bit 7,a
    call nz,paintHeart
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

paintHeart:
    and $7f
    ld b,a
    ld hl,heartCell
    ld a,[hl+]
    ld l,[hl]
    ld h,a
    ld a,1
    ldh [rVBK],a
    ld [hl],b
    xor a
    ldh [rVBK],a
    ld [heartInk],a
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
IF DEF(COLLECTION)
novaRamp:
    ; All nine stages use the same last ramp.
    ld hl,BgRamps+LILAC*8
    ld a,$80+LILAC*8
    ldh [rBGPI],a
    REPT 8
        ld a,[hl+]
        ldh [rBGPD],a
    ENDR
    ret
ENDC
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

; Set colors at the bell, alongside the existing full map upload.
; The boss uses a gold bar, regular waves use gold wave numbers,
; a cream action and ice progress. A crown matches the target.
goalColors:
    ld hl,.live
    ld a,[objective]
    cp DUEL
    jr nz,.copy
    ld hl,.boss
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.copy
    ld a,SPLIT
    ld [floorColors+19],a
    ; The eighth letter needs the spare cell between hearts and bar.
    ld de,floorColors+3
    ld bc,16
    jp copy
.copy:
    ld de,floorColors+4
    ld bc,16
    call copy
    ld a,[objective]
    cp HUNT
    ret nz
    ld a,GOLD
    ld [floorColors+15],a
    ret
.live:
    ds 5,GOLD
    ds 8,SPLIT
    ds 3,MINT
.boss:
    ds 9,GOLD
    ds 7,SPLIT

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
    xor a
    ld [hl+],a ; keep the gap before the wave or boss bar
    ld a,[restTicks]
    and a
    jp nz,marquee
    ld a,[boss]
    and a
    jp nz,.boss
    ld a,[bossDown]
    and a
    jr z,.running
    xor a
    jp .boss
.running:
    ; The wave, verb and remaining amount never move during play.
    ld a,[bout]
    add '0'
    ld [hl+],a
    ld [hl],'/'
    inc hl
    ld a,[boutCount]
    add '0'
    ld [hl+],a
    xor a
    ld [hl+],a
    ld [hl],a
    ld a,[objective]
    ld hl,.survive
    and a
    jr z,.word
    ld hl,.defeat
    cp DEFEAT
    jr z,.word
    ld hl,.hunt
.word:
    ld de,floorMap+9
    ld bc,11
    call copy
    ld a,[objective]
    and a
    ld a,[remaining]
    jr nz,.number
    ld a,[seconds]
.number:
    ld hl,floorMap+17
    call .two
    ld hl,floorMap+17
    ld a,[hl]
    cp '0'
    jr nz,.readyGoal
    ld [hl],0
.readyGoal:
    jp .powers
.survive: db "SURVIVE  0S"
.defeat:  db "DEFEAT   0 "
.hunt:    db "HUNT  ",61,"  0 "
    ASSERT @ - .survive == 3*11
.boss:
    ld b,a
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.badge
    dec hl
.badge:
    ld a,b
    ld [hl],37
    and a
    jr z,.bar
    call boltGuard
    jr nz,.shield
    ld a,[bossState]
    cp 3
    jr z,.weak
    call vulnerable
    jr nz,.bar
.shield:
    ld [hl],34
    jr .bar
.weak:
    call vulnerable
    jr nz,.multiply
    ; Front side during a Keeper recovery. Point to the opening until
    ; Donut reaches it. The gold star stays behind the shield.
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
    cp CHAMPIONSHIP
    jr nz,.bar
    inc [hl]
.bar:
    inc hl
    ld a,[wave]
    cp FINAL
    jr z,.hunter
    cp CHAMPIONSHIP
    jr z,.champion
    cp DOZER
    ld a,b
    jr nz,.wide
    add a
    jr .wide
.hunter:
    push hl
    ld hl,.shell
    jr .scale
.champion:
    ; Round up so even a single surviving point shows a sliver.
    push hl
    ld hl,.health
.scale:
    ld c,b
    ld b,0
    add hl,bc
    ld a,[hl]
    pop hl
.wide:
    ld b,8
    call gauge
    ; The health bar and name stay fixed as the shield and star change.
    ld a,[boss]
    and a
    jr z,.score
    call bossName
    jr .powers
.score:
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.award
    xor a
    ld [floorMap+12],a
.award:
    HUD_SCORE score,floorMap+13,'0',0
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
    ld a,[favor]
    cp QUICK_DASH
    jr z,.short
    ld a,64
    sub b
    srl a
    jr .meterA
.short:
    ld a,48
    sub b
    ld e,a
    ld d,0
    push hl
    ld hl,.quick
    add hl,de
    ld a,[hl]
    pop hl
.meterA:
    ld b,4
    call gauge
.powerB:
    xor a
    ld [hl+],a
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
    ; Fit the combo beside the Surge indicator in every wave.
    ld a,[surge]
    and a
    jr z,.chip
    ld a,[noLoot]
    and a
    ld a,246
    jr z,.chip
    ld a,106
.chip:
    ld c,a
    ld a,[chainTime]
    and a
    jr nz,.linked
    ld a,c
.center:
    ld [hl],0
    inc hl
    ld [hl+],a
    ld [hl],0
    inc hl
    jr .meter
.linked:
    ld a,[chainSize]
    cp 10
    jr nc,.double
    ld [hl],38
    inc hl
    add '0'
    ld [hl+],a
    jr .bolt
.double:
    call .two
.bolt:
    ld [hl],c
    inc hl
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

.two:
    ld e,a
    ld d,0
    push hl
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    pop hl
    jp printPair
.quick:
    FOR elapsed,48
        db elapsed*32/48
    ENDR
.health:
    FOR hp, CHAMPION_HP+1
        db (hp*64+CHAMPION_HP-1)/CHAMPION_HP
    ENDR

.shell:
    FOR hp, HUNTER_HP+1
        db (hp*64+HUNTER_HP-1)/HUNTER_HP
    ENDR

bossName:
    ld hl,.dozer
    ld a,[wave]
    cp DOZER
    jr z,.show
    ld hl,.keeper
    cp KEEPER
    jr z,.show
    ld hl,.hunter
    cp CHAMPIONSHIP
    jr nz,.show
    ld hl,.champ
    ld a,[hl+]
    ld [floorMap+12],a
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
.hunter: db "  VRAH "
.champ:  db "CHAMPION"
    ASSERT @ - .dozer == 3*7+8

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

IF !DEF(COLLECTION)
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
ENDC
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

IF DEF(COLLECTION)
makeCard:
    ld a,[mode]
    cp DEAD
    jp z,LossCard
    cp WON
    jr z,.cleared
    cp NEXT
    jr nz,.other
.cleared:
    ld a,[heart]
    ld b,a
    ld a,[bossPrize]
    ld c,a
    ld hl,score
    jp CourtClear
.other:
    cp PAUSED
    jr z,.pause
    ld a,[cursor]
    jp CourtEditor
.pause:
    ld a,[bossPrize]
    ld hl,score
    jp CourtPause
ELSE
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
    cp CHOOSE
    jp z,.choose
    cp PAUSED
    jp z,.pause
    cp NEXT
    jr z,.between
    cp DEAD
    jr nz,.finishRun
    ld hl,.lose
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+2*32+9],a
    cp '1'
    jr z,.resultsOnly
    ld hl,.kept
    jr .stats
.finishRun:
    ld hl,.win
.stats:
    call writeCard
.resultsOnly:
    ld hl,.results
    call writeCard
    ld hl,cardMap+6*32+11
    ld de,score
    call printScore
    ld hl,cardMap+8*32+11
    ld de,best
    call printScore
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
    jr .finish
.pause:
    ld a,[bossPrize]
    and a
    call nz,pausedPrize
    ld hl,.pauseTitle
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+4*32+12],a
    ld hl,.buttons
    jr .compose
.ready:
    ld hl,.help
.compose:
    call writeCard
.finish:
    ld a,1
    ld [swapScene],a
    ret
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
.trim:
    ROW 0,0,LILAC,"____________________"
    ROW 0,17,LILAC,"____________________"
    GLYPH 1,0,GOLD,42
    GLYPH 18,0,GOLD,42
    GLYPH 1,17,GOLD,42
    GLYPH 18,17,GOLD,42
    dw 0
.help:
    ROW 1,1,GOLD,"ROYAL COURT CHAOS"
    ROW 5,3,MINT,"9 STAGES"
    GLYPH 1,6,MINT,22
    ROW 3,6,MINT,"MOVE"
    ROW 9,6,SPLIT,"AUTO CAST"
    GLYPH 1,8,GOLD,96
    ROW 3,8,SPLIT,"DASH"
    GLYPH 11,8,GOLD,97
    ROW 13,8,LILAC,"NOVA"
    ROW 4,11,SPLIT,"START PAUSE"
    GLYPH 4,16,GOLD,96
    ROW 6,16,GOLD,"GREEN ROOM"
    dw 0
.choices:
    ROW 2,1,GOLD,"STAGE 1 CLEAR!"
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
    ROW 4,6,LILAC,"5 PER SEC     "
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
    ROW 4,6,SPLIT,"4 TO 5 PER SEC"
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
    ROW 4,16,GOLD,"MURDER DOZER"
    dw 0
.night:
    GLYPH 2,16,GOLD,96
    ROW 4,16,GOLD,"NIGHT SHIFT"
    dw 0
.break:
    GLYPH 4,16,GOLD,96
    ROW 6,16,GOLD,"PEN BREAK"
    dw 0
.win:
    ROW 3,2,GOLD,"ARENA CHAMPION!"
    ROW 1,4,MINT,"ALL STAGES CLEARED"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"NEW RUN"
    dw 0
.lose:
    ROW 3,2,ROSE,"STAGE 1 LOST"
    GLYPH 3,14,GOLD,96
    ROW 5,14,GOLD,"RETRY STAGE"
    ROW 3,16,SPLIT,"SELECT TO EXIT"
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
.upNext:
    ROW 2,2,GOLD,"STAGE 1 CLEAR!"
    ROW 4,6,LILAC,"NEXT STAGE 1"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"CONTINUE"
    dw 0
.pauseTitle:
    ROW 7,2,GOLD,"PAUSE"
    ROW 6,4,LILAC,"STAGE 1"
    GLYPH 6,16,GOLD,96
    ROW 8,16,GOLD,"RESUME"
    dw 0
.buttons:
    GLYPH 2,9,GOLD,96
    ROW 4,9,SPLIT,"DASH"
    GLYPH 11,9,GOLD,97
    ROW 13,9,LILAC,"NOVA"
    ROW 5,11,SPLIT,"AUTO CAST"
    dw 0

; The current boss bonus is frozen during pause.
pausedPrize:
    ld hl,.rules
    call writeCard
    ld hl,cardMap+5*32+11
    jp prizeDigits

.rules:
    ROW 5,5,GOLD,"BOSS +0000"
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
ENDC
