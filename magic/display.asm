; First map = arena and live HUD. Second = results, including the stage best.
WaitBlank:
.leave:
    ldh a,[rLY]
    cp 144
    jr nc,.leave
.enter:
    ldh a,[rLY]
    cp 144
    jr c,.enter
    ret

DMA:
    ld a,HIGH(wOAM)
    ldh [rDMA],a
    ld a,40
.wait:
    dec a
    jr nz,.wait
    ret
.end:

; HL = aligned source in ROM or WRAM. DE = aligned VRAM destination.
; A = number of 16-byte blocks minus one. All transfers are synchronous.
Blit:
    ld b,a
    ld a,h
    ldh [rHDMA1],a
    ld a,l
    ldh [rHDMA2],a
    ld a,d
    ldh [rHDMA3],a
    ld a,e
    ldh [rHDMA4],a
    ld a,b
    ldh [rHDMA5],a
    ret

CopyPage:
    ld a,35
    call Blit
    ld bc,576
    add hl,bc
    ld a,1
    ldh [rVBK],a
    ld a,35
    call Blit
    xor a
    ldh [rVBK],a
    ret

IF !DEF(COLLECTION)
; Boot only. The two fixed lower pages keep Select responsive during
; the banked copy. Send all additional patterns in one LCD-off GDMA.
; Outside this routine the room buffer always belongs to LoadStage.
MACRO LOAD_TILES
    ASSERT \1.end - \1 >= 2048 && \1.end - \1 <= 4096
    ASSERT (\1.end - \1) % 16 == 0
    ld hl,\1
    ld de,$8000
    REPT 2
        BANK_COPY \1,1024
        CHECK_EXIT wBest
    ENDR
    IF \1.end - \1 > 2048
        ASSERT (LOW(\1) & 15) == 0
        call LoadUpperTiles
        CHECK_EXIT wBest
    ENDC
ENDM

; HL already points at pattern 128. The CGB must see the art bank
; while it reads the source. Switch back before fetching the next
; instruction from the home bank, with interrupts still disabled.
ASSERT Background.end - Background == 2048
ASSERT Objects.end - Objects > 2048
LoadUpperTiles:
    ld a,h
    ldh [rHDMA1],a
    ld a,l
    ldh [rHDMA2],a
    ld a,8
    ldh [rHDMA3],a
    xor a
    ldh [rHDMA4],a
    ld hl,.start
    ld de,wRoomBuffer
    ld b,.end-.start
    call Copy
    jp wRoomBuffer
.start:
    ld a,MAGIC_ART
    ld [$2000],a
    ld a,(Objects.end-Objects-2048)/16-1
    ldh [rHDMA5],a
    ld a,MAGIC_BANK
    ld [$2000],a
    ret
.end:

ENDC

InitGraphics:
IF DEF(COLLECTION)
    ASSERT Background.end-Background == 128*16
    BOOT_TILES Background,$8000,128,MAGIC_ART
    ld a,1
    ldh [rVBK],a
    BOOT_TILES Objects,$8000,128,MAGIC_ART
    DEF TAIL_TILES EQU (Objects.end-Objects)/16-128
    BOOT_TILES Objects+2048,$8800,TAIL_TILES,MAGIC_ART
    xor a
    ldh [rVBK],a
    ret

; The full upper OBJ page needs its entire blank. Keep the launch
; length by sharing the shorter map transfer on the following frame.
LoadObjectPalette:
    ld a,$80
    ldh [rOBPI],a
    ld hl,ObjColors
    REPT 64
        ld a,[hl+]
        ldh [rOBPD],a
    ENDR
    ret
ELSE
    LOAD_TILES Background
    ld a,1
    ldh [rVBK],a
    LOAD_TILES Objects
    xor a
    ldh [rVBK],a
    ld a,$80
    ldh [rOBPI],a
    ld hl,ObjColors
    ld b,64
.obj:
    ld a,[hli]
    ldh [rOBPD],a
    dec b
    jr nz,.obj
    ld hl,ResultMap
    ld de,$9c00
    jp CopyPage
ENDC

IF DEF(COLLECTION)
NextRoomInks:
    ld hl,wPalette+4*8
    ld a,$80+4*8
    ldh [rBGPI],a
    REPT 3*8
        ld a,[hli]
        ldh [rBGPD],a
    ENDR
    ret

LastRamp:
    ld a,$80+7*8
    ldh [rBGPI],a
    REPT 8
        ld a,[hli]
        ldh [rBGPD],a
    ENDR
    ret
ENDC

Tint:
    ld hl,wPalette
    ld a,$80
    ldh [rBGPI],a
    REPT 64
        ld a,[hli]
        ldh [rBGPD],a
    ENDR
    ret

MACRO ROW
    ld de,\1
    REPT \2
        ld a,[hli]
        ld [de],a
        inc de
    ENDR
ENDM

Present:
    call hTransfer
IF !DEF(COLLECTION)
    ld a,[wMode]
    cp RESULTS
    jp z,.card
ENDC
    call PaintStorm
    ld hl,wHUD
    ROW $9800,20
    ROW $9800+17*32,20
    ld a,1
    ldh [rVBK],a
    ROW $9800+17*32,20
    xor a
    ldh [rVBK],a
    ld a,$93
    ldh [rLCDC],a
    ret
IF !DEF(COLLECTION)
.card:
    ld hl,wHeader
    ROW $9c00+4*32,20
    ROW $9c00+7*32+15,3
    ROW $9c00+8*32+2,16
    ROW $9c00+9*32+17,1
    ROW $9c00+11*32+11,SCORE_WIDTH
    ROW $9c00+12*32+11,SCORE_WIDTH
    ROW $9c00+16*32,20
    ASSERT wRoomName == wActionText + 20
    ROW $9c00+14*32,20
    ld a,$9b
    ldh [rLCDC],a
    ret

ENDC

FormatCard:
IF DEF(COLLECTION)
    ld a,[wLongest]
    ld b,a
    ld a,[wPounces]
    ld d,a
    ld hl,wScore
    jp MagicClear
ELSE
    ld hl,Header
    ld a,[wStage]
    cp ROOM_COUNT-1
    jr nz,.header
    ld hl,FinalHeader
.header:
    ld de,wHeader
    ld b,20
    call Copy
    ld hl,Advance
    ld a,[wStage]
    cp ROOM_COUNT-1
    jr z,.again
    inc a
    call Decimal
    ld de,wHeader+8
    call Digits
    jr .message
.again:
    ld hl,Replay
.message:
    ld de,wActionText
    ld b,20
    call Copy
    ; One short lesson on each early card. The arena title is unused
    ; here and ResetStage restores it for every new attempt.
    ld a,[wStage]
    ld hl,HopTip
    and a
    jr z,.tip
    ld hl,BounceTip
    dec a
    jr z,.tip
    ld hl,DropTip
    dec a
    jr z,.tip
    ld hl,NoTip
.tip:
    ld de,wRoomName
    ld b,20
    call Copy
    ld a,[wSeconds]
    call Decimal
    ld de,wTimeText
    call Digits
    ld a,'0'
    ld [de],a
    ld a,[wPounces]
    cp 1
    ld hl,SweepRow
    jr z,.sweep
    ld hl,EmptyRow
.sweep:
    ld de,wSweepText
    ld b,16
    call Copy
    ; Room cards describe this clear. ALL CLEAR celebrates the best
    ; chain of the whole run, even after a cautious finish or a retry.
    ld a,[wLongest]
    ld hl,wRunChain
    cp [hl]
    jr c,.peak
    ld [hl],a
.peak:
    ld a,[wStage]
    cp ROOM_COUNT-1
    ld a,[hl]
    jr z,.show
    ld a,[wLongest]
.show:
    add '0'
    ld [wTopText],a
    ld de,wScoreText
    ld hl,wScore+SCORE_BYTES-1
    call Number
    ld de,wBestText
    ld hl,wBest+SCORE_BYTES-1
Number:
    REPT SCORE_BYTES
        ld a,[hld]
        call Digits
    ENDR
    ld a,'0'
    ld [de],a
    ret
ENDC

Digits:
    ld b,a
    swap a
    and 15
    add '0'
    ld [de],a
    inc de
    ld a,b
    and 15
    add '0'
    ld [de],a
    inc de
    ret

HUD:
    ld hl,Bar
    ld de,wHUD
    ld b,20
    call Copy
    ld hl,wHUD
    ld a,[wHp]
    and a
    jr z,.score
    ld b,a
.heart:
    ld [hl],1
    inc hl
    dec b
    jr nz,.heart
.score:
    HUD_SCORE wScore,wHUD+13,'0',' '
    ; The gold field normally identifies the room. Only a live chain
    ; can borrow it, keeping the timer, hearts and score stationary.
    ld a,[wComboTime]
    and a
    jr z,.room
    dec a
    swap a
    and 7
    add 8
    ld [wHUD+6],a
    ld a,4
    ld [wHUD+4],a
    ld a,[wCombo]
    add '0'
    ld [wHUD+5],a
    jr .time
.room:
    ld a,[wStage]
    inc a
    cp 10
    jr nc,.tens
    add '0'
    ld [wHUD+6],a
    ld a,'S'
    ld [wHUD+5],a
    jr .time
.tens:
    call Decimal
    ld de,wHUD+5
    call Digits
    ld a,'S'
    ld [wHUD+4],a
.time:
    ld a,[wSeconds]
    call Decimal
    ld de,wHUD+9
    call Digits
    ld a,[wMode]
    cp READY
    jr nz,.active
    ld a,[wStage]
    and a
    jp z,.learn
    ld hl,wRoomName
    ld de,wHUD+20
    ld b,20
    call Copy
    ld hl,TitleTint
    ld b,20
    jp Copy
.active:
    ld hl,Retry
    cp DEAD
    jp z,.prompt
    ld hl,Pause
    cp PAUSED
    jp z,.prompt
    ld hl,Cleared
    cp CELEBRATE
    jr nz,.inPlay
    ld a,[wPounces]
    cp 1
    jp nz,.prompt
    ld hl,Sweep
    jp .prompt
.inPlay:
    ; The burst itself carries the feedback. Avoid flashing a sentence
    ; for the few frames between two members of the same group.
    ld a,[wFuses]
    and a
    jp nz,.remaining
    ; E records an aligned drop. Check every other trap before using
    ; it so a faster warning cannot flicker as Donut crosses a shelf.
    ld hl,wActors
    ld d,0
    ld e,0
.seek:
    ld a,[hl]
    cp TRAPPED
    jr nz,.next
    inc d
    FIELD 10
    ld a,[hl]
    cp SEAL_WARNING
    jr nc,.safe
    ld hl,Escape
    jp .prompt
.safe:
    FIELD 0
    ld a,[wGround]
    and a
    jr z,.next
    inc l
    ld a,[wX]
    sub [hl]
    call Abs
    cp 10 ; allow the last pixel of braking before a straight drop
    jr nc,.skip
    inc l
    ld a,[wY]
    ld b,a
    ld a,[hl]
    sub b
    sub 14
    cp 19
    jr nc,.skip
    inc e
.skip:
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.seek
    ; One brief explanation on the first mark. The gold line itself
    ; remains the warning through the rest of the stage.
    ld a,[wFirstStorm]
    and a
    jr z,.normal
    ld a,[wStormPhase]
    and a
    ld hl,Dodge
    jp nz,.prompt
.normal:
    ld a,d
    and a
    jr z,.idle
    ld a,e
    and a
    ld hl,DropOn
    jp nz,.prompt
    ; A blue link count is a single landing. It is independent of the
    ; gold scoring chain, which can span several landings.
    ld a,[wLure]
    cp 1
    jr nz,.links
    ld a,[wPounces]
    and a
    jr nz,.links
    ld a,[wLinked]
    and a
    ld hl,Lure
    jp z,.prompt
    ; In Feed Run the missing knight is the important exception.
    ; Keep the target visible while the front three are linked.
    ld hl,LureGroup
    call .prompt
    ld a,[wLinked]
    add '0'
    ld [wHUD+32],a
    ret
.links:
    ld a,[wLinked]
    and a
    jr nz,.group
    ld a,[wStage]
    cp 3
    ld hl,LandOn
    jr c,.prompt
    ld hl,Sealed
    jr .count
.group:
    ; A player who immediately holds Trap may skip the single-orb
    ; prompt. Keep Jump in sight up to the first pounce in rooms 1–3.
    ld a,[wStage]
    cp 3
    jr nc,.later
    ld a,[wPounces]
    and a
    jr nz,.later
    ld hl,FirstPair
    call .prompt
    ld a,[wLinked]
    add '0'
    ld [wHUD+38],a
    ret
.later:
    ld hl,PairReady
    call .count
.size:
    ld a,[wLinked]
    add '0'
    ld [wHUD+31],a
    ret
.idle:
    ld a,[wClimbTime]
    and a
    ld hl,Climb
    jr nz,.prompt
    ld a,[wStage]
    cp 3
    jr nc,.remaining
    ld a,[wPounces]
    and a
    jr nz,.remaining
.learn:
    ld hl,Learn
    jr .prompt
.remaining:
    ld hl,ToGo
.count:
    call .prompt
    ld a,[wLeft]
    add '0'
    ld [wHUD+21],a
    ret
.prompt:
    ld de,wHUD+20
    ld b,40
    jp Copy

Bar: db 2,2,2,"     ",3,"40         "
    ASSERT @ - Bar == 20
SweepRow: db "ONE POUNCE  +500"
EmptyRow: ds 16,' '
TitleTint: ds 20,3
MACRO PROMPT
\1: db \2
    ASSERT @ - \1 == 20, "HUD width"
ENDM
    PROMPT Header,      "* STAGE 01 CLEAR   *"
    PROMPT FinalHeader, " *   ALL CLEAR!   * "
IF !DEF(COLLECTION)
    PROMPT Advance,     "    a NEXT STAGE    "
    PROMPT Replay,      "    a PLAY AGAIN    "
ENDC
    PROMPT HopTip,      "  TAP a TO HOP LOW  "
    PROMPT BounceTip,   " HOLD a ON A POUNCE "
    PROMPT DropTip,     "  TAP DOWN TO DROP  "
    PROMPT NoTip,       "                    "
; Each hint carries its own color spans (length, palette). Keycaps
; stay gold while ice stays cyan, wherever they occur on the row.
MACRO HINT
    PROMPT \1,\2
.tints\@:
    SHIFT 2
    REPT _NARG / 2
        ds \1,\2
        SHIFT 2
    ENDR
    ds 20 - (@ - .tints\@),0
ENDM
    HINT Dodge,       " MOVE OFF THE LINE! ", 1,0, 4,1, 9,0, 5,2
    HINT Learn,       "  a JUMP    b TRAP  ", 2,0, 1,1, 9,0, 1,1
    HINT Climb,       "  HOLD a TO CLIMB   ", 7,0, 1,1
    HINT ToGo,        " 0 LEFT             "
    HINT Sealed,      " 0 LEFT   LAND ON o ", 10,0, 9,3
    HINT FirstPair,   " a JUMP ON TOP  * 0 ", 1,0, 1,1, 9,0, 3,3, 2,0, 1,1, 1,0, 1,3
    HINT PairReady,   " 0 LEFT  * 0 LINKED ", 9,0, 1,1, 1,0, 8,3
    HINT LandOn,      " LAND ON TOP TO POP ", 9,0, 3,3, 4,0, 3,3
    HINT DropOn,      " TAP DOWN TO DROP!  ", 5,0, 4,1
IF DEF(COLLECTION)
    HINT Retry,       "   a RETRY   b MAP  ", 3,0, 1,1, 9,0, 1,1
ELSE
    HINT Retry,       "    a RETRY NOW     ", 4,0, 1,1, 10,2
ENDC
    HINT Pause,       "   START RESUMES    ", 3,0, 5,1
    HINT Cleared,     "   * ALL CLEAR *    ", 20,1
    HINT Sweep,       "    ONE POUNCE!     ", 20,1
    HINT Lure,        "  LURE THE KNIGHT   ", 11,0, 6,2
    HINT LureGroup,   "LURE KNIGHT 0 LINKED", 5,0, 6,2, 1,0, 8,3
    HINT Escape,      "  ORBS BREAK SOON!  ", 2,0, 4,3, 1,0, 11,2

Draw:
    xor a
    ld [wCursor],a
    ld hl,wRows
    ld b,21
.rows:
    REPT 8
        ld [hl+],a
    ENDR
    dec b
    jr nz,.rows
    ld hl,wOAM
    REPT 40
        ld [hli],a
        inc l
        inc l
        inc l
    ENDR
    ld a,[wMode]
    cp RESULTS
IF DEF(COLLECTION)
    ret z
    cp DEAD
    jr z,.break
    cp PAUSED
    jr nz,.hud
.break:
    ld a,[wHp]
    ld hl,wScore
    jp MagicBreak
.hud:
ELSE
    jr z,.card
ENDC
    call HUD
    call DrawCat
    ; Reserve the next OAM entry for the bright core. Fill it after
    ; counting actors, so a shot crossing ice stays in front of it.
    ld a,[wBoltTime]
    and a
    jr z,.cast
    ld a,5*4
    ld [wCursor],a
.cast:
    call DrawActors
    ld a,[wBoltTime]
    and a
    call nz,DrawBolt
    call DrawDust
    call ChainLights
    jp Ovation
.card:
    ld b,72
    ld c,26
    ld d,CatFront
    ld e,1
    call Portrait
    ld b,94
    ld c,33
    ld d,Mongo
    ld e,3 | FLIP_X
    ld a,[wFrame]
    bit 4,a
    jp z,Place
    inc d
    dec c
    jp Place

; OAM coordinates are already offset by the width and height of a
; 16-pixel figure. Thus (B,C) = (center X, feet Y) for a four-tile pose.
DrawCat:
    ld a,[wX]
    ld b,a
    ld a,[wY]
    ld c,a
    ld a,[wLeftward]
    ld e,1
    and a
    jr z,.pose
    ld e,FLIP_X | 1
.pose:
    ld a,[wGuard]
    and a
    jr z,.normal
    ld a,[wStun]
    and a
    jr nz,.hurt
    ld a,[wGuard]
    bit 2,a
    jr z,.normal
    ld a,e
    add 6
    ld e,a
    jr .normal
.hurt:
    ld a,e
    add 3
    ld e,a
    ld d,CatKick
    jp Portrait
.normal:
    ld a,[wGround]
    and a
    jr z,.air
    ld d,CatLand
    ld a,[wSoftLanding]
    and a
    jp nz,Portrait
    ld a,[wMode]
    cp CELEBRATE
    jr nz,.playing
    ld a,[wCombo]
    cp 4
    jr c,.playing
    ld a,[wCountdown]
    cp 22
    jr nc,.playing
    ld e,1
    ld d,CatBow
    cp 16
    jp nc,Portrait
    ld d,CatSalute
    jp Portrait
.playing:
    ld d,CatCast
    ld a,[wCastWait]
    cp 12
    jp nc,Portrait
    ld d,CatStep
    ld a,[wVX]
    and a
    jp z,Portrait
    ld a,[wSteps]
    and 6
    rrca
    ld l,a
    ld h,0
    push de
    ld de,.gait
    add hl,de
    ld a,[hl]
    pop de
    ld d,a
    jp Portrait
.gait:
    db CatStep, CatStride, CatStep+4, CatStride+4
.air:
    ld a,[wVY]
    add 12
    ld d,CatFloat
    cp 25
    jr c,Portrait
    bit 7,a
    ld d,CatFall
    jr z,Portrait
    ld d,CatRise
    jr Portrait

DrawDust:
    ld a,[wGround]
    and a
    ret z
    ld a,[wSoftLanding]
    and a
    ret z
    ld d,a
    ld a,Dust+3
    sub d
    ld d,a
    ld e,7
    ld a,[wSoftLanding]
    ld b,a
    ld a,[wX]
    add b
    sub 10
    ld b,a
    ld a,[wY]
    add 8
    ld c,a
    ld a,8
    call HasSpace
    ret c
    call Place
    ld a,[wSoftLanding]
    ld b,a
    ld a,[wX]
    sub b
    add 18
    ld b,a
    ld e,7|FLIP_X
    jp Place
Portrait:
    call Pair
    ld a,e
    and 7
    cp 1
    jr nz,.coat
    dec e
.coat:
    ld a,c
    add 8
    ld c,a
    jr Pair

Quad:
    call Pair
    ld a,c
    add 8
    ld c,a
Pair:
    bit 5,e
    jr nz,.mirror
    call Place
    inc d
    ld a,b
    add 8
    ld b,a
    call Place
    inc d
    jr .restore
.mirror:
    inc d
    call Place
    dec d
    ld a,b
    add 8
    ld b,a
    call Place
    inc d
    inc d
.restore:
    ld a,b
    sub 8
    ld b,a
    ret

; B and C are hardware X and Y. D tile, E palette and flip.
Place:
    ld h,HIGH(wOAM)
    ld a,[wCursor]
    ld l,a
    ld a,c
    ld [hli],a
    ld a,b
    ld [hli],a
    ld a,d
    ld [hli],a
    ld a,e
    or OBJ_BANK
    ld [hli],a
    ld a,l
    ld [wCursor],a
    ld h,HIGH(wRows)
    ld l,c
    REPT 8
        inc [hl]
        inc l
    ENDR
    ret

; Carry if any covered line already has more than A objects. Four
; 16-pixel seals and Donut can fill all ten slots on their shared rows.
HasSpace:
    ld h,HIGH(wRows)
    ld l,c
    REPT 8
        cp [hl]
        ret c
        inc l
    ENDR
    ret

DrawActors:
    ld hl,wActors
.next:
    ld a,[hl]
    and a
    jr z,.skip
    push hl
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    cp ACTIVE
    jr z,.active
    cp BURSTING
    jr z,.burst
    cp FUSE
    jr z,.lit
    call DrawTrap
    jr .drawn
.active:
    call DrawLive
    jr .drawn
.burst:
    call DrawBurst
    jr .drawn
.lit:
    FIELD 10
    ld a,[hl]
    cp 4
    ld d,Seal+12
    jr nc,.firing
    ld d,Seal+8
.firing:
    ld e,7
    call SealFace
.drawn:
    pop hl
.skip:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.next
    ret

DrawLive:
    FIELD 6
    ld a,[hli]
    and a
    jr nz,.special
    ; Four scavenger frames. The sack swings every eight steps.
    ld a,[hl]
    rrca
    and 12
    add Goblin
    ld d,a
    ld e,2
    jp .facing
.special:
    cp HOPPER
    jr z,.vespa
    cp DROPPER
    jr z,.ghoul
    cp SENTRY
    jr nz,.knight
    ; Head-on guard at the gate. Turn sideways to telegraph the
    ; direction of the rush through the entire warning interval.
    ld a,[hl]
    and 127
    cp 80
    jr nc,.knight
    FIELD 1
    ld d,[hl]
    FIELD 4
    ld a,d
    cp [hl]
    ld d,Knight+24
    ld e,4
    jp z,.coords
    FIELD 7
.knight:
    ld d,Knight
    ld e,4
    ld a,[hl]
    and 127
    cp 80
    jr c,.phase
    cp 102
    ld d,Knight+16
    jr nc,.quick
    ld d,Knight+8
    ld e,7
    jr .quick
.vespa:
    ld e,6
    ld a,[hl]
    bit 5,a
    jr nz,.wings
    ld d,VespaRest
    ld a,b
    add 4
    ld b,a
    bit 3,[hl]
    push af
    call Place
    inc d
    pop af
    jp z,.feet
    inc d
    jp .feet
.wings:
    ld a,[hl]
    rrca
    and 12
    add Vespa
    ld d,a
    jr .coords
.ghoul:
    FIELD 14
    ld e,[hl]
    FIELD 7
    ld a,e
    ld e,3
    ld d,Janitor
    cp 1
    jr z,.crouch
    cp 2
    jr nz,.land
    ld d,Janitor+16
    jr .coords
.land:
    cp 3
    jr nz,.phase
    ld a,[hl]
    cp 28
    jr nc,.crouch
    ld d,Janitor+20
    jr .facing
.crouch:
    ld d,Janitor+8
    ld e,7
.quick:
    bit 2,[hl]
    jr .animate
.phase:
    bit 3,[hl]
.animate:
    jr z,.facing
    REPT 4
        inc d
    ENDR
.facing:
    FIELD 5
    bit 0,[hl]
    jr z,.coords
    set 5,e
.coords:
    ld a,[wBoltTime]
    and a
    jp z,Quad
    ld a,l
    and $f0
    inc a
    ld hl,wNarrow
    cp [hl]
    jp nz,Quad
    ld a,[wBoltY]
    sub c
    add 19
    cp 23
    jp nc,Quad
    ; The first live actor on a packed tier folds in its arms or
    ; wings during a crossing spell. The contact center stays put.
    ld a,d
    sub Goblin
    rrca
    rrca
    add LOW(NarrowPose)
    ld l,a
    adc HIGH(NarrowPose)
    sub l
    ld h,a
    ld d,[hl]
    ld a,b
    add 4
    ld b,a
    call Place
    inc d
    jr .feet
.feet:
    ld a,c
    add 8
    ld c,a
    jp Place

NarrowPose:
    db GoblinIn,GoblinIn+2,GoblinIn,GoblinIn+2
    db KnightIn,KnightIn,KnightIn+2,KnightIn+2,KnightIn+4,KnightIn+4,KnightIn
    db VespaIn,VespaIn,VespaIn,VespaIn
    db JanitorIn,JanitorIn,JanitorIn+2,JanitorIn+2,JanitorIn,JanitorIn+2
    ASSERT @ - NarrowPose == (GoblinIn - Goblin) / 4

DrawTrap:
    FIELD 10
    ld d,Seal
    ld e,5
    ld a,[hl]
    cp SEAL_WARNING
    jr nc,.shine
    bit 2,a
    jr z,.shine
    ld e,6
.shine:
    bit 3,a
    jr z,.linked
    ld d,Seal+4
.linked:
    FIELD 12
    ld a,[wStarGroup]
    cp [hl]
    jr nz,SealFace
    ld a,d
    add 8
    ld d,a
SealFace:
    FIELD 6
    ld a,[hl]
    cp SENTRY
    jr c,.index
    ld a,1
    jr z,.index
    ld a,3
.index:
    swap a
    add d
    ld d,a
    jp Quad

DrawBurst:
    FIELD 10
    ld a,[hli]
    ld d,Burst
    ld e,7
    cp 27
    jr c,.open
    ld a,[wFreeze]
    cp 2
    jp nc,Quad
    ld a,26
.open:
    ld d,Burst+4
    cp 25
    jp nc,Quad
    ld d,Burst+8
    cp 22
    jp nc,Quad
    ld d,Burst+12
    cp 20
    jp nc,Quad
    ; Each record gives the maximum lift of a label. A high Vespa or
    ; busy shelf can thereby never push a number over a heart or foe.
    push hl
    push af
    FIELD 15
    ld a,[hl]
    and 15
    ld d,a
    pop af
    pop hl
    add d
    cp 14
    jr nc,.lift
    ld a,14
.lift:
    sub d
    add c
    sub 14
    ld c,a
    ld a,[hl]
    add Numeral
    push af
    ld d,Times
    cp Numeral+4
    jr c,.plain
    ld d,Royal
.plain:
    call Place
    ld a,b
    add 8
    ld b,a
    pop af
    ld d,a
    jp Place

DrawBolt:
    ld a,[wBoltTime]
    and a
    ret z
    ld d,Bolt
    bit 1,a
    jr z,.coords
    inc d
.coords:
    ld a,[wBoltX]
    add 4
    ld b,a
    ld a,[wBoltY]
    add 12
    ld c,a
    ld e,6
    ld a,[wBoltDir]
    and a
    jr z,.face
    set 5,e
.face:
    ld a,9
    call HasSpace
    jr nc,.visible
    ld a,1
    ld [wMissedShot],a
    ret
.visible:
    ld a,[wCursor]
    push af
    ld a,4*4
    ld [wCursor],a
    call Place
    pop af
    ld [wCursor],a
    ld a,9
    call HasSpace
    ret c
    ld a,[wBoltDir]
    and a
    ld a,b
    jr z,.right
    add 7
    jr .tail
.right:
    sub 7
.tail:
    ld b,a
    ld d,Spark
    ld a,[wBoltTime]
    bit 1,a
    jp z,Place
    inc d
    jp Place

; Only the newest big burst can shed extra light. Test both flecks
; after the live shot and its tail, accounting for every covered row.
; 4 hero + 28 actors + 2 shot + 2 landing + 2 lights <= 40.
ChainLights:
    ld a,[wCombo]
    cp 4
    ret c
    ld d,a
    ld hl,wActors
.find:
    ld a,[hl]
    cp BURSTING
    jr nz,.next
    FIELD 11
    ld a,[hld]
    cp d
    jr z,.found
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.find
    ret
.found:
    ld a,[hl]
    cp 26
    ret nc
    cp 12
    ret c
    sub 12
    srl a
    ld d,a
    FIELD 2
    ld a,[hld]
    add d
    sub 5
    cp 24                     ; clear the HUD on high bat bursts
    ret c
    ld c,a
    ld a,[hl]
    ld b,a
    ld a,8
    call HasSpace
    ret c
    ld a,17
    sub d
    ld h,a
    ld a,b
    ld d,Glory
    bit 2,h
    jr z,.small
    inc d
.small:
    ld e,7
    sub h
    jr c,.other
    push bc
    push hl
    add 4
    ld b,a
    call Place
    pop hl
    pop bc
.other:
    ld a,b
    add h
    cp 160
    ret nc
    add 4
    ld b,a
    jp Place

; On a large clear, let two lights lift from the paws after the last
; number has appeared. Use the existing pause before the room card.
Ovation:
    ld a,[wMode]
    cp CELEBRATE
    ret nz
    ld a,[wCombo]
    cp 4
    ret c
    ld a,[wGround]
    and a
    ret z
    ld a,[wCountdown]
    dec a
    cp 15
    ret nc
    ld d,a
    ld a,[wY]
    add d
    sub 5
    cp 24
    ret c
    ld c,a
    ld a,8
    call HasSpace
    ret c
    ld a,d
    srl a
    ld h,a
    ld a,18
    sub h
    ld h,a
    ld a,d
    ld d,Glory
    sub 4
    cp 7
    jr nc,.small
    inc d
.small:
    ld e,7
    ld a,[wX]
    sub h
    jr c,.right
    add 4
    ld b,a
    push hl
    call Place
    pop hl
.right:
    ld a,[wX]
    add h
    cp 160
    ret nc
    add 4
    ld b,a
    jp Place
