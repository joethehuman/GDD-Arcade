; The stream contains 8 rows of 32 tile IDs per half. Rotating the
; source pixel by three picks the phase and the first coarse tile.
MACRO DRAW_LANE
    ld a, [wLanes + \1 * LANE_SIZE + PICTURE]
    and a
    jr z, .skip\@
    ld h, a
    ld a, [wLanes + \1 * LANE_SIZE + PHASE]
    rrca
    rrca
    rrca
    ld l, a
    ld de, wMap + 64 + \1 * 64
    call Strip
.skip\@:
ENDM

Render:
    ld a, [wMode]
    cp CLEAR
    jr z, .actors
    FOR i, 1, 7
        DRAW_LANE i
    ENDR
.actors:
    call EdgeWarning
    call Actors
    jp HUD

; Alert on the outgoing edge only, about half a second before a ride
; runs out. A score toast must never obscure a decision about the next hop.
EdgeWarning:
    ld a, [wMode]
    cp PAUSE
    ret z
    and a
    jr nz, .off
    ld a, [wRow]
    call Lane
    ld a, [hl]
    cp BOAT
    jr nz, .off
    inc l
    inc l
    inc l
    bit 7, [hl]
    ld a, [wX]
    jr nz, .left
    cp 136
    jr c, .off
    ld a, 1
    jr .on
.left:
    cp 25
    jr nc, .off
    ld a, 2
.on:
    ld hl, wEdge
    cp [hl]
    ret z
    ld [hl], a
    jp EdgeSound
.off:
    xor a
    ld [wEdge], a
    ret

Strip:
    call .line
    ld a, e
    add 12
    ld e, a
    ld a, l
    sub 20
    ld l, a
    inc h
.line:
    REPT 20
        ld a, [hl+]
        ld [de], a
        inc e
    ENDR
    ret

LightGate:
    ld a, [wAim]
    srl a
    srl a
    srl a
    dec a
    ld c, a
    ld b, 0
    ld hl, wMap + 64
    add hl, bc
    ld a, TTaken
    ld [hl+], a
    inc a
    ld [hl], a
    ld de, 31
    add hl, de
    inc a
    ld [hl+], a
    inc a
    ld [hl], a
    ld hl, wAttrs + 64
    add hl, bc
    ld a, 2
    ld [hl+], a
    ld [hl], a
    add hl, de
    ld [hl+], a
    ld [hl], a
    ret

HUD:
    ld hl, wScore
    ld de, wMap + 5
    ld a, [wPending]
    call Four
    ld hl, wBest
    ld de, wMap + 16
    xor a
    call Four
    ld a, [wBonus]
    ld de, wMap + 49
    call Three
    xor a
    ld hl, wMap + 32
    REPT 15
        ld [hl+], a
    ENDR
    ld de, wMap + 32
    ld a, [wMode]
    cp DEAD
    jr z, .miss
    cp BANKED
    jr z, .bank
    ld hl, MsgClear
    cp CLEAR
    jp z, Text
    ld hl, MsgPause
    cp PAUSE
    jp z, Text
    ld a, [wEdge]
    and a
    ld hl, MsgJump
    jp nz, Text
    ld a, [wFlash]
    and a
    jr z, .goal
    ld a, [wFeedback]
    ld hl, MsgNear
    cp EVT_NEAR
    jp z, Text
    ld hl, MsgCenter
    cp EVT_CENTER
    jp z, Text
    ld hl, MsgAim
    cp EVT_AIM
    jp z, Text
    ld hl, MsgTaken
    jp Text
.miss:
    ld a, [wMiss]
    ld hl, MsgCart
    cp MISS_CART
    jp z, Text
    ld hl, MsgPool
    cp MISS_POOL
    jp z, Text
    ld hl, MsgEdge
    jp Text
.bank:
    ld hl, MsgGate
    call Text
    ld a, [wLast]
    jp Three
.goal:
    ld a, [wRow]
    call Lane
    ld a, [hl]
    cp BOAT
    jr z, .ride
    ld a, [wStage]
    cp 1
    jr z, .count
    ld a, [wRow]
    cp 4
    jr nc, .count
    ld hl, MsgBoat
    jp Text
.ride:
    ld a, [wRow]
    cp 1
    ld hl, MsgRide
    jp z, Text
    ld hl, MsgSwitch
    jp Text
.count:
    ld a, [wCount]
    ld hl, MsgThree
    and a
    jp z, Text
    ld hl, MsgTwo
    cp 1
    jp z, Text
    ld hl, MsgOne
    jp Text

; HL points at a two-byte score in tens. A adds any unbanked progress.
Four:
    add [hl]
    ld c, a
    inc hl
    ld a, [hl]
    adc 0
    ld h, a
    ld l, c
    ld c, TDigit
.loop:
    ld a, h
    and a
    jr nz, .more
    ld a, l
    cp 100
    jr c, .print
.more:
    ld a, l
    sub 100
    ld l, a
    ld a, h
    sbc 0
    ld h, a
    inc c
    jr .loop
.print:
    ld a, c
    ld [de], a
    inc de
    ld a, l
Three:
    call Two
    ld a, TDigit
    ld [de], a
    inc de
    ret
Two:
    ld b, TDigit
.loop:
    cp 10
    jr c, .small
    sub 10
    inc b
    jr .loop
.small:
    add TDigit
    ld c, a
    ld a, b
    ld [de], a
    inc de
    ld a, c
    ld [de], a
    inc de
    ret

Text:
    ld a, [hl+]
    cp $ff
    ret z
    ld [de], a
    inc de
    jr Text

MsgThree:  db "REACH 3 GATES", $ff
MsgTwo:    db "2 GATES LEFT", $ff
MsgOne:    db "1 GATE LEFT", $ff
MsgBoat:   db "RIDE THE RAFTS", $ff
MsgRide:   db "HOP TO GOLD", $ff
MsgSwitch: db "SWITCH RAFTS", $ff
MsgJump:   db "EDGE! HOP OFF", $ff
MsgCart:   db "CRASH! @ RETRY", $ff
MsgPool:   db "SPLASH @ RETRY", $ff
MsgEdge:   db "SWEPT! @ RETRY", $ff
MsgPause:  db "PAUSED  START", $ff
MsgGate:   db "GATE   +", $ff
MsgNear:   db "SO CLOSE! +20", $ff
MsgCenter: db "CENTER! +20", $ff
MsgAim:    db "AIM FOR GOLD", $ff
MsgTaken:  db "ALREADY LIT", $ff
MsgClear:  db "ALL GATES LIT", $ff

Results:
    ld hl, wMap + 4 * 32
    ld bc, 12 * 32
    call Blank
    ld hl, wAttrs + 4 * 32
    ld bc, 12 * 32
    call Blank
    ld hl, wMap + 4 * 32 + 2
    ld de, wMap + 15 * 32 + 2
    REPT 16
        ld a, TCap
        ld [hl+], a
        ld a, TSill
        ld [de], a
        inc de
    ENDR
    ld hl, wAttrs + 6 * 32
    ld de, wAttrs + 13 * 32
    REPT 20
        ld a, 1
        ld [hl+], a
        ld a, 2
        ld [de], a
        inc de
    ENDR
    ld de, wMap + 6 * 32 + 4
    ld a, [wStage]
    ld hl, Yard
    cp 1
    jr z, .title
    ld hl, Canal
    cp 2
    jr z, .title
    ld hl, Vault
.title:
    call Text
    ld de, wMap + 8 * 32 + 4
    ld hl, LabelScore
    call Text
    ld hl, wScore
    xor a
    call Four
    ld de, wMap + 9 * 32 + 4
    ld hl, LabelBest
    call Text
    ld hl, wBest
    xor a
    call Four
    ld de, wMap + 11 * 32 + 4
    ld a, [wFalls]
    and a
    jr nz, .retries
    ld hl, LabelClean
    call Text
    jr .next
.retries:
    ld hl, LabelFalls
    call Text
    ld a, [wFalls]
    call Two
.next:
    ld de, wMap + 13 * 32 + 4
    ld a, [wStage]
    ld hl, LabelNext
    cp 3
    jp nz, Text
    ld hl, LabelAgain
    jp Text

Yard:       db " YARD CLEAR!", $ff
Canal:      db "CANAL CLEAR!", $ff
Vault:      db " 9 OF 9 LIT!", $ff
LabelScore: db "SCORE   ", $ff
LabelBest:  db "BEST    ", $ff
LabelClean: db "NO MISS +100", $ff
LabelFalls: db "RETRIES   ", $ff
LabelNext:  db "@ NEXT STAGE", $ff
LabelAgain: db "@ PLAY AGAIN", $ff

Actors:
    ld hl, wOAM
    xor a
    REPT 48
        ld [hl+], a
    ENDR
    ld hl, wOAM + 20
    FOR n, 0, 3
        ld a, [wBits]
        bit n, a
        jr z, .empty{d:n}
        ld a, [wGates + n]
        add 4
        ld b, a
        ld c, 36
        ld a, [wFrame]
        swap a
        and 1
        add TMongo
        ld d, a
        ld e, 2
        call Object
.empty{d:n}:
    ENDR
    ld a, [wMode]
    cp CLEAR
    ret z
    cp BANKED
    jp z, Sparks
    ld a, [wX]
    ld b, a
    ld a, [wHop]
    ld e, a
    ld d, 0
    ld hl, Lift
    ld a, [wDir]
    cp UP
    jr nc, .vertical
    ld hl, SideLift
.vertical:
    add hl, de
    ld a, [wY]
    add 16
    sub [hl]
    ld c, a
    ld a, [wDir]
    ld e, 1
    ld d, TDonutUp
    cp UP
    jr z, .pose
    ld d, TDonutDown
    cp DOWN
    jr z, .pose
    ld d, TDonutSide
    cp LEFT
    jr nz, .pose
    set 5, e
.pose:
    ld a, [wHop]
    and a
    jr z, .draw
    ld a, d
    add 4
    ld d, a
.draw:
    ld hl, wOAM
    call Pair
    dec e
    ld a, c
    add 8
    ld c, a
    call Pair
    ld a, [wHop]
    and a
    jr z, .effect
    ld a, [wX]
    add 4
    ld b, a
    ld a, [wY]
    add 24
    ld c, a
    ld de, (TShadow << 8) | 3
    call Object
.effect:
    ld a, [wEdge]
    and a
    jr z, .normal
    cp 1
    ld b, 8
    jr nz, .left
    ld b, 160
.left:
    ld hl, wOAM + 32
    ld a, [wRow]
    swap a
    add 36
    ld c, a
    ld a, [wFrame]
    and 8
    ld de, (TAlert << 8) | 4
    jr z, .drawAlert
    dec e
.drawAlert:
    jp Object
.normal:
    ld a, [wMode]
    cp DEAD
    jr z, Sparks
    ld a, [wFlash]
    cp 15
    ret c
    ld a, [wFeedback]
    cp EVT_AIM
    ret nc

Sparks:
    ld hl, wOAM + 32
    ld de, (TSpark << 8) | 3
    ld a, [wMode]
    cp DEAD
    jr nz, .emit
    ld a, [wMiss]
    ld de, (TBurst << 8) | 4
    cp MISS_CART
    jr z, .emit
    ld de, (TWake << 8) | 5
.emit:
    ld a, [wFrame]
    and 8
    srl a
    srl a
    ld c, a
    ld a, [wY]
    add 19
    sub c
    ld c, a
    ld a, [wX]
    sub 7
    ld b, a
    call Object
    ld a, b
    add 22
    ld b, a
    set 5, e
    jp Object

Lift:
    ; Never cancel the initial downward step with a two-pixel lift.
    db 0, 1, 2, 3, 3, 3, 2, 1, 0
SideLift:
    db 0, 2, 3, 4, 4, 4, 3, 2, 0

Pair:
    bit 5, e
    jr z, .first
    inc d
.first:
    call Object
    ld a, b
    add 8
    ld b, a
    inc d
    bit 5, e
    jr z, .last
    dec d
    dec d
.last:
    call Object
    bit 5, e
    jr z, .restore
    inc d
.restore:
    inc d
    ld a, b
    sub 8
    ld b, a
    ret

Object:
    ld a, c
    ld [hl+], a
    ld a, b
    ld [hl+], a
    ld a, d
    ld [hl+], a
    ld a, e
    ld [hl+], a
    ret
