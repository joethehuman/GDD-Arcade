; Quiet screens in the collection have their own two signed BG pages.
; Neither game patterns nor palettes are replaced. The two-plane map
; is composed outside VBlank, then sent to $9c00 as a single page turn.
SECTION "Result display", WRAMX[$d700], BANK[1]
sCard:: ds 18*32
sCardInk:: ds 18*32
sGain: ds 3                  ; before then delta, packed BCD in tens
sRamp: ds 4                  ; cream, gold, cool, accent in this game
ASSERT @ < $df00

SECTION "Result state", HRAM
hCardKind:: ds 1             ; 0 ordinary game, 1 clear, 2 pause/loss
hRibbonIndex: ds 1
hRibbonClock: ds 1

SECTION "Collection scorecards", ROM0
LoadCardTiles:
    xor a
    ldh [hCardKind],a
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
    ASSERT CardStripsEnd-CardStrips <= 2048
    call VideoCopy
    xor a
    ldh [rVBK],a
    call CancelLaunch
    ldh a,[hArcadeGame]
    and a
    ret nz
    ; Discard the return into the dispatcher if Select canceled this page.
    pop hl
    jp Menu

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
    ld [sCard+6*32+18],a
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
    add '1'
    ld [sCard+13*32+13],a
    ldh a,[hUnread]
    sub b
    add LOW(hPrizes)-1
    ld l,a
    ld h,$ff
    ld a,[hl]
    dec a
    ld hl,CardPrizes
    ld bc,20
    call Strip
    ld de,sCard+14*32
    ld b,20
    jp CopyLine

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

; Tile quartet A at DE with logical color C. The second row starts at +32.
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
    ; Called twice by PairBadge below, which restores the row origin.
    ret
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

; HL points to the current attempt, A = 1 clear or 2 pause/loss.
CardBase:
    ldh [hCardKind],a
    push hl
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
    call .rail
    ld hl,SetScore
    ld de,sCard+3*32+2
    ld b,7
    ld a,PAPER
    call PartialStrip
    ld hl,SetBest
    ld de,sCard+4*32+2
    ld b,7
    ld a,HONEY
    call PartialStrip
    ld hl,SetTotal
    ld de,sCard+5*32+2
    ld b,7
    ld a,ICE
    call PartialStrip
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

; Use a pair of hand-cut emblems for the active game. The final stop
; trades these for a matched gold cup and crown.
CardHeader:
    ldh a,[hArcadeGame]
    dec a
    add a
    add a
    add 6
    ld de,sCard+1
    ld c,ICE
    call PairBadge
    ld de,sCard+17
    ld a,22
    ld c,HONEY
    jp PairBadge
FinalHeader:
    ld de,sCard+1
    ld a,18
    ld c,HONEY
    call PairBadge
    ld de,sCard+17
    ld a,18
    jp PairBadge
StageDigits:
    ld c,'0'
    ldh a,[sCursor]
    jp TileNumber

ClearCard:
    ld a,1
    call CardBase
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
    ld hl,SetRecord
    ld de,sCard+6*32+2
    ld b,7
    ld a,HONEY
    call PartialStrip
    ld de,sCard+6*32+9
    ld b,10
    ld a,HONEY
    call CardPaint
    ld de,sCard+6*32+1
    ld a,HONEY
    ld b,1
    call CardPaint
    ld hl,sGain+2
    ld de,sCard+6*32+11
    ld bc,'0'*256+' '
    call ScoreDigits
    ; Place the plus against the first significant digit, even at the cap.
    ld hl,sCard+6*32+11
    ld a,' '
.skip:
    cp [hl]
    jr nz,.plus
    inc hl
    jr .skip
.plus:
    dec hl
    ld [hl],'+'
    jr .award
.retained:
    ld hl,.held
    call CardLines
.award:
    ldh a,[hResult]
    and a
    jr z,.explain
    ld hl,.trophies
    call CardLines
    ldh a,[hResult]
    add '0'
    ld [sCard+13*32+15],a
    ld a,3
    ld [sCard+13*32+3],a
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
    CENTER 6,PAPER,"TOTAL UNCHANGED"
    db $ff
.trophies:
    LINE 13,3,HONEY,"  TROPHY  1/1"
    db $ff
.warning:
    CENTER 6,BLUSH,"SAVE FAILED!"
    CENTER 14,PAPER,"CHECK CARTRIDGE"
    db $ff

FinishKeys:
    call FinalHeader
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
    ld hl,.room
    call CardLines
    ld de,sCard+1*32+9
    call StageDigits
    jr .stats
.last:
    call FinishKeys
    ld hl,.final
    call CardLines
.stats:
    ld hl,.bonus
    call CardLines
    pop de
    pop bc
    ld a,b
    add '0'
    ld [sCard+8*32+7],a
    ld a,c
    and 15
    add '0'
    ld [sCard+8*32+16],a
    ld a,c
    swap a
    and 15
    jr z,.short
    add '0'
    ld [sCard+8*32+15],a
    jr .pounce
.short:
    ld a,' '
    ld [sCard+8*32+14],a
    ld a,'+'
    ld [sCard+8*32+15],a
.pounce:
    ld a,d
    cp 1
    ld hl,.one
    jp z,CardLines
    ld hl,.learn
    jp CardLines
.room:
    LINE 1,3,HONEY,"ROOM 01 CLEAR!"
    db $ff
.final:
    CENTER 1,HONEY,"ALL 18 ROOMS!"
    db $ff
.bonus:
    LINE 8,1,ICE,"CHAIN 0"
    LINE 8,10,ICE,"TIME+000"
    db $ff
.one:
    CENTER 10,HONEY,"ONE POUNCE +500"
    db $ff
.learn:
    CENTER 10,PAPER,"POP FAST TO DOUBLE"
    CENTER 11,PAPER,"THE NEXT POP"
    db $ff

MagicBreak::
    ; A zero heart count means a loss. A pause can also show a live score.
    push af
    ld a,2
    call CardBase
    pop af
    and a
    jr z,.lost
    call CardHeader
    ld hl,KeysResume
    ld de,sCard+16*32
    ld a,HONEY
    call CardStrip
    ld hl,.pause
    jp CardLines
.lost:
    call RetryKeys
    ld hl,.loss
    jp CardLines
.pause:
    CENTER 1,HONEY,"GAME PAUSED"
    CENTER 8,ICE,"TRAP NEARBY FOES"
    CENTER 9,PAPER,"LAND ON ONE ORB"
    CENTER 10,PAPER,"TO POP THE REST"
    CENTER 12,HONEY,"ONE POUNCE +500"
    CENTER 13,ICE,"EACH SECOND +10"
    db $ff
.loss:
    CENTER 1,BLUSH,"OUT OF HEARTS"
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
    ld hl,.board
    call CardLines
    ld de,sCard+32+10
    call StageDigits
    jr .gates
.final:
    call FinishKeys
    ld hl,.lights
    call CardLines
.gates:
    ld hl,.three
    call CardLines
    pop af
    and a
    jr nz,.miss
    ld hl,.clean
    jp CardLines
.miss:
    push af
    ld hl,.again
    call CardLines
    pop af
    ld de,sCard+10*32+13
    ld c,'0'
    jp TileNumber
.board:
    LINE 1,3,HONEY,"BOARD 01 CLEAR"
    db $ff
.lights:
    CENTER 1,HONEY,"27 GATES LIT!"
    db $ff
.three:
    CENTER 8,ICE,"3 GATES AT 100 EACH"
    db $ff
.clean:
    CENTER 10,HONEY,"NO MISSES +100"
    db $ff
.again:
    LINE 10,5,PAPER,"MISSES 00"
    CENTER 11,ICE,"NO MISSES ADDS 100"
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
    CENTER 11,PAPER,"DASH TO DODGE"
    CENTER 12,PAPER,"NOVA IN A CROWD"
    db $ff
.kept:
    CENTER 9,ICE,"POWERS KEPT"
    db $ff
.first:
    CENTER 9,ICE,"6 GEMS REFILL NOVA"
    db $ff

CourtClear::
    ; HL score, B hearts, C boss bonus in 500-point stars, D choice flag.
    push bc
    push de
    call ClearCard
    ldh a,[sCursor]
    cp 9
    jr z,.final
    ld hl,.wave
    call CardLines
    ld de,sCard+32+9
    call StageDigits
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
    ld [sCard+8*32+11],a
    bit 0,c
    jr z,.hearts
    ld a,'5'
    ld [sCard+8*32+12],a
    jr .hearts
.regular:
    push bc
    ld hl,.surge
    call CardLines
    pop bc
.hearts:
    ld a,b
    add '0'
    ld [sCard+9*32+12],a
    ldh a,[sCursor]
    cp 9
    ret nz
    ld hl,.won
    jp CardLines
.choose:
    ld hl,.ranks
    call CardLines
    ret
.wave:
    LINE 1,3,HONEY,"WAVE 01 CLEAR!"
    db $ff
.all:
    CENTER 1,HONEY,"ALL 9 WAVES!"
    db $ff
.won:
    CENTER 11,HONEY,"ARENA CHAMPION!"
    db $ff
.duel:
    LINE 8,2,HONEY,"BOSS    +0000"
    db $ff
.heartLine:
    LINE 9,2,ICE,"HEARTS   +000"
    db $ff
.surge:
    CENTER 11,PAPER,"SURGE DOUBLES PTS"
    db $ff
.ranks:
    CENTER 8,ICE,"PICK A POWER"
    LINE 9,4,PAPER,"FAST CAST"
    LINE 10,4,PAPER,"MONGO"
    LINE 11,4,PAPER,"DASH BLAST"
    db $ff

; A selects the next rank. HL is the three current power levels.
CourtPick::
    push af
    push hl
    ld de,sCard+9*32+16
    ld b,3
.rank:
    ld a,[hl+]
    cp 2
    jr c,.open
    dec de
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
.next:
    ld a,e
    add 31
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
    add LOW(sCard+9*32+2)
    ld e,a
    ld d,HIGH(sCard+9*32)
    ld a,4
    ld [de],a
    push bc
    ld b,16
    ld a,HONEY
    call CardPaint
    pop bc
    ld hl,.descriptions
    ld a,c
    ld bc,20
    call Strip
    ld de,sCard+12*32
    ld b,20
    jp CopyLine
.descriptions:
    db "   3 TO 4 CASTS/S   "
    db "   4 TO 6 CASTS/S   "
    db "   ORBIT AND BITE   "
    db "   SECOND RAPTOR    "
    db "   BLAST ON STOP    "
    db "  WIDER 2X BLAST    "
    ASSERT @ - .descriptions == 6*20
