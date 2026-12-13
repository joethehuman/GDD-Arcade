; The dedication still runs only once per cold boot.
DEF SIGNATURE_START EQU 156
DEF SIGNATURE_ANSWER EQU 118
SECTION "Opening", ROM0
Opening:
    ld a,1
    ldh [hArcadeChoice],a
    call input_update
    OPEN_PAGE Dedication
    call ShowPage
    ld c,138
.gift:
    call PageKey
    and $90
    jr nz,.show
    dec c
    jr nz,.gift
.show:
    OPEN_PAGE Title
    call ShowPage
    ld c,SIGNATURE_START
    jr TitleLoop

; Returning to the title skips the cold boot signature.
MenuTitle:
    call BackSound
    OPEN_PAGE Title
    call ShowPage
    ld c,0
TitleLoop:
    xor a
    ldh [hPageClock],a
.loop:
    call PageKey
    and $b0
    jr nz,.choose
    ld a,c
    and a
    jr z,.shine
    call StationID
    dec c
.shine:
    ld hl,hPageClock
    inc [hl]
    ld a,[hl]
    and 127
    cp 25
    jr nc,.loop
    and 3
    jr nz,.loop
    ld a,[hl]
    and 28
    cp 24
    jr nz,.pose
    xor a
.pose:
    add a
    add a
    add a
    ld e,a
    ld d,0
    ld hl,CrownLight
    add hl,de
    ld de,$8000+Tiara*16
    ld b,1
    call VideoCopy
    jr .loop
.choose:
    and $20
    ldh [sTarget],a
    call MenuSound
    call ConfirmSound
    ldh a,[sTarget]
    and a
    jp nz,Awards
    jp Picker

MenuSound:
    xor a
    ldh [$ff26],a
    ld a,$80
    ldh [$ff26],a
    ld a,$66
    ldh [$ff24],a
    ld a,$ff
    ldh [$ff25],a
    ret

; Three notes, then the quieter answering chime. Pulse 1 has the bell
; and pulse 2 the short supporting interval. All pitches are native APU.
StationID:
    ld a,c
    cp SIGNATURE_START
    ld hl,.first
    jr z,.chord
    cp 147
    ld hl,.second
    jr z,.chord
    cp 138
    ld hl,.third
    jr z,.chord
    cp SIGNATURE_ANSWER
    ret nz
    ld hl,.answer
.chord:
    xor a
    ldh [$ff10],a
    ld a,$40
    ldh [$ff11],a
    ld a,[hl+]
    ldh [$ff12],a
    ld a,[hl+]
    ldh [$ff13],a
    ld a,[hl+]
    ldh [$ff14],a
    ld a,$80
    ldh [$ff16],a
    ld a,[hl+]
    ldh [$ff17],a
    ld a,[hl+]
    ldh [$ff18],a
    ld a,[hl]
    ldh [$ff19],a
    ret

.first:
    db $82
    dw $8000+1849 ; E5
    db $52
    dw $8000+1253 ; E3
.second:
    db $82
    dw $8000+1899 ; A5
    db $52
    dw $8000+1452 ; A3
.third:
    db $84
    dw $8000+1930 ; C#6
    db $65
    dw $8000+1650 ; E4
.answer:
    db $43
    dw $8000+1899
    db $44
    dw $8000+1750 ; A4
