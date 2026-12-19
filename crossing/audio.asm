; Let the pulse follow the paws through the lift. Jump up the chord
; when advancing, down when retreating, and use a shorter neighboring
; tone to sidestep. Never bend a bubble already sounding in this slot.
HopSound:
    ld a, [wBubbleTime]
    ld [wHopMute], a
    and a
    ret nz
    ld [wReplyLive], a
    ld a, [wDir]
    cp UP
    ld b, $65
    ld a, [wHopNotes]
    jr z, .start
    ld a, [wDir]
    cp DOWN
    ld a, [wHopNotes + 2]
    jr z, .start
    ld b, $ac
    ld a, [wHopNotes + 1]
.start:
    ld c, a
    ld a, b
    ldh [$ff16], a
    ld a, $61
    ldh [$ff17], a
    ld a, c
    ldh [$ff18], a
    ld a, $c6
    ldh [$ff19], a
    ret

HopPitch:
    ld a, [wHopMute]
    and a
    ret nz
    ld a, [wDir]
    cp UP
    jr c, .side
    ld b, a
    ld a, [wHop]
    cp 6
    ld a, [wHopNotes + 1]
    jr z, .bend
    ld a, [wHop]
    cp 4
    ret nz
    ld a, b
    cp UP
    jr .outer
.side:
    ld a, [wHop]
    cp 6
    ret nz
    ld a, [wDir]
    cp RIGHT
.outer:
    ld a, [wHopNotes + 2]
    jr z, .bend
    ld a, [wHopNotes]
.bend:
    ldh [$ff18], a
    ret

; Three short dry taps in the final seconds. Leave the dive voice free.
TickSound:
    ld a, $38
    ldh [rNR41], a
    ld a, $71
    ldh [rNR42], a
    ld a, $28
    ldh [rNR43], a
    ld a, $c0
    ldh [rNR44], a
    ret

LandSound:
    ld a, $38
    ldh [rNR41], a
    ld a, $41
    ldh [rNR42], a
    ld a, b
    cp BOAT
    ld a, $54
    jr nz, .play
    ld a, $34
.play:
    ldh [rNR43], a
    ld a, $c0
    ldh [rNR44], a
    ret

BumpSound:
    ld a, [wBubbleTime]
    and a
    ret nz
    ld [wReplyLive], a
    ld a, $af
    ldh [$ff16], a
    ld a, $72
    ldh [$ff17], a
    ld a, $66
    ldh [$ff18], a
    ld a, $c4
    ldh [$ff19], a
    ret

; Two descending water drops. A warning also wins if a sideways hop
; was already bending pulse 2. The next launch checks the timer again.
BubbleSound:
    xor a
    ld [wReplyLive], a
    ld a, 8
    ld [wBubbleTime], a
    ld [wHopMute], a
    ld a, $a2
    ldh [$ff16], a
    ld a, $82
    ldh [$ff17], a
    ld a, [wDive]
    cp DIVE_LATE
    ld a, $9d
    jr nz, .tone
    ld a, $49
.tone:
    ldh [$ff18], a
    ld a, $c7
    ldh [$ff19], a
    ret

EdgeSound:
    ld a, $a2
    ldh [rNR13], a
    ld a, $2b
    ldh [rNR10], a
    ld a, $40
    ldh [rNR11], a
    ld a, $82
    ldh [rNR12], a
    ld a, $86
    ldh [rNR14], a
    ret

BonusSound:
    ld a, [wBubbleTime]
    and a
    ret nz
    ld a, [wFeedback]
    cp EVT_CENTER
    ld a, [wGateNotes + 1]
    jr z, .hit
    ld a, [wGateNotes + 2]
.hit:
    ld b, $81
    jr Bell

; A second, lighter note only if Donut is still enjoying the landing.
CenterAnswer:
    ld a, [wFlash]
    cp 26
    ret nz
    ld a, [wFeedback]
    cp EVT_CENTER
    ret nz
    ld a, [wHop]
    and a
    ret nz
    ld a, [wEdge]
    and a
    ret nz
    ld a, [wDive]
    and a
    ret nz
    ld a, [wGateNotes + 2]
    ld b, $61
    jr Bell

Chime:
    ld a, [wStage]
    cp BOARD_COUNT
    jr nz, .gate
    ld a, [wCount]
    cp 3
    jp z, VictoryChime
.gate:
    ; Three rings in the board's key. The second is an inversion.
    ; Completing the set adds a fourth note and a longer resolution.
    ld a, [wBankTime]
    cp 32
    ld c, 0
    jr z, .ring
    cp 26
    ld c, 1
    jr z, .ring
    cp 20
    ld c, 2
    jr z, .ring
    cp 12
    ret nz
    ld a, [wCount]
    cp 3
    ret nz
    ld a, [wGateNotes + 3]
    ld b, $83
    jr Bell
.ring:
    ld a, [wCount]
    cp 2
    jr nz, .first
    inc c
.first:
    ld b, 0
    ld hl, wGateNotes
    add hl, bc
    ld a, [hl]
    ld b, $82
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

IF DEF(COLLECTION)
; Keep pulse 1 ringing across the card change. Double its resolution
; two octaves below, except where the final board already does so.
GateRecord:
    ld a, [wStage]
    cp BOARD_COUNT
    ret z
    call ResultNotice
    and 2
    ret z
    ld a, $80
    ldh [$ff16], a
    ld a, $73
    ldh [$ff17], a
    ld a, [wHopNotes]
    ldh [$ff18], a
    ld a, $86
    ldh [$ff19], a
    ret
ENDC

MissSound:
    xor a
    ld [wBubbleTime], a
    ld [wReplyLive], a
    ldh [$ff17], a
    ld a, [wMiss]
    cp MISS_TIME
    jr z, .expired
    cp MISS_CART
    jr nz, .water
    call sfx_hurt
.expired:
    ld a, $67
    jr .down
.water:
    ld a, $a2
    ldh [rNR42], a
    ld a, $34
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
    ld a, $93
    ldh [rNR12], a
    ld a, $86
    ldh [rNR14], a
    ret
