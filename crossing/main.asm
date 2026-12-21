; Dungeon Crossing — MBC5 CGB cartridge, solo or on the collection.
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

; Row zero of the crossing is the arch wall, between two one-cell HUDs.
DEF FIELD_Y EQU 8
DEF FIELD_MAP EQU (FIELD_Y / 8) * 32
DEF FOOTER EQU 17 * 32

DEF PLAY  EQU 0
DEF DEAD  EQU 1
DEF BANKED EQU 2
DEF CLEAR EQU 3
DEF PAUSE EQU 4

DEF MISS_CART  EQU 1
DEF MISS_POOL  EQU 2
DEF MISS_EDGE  EQU 3
DEF MISS_DIVE  EQU 4
DEF MISS_TIME  EQU 5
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
DEF HULL EQU 7

SECTION UNION "Game work", WRAM0[$c000]
wOAM:       ds 160
; Four paws, a shadow, three badges, two sparks and up to six dive cues.
DEF GEM_SLOT EQU (4 + 1 + 3 + 2 + 6) * 4
DEF GEM_RAMP EQU 7
DEF GEM_INK EQU GEM_RAMP * 8 + 2
ASSERT GEM_SLOT + 4 <= 160
input_held: ds 1
input_pressed: ds 1
wFrame:     ds 1
wLogicLY:   ds 1
wUploadLY:  ds 1
wMode:      ds 1
wStage:     ds 1
wRun:       ds 1
wBest:      ds 3 ; six packed decimal digits in tens, least significant pair first
wScore:     ds 3 ; confirmed at gold gates
wBits:      ds 1
wCount:     ds 1
wFalls:     ds 1
wLast:      ds 1
wBankTime:  ds 1
wStageBank: ds 1 ; hot lane art comes from this bank until the next results card
wNextBank:  ds 1 ; prefetch only after hiding the old board
wLoad:      ds 1 ; remaining work is one bounded chunk per card frame
wTransfer:  ds 1 ; upload this tile page or palette instead of an unchanged map
wAdvance:   ds 1 ; even a one-frame A during the prefetch is honored
wTune:      ds 2
wCursor:    ds 2
wBeat:      ds 1
wPluck:     ds 1
wDiveRow:   ds 1
wDiveX:     ds 1
wDive:      ds 1
wHearts:    ds 1 ; shared by all three rescues until retry or restart
wPausePage: ds 1
wChoice:    ds 1 ; 0 is always safe (resume or cancel)
wBefore:    ds 3 ; solo score on stage entry
wAlive:
wPending:   ds 1 ; provisional points since the dock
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
wClock:     ds 1 ; speed bonus starts with the first hop
wSeconds:   ds 1 ; crossing deadline starts on spawn
wDeadline:  ds 1
wFeedback:  ds 1
wFlash:     ds 1
wMiss:      ds 1
wEdge:      ds 1
wCenters:   ds 1 ; centered landings on new rows of this crossing
wAliveEnd:
wQuick:     ds 1 ; gates under three seconds on this board
wLanding:   ds 1 ; visual timer for footfalls and impacts
wResponse:  ds 2 ; pulse accompaniment, two slots per bar
wHalfBar:   ds 1
wReplyBeat: ds 1
wReplyPos:  ds 1
wReplyLive: ds 1
wBubbleTime: ds 1
wHopMute:   ds 1
wHopNotes:  ds 3 ; pulse 2 in octave four
wGateNotes: ds 4 ; pulse 1 an octave higher
wFirst:     ds 1 ; one-hot gate bit, retained between crossings
wMostCenters: ds 1 ; best completed crossing this attempt
wVariant:   ds 1 ; selected at the start of an attempt, never during play
wAlternate: ds 1 ; row using the second strip/contact pair, or zero
wDiveOther: ds 1 ; second marked deck, equal to wDiveX if there is only one
wDwell:     ds 1 ; time riding a marked float, or time left underwater
wClean:     ds 1 ; claims before the first miss
wGem:       ds 1 ; previous Y of the stone backing, zero when hidden

    ds $c0fd - @
wGates:     ds 3
wLanes:     ds 8 * LANE_SIZE
ASSERT LOW(wLanes) == 0
    ds $c200 - @
wMap:       ds 18 * 32
wAttrs:     ds 18 * 32
    ds $c700 - @
; No collision tests on a results card. Reuse these pages for the next
; board's tile upload, then restore its contact tables and alternate.
wContacts:  ds 5 * 256
wColors:    ds 40
    ds $cd00 - @
wOtherContacts: ds 256
wContactsEnd:
ASSERT LOW(wContacts) == 0 && wContactsEnd <= $cf00
DEF GRID_OFFSET EQU wLanes + 8 * LANE_SIZE - wGates

SECTION UNION "DMA code", HRAM[$ff80]
hTransfer:  ds 16

SECTION "Crossing program", ROMX, BANK[CROSSING_BANK]
CrossingBoot::
Boot:
    di
    ld sp, $d000
IF !DEF(COLLECTION)
    ldh a, [rLCDC]
    bit 7, a
    call nz, WaitBlank
    xor a
    ldh [rLCDC], a
ELSE
    xor a
ENDC
    ldh [$ff42], a
    ldh [$ff43], a
    ldh [rVBK], a
    ; The collection dispatcher also runs on standalone boot. It already
    ; cleared both active WRAM windows and all video memory.
    RESTORE_BEST wBest
    ; Sample human launch timing once. Subsequent retries advance through
    ; all four validated plans. No RNG or speed changes during play.
    ldh a,[$ff04]
    swap a
    and 3
    ld [wVariant],a
    CHECK_EXIT wBest
    ld hl, Transfer
    ld de, hTransfer
    ld bc, TransferEnd - Transfer
    call Copy
IF DEF(COLLECTION)
    BOOT_TILES Covers,$8000,(CoversEnd-Covers)/16,CROSSING_ART
    ; Board art lives at identical aligned addresses in all nine banks.
    ; Read it directly into the unsigned area. Keep the in-game prefetch
    ; unchanged so the player can still advance during the result card.
    ld a,[sCursor]
    ld [wStage],a
    add FIRST_BOARD-1
    ld [wNextBank],a
    BOOT_TILES Board1Patterns,$8600,128
    ld a,[wNextBank]
    BOOT_TILES Board1Patterns+2048,$8e00,32
    ld a,$80
    ldh [$ff6a],a
    ld hl,Palettes+24
    REPT 64
        ld a,[hl+]
        ldh [$ff6b],a
    ENDR
    ld a,1
    ldh [rVBK],a
    ld a,[wNextBank]
    BOOT_TILES $6000,$8000,128
    ld a,[wNextBank]
    BOOT_TILES $6800,$8800,128
    ld a,8
    ld [wLoad],a
    call Preload
    CHECK_EXIT wBest
    call WaitBlank
    call SendPage
    ; The crown only uses BG0. Install both gate ramps before revealing play.
    ld a,$80+8
    ldh [$ff68],a
    ld hl,Palettes+8
    REPT 16
        ld a,[hl+]
        ldh [$ff69],a
    ENDR
    xor a
    ld [wTransfer],a
ELSE
    ld hl, Covers
    ld de, $8000
    BANK_COPY Covers, CoversEnd - Covers
    CHECK_EXIT wBest
    ld a, $80
    ldh [$ff68], a
    ldh [$ff6a], a
    ld hl, Palettes
    ld b, 24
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
ENDC
    xor a
    ldh [$ff26], a
    ld a, $80
    ldh [$ff26], a
    ld a, $77
    ldh [$ff24], a
    ld a, $ff
    ldh [$ff25], a
IF !DEF(COLLECTION)
    ld a, FIRST_BOARD
.board:
    ld [wNextBank], a
    ld a, 1
    ld [wLoad], a
.load:
    call Preload
    CHECK_EXIT wBest
    call SendPage
    ld a, [wLoad]
    and a
    jr nz, .load
    xor a
    ld [wTransfer], a
    call NewRun
ELSE
    call NewStage
ENDC
.ready:
    call Render
IF DEF(COLLECTION)
    CHECK_EXIT wBest
    call WaitBlank
    call HudInks
    ld a,$93
    ldh [rLCDC],a
    call Upload.normal
ELSE
    call Upload
    CHECK_EXIT wBest
    ld a, $93
    ldh [rLCDC], a
ENDC
    CHECK_EXIT wBest
.frame:
    ldh a,[rLCDC]
    bit 4,a
    call nz,BoardInks
.waitPad:
    ; Sample the pad after returning the HUD ramps to the board.
    ldh a, [rLY]
    cp 18
    jr nz, .waitPad
    call input_update
    LEAVE_ON_SELECT wBest
    ld hl, wFrame
    inc [hl]
    xor a
    ld [wTransfer], a
    call Update
    call Music
    call Render
    ldh a, [rLY]
    ld [wLogicLY], a
    ; The displayed frame, not the pending one, determines the palette pass.
    ; Cards use signed tiles. Never recolor the bottom of a pause or result.
    ldh a,[rLCDC]
    bit 4,a
    call nz,FooterInks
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
    ld a, [wTransfer]
    and a
    jr z, .map
    call SendPage
IF !DEF(COLLECTION)
    call HudInks
ENDC
    jp hTransfer
.map:
    ; Only the last claim needs the stone. The aiming marker cannot
    ; coexist with it. Lend OBJ7 ink 1 until the next board, leaving
    ; OBJ3 (shade, warning flash, sparks and gold) entirely untouched.
    ld a,[wOAM + GEM_SLOT]
    ld hl,wGem
    cp [hl]
    jr z,.inksReady
    ld [hl],a
    and a
    ld hl,TiaraGem
    jr nz,.write
    ld hl,Palettes + 24 + GEM_INK
.write:
    ld a,$80 + GEM_INK
    ldh [$ff6a],a
    ld a,[hl+]
    ldh [$ff6b],a
    ld a,[hl]
    ldh [$ff6b],a
.inksReady:
IF DEF(COLLECTION)
    ld a,[wMode]
    cp PAUSE
    jr z,.interface
    cp CLEAR
    jr z,.interface
    ; The 16 impact frames still use the live HUD.
    ldh a,[hCardKind]
    cp CARD_LOSS
    jr nz,.board
    ld a,[wMode]
    cp DEAD
    jr nz,.board
.interface:
    ld a,[sCardTint]
    and a
    jp nz,SendScorecard
    ; Install the shared card colors once while the board is hidden.
    inc a
    ld [sCardTint],a
    ; FooterInks has already installed the card keycaps in BG0.
    ld hl,UIColors
    ld a,$80+3*8
    ldh [$ff68],a
    ld c,$69
    REPT 32
        ld a,[hl+]
        ldh [c],a
    ENDR
    jp SendScorecard
.board:
    ld a,[sCardTint]
    and a
    jr nz,.resume
    ; FooterInks already installed the next header except for BG6.
    ; Leave more VBlank time for the two full map planes and OAM.
    ld a,$80+6*8
    ldh [$ff68],a
    ld hl,UIColors+24
    ld c,$69
    REPT 8
        ld a,[hl+]
        ldh [c],a
    ENDR
    jr .normal
.resume:
    ; Returning from any card, BG0 and BG4–6 already hold the HUD colors.
    ; Only BG3 must be restored for the first gate row. BG7 preloaded
    ; while the card was up. BoardInks handles the other four below.
    call ResetCardState
    ld a,$80+3*8
    ldh [$ff68],a
    ld hl,wColors
    REPT 8
        ld a,[hl+]
        ldh [$ff69],a
    ENDR
    ld a,$93
    ldh [rLCDC],a
.normal:
ELSE
    call HudInks
ENDC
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

; BG0 provides cream letters and gold keycaps. BG4–6 match the card
; colors for warnings, the stage and clock, and gate progress.
HudInks:
    ld a,$80+4*8
    ldh [$ff68],a
    ld hl,UIColors+8
    ld c,$69
    REPT 24
        ld a,[hl+]
        ldh [c],a
    ENDR
    ld a,$80
    ldh [$ff68],a
    ld hl,ActionColors
    ld c,$69
    REPT 8
        ld a,[hl+]
        ldh [c],a
    ENDR
    ret

; All eight ramps can be occupied in the six lanes. The arch wall
; (lines 8–23) only uses BG1–3. The dock (120–135) only uses BG0/3/4.
; Both safe intervals are checked when compiling every board.
; Four consecutive bytes cost 64 dots after polling for mode 0.
MACRO RETURN_RAMP
    ld hl,\3
    ld a,$80+8*\2
    ldh [$ff68],a
    FOR half, 2
.line\@_{d:half}:
        ldh a,[rLY]
        cp \1 + half
        jr nz,.line\@_{d:half}
.blank\@_{d:half}:
        ldh a,[$ff41]
        and 3
        jr nz,.blank\@_{d:half}
        REPT 4
            ld a,[hl+]
            ldh [c],a
        ENDR
    ENDR
ENDM

BoardInks:
    ld c,$69
    RETURN_RAMP 8,6,wColors+24
    RETURN_RAMP 10,0,Palettes
    RETURN_RAMP 12,4,wColors+8
    RETURN_RAMP 14,5,wColors+16
    RETURN_RAMP 16,7,wColors+32
    ret

; Restore the three bottom roles while the full starting bank is visible.
; These assignments are constant even on a miss or the last tick of a timer.
FooterInks:
    ld c,$69
    RETURN_RAMP 129,6,ActionColors
    RETURN_RAMP 131,5,UIColors+16
    RETURN_RAMP 133,7,UIColors+8
IF DEF(COLLECTION)
    ; The footer uses only 5, 6 and 7. Neither the keycaps nor the
    ; red clock can see these writes to next frame's cream and hearts.
    RETURN_RAMP 136,0,ActionColors
    RETURN_RAMP 138,4,UIColors+8
ENDC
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

; Stage-specific patterns are needed only while playing. On the clear
; card the revealed cells all use the shared set. Reuse the contact buffer
; for up to 1 KiB on each of seven frames, then install new contacts.
; The same bounded steps also work on cold boot while the screen is off.
Preload:
    ld a, [wLoad]
    ld [wTransfer], a
    cp 8
    jr z, .tables
    inc a
    ld [wLoad], a
    sub 2
    add a
    add a
    add HIGH(Board1Patterns)
    ld h, a
    ld l, 0
    ld de, wContacts
    ld bc, 32 << 8
    ld a, [wNextBank]
    jp ArcadeCopy
.tables:
    xor a
    ld [wLoad], a
    ld hl, Board1Contacts
    ld de, wContacts
    ld bc, (40 << 8) | 0 ; 5 aligned contact pages
    ld a, [wNextBank]
    call ArcadeCopy
    ld bc, (1 << 8) | 8 ; followed by five 8-byte background palettes
    ld a, [wNextBank]
    call ArcadeCopy
    ; Below the scenery, outside the 160 local patterns. Read this under
    ; the result card so even the fastest A retry has both choices ready.
    ld hl, $5e00
    ld de, wOtherContacts
    ld bc, 8 << 8
    ld a, [wNextBank]
    jp ArcadeCopy

SendPage:
    ld a, [wTransfer]
    cp 8
    jr z, .palette
    ; VRAM0 starts at tile 96. Its last page uses only 512 bytes.
    ; VRAM1 starts at tile zero, aligned at $6000 in every level bank.
    ld c, 63
    dec a
    add a
    add a
    cp 12
    jr c, .bank0
    sub 12
    ld b, a
    ld a, 1
    jr .write
.bank0:
    cp 8
    jr nz, .full
    ld c, 31
.full:
    add 6
    ld b, a
    xor a
.write:
    ldh [rVBK], a
    ld a, HIGH(wContacts)
    ldh [$ff51], a
    xor a
    ldh [$ff52], a
    ldh [$ff54], a
    ld a, b
    ldh [$ff53], a
    ld a, c
    ldh [$ff55], a
    ret
.palette:
IF DEF(COLLECTION)
    ; Preload under the signed card without replacing its four palettes.
    ; wColors holds the complete target board for the first frame of play.
    ld a,[sCardTint]
    and a
    jr z,.allColors
    ld a,$80+7*8
    ldh [$ff68],a
    ld hl,wColors+32
    REPT 8
        ld a,[hl+]
        ldh [$ff69],a
    ENDR
    ret
.allColors:
ENDC
    ld a, $98 ; reserve the first three palettes for shared type and gates
    ldh [$ff68], a
    ld hl, wColors
    REPT 40
        ld a, [hl+]
        ldh [$ff69], a
    ENDR
    ret

NextCard:
    ld a, [wStage]
    cp BOARD_COUNT
    jr c, .keep
    xor a
.keep:
    add FIRST_BOARD
    ld [wNextBank], a
    ld a, 1
    ld [wLoad], a
    xor a
    ld [wAdvance], a
IF DEF(COLLECTION)
    call GateRecord
ENDC
    jp Results

IF !DEF(COLLECTION)
NewRun:
    xor a
    ld [wScore], a
    ld [wScore + 1], a
    ld [wScore + 2], a
    inc a
    ld [wStage], a
ENDC
NewStage:
IF !DEF(COLLECTION)
    ; A solo restart returns to this board's cumulative entry score.
    ld hl, wScore
    ld de, wBefore
    ld bc, 3
    call Copy
ENDC
    ld hl, Stage1 ; same address in every board bank
    ld de, wGates
    ld bc, (2 << 8) | 3
    ld a, [wNextBank]
    ld [wStageBank], a
    call ArcadeCopy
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

; After a loss the traffic is already in place. Keep its phases, rotate
; the ride plan and reload the gate art along with all attempt counters.
NewAttempt:
    ld a, 3
    ld [wHearts], a
    xor a
    ld [wBits], a
    ld [wCount], a
    ld [wFirst], a
    ld [wFalls], a
    ld [wLast], a
    ld [wBankTime], a
    ld [wPausePage], a
    ld [wChoice], a
    ld hl, Stage1 + GRID_OFFSET
    ; Copy the fixed rows and attributes only. Render will replace each
    ; moving strip in full. Skipping them keeps the heaviest stage change
    ; inside the same frame, ahead of the dock's palette handoff.
    ld de, wMap
    ld bc, 3 << 8
    ld a, [wStageBank]
    call ArcadeCopy
    FOR row, 1, 7
        ld a, [wLanes + row * LANE_SIZE]
        and a
        jr nz, .moving{d:row}
        ld hl, Stage1 + GRID_OFFSET + FIELD_MAP + row * 64
        ld de, wMap + FIELD_MAP + row * 64
        ld bc, 2 << 8
        ld a, [wStageBank]
        call ArcadeCopy
.moving{d:row}:
    ENDR
    ld hl, Stage1 + GRID_OFFSET + 15 * 32
    ld de, wMap + 15 * 32
    ld bc, (3 + 18) << 8
    ld a, [wStageBank]
    call ArcadeCopy
    call InitRides
    call TuneStage
IF DEF(COLLECTION)
    ld a,[wStage]
    ld hl,wBest
    call GetStageBest
    xor a
    ld [wScore],a
    ld [wScore+1],a
    ld [wScore+2],a
    ld [wQuick],a
    ld [wClean],a
    ld [wMostCenters],a
ENDC

Spawn:
    call ReleaseFloat
    xor a
    ld [wMode], a
    ld [wLanding], a
    ld hl, wAlive
    ld bc, wAliveEnd - wAlive
    call Blank
    ld a, 72
    ld [wX], a
    ld a, FIELD_Y + 7 * 16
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
    ld [wDeadline], a
    ld a, [wStage]
    dec a
    ld c, a
    ld b, 0
    ld hl, CrossingTimes
    add hl, bc
    ld a, [hl]
    ld [wSeconds], a
    ret

CrossingTimes:
    ; River Palace combines three lanes and two decks. Allow a full
    ; crossing even when the far arch is the first rescue.
    db 18, 17, 16, 15, 14, 13, 12, 11, 11
    ASSERT @ - CrossingTimes == BOARD_COUNT

Update:
    ld a, [wMode]
    and a
    jp z, PlayFrame
    cp BANKED
    jp z, .bank
    cp PAUSE
    jp z, PauseInput
    cp DEAD
    jr nz, .card
    ld a,[wHearts]
    and a
    jp nz,RecoverCrossing
IF DEF(COLLECTION)
    RESULT_KEYS
    bit 5, a
    jp nz, ArcadeMap
ELSE
    ld a, [input_pressed]
ENDC
    bit 4, a
    ret z
IF !DEF(COLLECTION)
    call RestoreRunScore
ENDC
    jp NewAttempt
.card:
IF DEF(COLLECTION)
    RESULT_KEYS
    bit 5,a
    jp nz,ArcadeMap
    bit 7,a
    jr z,.advance
.replay:
    ; A replay needs the current board's patterns, which the prefetch
    ; may already have replaced. Queue exactly one reload under the card.
    ld a,[wStageBank]
    ld [wNextBank],a
    ld a,1
    ld [wLoad],a
    ld a,$20
    ld [wAdvance],a
    jr .load
.advance:
    bit 4,a
    jr z,.load
    ld a,[wStage]
    cp BOARD_COUNT
    jp z,FinalResult
    ld a,[wAdvance]
    and a
    jr nz,.load
    ld a,$10
    ld [wAdvance],a
.load:
    ld a,[wLoad]
    and a
    jp nz,Preload
    ld a,[wAdvance]
    and a
    ret z
    bit 5,a
    jp nz,NewStage
    ld hl,wStage
    inc [hl]
    jp NewStage
ELSE
    ld a, [input_pressed]
    and $10
    ld hl, wAdvance
    or [hl]
    ld [hl], a
    ld a, [wLoad]
    and a
    jp nz, Preload
    ld a, [wAdvance]
    and a
    ret z
    ld hl, wStage
    inc [hl]
    ld a, [hl]
    cp BOARD_COUNT + 1
    jp c, NewStage
    ld a, [wRun]
    add 11
    and 31
    ld [wRun], a
    jp NewRun
ENDC
.bank:
    ld hl, wBankTime
    dec [hl]
    jp nz, Chime
    ld a, [wCount]
    cp 3
    jp nz, Spawn
    ld a, CLEAR
    ld [wMode], a
    jp NextCard

; Shared project code. The input reader also exposes the original game’s
; direction-vector helper, unused here because every move is cardinal.
DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "src/input.asm"
INCLUDE "src/sound.asm"
INCLUDE "crossing/play.asm"
INCLUDE "crossing/pause.asm"
INCLUDE "crossing/render.asm"
INCLUDE "crossing/audio.asm"
INCLUDE "crossing/dive.asm"
INCLUDE "crossing/music.asm"
