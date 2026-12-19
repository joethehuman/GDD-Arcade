; Quiet screens in the collection have their own two signed BG pages.
; The game keeps its tile sheets. The two-plane map
; is composed outside VBlank, then sent to $9c00 as a single page turn.
DEF PAPER EQU 0
DEF HONEY EQU 1
DEF ICE   EQU 2
DEF BLUSH EQU 3
DEF ACTIONS EQU 4  ; packed gold key faces alongside cream verbs

SECTION "Result display", WRAMX[$d700], BANK[1]
sCard:: ds 18*32
sCardInk:: ds 18*32
sGain: ds 3                  ; before then delta, packed BCD in tens
sLivePoints:: ds 3           ; Puddle HUD score, including this climb
sPoints: ds 13               ; SCORE + up to seven digits
sTargetText: ds 12           ; BEST + up to seven digits
sPointsWidth: ds 1
sTargetWidth: ds 1
sRamp: ds ACTIONS+1          ; UI roles → current background palette slots
ASSERT HIGH(sRamp) == HIGH(@ - 1)
sOwned:: ds 3               ; Court levels bought across all nine stages
sEquipped:: ds 1            ; 1–3, or 0 if none
sCourtEarned:: ds 1         ; number of best-total milestones reached
sCourtLeft:: ds 1           ; earned minus the sum of purchased levels
sCourtGain:: ds 1           ; points earned on this clear
sCourtFrom:: ds 1           ; mode to restore when leaving Upgrades
sCardTint:: ds 1            ; card palettes installed over live colors
ASSERT @ <= $dc00  ; end of the launch reset in ArcadeReset

SECTION "Result state", HRAM
hCardKind:: ds 1             ; 0 gameplay, 1 clear, 2 pause/menu, 3 Court guide, 4 loss
hPauseChoice:: ds 1
hPauseFrom:: ds 1          ; Magic can pause before its first move
hBackGuard:: ds 1           ; ignore the tail of the last gameplay B press
hPickCursor: ds 1           ; focus in the upgrade list
hPowerKind: ds 1            ; selected power × 3 + displayed rank, or DUEL_FAST
hPowerClock: ds 1
hRibbonIndex: ds 1
hRibbonClock: ds 1
hRibbonTiles: ds 2          ; streamed strip or ghost pose, high byte zero when idle

SECTION "Collection scorecards", ROM0
LoadCardTiles:
    xor a
    ldh [hCardKind],a
    ldh [hBackGuard],a
    ldh [hRibbonTiles+1],a
    ldh [rVBK],a
    ld a,BANK(CardLetters)
    ld [$2000],a
    ld hl,CardLetters
    ld de,$9000
    ld b,127
    call VideoCopy
    call CancelLaunch
    ld a,1
    ldh [rVBK],a
    ld a,BANK(CardStrips)
    ld [$2000],a
    ld hl,CardStrips
    ld b,(CardStripsEnd-CardStrips)/16-1
    ASSERT CardStripsEnd-CardStrips <= 114*16
    call VideoCopy
    xor a
    ldh [rVBK],a
    call CancelLaunch
    ret

; A retry can land on the exact tick that queued a new ghost pose.
ResetCardState::
    xor a
    ld [sCardTint],a
    ldh [hCardKind],a
    ldh [hRibbonTiles+1],a
    ret

; Always called at VBlank instead of the gameplay DMA. Queue any changes
; for the following frame after the page is visible. No transfer in play.
SendScorecard::
    xor a
    ldh [rVBK],a
    ld hl,sCard
    ld de,$9c00
    ld b,35
    call VideoCopy
    ld a,1
    ldh [rVBK],a
    ld hl,sCardInk
    ld b,35
    call VideoCopy
    ; Both map planes and one title need 86 blocks.
    ldh a,[hRibbonTiles+1]
    and a
    jr z,.ready
    ld h,a
    ldh a,[hRibbonTiles]
    ld l,a
    ASSERT BANK(ResultWords) == BANK(LevelHalves) && BANK(ResultWords) == BANK(GhostHigh)
    ld a,BANK(ResultWords)
    ld [$2000],a
    ld de,$9000+114*16
    ld b,13
    call VideoCopy
    xor a
    ldh [hRibbonTiles+1],a
.ready:
    ldh a,[hArcadeGame]
    ld [$2000],a
    xor a
    ldh [rVBK],a
    ld a,$89
    ldh [rLCDC],a
    ldh a,[hCardKind]
    cp CARD_LOSS
    jp z,FloatGhost
    dec a
    ret nz
    ld hl,hRibbonClock
    inc [hl]
    ldh a,[sRecord]
    and a
    jr z,.rotate
    ld a,[hl]
    and 31
    cp 7
    ld a,1
    jr nc,.shine
    inc a
.shine:
    ; The record announcement has one position on all three cards.
    ld [sCard+8*32+2],a
    ld [sCard+8*32+17],a
.rotate:
    ld a,[hl]
    cp 110
    ret c
    ld [hl],0
    ldh a,[hResult]
    cp 2
    ret c
    ld hl,hRibbonIndex
    inc [hl]
    cp [hl]
    jr nz,RibbonName
    ld [hl],0
RibbonName:
    ; The final hResult IDs belong to this attempt. Start with the newest
    ; (Grand Champion takes precedence), then acknowledge each in turn.
    ldh a,[hRibbonIndex]
    ld b,a
    ldh a,[hResult]
    cp 2
    jr c,.single
    call TrophyRow
    ld a,b
    add '1'
    ld [de],a
.single:
    ldh a,[hUnread]
    sub b
    add LOW(hPrizes)-1
    ld l,a
    ld h,$ff
    ld b,[hl]
    ld hl,ResultWords
    ld a,b
    dec a
    ASSERT LOW(ResultWords) & 15 == 0
    ld bc,14*16
    call Strip
QueueStrip:
    ld a,l
    ldh [hRibbonTiles],a
    ld a,h
    ldh [hRibbonTiles+1],a
    ret

; The announcement always has its own row, even on a point award.
TrophyRow:
    ld de,sCard+14*32+16
    ret

; Card strings use the letter page, with optional pre-set strips in bank 1.
; Pack the row and logical color in one byte to keep text in fixed ROM.
MACRO LINE
    DEF lineSize\@ EQU STRLEN(\4)
    ASSERT \3 <= ACTIONS
    ASSERT \1 < 18 && \2 + lineSize\@ <= 20
    db \1 * 32 & $ff | \2
    db (\1 >> 3) | (\3 << 2)
    db lineSize\@,\4
ENDM
MACRO CENTER
    LINE \1,(20 - STRLEN(\3)) / 2,\2,\3
ENDM

; DE = first tile. B = cells. A = logical color plus optional bank bit.
CardPaint::
    push hl
    push de
    ld c,a
    and 7
    ld hl,sRamp
    add l
    ld l,a
    ld a,c
    and $28                  ; VRAM bank and optional horizontal flip
    or [hl]
.put:
    ld hl,sCardInk-sCard
    add hl,de
.fill:
    ld [hl+],a
    dec b
    jr nz,.fill
    pop de
    pop hl
    ret

; Each descriptor starts with a relative offset, with $ff reserved for
; the terminator (column 31 is always outside the visible area).
CardLines:
    ld a,[hl+]
    cp $ff
    ret z
    ld e,a
    ld a,[hl+]
    ld c,a
    and 3
    add HIGH(sCard)
    ld d,a
    ld a,[hl+]
    ld b,a
    push bc
    ld a,c
    rrca
    rrca
    call CardPaint
    pop bc
    call CopyLine
    jr CardLines

; Emblem A at DE in logical color C. Each row has two adjacent tiles.
CardBadge:
    ld b,2
    push af
    ld a,c
    push bc
    call CardPaint
    pop bc
    pop af
    ld [de],a
    inc a
    inc de
    ld [de],a
    inc a
    ret
TallBadge:
    push de
    call CardBadge
    pop de
    push af
    ld hl,32
    add hl,de
    ld d,h
    ld e,l
    pop af
PairBadge:
    push de
    call CardBadge
    pop de
    push af
    ld hl,32
    add hl,de
    ld d,h
    ld e,l
    pop af
    jp CardBadge

; HL points to a pre-set strip. DE is tile 0 on its destination row.
CardStrip:
    ld b,20
PartialStrip:
    push bc
    or 8
    call CardPaint
    pop bc
    jp CopyLine

; A = card kind. Build the frame before placing any type or illustrations.
CardFrame:
    ldh [hCardKind],a
    ldh a,[hArcadeGame]
    dec a
    ld e,a
    add a
    add a
    add e
    ld e,a
    ld d,0
    ld hl,.ramps
    add hl,de
    ld de,sRamp
    ld b,ACTIONS+1
    call CopyLine
    ld hl,sCard
    ld b,18
    ld a,' '
    call .fill
    ld a,[sRamp+PAPER]
    ld b,18
    call .fill
    ld de,sCard+2*32
    jr .rail
.fill:
    REPT 32
        ld [hl+],a
    ENDR
    dec b
    jr nz,.fill
    ret
.rail:
    ld hl,.rule
    ld b,20
    jp CopyLine
.rule:
    db 92,94
    ds 16,91
    db 95,93
.ramps:
    ; PAPER, HONEY, ICE, BLUSH, ACTIONS. Loss uses the same rows as pause.
    db 0,1,3,2,7  ; Magic
    db 3,5,6,4,7  ; Court
    db 3,5,6,4,0  ; Puddle
    ASSERT @ - .ramps == 3 * (ACTIONS + 1)

; Magic pauses and losses name the room in play. Only a full stage
; clear uses the landmark on the map.
CardName:
    ld de,sCard+4*32
CurrentName:
    ldh a,[hArcadeGame]
    cp MAGIC_BANK
    jr nz,PlaceName
    ld hl,wRoomName
    ld a,ICE
    ld b,20
    jp PaintText
ResultName:
    ld de,sCard+10*32
PlaceName:
    ld a,ICE
    ld b,20
    call CardPaint
    ld a,BANK(CardNames)
    ld [$2000],a
    ld hl,CardNames
    ldh a,[hArcadeGame]
    cp MAGIC_BANK
    jr z,.room
    ld hl,CardNames+MAP_STAGES*20
    cp SURVIVAL_BANK
    jr z,.room
    ld hl,CardNames+2*MAP_STAGES*20
.room:
    ldh a,[sCursor]
    dec a
    ld bc,20
    call Strip
    ld b,20
    call CopyLine
    ldh a,[hArcadeGame]
    ld [$2000],a
    ret

; Format the two values once. Scratch space is outside the visible
; twenty cells. Don't present a target before this stage has a record.
CardBase:
    push hl
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.labels
    ld de,sPoints
    ld b,6
    call CopyLine
    push de
    ld de,sTargetText
    ld b,5
    call CopyLine
    pop de
    pop hl
    call .digits
    add 6
    ld [sPointsWidth],a
    xor a
    ld [sTargetWidth],a
    call ActiveProfile
    ldh a,[sCursor]
    call BestAddress
    ld a,[hl+]
    or [hl]
    inc hl
    or [hl]
    ret z
    dec hl
    dec hl
    ld de,sTargetText+5
    call .digits
    add 5
    ld [sTargetWidth],a
    ret
.digits:
    push de
    inc hl
    inc hl
    ld de,sCard+21
    ld bc,'0'*256+' '
    call ScoreDigits
    ld b,d
    inc b
    ld a,b
    pop de
    push af
    call CopyLine
    pop af
    ret
.labels:
    db "SCORE BEST "

; C = center column in the row at DE, A = ink, B = width, HL = text.
CenterText:
    push af
    ld a,c
    add e
    ld e,a
    ld a,b
    inc a
    srl a
    ld c,a
    ld a,e
    sub c
    ld e,a
    pop af
PaintText:
    push bc
    call CardPaint
    pop bc
    jp CopyLine

; Keep ordinary scores together, with room for both full seven-digit
; fields on two lines in the limit case.
PausePoints:
    call CardName
    ld a,[sPointsWidth]
    ld b,a
    ld hl,sPoints
    ld de,sCard+6*32
    ld a,[sTargetWidth]
    and a
    jr z,.single
    add b
    cp 21
    jr nc,.wide
    cp 18
    jr nc,.compact
    inc de
    ld a,PAPER
    call PaintText
    ld a,[sTargetWidth]
    ld b,a
    ld a,LOW(sCard+6*32+19)
    sub b
    ld e,a
    ld hl,sTargetText
    ld a,PAPER
    jp PaintText
.compact:
    ; Two proportional labels keep the margins on a four-digit replay.
    inc de
    ld hl,SmallScore
    ld a,PAPER
    ld b,4
    call PartialStrip
    ld hl,sPoints+6
    ld a,[sPointsWidth]
    sub 6
    ld b,a
    call CopyLine
    ld a,[sTargetWidth]
    sub 5
    ld b,a
    ld a,LOW(sCard+6*32+15)
    sub b
    ld e,a
    push bc
    ld hl,SmallBest
    ld b,4
    ld a,PAPER
    call PartialStrip
    pop bc
    ld hl,sTargetText+5
    ld a,PAPER
    jp PaintText
.wide:
    ld de,sCard+5*32
    ld c,10
    ld a,PAPER
    call CenterText
    ld hl,sTargetText
    ld a,[sTargetWidth]
    ld b,a
    ld de,sCard+7*32
    ld a,PAPER
    ld c,10
    jp CenterText
.single:
    ld c,10
    ld a,PAPER
    jp CenterText

; All three games share the same loss card. The signed title
; slots are free because a loss cannot award a trophy. The game sheets
; stay intact, even if A is pressed on the first frame after a loss.
LossCard::
    ld a,CARD_LOSS
    call CardFrame
    call RetryKeys
    ld hl,.layout
    call CardLines
    ldh a,[hArcadeGame]
    cp MAGIC_BANK
    jr z,.magic
    cp SURVIVAL_BANK
    jr nz,.stage
    ld hl,.attempt
    ld a,[savedDuel]
    and a
    jr nz,.retry
    ld a,[objective]
    cp 3
    jr nz,.where
    ld hl,.restart
    jr .where
.retry:
    ld hl,.checkpoint
.where:
    call CardLines
    ldh a,[sCursor]
    add '0'
    ld [sCard+12*32+7],a
    ld a,[objective]
    cp 3
    jr z,.named
    ld a,[bout]
    add '0'
    ld [sCard+12*32+16],a
    jr .named
.magic:
    ld hl,.room
    call CardLines
    ld a,[MagicRoomIndex]
    and 1
    add '1'
    ld [sCard+12*32+16],a
    ldh a,[sCursor]
    add '0'
    ld [sCard+12*32+7],a
    jr .named
.stage:
    ldh a,[sCursor]
    add '0'
    ld [sCard+12*32+12],a
.named:
    ld de,sCard+14*32
    call CurrentName
    xor a
    ldh [hRibbonClock],a
    ld hl,GhostHigh
    jp QueueStrip

; One descriptor per contiguous group of tiles with the same ink.
; High attribute bits select the streamed page and mirrored right side.
MACRO LOSS_CELLS
    ASSERT 0 <= (\1) && (\1) < 18 && (\2) + _NARG - 3 <= 20
    ASSERT ((\3) & ~$2b) == 0
    db ((\1)*32 & $ff) | (\2), ((\1) >> 3) | ((\3) << 2)
    SHIFT 3
    db _NARG
    REPT _NARG
        db \1
        SHIFT
    ENDR
ENDM
.layout:
    CENTER 1,BLUSH,"YOU DIED"
    LOSS_CELLS 1,4,BLUSH,119
    LOSS_CELLS 1,15,BLUSH,119
    LOSS_CELLS 3,9,HONEY+8,114
    LOSS_CELLS 3,10,HONEY+$28,114
    LOSS_CELLS 4,8,ICE+8,115,116
    LOSS_CELLS 4,10,ICE+$28,116,115
    LOSS_CELLS 5,7,ICE+8,117,118,119
    LOSS_CELLS 5,10,ICE+$28,119,118,117
    LOSS_CELLS 6,7,ICE+8,120,121,122
    LOSS_CELLS 6,10,ICE+$28,122,121,120
    LOSS_CELLS 7,8,ICE+8,123,124
    LOSS_CELLS 7,10,ICE+$28,124,123
    LOSS_CELLS 8,9,ICE+8,125,126,127
    LOSS_CELLS 4,6,HONEY,2
    LOSS_CELLS 7,5,ICE,1
    LOSS_CELLS 4,14,ICE,1
    LOSS_CELLS 6,13,HONEY,2
    CENTER 10,PAPER,"MONGO IS APPALLED!"
    LINE 12,6,HONEY,"STAGE   "
    db $ff
.room:
    LINE 12,1,HONEY,"STAGE 1   ROOM 1  "
    db $ff
.attempt:
    LINE 12,1,HONEY,"STAGE 1   WAVE 1  "
    db $ff
.checkpoint:
    LINE 12,1,HONEY,"STAGE 1 BOSS RETRY"
    db $ff
.restart:
    LINE 12,1,HONEY,"STAGE 1 FROM START"
    db $ff
PURGE LOSS_CELLS

; Use the trophy timer only on this card. Each new pose costs the same
; transfer as a title, with no delay before retry, map or upgrades.
FloatGhost:
    ld hl,hRibbonClock
    inc [hl]
    ld a,[hl]
    and 15
    ret nz
    ld a,[hl]
    swap a
    and 3
    add a
    ld c,a
    ld b,0
    ld hl,.poses
    add hl,bc
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    jp QueueStrip
.poses:
    dw GhostHigh, GhostDown, GhostLow, GhostUp

; Use a pair of hand-cut emblems for the active game. The final stop
; trades these for two gold cups and a laurel wreath.
CardHeader:
    ld a,6 ; selected badge, installed during BeginLaunch
    ld de,sCard+1
    ld c,ICE
    call TallBadge
    ld de,sCard+17
    ld a,24
    ld c,HONEY
    jp TallBadge
FinalHeader:
    ld de,sCard+1
    ld a,96
    ld c,HONEY
    call TallBadge
    ld de,sCard+17
    ld a,96
    jp TallBadge

; The map and result use the same stage number in every game.
ClearHeading:
    ld a,114
StageHeading:
    push af
    ld de,sCard+32+4
    ld a,HONEY
    ld b,12
    call CardPaint
    ld a,102 ; STAGE uses the five tiles before the number
    REPT 5
        ld [de],a
        inc a
        inc de
    ENDR
    ldh a,[sCursor]
    add '0'
    ld [de],a
    ld hl,sCard+32+10
    pop af
    REPT 5
        ld [hl+],a
        inc a
    ENDR
    ret

; HL = packed score, C = horizontal center, A = logical ink.
; Format one number at a time in the invisible columns of row four.
LargeScore:
    push af
    push bc
    inc hl
    inc hl
    ld de,sCard+4*32+21
    ld bc,'0'*256+' '
    call ScoreDigits
    pop bc
    inc d
    ld b,d
    ld a,d
    inc a
    srl a
    ld e,a
    ld a,c
    sub e
    add LOW(sCard+4*32)
    ld e,a
    ; Leave a full tile of space between a save warning and its score.
    ldh a,[hCardKind]
    cp 2
    ld a,e
    jr nz,.normal
    add 32
.normal:
    add 32
    ld e,a
    ld d,HIGH(sCard+4*32)
    pop af
    or 8
    push af
    push bc
    call CardPaint
    pop bc
    pop af
    push hl
    push bc
    ld h,d
    ld l,e
    ld bc,32
    add hl,bc
    pop bc
    push de
    ld d,h
    ld e,l
    push bc
    call CardPaint
    pop bc
    pop de
    pop hl
.large:
    ld a,[hl+]
    sub '0'
    ld [de],a
    add 10
    ld c,a
    ld a,e
    add 32
    ld e,a
    ld a,c
    ld [de],a
    ld a,e
    sub 32
    ld e,a
    inc de
    dec b
    jr nz,.large
    ret

; A held or rapidly tapped gameplay B cannot back out of a fresh result.
; Arm once on the transition, even for games which redraw losses every tick.
DEF BACK_RELEASE EQU 15
GuardBack::
    ld a,BACK_RELEASE
    ldh [hBackGuard],a
    ret
ResultKeys::
    ld hl,hBackGuard
    ld c,a
    ld a,[hl]
    and a
    ld a,c
    ret z
    bit 5,b
    jr z,.quiet
    ld [hl],BACK_RELEASE
    res 5,a
    ret
.quiet:
    dec [hl]
    ret

ResultFooter:
    ld de,sCard+16*32
    ld a,ACTIONS
    jp CardStrip

; The two fields never change meaning. A tie or a lower replay still
; shows this attempt beside the game's unchanged total. A failed save
; gets its own warning instead of implying the record was committed.
ClearCard:
    push hl
    call GuardBack
    ld a,1
    call CardFrame
    call CardHeader
    ld hl,KeysAdvance
    ldh a,[hArcadeGame]
    cp SURVIVAL_BANK
    jr nz,.footer
    ld hl,KeysCourt
.footer:
    call ResultFooter
    call ResultNotice
    cp 4
    jp z,.failed
    ld hl,.scores
    call CardLines
    pop hl
    ld c,5
    ld a,PAPER
    call LargeScore
    call ActiveProfile
    ld l,P_TOTAL
    ld c,15
    ld a,ICE
    call LargeScore
    ldh a,[sRecord]
    and a
    jr z,.target
    ld hl,.record
    call CardLines
    jr .award
.target:
    ld de,sCard+8*32
    call ReplayBest
.award:
    ldh a,[hResult]
    and a
    ret z
    call TrophyRow
    push de
    ld a,e
    sub 15
    ld e,a
    ld a,3
    ld [de],a
    ld b,1
    ld a,HONEY
    call CardPaint
    inc de
    ld a,PAPER+8
    ld b,14
    call CardPaint
    ld b,14
    call StreamCells
    pop de
    ld b,3
    ld a,HONEY
    call CardPaint
    ldh a,[hResult]
    cp 2
    jr nc,.multiple
    ld hl,.new
    ld b,3
    call CopyLine
    jp RibbonName
.multiple:
    inc de
    ld a,'/'
    ld [de],a
    inc de
    ldh a,[hResult]
    add '0'
    ld [de],a
    jp RibbonName
.failed:
    ld a,2
    ldh [hCardKind],a
    ld hl,.warning
    call CardLines
    pop hl
    ld c,10
    ld a,PAPER
    jp LargeScore
.new:
    db "NEW"
.scores:
    LINE 4,2,PAPER,"STAGE"
    LINE 4,12,ICE,"TOTAL"
    db $ff
.record:
    CENTER 8,HONEY," NEW STAGE BEST "
    db $ff
.warning:
    CENTER 4,BLUSH,"NOT SAVED"
    CENTER 14,BLUSH,"CHECK CARTRIDGE"
    db $ff

ReplayBest:
    ldh a,[hMatched]
    and a
    jr z,.lower
    ld hl,.matched
    ld b,12
    jr .show
.lower:
    push de
    ld hl,.label
    ld de,sTargetText
    ld b,5
    call CopyLine
    call ActiveProfile
    ldh a,[sCursor]
    call BestAddress
    call CardBase.digits
    add 5
    ld b,a
    ld hl,sTargetText
    pop de
.show:
    ld c,10
    ld a,PAPER
    jp CenterText
.matched:
    db "MATCHED BEST"
.label:
    db "BEST "

FinishKeys:
    call FinalHeader
    ld hl,Bough0
    FOR I,4
        FOR SIDE,2
            ld de,sCard+(9+I)*32+18*SIDE
            ld a,HONEY+$20*SIDE
            ld b,2
            call PartialStrip
        ENDR
    ENDR
    ld hl,KeysCourtFinal
    ldh a,[hArcadeGame]
    cp SURVIVAL_BANK
    jr z,.footer
    ld hl,KeysFinal
.footer:
    call ResultFooter
    ; The final six tiles share the lettering page with the emblem.
    ld de,sCard+16*32+14
    ld b,6
    ld a,ACTIONS
    call CardPaint
    ldh a,[hCelebrate]
    and a
    ret z
    ld de,sCard+16*32+2
    ld hl,EndingWord
    ld b,4
    ld a,ACTIONS
    jp PaintText

; All three games take this route only for A on a final clear. Preserve
; the normal game exit, including Court's switch back to single speed.
FinalResult::
    ldh a,[hCelebrate]
    and a
    jp z,ArcadeExit
    inc a
    ldh [hCelebrate],a
    jp ArcadeExit

RetryKeys:
    ld hl,KeysRetry
    ldh a,[hArcadeGame]
    cp SURVIVAL_BANK
    jp nz,ResultFooter
    ld hl,KeysCourtRetry
    jp ResultFooter

; First-room break. No stage best, trophy ribbon or save until Room 2.
; HL = current points, B = sweeps, A = remaining hearts before recovery.
MagicInterval::
    push af
    push bc
    call CardBase
    call CardName
    ld hl,.layout
    call CardLines
    ldh a,[sCursor]
    add '0'
    ld [sCard+12*32+7],a
    ld hl,sPoints
    ld a,[sPointsWidth]
    ld b,a
    ld c,10
    ld de,sCard+6*32
    ld a,PAPER
    call CenterText
    pop bc
    ld a,b
    and a
    ld hl,.bonus
    call nz,CardLines
    pop af
    cp 3
    ld hl,.full
    jr nc,.hearts
    ld hl,.heal
.hearts:
    call CardLines
    ld a,[MagicRoomIndex]
    ld hl,RoomNames+20
    ld bc,20
    call Strip
    ld de,sCard+13*32
    ld b,20
    ld a,ICE
    call PaintText
    ld hl,KeysAdvance+1  ; A NEXT
    ld de,sCard+16*32+8
    ld a,ACTIONS
    ld b,4
    jp PartialStrip
.layout:
    CENTER 1,HONEY,"ROOM 1 CLEAR"
    LINE 12,1,HONEY,"STAGE 1   ROOM 2"
    db $ff
.bonus:
    CENTER 8,HONEY,"ONE POUNCE +500"
    db $ff
.full:
    CENTER 10,BLUSH,"***"
    db $ff
.heal:
    CENTER 10,BLUSH,"+1 HEART"
    db $ff

MagicClear::
    ; B is the best chain across both rooms, D the number of sweeps.
    push bc
    push de
    call ClearCard
    ldh a,[sCursor]
    cp MAP_STAGES
    jr z,.last
    call ClearHeading
    pop de
    pop bc
    ld a,d
    and a
    jr z,.normal
    ld a,b
    cp 7
    jp nc,.perfect
.normal:
    push bc
    push de
    call ResultName
    pop de
    pop bc
    jr .feat
.last:
    call FinishKeys
    ld hl,.final
    call CardLines
    pop de
    pop bc
.feat:
    ld a,d
    cp 2
    ld hl,.both
    jp z,CardLines
    cp 1
    ld hl,.one
    jp z,CardLines
    ld a,b
    cp 2
    jr nc,.streak
    ld hl,.rooms
    jp CardLines
.streak:
    add '0'
    push af
    ld hl,.chain
    call CardLines
    pop af
    ld [sCard+12*32+12],a
    ret
.final:
    CENTER 1,HONEY,"ALL 9 STAGES"
    CENTER 10,ICE,"BRAVO, CHAMPION!"
    db $ff
.both:
    CENTER 12,HONEY,"TWO SWEEPS +1000"
    db $ff
.one:
    CENTER 12,HONEY,"ONE POUNCE +500"
    db $ff
.perfect:
    ; A seven-foe pounce has five lines below the score. Alternate
    ; whole and half rows so each label has the same 12-pixel pitch.
    push de
    ld de,sCard+9*32
    call PlaceName
    ld hl,.bow
    call CardLines
    pop de
    ld a,d
    cp 2
    ld hl,.both
    call z,CardLines
    ld de,sCard+9*32
    ld a,ICE+8
    call .shift
    ld de,sCard+12*32
    ld a,HONEY+8
.shift:
    ; Shift a row of Magic lettering four pixels. The halves share
    ; glyphs in the same signed region as Court's power list.
    push de
    push af
    ld b,20
    call CardPaint
    ld hl,32
    add hl,de
    ld d,h
    ld e,l
    ld b,20
    pop af
    call CardPaint
    pop de
    ld b,20
.letter:
    ld a,[de]
    sub ' '
    add a
    ld l,a
    ld h,0
    push bc
    ld bc,BowGlyphs
    add hl,bc
    ld a,[hl+]
    ld [de],a
    ld a,[hl]
    ld hl,32
    add hl,de
    ld [hl],a
    inc de
    pop bc
    dec b
    jr nz,.letter
    ret
.bow:
    CENTER 11,HONEY,"TAKE A BOW!"
    CENTER 12,HONEY,"ONE POUNCE +500"
    db $ff
.chain:
    LINE 12,6,PAPER,"CHAIN 0"
    db $ff
.rooms:
    CENTER 12,PAPER,"BOTH ROOMS CLEAR"
    db $ff

MagicBreak::
    and a
    jr z,.lost
    push bc
    call CardBase
    call PauseHeading
    ld hl,.left
    call CardLines
    pop bc
    ld a,b
    add '0'
    ld [sCard+9*32+11],a
    ld a,[MagicRoomIndex]
    and 1
    add '1'
    ld [sCard+9*32+7],a
    ld de,sCard+12*32
    jp PauseChoices
.lost:
    ; Magic calls Draw every tick. Upload the portrait once per defeat.
    ldh a,[hCardKind]
    cp CARD_LOSS
    ret z
    jp LossCard
.left:
    LINE 9,2,ICE,"ROOM 1   0 LEFT"
    db $ff

PuddleClear::
    push af
    call ClearCard
    ldh a,[sCursor]
    cp 9
    jr z,.final
    call ClearHeading
    call ResultName
    jr .gates
.final:
    call FinishKeys
    ld hl,.lights
    call CardLines
.gates:
    pop af
    and a
    ld hl,.clean
    jp z,CardLines
    cp 1
    ld hl,.one
    jp z,CardLines
    push af
    ld hl,.misses
    call CardLines
    pop af
    ld de,sCard+12*32+6
    ld c,'0'
    cp 10
    jp nc,TileNumber
    add c
    ld [de],a
    ret
.lights:
    CENTER 1,HONEY,"27 GATES LIT"
    CENTER 10,ICE,"MONGO, WE WON!"
    db $ff
.clean:
    CENTER 12,HONEY,"NO MISSES!"
    db $ff
.one:
    CENTER 12,PAPER,"1 MISS"
    db $ff
.misses:
    LINE 12,5,PAPER,"   MISSES"
    db $ff

CourtClear::
    push bc
    call ClearCard
    ldh a,[sCursor]
    cp 9
    jr z,.final
    call ClearHeading
    call ResultName
    pop bc
    ld a,[sCourtFrom]
    and a
    jr z,.notice
    ld a,[sEquipped]
    and a
    jr z,.notice
    ld de,sCard+12*32+1
    jp EquippedLine
.notice:
    ld a,[sCourtGain]
    and a
    jr nz,.point
    ld a,c
    and a
    jr nz,.boss
    ld a,b
    cp 3
    jr z,.full
    cp 1
    ld hl,.one
    jp z,CardLines
    push af
    ld hl,.hearts
    call CardLines
    pop af
    add '0'
    ld [sCard+12*32+3],a
    ret
.full:
    ld a,[wasHit]
    and a
    ld hl,.flawless
    jp z,CardLines
    ld hl,.healed
    jp CardLines
.boss:
    cp 9
    ld hl,.maximum
    jp z,CardLines
    ldh a,[sCursor]
    cp 6
    ld hl,.keeper
    jp z,CardLines
    ld hl,.won
    jp CardLines
.final:
    pop bc
    call FinishKeys
    ld hl,.all
    call CardLines
    ld a,[sCourtFrom]
    and a
    ld hl,.salute
    jp nz,CardLines
    ld a,[sCourtGain]
    and a
    jp z,CardLines
.point:
    ; A higher replay can also cross a milestone. Keep the announcement
    ; distinct from both the score and the rotating trophy below it.
    ld hl,.single
    cp 1
    jr z,.show
    ld hl,.many
.show:
    push af
    call CardLines
    pop af
    add '0'
    ld [sCard+12*32+3],a
    ret
.single:
    LINE 12,2,HONEY,"+1 UPGRADE POINT"
    db $ff
.many:
    LINE 12,2,HONEY,"+2 UPGRADE POINTS"
    db $ff
.all:
    CENTER 1,HONEY,"ALL 9 STAGES!"
    db $ff
.salute:
    CENTER 10,ICE,"OUR PUBLIC"
    CENTER 12,HONEY,"ADORES US!"
    db $ff
.flawless:
    CENTER 12,HONEY,"NO HITS +500"
    db $ff
.healed:
    CENTER 12,HONEY,"ALL HEARTS BACK!"
    db $ff
.keeper:
    CENTER 12,HONEY,"KEEPER DOWN!"
    db $ff
.maximum:
    CENTER 12,HONEY,"MAX BOSS BONUS!"
    db $ff
.won:
    CENTER 12,HONEY,"DOZER DOWN!"
    db $ff
.hearts:
    LINE 12,3,PAPER,"3 HEARTS LEFT"
    db $ff
.one:
    CENTER 12,PAPER,"1 HEART LEFT"
    db $ff

; Assign the streamed tiles in order. B = visible cells (up to 14).
StreamCells:
    ld a,114
.next:
    ld [de],a
    inc de
    inc a
    dec b
    jr nz,.next
    ret

; Only the equipped effect is active. Show that effect here, and keep
; all buying and switching on the separate Upgrades page.
CourtGuide::
    ld a,3
    call CardFrame
    call CardHeader
    ld hl,.controls
    call CardLines
    ld a,[favor]
    and a
    jr z,.plain
    ld hl,.quick
    dec a
    jr z,.named
    ld hl,.magnet
    dec a
    jr z,.named
    ld hl,.surge
.named:
    call CardLines
.plain:
    ld a,121
    ld [sCard+3*32+1],a
    ld a,40
    ld [sCard+5*32+2],a
    inc a
    ld [sCard+5*32+11],a
    ld a,122
    ld [sCard+7*32+3],a
    ld hl,.buttons
    call ChoiceKeys
    ld de,sCard+10*32+1
    call EquippedLine
    ; With nothing equipped, preview the standard automatic shot.
    ld hl,sEquipped
    ld a,[hl]
    and a
    jp z,ShowPower
    dec a
    ld hl,sOwned
    jp ShowPower
.quick:
    CENTER 8,HONEY,"FAVOR  QUICK DASH"
    db $ff
.magnet:
    CENTER 8,HONEY,"CRYSTAL MAGNET"
    db $ff
.surge:
    CENTER 8,HONEY,"FAVOR  LONG SURGE"
    db $ff
.controls:
    CENTER 1,HONEY,"CONTROLS"
    LINE 3,1,ICE,"  MOVE   AUTO FIRE"
    LINE 5,2,PAPER,"  DASH"
    LINE 5,11,PAPER,"  NOVA"
    LINE 7,1,ICE,"6   NOVA+FAST FIRE"
    db $ff
.buttons:
    db 40," RESUME  ",41," BACK"
    ASSERT @ - .buttons == 16

; One persistent balance and equipped power, available from every stop.
CourtEditor::
    ldh [hPickCursor],a
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.title
    call CardLines
    ld hl,AllStages
    ld de,sCard+1*32+11
    ld a,ICE
    ld b,6
    call PartialStrip
    ld a,[sArena+P_ERROR]
    and a
    ld hl,.warning
    jr nz,.status
    ld a,[sCourtLeft]
    cp 1
    ld hl,.one
    jr z,.status
    ld hl,.many
.status:
    call CardLines
    ld a,[sArena+P_ERROR]
    and a
    jr nz,.progress
    ld a,[sCourtLeft]
    add '0'
    ld [sCard+3*32+2],a
.progress:
    call .previewChange
    ld de,sCard+7*32+1
    call EquippedLine
    ld hl,KeysUpgrade
    call ResultFooter
    ld hl,LevelHalves
    call QueueStrip
    call PowerList
    ldh a,[hPickCursor]
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    ld a,[sEquipped]
    dec a
    cp e
    jr z,.equipped
    ld a,[hl]
    and a
    jr nz,.owned
.equipped:
    ; Only a different unlocked power can replace the current one.
    ld de,sCard+16*32+7
    ld b,8
    ld a,PAPER+8
    call CardPaint
.owned:
    ld a,[hl]
    cp 2
    jr z,.dim
    ld a,[sCourtLeft]
    and a
    jr nz,.example
.dim:
    ld de,sCard+16*32
    ld b,7
    ld a,PAPER+8
    call CardPaint
.example:
    ldh a,[hPickCursor]
    ld hl,sOwned
    jp ShowPower
; Warn before a purchase or switch that will give up a boss retry.
; An unselected power can be upgraded without losing it.
.previewChange:
    ld a,[savedDuel]
    and a
    jp z,PointProgress
    ldh a,[hPickCursor]
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    ld a,[sEquipped]
    and a
    jr z,.buy
    dec a
    cp e
    jr z,.buy
    ld a,[hl]
    and a
    jp z,PointProgress
    ld hl,.swap
    jp CardLines
.buy:
    ld a,[sCourtLeft]
    and a
    jp z,PointProgress
    ld a,[hl]
    cp 2
    jp nc,PointProgress
    ld hl,.rank
    jp CardLines
.swap:
    CENTER 5,BLUSH,"SWAP LOSES RETRY"
    db $ff
.rank:
    CENTER 5,BLUSH,"BUY LOSES RETRY"
    db $ff
.title:
    LINE 1,3,HONEY,"UPGRADES"
    db $ff
.one:
    LINE 3,2,ICE,"1 POINT TO SPEND"
    db $ff
.many:
    LINE 3,2,ICE,"0 POINTS TO SPEND"
    db $ff
.warning:
    CENTER 3,BLUSH,"NOT SAVED"
    db $ff

; The same packed-BCD thresholds drive the display and the award.
PointProgress:
    ld a,[sCourtEarned]
    cp COURT_POINTS
    ld hl,.complete
    jp z,CardLines
    ld e,a
    ld d,0
    ld hl,CourtMilestones
    add hl,de
    ld a,[hl]
    ld [sTargetText+1],a
    xor a
    ld [sTargetText],a
    ld [sTargetText+2],a
    ld hl,sArena+P_TOTAL
    ld de,sPoints
    call CardBase.digits
    push af
    ld a,'/'
    ld [de],a
    inc de
    ld hl,sTargetText
    call CardBase.digits
    pop bc
    add b
    inc a
    ld b,a
    ld hl,sPoints
    ld de,sCard+5*32+8
    ld a,PAPER
    call PaintText
    ld de,sCard+5*32+1
    ld hl,NextPoint
    ld b,7
    ld a,PAPER
    jp PartialStrip
.complete:
    CENTER 5,PAPER,"EQUIP ONE POWER"
    db $ff

; DE points at the first inset cell. The name follows a compact label.
EquippedLine:
    ld hl,EquippedWord
    ld b,5
    ld a,ICE
    call PartialStrip
    inc de
    inc de
    ld a,[sEquipped]
    and a
    ld hl,.none
    jr z,.show
    dec a
    ld hl,PowerNames+2
    ld bc,13
    call Strip
.show:
    ld b,10
    ld a,PAPER
    jp PaintText
.none:
    db "NONE      "

; Put Mongo halfway between the two other powers on a 12-pixel pitch.
; The middle label uses both halves of the icon or its three letters.
PowerList:
    FOR I,2
        ld de,sCard+(10+I)*32+1
        ld hl,GuideMongo{d:I}
        ld b,8
        call CopyLine
        ld de,sCard+(10+I)*32+1
        ldh a,[hPickCursor]
        dec a
        ld a,HONEY
        jr z,.paint{d:I}
        ld a,' '
        ld [de],a
        inc de
        ld a,BLUSH
        ld b,1
        call CardPaint
        ld a,PAPER
        jr .level{d:I}
.paint{d:I}:
        ld b,8
        call CardPaint
        ld a,HONEY
.level{d:I}:
        or 8
        push af
        ld de,sCard+(10+I)*32+15
        ld a,[sOwned+1]
        and a
        jr nz,.letters{d:I}
        inc de
        ld a,114+I*7
        ld [de],a
        ld b,1
        jr .color{d:I}
.letters{d:I}:
        dec a
        ld a,115+I*7
        jr z,.write{d:I}
        add 3
.write{d:I}:
        ld [de],a
        inc de
        inc a
        ld [de],a
        inc de
        inc a
        ld [de],a
        dec de
        dec de
        ld b,3
.color{d:I}:
        pop af
        call CardPaint
    ENDR
    FOR I,0,3,2
        ld de,sCard+(9+I*3/2)*32+2
        ld hl,PowerNames+I*13
        ld b,13
        call CopyLine
        ld hl,.levels
        ld a,[sOwned+I]
        ld bc,3
        call Strip
        ld b,3
        call CopyLine
        ld de,sCard+(9+I*3/2)*32+1
        ldh a,[hPickCursor]
        cp I
        jr nz,.plain{d:I}
        ld a,4
        ld [de],a
        ld b,17
        ld a,HONEY
        jr .ink{d:I}
.plain{d:I}:
        inc de
        ld b,1
        ld a,BLUSH
.ink{d:I}:
        call CardPaint
    ENDR
    ret
.levels:
    db " ",123," ","LV1","MAX"

PowerNames:
    db 5, " FAST CAST  "
    db 30," MONGO      "
    db 31," DASH BLAST "
    ASSERT @ - PowerNames == 3*13

DEF DUEL_FAST EQU 12        ; last description, only on a live boss's Controls card
ShowPower:
    ld e,a
    ld d,0
    add hl,de
    ld b,a
    add a
    add b
    ld b,a
    ; In the guide show the current effect. In Upgrades preview
    ; the first unlock or show the benefit before spending again.
    ldh a,[hCardKind]
    cp 3
    ld a,[hl]
    jr nz,.preview
    add b
    cp 2                    ; Fast Cast MAX
    jr nz,.kind
    ld a,[objective]
    cp 3                    ; duel
    ld a,2
    jr nz,.kind
    ld a,DUEL_FAST
    jr .kind
.preview:
    and a
    jr z,.unlock
    cp 1
    jr nz,.level
    ld a,[sCourtLeft]
    and a
    jr z,.unlock
    ld a,b
    add 2
    ldh [hPowerKind],a
    ld a,e
    add 9
    jr .caption
.unlock:
    ld a,1
.level:
    add b
.kind:
    ldh [hPowerKind],a
.caption:
    ld hl,.descriptions
    ld bc,12
    call Strip
    call PreviewStart
    push de
    ld a,e
    add 32+6
    ld e,a
    ld b,12
    ld a,ICE
    call PaintText
    pop de
.full:
    REPT 3
        ld b,5
        ld a,HONEY
        call CardPaint
        ld hl,32
        add hl,de
        ld d,h
        ld e,l
    ENDR
.animate:
    xor a
    ldh [hPowerClock],a
    jp PowerExample.draw
.descriptions:
    db "3 SHOTS/SEC "
    db "4 SHOTS/SEC "
    db "5 SHOTS/SEC "
    db "NO GUARD    "
    db "AUTO BITES  "
    db "TWO MONGOS  "
    db "DASH ONLY   "
    db "DASH + BURST"
    db "WIDE BURST  "
    db "4",4,"5 SHOTS/S "
    db "1",4,"2 MONGOS  "
    db "2",4,"4 DAMAGE  "
    ASSERT @ - .descriptions == DUEL_FAST*12
    db "6 SHOTS/SEC "

PreviewStart:
    ld de,sCard+13*32+1
    ldh a,[hCardKind]
    cp 3
    ret nz
    ld de,sCard+12*32+1
    ret

; A five-tile illustration lives between the names and the footer. Only
; change the card buffer. Never touch actor slots or a trophy ribbon.
PowerExample::
    ld hl,hPowerClock
    inc [hl]
    ldh a,[hPowerKind]
    cp DUEL_FAST
    jr z,.draw
    cp 3
    jr c,.draw
    ld a,[hl]
    and 7
    ret nz
.draw:
    call .compose
    call PreviewStart
    FOR I, 3
        ld hl,sCard+(11+I)*32+21
        ld b,5
        call CopyLine
        IF I < 2
            ld a,e
            add 32-5
            ld e,a
        ENDC
    ENDR
    ASSERT LOW(sCard+8*32) == 0
    ret
.compose:
    ld hl,sCard+11*32+21
    ld de,32-5
    ld a,' '
    REPT 3
        REPT 5
            ld [hl+],a
        ENDR
        add hl,de
    ENDR
    ldh a,[hPowerClock]
    rrca
    rrca
    rrca
    and 7
    ld c,a
    ld b,0
    ldh a,[hPowerKind]
    cp DUEL_FAST
    jr nz,.rank
    ld a,3
    jr .bolt
.rank:
    cp 3
    jr c,.bolt
    cp 6
    jr nc,.dash
    ld hl,sCard+12*32+23
    ld [hl],112
    cp 3
    ret z
    push af
    call .orbit
    pop af
    cp 5
    ret c
    ld a,c
    xor 4
    ld c,a
.orbit:
    ld hl,.ring
    add hl,bc
    ld a,[hl]
    ld hl,sCard+11*32+21
    ld e,a
    add l
    ld l,a
    ld a,e
    cp 32
    ld a,124
    jr c,.mongo
    ld a,e
    cp 64
    ld a,30
    jr c,.mongo
    ld a,125
.mongo:
    ld [hl],a
    ret
.ring:
    db 2,3,36,67,66,65,32,1
.bolt:
    ; The miniature fires at the base cadence of the displayed rank.
    ld e,a
    ld d,0
    ld hl,.cadence
    add hl,de
    ld b,[hl]
    ld a,112
    ld [sCard+12*32+21],a
    ldh a,[hPowerClock]
    cp b
    jr c,.shot
    xor a
    ldh [hPowerClock],a
.shot:
    ld c,a
    ld hl,sCard+12*32+22
.flight:
    cp 5
    jr c,.spark
    inc hl
    sub 5
    jr .flight
.spark:
    ld [hl],5
    ld a,c
    add b
    cp 20
    jr c,.shot
    ret
.cadence:
    COURT_CAST_INTERVALS
.dash:
    ld d,a
    ld a,c
    cp 2
    ld hl,sCard+12*32+21
    jr c,.cat
    cp 3
    jr nz,.land
    ld [hl],113
    inc hl
    jr .cat
.land:
    inc hl
    inc hl
    ld [hl],112
    ld a,d
    cp 6
    ret z
    ld a,c
    cp 6
    ret nc
    ld [hl],31
    ld a,c
    cp 4
    ret c
    ld a,d
    cp 8
    jr nz,.small
    ld a,2
    ld [sCard+12*32+21],a
    ld [sCard+12*32+25],a
.small:
    ld a,126
    ld [sCard+11*32+22],a
    ld [sCard+11*32+24],a
    inc a
    ld [sCard+13*32+22],a
    ld [sCard+13*32+24],a
    ret
.cat:
    ld [hl],112
    ret

; A = fresh buttons, HL = selection, C = last row. Stop at the ends
; so Up from Resume never lands on Restart. Carry means redraw.
MovePause::
    and $0c
    cp $04
    jr z,.up
    cp $08
    jr nz,.same
    ld a,[hl]
    cp c
    jr nc,.same
    inc [hl]
    scf
    ret
.up:
    ld a,[hl]
    and a
    ret z
    dec [hl]
    scf
    ret
.same:
    and a
    ret

PauseHeading:
    call PausePoints
    ld a,34
    jp StageHeading

; DE = first row. Start always resumes, even from a different choice.
PauseChoices:
    push de
    push de
    ld hl,.resume
    ld a,4
    add e
    ld e,a
    ld b,6
    call CopyLine
    ld hl,2*32-6
    add hl,de
    ld d,h
    ld e,l
    ld hl,.map
    ld b,9
    call CopyLine
    pop de
    call PauseCursor
    pop de
    ld a,15
    add e
    ld e,a
    ld a,41
    ld [de],a
    ld b,1
    ; B still resumes when the cursor is on Map, Help or Restart.
    ld a,HONEY
    call CardPaint
    ld hl,KeysBoard
    jp ResultFooter
.resume:
    db "RESUME"
.map:
    db "STAGE MAP"

PauseCursor:
    ld hl,2
    add hl,de
    ld de,64
    ldh a,[hPauseChoice]
    and a
    jr z,.at
    add hl,de
    dec a
    jr z,.at
    add hl,de
.at:
    ld [hl],4
    ld d,h
    ld e,l
    ld a,HONEY
    ld b,16
    jp CardPaint

CourtPause::
    push af
    call CardBase
    call PauseHeading
    ld hl,.help
    call CardLines
    pop af
    and a
    jr nz,.duel
    ld a,[objective]
    cp 3
    jr nz,.goal
    ld hl,.incoming
    call CardLines
    jr .choices
.goal:
    and a
    ld hl,.survive
    jr z,.row
    dec a
    ld hl,.defeat
    jr z,.row
    ld hl,.hunt
.row:
    call CardLines
    ld a,[bout]
    add '0'
    ld [sCard+8*32+6],a
    ld a,[objective]
    and a
    ld a,[remaining]
    jr nz,.count
    ld a,[seconds]
.count:
    ld de,sCard+8*32+18
    ld c,'0'
    call TileNumber
    jr .choices
.duel:
    push af
    ld hl,.bonus
    call CardLines
    pop af
    srl a
    ld b,a
    jr nc,.write
    ld a,'5'
    ld [sCard+8*32+16],a
.write:
    ld a,b
    add '0'
    ld [sCard+8*32+15],a
.choices:
    ld de,sCard+10*32
    jp PauseChoices
.help:
    LINE 14,4,PAPER,"CONTROLS"
    db $ff
.survive:
    LINE 8,1,ICE,"WAVE 1  SURVIVE 00S"
    db $ff
.defeat:
    LINE 8,1,ICE,"WAVE 1  DEFEAT  00"
    db $ff
.hunt:
    LINE 8,1,ICE,"WAVE 1  CROWNS  00"
    db $ff
.incoming:
    CENTER 8,ICE,"BOSS NEXT"
    db $ff
.bonus:
    LINE 8,1,ICE,"BOSS BONUS"
    LINE 8,15,HONEY,"0000"
    db $ff

; A = pause page, B = gates reached, C = choice. Only Restart
; has a question. Stage Map always leaves on the first A press.
PuddlePause::
    push af
    ld a,c
    ldh [hPauseChoice],a
    push bc
    ld hl,sLivePoints
    call CardBase
    call PauseHeading
    ld hl,.normal
    call CardLines
    pop bc
    ld a,b
    add '0'
    ld [sCard+8*32+11],a
    pop af
    cp 1
    ld de,sCard+10*32
    jp nz,PauseChoices
    ld hl,.confirm
    call CardLines
    ld de,sCard+12*32
    call PauseCursor
    ldh a,[hPauseChoice]
    and a
    ld hl,.keys
    jp z,ChoiceKeys
    ld hl,.release
    ld de,sCard+16*32+1
    ld b,18
    jp ActionText
.normal:
    LINE 8,5,ICE,"GATES 0/3"
    LINE 14,4,PAPER,"RESTART STAGE"
    db $ff
.confirm:
    CENTER 10,BLUSH,"RESTART STAGE?"
    LINE 12,4,PAPER,"CANCEL"
    db $ff
.release:
    db "TAP ",40," ONLY  ",41," BACK"
    ASSERT @ - .release == 18
.keys:
    db 40," CHOOSE  ",41," BACK"
    ASSERT @ - .keys == 16

; Full-size rows use individual keys (tiles 40 and 41) and ordinary
; letters. Only available keys get gold. Control references stay on PAPER.
ChoiceKeys:
    ld de,sCard+16*32+2
    ld b,16
ActionText:
    ld a,[hl+]
    ld [de],a
    sub 40
    cp 2
    jr nc,.next
    push bc
    ld b,1
    ld a,HONEY
    call CardPaint
    pop bc
.next:
    inc de
    dec b
    jr nz,ActionText
    ret
