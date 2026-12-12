; $9800 holds the arena, $9c00 the instruction, upgrade and result cards.
; Both maps are prepared in WRAM. Two 576-byte GDMA transfers fit in one
; double-speed blank for a scene swap. No LCD-off flashes during play.
present:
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
    ld a,$99
    ldh [rLCDC],a
    ret
.normal:
    ld a,[mode]
    cp PLAY
    ret nz
    call transfer
    call heroColors
    ld hl,floorMap
    ld de,$9800
    call .bar
    ld hl,floorMap+17*32
    ld de,$9800+17*32
    call .bar
    ld a,[tileCount]
    and a
    ret z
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
    ret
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
    ret

setRamps:
    ld hl,ObjRamps
    ld a,$80
    ldh [rOBPI],a
    REPT 64
        ld a,[hl+]
        ldh [rOBPD],a
    ENDR
bgRamps:
    ld a,[wave]
    rrca
    rrca
    ld e,a
    ld d,0
    ld hl,BgRamps
    add hl,de
    ld a,$80
    ldh [rBGPI],a
    REPT 64
        ld a,[hl+]
        ldh [rBGPD],a
    ENDR
    ret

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
ASSERT MOBS*2+DROPS <= 64

makeFloor:
    ld hl,boards
    ld de,MAPLEN
    ld a,[wave]
    and a
    jr z,.copy
    add hl,de
    dec a
    jr z,.copy
    add hl,de
.copy:
    ld de,floorMap
    ld bc,MAPLEN
    call copy
    ld hl,floorMap+32
    ld de,floorColors+32
    ld b,16
.row:
    ld c,32
.cell:
    ld a,[hl+]
    cp 8
    jr c,.plain
    cp 13
    jr nc,.plain
    cp 9
    ld a,1
    jr nz,.flip
    inc a
    jr .flip
.plain:
    xor a
.flip:
    push af
    ld a,c
    cp 23
    jr c,.end
    pop af
    jr .vertical
.end:
    pop af
.right:
    or 32
.vertical:
    push af
    ld a,b
    cp 9
    jr nc,.top
    pop af
    or 64
    jr .put
.top:
    pop af
.put:
    ld [de],a
    inc de
    dec c
    jr nz,.cell
    dec b
    jr nz,.row
    ld hl,.topRamps
    ld de,floorColors
    ld bc,20
    call copy
    ld hl,.bottomRamps
    ld de,floorColors+17*32
    ld bc,20
    jp copy
.topRamps:
    db 4,4,4,4,4, 5,5,5,5,5, 5,5,5,3,3, 3,3,3,3,3
.bottomRamps:
    db 6,6,6,6,6, 3,7,7,7,7, 7,3,5,5,5, 5,5,5,5,5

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
    xor a
    ld [hl+],a
    ld a,'W'
    ld [hl+],a
    ld a,[wave]
    add '1'
    ld [hl+],a
    xor a
    ld [hl+],a
    ld a,[wave]
    cp 2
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
    ld [hl],37
    inc hl
    add a
    ld b,8
    call gauge
.score:
    ld hl,floorMap+14
    ld de,score
    call printScore
    ld hl,floorMap+17*32
    ld [hl],96
    inc hl
    ld a,[dashWait]
    ld b,a
    ld a,64
    sub b
    srl a
    ld b,4
    call gauge
    inc hl
    ld [hl],97
    inc hl
    ld a,[novaWait]
    ld e,a
    ld d,0
    push hl
    ld hl,NovaGauge
    add hl,de
    ld a,[hl]
    pop hl
    ld b,4
    call gauge
    inc hl
    ld a,[chainTime]
    and a
    jr nz,.chain
    ld a,[proc]
    and a
    jr nz,.surge
    ld [hl],'X'
    inc hl
    ld a,[surge]
    and a
    ld a,'P'
    jr z,.unit
    ld a,'2'
.unit:
    ld [hl+],a
    ld a,[xp]
    ld b,a
    ld c,6
.xp:
    ld a,b
    and a
    ld a,102
    jr z,.missing
    dec b
    ld a,20
.missing:
    ld [hl+],a
    dec c
    jr nz,.xp
    ret
.chain:
    ld de,floorMap+17*32+12
    ld hl,.chainText
    ld bc,6
    call copy
    ld a,[chainSize]
    ld e,a
    ld d,0
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    ld hl,floorMap+17*32+18
    jp printPair
.chainText: db "CHAIN "
.surge:
    ld de,floorMap+17*32+12
    ld hl,.surgeText
    ld bc,8
    jp copy
.surgeText: db "SURGE X2"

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
    jr z,.ready
    cp CHOOSE
    jp z,.choose
    cp PAUSED
    jr z,.pause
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
    ld hl,cardMap+6*32+12
    ld de,score
    call printScore
    ld hl,cardMap+8*32+12
    ld de,best
    call printScore
    ld hl,cardMap+12*32+15
    ld a,[bestChain]
    ld e,a
    ld d,0
    push hl
    ld hl,Seconds
    add hl,de
    ld a,[hl]
    pop hl
    call printPair
    ld hl,cardMap+10*32+13
    ld a,[stars+1]
    call printPair
    ld a,[stars]
    call printPair
    jr .finish
.pause:
    ld hl,.paused
    ld a,[wave]
    cp 2
    jr nz,.compose
    ld hl,.bossTips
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
    add '2'
    ld [cardMap+16*32+14],a
    ld a,[wave]
    and a
    jr z,.score
    ld hl,.dozer
    call writeCard
.score:
    ld hl,cardMap+2*32+7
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
    add '1'
    ld [cardMap+5*32+17],a
    ld a,[mongo]
    add '1'
    ld [cardMap+8*32+17],a
    ld a,[impact]
    add '1'
    ld [cardMap+11*32+17],a
    jr .finish
.trim:
    ROW 0,0,LILAC,"____________________"
    ROW 0,17,LILAC,"____________________"
    GLYPH 1,0,GOLD,42
    GLYPH 18,0,GOLD,42
    GLYPH 1,17,GOLD,42
    GLYPH 18,17,GOLD,42
    dw 0
.help:
    ROW 2,2,GOLD,"ARCADE SURVIVAL"
    ROW 2,4,SPLIT,"SURVIVE 3 WAVES"
    GLYPH 1,6,MINT,22
    ROW 3,6,MINT,"MOVE"
    ROW 9,6,SPLIT,"AUTO CAST"
    GLYPH 1,8,MINT,96
    ROW 3,8,MINT,"DASH"
    GLYPH 11,8,LILAC,97
    ROW 13,8,LILAC,"NOVA"
    GLYPH 1,10,MINT,21
    ROW 3,10,SPLIT,"RUN OVER 6 XP"
    ROW 3,11,GOLD,"FOR A 2X SURGE"
    ROW 4,13,LILAC,"START PAUSES"
    GLYPH 6,15,GOLD,96
    ROW 8,15,GOLD,"PLAY"
    dw 0
.choices:
    ROW 3,1,GOLD,"WAVE 1 CLEAR!"
    ROW 3,4,SPLIT,"PICK A POWER"
    GLYPH 3,5,LILAC,105
    ROW 5,5,MINT,"FAST CAST"
    ROW 4,6,SPLIT,"SHORTER DELAY"
    GLYPH 3,8,ROSE,104
    ROW 5,8,MINT,"MONGO"
    ROW 4,9,SPLIT,"ORBIT AND BITE"
    GLYPH 3,11,GOLD,106
    ROW 5,11,MINT,"DASH BLAST"
    ROW 4,12,SPLIT,"BLAST ON STOP"
    ROW 2,14,LILAC,"UP DOWN TO PICK"
    GLYPH 6,16,GOLD,96
    ROW 9,16,GOLD,"WAVE 2"
    dw 0
.dozer:
    GLYPH 2,16,GOLD,96
    ROW 4,16,GOLD,"BEAT THE DOZER  "
    dw 0
.win:
    ROW 4,2,GOLD,"DOZER DOWN!"
    ROW 1,4,MINT,"ALL WAVES CLEARED"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"NEW RUN"
    dw 0
.lose:
    ROW 4,2,ROSE,"WAVE 1 LOST"
    GLYPH 3,14,GOLD,96
    ROW 5,14,GOLD,"RETRY WAVE"
    GLYPH 3,16,SPLIT,97
    ROW 5,16,SPLIT,"NEW RUN"
    dw 0
.try:
    ROW 3,4,MINT,"RUN FOR THE XP"
    dw 0
.kept:
    ROW 4,4,MINT,"POWERS KEPT"
    dw 0
.results:
    ROW 3,6,SPLIT,"SCORE"
    ROW 3,8,GOLD,"BEST"
    ROW 3,10,MINT,"XP TAKEN"
    ROW 3,12,LILAC,"BEST CHAIN"
    dw 0
.bossTips:
    ROW 7,2,GOLD,"PAUSE"
    ROW 2,5,MINT,"DODGE THE MARKS"
    ROW 2,7,LILAC,"AFTER A CRASH"
    ROW 2,8,LILAC,"DEAL 2X DAMAGE"
    ROW 2,10,SPLIT,"6 XP BOOSTS CAST"
    ROW 2,11,SPLIT,"AND FILLS NOVA"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"RESUME"
    dw 0
.paused:
    ROW 7,2,GOLD,"PAUSE"
    ROW 2,5,MINT,"DASH THROUGH FOES"
    ROW 3,7,LILAC,"NOVA HITS ALL"
    ROW 3,8,LILAC,"FOES IN RANGE"
    ROW 2,10,SPLIT,"6 XP BOOSTS CAST"
    ROW 2,11,SPLIT,"AND FILLS NOVA"
    GLYPH 5,14,GOLD,96
    ROW 7,14,GOLD,"RESUME"
    dw 0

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
