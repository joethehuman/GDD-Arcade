; Only the brightest ink in the room's accent ramp can change. The
; palette transfer is two bytes during VBlank. The direct card also
; selects Mongo’s object inks in place of the active janitor.
; Raise the lanterns with a pop. Decay over 16 steps or the closing leap.
LightRoom:
IF !DEF(COLLECTION)
    ; Only the direct game's scorecard uses Mongo's little portrait.
    ; During play its palette slot gives the janitor a cold white face.
    ld hl,ObjColors+3*8
    ld a,[wMode]
    cp RESULTS
    jr nz,.ink3
    ld hl,MongoColors
.ink3:
    ld a,$80+3*8
    ldh [rOBPI],a
    REPT 8
        ld a,[hli]
        ldh [rOBPD],a
    ENDR
ENDC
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

    ; Best in Show. The two gallery boxes answer each other during the
    ; usual 37-frame clear. A pending lightning restore owns the blank
    ; instead of LightRoom, so leave four frames before the first cue.
    ld a,[wMode]
    cp CELEBRATE
    ret nz
    ld a,[wStage]
    cp ROOM_COUNT-1
    ret nz
    ld a,[wCountdown]
    ld hl,BoxLeftCheer
    cp 33
    jr z,.left
    ld hl,BoxRightCheer
    cp 27
    jr z,.right
    ld hl,BoxLeftRest
    cp 17
    jr z,.left
    ld hl,BoxRightRest
    cp 11
    ret nz
.right:
    ROW $9830,4
    ROW $9850,4
    ROW $9870,4
    ret
.left:
    ROW $9820,4
    ROW $9840,4
    ROW $9860,4
    ret
Lanterns:
    INCBIN "build/magic/lamps.pal"
.end:
    ASSERT .end - Lanterns == ROOM_COUNT * 24

IF !DEF(COLLECTION)
MongoColors: INCBIN "build/magic/mongo.pal"
ENDC
