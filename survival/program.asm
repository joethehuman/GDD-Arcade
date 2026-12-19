; The show bill. Type, target, base spacing in ticks, pack size (or escort
; budget), entrance circuit, heal after, repeating cast and short marquee.
; An optional sequence of pairs specifies remaining seconds and event.
; No event is a required kill. Mandatory admissions are always retried.
DEF PINCH = 1
DEF SPRINT = 2
DEF SHIFT_DOORS = 3
DEF VENTS = 4
DEF SWEEP = 5
DEF GOLD_LANE = 6
DEF BLUE_LANE = 7
DEF FLIP = 8

PUSHS
SECTION "Court program", ROMX, BANK[SURVIVAL_ART]
MACRO BILL
    ASSERT \2 > 0 && \2 <= 48 && \3 > 0
    ASSERT STRLEN(\7)==8 && STRLEN(\8)<=15
    ASSERT (\1 != SURVIVE) || (\2 < boutDataEnd-events)
    ASSERT (\1 != DEFEAT && \1 != HUNT) || (\4 > 0)
    ASSERT _NARG == 8 || \1 == SURVIVE
    db \1,\2,\3,\4,\5,\6
    FOR I,1,9
        DEF kind\@ = STRFIND("GBKJ",STRSLICE(\7,I-1,I))
        ASSERT kind\@ >= 0
        db kind\@
        PURGE kind\@
    ENDR
    ds (15-STRLEN(\8))/2,0
    db \8
    ds (16-STRLEN(\8))/2,0
    ; Emit a compact list. The loader expands it to a per-second index.
    SHIFT 8
    REPT _NARG/2
        ASSERT \1 >= 1 && \1 <= 26
        db \1,\2
        SHIFT 2
    ENDR
    ASSERT _NARG == 0
    db 0
ENDM
MACRO DUEL_BILL
    BILL DUEL,1,20,0,PERIMETER,0,"GGGGGGGG",\1
ENDM

billIndex:
    dw GreenBill, FeedingBill, DozerBill, DockBill, NightBill
    dw KeeperBill, PensBill, LastBill, FinalBill
GreenBill:
    db 2
    BILL SURVIVE,18,29,0,PERIMETER,1,"GGGGGGGG","OPENING BELL"
    BILL DEFEAT,30,22,8,PERIMETER,0,"GGGGGGGG","CROWD CONTROL"
FeedingBill:
    db 3
    BILL DEFEAT,32,22,8,PERIMETER,0,"GGBBGGGB","DINNER BELL"
    BILL SURVIVE,18,26,0,FLIGHT,1,"BBGKBBGB","THE SWARM",13,SWEEP,6,SWEEP
    BILL DEFEAT,36,19,12,SIDES,0,"KGGGBKKG","HUNGRY GUESTS"
DozerBill:
    db 2
    BILL SURVIVE,18,22,0,LANES,0,"KGGKGKGG","HEAVY TRAFFIC",12,PINCH,5,PINCH
    BILL DEFEAT,32,25,8,LANES,1,"KGBGGKBG","CLEAR THE TRACK"
    DUEL_BILL "MURDER DOZER"
DockBill:
    db 4
    BILL SURVIVE,18,20,0,DOORS,0,"KGGKGBGG","INCOMING CARGO",13,SHIFT_DOORS,7,SHIFT_DOORS
    BILL DEFEAT,36,21,12,DOORS,1,"KBGGGKBG","UNLOADING"
    BILL SURVIVE,16,20,0,DOORS,0,"KGBGGKGB","PRESSURE VENTS",14,VENTS,11,SHIFT_DOORS,8,VENTS,5,SHIFT_DOORS,2,VENTS
    BILL HUNT,3,18,6,DOORS,0,"GGGGBGGG","DOCK SECURITY"
NightBill:
    db 4
    BILL DEFEAT,36,21,9,PERIMETER,0,"JGGBKGGG","LATE ARRIVALS"
    BILL SURVIVE,20,22,0,SIDES,1,"GGKGGGBG","ON THE CLOCK",19,SPRINT,15,SPRINT,11,SPRINT,7,SPRINT,4,SPRINT
    BILL HUNT,3,18,6,SIDES,0,"GGKGBGGG","NIGHT WATCH"
    BILL SURVIVE,22,19,0,PERIMETER,0,"KBGKGGBG","OVERTIME",21,SPRINT,17,PINCH,14,SPRINT,11,SPRINT,8,PINCH,6,SPRINT,3,SPRINT
KeeperBill:
    db 3
    BILL HUNT,3,18,7,SIDES,1,"GGGBGGGG","THE GUARD"
    BILL SURVIVE,20,22,0,LANES,0,"KGKKGGBK","CLOSING RANKS",18,PINCH,13,PINCH,8,PINCH,4,PINCH
    BILL DEFEAT,36,25,9,DIAGONALS,1,"KKGGKBGK","BREAK THE LINE"
    DUEL_BILL "THE KEEPER"
PensBill:
    db 5
    BILL SURVIVE,18,21,0,DIAGONALS,0,"KGKGGKGB","LOOSE ANIMALS",15,PINCH,9,PINCH,5,PINCH
    BILL DEFEAT,40,20,10,DIAGONALS,1,"KGGKKGGB","STAMPEDE"
    BILL SURVIVE,20,23,0,DIAGONALS,0,"KGKGGGKK","FLIGHT RISK",19,SWEEP,14,SWEEP,9,SWEEP,4,SWEEP
    BILL HUNT,4,16,8,DIAGONALS,1,"KGGKGGGB","RINGLEADERS"
    BILL SURVIVE,24,19,0,DIAGONALS,0,"KGGKKGGK","LOCKDOWN",22,PINCH,19,SWEEP,15,PINCH,12,SWEEP,8,PINCH,5,SWEEP,2,PINCH
LastBill:
    db 6
    BILL DEFEAT,36,20,12,PERIMETER,0,"GKGKGKGG","OPENING ACT"
    BILL SURVIVE,18,21,0,FLIGHT,1,"BBKBGBGB","THE SWARM",16,SWEEP,11,SWEEP,6,SWEEP
    BILL SURVIVE,16,20,0,SIDES,0,"KGKGGKGB","STAMPEDE",16,SPRINT,13,SPRINT,10,SPRINT,7,SPRINT,4,SPRINT,2,SPRINT
    BILL HUNT,4,15,8,SIDES,1,"KGGKBGGB","HEAVY HITTERS"
    BILL DEFEAT,48,17,12,PERIMETER,0,"KGBGGBKG","FEEDING FRENZY"
    BILL SURVIVE,25,17,0,PERIMETER,0,"KBGKKKBG","LAST CALL",24,SPRINT,21,PINCH,19,GOLD_LANE,16,SPRINT,13,GOLD_LANE,10,PINCH,8,BLUE_LANE,5,SWEEP,3,BLUE_LANE
FinalBill:
    db 5
    BILL SURVIVE,22,18,0,PARADE,0,"KBGGKGKB","ROLL CALL",18,FLIP,13,FLIP,8,FLIP,4,FLIP
    BILL DEFEAT,40,19,10,PERIMETER,1,"JKBGGKBG","THE NIGHT SHIFT"
    ; Keep all four captains. Space out their guards before the two
    ; overlapping survival waves and the final duel.
    BILL HUNT,4,16,8,LANES,0,"KGBKGGBG","ROYAL GUARD"
    BILL SURVIVE,22,18,0,DIAGONALS,0,"KBGKGKGG","BREAKOUT",21,PINCH,18,SWEEP,15,PINCH,12,SPRINT,9,SWEEP,6,PINCH,4,SWEEP
    BILL SURVIVE,26,17,0,PERIMETER,1,"KBKGGKBG","FINAL ROUND",25,GOLD_LANE,22,SPRINT,19,PINCH,17,BLUE_LANE,14,SWEEP,11,SPRINT,8,GOLD_LANE,5,PINCH,3,BLUE_LANE
    DUEL_BILL "THE CHAMPION"
PURGE BILL, DUEL_BILL

readBill:
    ld a,[wave]
    add a
    ld e,a
    ld d,0
    ld hl,billIndex
    add hl,de
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    ld a,[hl+]
    ld [boutCount],a
    ld a,[bout]
    ld b,a
    ld de,events-boutData
.skip:
    dec b
    jr z,.found
    add hl,de
.events:
    ld a,[hl+]
    and a
    jr z,.skip
    inc hl
    jr .events
.found:
    ld de,boutData
    ld b,events-boutData
.copy:
    ld a,[hl+]
    ld [de],a
    inc de
    dec b
    jr nz,.copy
    ld b,boutDataEnd-events
    xor a
.clear:
    ld [de],a
    inc de
    dec b
    jr nz,.clear
.expand:
    ld a,[hl+]
    and a
    ret z
    add LOW(events)
    ld e,a
    ld d,HIGH(events)
    ld a,[hl+]
    ld [de],a
    jr .expand
ASSERT HIGH(events) == HIGH(boutDataEnd-1)
POPS
