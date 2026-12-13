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
    ld a,7
    ld [wVoiceHold],a
    ld a,$16
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$62
    ldh [rNR12],a
    ld a,$39
    ldh [rNR13],a
    ld a,$86
    ldh [rNR14],a
    ret

; A short, low brush only on firm landings. Keep the impact channel
; clear for damage or a chain, including when the floor catches a fall.
LandSound:
    ld a,[wChimeHold]
    and a
    ret nz
    ld a,$31
    ldh [rNR42],a
    ld a,$54
    ldh [rNR43],a
    ld a,$80
    ldh [rNR44],a
    ret

CastSound:
    ld a,[wVoiceHold]
    and a
    ret nz
    ld a,$1d
    ldh [rNR10],a
    ld a,$40
    ldh [rNR11],a
    ld a,$41
    ldh [rNR12],a
    ld a,$37
    ldh [rNR13],a
    ld a,$87
    ldh [rNR14],a
    ret

SealSound:
    ld a,[wChimeHold]
    and a
    ret nz
    ld a,6
    ld [wChimeHold],a
    ld hl,wGlassStep
    ld a,[hl]
    inc [hl]
    and 3
    add 7
    call AreaPitch
    ld b,$71
    jp Chime

HurtSound:
    ld a,12
    ld [wVoiceHold],a
    ld [wChimeHold],a
    ld a,$92
    ldh [rNR42],a
    ld a,$45
    ldh [rNR43],a
    ld a,$80
    ldh [rNR44],a
    ld a,$2b
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$a2
    ldh [rNR12],a
    ld a,$20
    ldh [rNR13],a
    ld a,$85
    ldh [rNR14],a
    ret

; Concurrent bursts used to overwrite one another in the same frame.
; The first sounds immediately. Roll any others three frames apart.
PopSound:
    ld a,[wPopGap]
    and a
    ret nz
    ld a,[wCombo]
PopNote:
    ld [wLastPop],a
    ld a,3
    ld [wPopGap],a
    ld a,8
    ld [wChimeHold],a
    ld a,$61
    ldh [rNR42],a
    ld a,$33
    ldh [rNR43],a
    ld a,$80
    ldh [rNR44],a
    ld a,[wLastPop]
    cp 4
    jr c,.solo
    ; The crown gets a lower answering voice, unless Donut is jumping.
    ld a,[wVoiceHold]
    and a
    jr nz,.solo
    ld a,5
    ld [wVoiceHold],a
    ld a,[wLastPop]
    add 7
    call AreaPitch
    xor a
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$52
    ldh [rNR12],a
    ld a,[hli]
    ldh [rNR13],a
    ld a,[hl]
    or $80
    ldh [rNR14],a
.solo:
    ld a,[wLastPop]
    dec a
    call AreaPitch
    ld b,$92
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
    ld hl,wVoiceHold
    call CountDown
    ld hl,wChimeHold
    call CountDown
    ld hl,wPopGap
    ld a,[hl]
    and a
    jr z,.card
    dec [hl]
    jr nz,.card
    ld a,[wLastPop]
    ld hl,wCombo
    cp [hl]
    jr nc,.card
    inc a
    call PopNote
.card:
    ld hl,wNoteTime
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret nz
    ld a,[wStage]
    cp ROOM_COUNT-1
    ld de,ClearNotes
    ld b,7
    jr nz,.play
    ld de,FinalNotes
    ld b,13
.play:
    ld a,[wNote]
    cp b
    ret z
    ld [hl],7
    ld hl,wNote
    inc [hl]
    dec a
    add a
    ld c,a
    ld b,0
    ld h,d
    ld l,e
    add hl,bc
    ld b,$72
    jr Chime

; One row per region. Seven links, four glints, four duet pitches.
; A pulse sounds one octave above the wave at the same timer period.
AreaPitch:
    ld c,a
    ld a,[wTimbre]
    swap a
    add c
    ld c,a
    ld b,0
    ld hl,Harmonies
    add hl,bc
    ld a,[hl]
PulsePitch:
    sub mC3
    add a
    ld c,a
    ld b,0
    ld hl,Pitches
    add hl,bc
    ret

Harmonies:
    db mC3,mE3,mG3,mA3,mC4,mE4,mG4, mC4,mG3,mE4,mC4, mC3,mE3,mG3,mC4,0
    db mC3,mF3,mA3,mC4,mD4,mF4,mA4, mA3,mC4,mF4,mD4, mF3,mA3,mC4,mF4,0
    db mD3,mF3,mA3,mC4,mD4,mF4,mA4, mD4,mA3,mF4,mD4, mF3,mD3,mA3,mD4,0
    db mE3,mG3,mB3,mD4,mE4,mG4,mB4, mE4,mB3,mG4,mE4, mG3,mE3,mB3,mE4,0
    db mC3,mE3,mA3,mB3,mC4,mE4,mA4, mE4,mA3,mC4,mB3, mE3,mA3,mC4,mE4,0
    db mC3,mE3,mG3,mC4,mE4,mG4,mC5, mC4,mE4,mG4,mE4, mE3,mG3,mC4,mE4,0
.end:
    ASSERT .end-Harmonies == 6*16

ClearNotes: dw 1714, 1798, 1849, 1881, 1849, 1923
FinalNotes: dw 1714, 1798, 1849, 1881, 1849, 1923
            dw 1899, 1860, 1825, 1881, 1915, 1923
