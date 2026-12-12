; An original single-voice pizzicato in twelve bars per venue. The melody
; pauses on the gate and during a retry. It never takes a pulse or noise
; channel away from the hop, current warning, precision bell or resolution.
; Each entry contains the delay to the next note and a channel-three period.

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
    ret

Music:
    ld a, [wMode]
    and a
    jr z, .play
    ldh a, [$ff1a]
    bit 7, a
    ret z
    xor a
    ldh [$ff1c], a
    ldh [$ff1a], a
    ld [wPluck], a
    ret
.play:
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
    ; A two-frame attack followed by two short decay steps. During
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
    ld a, 6
    ld b, $20
.noteOn:
    ld [wPluck], a
    ld a, $80
    ldh [$ff1a], a
    ld a, c
    cp 21
    ld a, 256 - 33
    jr c, .short
    ld a, 256 - 47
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
    db $57,$89,$98,$77,$67,$88,$76,$55,$43,$21,$00,$11,$21,$11,$22,$34
Steel:
    db $57,$99,$75,$45,$67,$87,$64,$34,$54,$21,$23,$43,$21,$01,$24,$55
Glass:
    db $56,$78,$89,$99,$99,$88,$87,$65,$43,$21,$10,$00,$00,$11,$12,$34

; 2048 minus round(65536 / target Hz).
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
PURGE PIZZ
