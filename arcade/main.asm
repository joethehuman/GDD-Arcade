; Cartridge boot, bank changes and stage-independent session state.
; Games never call across banks except through ROM0. All interrupts stay off.
DEF rP1 EQU $ff00
DEF rLCDC EQU $ff40
DEF rLY EQU $ff44
DEF rVBK EQU $ff4f

SECTION "CGB header", ROM0[$0100]
    nop
    jp ArcadeBoot
    ds $0150 - @,0

; Each game brings its own DMA stub at $ff80. Leave this session block
; intact during game switches. Only the reset entry clears the records.
SECTION "Arcade state", HRAM[$fff0]
hArcadeGame:   ds 1 ; 0 menu, 1 Magic, 2 Survival, 3 Crossing
hArcadeChoice: ds 1
hArcadeBest:   ds 3 * ARCADE_SCORE_BYTES
input_held:    ds 1
input_pressed: ds 1
hArcadeReady:  ds 1 ; input accepted by the menu
hArcadeEnd:
ASSERT hArcadeEnd <= $ffff

; Keep both stacks out of linked work areas. A and C, like the menu, start
; at $d000. B sets its own SP to $dfff with SVBK 1 before any calls.
SECTION "Menu, Magic and Crossing stack", WRAM0[$cf00]
    ds 256
SECTION "Survival stack", WRAMX[$df00], BANK[1]
    ds 256

SECTION "Arcade dispatcher", ROM0[$0150]
ArcadeBoot:
    di
    ld sp,$d000
IF DEF(COLLECTION)
    xor a
    ldh [sTarget],a
    ldh [sMapReturn],a
ENDC
    ld hl,hArcadeGame
    ld b,hArcadeEnd-hArcadeGame
    xor a
.init:
    ld [hl+],a
    dec b
    jr nz,.init
IF DEF(SOLO)
    ld a,SOLO
    ldh [hArcadeGame],a
    ldh [hArcadeChoice],a
ENDC
    ; In the collection, zero choice denotes a cold boot until the menu
    ; has shown the dedication and stored the initial selection.
    jp ArcadeReset

IF DEF(SOLO)
; HL is the active game's local best. DE selects the corresponding session
; slot. Each module is responsible for deciding when a score is bankable.
BestSlot:
    ldh a,[hArcadeGame]
    dec a
    ld e,a
    add a
    add e
    add LOW(hArcadeBest)
    ld e,a
    ld d,$ff
    ret

ArcadeRestore::
    call BestSlot
    REPT ARCADE_SCORE_BYTES
        ld a,[de]
        ld [hl+],a
        inc de
    ENDR
    ret

ArcadeExit::
    di
    ld sp,$d000
    call BestSlot
    REPT ARCADE_SCORE_BYTES
        ld a,[hl+]
        ld [de],a
        inc de
    ENDR
    ; No selector in a direct-boot ROM. Select returns to its opening.
    ; Do not feed a held reset button into the new run.
    xor a
    ldh [$ff26],a
.release:
    call input_update
    and a
    jr nz,.release
ELSE
; A game can return directly to its own map after a clear. Select always
; takes the picker path. Neither exit ever writes provisional points.
ArcadeMap::
    ldh a,[sCursor]
    ldh [sMapReturn],a
ArcadeExit::
    di
    ld sp,$d000
    xor a
    ldh [hArcadeGame],a
    ldh a,[rLCDC]
    bit 7,a
    jp nz,ReturnToPicker
ENDC
    jr ArcadeReset

Launch:
    ldh a,[hArcadeChoice]
    ldh [hArcadeGame],a
IF DEF(COLLECTION)
    ; BeginLaunch has just sampled neutral input at the start of VBlank.
    ; The signed page can stay on screen throughout the bank handoff.
    call CrownPage
    ld sp,$d000
    xor a
    ldh [hCardKind],a
    ldh [hRibbonTiles+1],a
    ldh [input_held],a
    ldh [input_pressed],a
    ldh [hArcadeReady],a
    ; Let the launch note decay naturally until the game opens its APU.
    jp ArcadeReset.registers
ENDC

; Nothing returns through this path. Clear both game workspaces with an
; empty stack, preserving the profile pages. All games leave SVBK at 1.
ArcadeReset:
    di
    ld sp,$d000
    xor a
    ld [$ffff],a
    ldh [$ff07],a
    ldh [$ff26],a
    ldh [hArcadeReady],a
    ldh [input_held],a
    ldh [input_pressed],a
    ld a,$30
    ldh [rP1],a
    ldh a,[rLCDC]
    bit 7,a
    call nz,WaitBlank
    call CancelLaunch
    xor a
    ldh [rLCDC],a
.registers:
    ldh [$ff41],a
    ldh [$ff42],a
    ldh [$ff43],a
    ldh [$ff45],a
    ldh [$ff4a],a
    ldh [$ff4b],a
    ldh [$ff6c],a
    ld [$0000],a ; disable external RAM
    ld [$3000],a ; banks 0..255 span this cartridge's 4 MiB limit
    ld [$4000],a
    inc a
    ldh [$ff70],a
    ; B uses double speed. Restore the menu's normal speed on every exit.
    ldh a,[$ff4d]
    bit 7,a
    jr z,.normal
    set 0,a  ; preserve the current speed bit while arming the change
    ldh [$ff4d],a
    stop
.normal:
    xor a
    ldh [$ff0f],a
    ld hl,$c000
    ; Keep the stack empty while clearing each page.
    ; Sample Select between pages and during the blank video transfer.
    ; A cancellation keeps all three game records intact, even when
    ; the destination hasn't restored its copy yet.
    IF DEF(COLLECTION)
        ; Preserve the three 256-byte profile pages in bank 1. All game
        ; state is below $d400 and both stacks lie outside the mirrors.
        DEF CLEAR_BLOCKS EQU 3
    ELSE
        DEF CLEAR_BLOCKS EQU 2
    ENDC
    FOR PAGE, 0, CLEAR_BLOCKS
        call CancelLaunch
        xor a
        IF DEF(COLLECTION) && PAGE == 1
            ld b,$400/32
        ELIF PAGE == 2
            ; Card work area ends before $dc00. Leave the stack above it alone.
            ld hl,$d700
            ld b,$500/32
        ELSE
            ld b,128
        ENDC
.work{d:PAGE}:
        REPT 32
            ld [hl+],a
        ENDR
        dec b
        jr nz,.work{d:PAGE}
    ENDR
    call CancelLaunch
IF DEF(COLLECTION)
    ; The picker and launch crown both hide objects. The previous
    ; exit already cleared OAM and the game uploads a full table.
    ldh a,[rLCDC]
    bit 7,a
    jr nz,.clean
ENDC
    xor a
    ld hl,$fe00
    ld b,160
.oam:
    ld [hl+],a
    dec b
    jr nz,.oam
IF DEF(COLLECTION)
.clean:
    xor a
ENDC
    ld hl,$ff80
IF DEF(COLLECTION)
    ld b,sCursor-$ff80
ELSE
    ld b,hArcadeGame-$ff80
ENDC
.fast:
    ld [hl+],a
    dec b
    jr nz,.fast
    ld hl,$ff30
    ld b,16
.wave:
    ld [hl+],a
    dec b
    jr nz,.wave
IF DEF(COLLECTION)
    ; Only cold boot clears VRAM. Every destination installs its own
    ; unsigned tiles and both map planes. Keep signed type resident.
    ldh a,[rLCDC]
    bit 7,a
    jr z,.cold
    ldh a,[hArcadeGame]
    and a
    jp z,Menu
    jp .start
.cold:
ENDC
    ld a,$80
    ldh [$ff68],a
    ldh [$ff6a],a
    xor a
    ld b,64
.colors:
    ldh [$ff69],a
    ldh [$ff6b],a
    dec b
    jr nz,.colors
    ; Four 2048-byte synchronous transfers per VRAM bank. HL points at
    ; empty WRAM. LCD stays disabled until the destination is fully drawn.
    ld c,1
.video:
    ld a,c
    ldh [rVBK],a
    FOR DEST,0,32,8
        ld hl,$c000
        ld de,$8000+DEST*256
        ld b,127
        call VideoCopy
    ENDR
    call CancelLaunch
    dec c
    jr z,.video
    ldh a,[hArcadeGame]
IF DEF(SOLO)
    ld [$2000],a
    IF SOLO == MAGIC_BANK
        jp MagicBoot
    ELIF SOLO == SURVIVAL_BANK
        jp SurvivalBoot
    ELSE
        ASSERT SOLO == CROSSING_BANK
        jp CrossingBoot
    ENDC
ELSE
    call LoadCardTiles
    jp Menu
.start:
    ld [$2000],a
    cp MAGIC_BANK
    jp z,MagicBoot
    cp SURVIVAL_BANK
    jp z,SurvivalBoot
    jp CrossingBoot
ENDC

; Keep identical polling and reset duration in the direct test builds.
; Their Select button resets the game instead of canceling the launch.
CancelLaunch:
    call ArcadeSelect
    ret nz
IF !DEF(SOLO)
    xor a
    ldh [hArcadeGame],a
ENDC
    ret

; Z if Select is held, preserving BC/DE/HL and each game's pad history.
ArcadeSelect::
    ld a,$10
    ldh [rP1],a
    REPT 4
        ldh a,[rP1]
    ENDR
    bit 2,a
    ld a,$30
    ldh [rP1],a
    ret

; Caller lives in its home bank. BANK_COPY emits the block and tail counts.
; On return HL and DE point immediately beyond the copied bytes. This also
; supports a Crossing stage split across two disjoint WRAM destinations.
ArcadeCopy::
    ld [$2000],a
    ld a,b
    and a
    jr z,.tail
.blocks:
    REPT 32
        ld a,[hl+]
        ld [de],a
        inc de
    ENDR
    dec b
    jr nz,.blocks
.tail:
    ld a,c
    and a
    jr z,.done
.bytes:
    ld a,[hl+]
    ld [de],a
    inc de
    dec c
    jr nz,.bytes
.done:
    ldh a,[hArcadeGame]
    ld [$2000],a
    ret

; Aligned source HL, destination DE. B holds the 16-byte block count minus
; one. Use only with LCD off or within the VBlank budget.
VideoCopy:
    ld a,h
    ldh [$ff51],a
    ld a,l
    ldh [$ff52],a
    ld a,d
    ldh [$ff53],a
    ld a,e
    ldh [$ff54],a
    ld a,b
    ldh [$ff55],a
    ret

WaitBlank:
    ldh a,[rLY]
    cp 144
    jr nc,WaitBlank
.enter:
    ldh a,[rLY]
    cp 144
    jr c,.enter
    ret

DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
; HL at the high BCD pair, DE destination, B zero tile, C blank tile.
; Keep one visible zero but leave the rest of a short score uncluttered.
; Returns HL at the first visible digit and D = number of digits minus one.
ScoreDigits::
    push de
    REPT 3
        ld a,[hl-]
        push af
        swap a
        and 15
        add b
        ld [de],a
        inc de
        pop af
        and 15
        add b
        ld [de],a
        inc de
    ENDR
    ld a,b
    ld [de],a
    pop hl
; Crossing adds its pending climb before formatting. It enters with
; HL at the left edge of the same seven-cell field.
TrimScore::
    ld d,6
.trim:
    ld a,[hl]
    cp b
    ret nz
    ld [hl],c
    inc hl
    dec d
    jr nz,.trim
    ret

INCLUDE "src/input.asm"
IF !DEF(SOLO)
INCLUDE "arcade/save.asm"
INCLUDE "arcade/menu.asm"
INCLUDE "arcade/scorecards.asm"
ENDC
