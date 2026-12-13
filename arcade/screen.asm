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
hChime: ds 1             ; nonblocking picker melody
hResult:: ds 1           ; number earned during this attempt, including gates
hUnread: ds 1            ; session-only, no changes to either battery copy
hPrizes: ds 18           ; one-based IDs in award order, newest at the end
hRepeat: ds 1            ; D-pad delay, never used for action buttons

SECTION "Menu video", ROM0
; An active game can hand back the LCD at VBlank. Mask both banks of
; in-use game art with the menu ground color before reusing either one.
; Early exits with an already disabled LCD take the ordinary boot path.
ReturnToPicker:
    xor a
    ldh [$ff26],a
    ldh [hArcadeReady],a
    ldh [input_held],a
    ldh [input_pressed],a
    ld a,$30
    ldh [rP1],a
    ld a,BANK(MenuColors)
    ld [$2000],a
    ld hl,MenuColors
    ld a,[hl+]
    ld b,a
    ld c,[hl]
    call WaitBlank
    ld a,$91
    ldh [rLCDC],a
    ld a,$80
    ldh [$ff68],a
    ldh [$ff6a],a
    ; 32 colors at 32 dots each. Leave time for OAM at normal speed.
    REPT 32
        ld a,b
        ldh [$ff69],a
        ld a,c
        ldh [$ff69],a
    ENDR
    xor a
    REPT 64
        ldh [$ff6b],a
    ENDR
    ld hl,$fe00
    ld b,10
.clear:
    REPT 16
        ld [hl+],a
    ENDR
    dec b
    jr nz,.clear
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
