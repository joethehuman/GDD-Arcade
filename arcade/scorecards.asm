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
    ld [sCard+6*32+1],a
    ld [sCard+6*32+10],a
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
    ld a,b
    add '1'
    ld [sCard+13*32+14],a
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
    ld de,sCard+7*32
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

; HL points to the current attempt.
CardBase:
    push hl
    call CardFrame
    ld hl,.labels
    call CardLines
    pop hl
    inc hl
    inc hl
    ld de,sCard+3*32+11
    ld bc,'0'*256+' '
    call ScoreDigits
    call ActiveProfile
    ldh a,[sCursor]
    call BestAddress
    inc hl
    inc hl
    ld de,sCard+4*32+11
    ld a,HONEY
    call .number
    call ActiveProfile
    ld l,P_TOTAL+2
    ld de,sCard+5*32+11
    ld a,ICE
.number:
    ld b,7
    call CardPaint
    ld bc,'0'*256+' '
    jp ScoreDigits
.labels:
    LINE 3,2,PAPER,"SCORE"
    LINE 4,2,HONEY,"BEST"
    LINE 5,2,ICE,"TOTAL"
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
    pop af
    ld hl,sCard+32+11
    REPT 5
        ld [hl+],a
        inc a
    ENDR
    inc de
StageDigits:
    ld c,'0'
    ldh a,[sCursor]
    jp TileNumber

; Give the attempt the prominent face, with the actual increase opposite.
; A lower score leaves the old best visible. A new best is the attempt
; itself. In both cases the total is the sum after applying the cap.
ClearCard:
    push hl
    ld a,1
    call CardFrame
    pop hl
    inc hl
    inc hl
    ld de,sCard+4*32+21      ; offscreen scratch in the map's 12-cell gutter
    ld bc,'0'*256+' '
    call ScoreDigits         ; HL first significant digit, D digits minus one
    inc d
    ld b,d
    ld de,sCard+4*32+2
    push bc
    ld a,PAPER+8
    call CardPaint
    pop bc
    push bc
    ld de,sCard+5*32+2
    ld a,PAPER+8
    call CardPaint
    pop bc
    ld de,sCard+4*32+2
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
    ld hl,.scores
    call CardLines
    call ActiveProfile
    ld l,P_TOTAL+2
    ld de,sCard+6*32+11
    ld a,ICE
    call CardBase.number
    call CardHeader
    ld hl,KeysAdvance
    ld de,sCard+16*32
    ld a,HONEY
    call CardStrip
    call ResultNotice
    cp 4
    jp z,.failed
    ldh a,[sRecord]
    and a
    jr z,.retained
    ld hl,.record
    call CardLines
    ld hl,SetGain
    ld de,sCard+3*32+13
    ld b,5
    ld a,HONEY
    call PartialStrip
    ld de,sCard+4*32+10
    ld a,HONEY
    ld b,8
    call CardPaint
    inc de
    ld hl,sGain+2
    ld bc,'0'*256+' '
    call ScoreDigits
    ; Place the plus against the first significant digit, even at the cap.
    dec hl
    ld [hl],'+'
    jr .award
.retained:
    ld hl,.held
    call CardLines
    ld hl,SetHeld
    ld de,sCard+3*32+13
    ld b,5
    ld a,HONEY
    call PartialStrip
    call ActiveProfile
    ldh a,[sCursor]
    call BestAddress
    inc hl
    inc hl
    ld de,sCard+4*32+11
    ld a,HONEY
    call CardBase.number
.award:
    ldh a,[hResult]
    and a
    jr z,.explain
    cp 2
    jr nc,.many
    ld hl,.single
    call CardLines
    ld a,3
    ld [sCard+13*32+4],a
    jr .name
.many:
    ld hl,.trophies
    call CardLines
    ldh a,[hResult]
    add '0'
    ld [sCard+13*32+16],a
    ld a,3
    ld [sCard+13*32+1],a
.name:
    ld de,sCard+14*32
    ld a,PAPER+8
    ld b,20
    call CardPaint
    ld a,108
    REPT 20
        ld [de],a
        inc de
        inc a
    ENDR
    jp RibbonName
.explain:
    ld hl,SetExplanation
    ld de,sCard+14*32
    ld a,PAPER
    jp CardStrip
.failed:
    ld a,2
    ldh [hCardKind],a
    ld hl,.warning
    jp CardLines
.held:
    LINE 6,2,PAPER,"NO CHANGE"
    db $ff
.record:
    LINE 6,1,HONEY," NEW BEST "
    db $ff
.scores:
    LINE 3,2,PAPER,"SCORE"
    db 5*32+13, ICE << 2, 5, 119,120,121,122,123  ; GAME TOTAL
    db $ff
.trophies:
    LINE 13,1,HONEY,"  NEW TROPHY 1/2"
    db $ff
.single:
    LINE 13,4,HONEY,"  NEW TROPHY"
    db $ff
.warning:
    LINE 6,1,BLUSH,"NOT SAVED"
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
    ; HL attempt. B = chain, C = remaining seconds (BCD), D = pounces.
    push bc
    push de
    call ClearCard
    ldh a,[sCursor]
    cp 18
    jr z,.last
    call ClearHeading
    jr .stats
.last:
    call FinishKeys
    ld hl,.final
    call CardLines
.stats:
    ldh a,[sCursor]
    cp 18
    ld hl,.bonus
    jr nz,.normal
    ld hl,.lastBonus
.normal:
    call CardLines
    pop de
    pop bc
    ld a,b
    add '0'
    ld [sCard+8*32+7],a
    ld hl,sCard+8*32+16
    ldh a,[sCursor]
    cp 18
    jr nz,.seconds
    ld a,124
    FOR I,4
        ld [sCard+8*32+3+I],a
        inc a
    ENDR
    dec hl
.seconds:
    ld a,c
    and 15
    add '0'
    ld [hl-],a
    ld a,c
    swap a
    and 15
    jr z,.short
    add '0'
    ld [hl],a
    jr .pounce
.short:
    ld [hl],'+'
    dec hl
    ld [hl],' '
    ld a,c
    and a
    jr nz,.pounce
    inc hl
    ld [hl],' '
    inc hl
    ld [hl],'+'
.pounce:
    ldh a,[sCursor]
    cp 18
    jr z,.show
    ld a,d
    cp 1
    jr nz,.lesson
    ld hl,.one
    ld a,b
    cp 7
    jp c,CardLines
    ld hl,.perfect
    jp CardLines
.lesson:
    ldh a,[sCursor]
    cp 2
    ld hl,.bounce
    jp z,CardLines
    cp 3
    ld hl,.drop
    jp z,CardLines
    ; The first three rooms teach a move. After that, recognize
    ; the longest actual chain, even if it took several landings.
    ld a,b
    cp 7
    ld hl,.seven
    jp nc,CardLines
    cp 6
    ld hl,.six
    jp z,CardLines
    cp 5
    ld hl,.five
    jp z,CardLines
    cp 4
    ld hl,.learn
    jp c,CardLines
    ldh a,[sCursor]
    cp 1
    ld hl,.hop
    jp z,CardLines
    and 3
    ld hl,.cue
    jp z,CardLines
    dec a
    ld hl,.link
    jp z,CardLines
    ld hl,.drift
    jp CardLines
.show:
    push de
    ld hl,.ribbon
    call CardLines
    pop de
    ld a,d
    cp 1
    ret nz
    ld hl,.swept
    jp CardLines
.final:
    CENTER 1,HONEY,"ALL 18 ROOMS"
    db $ff
.bonus:
    LINE 8,1,ICE,"CHAIN 0"
    LINE 8,10,ICE,"TIME+000"
    db $ff
.lastBonus:
    LINE 8,3,ICE,"    0 TIME+000"
    db $ff
.perfect:
    CENTER 11,ICE,"TAKE A BOW, JESSIE"
.one:
    CENTER 10,HONEY,"ONE POUNCE +500"
    db $ff
.seven:
    CENTER 10,HONEY,"12700 IN ONE CHAIN"
    CENTER 11,PAPER,"APPLAUSE, CARL!"
    db $ff
.six:
    CENTER 10,HONEY,"CHAIN WORTH 6300"
    db $ff
.five:
    CENTER 10,HONEY,"CHAIN WORTH 3100"
    db $ff
.hop:
    CENTER 10,PAPER,"TAP A TO HOP LOW"
    CENTER 11,ICE,"HOLD A TO GO HIGH"
    db $ff
.cue:
    CENTER 10,PAPER,"POP AGAIN BEFORE"
    CENTER 11,ICE,"THE BAR RUNS OUT"
    db $ff
.link:
    CENTER 10,PAPER,"4 POPS IN A CHAIN"
    CENTER 11,ICE,"EARN 1500 POINTS"
    db $ff
.learn:
    CENTER 10,PAPER,"EACH POP DOUBLES"
    CENTER 11,ICE,"IN A CHAIN"
    db $ff
.bounce:
    CENTER 10,PAPER,"HOLD A TO CLIMB"
    CENTER 11,PAPER,"AFTER A POUNCE"
    db $ff
.drop:
    CENTER 10,PAPER,"TAP DOWN TO DROP"
    CENTER 11,PAPER,"ONTO AN ORB"
    db $ff
.drift:
    CENTER 10,PAPER,"LET THE ORBS RISE"
    CENTER 11,ICE,"STARS POP TOGETHER"
    db $ff
.ribbon:
    CENTER 10,HONEY,"BRAVO, JESSIE!"
    db $ff
.swept:
    CENTER 11,PAPER,"1 POUNCE +500"
    db $ff

MagicBreak::
    ; A zero heart count means a loss. A pause can also show a live score.
    push af
    ld a,2
    call CardBase
    pop af
    and a
    jr z,.lost
    call PauseHeading
    ld hl,.pause
    jp CardLines
.lost:
    call RetryKeys
    ld hl,.loss
    jp CardLines
.pause:
    CENTER 8,ICE,"STARS POP TOGETHER"
    CENTER 9,PAPER,"POP AGAIN IN TIME"
    CENTER 10,PAPER,"TO KEEP THE CHAIN"
    CENTER 12,HONEY,"ONE POUNCE CLEAR"
    CENTER 13,HONEY,"EARNS 500 EXTRA"
    db $ff
.loss:
    CENTER 1,BLUSH,"HEARTS GONE!"
    CENTER 6,PAPER,"CLEAR TO RECORD"
    CENTER 9,ICE,"HOLD A TO CLIMB"
    CENTER 11,PAPER,"LAND ON BLUE ORBS"
    CENTER 12,PAPER,"BEFORE THEY BREAK"
    db $ff

PuddleClear::
    ; HL points to the final score. A = number of misses.
    push af
    call ClearCard
    ldh a,[sCursor]
    cp 9
    jr z,.final
    call ClearHeading
    jr .gates
.final:
    call FinishKeys
    ld hl,.lights
    call CardLines
.gates:
    ld hl,.three
    call CardLines
    ldh a,[sCursor]
    cp 9
    jr nz,.attempt
    ld hl,.queen
    call CardLines
.attempt:
    pop af
    and a
    jr nz,.miss
    ld hl,.clean
    call CardLines
    ldh a,[sCursor]
    cp 9
    ret z
    cp 3
    ld hl,.clock
    jp c,CardLines
    ld hl,.center
    jp z,CardLines
    cp 6
    ld hl,.traffic
    jp c,CardLines
    cp 7
    ld hl,.center
    jp z,CardLines
    ld hl,.dry
    jp CardLines
.miss:
    push af
    ld hl,.again
    call CardLines
    pop af
    ld de,sCard+9*32+16
    ld c,'0'
    call TileNumber
    ldh a,[sCursor]
    cp 9
    ret z
    ld hl,.extra
    jp CardLines
.extra:
    CENTER 11,ICE,"NO MISSES ADDS 100"
    db $ff
.clock:
    CENTER 11,PAPER,"GATE TIME MAX +150"
    db $ff
.center:
    CENTER 11,PAPER,"CENTER LANDING +20"
    db $ff
.traffic:
    CENTER 11,PAPER,"CLOSE TAKEOFF +20"
    db $ff
.dry:
    CENTER 11,HONEY,"NOT ONE WET PAW!"
    db $ff
.lights:
    CENTER 1,HONEY,"27 GATES LIT"
    db $ff
.three:
    LINE 8,3,ICE,"3 GATES   +300"
    db $ff
.queen:
    CENTER 11,HONEY,"MONGO, WE WON!"
    db $ff
.clean:
    LINE 9,3,HONEY,"NO MISSES +100"
    db $ff
.again:
    LINE 9,3,PAPER,"MISSES      00"
    db $ff

CourtLoss::
    ld a,2
    call CardBase
    call RetryKeys
    ld hl,.loss
    call CardLines
    ld de,sCard+32+10
    call StageDigits
    ldh a,[sCursor]
    cp 1
    ld hl,.kept
    jp nz,CardLines
    ld hl,.first
    jp CardLines
.loss:
    LINE 1,4,BLUSH,"WAVE 01 LOST"
    CENTER 6,PAPER,"CLEAR TO RECORD"
    CENTER 11,PAPER,"A DASH   B NOVA"
    db $ff
.kept:
    CENTER 9,ICE,"POWERS KEPT"
    CENTER 12,PAPER,"MAP START TO EDIT"
    db $ff
.first:
    CENTER 9,ICE,"NOVA STARTS READY"
    CENTER 12,PAPER,"6 REFILL NOVA"
    db $ff

CourtClear::
    ; HL score, B hearts, C boss bonus in 500-point stars, D choice flag.
    push bc
    push de
    call ClearCard
    ldh a,[sCursor]
    cp 9
    jr z,.final
    call ClearHeading
    jr .detail
.final:
    call FinishKeys
    ld hl,.all
    call CardLines
.detail:
    pop de
    pop bc
    ld a,d
    and a
    jp nz,.choose
    push bc
    ld hl,.heartLine
    call CardLines
    pop bc
    ld a,c
    and a
    jr z,.regular
    push bc
    ld hl,.duel
    call CardLines
    pop bc
    ld a,c
    srl a
    add '0'
    ld [sCard+8*32+13],a
    bit 0,c
    jr z,.hearts
    ld a,'5'
    ld [sCard+8*32+14],a
    jr .hearts
.regular:
    push bc
    ld hl,.surge
    call CardLines
    pop bc
.hearts:
    ld a,b
    add '0'
    ld [sCard+9*32+14],a
    ldh a,[sCursor]
    cp 9
    jr z,.champion
    ld a,c
    and a
    jr nz,.boss
    ld a,b
    cp 4
    ret nz
    ld hl,.flawless
    jp CardLines
.boss:
    cp 9
    ld hl,.maximum
    jp z,CardLines
    ld hl,.swift
    jp CardLines
.champion:
    ld hl,.won
    jp CardLines
.choose:
    ; Wave six grants both a boss prize and a rank. Keep the payout
    ; clear of both the total explanation and the trophy ribbon.
    ld a,c
    and a
    jr z,.options
    push bc
    ld de,sCard+12*32
    ld b,20
    ld a,HONEY
    call CardPaint
    ld hl,.both
    ld b,20
    call CopyLine
    pop bc
    ld hl,-5
    add hl,de
    ld a,b
    add '0'
    ld [hl],a
    ld de,-7
    add hl,de
    ld a,c
    srl a
    add '0'
    ld [hl+],a
    bit 0,c
    jr z,.options
    ld [hl],'5'
.options:
    ld hl,.ranks
    call CardLines
    ld hl,KeysPick
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip
.both:
    db "  BOSS +0000 ",42,"+000  "
    ASSERT @ - .both == 20
.all:
    CENTER 1,HONEY,"ALL 9 WAVES!"
    db $ff
.won:
    CENTER 10,PAPER,"OUR PUBLIC"
    CENTER 11,HONEY,"ADORES US!"
    db $ff
.flawless:
    CENTER 11,HONEY,"COAT STILL PERFECT"
    db $ff
.maximum:
    CENTER 11,HONEY,"MAX BOSS BONUS!"
    db $ff
.swift:
    CENTER 11,PAPER,"-500 PER LOST STAR"
    db $ff
.duel:
    LINE 8,3,HONEY,"BOSS     +0000"
    db $ff
.heartLine:
    LINE 9,3,ICE,"HEARTS    +000"
    db $ff
.surge:
    CENTER 11,PAPER,"SURGE DOUBLES PTS"
    db $ff
.ranks:
    LINE 8,4,PAPER,"FAST CAST"
    LINE 9,4,PAPER,"MONGO"
    LINE 10,4,PAPER,"DASH BLAST"
    db $ff

; An unspent rank survives a cold boot. Give it the same selector as
; the clear that earned it, without showing a previous attempt as live.
CourtPending::
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,.earned
    call CardLines
    ld de,sCard+4*32+12
    call StageDigits
    ld hl,CourtClear.ranks
    call CardLines
    ld de,sCard+16*32+3
    ld a,HONEY
    ld b,14
    call CardPaint
    ld hl,.buttons
    ld b,14
    jp CopyLine
.earned:
    CENTER 1,HONEY,"NEW POWER!"
    LINE 4,6,ICE,"WAVE 00"
    CENTER 5,PAPER,"PICK A POWER"
    CENTER 13,PAPER,"2 RANKS PER POWER"
    db $ff
.buttons:
    db 40," PICK   ",41," MAP"
    ASSERT @ - .buttons == 14

; A selects the next rank. HL is the three current power levels.
CourtPick::
    push af
    push hl
    FOR I,3
        ld de,sCard+(8+I)*32+2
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
    ld de,sCard+8*32+15
    ld b,3
.rank:
    ld a,[hl+]
    cp 2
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
    add '1'
    ld [de],a
    inc de
    ld a,'/'
    ld [de],a
    inc de
    ld a,'2'
    ld [de],a
.next:
    ld a,e
    add 30
    ld e,a
    dec b
    jr nz,.rank
    pop hl
    pop af
    ld b,a
    ld e,a
    ld d,0
    add hl,de
    add a
    add [hl]
    ld c,a
    ld a,b
    swap a
    add a
    add LOW(sCard+8*32+1)
    ld e,a
    ld d,HIGH(sCard+8*32)
    ld a,4
    ld [de],a
    push bc
    ld b,17
    ld a,HONEY
    call CardPaint
    pop bc
    ; One line for the selected effect, with a gap before the trophy.
    push bc
    ld de,sCard+11*32
    ld a,ICE
    ld b,20
    call CardPaint
    pop bc
    ld hl,.descriptions
    ld a,c
    ld bc,20
    call Strip
    ld de,sCard+11*32
    ld b,20
    jp CopyLine
.descriptions:
    db "  AUTO 3 TO 4 / SEC "
    db "  AUTO 4 TO 6 / SEC "
    db "   ORBIT AND BITE   "
    db "   CLOCKWORK TWIN   "
    db "   BURST AFTER A    "
    db "  WIDER 2X BLAST    "
    ASSERT @ - .descriptions == 6*20

; Pause uses the same score columns and a stage-specific heading. A
; resume never writes any of the three values to the profile.
PauseHeading:
    call CardHeader
    ld a,34
    call StageHeading
    ld hl,KeysResume
    ld de,sCard+16*32
    ld a,HONEY
    jp CardStrip

CourtPause::
    ; HL score, DE points to the original wave tips, A boss stars.
    push af
    push de
    ld a,2
    call CardBase
    call PauseHeading
    pop hl
    ; Court text is ASCII. ID zero is also empty on the signed page.
    ld de,sCard+8*32
    ld b,7*32
    call CopyLine
    ld de,sCard+8*32
    ld a,ICE
    ld b,20
    call CardPaint
    ld de,sCard+12*32
    ld a,HONEY
    ld b,20
    call CardPaint
    ld de,sCard+14*32
    ld a,ICE
    ld b,20
    call CardPaint
    pop af
    and a
    jr nz,.duel
    ldh a,[sCursor]
    cp 1
    ret z
    ld hl,.hearts
    jp CardLines
.duel:
    push af
    ld hl,.bonus
    call CardLines
    pop af
    cp 2
    jr nz,.decays
    push af
    ld hl,.cap
    call CardLines
    pop af
.decays:
    srl a
    ld b,a
    jr nc,.write
    ld a,'5'
    ld [sCard+6*32+14],a
.write:
    ld a,b
    add '0'
    ld [sCard+6*32+13],a
    ret
.bonus:
    LINE 6,3,HONEY,"BOSS NOW +0000"
    CENTER 14,ICE,"-500 PER LOST STAR"
    db $ff
.cap:
    LINE 14,1,ICE,"  MINIMUM BONUS   "
    db $ff
.hearts:
    CENTER 14,ICE,"+100 PER HEART"
    db $ff

; A = pause page, B = gates, C = choice, D = misses. HL points to
; the 16 already centered letters of this board in its own character set.
PuddlePause::
    push af
    push bc
    push de
    push hl
    cp 1
    jr z,.confirm
    ld hl,sLivePoints
    ld a,2
    call CardBase
    call PauseHeading
    ld hl,.normal
    call CardLines
    ld de,sCard+14*32+2
    call PickKeys
    jr .name
.confirm:
    ld a,2
    call CardFrame
    call CardHeader
    ld hl,sLivePoints+2
    ld de,sCard+4*32+11
    ld bc,'0'*256+' '
    call ScoreDigits
    ; A single board fits four digits, leaving space for the full label.
    ld hl,.confirmText
    call CardLines
    ld de,sCard+16*32+2
    call PickKeys
.name:
    pop hl
    ld de,sCard+8*32+2
    ld b,16
    ld a,ICE
    call CardPaint
.letter:
    ld a,[hl+]
    cp $ff
    jr z,.details
    push hl
    ld hl,.letters
    ld c,a
    ld b,0
    add hl,bc
    ld a,[hl]
    ld [de],a
    inc de
    pop hl
    jr .letter
.details:
    pop de
    pop bc
    pop af
    cp 1
    jr z,.risk
    push bc
    push af
    ld a,b
    add '0'
    ld [sCard+9*32+7],a
    ld a,d
    ld de,sCard+9*32+18
    ld c,'0'
    call TileNumber
    pop af
    cp 2
    jr nz,.picked
    ld hl,.failed
    call CardLines
    jr .picked
.risk:
    ld a,b
    add '0'
    ld [sCard+3*32+17],a
    push bc
    ld a,c
    and a
    jr z,.picked
    ld hl,.release
    call CardLines
.picked:
    pop bc
    ld de,sCard+11*32+2
    ld a,c
    and a
    jr z,.arrow
    ld de,sCard+12*32+2
.arrow:
    ld a,4
    ld [de],a
    ld a,HONEY
    ld b,16
    jp CardPaint
.letters:
    db " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'=/+!"
.normal:
    LINE 9,1,PAPER,"GATES 0/3  MISS 00"
    LINE 11,4,PAPER,"RESUME"
    LINE 12,4,PAPER,"RESTART BOARD"
    db $ff
.confirmText:
    CENTER 1,HONEY,"RESTART?"
    LINE 3,2,PAPER,"GATES LOST     0"
    LINE 4,2,PAPER,"POINTS LOST"
    CENTER 6,ICE,"BESTS ARE SAFE"
    LINE 11,4,PAPER,"CANCEL"
    LINE 12,4,PAPER,"RESTART BOARD"
    db $ff
.release:
    CENTER 14,HONEY,"LET GO, TAP A ONLY"
    db $ff
.failed:
    CENTER 6,HONEY,"SAVE FAILED!"
    db $ff

PickKeys:
    ld b,16
    ld a,HONEY
    call CardPaint
    ld hl,.keys
    ld b,16
    jp CopyLine
.keys:
    db 40," CHOOSE  ",41," BACK"
    ASSERT @ - .keys == 16
