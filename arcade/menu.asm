; Idle counter for the highlighted seal, Surge crystal or gate. Reset
; with the rest of the overlay. No gameplay RAM or sprite slots used.
SECTION "Badge clock", HRAM[$ffef]
hBadgeClock: ds 1

SECTION "Arcade menu", ROM0
Menu:
    ld a,MENU_ART
    ld [$2000],a
    ldh a,[hArcadeChoice]
    and a
    jr nz,.load
    call Opening
    jr .load
.title:
    call WaitBlank
    xor a
    ldh [rLCDC],a
    call ShowTitle
.load:
    call LoadSaves
    xor a
    ldh [$ff26],a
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
    ld b,127
    call VideoCopy
    ld hl,MenuTiles+2048
    ld de,$8800
    ld b,(MenuMap-MenuTiles)/16-129
    call VideoCopy
    ld hl,MenuMap
    ld de,$9800
    ld b,35
    call VideoCopy
    call Highlight
    ld a,48
    ldh [hBadgeClock],a
    FOR N, 3
        ld hl,sMagic+16*N+1
        ld de,hArcadeBest+3*N
        REPT 3
            ld a,[hl+]
            ld [de],a
            inc e
        ENDR
        ld hl,sMagic+16*N
        ld a,[hl]
        ld de,$9800+(5+N*3)*32+3
        ld c,112+3*N
        call Progress
        ld hl,hArcadeBest + (N + 1) * ARCADE_SCORE_BYTES - 1
        ld de,$9800 + (5 + N * 3) * 32 + 12
        call Packed
    ENDR
    call CountAwards
    ldh a,[sAwards]
    add '0'
    ld [$9800+16*32+15],a
    ldh a,[sTarget]
    and a
    jp nz,Awards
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
    bit 6,a
    jp nz,Awards
    bit 5,a
    jp nz,.title
    and %10010000
    jp nz,MapScreen
    ldh a,[input_pressed]
    and %00001001
    jr nz,.down
    ldh a,[input_pressed]
    and %00000110
    jr nz,.up
    call Shine
    jr .loop
.up:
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
    xor a
    ldh [hBadgeClock],a
    call Rest
    call Click
    jp .loop
; The names stay in place. Only the two text colors and the cursor change.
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

Progress:
    and a
    ret z
    cp $ff
    jr z,.won
    ld b,a
    ld a,c
    REPT 3
        ld [de],a
        inc de
        inc a
    ENDR
    ld a,b
    cp 10
    jr c,.one
    add 6
.one:
    jp Pair
.won:
    ld a,176
    REPT 4
        ld [de],a
        inc de
        inc a
    ENDR
    ret

; The badge has a 104-frame rest pose and three moving poses of eight
; frames each. On a new selection, settle the old badge immediately.
Shine:
    ld hl,hBadgeClock
    inc [hl]
    ld a,[hl]
    and 127
    ret z
    cp 32
    jr z,Rest
    ret nc
    ld b,a
    and 7
    ret nz
    ld hl,BadgeMotion
    ld de,3*64
    ldh a,[hArcadeChoice]
    dec a
    jr z,.pose
    add hl,de
    dec a
    jr z,.pose
    add hl,de
.pose:
    ld a,b
    sub 8
    add a
    add a
    add a
    ld e,a
    add hl,de
    ldh a,[hArcadeChoice]
    dec a
    rrca
    rrca
    ld e,a
    ld d,$86
    ld b,3
    jp VideoCopy

Rest:
    ld hl,MenuTiles+96*16
    ld de,$8600
    ld b,11
    jp VideoCopy

Click:
    ldh a,[hArcadeChoice]
    add a
    ld e,a
    ld d,0
    ld hl,.notes-2
    add hl,de
    ; End pulse 2 after one eighth second even if the player leaves
    ; the selector idle. The envelope reaches zero just before it stops.
    ld a,$a0
    ldh [$ff16],a
    ld a,$71
    ldh [$ff17],a
    ld a,[hl+]
    ldh [$ff18],a
    ld a,[hl]
    ldh [$ff19],a
    ret
.notes:
    dw $c000+1798,$c000+1858,$c000+1881

Packed:
    REPT ARCADE_SCORE_BYTES
        ld a,[hl-]
        call Pair
    ENDR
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

INCLUDE "arcade/opening.asm"
INCLUDE "arcade/pages.asm"
SECTION "Menu art", ROMX, BANK[MENU_ART], ALIGN[4]
INCLUDE "build/arcade/menu.inc"
ASSERT MenuMap - MenuTiles <= 4096 && LOW(MenuMap) % 16 == 0
ASSERT LOW(BadgeMotion) % 16 == 0 && DedicationColors-BadgeMotion == 9*64
