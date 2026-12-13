; Only the brightest ink in the room's accent ramp can change. The
; transfer is two bytes during VBlank, with no writes on the scorecard.
; Raise the lanterns with a pop. Decay over 16 steps or the closing leap.
LightRoom:
    ld a,[wMode]
    cp RESULTS
    ret z
    cp PAUSED
    ret z
    ld a,[wStage]
    ld h,0
    ld l,a
    add hl,hl
    ld e,l
    ld d,h
    add hl,hl
    add hl,de
    add hl,hl
    add hl,hl ; 24 bytes per room
    ld de,Lanterns
    add hl,de
    ld a,[wFrame]
    swap a
    and 7
    ld e,a
    ld a,[wCombo]
    cp 2
    jr c,.ink
    srl a
    ld b,a
    ld a,[wMode]
    cp CELEBRATE
    jr z,.clear
    ld a,[wComboTime]
    ld c,a
    ld a,CHAIN_WINDOW
    sub c
    jr .age
.clear:
    ld a,[wCountdown]
    ld c,a
    ld a,37
    sub c
.age:
    cp 16
    jr nc,.ink
    srl a
    srl a
    ld c,a
    ld a,b
    sub c
    jr c,.ink
    add 8
    ld e,a
.ink:
    sla e
    ld d,0
    add hl,de
    ld a,$80+62
    ldh [rBGPI],a
    ld a,[hli]
    ldh [rBGPD],a
    ld a,[hl]
    ldh [rBGPD],a
    ret
Lanterns:
    INCBIN "build/magic/lamps.pal"
.end:
    ASSERT .end - Lanterns == ROOM_COUNT * 24
