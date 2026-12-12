; First map = arena and live HUD. Second = results, including session best.
WaitBlank:
.leave:
    ldh a,[rLY]
    cp 144
    jr nc,.leave
.enter:
    ldh a,[rLY]
    cp 144
    jr c,.enter
    ret

DMA:
    ld a,HIGH(wOAM)
    ldh [rDMA],a
    ld a,40
.wait:
    dec a
    jr nz,.wait
    ret
.end:

; HL = 16-byte aligned ROM address. DE = aligned VRAM destination.
; A = number of 16-byte blocks minus one. All transfers are synchronous.
Blit:
    ld b,a
    ld a,h
    ldh [rHDMA1],a
    ld a,l
    ldh [rHDMA2],a
    ld a,d
    ldh [rHDMA3],a
    ld a,e
    ldh [rHDMA4],a
    ld a,b
    ldh [rHDMA5],a
    ret

CopyPage:
    ld a,35
    call Blit
    ld bc,576
    add hl,bc
    ld a,1
    ldh [rVBK],a
    ld a,35
    call Blit
    xor a
    ldh [rVBK],a
    ret

; Bit 7 of HDMA5 selects HBlank mode, so limit each synchronous
; transfer to 128 tiles even when the complete sheet fills the bank.
MACRO LOAD_TILES
    ASSERT (\1.end - \1) <= 4096
IF DEF(ARCADE)
    ld hl,\1
    ld de,$8000
    BANK_COPY \1, \1.end - \1
ELSE
    FOR OFFSET, 0, (\1.end - \1), 2048
        ld hl,\1 + OFFSET
        ld de,$8000 + OFFSET
        IF (\1.end - \1 - OFFSET) > 2048
            ld a,127
        ELSE
            ld a,(\1.end - \1 - OFFSET)/16 - 1
        ENDC
        call Blit
    ENDR
ENDC
ENDM

InitGraphics:
    LOAD_TILES Background
    ld a,1
    ldh [rVBK],a
    LOAD_TILES Objects
    xor a
    ldh [rVBK],a
    ld a,$80
    ldh [rOBPI],a
    ld hl,ObjColors
    ld b,64
.obj:
    ld a,[hli]
    ldh [rOBPD],a
    dec b
    jr nz,.obj
    ld hl,ResultMap
    ld de,$9c00
    jp CopyPage

Tint:
    ld a,[wPalette]
    ld l,a
    ld a,[wPalette+1]
    ld h,a
    ld a,$80
    ldh [rBGPI],a
    REPT 64
        ld a,[hli]
        ldh [rBGPD],a
    ENDR
    ret

MACRO ROW
    ld de,\1
    REPT \2
        ld a,[hli]
        ld [de],a
        inc de
    ENDR
ENDM

Present:
    call hTransfer
    ld a,[wMode]
    cp RESULTS
    jp z,.card
    ld hl,wHUD
    ROW $9800,20
    ROW $9800+17*32,20
    ld a,1
    ldh [rVBK],a
    ROW $9800+17*32,20
    xor a
    ldh [rVBK],a
    ld a,$93
    ldh [rLCDC],a
    ret
.card:
    ld hl,wHeader
    ROW $9c00+4*32,20
    ROW $9c00+7*32+15,3
    ROW $9c00+9*32+17,1
    ROW $9c00+11*32+13,5
    ROW $9c00+12*32+13,5
    ROW $9c00+15*32,20
    ld a,$9b
    ldh [rLCDC],a
    ret

FormatCard:
    ld hl,Header
    ld a,[wStage]
    cp 2
    jr nz,.header
    ld hl,FinalHeader
.header:
    ld de,wHeader
    ld b,20
    call Copy
    ld hl,Advance
    ld a,[wStage]
    cp 2
    jr z,.again
    add '1'
    ld [wHeader+9],a
    jr .message
.again:
    ld hl,Replay
.message:
    ld de,wActionText
    ld b,20
    call Copy
    ld a,[wSeconds]
    call Decimal
    ld de,wTimeText
    call Digits
    ld a,'0'
    ld [de],a
    ld a,[wLongest]
    add '0'
    ld [wTopText],a
    ld de,wScoreText
    ld hl,wScore+1
    call Number
    ld de,wBestText
    ld hl,wBest+1
Number:
    ld a,[hld]
    call Digits
    ld a,[hl]
    call Digits
    ld a,'0'
    ld [de],a
    ret

Digits:
    ld b,a
    swap a
    and 15
    add '0'
    ld [de],a
    inc de
    ld a,b
    and 15
    add '0'
    ld [de],a
    inc de
    ret

HUD:
    ld hl,Bar
    ld de,wHUD
    ld b,20
    call Copy
    ld a,[wStage]
    add '1'
    ld [wHUD+1],a
    ld hl,wHUD+3
    ld a,[wHp]
    and a
    jr z,.score
    ld b,a
.heart:
    ld [hl],1
    inc hl
    dec b
    jr nz,.heart
.score:
    ld hl,wScore+1
    ld de,wHUD+7
    call Number
    ld a,[wCombo]
    add '0'
    ld [wHUD+14],a
    ld a,[wComboTime]
    and a
    jr z,.time
    dec a
    swap a
    and 7
    add 8
    ld [wHUD+15],a
.time:
    ld a,[wSeconds]
    call Decimal
    ld de,wHUD+17
    call Digits
    ld a,[wMode]
    ld hl,Retry
    cp DEAD
    jr z,.prompt
    ld hl,Pause
    cp PAUSED
    jr z,.prompt
    ld hl,Cleared
    cp CELEBRATE
    jr z,.prompt
    ; Show the drop cue only for a sealed enemy directly below the
    ; paws on the next tier. Never point away from the last target.
    ld hl,wActors
    ld d,0
.seek:
    ld a,[hl]
    cp TRAPPED
    jr nz,.next
    inc d
    ld a,[wGround]
    and a
    jr z,.next
    inc l
    ld a,[wX]
    sub [hl]
    call Abs
    cp 11
    jr nc,.skip
    inc l
    ld a,[wY]
    ld b,a
    ld a,[hl]
    sub b
    sub 14
    cp 19
    jr nc,.skip
    ld hl,DropOn
    jr .prompt
.skip:
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.seek
    ld a,d
    and a
    jr z,.idle
    ld a,[wLinked]
    and a
    ld hl,LandOn
    jr z,.prompt
    ld hl,Linked
    jr .prompt
.idle:
    ld a,[wCombo]
    cp 2
    jr c,.learn
    ld hl,Chain
    ld a,[wComboTime]
    cp 48
    jr nc,.prompt
.learn:
    ld hl,Learn
.prompt:
    ld de,wHUD+20
    ld b,40
    jp Copy

Bar: db "S1 ",2,2,2," 00000 ",4,"0 ",3,"40 "
MACRO PROMPT
\1: db \2
    ASSERT @ - \1 == 20, "HUD width"
ENDM
    PROMPT Header,      "*  STAGE 1 CLEAR  * "
    PROMPT FinalHeader, " *   ALL CLEAR!   * "
    PROMPT Advance,     "    a NEXT STAGE    "
    PROMPT Replay,      "    a PLAY AGAIN    "
; Each hint carries its own color spans (length, palette). Keycaps
; stay gold while ice stays cyan, wherever they occur on the row.
MACRO HINT
    PROMPT \1,\2
.tints\@:
    SHIFT 2
    REPT _NARG / 2
        ds \1,\2
        SHIFT 2
    ENDR
    ds 20 - (@ - .tints\@),0
ENDM
    HINT Learn,       " b TRAP a JUMP ON o ", 1,0, 1,1, 6,0, 1,1, 9,0, 1,3
    HINT Linked,      "JUMP ON LINKED ORBS!", 8,0, 6,1, 6,3
    HINT LandOn,      " LAND ON BLUE ORBS! ", 9,0, 10,3
    HINT DropOn,      " DOWN TO DROP ON IT ", 1,0, 4,1
    HINT Chain,       " HOLD b TO LINK MORE", 6,0, 1,1
    HINT Retry,       "    a RETRY NOW     ", 4,0, 1,1, 10,2
    HINT Pause,       "   START RESUMES    ", 3,0, 5,1
    HINT Cleared,     "   * ALL CLEAR *    ", 20,1

Draw:
    xor a
    ld [wCursor],a
    ld hl,wOAM
    REPT 40
        ld [hli],a
        inc l
        inc l
        inc l
    ENDR
    ld a,[wMode]
    cp RESULTS
    jr z,.card
    call HUD
    call DrawCat
    call DrawActors
    jp DrawBolt
.card:
    ld b,72
    ld c,26
    ld d,CatFront
    ld e,1
    call Portrait
    ld b,94
    ld c,33
    ld d,Mongo
    ld e,3 | FLIP_X
    ld a,[wFrame]
    bit 4,a
    jp z,Place
    inc d
    dec c
    jp Place

; OAM coordinates are already offset by the width and height of a
; 16-pixel figure. Thus (B,C) = (center X, feet Y) for a four-tile pose.
DrawCat:
    ld a,[wX]
    ld b,a
    ld a,[wY]
    ld c,a
    ld a,[wLeftward]
    ld e,1
    and a
    jr z,.pose
    ld e,FLIP_X | 1
.pose:
    ld a,[wGuard]
    and a
    jr z,.normal
    ld a,[wStun]
    and a
    jr nz,.hurt
    ld a,[wGuard]
    bit 2,a
    jr z,.normal
    ld a,e
    add 6
    ld e,a
    jr .normal
.hurt:
    ld a,e
    add 3
    ld e,a
.normal:
    ld a,[wGround]
    and a
    jr z,.air
    ld d,CatLand
    ld a,[wSoftLanding]
    and a
    jr nz,.squash
    ld d,CatStep
    ld a,[wVX]
    and a
    jr z,Portrait
    ld a,[wSteps]
    bit 2,a
    jr z,Portrait
    ld d,CatStep+4
    jr Portrait
.squash:
    call Portrait
    ; At most six actor pieces and two cat pieces can share a row.
    ; Reserve the last pair for either the bolt or landing dust.
    ld a,[wBoltTime]
    and a
    ret nz
    ld d,Dust
    ld e,7
    ld a,b
    sub 6
    ld b,a
    ld a,c
    add 1
    ld c,a
    call Place
    ld a,b
    add 20
    ld b,a
    ld e,7|FLIP_X
    jp Place
.air:
    ld a,[wVY]
    add 12
    ld d,CatFloat
    cp 25
    jr c,Portrait
    bit 7,a
    ld d,CatFall
    jr z,Portrait
    ld d,CatRise
Portrait:
    call Pair
    ld a,e
    and 7
    cp 1
    jr nz,.coat
    dec e
.coat:
    ld a,c
    add 8
    ld c,a
    jr Pair

Quad:
    call Pair
    ld a,c
    add 8
    ld c,a
Pair:
    bit 5,e
    jr nz,.mirror
    call Place
    inc d
    ld a,b
    add 8
    ld b,a
    call Place
    inc d
    jr .restore
.mirror:
    inc d
    call Place
    dec d
    ld a,b
    add 8
    ld b,a
    call Place
    inc d
    inc d
.restore:
    ld a,b
    sub 8
    ld b,a
    ret

; B and C are hardware X and Y. D tile, E palette and flip.
Place:
    ld h,HIGH(wOAM)
    ld a,[wCursor]
    ld l,a
    ld a,c
    ld [hli],a
    ld a,b
    ld [hli],a
    ld a,d
    ld [hli],a
    ld a,e
    or OBJ_BANK
    ld [hli],a
    ld a,l
    ld [wCursor],a
    ret

DrawActors:
    ld hl,wActors
.next:
    ld a,[hl]
    and a
    jr z,.skip
    push hl
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    cp ACTIVE
    jr z,.active
    cp BURSTING
    jr z,.burst
    cp FUSE
    jr z,.lit
    call DrawTrap
    jr .drawn
.active:
    call DrawLive
    jr .drawn
.burst:
    call DrawBurst
    jr .drawn
.lit:
    ld d,Seal+4
    ld e,7
    call Quad
.drawn:
    pop hl
.skip:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.next
    ret

DrawLive:
    FIELD 6
    ld a,[hli]
    ld d,Wisp
    ld e,2
    and a
    jr z,.phase
    cp RUSHER
    jr nz,.bat
    ld d,Ram
    ld e,4
    ld a,[hl]
    and 127
    cp 80
    jr c,.phase
    cp 102
    ld d,RamRush
    jr nc,.facing
    ld d,RamWarn
    bit 2,a
    jr z,.facing
    ld e,7
    jr .facing
.bat:
    ld d,Bat
    ld e,3
.phase:
    bit 3,[hl]
    jr z,.facing
    inc d
.facing:
    FIELD 5
    bit 0,[hl]
    jr z,.coords
    set 5,e
.coords:
    ld a,b
    add 4
    ld b,a
    ld a,c
    add 8
    ld c,a
    jp Place

DrawTrap:
    FIELD 10
    ld d,Seal
    ld e,5
    ld a,[hl]
    cp 48
    jr nc,.shine
    bit 2,a
    jr z,.shine
    ld e,6
.shine:
    bit 3,a
    jr z,.linked
    ld d,Seal+4
.linked:
    FIELD 12
    bit 0,[hl]
    jp z,Quad
    ld a,d
    add 8
    ld d,a
    jp Quad

DrawBurst:
    FIELD 10
    ld a,[hli]
    ld d,Burst
    ld e,7
    cp 24
    jp nc,Quad
    ld d,Burst+4
    cp 20
    jp nc,Quad
    add c
    sub 14
    ld c,a
    ld a,[hl]
    add Numeral
    push af
    ld d,Times
    call Place
    ld a,b
    add 8
    ld b,a
    pop af
    ld d,a
    jp Place

DrawBolt:
    ld a,[wBoltTime]
    and a
    ret z
    ld d,Bolt
    bit 1,a
    jr z,.coords
    inc d
.coords:
    ld a,[wBoltX]
    add 4
    ld b,a
    ld a,[wBoltY]
    add 12
    ld c,a
    ld e,6
    call Place
    ld a,[wBoltDir]
    and a
    ld a,b
    jr z,.right
    add 7
    jr .tail
.right:
    sub 7
.tail:
    ld b,a
    ld d,Spark
    jp Place
