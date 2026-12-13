; Nine pizzicato lines with a second voice on quiet half-bars. Hops
; and nearby bubbles have first call on pulse 2. The wave plays the
; original twelve bars and rests through claims, misses and pauses.

TuneStage:
    ld a, [wStage]
    dec a
    add a
    add a
    ld c, a
    ld b, 0
    ld hl, Scores
    add hl, bc
    ld a, [hl+]
    ld [wTune], a
    ld [wCursor], a
    ld a, [hl+]
    ld [wTune + 1], a
    ld [wCursor + 1], a
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    xor a
    ldh [$ff1a], a
    ldh [$ff1c], a
    ld [wPluck], a
    ld c, $30
    REPT 16
        ld a, [hl+]
        ldh [c], a
        inc c
    ENDR
    ld a, 7
    ld [wBeat], a
    ; Roll the answering string in after the attack of the lead.
    add 4
    ld [wReplyBeat], a
    xor a
    ld [wReplyPos], a
    ld [wReplyLive], a
    ld [wBubbleTime], a
    ld [wHopMute], a
    ld a, [wStage]
    dec a
    add a
    ld c, a
    ld b, 0
    ld hl, Parts
    add hl, bc
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    ld a, [hl+]
    ld [wHalfBar], a
    ld de, wHopNotes
    REPT 7
        ld a, [hl+]
        ld [de], a
        inc e
    ENDR
    ld a, l
    ld [wResponse], a
    ld a, h
    ld [wResponse + 1], a
    ret

Music:
    ld a, [wMode]
    and a
    jr z, .play
    ld a, [wReplyLive]
    and a
    jr z, .stop
    xor a
    ldh [$ff17], a
    ld [wReplyLive], a
.stop:
    ldh a, [$ff1a]
    bit 7, a
    ret z
    xor a
    ldh [$ff1c], a
    ldh [$ff1a], a
    ld [wPluck], a
    ret
.play:
    call Reply
    call CenterAnswer
    ld hl, wPluck
    ld a, [hl]
    and a
    jr z, .wait
    dec [hl]
    ld a, $60
    jr z, .level
    ld a, [hl]
    cp 4
    jr nz, .wait
    ld a, $40
.level:
    ldh [$ff1c], a
.wait:
    ld hl, wBeat
    dec [hl]
    ret nz
    ld hl, wCursor
    call .pointer
    ld a, [hl+]
    and a
    jr nz, .note
    ld hl, wTune
    call .pointer
    ld a, [hl+]
.note:
    ld [wBeat], a
    ld c, a
    ld a, [hl+]
    ld e, a
    ld a, [hl+]
    or $c0
    ld d, a
    ld a, l
    ld [wCursor], a
    ld a, h
    ld [wCursor + 1], a
    ; A three-frame attack followed by two short decay steps. During
    ; a hop, flash or urgent cue skip directly to the quieter release.
    ld a, [wHop]
    ld b, a
    ld a, [wEdge]
    or b
    ld b, a
    ld a, [wFlash]
    or b
    ld b, a
    ld a, [wDive]
    or b
    ld b, $40
    ld a, 4
    jr nz, .noteOn
    ld a, 7
    ld b, $20
.noteOn:
    ld [wPluck], a
    ld a, $80
    ldh [$ff1a], a
    ld a, c
    cp 21
    ld a, 256 - 33
    jr c, .short
    ld a, c
    cp 45
    ld a, 256 - 47
    jr c, .short
    ld a, 256 - 72 ; give the longest notes a softer, longer tail
.short:
    ldh [$ff1b], a
    ld a, b
    ldh [$ff1c], a
    ld a, e
    ldh [$ff1d], a
    ld a, d
    ldh [$ff1e], a
    ret
.pointer:
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    ret

; Follow the same clock through a silent slot. Never delay a missed
; answer until a later beat. Only the lead voice may play under a warning.
Reply:
    ld hl, wBubbleTime
    ld a, [hl]
    and a
    jr z, .time
    dec [hl]
.time:
    ld hl, wReplyBeat
    dec [hl]
    ret nz
    ld a, [wHalfBar]
    ld [hl], a
    ld hl, wReplyPos
    ld c, [hl]
    ld b, 0
    ld a, c
    add 2
    cp 48
    jr c, .next
    xor a
.next:
    ld [hl], a
    ld a, [wHop]
    and a
    ret nz
    ld a, [wLanding]
    and a
    ret nz
    ld a, [wBubbleTime]
    and a
    ret nz
    ld a, [wEdge]
    and a
    ret nz
    ld a, [wDive]
    and a
    ret nz
    ld a, [wFlash]
    and a
    ret nz
    ld hl, wResponse
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    add hl, bc
    ld a, [hl+]
    ld d, [hl]
    ld e, a
    or d
    ret z
    ld a, 1
    ld [wReplyLive], a
    bit 1, c
    ld b, $42
    ld a, $98 ; warm downbeat
    jr z, .note
    ld b, $32
    ld a, $6b ; shorter offbeat
.note:
    ldh [$ff16], a
    ld a, b
    ldh [$ff17], a
    ld a, e
    ldh [$ff18], a
    ld a, d
    or $c0
    ldh [$ff19], a
    ret

; Each part starts with a half-bar duration and seven key pitches.
; The final 24 words place a bass or answer every two beats. Zero rests.
Parts:
    dw StrawReply, HoistReply, EddyReply, CableReply, SemaphoreReply
    dw JunctionReply, AirshipReply, SoundingReply, CupReply

Scores:
    dw Straw, Gut
    dw Hoist, Gut
    dw Eddy, Glass
    dw Cable, Gut
    dw Semaphore, Steel
    dw Junction, Steel
    dw Airship, Glass
    dw Sounding, Glass
    dw Cup, Gut

Gut:
    db $79,$bc,$cb,$99,$89,$bb,$98,$77,$54,$31,$00,$11,$31,$11,$33,$45
Steel:
    db $79,$cc,$97,$57,$89,$b9,$85,$45,$75,$31,$34,$54,$31,$01,$35,$77
Glass:
    db $78,$9b,$bc,$cc,$cc,$bb,$b9,$87,$54,$31,$10,$00,$00,$11,$13,$45

; Wave pitch = 65536 / (2048 - period). Pulse 2 sounds one octave
; above each written note in the Reply tables at the same period.
DEF kC2   EQU 1046
DEF kD2   EQU 1155
DEF kE2   EQU 1253
DEF kF2   EQU 1297
DEF kFs2  EQU 1339
DEF kG2   EQU 1379
DEF kAb2  EQU 1417
DEF kA2   EQU 1452
DEF kBb2  EQU 1486
DEF kB2   EQU 1517
DEF kC3   EQU 1547
DEF kCs3  EQU 1575
DEF kD3   EQU 1602
DEF kEb3  EQU 1627
DEF kE3   EQU 1650
DEF kF3   EQU 1673
DEF kFs3  EQU 1694
DEF kG3   EQU 1714
DEF kAb3  EQU 1732
DEF kA3   EQU 1750
DEF kBb3  EQU 1767
DEF kB3   EQU 1783
DEF kC4   EQU 1798
DEF kCs4  EQU 1812
DEF kD4   EQU 1825
DEF kEb4  EQU 1837
DEF kE4   EQU 1849
DEF kF4   EQU 1860
DEF kFs4  EQU 1871
DEF kG4   EQU 1881
DEF kAb4  EQU 1890
DEF kA4   EQU 1899
DEF kBb4  EQU 1907
DEF kB4   EQU 1915
DEF kC5   EQU 1923
DEF kCs5  EQU 1930
DEF kD5   EQU 1936
DEF kEb5  EQU 1943
DEF kE5   EQU 1949

; Note, number of eighths to the next attack. Larger spaces let the
; short note die away. Check the bar length and byte range at build time.
DEF TEMPO EQU 16
MACRO PIZZ
    DEF CROSS_UNITS EQU 0
    REPT _NARG / 2
        ASSERT \2 * TEMPO < 256
        db \2 * TEMPO
        dw k\1
        REDEF CROSS_UNITS EQU CROSS_UNITS + \2
        SHIFT 2
    ENDR
    ASSERT CROSS_UNITS == 8 && _NARG == 0
    PURGE CROSS_UNITS
ENDM

Straw:
    PIZZ C4,2, G3,1, E4,3, D4,2
    PIZZ G3,2, A3,1, C4,3, E3,2
    PIZZ F3,3, C4,1, A4,3, G4,1
    PIZZ E4,2, D4,2, G3,4
    PIZZ A2,2, E3,2, A3,1, B3,1, C4,2
    PIZZ D3,3, A3,2, F4,1, E4,2
    PIZZ F3,2, A3,1, C4,1, E4,4
    PIZZ G3,3, D4,1, B3,4
    PIZZ C3,3, G3,1, E4,2, G4,2
    PIZZ D4,2, G3,1, A3,3, F3,2
    PIZZ E3,2, G3,2, B3,1, D4,1, G4,2
    PIZZ C4,3, C3,5
    db 0

StrawReply:
    db 4 * TEMPO
    db LOW(kC3), LOW(kE3), LOW(kG3), LOW(kC4), LOW(kE4), LOW(kG4), LOW(kC5)
    dw kC2, 0, kE2, kG3, kF2, 0, kC3, 0
    dw kA2, 0, kD2, kA3, kF2, 0, kG2, kB3
    dw kC2, 0, kF2, kA3, kE2, kB3, kC2, 0
    ASSERT @ - StrawReply == 8 + 12 * 4

Hoist:
    REDEF TEMPO EQU 15
    PIZZ F3,2, A3,3, C4,1, F4,2
    PIZZ D4,3, F3,2, C4,3
    PIZZ Bb2,2, F3,3, A3,1, G3,2
    PIZZ C3,2, E4,1, D4,1, C4,4
    PIZZ A3,3, D4,2, F4,1, A4,2
    PIZZ G4,1, E4,2, C4,1, G3,4
    PIZZ F3,2, G3,2, Bb3,1, C4,3
    PIZZ E3,4, C4,4
    PIZZ F3,2, A3,3, C4,1, F4,2
    PIZZ A4,2, G4,1, F4,2, D4,3
    PIZZ C3,3, C4,1, E4,1, G4,3
    PIZZ F4,3, F3,5
    db 0

HoistReply:
    db 4 * TEMPO
    db LOW(kC3), LOW(kF3), LOW(kA3), LOW(kC4), LOW(kF4), LOW(kA4), LOW(kC5)
    dw kF2, kC3, 0, kA3, kBb2, 0, kC3, 0
    dw kD3, kA3, 0, kE3, kF2, 0, kE2, kG3
    dw kF2, kC3, kD3, 0, kC3, kG3, kF2, 0
    ASSERT @ - HoistReply == 8 + 12 * 4

Eddy:
    REDEF TEMPO EQU 17
    PIZZ D3,3, F3,2, C4,3
    PIZZ A3,2, F4,2, E4,1, D4,3
    PIZZ G3,3, Bb3,2, F4,3
    PIZZ E4,2, C4,1, G3,5
    PIZZ F3,2, A3,1, C4,3, D4,2
    PIZZ E3,3, C4,2, Bb3,3
    PIZZ D3,2, F3,2, A3,1, D4,3
    PIZZ A2,4, Cs4,4
    PIZZ D3,3, F3,2, C4,3
    PIZZ A3,1, D4,1, F4,2, A4,4
    PIZZ Bb3,3, A3,3, F3,2
    PIZZ D4,3, D3,5
    db 0

EddyReply:
    db 4 * TEMPO
    db LOW(kD3), LOW(kF3), LOW(kA3), LOW(kD4), LOW(kF4), LOW(kA4), LOW(kD5)
    dw kD2, 0, kA2, 0, kG2, kD3, 0, kC3
    dw kF2, kA3, kE3, 0, kD2, kA3, kA2, 0
    dw kD3, 0, kF2, kA3, kBb2, 0, kD3, 0
    ASSERT @ - EddyReply == 8 + 12 * 4

Cable:
    REDEF TEMPO EQU 18
    PIZZ A3,3, E4,1, Cs5,3, B4,1
    PIZZ A4,3, Cs4,1, E4,4
    PIZZ Fs3,2, A3,1, E4,2, Cs4,3
    PIZZ B3,3, G3,1, E3,4
    PIZZ D3,2, A3,2, B3,1, Fs4,3
    PIZZ E4,1, D4,2, A3,5
    PIZZ E3,2, B3,2, E4,3, Fs4,1
    PIZZ G4,3, B3,5
    PIZZ A3,3, E4,1, Cs5,3, B4,1
    PIZZ A4,2, E4,2, D4,1, B3,3
    PIZZ D4,3, B3,1, E3,2, E4,2
    PIZZ A4,2, A3,6
    db 0

CableReply:
    db 4 * TEMPO
    db LOW(kE3), LOW(kFs3), LOW(kA3), LOW(kE4), LOW(kFs4), LOW(kA4), LOW(kE5)
    dw kA2, 0, kCs3, kE3, kFs2, 0, kE2, 0
    dw kD3, kA3, 0, kB3, kE3, 0, kG2, 0
    dw kA2, kE3, 0, kA3, kE3, kB3, kA2, 0
    ASSERT @ - CableReply == 8 + 12 * 4

Semaphore:
    REDEF TEMPO EQU 14
    PIZZ D3,3, A3,3, Fs4,2
    PIZZ D4,3, A3,2, E4,3
    PIZZ B2,3, Fs3,1, D4,2, B3,2
    PIZZ A2,2, E3,2, Cs4,4
    PIZZ G3,3, B3,1, D4,3, Fs4,1
    PIZZ E4,2, A3,1, B3,2, G3,3
    PIZZ D3,3, A3,3, D4,2
    PIZZ Fs4,2, E4,2, Cs4,4
    PIZZ D3,3, A3,3, Fs4,2
    PIZZ D4,1, E4,2, A4,1, B4,2, Fs4,2
    PIZZ A3,3, B3,2, A3,1, E3,2
    PIZZ D4,3, D3,5
    db 0

SemaphoreReply:
    db 4 * TEMPO
    db LOW(kD3), LOW(kFs3), LOW(kA3), LOW(kD4), LOW(kFs4), LOW(kA4), LOW(kD5)
    dw kD2, kA2, 0, kFs3, kB2, 0, kA2, kE3
    dw kG2, 0, kE2, 0, kD3, kA2, 0, kA3
    dw kD2, 0, kA2, kD3, kA2, 0, kD3, 0
    ASSERT @ - SemaphoreReply == 8 + 12 * 4

Junction:
    REDEF TEMPO EQU 13
    PIZZ E3,2, B3,1, E4,2, D4,3
    PIZZ E3,3, G3,2, B3,1, A3,2
    PIZZ C3,2, G3,1, E4,2, D4,3
    PIZZ B2,2, Fs3,2, A3,1, B3,3
    PIZZ E3,2, B3,3, Fs4,1, G4,2
    PIZZ C4,3, B3,2, E3,3
    PIZZ D3,2, A3,1, D4,2, Fs4,1, E4,2
    PIZZ B2,3, B3,1, Fs4,4
    PIZZ E3,2, B3,1, E4,2, D4,3
    PIZZ G3,3, D4,2, B4,1, G4,2
    PIZZ Fs4,1, D4,2, B3,1, A3,1, Fs3,3
    PIZZ E4,3, E3,5
    db 0

JunctionReply:
    db 4 * TEMPO
    db LOW(kE3), LOW(kG3), LOW(kB3), LOW(kE4), LOW(kG4), LOW(kB4), LOW(kE5)
    dw kE2, kB2, 0, kG3, kC3, kG2, kB2, 0
    dw kE2, 0, kC3, kE3, kD3, kA2, kB2, 0
    dw kE3, kG3, 0, kB3, kB2, 0, kE2, 0
    ASSERT @ - JunctionReply == 8 + 12 * 4

Airship:
    REDEF TEMPO EQU 17
    PIZZ G3,3, D4,3, A4,2
    PIZZ B3,3, D4,1, B4,2, G4,2
    PIZZ A3,3, C4,2, E4,3
    PIZZ G3,2, A3,2, D4,4
    PIZZ E3,2, G3,1, B3,1, D4,4
    PIZZ D4,2, B3,2, G3,1, E3,3
    PIZZ A3,3, C4,2, E4,1, G4,2
    PIZZ D4,3, A3,5
    PIZZ G3,3, D4,3, A4,2
    PIZZ B4,1, A4,2, G4,1, E4,4
    PIZZ C4,3, B3,1, G3,2, D4,2
    PIZZ G4,3, G3,5
    db 0

AirshipReply:
    db 4 * TEMPO
    db LOW(kD3), LOW(kG3), LOW(kB3), LOW(kD4), LOW(kG4), LOW(kB4), LOW(kD5)
    dw kG2, 0, kB2, kD3, kA2, kE3, 0, kD3
    dw kE2, 0, kB2, 0, kA2, kE3, kD3, 0
    dw kG2, 0, kE3, kG3, kC3, 0, kG2, 0
    ASSERT @ - AirshipReply == 8 + 12 * 4

Sounding:
    REDEF TEMPO EQU 16
    PIZZ C3,4, G3,1, Eb4,3
    PIZZ Bb3,3, C4,2, G3,3
    PIZZ Ab3,2, G3,1, Eb3,2, C3,3
    PIZZ Bb2,4, F3,4
    PIZZ C3,3, Eb3,2, G3,3
    PIZZ F4,2, C4,2, Ab3,2, G3,2
    PIZZ F3,3, C4,1, Eb4,1, F4,3
    PIZZ G3,3, B3,5
    PIZZ C3,4, G3,1, Eb4,3
    PIZZ D4,2, C4,1, G3,2, Bb3,3
    PIZZ Ab3,3, F3,1, D3,2, G3,2
    PIZZ C4,3, C3,5
    db 0

SoundingReply:
    db 4 * TEMPO
    db LOW(kC3), LOW(kEb3), LOW(kG3), LOW(kC4), LOW(kEb4), LOW(kG4), LOW(kC5)
    dw kC2, 0, kBb2, 0, kAb2, kEb3, kBb2, 0
    dw kC3, kG2, kF2, 0, kF3, 0, kG2, kB2
    dw kC2, 0, kG2, 0, kF2, kG2, kC2, 0
    ASSERT @ - SoundingReply == 8 + 12 * 4

Cup:
    REDEF TEMPO EQU 14
    PIZZ C3,3, G3,1, E4,2, G4,2
    PIZZ C5,2, A4,1, G4,3, E4,2
    PIZZ F3,3, C4,1, A4,3, G4,1
    PIZZ D4,2, E4,2, G3,4
    PIZZ A2,2, E3,2, C4,1, D4,1, E4,2
    PIZZ F3,3, A3,2, D4,1, F4,2
    PIZZ C3,2, G3,1, E4,1, G4,2, B4,2
    PIZZ D4,3, G3,5
    PIZZ C3,3, G3,1, E4,2, G4,2
    PIZZ C5,2, G4,1, F4,2, E4,3
    PIZZ D4,2, F4,2, B3,1, D4,1, G4,2
    PIZZ C5,3, C4,5
    db 0

CupReply:
    db 4 * TEMPO
    db LOW(kC3), LOW(kE3), LOW(kG3), LOW(kC4), LOW(kE4), LOW(kG4), LOW(kC5)
    dw kC2, kG2, kE3, 0, kF2, kC3, kG2, 0
    dw kA2, kE3, kF2, 0, kC3, kE3, kG2, kB3
    dw kC2, 0, kC3, kG3, kG2, 0, kC3, 0
    ASSERT @ - CupReply == 8 + 12 * 4

PURGE PIZZ
