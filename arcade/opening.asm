; The two full-screen masters are shown exactly once, on power-up.
; Enter in ROM0, LCD off, bank 7 mapped. Leave with the display off.
; Either plate can be skipped. The selector requires a fresh neutral pad.
MACRO SHOW_CARD
    xor a
    ldh [rVBK],a
    ld a,$80
    ldh [$ff68],a
    ld hl,\1Colors
    ld b,64
.colors\@:
    ld a,[hl+]
    ldh [$ff69],a
    dec b
    jr nz,.colors\@
    ld hl,\1Tiles
    ld de,$8000
    ld b,(\1End-\1Tiles) / 16 - 1
    ; At most 128 blocks per general-purpose video DMA.
    ld a,b
    bit 7,a
    jr z,.last\@
    ld b,127
    call VideoCopy
    ld hl,\1Tiles+2048
    ld de,$8800
    ld a,(\1End-\1Tiles) / 16 - 1
    and 127
.last\@:
    ld b,a
    call VideoCopy
    ld hl,\1Map
    ld de,$9800
    ld b,35
    call VideoCopy
    ld a,1
    ldh [rVBK],a
    ld hl,\1Attrs
    ld de,$9800
    ld b,35
    call VideoCopy
    xor a
    ldh [rVBK],a
    ld a,$91
    ldh [rLCDC],a
ENDM

Opening:
    ld a,1
    ldh [hArcadeChoice],a
    call input_update
    SHOW_CARD Dedication
    ld c,138
.gift:
    call WaitBlank
    call input_update
    ld a,[input_pressed]
    and %10010000
    jr nz,.skip
    dec c
    jr nz,.gift
.skip:
    xor a
    ldh [rLCDC],a
ShowTitle:
    SHOW_CARD Title
    ld a,$80
    ldh [$ff26],a
    ld a,$66
    ldh [$ff24],a
    ld a,$33
    ldh [$ff25],a
    ld c,156
.title:
    call WaitBlank
    call input_update
    ld a,[input_pressed]
    and %10110000
    jr nz,.done
    ld a,c
    and a
    jr z,.title
    call StationID
    dec c
    jr .title
.done:
    and $20
    ldh [sTarget],a
    xor a
    ldh [rLCDC],a
    ret

; Three notes, then the quieter answering chime. Pulse 1 has the bell
; and pulse 2 the short supporting interval. All pitches are native APU.
StationID:
    ld a,c
    cp 156
    ld hl,.first
    jr z,.chord
    cp 147
    ld hl,.second
    jr z,.chord
    cp 138
    ld hl,.third
    jr z,.chord
    cp 118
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
