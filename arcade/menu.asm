SECTION "Arcade menu", ROM0
Menu:
    ld a,MENU_ART
    ld [$2000],a
    ld a,$80
    ldh [$ff26],a
    ld a,$66
    ldh [$ff24],a
    ld a,$ff
    ldh [$ff25],a
    ld a,$80
    ldh [$ff68],a
    ld hl,MenuColors
    ld b,64
.pal:
    ld a,[hl+]
    ldh [$ff69],a
    dec b
    jr nz,.pal
    ld hl,MenuTiles
    ld de,$8000
    ld b,(MenuMap-MenuTiles)/16-1
    call VideoCopy
    ld hl,MenuMap
    ld de,$9800
    ld b,35
    call VideoCopy
    call Highlight
    ld hl,hArcadeBest+1
    ld de,$9800+5*32+14
    call Packed
    ld hl,hArcadeBest+3
    ld de,$9800+8*32+14
    call Packed
    ldh a,[hArcadeBest+4]
    ld l,a
    ldh a,[hArcadeBest+5]
    ld h,a
    ld de,$9800+11*32+14
    FOR N,0,4
        ld bc,-(10 ** (3-N))
        call DecimalDigit
    ENDR
    ld a,'0'
    ld [de],a
    ld a,$91
    ldh [rLCDC],a
    ; Select may still be held after leaving a game. Discard every held
    ; direction and action until the whole pad is up, including cold boot.
.enter:
    call WaitBlank
    call input_update
    and a
    jr nz,.enter
    inc a
    ldh [hArcadeReady],a
.loop:
    call WaitBlank
    call input_update
    ldh a,[input_pressed]
    and %10010000
    jr nz,.choose
    ldh a,[input_pressed]
    and %00001001
    jr nz,.down
    ldh a,[input_pressed]
    and %00000110
    jr z,.loop
    ldh a,[hArcadeChoice]
    dec a
    jr nz,.update
    ld a,3
    jr .update
.down:
    ldh a,[hArcadeChoice]
    inc a
    cp 4
    jr nz,.update
    ld a,1
.update:
    ldh [hArcadeChoice],a
    call Highlight
    call Click
    jr .loop
.choose:
    xor a
    ldh [hArcadeReady],a
    ; Give immediate confirmation even if the player rests on a button.
    ld a,$80+3*8
    ldh [$ff68],a
    ld hl,PressedColors
    ld b,16
.pressed:
    ld a,[hl+]
    ldh [$ff69],a
    dec b
    jr nz,.pressed
    call Click
.release:
    call WaitBlank
    call input_update
    and a
    jr nz,.release
    jp Launch

; Only the attributes change on selection. No LCD disable or OAM required.
Highlight:
    ldh a,[hArcadeChoice]
    ld hl,MenuAttributes
    ld de,576
    dec a
    jr z,.set
    add hl,de
    dec a
    jr z,.set
    add hl,de
.set:
    ld a,1
    ldh [rVBK],a
    ld de,$9800
    ld b,35
    call VideoCopy
    xor a
    ldh [rVBK],a
    ret

Click:
    ldh a,[hArcadeChoice]
    add a
    ld e,a
    ld d,0
    ld hl,.notes-2
    add hl,de
    ld a,$80
    ldh [$ff16],a
    ld a,$71
    ldh [$ff17],a
    ld a,[hl+]
    ldh [$ff18],a
    ld a,[hl]
    ldh [$ff19],a
    ret
.notes:
    dw $8000+1798,$8000+1858,$8000+1881

Packed:
    ld a,[hl-]
    call Pair
    ld a,[hl]
    call Pair
    ld a,'0'
    ld [de],a
    ret
Pair:
    ld b,a
    swap a
    and 15
    add '0'
    ld [de],a
    inc de
    ld a,b
    and 15
    add '0'
    ld [de],a
    inc de
    ret

DecimalDigit:
    ld a,'0'-1
.count:
    inc a
    add hl,bc
    jr c,.count
    ld [de],a
    inc de
    ld a,l
    sub c
    ld l,a
    ld a,h
    sbc b
    ld h,a
    ret

SECTION "Menu art", ROMX, BANK[MENU_ART], ALIGN[4]
INCLUDE "build/arcade/menu.inc"
ASSERT MenuMap - MenuTiles <= 2048 && LOW(MenuMap) % 16 == 0
