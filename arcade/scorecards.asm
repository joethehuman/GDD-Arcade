; Quiet screens in the collection have their own two signed BG pages.
; The game keeps its tile sheets. The two-plane map
; is composed outside VBlank, then sent to $9c00 as a single page turn.
SECTION "Result display", WRAMX[$d700], BANK[1]
sCard:: ds 18*32
sCardInk:: ds 18*32
sGain: ds 3                  ; before then delta, packed BCD in tens
sLivePoints:: ds 3           ; Puddle HUD score, including this climb
sRamp: ds 4                  ; cream, gold, cool, accent in this game
ASSERT @ <= $dc00  ; end of the launch reset in ArcadeReset

SECTION "Result state", HRAM
hCardKind:: ds 1             ; 0 ordinary game, 1 clear, 2 pause/loss
hRibbonIndex: ds 1
hRibbonClock: ds 1
hRibbonTiles: ds 2          ; aligned in TrophyWords, high byte zero when idle

SECTION "Collection scorecards", ROM0
LoadCardTiles:
    xor a
    ldh [hCardKind],a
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
    ASSERT CardStripsEnd-CardStrips <= 108*16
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
    ; At most 92 GDMA blocks including a changing ribbon (2944 dots).
    ; More than 1600 dots remain for polling, setup and page selection.
    ldh a,[hRibbonTiles+1]
    and a
    jr z,.ready
    ld h,a
    ldh a,[hRibbonTiles]
    ld l,a
    ld a,BANK(TrophyWords)
    ld [$2000],a
    ld de,$9000+108*16
    ld b,19
    call VideoCopy
    ldh a,[hArcadeGame]
    ld [$2000],a
    xor a
    ldh [hRibbonTiles+1],a
.ready:
    xor a
    ldh [rVBK],a
    ld a,$89
    ldh [rLCDC],a
    ldh a,[hCardKind]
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
    ld b,a
    ld a,[sCard+3*32+2]
    cp 'N'
    ld a,b
    jr nz,.solo
    ld [sCard+3*32+1],a
    ld [sCard+3*32+10],a
    jr .rotate
.solo:
    ld [sCard+3*32+5],a
    ld [sCard+3*32+14],a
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
    ld hl,RibbonIndex
    ld e,b
    ld d,0
    add hl,de
    ld a,[hl]
    ld [sCard+14*32+17],a
.single:
    ldh a,[hUnread]
    sub b
    add LOW(hPrizes)-1
    ld l,a
    ld h,$ff
    ld a,[hl]
    dec a
    ASSERT LOW(TrophyWords) & 15 == 0
    ld hl,TrophyWords
    ld bc,640
    call Strip
    ld a,l
    ldh [hRibbonTiles],a
    ld a,h
    ldh [hRibbonTiles+1],a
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
    and 3
    ld hl,sRamp
    add l
    ld l,a
    ld a,c
    and 8
    or [hl]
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
    call .rail
    ld de,sCard+15*32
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
    ld de,sCard+8*32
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

; Pauses and losses show only the attempt and the target on this stop.
; Suppress an unearned target, including on an imported route.
CardBase:
    push hl
    ld a,2
    call CardFrame
    call CardName
    ld hl,.score
    call CardLines
    pop hl
    inc hl
    inc hl
    ld de,sCard+6*32+11
    ld bc,'0'*256+' '
    call ScoreDigits
    call ActiveProfile
    ldh a,[sCursor]
    call BestAddress
    ld a,[hl+]
    or [hl]
    inc hl
    or [hl]
    ret z
    push hl
    ld hl,.best
    call CardLines
    pop hl
    ld de,sCard+8*32+11
    ld a,HONEY
.number:
    ld b,7
    call CardPaint
    ld bc,'0'*256+' '
    jp ScoreDigits
.score:
    LINE 6,2,PAPER,"SCORE"
    db $ff
.best:
    LINE 8,2,HONEY,"BEST"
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

; Set the game noun, stage and clear as a single compact headline.
StageNoun:
    ldh a,[hArcadeGame]
    dec a
    add a
    add a
    add 102
    REPT 4
        ld [de],a
        inc a
        inc de
    ENDR
    ret
ClearHeading:
    ld a,114
StageHeading:
    push af
    ld de,sCard+32+4
    ld a,HONEY
    ld b,12
    call CardPaint
    call StageNoun
    ldh a,[sCursor]
    ld hl,sCard+32+10
    cp 10
    jr c,.units
    inc hl
    push hl
    inc de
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

; Format the attempt once in the hidden 12 columns, then center the
; tall figures about column C. Both rows use the same signed page.
LargeAttempt:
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
    ld d,HIGH(sCard+4*32)
    push bc
    ld a,PAPER+8
    call CardPaint
    pop bc
    push bc
    set 5,e
    ld a,PAPER+8
    call CardPaint
    res 5,e
    pop bc
.large:
    ld a,[hl+]
    sub '0'
    ld [de],a
    add 10
    set 5,e
    ld [de],a
    res 5,e
    inc de
    dec b
    jr nz,.large
    ret

; Compare two three-byte scores without changing either pointer.
SameScore:
    push hl
    push de
    ld b,ARCADE_SCORE_BYTES
.next:
    ld a,[de]
    cp [hl]
    jr nz,.done
    inc hl
    inc de
    dec b
    jr nz,.next
.done:
    pop de
    pop hl
    ret

; A clear leads with a single attempt. The second column exists only
; when the total or standing best is different. A partial credit (also
; at the cap) belongs underneath the total, never inside the score.
ClearCard:
    push hl
    ld a,1
    call CardFrame
    call CardHeader
    ld hl,KeysAdvance
    ld de,sCard+16*32
    ld a,HONEY
    call CardStrip
    call ResultNotice
    cp 4
    jp z,.failed
    pop de
    push de
    call ActiveProfile
    ldh a,[sRecord]
    and a
    jr z,.retained
    ld l,P_TOTAL
    call SameScore
    jr nz,.both
    ld hl,sGain
    call SameScore
    jr z,.firstClear
    ld hl,.added
    call CardLines
    ld de,sCard+4*32+10
    jr .credit
.firstClear:
    ld hl,.first
    jr .one
.both:
    inc hl
    inc hl
    ld de,sCard+4*32+11
    ld a,ICE
    call CardBase.number
    ld hl,.record
    call CardLines
    pop de
    push de
    ld hl,sGain
    call SameScore
    jr z,.pair
    ld de,sCard+5*32+10
.credit:
    ld a,HONEY
    ld b,8
    call CardPaint
    inc de
    ld hl,sGain+2
    ld bc,'0'*256+' '
    call ScoreDigits
    dec hl
    ld [hl],'+'
    jr .pair
.retained:
    ldh a,[sCursor]
    call BestAddress
    call SameScore
    jr nz,.lower
    ld hl,.tie
.one:
    call CardLines
    ld c,10
    jr .figures
.lower:
    inc hl
    inc hl
    ld de,sCard+4*32+11
    ld a,HONEY
    call CardBase.number
    ld hl,.held
    call CardLines
.pair:
    ld c,6
.figures:
    pop hl
    call LargeAttempt
.award:
    ldh a,[hResult]
    and a
    ret z
    ; Leave an eight-pixel margin on either side of the reward.
    ld de,sCard+14*32+1
    ld a,3
    ld [de],a
    ld b,1
    ld a,HONEY
    call CardPaint
    ld hl,RibbonNew
    ld de,sCard+14*32+17
    ld b,2
    ld a,HONEY
    call PartialStrip
    ldh a,[hResult]
    cp 2
    jr c,.name
    dec a
    ld hl,RibbonTotal
    ld e,a
    ld d,0
    add hl,de
    ld a,[hl]
    ld [sCard+14*32+18],a
.name:
    ld de,sCard+14*32+3
    ld a,PAPER+8
    ld b,14
    call CardPaint
    ld a,111
    REPT 14
        ld [de],a
        inc de
        inc a
    ENDR
    jp RibbonName
.failed:
    ld a,2
    ldh [hCardKind],a
    ld hl,.warning
    call CardLines
    pop hl
    ld c,10
    jp LargeAttempt
.held:
    LINE 3,3,PAPER,"SCORE"
    LINE 3,14,HONEY,"BEST"
    db $ff
.tie:
    CENTER 3,HONEY,"BEST TIED"
    db $ff
.first:
    CENTER 3,HONEY," NEW BEST "
    db $ff
.record:
    LINE 3,1,HONEY," NEW BEST "
    LINE 3,13,ICE,"TOTAL"
    db $ff
.added:
    LINE 3,1,HONEY," NEW BEST "
    LINE 3,13,HONEY,"ADDED"
    db $ff
.warning:
    CENTER 3,BLUSH,"NOT SAVED"
    CENTER 14,PAPER,"CHECK CARTRIDGE"
    db $ff

FinishKeys:
    call FinalHeader
    ld hl,Bough0
    FOR I,4
        FOR SIDE,2
            ld de,sCard+(8+I)*32+1+16*SIDE
            ld a,HONEY
            ld b,2
            call PartialStrip
        ENDR
    ENDR
    ld hl,KeysFinish
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip
RetryKeys:
    call CardHeader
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
    call ResultName
    jr .stats
.last:
    call FinishKeys
    ld hl,.final
    call CardLines
.stats:
    pop de
    pop bc
    ld a,d
    cp 1
    jr nz,.multi
    ld hl,.one
    ld a,b
    cp 7
    jp c,CardLines
    ldh a,[sCursor]
    cp 18
    jp z,CardLines
    ld hl,.perfect
    jp CardLines
.multi:
    ld a,b
    cp 2
    jr nc,.streak
    ld a,d
    add '0'
    push af
    ld hl,.pounces
    call CardLines
    pop af
    ld [sCard+10*32+5],a
    ret
.streak:
    add '0'
    push af
    ld hl,.chain
    call CardLines
    pop af
    ld [sCard+10*32+12],a
    ret
.final:
    CENTER 1,HONEY,"ALL 18 ROOMS"
    CENTER 8,ICE,"BRAVO, JESSIE!"
    db $ff
.one:
    CENTER 10,HONEY,"ONE POUNCE!"
    db $ff
.perfect:
    CENTER 10,HONEY,"TAKE A BOW, JESSIE"
    db $ff
.chain:
    LINE 10,6,PAPER,"CHAIN 0"
    db $ff
.pounces:
    LINE 10,5,PAPER,"0 POUNCES"
    db $ff

MagicBreak::
    push af
    call CardBase
    pop af
    and a
    jr z,.lost
    call PauseHeading
    ld hl,.pause
    call CardLines
    ld a,40
    ld [sCard+11*32+2],a
    inc a
    ld [sCard+11*32+11],a
    ret
.lost:
    call RetryKeys
    ld hl,.loss
    jp CardLines
.pause:
    LINE 11,2,PAPER,"  JUMP     TRAP"
    CENTER 13,ICE,"STARS POP TOGETHER"
    db $ff
.loss:
    CENTER 1,BLUSH,"HEARTS GONE!"
    CENTER 11,ICE,"LAND ON BLUE ORBS"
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
    ld de,sCard+10*32+6
    ld c,'0'
    cp 10
    jp nc,TileNumber
    add c
    ld [de],a
    ret
.lights:
    CENTER 1,HONEY,"27 GATES LIT"
    CENTER 8,ICE,"MONGO, WE WON!"
    db $ff
.clean:
    CENTER 10,HONEY,"NO MISSES!"
    db $ff
.one:
    CENTER 10,PAPER,"1 MISS"
    db $ff
.misses:
    LINE 10,5,PAPER,"   MISSES"
    db $ff

CourtLoss::
    call CardBase
    call RetryKeys
    ld hl,.loss
    call CardLines
    ldh a,[sCursor]
    add '0'
    ld [sCard+32+9],a
    cp '1'
    ld hl,.kept
    jp nz,CardLines
    ld hl,.first
    jp CardLines
.loss:
    LINE 1,4,BLUSH,"WAVE 1 LOST"
    db $ff
.kept:
    CENTER 11,ICE,"POWERS KEPT"
    db $ff
.first:
    CENTER 11,ICE,"NOVA STARTS READY"
    db $ff

CourtClear::
    ; D selects an immediate power choice. Nothing else can occupy its
    ; list, explanation or trophy lines, even after a boss wave.
    push bc
    push de
    call ClearCard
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
    ld [sCard+10*32+3],a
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
    ld hl,KeysPick
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip
.all:
    CENTER 1,HONEY,"ALL 9 WAVES!"
    CENTER 8,ICE,"OUR PUBLIC"
    CENTER 10,HONEY,"ADORES US!"
    db $ff
.flawless:
    CENTER 10,HONEY,"COAT STILL PERFECT"
    db $ff
.maximum:
    CENTER 10,HONEY,"MAX BOSS BONUS!"
    db $ff
.won:
    CENTER 10,HONEY,"DOZER DOWN!"
    db $ff
.hearts:
    LINE 10,3,PAPER,"3 HEARTS LEFT"
    db $ff
.one:
    CENTER 10,PAPER,"1 HEART LEFT"
    db $ff

; All Court choices use the same icons, order, highlights and verbs.
; A pending rank has no attempt. Show its destination and cancel key.
CourtPending::
    ld a,2
    call CardFrame
    call CardHeader
    call CardName
    ld hl,.earned
    call CardLines
    ldh a,[sCursor]
    add '0'
    ld [sCard+32+9],a
    ld hl,.buttons
    jp ChoiceKeys
.earned:
    LINE 1,4,HONEY,"WAVE 1 POWER"
    db $ff
.buttons:
    db 40," PICK     ",41," MAP"
    ASSERT @ - .buttons == 16

CourtLesson::
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.intro
    call CardLines
    ld a,121
    ld [sCard+6*32+7],a
    ld a,40
    ld [sCard+16*32+6],a
    ld de,sCard+10*32
    call CourtButtons
    ld a,122
    ld [sCard+12*32+4],a
    ret
.intro:
    CENTER 1,HONEY,"GREEN ROOM"
    CENTER 4,PAPER,"SURVIVE 20 SECONDS"
    LINE 6,7,ICE,"  MOVE"
    CENTER 8,PAPER,"AUTO AIM AND FIRE"
    LINE 12,2,ICE,"6   REFILL NOVA"
    LINE 16,6,HONEY,"  PLAY"
    db $ff

; The map editor previews the current split. An earned choice previews
; one additional rank. Both draw the selected effect only once.
CourtEditor::
    ; A cursor, B unspent points, HL current ranks.
    push hl
    push af
    push bc
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.edit
    call CardLines
    ldh a,[sCursor]
    add '0'
    ld [sCard+32+9],a
    ld a,119
    ld [sCard+14*32+2],a
    inc a
    ld [sCard+14*32+17],a
    pop bc
    ld a,b
    add '0'
    ld [sCard+4*32+16],a
    ld hl,.spend
    cp '0'
    jr nz,.buttons
    ld hl,.play
.buttons:
    call ChoiceKeys
    pop af
    pop hl
    ld c,0
    jr PowerList
.edit:
    LINE 1,4,HONEY,"WAVE 1 SETUP"
    LINE 4,3,ICE,"RANKS LEFT   0"
    LINE 14,2,PAPER,"  REFUND   ADD  "
    db $ff
.play:
    db 40," PLAY  ",41," CANCEL"
    ASSERT @ - .play == 16
.spend:
    db "USE ALL ",41," CANCEL"
    ASSERT @ - .spend == 16

CourtPick::
    ld c,1
PowerList:
    push af
    push hl
    push bc
    ld hl,.names
    call CardLines
    FOR I,3
        ld de,sCard+(6+2*I)*32+2
        ld b,1
        ld a,BLUSH
        call CardPaint
        IF I == 0
            ld a,5
        ELSE
            ld a,29+I
        ENDC
        ld [de],a
    ENDR
    pop bc
    pop hl
    push hl
    ld de,sCard+6*32+15
    ld b,3
.rank:
    ld a,[hl+]
    add c
    cp 3
    jr c,.open
    ld a,'M'
    ld [de],a
    inc de
    ld a,'A'
    ld [de],a
    inc de
    ld a,'X'
    ld [de],a
    jr .next
.open:
    ; An earned pick changes one rank (0→1 or 1→2). The free editor
    ; instead shows the current allocation, including unspent zeroes.
    sub c
    add '0'
    ld [de],a
    inc de
    bit 0,c
    jr z,.split
    push af
    ld a,120
    ld [de],a
    inc de
    pop af
    inc a
    jr .value
.split:
    ld a,'/'
    ld [de],a
    inc de
    ld a,'2'
.value:
    ld [de],a
.next:
    ; Advance two rows, crossing the page between rows six and eight.
    ld a,e
    add 62
    ld e,a
    jr nc,:+
    inc d
:
    dec b
    jr nz,.rank
    pop hl
    pop af
    ld e,a
    ld d,0
    add hl,de
    ld b,a
    add a
    add b
    add c
    add [hl]
    push af
    ld a,b
    add a
    add 6
    ld hl,sCard+1
    ld bc,32
    call Strip
    ld [hl],4
    ld d,h
    ld e,l
    ld b,17
    ld a,HONEY
    call CardPaint
    pop af
    ld hl,.descriptions
    ld bc,20
    call Strip
    ld de,sCard+12*32
    ld a,ICE
    ld b,20
    call CardPaint
    ld b,20
    jp CopyLine
.names:
    LINE 6,4,PAPER,"FAST CAST"
    LINE 8,4,PAPER,"MONGO"
    LINE 10,4,PAPER,"DASH BLAST"
    db $ff
.descriptions:
    db "  3 CASTS PER SEC   "
    db "  4 CASTS PER SEC   "
    db "  6 CASTS PER SEC   "
    db "  + ORBITING BITES  "
    db "  ORBITS AND BITES  "
    db "  TWO RAPTORS BITE  "
    db " + BURST AFTER DASH "
    db "  BURST AFTER DASH  "
    db " WIDER + 2X DAMAGE  "
    ASSERT @ - .descriptions == 9*20


; Resume and picker are in the same positions in every game.
PauseHeading:
    call CardHeader
    ld a,34
    call StageHeading
    ld hl,KeysResume
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip

; DE addresses the first cell of a single Court control line.
CourtButtons:
    inc de
    inc de
    ld a,PAPER
    ld b,16
    call CardPaint
    ld hl,.buttons
    ld b,16
    jp CopyLine
.buttons:
    db 40," DASH    ",41," NOVA"
    ASSERT @ - .buttons == 16

CourtPause::
    ; The only extra score here is a changing boss prize. Give a
    ; single cue for the current opening while that prize is in play.
    push af
    call CardBase
    call PauseHeading
    pop af
    and a
    ld de,sCard+11*32
    jp z,CourtButtons
    push af
    ld hl,.bonus
    call CardLines
    pop af
    srl a
    ld b,a
    jr nc,.write
    ld a,'5'
    ld [sCard+13*32+14],a
.write:
    ld a,b
    add '0'
    ld [sCard+13*32+13],a
    ldh a,[sCursor]
    cp 3
    ld hl,.dozer
    jp z,CardLines
    cp 6
    ld hl,.keeper
    jp z,CardLines
    ld hl,.champ
    jp CardLines
.bonus:
    LINE 13,3,HONEY,"BOSS NOW +0000"
    db $ff
.dozer:
    CENTER 11,ICE,"HIT AFTER A CRASH"
    db $ff
.keeper:
    CENTER 11,ICE,"HIT FROM BEHIND"
    db $ff
.champ:
    CENTER 11,ICE,"DODGE BOTH RUSHES"
    db $ff

; A = pause page, B = banked gates, C = choice. Use the same live
; points as the HUD, including the unfinished climb, on both cards.
PuddlePause::
    push bc
    cp 1
    jr z,.confirm
    push af
    ld hl,sLivePoints
    call CardBase
    call PauseHeading
    ld hl,.normal
    call CardLines
    pop af
    cp 2
    jr nz,.ready
    ; Replace the whole score row. Never leave digits behind the error.
    ld hl,.failed
    call CardLines
.ready:
    ld hl,KeysBoard
    ld de,sCard+16*32
    ld a,HONEY
    call CardStrip
    pop bc
    ld a,b
    add '0'
    ld [sCard+10*32+15],a
    jr .picked
.confirm:
    ld a,2
    call CardFrame
    call CardHeader
    call CardName
    ; Draw the fixed label last. A board subtotal takes at most four
    ; places. Its leading spaces must not erase the end of POINTS LOST.
    ld hl,sLivePoints+2
    ld de,sCard+8*32+11
    ld bc,'0'*256+' '
    call ScoreDigits
    ld hl,.confirmText
    call CardLines
    pop bc
    ld a,b
    add '0'
    ld [sCard+6*32+17],a
    push bc
    ld hl,.keys
    bit 0,c
    jr z,.confirmKeys
    ld hl,.release
    ld de,sCard+16*32+1
    ld b,18
    ld a,HONEY
    call CardPaint
    ld b,18
    call CopyLine
    jr .done
.confirmKeys:
    call ChoiceKeys
.done:
    pop bc
.picked:
    ld hl,sCard+12*32+2
    bit 0,c
    jr z,.place
    ld hl,sCard+14*32+2
.place:
    ld [hl],4
    ld d,h
    ld e,l
    ld a,HONEY
    ld b,16
    jp CardPaint
.normal:
    LINE 10,2,ICE,"GATES        0/3"
    LINE 12,4,PAPER,"RESUME"
    LINE 14,4,PAPER,"RESTART BOARD"
    db $ff
.confirmText:
    CENTER 1,HONEY,"RESTART?"
    LINE 6,2,PAPER,"GATES LOST     0"
    LINE 8,2,PAPER,"POINTS LOST"
    CENTER 10,ICE,"BESTS ARE SAFE"
    LINE 12,4,PAPER,"CANCEL"
    LINE 14,4,PAPER,"RESTART BOARD"
    db $ff
.release:
    db "TAP ",40," ONLY  ",41," BACK"
    ASSERT @ - .release == 18
.failed:
    LINE 6,2,HONEY,"  SAVE FAILED!  "
    db $ff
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
