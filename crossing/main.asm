; Dungeon Crossing — independent 32 KiB, ROM-only CGB cartridge.
; The input reader, impact cue and OAM transfer use the project's Valkir
; Dungeon conventions (Equipo Espajoda, Universidad de Alicante, MIT).
INCLUDE "build/crossing.inc"

DEF rP1   EQU $ff00
DEF rLCDC EQU $ff40
DEF rLY   EQU $ff44
DEF rDMA  EQU $ff46
DEF rVBK  EQU $ff4f
DEF rNR10 EQU $ff10
DEF rNR11 EQU $ff11
DEF rNR12 EQU $ff12
DEF rNR13 EQU $ff13
DEF rNR14 EQU $ff14
DEF rNR41 EQU $ff20
DEF rNR42 EQU $ff21
DEF rNR43 EQU $ff22
DEF rNR44 EQU $ff23

DEF RIGHT EQU 1
DEF LEFT  EQU 2
DEF UP    EQU 4
DEF DOWN  EQU 8

DEF PLAY  EQU 0
DEF DEAD  EQU 1
DEF BANKED EQU 2
DEF CLEAR EQU 3
DEF PAUSE EQU 4

DEF MISS_CART  EQU 1
DEF MISS_POOL  EQU 2
DEF MISS_EDGE  EQU 3
DEF EVT_NEAR   EQU 1
DEF EVT_CENTER EQU 2
DEF EVT_AIM    EQU 3
DEF EVT_TAKEN  EQU 4

DEF TRACK EQU 1
DEF BOAT  EQU 2
DEF LANE_SIZE EQU 8
DEF PHASE EQU 1
DEF FRACTION EQU 2
DEF SPEED EQU 3
DEF PERIOD EQU 4
DEF PICTURE EQU 5
DEF CARRY_X EQU 6

SECTION UNION "Game work", WRAM0[$c000]
wOAM:       ds 160
input_held: ds 1
input_pressed: ds 1
wFrame:     ds 1
wLogicLY:   ds 1
wUploadLY:  ds 1
wMode:      ds 1
wStage:     ds 1
wRun:       ds 1
wBest:      ds 2 ; best and score are 16-bit counts of tens of points
wScore:     ds 2 ; confirmed at gold gates
wBits:      ds 1
wCount:     ds 1
wFalls:     ds 1
wLast:      ds 1
wBankTime:  ds 1
wAlive:
wPending:   ds 1 ; provisional points, lost on a miss
wStarted:   ds 1
wHold:      ds 1
wRepeat:    ds 1
wQueue:     ds 1
wHop:       ds 1
wDir:       ds 1
wX:         ds 1 ; centre in pixels
wY:         ds 1 ; top edge of the current cell with no hop lift
wAim:       ds 1
wRow:       ds 1
wTarget:    ds 1
wFarthest:  ds 1
wGate:      ds 1
wClose:     ds 1
wBonus:     ds 1
wClock:     ds 1
wFeedback:  ds 1
wFlash:     ds 1
wMiss:      ds 1
wEdge:      ds 1
wAliveEnd:

    ds $c0fd - @
wGates:     ds 3
wLanes:     ds 8 * LANE_SIZE
ASSERT LOW(wLanes) == 0
    ds $c200 - @
wMap:       ds 18 * 32
wAttrs:     ds 18 * 32
SECTION UNION "DMA code", HRAM[$ff80]
hTransfer:  ds 16

IF DEF(ARCADE)
SECTION "Crossing program", ROMX, BANK[CROSSING_BANK]
CrossingBoot::
ELSE
SECTION "Header", ROM0[$0100]
    nop
    jp Boot
    ds $150 - @, 0

SECTION "Crossing program", ROM0
ENDC
Boot:
    di
    ld sp, $d000
    ldh a, [rLCDC]
    bit 7, a
    call nz, WaitBlank
    xor a
    ldh [rLCDC], a
    ldh [$ff42], a
    ldh [$ff43], a
    ldh [rVBK], a
    ld hl, wOAM
    ld bc, $700
    call Blank
IF DEF(ARCADE)
    RESTORE_BEST wBest
ENDC
    ld hl, Transfer
    ld de, hTransfer
    ld bc, TransferEnd - Transfer
    call Copy
    ld hl, Covers
    ld de, $8000
IF DEF(ARCADE)
    BANK_COPY Covers, CoversEnd - Covers
ELSE
    ld bc, CoversEnd - Covers
    call Copy
ENDC
    ld a, 1
    ldh [rVBK], a
    ld hl, Scenery
    ld de, $8000
IF DEF(ARCADE)
    BANK_COPY Scenery, SceneryEnd - Scenery
ELSE
    ld bc, SceneryEnd - Scenery
    call Copy
ENDC
    ld a, $80
    ldh [$ff68], a
    ldh [$ff6a], a
    ld hl, Palettes
    ld b, 64
.bg:
    ld a, [hl+]
    ldh [$ff69], a
    dec b
    jr nz, .bg
    ld b, 64
.obj:
    ld a, [hl+]
    ldh [$ff6b], a
    dec b
    jr nz, .obj
    xor a
    ldh [$ff26], a
    ld a, $80
    ldh [$ff26], a
    ld a, $77
    ldh [$ff24], a
    ld a, $ff
    ldh [$ff25], a
    call NewRun
    call Render
    call Upload
    ld a, $93
    ldh [rLCDC], a
.frame:
    ; Sample the pad while the current picture is on screen, before composing
    ; the next one. Even a stage change has until LY 144 to finish.
    ldh a, [rLY]
    cp 24
    jr nz, .frame
    call input_update
IF DEF(ARCADE)
    LEAVE_ON_SELECT wBest
ENDC
    ld hl, wFrame
    inc [hl]
    call Update
    call Render
    ldh a, [rLY]
    ld [wLogicLY], a
    call WaitBlank
    call Upload
    ldh a, [rLY]
    ld [wUploadLY], a
    jr .frame

WaitBlank:
    ldh a, [rLY]
    cp 144
    jr nz, WaitBlank
    ret

; Whole map and attribute writes are two 36-block CGB GDMA transfers. The
; player and effects follow them in the same VBlank, irrespective of traffic.
Upload:
    xor a
    ldh [rVBK], a
    ld a, HIGH(wMap)
    ld b, LOW(wMap)
    call .page
    ld a, 1
    ldh [rVBK], a
    ld a, HIGH(wAttrs)
    ld b, LOW(wAttrs)
    call .page
    jp hTransfer
.page:
    ldh [$ff51], a
    ld a, b
    ldh [$ff52], a
    ld a, $18
    ldh [$ff53], a
    xor a
    ldh [$ff54], a
    ld a, 35
    ldh [$ff55], a
    ret

Transfer:
    ld a, HIGH(wOAM)
    ldh [rDMA], a
    ld a, 40
.wait:
    dec a
    jr nz, .wait
    ret
TransferEnd:

Blank:
    xor a
    ld [hl+], a
    dec bc
    ld a, b
    or c
    jr nz, Blank
    ret

; Copy BC bytes, HL -> DE. The longer map writes use the unrolled stage loop.
Copy:
    ld a, [hl+]
    ld [de], a
    inc de
    dec bc
    ld a, b
    or c
    jr nz, Copy
    ret

NewRun:
    xor a
    ld [wScore], a
    ld [wScore + 1], a
    inc a
    ld [wStage], a

NewStage:
    xor a
    ld [wBits], a
    ld [wCount], a
    ld [wFalls], a
    ld a, [wStage]
    ld hl, Stage1
    cp 1
    jr z, .load
    ld hl, Stage2
    cp 2
    jr z, .load
    ld hl, Stage3
.load:
    ld de, wGates
IF DEF(ARCADE)
    BANK_COPY Stage1, 3 + 8 * LANE_SIZE
    ld de, wMap
    BANK_COPY Stage1, 2 * 18 * 32
ELSE
    ld bc, 3 + 8 * LANE_SIZE
    call Copy
    ld de, wMap
    ld b, 36
.rows:
    REPT 32
        ld a, [hl+]
        ld [de], a
        inc de
    ENDR
    dec b
    jr nz, .rows
ENDC
    ; A new session round changes the opening offsets, never mid-crossing.
    ld hl, wLanes + LANE_SIZE
    ld de, LANE_SIZE
    ld b, 6
.align:
    ld a, [hl]
    and a
    jr z, .next
    inc hl
    ld a, [wRun]
    add [hl]
    ld c, a
    inc hl
    inc hl
    inc hl
    cp [hl]
    jr c, .fits
    sub [hl]
    ld c, a
.fits:
    dec hl
    dec hl
    dec hl
    ld [hl], c
    dec hl
.next:
    add hl, de
    dec b
    jr nz, .align

Spawn:
    xor a
    ld [wMode], a
    ld hl, wAlive
    ld bc, wAliveEnd - wAlive
    call Blank
    ld a, 72
    ld [wX], a
    ld a, 128
    ld [wY], a
    ld a, 7
    ld [wRow], a
    ld [wFarthest], a
    ld a, DOWN
    ld [wDir], a
    ld a, 15
    ld [wBonus], a
    ld a, 60
    ld [wClock], a
    ret

Update:
    ld a, [wMode]
    and a
    jp z, PlayFrame
    cp BANKED
    jr z, .bank
    cp PAUSE
    jr z, .pause
    ld a, [input_pressed]
    bit 4, a
    ret z
    ld a, [wMode]
    cp DEAD
    jp z, Spawn
    ld hl, wStage
    inc [hl]
    ld a, [hl]
    cp 4
    jp c, NewStage
    ld a, [wRun]
    add 11
    and 31
    ld [wRun], a
    jp NewRun
.pause:
    ld a, [input_pressed]
    bit 7, a
    ret z
    xor a
    ld [wMode], a
    ret
.bank:
    ld hl, wBankTime
    dec [hl]
    jp nz, Chime
    ld a, [wCount]
    cp 3
    jp nz, Spawn
    ld a, CLEAR
    ld [wMode], a
    jp Results

; Shared project code. The input reader also exposes the original game’s
; direction-vector helper, unused here because every move is cardinal.
DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "src/input.asm"
INCLUDE "src/sound.asm"
INCLUDE "crossing/play.asm"
INCLUDE "crossing/render.asm"
INCLUDE "crossing/audio.asm"
