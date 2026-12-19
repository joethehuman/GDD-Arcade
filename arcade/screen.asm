; Two complete menu screens, with independent tile patterns and map pages.
; Paint the next screen while the old one is still visible. LCDC.3 switches
; the map at the same blank that installs the palette. Never blank the LCD
; between the title, game list, maps and trophies.
DEF Plane EQU $c000
DEF Ink   EQU Plane + 18*32
DEF Theme EQU Ink + 18*32

SECTION "Menu display", HRAM
hPage: ds 1              ; 0 = $9800 / bank 0, 8 = $9c00 / bank 1
hPageClock: ds 1
hFresh: ds 1             ; one-based trophy for the next visit to the shelf
hChime: ds 1             ; nonblocking picker or trophy melody
hResult:: ds 1           ; number earned during this attempt, including gates
hUnread: ds 1            ; stars are independent of the verified game slots
hPrizes: ds 18           ; one-based IDs in award order, newest at the end
hRepeat: ds 1            ; D-pad delay, or neutral-input flag on ending pages

SECTION "Menu video", ROM0
; Use the crown and cut rules from the signed card font. A single
; palette and map pair replace either unsigned page in one VBlank.
; The launcher and the games never put unsigned tiles above $8fff.
CrownPage:
    ld a,BANK(CrownMap)
    ld [$2000],a
    xor a
    ldh [rVBK],a
    ld hl,CrownMap
    ld de,$9c00
    ld b,35
    call VideoCopy
    ld a,1
    ldh [rVBK],a
    ld hl,CrownAttrs
    ld b,35
    call VideoCopy
    ld a,$80
    ldh [$ff68],a
    ld hl,CrownGold
    REPT 8
        ld a,[hl+]
        ldh [$ff69],a
    ENDR
    ld a,$89
    ldh [rLCDC],a
    xor a
    ldh [rVBK],a
    ret

PUSHS
SECTION "Arcade curtain", ROMX, BANK[13], ALIGN[4]
CrownMap:
    ds 7*32+5,0
    db 1,0,0,0,24,25,0,0,0,1
    ds 32-15+2,0
    db 2,94,91,91,95,1,0,26,27,0,1,94,91,91,95,2
    ds 32-18+5,0
    db 1,0,0,0,28,29,0,0,0,1
    ds 32-15+8*32,0
CrownAttrs:
    ASSERT @ - CrownMap == 576
    ds 576,0
CrownGold:
    dw $1042,$2d11,$2aff,$5fbf
    ds 8,0 ; keep the following trophy title DMA-aligned
POPS

; Prepare GDMA before waiting. A full 128 blocks take 4096 dots.
; After WaitBlank only the start register must be written. Never
; change either bank while a transfer is running.
BootTiles::
    ld [$2000],a
    ld a,h
    ldh [$ff51],a
    ld a,l
    ldh [$ff52],a
    ld a,d
    ldh [$ff53],a
    ld a,e
    ldh [$ff54],a
    call ArcadeSelect
    jp z,ArcadeExit
    call WaitBlank
    ld a,b
    ldh [$ff55],a
    ldh a,[hArcadeGame]
    ld [$2000],a
    call ArcadeSelect
    jp z,ArcadeExit
    ret

; A game may leave in the middle of a transfer sequence. The signed
; crown stays independent of the outgoing map, palette and sprite banks.
ReturnToPicker:
    xor a
    ldh [$ff26],a
    ldh [hArcadeReady],a
    ldh [input_held],a
    ldh [input_pressed],a
    ld a,$30
    ldh [rP1],a
    call WaitBlank
    call CrownPage
    ld hl,$fe00
    REPT 160
        ld [hl+],a
    ENDR
    jp ArcadeReset.registers

MACRO OPEN_PAGE
    ld a,BANK(\1Colors)
    ld [$2000],a
    ld hl,\1Colors
    ld c,(\1End-\1Tiles)/16-1
    ASSERT \1Tiles-\1Colors == 64+2*576 && \1End-\1Tiles <= 4096
    call BeginPage
ENDM

; HL points to colors, followed by padded map, attributes and patterns.
BeginPage:
    ld de,Theme
    ld b,4
    call Blocks
    ld de,Plane
    ld b,72
    call Blocks
    ldh a,[rLCDC]
    and 8
    xor 8
    ldh [hPage],a
    jr z,.upload
    push hl
    ld hl,Ink
    ld b,36
.attr:
    REPT 16
        set 3,[hl]
        inc hl
    ENDR
    dec b
    jr nz,.attr
    pop hl
.upload:
    call PatternBank
    ld de,$8000
.chunk:
    call DisplayBlank
    ld a,c
    cp 96
    jr c,.tail
    ld b,95
    call VideoCopy
    ld a,c
    sub 96
    ld c,a
    ld a,h
    add 6
    ld h,a
    ld a,d
    add 6
    ld d,a
    jr .chunk
.tail:
    ld b,c
    jp VideoCopy

; Copy B aligned 16-byte chunks, preserving C. HL/DE advance.
Blocks:
    REPT 16
        ld a,[hl+]
        ld [de],a
        inc de
    ENDR
    dec b
    jr nz,Blocks
    ret
CopyLine:
    ld a,[hl+]
    ld [de],a
    inc de
    dec b
    jr nz,CopyLine
    ret
DisplayBlank:
    ldh a,[rLCDC]
    bit 7,a
    jp nz,WaitBlank
    ret
PatternBank:
    ldh a,[hPage]
    rrca
    rrca
    rrca
    ldh [rVBK],a
    ret
MapAddress:
    ldh a,[hPage]
    rrca
    add $98
    ld d,a
    ld e,0
    ret
UploadPlane:
    xor a
    ldh [rVBK],a
    call MapAddress
    ld hl,Plane
    ld b,35
    jp VideoCopy
UploadMap:
    call UploadPlane
    ld a,1
    ldh [rVBK],a
    ld hl,Ink
    ld b,35
    jp VideoCopy

; 72 blocks (2,304 dots), 64 unrolled palette writes (1,280 dots).
; The palette and page transition fit in the same normal-speed VBlank.
ShowPage:
    xor a
    ldh [hRepeat],a
    call DisplayBlank
    call UploadMap
    ld a,$80
    ldh [$ff68],a
    ld hl,Theme
    REPT 64
        ld a,[hl+]
        ldh [$ff69],a
    ENDR
    ldh a,[hPage]
    or $91
    ldh [rLCDC],a
    jp PatternBank

; Palette indices in the shadow map must preserve the current pattern bank.
Paint:
    ldh a,[hPage]
    or c
.loop:
    ld [hl+],a
    dec b
    jr nz,.loop
    ret
; Only maps and shelves repeat a held direction. Requiring a new edge
; to arm the delay prevents a button held through a transition from moving.
NavKey:
    call PageKey
    ld b,a
    and 15
    jr z,.held
    ld a,20
    ldh [hRepeat],a
.edge:
    ld a,b
    ret
.held:
    ld a,b
    and a
    ret nz
    ldh a,[input_held]
    and 15
    jr z,.reset
    ld b,a
    ld hl,hRepeat
    ld a,[hl]
    and a
    ret z
    dec [hl]
    jr z,.again
    xor a
    ret
.again:
    ld [hl],6
    jr .edge
.reset:
    ldh [hRepeat],a
    ret
PageKey:
    call WaitBlank
    call input_update
    ldh a,[input_pressed]
    ret

; Four poses, four patterns each. Only tick on idle frames. Each page
; sets up its own pair of addresses in the menu scratch area.
DEF MotionSource EQU $c95a
DEF MotionTarget EQU MotionSource+2
MACRO MOTION
    ASSERT LOW(\1Motion) & $0f == 0
    dw \1Motion,$8000+\1Frame*16
ENDM
SceneTick:
    ld hl,hPageClock
    inc [hl]
    ld a,[hl]
    and 15
    ret nz
    ld a,[hl]
    rlca
    rlca
    and $c0
    ld c,a
    ld b,0
    ld hl,MotionTarget
    ld a,[hl+]
    ld d,[hl]
    ld e,a
    ld hl,MotionSource
    call Indirect
    add hl,bc
    ld b,3
    jp VideoCopy
