; One of four physical starting arrangements per group of rides. Choosing
; a new one is legal only at stage entry, restart or a last-heart retry.
; A recovery, a rescue and a pause all preserve the current.
DEF DIVE_EARLY EQU 1
DEF DIVE_LATE  EQU 2
DEF DIVE_GONE  EQU 3
DEF FLOAT_BEAM EQU 40

InitRides:
    xor a
    ld [wDiveRow], a
    ld [wAlternate], a
    ld [wDive], a
    ld [wDwell], a
    ld a, [wStage]
    dec a
    add a
    ld c, a
    ld b, 0
    ld hl, RideSets
    add hl, bc
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    or h
    ret z
    ld a, [wVariant]
    inc a
    and 3
    ld [wVariant], a
    add a
    add a
    add a
    ld c, a
    add hl, bc
    FOR row, 1, 5
        ld a, [hl+]
        cp $ff
        jr z, .skip{d:row}
        ld [wLanes + row * LANE_SIZE + PHASE], a
        xor a
        ld [wLanes + row * LANE_SIZE + FRACTION], a
.skip{d:row}:
    ENDR
    ld a, [hl+]
    ld [wDiveRow], a
    add a
    add a
    add a
    inc a
    ld c, a
    ld b, HIGH(wLanes)
    ld a, [bc]
    ld c, a
    ld a, [hl+]
    sub c
    ld [wDiveX], a
    ld a, [hl+]
    sub c
    ld [wDiveOther], a
    ld a, [hl]
    ld [wAlternate], a
    ret

; Called only on a successful landing. A sideways hop stays on the same
; clock. Exchange the two left edges so the occupied float is always first.
BoardFloat:
    ld a, [wDiveRow]
    and a
    ret z
    ld b, a
    ld a, [wRow]
    cp b
    ret nz
    ld a, [wDwell]
    and a
    ret nz
    ld a, [wX]
    ld b, a
    ld hl, wDiveX
    sub [hl]
    cp FLOAT_BEAM
    jr c, .aboard
    ld a, [wDiveOther]
    ld c, a
    ld a, b
    sub c
    cp FLOAT_BEAM
    ret nc
    ld a, [hl]
    ld [wDiveOther], a
    ld [hl], c
.aboard:
    ld a, 1
    ld [wDwell], a
    ret

MoveDive:
    ld a, [wDiveRow]
    and a
    ret z
    call Lane
    ld a, l
    add CARRY_X
    ld l, a
    ld b, [hl]
    ld hl, wDiveX
    ld a, [hl]
    add b
    ld [hl], a
    ld hl, wDiveOther
    ld a, [hl]
    add b
    ld [hl], a
    ld hl, wDwell
    ld a, [hl]
    and a
    ret z
    ld a, [wDive]
    cp DIVE_GONE
    jr nz, .afloat
    dec [hl]
    ret nz
    jr ReleaseFloat
.afloat:
    ld a, [wHop]
    and a
    jr z, .tick
    ld a, [wDir]
    cp UP
    jr c, .tick
    ; The vertical launch already succeeded. A critical deck can drop
    ; behind the departing player, including on its very last visible tick.
    ld a, [wDive]
    cp DIVE_LATE
    jr c, ReleaseFloat
    jr .sink
.tick:
    ; Ticks since touchdown. A full first ride in the fortress teaches
    ; the signal, then a shorter fuse on the two late eastbound lanes.
    ld a, [wStage]
    ld b, 96
    cp 7
    jr z, .clock
    ld b, 84
    cp 8
    jr z, .clock
    ld b, 72
.clock:
    ld a, [hl]
    inc [hl]
    sub b
    ret c
    ld b, DIVE_EARLY
    jr z, .warn
    cp 26
    ld b, DIVE_LATE
    jr z, .warn
    cp 48
    ret c
.sink:
    ld [hl], 20
    ld a, DIVE_GONE
    ld [wDive], a
    ret
.warn:
    ld a, b
    ld [wDive], a
    jp BubbleSound

ReleaseFloat:
    xor a
    ld [wDive], a
    ld [wDwell], a
    ret

; Erase exactly one pontoon and its wake. At least 24px of water to
; either side leaves room for both partial end tiles. Sample the water
; just beyond the right tip (one tile farther for a trailing right wake).
; Bias X by 48 before division to include a clipped deck entering at left.
; Any negative tile indices are in the previous row's off-screen padding.
FloodDeck:
    ld a, [wDive]
    cp DIVE_GONE
    ret nz
    ld a, [wDiveRow]
    ld b, 7
    ld hl, wMap + FIELD_MAP + 2 * 64 - 7
    cp 2
    jr z, .x
    ld hl, wMap + FIELD_MAP + 3 * 64 - 7
    cp 3
    jr z, .x
    inc b
    ld hl, wMap + FIELD_MAP + 4 * 64 - 7
.x:
    ld a, [wDiveX]
    add 48
    srl a
    srl a
    srl a
    ld e, a
    ld d, 0
    add hl, de
    call .erase
    ld e, 24
    add hl, de
.erase:
    push hl
    ld e, b
    add hl, de
    ld a, [hl]
    pop hl
    REPT 8
        ld [hl+], a
    ENDR
    ret

; Striped collars are visible before boarding. Bubbles and dipping tips
; precede two steady alarm lights with moving red and white bars. Four
; objects for the occupied deck leave two for a second marked float.
DiveSprites:
    ld a, [wMode]
    cp CLEAR
    ret z
    ld a, [wDiveRow]
    swap a
    add FIELD_Y + 16
    ld c, a
    ld hl, wOAM + 40
    ld a, [wDiveX]
    ld b, a
    ld a, [wDiveOther]
    cp b
    jr z, .marked
    call .straps
.marked:
    ld a, [wDiveX]
    ld b, a
    ld a, [wDive]
    and a
    ld a, b
    jr z, .straps
    add 8
    ld b, a
    ld a, [wDive]
    cp DIVE_GONE
    jr z, .bubbles
    cp DIVE_LATE
    jr z, .alarm
    ld de, (TDip << 8) | 4
    call .pair
    ld a, b
    sub 39
    ld b, a
    dec c
    dec c
    call .pose
    call Object
    ld a, b
    add 46
    ld b, a
    set 5, e
    jp Object
.alarm:
    ld de, (TAlarm << 8) | 4
    call .pair
    ld a, b
    sub 24
    ld b, a
    ld a, [wDwell]
    rrca
    and 3
    add c
    ld c, a
    ld de, (TBand << 8) | 4
    call Object
    ld a, b
    add 16
    ld b, a
    set 5, e
    jp Object
.straps:
    add 8
    ld b, a
    ld de, (TStrap << 8) | 4
    ld a, c
    add 4
    ld c, a
    call .pair
    ld a, c
    sub 4
    ld c, a
    ret
.pair:
    call Object
    ld a, b
    add FLOAT_BEAM - 8
    ld b, a
    set 5, e
    jp Object
.bubbles:
    call .pose
    inc c
    inc c
    inc b
    inc b
    call Object
    ld a, b
    add 9
    ld b, a
    inc c
    inc c
    set 5, e
    call Object
    ld a, b
    add 10
    ld b, a
    res 5, e
    call Object
    ld a, b
    add 9
    ld b, a
    dec c
    dec c
    set 5, e
    jp Object
.pose:
    ld a, [wDwell]
    rrca
    rrca
    rrca
    and 1
    add TDip + 2
    ld d, a
    ld e, 5
    ret
