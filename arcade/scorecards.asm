; Quiet screens in the collection have their own two signed BG pages.
; The game keeps its tile sheets. The two-plane map
; is composed outside VBlank, then sent to $9c00 as a single page turn.
SECTION "Result display", WRAMX[$d700], BANK[1]
sCard:: ds 18*32
sCardInk:: ds 18*32
sGain: ds 3                  ; before then delta, packed BCD in tens
sLivePoints:: ds 3           ; Puddle HUD score, including this climb
sPoints: ds 13               ; SCORE + up to seven digits
sTargetText: ds 12           ; BEST + up to seven digits
sPointsWidth: ds 1
sTargetWidth: ds 1
sRamp: ds 4                  ; cream, gold, cool, accent in this game
sEffectTiles: ds 2           ; 18-tile caption, indexed before VBlank
ASSERT @ <= $dc00  ; end of the launch reset in ArcadeReset

SECTION "Result state", HRAM
hCardKind:: ds 1             ; 0 gameplay, 1 clear, 2 pause/loss, 3 Court guide
hCompact: ds 1              ; Court clear with an immediately playable choice
hPauseChoice:: ds 1
hPauseFrom:: ds 1          ; Magic can pause before its first move
hRetryGuard: ds 1
hRetryCol: ds 1
hLastEffect: ds 1            ; bank 1 caption in place of unused controls
hPickCursor: ds 1
hPowerKind: ds 1            ; selected power × 3 + displayed rank
hPowerClock: ds 1
hRibbonIndex: ds 1
hRibbonClock: ds 1
hRibbonTiles: ds 2          ; aligned in ResultWords or PowerWords, high byte zero when idle

SECTION "Collection scorecards", ROM0
LoadCardTiles:
    xor a
    ldh [hCardKind],a
    ldh [hRetryGuard],a
    ldh [hLastEffect],a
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
    ; Both map planes and one title need 86 blocks. Court can also
    ; change 18 effect tiles on the same double-speed VBlank.
    ldh a,[hRibbonTiles+1]
    and a
    jr z,.preview
    ld h,a
    ldh a,[hRibbonTiles]
    ld l,a
    ASSERT BANK(ResultWords) == BANK(PowerWords)
    ld a,BANK(ResultWords)
    ld [$2000],a
    ld de,$9000+114*16
    ld b,13
    call VideoCopy
    xor a
    ldh [hRibbonTiles+1],a
.preview:
    ; The power result never uses the pause, loss or finale keys.
    ; Restore their original eighteen tiles before showing another card.
    ldh a,[hCompact]
    and a
    jr z,.cached
    ldh a,[hPowerKind]
.cached:
    ld hl,hLastEffect
    cp [hl]
    jr z,.ready
    ld [hl],a
    and a
    ld hl,CardStrips+EffectStart*16
    jr z,.restore
    ld hl,sEffectTiles
    call Indirect
    ld a,BANK(PowerEffects)
    jr .load
.restore:
    ld a,BANK(CardStrips)
.load:
    ld [$2000],a
    ld de,$9000+EffectStart*16
    ld b,17
    call VideoCopy
.ready:
    ldh a,[hArcadeGame]
    ld [$2000],a
    xor a
    ldh [rVBK],a
    ld a,$89
    ldh [rLCDC],a
    ldh a,[hCardKind]
    dec a
    ret nz
    ld hl,hRibbonClock
    inc [hl]
    ldh a,[hCompact]
    and a
    jr nz,.rotate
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
    ldh a,[hCompact]
    and a
    jr z,.title
    ; Halfway to Royalty is the one full-width title that can land
    ; on a power stage. Other titles carry the explicit TROPHY label.
    push bc
    ld a,b
    cp 5
    ld a,PAPER+8
    jr z,.whole
    ld a,ICE+8
.whole:
    ld de,sCard+6*32+2
    ld b,5
    call CardPaint
    pop bc
    ld hl,PowerWords
.title:
    ld a,b
    dec a
    ASSERT LOW(ResultWords) & 15 == 0 && LOW(PowerWords) & 15 == 0
    ld bc,14*16
    call Strip
QueueStrip:
    ld a,l
    ldh [hRibbonTiles],a
    ld a,h
    ldh [hRibbonTiles+1],a
    ret

; Both trophy slots have the same horizontal position. Keep the
; fraction clear of the title even when several awards rotate.
TrophyRow:
    ld de,sCard+14*32+16
    ldh a,[hCompact]
    and a
    ret z
    ld de,sCard+6*32+16
    ret

; Card strings use the letter page, with optional pre-set strips in bank 1.
; Pack the row and logical color in one byte to keep text in fixed ROM.
DEF PAPER EQU 0
DEF HONEY EQU 1
DEF ICE   EQU 2
DEF BLUSH EQU 3
MACRO LINE
    DEF lineSize\@ EQU STRLEN(\4)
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
    bit 2,a
    jr z,.normal
    ; Court only. A full power uses palette seven on both tile pages.
    and 8
    or 7
    jr .put
.normal:
    and 3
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

; A = 1 clear or 2 pause/loss. Build the frame before the score rows.
CardFrame:
    ldh [hCardKind],a
    xor a
    ldh [hCompact],a
    ldh a,[hArcadeGame]
    dec a
    add a
    add a
    ld e,a
    ld d,0
    ld hl,.ramps
    add hl,de
    ld de,sRamp
    ld b,4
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
    db 0,1,3,2
    db 3,5,6,4
    db 0,1,2,1

; Quiet cards borrow the selected map name. It is already centered
; in the common alphabet, so the three games need no private decoder.
CardName:
    ld de,sCard+4*32
    jr PlaceName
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
    ld hl,CardNames+18*20
    cp SURVIVAL_BANK
    jr z,.room
    ld hl,CardNames+27*20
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
    ld a,HONEY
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
    ld a,HONEY
    call PartialStrip
    pop bc
    ld hl,sTargetText+5
    ld a,HONEY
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
    ld a,HONEY
    ld c,10
    jp CenterText
.single:
    ld c,10
    ld a,PAPER
    jp CenterText

; Losses use the same score columns as clears. Keep a missing best
; blank and put the stage number above its name.
LossCard:
    call CardBase
    ld hl,.stage
    call CardLines
    ldh a,[sCursor]
    ld de,sCard+4*32+12
    cp 10
    jr nc,.two
    add '0'
    ld [de],a
    jr .named
.two:
    inc de
    ld c,'0'
    call TileNumber
.named:
    ld de,sCard+6*32
    call PlaceName
    ld de,sCard+10*32
    ld hl,sPoints+6
    ld a,[sPointsWidth]
    sub 6
    ld b,a
    ld c,5
    ld a,PAPER
    call CenterText
    call RetryKeys
    ld a,[sTargetWidth]
    and a
    ret z
    ld hl,.best
    call CardLines
    ld hl,sTargetText+5
    ld a,[sTargetWidth]
    sub 5
    ld b,a
    ld c,15
    ld de,sCard+10*32
    ld a,HONEY
    jp CenterText
.stage:
    LINE 4,6,ICE,"STAGE   "
    LINE 8,2,PAPER,"SCORE"
    db $ff
.best:
    LINE 8,13,HONEY,"BEST"
    db $ff

; Use a pair of hand-cut emblems for the active game. The final stop
; trades these for two gold cups and a laurel wreath.
CardHeader:
    ldh a,[hArcadeGame]
    dec a
    add a
    ld b,a
    add a
    add b
    add 6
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
    ld hl,sCard+32+10
    cp 10
    jr c,.units
    inc hl
    push hl
    inc de ; TileNumber writes units at DE, tens immediately before
    ld c,'0'
    call TileNumber
    pop hl
    jr .word
.units:
    add '0'
    ld [de],a
.word:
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
    ldh a,[hCompact]
    and a
    jr nz,.position
    ; With no record line on a failed save, give the notice a full
    ; tile of space above the number. Power cards keep both halves.
    ldh a,[hCardKind]
    cp 2
    ld a,e
    jr nz,.normal
    add 32
.normal:
    add 32
    ld e,a
.position:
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

; Swallow only B until it has been up for a quarter second. A and
; Start keep their normal timing, including during the Puddle prefetch.
DEF RETRY_RELEASE EQU 15
ResultKeys::
    ld hl,hRetryGuard
    ld c,a
    ld a,[hl]
    and a
    ld a,c
    ret z
    bit 5,b
    jr z,.quiet
    ld [hl],RETRY_RELEASE
    res 5,a
    ret
.quiet:
    dec [hl]
    ret nz
    push af
    ld a,HONEY+8
    call RetryInk
    pop af
    ret

; Keep B legible but soft until its release guard has expired.
ResultFooter:
    ldh [hRetryCol],a
    ld de,sCard+16*32
    ld a,HONEY
    call CardStrip
    ld a,PAPER+8
RetryInk:
    ld hl,hRetryCol
    ld e,[hl]
    ld d,HIGH(sCard+16*32)
    ld b,6
    jp CardPaint
ASSERT LOW(sCard+16*32) == 0

; The two fields never change meaning. A tie or a lower replay still
; shows this attempt beside the game's unchanged total. A failed save
; gets its own warning instead of implying the record was committed.
ClearCard:
    xor a
.variant:
    push hl
    push af
    ld a,RETRY_RELEASE
    ldh [hRetryGuard],a
    ld a,1
    call CardFrame
    pop af
    ldh [hCompact],a
    call CardHeader
    ld hl,KeysAdvance
    ld a,6
    call ResultFooter
    call ResultNotice
    cp 4
    jp z,.failed
    ldh a,[hCompact]
    and a
    ld hl,.scores
    jr z,.totals
    ldh a,[sRecord]
    and a
    ld hl,.earned
    jr z,.totals
    ld hl,.improved
.totals:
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
    ldh a,[hCompact]
    and a
    jr z,.standard
    ldh a,[hResult]
    and a
    jr nz,.award
    ld de,sCard+6*32
    ldh a,[sRecord]
    and a
    jp nz,PlaceName
    jp ReplayBest
.standard:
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
    ldh a,[hCompact]
    and a
    jp nz,RibbonName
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
    ldh a,[hCompact]
    and a
    ld hl,.warning
    jr z,.notice
    ld hl,.shortWarning
.notice:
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
.earned:
    LINE 3,2,PAPER,"STAGE"
    LINE 3,12,ICE,"TOTAL"
    db $ff
.improved:
    LINE 3,1,HONEY,"NEW BEST"
    LINE 3,12,ICE,"TOTAL"
    db $ff
.record:
    CENTER 8,HONEY," NEW STAGE BEST "
    db $ff
.warning:
    CENTER 4,BLUSH,"NOT SAVED"
    CENTER 14,BLUSH,"CHECK CARTRIDGE"
    db $ff
.shortWarning:
    CENTER 3,BLUSH,"NOT SAVED"
    CENTER 6,BLUSH,"CHECK CARTRIDGE"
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
    ld hl,KeysFinish
    ld a,11
    jp ResultFooter
RetryKeys:
    ld hl,KeysRetry
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip

MagicClear::
    ; One real highlight below the result. The booklet explains points.
    push bc
    push de
    call ClearCard
    ldh a,[sCursor]
    cp 18
    jr z,.last
    call ClearHeading
    pop de
    pop bc
    ld a,d
    cp 1
    jr nz,.normal
    ld a,b
    cp 7
    jr nc,.perfect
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
    cp 1
    ld hl,.one
    jp z,CardLines
    ld a,b
    cp 2
    jr nc,.streak
    ld a,d
    add '0'
    push af
    ld hl,.pounces
    call CardLines
    pop af
    ld [sCard+12*32+5],a
    ret
.streak:
    add '0'
    push af
    ld hl,.chain
    call CardLines
    pop af
    ld [sCard+12*32+12],a
    ret
.final:
    CENTER 1,HONEY,"ALL 18 STAGES"
    CENTER 10,ICE,"BRAVO, CHAMPION!"
    db $ff
.one:
    CENTER 12,HONEY,"ONE POUNCE +500"
    db $ff
.perfect:
    ; A seven-foe pounce has five lines below the score. Alternate
    ; whole and half rows so each label has the same 12-pixel pitch.
    ld de,sCard+9*32
    call PlaceName
    ld hl,.bow
    call CardLines
    ld de,sCard+9*32
    ld a,ICE+8
    call .shift
    ld de,sCard+12*32
    ld a,ICE+8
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
    CENTER 12,ICE,"ONE POUNCE +500"
    db $ff
.chain:
    LINE 12,6,PAPER,"CHAIN 0"
    db $ff
.pounces:
    LINE 12,5,PAPER,"0 POUNCES"
    db $ff

MagicBreak::
    and a
    jr z,.lost
    call CardBase
    call PauseHeading
    ldh a,[sCursor]
    cp 7
    ld hl,.late
    jr nc,.hints
    ld a,[sPointsWidth]
    ld hl,sTargetWidth
    add [hl]
    cp 21
    ld hl,.wide
    jr nc,.hints
    ld hl,.early
    call CardLines
    ld de,sCard+7*32
    ld a,ICE+8
    call MagicClear.shift
    ld de,sCard+10*32
    ld a,PAPER+8
    call MagicClear.shift
    jr .buttons
.hints:
    call CardLines
.buttons:
    ld de,sCard+12*32
    jp PauseChoices
.lost:
    call LossCard
    ld hl,.loss
    jp CardLines
.early:
    CENTER 7,ICE,"B TRAPS  A JUMPS"
    CENTER 9,PAPER,"LAND ON TOP TO POP"
    CENTER 10,PAPER,"STARS POP TOGETHER"
    db $ff
.wide:
    CENTER 8,ICE,"B TRAPS  A JUMPS"
    CENTER 10,PAPER,"LAND ON TOP TO POP"
    db $ff
.late:
    CENTER 8,ICE,"DODGE GOLD LINE"
    CENTER 10,PAPER,"STARS POP TOGETHER"
    db $ff
.loss:
    CENTER 1,BLUSH,"HEARTS GONE!"
    CENTER 13,ICE,"LAND ON TOP TO POP"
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

CourtLoss::
    call LossCard
    ld hl,.loss
    call CardLines
    ldh a,[sCursor]
    dec a
    ld hl,.kept
    jp nz,CardLines
    ld hl,.first
    jp CardLines
.loss:
    CENTER 1,BLUSH,"HEARTS GONE!"
    db $ff
.kept:
    CENTER 13,ICE,"POWERS KEPT"
    db $ff
.first:
    CENTER 13,ICE,"NOVA STARTS READY"
    db $ff

CourtClear::
    ; D selects an immediate power choice. Nothing else can occupy its
    ; list, explanation or trophy lines, even after a boss wave.
    push bc
    push de
    ld a,d
    call ClearCard.variant
    ldh a,[sCursor]
    cp 9
    jr z,.final
    call ClearHeading
    pop de
    pop bc
    ld a,d
    and a
    jr nz,.choose
    push bc
    call ResultName
    pop bc
    ld a,c
    and a
    jr nz,.boss
    ld a,b
    cp 4
    ld hl,.flawless
    jp z,CardLines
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
.boss:
    cp 9
    ld hl,.maximum
    jp z,CardLines
    ld hl,.won
    jp CardLines
.final:
    pop de
    pop bc
    call FinishKeys
    ld hl,.all
    jp CardLines
.choose:
    ld de,sCard+7*32
    call CardFrame.rail
    ld hl,PowerPrompt
    ld de,sCard+8*32+2
    ld a,ICE
    ld b,14
    call PartialStrip
    ld b,2
    ld a,ICE
    call CardPaint
    ldh a,[sCursor]
    add '1'
    ld [sCard+8*32+17],a
    ld hl,KeysPlay
    ld a,6
    jp ResultFooter
.all:
    CENTER 1,HONEY,"ALL 9 STAGES!"
    CENTER 10,ICE,"OUR PUBLIC"
    CENTER 12,HONEY,"ADORES US!"
    db $ff
.flawless:
    CENTER 12,HONEY,"COAT STILL PERFECT"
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

; A pending rank has no attempt. Show its destination and cancel key.
CourtPending::
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.title
    call CardLines
    ld hl,PendingNames
    ldh a,[sCursor]
    dec a
    ld bc,14*16
    call Strip
    call QueueStrip
    ld de,sCard+4*32+3
    ld b,14
    ld a,ICE+8
    call CardPaint
    ld b,14
    call StreamCells
    jr PowerPlayKeys
.title:
    CENTER 1,HONEY,"PICK A POWER"
    CENTER 14,ICE,"UP/DOWN TO CHOOSE"
    db $ff

PowerPlayKeys:
    ld hl,.buttons
    jp ChoiceKeys
.buttons:
    db 40," PLAY     ",41," MAP"
    ASSERT @ - .buttons == 16

CourtLesson::
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.intro
    call CardLines
    ld a,121
    ld [sCard+6*32+1],a
    ld a,40
    ld [sCard+8*32+1],a
    inc a
    ld [sCard+10*32+1],a
    ld a,122
    ld [sCard+12*32+4],a
    jp PowerPlayKeys
.intro:
    CENTER 1,HONEY,"GREEN ROOM"
    CENTER 4,PAPER,"SURVIVE 20 SECONDS"
    LINE 6,1,ICE,"  MOVE   AUTO FIRE"
    LINE 8,1,PAPER,"  DASH PAST FOES"
    LINE 10,1,PAPER,"  NOVA HITS NEARBY"
    LINE 12,2,ICE,"6   REFILL NOVA"
    db $ff

; Read-only. The live ranks and encounter stay frozen behind this page.
CourtGuide::
    push af
    push hl
    ld a,3
    call CardFrame
    call CardHeader
    ld hl,.controls
    call CardLines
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
    ld hl,GuideDigits
    call QueueStrip
    pop hl
    pop af
    jp PowerList
.controls:
    CENTER 1,HONEY,"HOW TO PLAY"
    LINE 3,1,ICE,"  MOVE   AUTO FIRE"
    LINE 5,2,PAPER,"  DASH"
    LINE 5,11,PAPER,"  NOVA"
    LINE 7,1,ICE,"6   NOVA+FAST FIRE"
    db $ff
.buttons:
    db 40," RESUME  ",41," BACK"
    ASSERT @ - .buttons == 16

CourtEditor::
    ; A cursor, B unspent points, HL current ranks.
    push hl
    push af
    push bc
    ld a,2
    call CardFrame
    call CardHeader
    ld a,123
    call StageHeading
    ld hl,.edit
    call CardLines
    ld a,119
    ld [sCard+14*32+2],a
    inc a
    ld [sCard+14*32+17],a
    pop bc
    ld a,b
    and a
    jr z,.ready
    push af
    dec a
    ld hl,.one
    jr z,.spend
    ld hl,.many
.spend:
    call CardLines
    pop af
    add '0'
    ld [sCard+4*32+2],a
    ld hl,SpendPrompt
    call QueueStrip
    ld de,sCard+16*32+1
    ld a,HONEY+8
    ld b,10
    call CardPaint
    ld b,10
    call StreamCells
    ld hl,.cancel
    ld a,HONEY
    ld b,8
    call PaintText
    jr .list
.ready:
    ld hl,.spent
    call CardLines
    ld hl,.play
    call ChoiceKeys
.list:
    pop af
    pop hl
    jp PowerList
.edit:
    LINE 14,2,PAPER,"  REFUND   ADD  "
    db $ff
.one:
    LINE 4,2,ICE,"1 RANK TO SPEND"
    db $ff
.many:
    LINE 4,2,ICE,"2 RANKS TO SPEND"
    db $ff
.spent:
    CENTER 4,ICE,"ALL RANKS SET"
    db $ff
.play:
    db 40," PLAY  "
.cancel:
    db 41," CANCEL"
    ASSERT @ - .play == 16

; A new rank is already selected. Up/Down only redraw the choices
; and preview. Nothing here changes the earned score or the saved setup.
CourtPick::
    ldh [hPickCursor],a
    push hl
    ldh a,[hCompact]
    and a
    jr nz,.inline
    ld de,sCard+6*32+1
    ld b,0
    call .line
    ld de,sCard+8*32+1
    ld b,1
    call .line
    ld de,sCard+10*32+1
    jr .last
.inline:
    ld de,sCard+10*32+1
    ld b,0
    call .line
    ld de,sCard+11*32+1
    ld b,3
    call .line
    dec hl
    ld de,sCard+12*32+1
    ld b,4
    call .line
    ld de,sCard+13*32+1
.last:
    ld b,2
    call .line
    pop hl
    ldh a,[hPickCursor]
    ld c,1
    jp ShowPower
.line:
    ; B = generated row (3 and 4 are the two halves of Mongo).
    ld a,[hl+]
    ld c,a
    push hl
    push bc
    push de
    ld a,b
    add a
    add b
    add c
    ld bc,18
    ld hl,ChoiceRows
    call Strip
    ld b,18
    call CopyLine
    pop de
    pop bc
    push bc
    ld a,b
    cp 3
    jr c,.which
    ld a,1
.which:
    ld hl,hPickCursor
    cp [hl]
    ld a,HONEY
    jr z,.ink
    ld a,' '
    ld [de],a
    ld a,c
    cp 2
    ld a,PAPER
    jr nz,.ink
    ld a,4
.ink:
    push af
    ld b,18
    call CardPaint
    pop af
    cp 4
    jr z,.status
    push af
    inc de
    ld a,BLUSH
    ld b,1
    call CardPaint
    dec de
    pop af
.status:
    pop bc
    push af
    ld a,b
    cp 3
    jr nc,.strip
    dec c
    jr z,.strip
    pop af
    pop hl
    ret
.strip:
    ld hl,14
    add hl,de
    ld d,h
    ld e,l
    pop af
    or 8
    ld b,4
    call CardPaint
    pop hl
    ret

; Mongo is centered between the other powers on How to Play.
; Use both halves of its cursor, name and current rank.
GuideMiddle:
    ld c,[hl]
    FOR I,2
        ld de,sCard+(10+I)*32+1
        ld hl,GuideMongo{d:I}
        ld b,8
        push bc
        call CopyLine
        pop bc
        ld de,sCard+(10+I)*32+15
        ld a,c
        add 114+I*4
        ld [de],a
        inc de
        ld a,117+I*4
        ld [de],a
        inc de
        dec a
        ld [de],a
        push bc
        ld de,sCard+(10+I)*32+1
        ldh a,[hPickCursor]
        dec a
        ld a,HONEY
        jr z,.paint{d:I}
        ld a,' '
        ld [de],a
        ld a,PAPER
.paint{d:I}:
        push af
        ld b,8
        call CardPaint
        pop af
        cp HONEY
        jr z,.fraction{d:I}
        ld b,1
        inc de
        ld a,BLUSH
        call CardPaint
        ld a,PAPER
.fraction{d:I}:
        or 8
        ld de,sCard+(10+I)*32+15
        ld b,3
        call CardPaint
        pop bc
    ENDR
    ret

; Setup and How to Play preview the ranks already assigned.
PowerList:
    ldh [hPickCursor],a
    push af
    push hl
    ld b,0
.row:
    push hl
    push bc
    ldh a,[hCardKind]
    cp 3
    jr nz,.straight
    ld a,b
    dec a
    jr nz,.straight
    call GuideMiddle
    pop bc
    pop hl
    inc hl
    jr .next
.straight:
    ld a,b
    call PowerRow
    inc de
    ld b,1
    ld a,BLUSH
    call CardPaint
    pop bc
    push bc
    ld a,b
    ld hl,.names
    ld bc,13
    call Strip
    ld b,13
    call CopyLine
    pop bc
    pop hl
    ld a,[hl+]
    add '0'
    ld [de],a
    inc de
    ld a,'/'
    ld [de],a
    inc de
    ld a,'2'
    ld [de],a
.next:
    inc b
    ld a,b
    cp 3
    jr c,.row
    pop hl
    pop af
    cp 1
    jr nz,.mark
    ldh a,[hCardKind]
    cp 3
    ld a,1
    jr z,.preview
.mark:
    push af
    push hl
    call PowerRow
    ld a,4
    ld [de],a
    ld b,17
    ld a,HONEY
    call CardPaint
    pop hl
    pop af
.preview:
    ld c,0
    jr ShowPower
.names:
    db 5, " FAST CAST  "
    db 30," MONGO      "
    db 31," DASH BLAST "
    ASSERT @ - .names == 3*13

ShowPower:
    ld e,a
    ld d,0
    add hl,de
    ld b,a
    add a
    add b
    add c
    add [hl]
    ldh [hPowerKind],a
    ld hl,.descriptions
    ld bc,12
    call Strip
    ldh a,[hCompact]
    and a
    jr nz,.short
    call PreviewStart
    push de
    ld a,e
    add 32+6
    ld e,a
    ld b,12
    ld a,ICE
    call PaintText
    pop de
    jr .full
.short:
    ; A power clear may also transfer a trophy and the Dock shutters.
    ; Keep the variable-length caption lookup outside that blank.
    ldh a,[hPowerKind]
    dec a
    ld hl,PowerEffects
    ld bc,18*16
    call Strip
    ld a,l
    ld [sEffectTiles],a
    ld a,h
    ld [sEffectTiles+1],a
    ld c,EffectStart
    FOR I,2
        ld de,sCard+(14+I)*32+8
        ld b,9
        ld a,ICE+8
        push bc
        call CardPaint
        pop bc
        ld a,c
        REPT 9
            ld [de],a
            inc de
            inc a
        ENDR
        ld c,a
    ENDR
    ld de,sCard+14*32+1
    ld b,5
    ld a,HONEY
    call CardPaint
    jr .animate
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
    db "6 SHOTS/SEC "
    db "NO GUARD    "
    db "AUTO BITES  "
    db "TWINS BITE  "
    db "DASH ONLY   "
    db "DASH + BOOM "
    db "WIDE X2     "
    ASSERT @ - .descriptions == 9*12

PreviewStart:
    ld de,sCard+11*32+1
    ldh a,[hCardKind]
    cp 3
    ret nz
    ld de,sCard+13*32+1
    ret

; A five-tile illustration lives between the names and the footer. Only
; change the card buffer. Never touch actor slots or a trophy ribbon.
PowerExample::
    ld hl,hPowerClock
    inc [hl]
    ldh a,[hPowerKind]
    cp 3
    jr c,.draw
    ld a,[hl]
    and 7
    ret nz
.draw:
    call .compose
    ldh a,[hCompact]
    and a
    jr nz,.smallPreview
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
.smallPreview:
    ld hl,sCard+12*32+21
    ld de,sCard+14*32+1
    ld b,5
    jp CopyLine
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
    ldh a,[hCompact]
    and a
    jr z,.place
    ld hl,.orbitLine
.place:
    add hl,bc
    ld a,[hl]
    ld hl,sCard+11*32+21
    add l
    ld l,a
    ld [hl],30
    ret
.orbitLine:
    db 32,33,35,36,36,35,33,32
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
    ldh a,[hCompact]
    and a
    jr z,.scatter
    ld a,113
    ld [sCard+12*32+22],a
    ld [sCard+12*32+24],a
    ret
.scatter:
    ld a,113
    ld [sCard+11*32+22],a
    ld [sCard+11*32+24],a
    ld [sCard+13*32+22],a
    ld [sCard+13*32+24],a
    ret
.cat:
    ld [hl],112
    ret

; A = power index. Setup has equal sixteen-pixel rows. In help the
; middle entry straddles rows 10 and 11 and is drawn by GuideMiddle.
PowerRow:
    add a
    add 6
    ld b,a
    ldh a,[hCardKind]
    cp 3
    ld a,b
    jr nz,.at
    cp 10
    jr z,.last
    inc a
.last:
    add 2
.at:
    ld hl,sCard+1
    ld bc,32
    call Strip
    ld d,h
    ld e,l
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
    ld hl,KeyStart
    ld b,3
    ldh a,[hPauseChoice]
    and a
    ld a,PAPER
    jr nz,.key
    ld a,HONEY
.key:
    call PartialStrip
    ld hl,KeysBoard
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip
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
    ld a,41
    ld [sCard+14*32+17],a
    pop af
    and a
    jr nz,.duel
    ld hl,.refill
    call CardLines
    ld a,122
    ld [sCard+8*32+4],a
    jr .choices
.duel:
    push af
    ldh a,[sCursor]
    cp 3
    ld hl,DozerHint
    jr z,.cue
    cp 6
    ld hl,KeeperHint
    jr z,.cue
    ld hl,QueenHint
.cue:
    call QueueStrip
    ld de,sCard+8*32+1
    ld b,10
    ld a,ICE+8
    call CardPaint
    ld b,14
    call StreamCells
    ld de,sCard+8*32+11
    ld b,4
    ld a,HONEY+8
    call CardPaint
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
    LINE 14,4,PAPER,"HOW TO PLAY"
    db $ff
.refill:
    CENTER 8,ICE,"6   REFILL NOVA"
    db $ff
.bonus:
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
    ld a,HONEY
    jp PaintText
.normal:
    LINE 8,5,ICE,"GATES 0/3"
    LINE 14,4,PAPER,"RESTART STAGE"
    db $ff
.confirm:
    CENTER 10,HONEY,"RESTART STAGE?"
    LINE 12,4,PAPER,"CANCEL"
    db $ff
.release:
    db "TAP ",40," ONLY  ",41," BACK"
    ASSERT @ - .release == 18
.keys:
    db 40," CHOOSE  ",41," BACK"
    ASSERT @ - .keys == 16

ChoiceKeys:
    ld de,sCard+16*32+2
    ld b,16
    ld a,HONEY
    call CardPaint
    ld b,16
    jp CopyLine
