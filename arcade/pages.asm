; Menu-only shadow of the two BG planes. ArcadeReset clears it before launch.
DEF Plane EQU $c000
DEF Ink EQU $c300
MACRO LINE
    ld hl,Plane+32*(\1)+(\2)
    ld de,.str\@
    ld b,.end\@-.str\@
    ld c,\3
    call Put
    jr .after\@
.str\@: SHIFT 3
    db \#
.end\@:
.after\@:
ENDM

Put:
    ld a,[de]
    inc de
    call Cell
    dec b
    jr nz,Put
    ret
Cell:
    ld [hl],a
    REPT 3
        inc h
    ENDR
    ld [hl],c
    REPT 3
        dec h
    ENDR
    inc hl
    ret
ClearPage:
    ld hl,Plane
    ld bc,6*256
.clear:
    xor a
    ld [hl+],a
    dec bc
    ld a,b
    or c
    jr nz,.clear
    ret
ShowPage:
    ldh a,[rLCDC]
    bit 7,a
    call nz,WaitBlank
    ld hl,Plane
    ld de,$9800
    ld b,35
    call VideoCopy
    ld a,1
    ldh [rVBK],a
    ld hl,Ink
    ld de,$9800
    ld b,35
    call VideoCopy
    xor a
    ldh [rVBK],a
    ld a,$91
    ldh [rLCDC],a
    ret
PageKey:
    call WaitBlank
    call input_update
    ldh a,[input_pressed]
    and a
    jr z,PageKey
    ret

; Count only fully cleared levels. The current checkpoint is one-based.
CountClears:
    ld a,[hl]
    and a
    ret z
    cp $ff
    jr z,.all
    dec a
    ret
.all:
    ld a,b
    ret
Slot:
    ldh a,[hArcadeChoice]
    dec a
    swap a
    add LOW(sMagic)
    ld l,a
    ld h,$ff
    ret
MapScreen:
    call Slot
    ld b,9
    ldh a,[hArcadeChoice]
    cp 1
    jr nz,.short
    ld b,18
.short:
    ld a,b
    ldh [sLength],a
    call CountClears
    ldh [sChannel],a
    cp b
    jr z,.full
    inc a
.full:
    ldh [sLimit],a
    ldh [sCursor],a
.draw:
    call ClearPage
    ldh a,[hArcadeChoice]
    cp 2
    jr z,.arena
    cp 3
    jr z,.river
    LINE 1,1,7,96,97
    LINE 2,1,7,98,99
    LINE 2,3,2,"ROOM"
    ld a,128
    jr .name
.arena:
    LINE 1,1,6,100,101
    LINE 2,1,6,102,103
    LINE 2,3,2,"WAVE"
    ld a,144
    jr .name
.river:
    LINE 1,1,5,104,105
    LINE 2,1,5,106,107
    LINE 2,3,2,"BOARD"
    ld a,160
.name:
    ld hl,Plane+35
    ld b,16
    ld c,1
.title:
    push af
    call Cell
    pop af
    inc a
    dec b
    jr nz,.title
    ld hl,Plane+73
    ldh a,[sCursor]
    ld c,7
    call Number
    ld a,198
    call Cell
    ldh a,[sLength]
    call Number
    call Rule
    LINE 4,1,2,201
    LINE 4,15,7,201
    LINE 6,5,2,201
    LINE 8,13,2,201
    LINE 10,18,1,201
    LINE 10,2,7,201
    ldh a,[sLength]
    cp 18
    jp nz,.nine
    ld hl,Plane+162
    ld a,1
    call Node
    LINE 5,3,2,192,192
    ld hl,Plane+165
    ld a,2
    call Node
    LINE 5,6,2,192,192
    ld hl,Plane+168
    ld a,3
    call Node
    LINE 5,9,2,192,192
    ld hl,Plane+171
    ld a,4
    call Node
    LINE 5,12,2,192,192
    ld hl,Plane+174
    ld a,5
    call Node
    LINE 5,15,2,192,192
    ld hl,Plane+177
    ld a,6
    call Node
    LINE 6,17,2,199
    ld hl,Plane+241
    ld a,7
    call Node
    LINE 7,15,2,192,192
    ld hl,Plane+238
    ld a,8
    call Node
    LINE 7,12,2,192,192
    ld hl,Plane+235
    ld a,9
    call Node
    LINE 7,9,2,192,192
    ld hl,Plane+232
    ld a,10
    call Node
    LINE 7,6,2,192,192
    ld hl,Plane+229
    ld a,11
    call Node
    LINE 7,3,2,192,192
    ld hl,Plane+226
    ld a,12
    call Node
    LINE 8,2,2,199
    ld hl,Plane+290
    ld a,13
    call Node
    LINE 9,3,2,192,192
    ld hl,Plane+293
    ld a,14
    call Node
    LINE 9,6,2,192,192
    ld hl,Plane+296
    ld a,15
    call Node
    LINE 9,9,2,192,192
    ld hl,Plane+299
    ld a,16
    call Node
    LINE 9,12,2,192,192
    ld hl,Plane+302
    ld a,17
    call Node
    LINE 9,15,2,192,192
    ld hl,Plane+305
    ld a,18
    call Node
    jp .legend
.nine:
    ld hl,Plane+164
    ld a,1
    call Node
    LINE 5,5,2,192,192,192,192
    ld hl,Plane+169
    ld a,2
    call Node
    LINE 5,10,2,192,192,192,192
    ld hl,Plane+174
    ld a,3
    call Node
    LINE 6,14,2,199
    ld hl,Plane+238
    ld a,4
    call Node
    LINE 7,10,2,192,192,192,192
    ld hl,Plane+233
    ld a,5
    call Node
    LINE 7,5,2,192,192,192,192
    ld hl,Plane+228
    ld a,6
    call Node
    LINE 8,4,2,199
    ld hl,Plane+292
    ld a,7
    call Node
    LINE 9,5,2,192,192,192,192
    ld hl,Plane+297
    ld a,8
    call Node
    LINE 9,10,2,192,192,192,192
    ld hl,Plane+302
    ld a,9
    call Node
.legend:
    ldh a,[hArcadeChoice]
    dec a
    jr z,.pick
    cp 1
    ld a,18
    jr z,.pick
    ld a,27
.pick:
    ld b,a
    ldh a,[sCursor]
    dec a
    add b
    ld hl,LevelNames
    call TextRow
    ld hl,Plane+11*32
    ld b,20
    ld c,0
    call Put
    ldh a,[sCursor]
    ld b,a
    ldh a,[sChannel]
    cp b
    jp nc,.practice
    call Slot
    ld a,[hl]
    and a
    jr z,.play
    LINE 14,2,1,11
    LINE 14,4,7,"CONTINUE"
    ldh a,[hArcadeChoice]
    cp 3
    jr nz,.done
    LINE 12,5,2,"GATES"
    ld a,[sRiver+8]
    add '0'
    ld [Plane+12*32+11],a
    LINE 12,12,2,198,"3"
    jr .done
.play:
    LINE 14,2,1,11
    LINE 14,4,7,"PLAY"
    jr .done
.practice:
    LINE 14,2,1,11
    LINE 14,4,7,"REPLAY"
.done:
    LINE 14,13,1,13
    LINE 14,15,0,"BACK"
    LINE 16,1,7,193
    LINE 16,3,2,202,203
    LINE 16,7,1,196
    LINE 16,9,2,204,205
    LINE 16,13,2,194
    LINE 16,15,2,206,207,208
    call ShowPage
.wait:
    call PageKey
    bit 5,a
    jp nz,ArcadeReset
    bit 6,a
    jp nz,ArcadeReset
    ld b,a
    and $90
    jp nz,PlayLevel
    ld a,b
    and 15
    jr z,.wait
    ld e,3
    ldh a,[sLength]
    cp 9
    jr z,.size
    ld e,6
.size:
    ldh a,[sCursor]
    bit 2,b
    jr nz,.up
    bit 3,b
    jr nz,.down
    ld c,a
    ld a,e
    cp c
    jr nc,.straight
    add e
    cp c
    jr c,.straight
    ld a,b
    xor 3
    ld b,a
.straight:
    ld a,c
    dec a
    bit 0,b
    jr z,.try
    add 2
    jr .try
.up:
    cp e
    jr c,.wait
    jr z,.wait
    sub e
    jr .flip
.down:
    add e
.flip:
    ; Reflect column when changing rows on the winding path.
    ld c,0
.row:
    cp e
    jr c,.col
    jr z,.col
    sub e
    inc c
    jr .row
.col:
    ld d,a
    ld a,e
    inc a
    sub d
.sum:
    dec c
    bit 7,c
    jr nz,.try
    add e
    jr .sum
.try:
    and a
    jp z,.wait
    ld b,a
    ldh a,[sLimit]
    cp b
    jp c,.wait
    ld a,b
    ldh [sCursor],a
    call Click
    jp .draw
Node:
    ld b,a
    ldh a,[sCursor]
    cp b
    ld c,3
    jr nz,.status
    ld a,195
    jp Cell
.status:
    ldh a,[sChannel]
    cp b
    ld c,7
    ld a,193
    jp nc,Cell
    ldh a,[sLimit]
    cp b
    ld c,1
    ld a,196
    jp z,Cell
    ld c,2
    ld a,194
    jp Cell

TextRow:
    ld de,20
.loop:
    and a
    jr z,.done
    add hl,de
    dec a
    jr .loop
.done:
    ld d,h
    ld e,l
    ret
Number:
    ld b,'0'
.tens:
    cp 10
    jr c,.digits
    sub 10
    inc b
    jr .tens
.digits:
    push af
    ld a,b
    call Cell
    pop af
    add '0'
    jp Cell

Rule:
    LINE 3,1,7,7,7,7,7,7,7,7,7,8,8,7,7,7,7,7,7,7,7
    ret

PlayLevel:
    call Click
.release:
    call WaitBlank
    call input_update
    bit 6,a
    jp nz,ArcadeReset
    and a
    jr nz,.release
    ldh a,[sCursor]
    ld b,a
    ldh a,[sChannel]
    cp b
    jp c,Launch
    ; Practice is volatile. A menu return always reloads the original slots.
    ld a,1
    ldh [sPractice],a
    call Slot
    ld [hl],b
    ld a,l
    add 4
    ld l,a
    xor a
    REPT 11
        ld [hl+],a
    ENDR
    ldh a,[hArcadeChoice]
    cp 2
    jp nz,Launch
    ld a,b
    dec a
    ldh [sArena+4],a
    ; Standard practice loadout, one rank at each earned upgrade.
    cp 1
    jp c,Launch
    ld hl,sArena+11
    inc [hl]
    cp 2
    jp c,Launch
    inc l
    inc [hl]
    cp 4
    jp c,Launch
    inc l
    inc [hl]
    cp 6
    jp c,Launch
    ld hl,sArena+11
    inc [hl]
    jp Launch
CountAwards:
    ld hl,sMagic
    ld b,18
    call CountClears
    ldh [sScores],a
    ld hl,sArena
    ld b,9
    call CountClears
    ldh [sScores+1],a
    ld hl,sRiver
    ld b,9
    call CountClears
    ldh [sScores+2],a
    ld hl,sScores
    add [hl]
    inc hl
    add [hl]
    ldh [sTotal],a
    ld hl,sMedals
    xor a
    ldh [sAwards],a
    ldh [sCursor],a
    ldh a,[sScores]
    cp 3
    call Medal
    ldh a,[sScores+1]
    cp 3
    call Medal
    ldh a,[sScores+2]
    cp 3
    call Medal
    ld de,sScores
    ld b,3
.each:
    ld a,[de]
    and a
    jr z,.missing
    inc e
    dec b
    jr nz,.each
    and a
    jr .all
.missing:
    scf
.all:
    call Medal
    ldh a,[sTotal]
    cp 18
    call Medal
    ldh a,[sScores]
    cp 18
    call Medal
    ldh a,[sScores+1]
    cp 9
    call Medal
    ldh a,[sScores+2]
    cp 9
    call Medal
    ldh a,[sTotal]
    cp 36
    jp Medal
Awards:
    call CountAwards
.draw:
    call ClearPage
    LINE 1,1,1,"ACHIEVEMENTS"
    ld a,7
    ld [Ink+47],a
    ldh a,[sAwards]
    add '0'
    ld [Plane+47],a
    LINE 1,16,7,198,"9"
    LINE 2,1,2,"STAGES CLEARED"
    ld hl,Plane+80
    ldh a,[sTotal]
    ld c,7
    call Number
    call Rule
    ld de,AwardNames
    ld hl,Plane+129
    ld b,0
.row:
    push bc
    push hl
    push de
    ld a,LOW(sMedals)
    add b
    ld l,a
    ld h,$ff
    ld d,[hl]
    ldh a,[sCursor]
    cp b
    ld a,d
    pop de
    pop hl
    push hl
    ld c,3
    jr z,.rowInk
    ld c,2
    and a
    jr z,.rowInk
    ld c,7
.rowInk:
    and a
    ld a,194
    jr z,.icon
    ld a,195
.icon:
    call Cell
    ld b,17
    call Put
    pop hl
    ld bc,32
    add hl,bc
    pop bc
    inc b
    ld a,b
    cp 9
    jr nz,.row
    ldh a,[sCursor]
    ld hl,AwardHints
    call TextRow
    ld hl,Plane+448
    ld b,20
    ld c,1
    call Put
    LINE 16,2,1,10,10
    ld a,65
    ld [Ink+515],a
    LINE 16,5,2,"VIEW"
    LINE 16,12,1,13
    LINE 16,14,0,"BACK"
    call ShowPage
.wait:
    call PageKey
    ld b,a
    and $60
    jr nz,.back
    ld a,b
    and 15
    jr z,.wait
    and 9
    ldh a,[sCursor]
    jr z,.prev
    inc a
    cp 9
    jr c,.change
    xor a
    jr .change
.prev:
    and a
    jr nz,.dec
    ld a,9
.dec:
    dec a
.change:
    ldh [sCursor],a
    call Click
    jp .draw
.back:
    ldh a,[sTarget]
    and a
    jp z,ArcadeReset
    jp Menu.title
Medal:
    ld a,0
    jr c,.store
    ldh a,[sAwards]
    inc a
    ldh [sAwards],a
    ld a,1
.store:
    ld [hl+],a
    ret
LevelNames:
    db "     MOON COURT     "
    db "      FURNACE       "
    db "     HIGH KEEP      "
    db "      FEED RUN      "
    db "     OPEN CAGES     "
    db "      HATCHERY      "
    db "     BELL TOWER     "
    db "     SKY MARKET     "
    db "      ROOFTOPS      "
    db "    PLATFORM 83     "
    db "      TRANSFER      "
    db "    IRON TANGLE     "
    db "    SAND CASTLE     "
    db "     WATCHTOWER     "
    db "     HUMP TOWN      "
    db "    TROPHY HALL     "
    db "     BACKSTAGE      "
    db "    BEST IN SHOW    "
    db "     GREEN ROOM     "
    db "    FEEDING TIME    "
    db "    MURDER DOZER    "
    db "    LOADING DOCK    "
    db "    NIGHT SHIFT     "
    db "     THE KEEPER     "
    db "     PEN BREAK      "
    db "     LAST CALL      "
    db "    CHAMPIONSHIP    "
    db "  MONGO'S HATCHERY  "
    db "  FREIGHT LANDING   "
    db "    FLOODED PENS    "
    db "     OVER CITY      "
    db "    PLATFORM 83     "
    db "    IRON TANGLE     "
    db "   GNOME FORTRESS   "
    db "     THE AKULA      "
    db "   ROYAL REGATTA    "
AwardNames:
    db " SPELLBOUND      "
    db " DOZER DODGER    "
    db " ALL ABOARD      "
    db " TRIPLE THREAT   "
    db " HALFWAY THERE   "
    db " BEST IN SHOW    "
    db " ROYAL GUARD     "
    db " PUDDLE QUEEN    "
    db " GRAND CHAMPION  "
AwardHints:
    db "   CLEAR ROOM 03    "
    db "   BEAT THE DOZER   "
    db "   CLEAR BOARD 03   "
    db "CLEAR 1 IN EACH GAME"
    db "  CLEAR 18 STAGES   "
    db " CLEAR ALL 18 ROOMS "
    db "SURVIVE ALL 9 WAVES "
    db " CLEAR ALL 9 BOARDS "
    db "CLEAR ALL 36 STAGES "
