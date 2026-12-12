; Pulse 2 is a soft, short hop. Landing on a landing pad uses a lower
; knock than a floating launch. Keep pulse 1 free for rewards and cadences.
HopSound:
    ; Let the pulse follow the paw through the first five frames.
    ld a, $6a
    ldh [$ff16], a
    ld a, $71
    ldh [$ff17], a
    ld a, $42
    ldh [$ff18], a
    ld a, $c6
    ldh [$ff19], a
    ret

HopPitch:
    ld a, [wHop]
    cp 6
    jr z, .rise
    cp 4
    ret nz
    ld a, $f7
    jr .bend
.rise:
    ld a, $b2
.bend:
    ldh [$ff18], a
    ret

LandSound:
    ld a, $3b
    ldh [rNR41], a
    ld a, $51
    ldh [rNR42], a
    ld a, b
    cp BOAT
    ld a, $53
    jr nz, .play
    ld a, $26
.play:
    ldh [rNR43], a
    ld a, $c0
    ldh [rNR44], a
    ret

BumpSound:
    ld a, $bf
    ldh [$ff16], a
    ld a, $91
    ldh [$ff17], a
    ld a, $66
    ldh [$ff18], a
    ld a, $c4
    ldh [$ff19], a
    ret

; Two descending water drops. Only sound them near the dipping board
; when pulse 2 is free of a hop.
BubbleSound:
    ld a, $39
    ldh [$ff16], a
    ld a, $61
    ldh [$ff17], a
    ld a, [wDive]
    cp DIVE_LATE
    ld a, $9d
    jr nz, .tone
    ld a, $54
.tone:
    ldh [$ff18], a
    ld a, $c7
    ldh [$ff19], a
    ret

EdgeSound:
    ld a, $4d
    ldh [rNR13], a
    ld a, $1b
    ldh [rNR10], a
    ld a, $40
    ldh [rNR11], a
    ld a, $82
    ldh [rNR12], a
    ld a, $86
    ldh [rNR14], a
    ret

BonusSound:
    ld a, $6b
    ld b, $81
    jr Bell

Chime:
    ld a, [wStage]
    cp BOARD_COUNT
    jr nz, .gate
    ld a, [wCount]
    cp 3
    jr z, VictoryChime
.gate:
    ld a, [wBankTime]
    cp 32
    ld b, $05
    jr z, .note
    cp 26
    ld b, $39
    jr z, .note
    cp 20
    ld b, $59
    jr z, .note
    cp 12
    ret nz
    ld a, [wCount]
    cp 3
    ret nz
    ld b, $83
.note:
    ld a, b
    ld b, $a2
Bell:
    ldh [rNR13], a
    xor a
    ldh [rNR10], a
    ld a, $40
    ldh [rNR11], a
    ld a, b
    ldh [rNR12], a
    ld a, $87
    ldh [rNR14], a
    ret

; Turn the gate arpeggio around into a final flourish. The low C answer
; decays before the next tune even when A is tapped immediately.
VictoryChime:
    ld a, [wBankTime]
    cp 2
    jr z, .resolve
    ld hl, .notes
    ld c, a
    ld b, 0
    add hl, bc
    ld a, [hl]
    and a
    ret z
    ld b, $81
    jr Bell
.resolve:
    ld a, $80
    ldh [$ff16], a
    ld a, $62
    ldh [$ff17], a
    ld a, $0b
    ldh [$ff18], a
    ld a, $86
    ldh [$ff19], a
    ld b, $82
    ld a, $83
    jr Bell
.notes:
    ; Indexed by remaining frames. C5 E5 G5 C6 A5 G5 then resolve C6/C4.
    db 0, 0, 0, 0, 0, 0, 0, 0, 0, $59, 0, 0, 0, $6b, 0, 0
    db 0, $83, 0, 0, 0, 0, $59, 0, 0, 0, 0, $39, 0, 0, 0, 0, $05

MissSound:
    ld a, [wMiss]
    cp MISS_CART
    jr nz, .water
    call sfx_hurt
    ld a, $67
    jr .down
.water:
    ld a, $c2
    ldh [rNR42], a
    ld a, $23
    ldh [rNR43], a
    ld a, $80
    ldh [rNR44], a
    ld a, $36
.down:
    ldh [rNR13], a
    ld a, $2b
    ldh [rNR10], a
    ld a, $80
    ldh [rNR11], a
    ld a, $b3
    ldh [rNR12], a
    ld a, $86
    ldh [rNR14], a
    ret
