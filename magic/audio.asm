; Use the first pulse for movement, second for the chain melody and
; channel four for impact. No sound cue is the only warning.
InitSound:
    xor a
    ldh [rNR52],a
    ld a,$80
    ldh [rNR52],a
    ld a,$77
    ldh [rNR50],a
    ld a,$ff
    ldh [rNR51],a
    ret

JumpSound:
    ld a,$16
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$72
    ldh [rNR12],a
    ld a,$49
    ldh [rNR13],a
    ld a,$86
    ldh [rNR14],a
    ret

CastSound:
    ld a,$2d
    ldh [rNR10],a
    ld a,$40
    ldh [rNR11],a
    ld a,$61
    ldh [rNR12],a
    ld a,$7a
    ldh [rNR13],a
    ld a,$87
    ldh [rNR14],a
    ret

SealSound:
    ld hl,IceNote
    ld b,$82
    jr Chime

HurtSound:
    call sfx_hurt
    ld a,$2b
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$b2
    ldh [rNR12],a
    ld a,$20
    ldh [rNR13],a
    ld a,$85
    ldh [rNR14],a
    ret

PopSound:
    ld a,$81
    ldh [rNR42],a
    ld a,$31
    ldh [rNR43],a
    ld a,$80
    ldh [rNR44],a
    ld a,[wCombo]
    dec a
    add a
    ld c,a
    ld b,0
    ld hl,Chord
    add hl,bc
    ld b,$c2
Chime:
    ld a,$80
    ldh [rNR21],a
    ld a,b
    ldh [rNR22],a
    ld a,[hli]
    ldh [rNR23],a
    ld a,[hl]
    or $80
    ldh [rNR24],a
    ret

Fanfare:
    ld a,1
    ld [wNote],a
    ld [wNoteTime],a
Music:
    ld hl,wNoteTime
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret nz
    ld a,[wNote]
    cp 7
    ret z
    ld [hl],7
    ld hl,wNote
    inc [hl]
    dec a
    add a
    ld c,a
    ld b,0
    ld hl,ClearNotes
    add hl,bc
    ld b,$a2
    jr Chime

IceNote: dw 1923
Chord: dw 1547, 1650, 1714, 1767, 1798, 1849, 1881
ClearNotes: dw 1714, 1798, 1849, 1881, 1849, 1923
