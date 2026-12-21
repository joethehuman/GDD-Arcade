; Short lanes have 32 tile IDs per phase. A 256px group at $7000+
; has two copies of each phase and 64 IDs, so a 32-byte fetch is safe
; even one pixel before the seam. Alternate rows use the same packing.
MACRO DRAW_LANE
    ld a, [wAlternate]
    cp \1
    ld a, $7c
    jr z, .picture\@
    ld a, [wLanes + \1 * LANE_SIZE + PICTURE]
    and a
    jr z, .skip\@
.picture\@:
    ld h, a
    cp $70
    ld a, [wLanes + \1 * LANE_SIZE + PHASE]
    jr c, .short\@
    rrca
    rrca
    rrca
    ld l, a
    and $e0
    add l
    jr nc, .ready\@
    inc h
    jr .ready\@
.short\@:
    rrca
    rrca
    rrca
.ready\@:
    ld l, a
    ld de, wMap + FIELD_MAP + \1 * 64
    call Strip
.skip\@:
ENDM

Render:
    ld a, [wMode]
    cp PAUSE
    jp z, PauseCard
    cp CLEAR
    jp z, .actors
IF DEF(COLLECTION)
    ; Only the last crash can lead to the loss card. The earlier
    ; two return directly to the starting dock after the impact.
    cp BANKED
    jr nz, .impact
    ; Only the final landing freezes before moving the lanes (PlayFrame).
    ld a, [wCount]
    cp 3
    jp z, .actors
    jr .board
.impact:
    cp DEAD
    jr nz, .board
    ld a, [wLanding]
    and a
    jr nz, .board
    ldh a, [hCardKind]
    cp CARD_LOSS
    ret z
    jp LossCard
.board:
ENDC
    FOR i, 1, 7
        DRAW_LANE i
    ENDR
    call FloodDeck
.actors:
    call EdgeWarning
    call Actors
    ld a, [wDiveRow]
    and a
    jr z, .signals
    call DiveSprites
    jp HUD
.signals:
    call Signals
    jp HUD

; Alert on the outgoing edge only, about half a second before a ride
; runs out. A score spark must never obscure a decision about the next hop.
EdgeWarning:
    ld a, [wMode]
    and a
    jr nz, .off
    ld a, [wHop]
    and a
    jr z, .riding
    ld a, [wDir]
    cp UP
    jr nc, .off
.riding:
    ld a, [wRow]
    call Lane
    ld a, [hl]
    cp BOAT
    jr nz, .off
    inc l
    inc l
    inc l
    bit 7, [hl]
    ld a, [wX]
    jr nz, .left
    cp 136
    jr c, .off
    ld a, 1
    jr .on
.left:
    cp 25
    jr nc, .off
    ld a, 2
.on:
    ld hl, wEdge
    cp [hl]
    ret z
    ld [hl], a
    jp EdgeSound
.off:
    xor a
    ld [wEdge], a
    ret

Strip:
    ; Advance DE by a complete tile row. Copying twelve off-screen cells
    ; via the fixed unrolled path is faster than looping over twenty.
    push hl
    call .line
    pop hl
    ld a, h
    cp $70
    jr c, .half
    inc h
.half:
    inc h
.line:
    ld bc, 1 << 8
    ld a, [wStageBank]
    jp ArcadeCopy

LightGate:
    ld a, [wAim]
    srl a
    srl a
    srl a
    dec a
    ld c, a
    ld b, 0
    ld hl, wMap + FIELD_MAP
    add hl, bc
    ld a, TTaken
    ld [hl+], a
    inc a
    ld [hl], a
    ld de, 31
    add hl, de
    inc a
    ld [hl+], a
    inc a
    ld [hl], a
    ld hl, wAttrs + FIELD_MAP
    add hl, bc
    ld a, 2
    ld [hl+], a
    ld [hl], a
    add hl, de
    ld [hl+], a
    ld [hl], a
    ret

HUD:
IF DEF(COLLECTION)
    ld a,[wMode]
    cp CLEAR
    ret z
ENDC
    ; Keys stay gold, verbs cream. Only the timer turns red at three.
    ld a,6
    ld hl,wAttrs+FOOTER
    REPT 15
        ld [hl+],a
    ENDR
    ld a,[wSeconds]
    cp 4
    ld a,5
    jr nc,.clock
    ld a,[wMode]
    cp BANKED
    ld a,5
    jr z,.clock
    ld a,7
.clock:
    REPT 5
        ld [hl+],a
    ENDR
    ld hl,wMap
    ld a,[wHearts]
    ld b,a
    FOR i,0,3
        ld a,b
        cp i+1
        ld a,THeart
        jr nc,.slot{d:i}
        ld a,TEmptyHeart
.slot{d:i}:
        ld [hl+],a
    ENDR
    ld a, [wCount]
    add TDigit
    ld [wMap + 8], a
    ld hl, wScore
    ld de, wMap + 13
    ld a, [wPending]
    call Seven
    ld hl, wMap + 13
    ld bc, TDigit * 256
    call TrimScore
    ; Only a final impact or a completed rescue replaces the controls.
    xor a
    ld hl, wMap + FOOTER
    REPT 20
        ld [hl+], a
    ENDR
    ld de, wMap + FOOTER
    ld a, [wMode]
    cp DEAD
    jp z, .miss
    cp BANKED
    jp z, .bank
IF !DEF(COLLECTION)
    cp CLEAR
    jp z, .result
    ld hl, MsgPause
    cp PAUSE
    jp z, Text
ENDC
.timer:
    ld de, wMap + FOOTER + 16
    ld a, CHARVAL("~")
    ld [de], a
    inc de
    ld a, [wSeconds]
    call Two
    ld a, CHARVAL("S")
    ld [de], a
    ld a, [wSeconds]
    cp 4
    jr nc, .promptRow
    ld a, CHARVAL("!")
    ld [wMap + FOOTER + 15], a
.promptRow:
    ld de,wMap+FOOTER
    ld hl,MsgKeys
    jp Text
.miss:
    ; Nonfatal hits recover automatically. Keep the controls on screen.
    ld a,[wHearts]
    and a
    jr nz,.timer
    ld a, [wMiss]
    ld hl, MsgTime
    cp MISS_TIME
    jp z, AlertText
    ld hl, MsgCart
    cp MISS_CART
    jp z, AlertText
    ld hl, MsgPool
    cp MISS_POOL
    jp z, AlertText
    ld hl, MsgDive
    cp MISS_DIVE
    jp z, AlertText
    ld hl, MsgEdge
    jp AlertText
.bank:
IF DEF(COLLECTION)
    ld a, [wCount]
    cp 3
    jr nz, .safe
    ld a, [sRiver+P_ERROR]
    and a
    ld hl, MsgFailed
    jp nz, AlertText
.safe:
ENDC
    ld a, [wCount]
    ld hl, MsgCarl
    dec a
    jr z, .named
    ld hl, MsgMongo
    dec a
    jr z, .named
    ld hl, MsgDonut
.named:
    call Text
    ld a, [wLast]
    jp Three
IF !DEF(COLLECTION)
.result:
    ld a, [wStage]
    cp BOARD_COUNT
    ld hl, MsgClear
    jp nz, Text
    call StageTitle
    inc hl
    jp Text
ENDC
Seven:
    call RunningScore
    call DigitPair
    ld a, b
    call DigitPair
    ld a, c
    call DigitPair
    jr DigitZero
DigitPair:
    ld h, a
    swap a
    and 15
    add TDigit
    ld [de], a
    inc de
    ld a, h
    and 15
    add TDigit
    ld [de], a
    inc de
    ret
Three:
    call Two
DigitZero:
    ld a, TDigit
    ld [de], a
    inc de
    ret
Two:
    ld b, TDigit
.loop:
    cp 10
    jr c, .small
    sub 10
    inc b
    jr .loop
.small:
    add TDigit
    ld c, a
    ld a, b
    ld [de], a
    inc de
    ld a, c
    ld [de], a
    inc de
    ret

AlertText:
    push hl
    ld hl,wAttrs+FOOTER
    ld a,7
    REPT 15
        ld [hl+],a
    ENDR
    pop hl
Text:
    ld a, [hl+]
    cp $ff
    ret z
    ld [de], a
    inc de
    jr Text

IF !DEF(COLLECTION)
MsgTime:   db "TIME UP! a RETRY", $ff
ENDC
MsgKeys:   db " a UP   b DOWN", $ff
IF DEF(COLLECTION)
MsgTime:   db "TIME UP", $ff
MsgCart:   db "CRASH! ", $ff
MsgPool:   db "SPLASH ", $ff
MsgDive:   db "SUNK!  ", $ff
MsgEdge:   db "SWEPT! ", $ff
ELSE
MsgCart:   db "CRASH! a RETRY", $ff
MsgPool:   db "SPLASH a RETRY", $ff
ENDC
IF !DEF(COLLECTION)
MsgDive:   db "SUNK! a RETRY", $ff
MsgEdge:   db "SWEPT! a RETRY", $ff
ENDC
MsgCarl:   db "CARL SAFE       +", $ff
MsgMongo:  db "MONGO SAFE      +", $ff
MsgDonut:  db "DONUT SAFE      +", $ff
IF DEF(COLLECTION)
MsgFailed: db "SAVE FAILED!", $ff
ENDC
IF !DEF(COLLECTION)
MsgPause:  db "PAUSED", $ff
MsgClear:  db "ALL GATES LIT", $ff
ENDC

StageTitle:
    ld a, [wStage]
    dec a
    add a
    ld c, a
    ld b, 0
    ld hl, StageNames
    add hl, bc
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    ret

Results:
IF DEF(COLLECTION)
    ld a,[wFalls]
    ld hl,wScore
    jp PuddleClear
ELSE
    ; Hide every board-specific tile before the next tile bank is loaded.
    ; The HUD and three claimed gate arches use static art.
    ld hl, wMap + FIELD_MAP
    ld b, 16
    call EraseRows
    ld hl, wAttrs + FIELD_MAP
    ld b, 16
    call EraseRows
    FOR i, 0, 3
        ld a, [wGates + i]
        ld [wAim], a
        call LightGate
    ENDR
    ld hl, wMap + 4 * 32 + 2
    ld de, wMap + 15 * 32 + 2
    REPT 16
        ld a, TCap
        ld [hl+], a
        ld a, TSill
        ld [de], a
        inc de
    ENDR
    ld hl, wAttrs + 6 * 32
    ld de, wAttrs + 13 * 32
    REPT 20
        ld a, 1
        ld [hl+], a
        ld a, 2
        ld [de], a
        inc de
    ENDR
    ld a, [wStage]
    cp BOARD_COUNT
    ld hl, LabelLights
.boardName:
    call nz, StageTitle
    ld de, wMap + 6 * 32 + 2
    call Text
    ld de, wMap + 8 * 32 + 3
    ld hl, LabelScore
    call Text
    ld hl, wScore
    xor a
    call Seven
    ld de, wMap + 9 * 32 + 3
    ld hl, LabelBest
    call Text
    ld hl, wBest
    xor a
    call Seven
    ld de, wMap + 11 * 32 + 4
    ld a, [wFalls]
    and a
    jr nz, .retries
    ld hl, LabelClean
    call Text
    jr .next
.retries:
    ld hl, LabelFalls
    call Text
    ld a, [wFalls]
    call Two
.next:
    ld a, 1
    ld [wAttrs + 13 * 32 + 4], a
    ld de, wMap + 13 * 32 + 4
    ld a, [wStage]
    ld hl, LabelNext
    cp BOARD_COUNT
    jp nz, Text
    ld hl, LabelAgain
    jp Text

EraseRows:
    xor a
.line:
    REPT 32
        ld [hl+], a
    ENDR
    dec b
    jr nz, .line
    ret

LabelLights: db "  27 GATES LIT!", $ff
LabelScore: db "SCORE   ", $ff
LabelBest:  db "BEST    ", $ff
LabelClean: db "NO MISS +100", $ff
LabelFalls: db "MISSES    ", $ff
LabelNext:  db "a NEXT STAGE", $ff
LabelAgain: db "a PLAY AGAIN", $ff
ENDC

; The signal is off the instant the first cab pixel enters. Use a fixed
; place on that lane so the flash never follows or covers the train.
Signals:
    ld a, [wMode]
    cp CLEAR
    ret z
    ld a, [wStage]
    dec a
    add a
    ld c, a
    ld b, 0
    ld hl, WarningSets
    add hl, bc
    ld a, [hl+]
    ld h, [hl]
    ld l, a
    ld de, wOAM + 40
    ld b, HIGH(wLanes)
.next:
    ld a, [hl+]
    and a
    ret z
    ld c, a
    ld a, [bc]
    sub [hl]
    inc hl
    cp [hl]
    inc hl
    jr nc, .off
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [hl+]
    ld [de], a
    inc e
    ld a, [wFrame]
    and 4
    rrca
    rrca
    add TLamp
    ld [de], a
    inc e
    ld a, 4
    ld [de], a
    inc e
    jr .next
.off:
    inc hl
    inc hl
    jr .next

GateSprites:
    ld hl, wOAM
    xor a
    REPT GEM_SLOT + 1
        ld [hl+], a
    ENDR
    ld hl, wOAM + 20
    FOR n, 0, 3
        ld a, [wBits]
        bit n, a
        jr z, .empty{d:n}
        ld a, [wGates + n]
        add 4
        ld b, a
        ld c, FIELD_Y + 16 + 4
        ld de, (TCarl << 8) | 4
        ld a, [wFirst]
        bit n, a
        jr nz, .pose{d:n}
        ld de, (TMongo << 8) | 2
        ld a, [wCount]
        cp 3
        jr nz, .pose{d:n}
        ld a, [wGate]
        bit n, a
        jr z, .pose{d:n}
        ; Use the existing solid strip behind the two holes in Party.
        ; Its other pixels are completely covered by the higher-priority
        ; gold OBJ. Slot 16 follows all six dive slots and is cleared
        ; with the rest of the gate objects on every frame.
        push hl
        ld hl, wOAM + GEM_SLOT
        ld de, (TShade << 8) | GEM_RAMP
        call Object
        pop hl
        ld de, (TTiara << 8) | 3
.pose{d:n}:
        ld a, [wFrame]
        bit 4, a
        jr z, .level{d:n}
        inc d
.level{d:n}:
        call Object
.empty{d:n}:
    ENDR
    ret

Actors:
    call GateSprites
    ld a, [wMode]
    cp CLEAR
    jp z, Victory
    cp BANKED
    jp z, Sparks
    ld a, [wX]
    ld b, a
    ld a, [wHop]
    ld e, a
    ld d, 0
    ld hl, Lift
    ld a, [wDir]
    cp UP
    jr nc, .vertical
    ld hl, SideLift
.vertical:
    add hl, de
    ld a, [wY]
    add 16
    sub [hl]
    ld c, a
    ld a, [wDir]
    ld e, 1
    ld d, TDonutUp
    cp UP
    jr z, .pose
    ld d, TDonutDown
    cp DOWN
    jr z, .pose
    ld d, TDonutSide
    cp LEFT
    jr nz, .pose
    set 5, e
.pose:
    ; Every facing shares its first two tiles across all three poses.
    ld hl, wOAM
    ld a, [wMiss]
    cp MISS_TIME
    jr z, .body
    cp MISS_POOL
    jr c, .body
    ; A splash used to leave Donut standing over the very edge she
    ; missed. Show the crown in the water and her aim just under the lip.
    ld a, c
    add 8
    ld c, a
    call Pair
    ld a, [wMiss]
    cp MISS_POOL
    jp nz, Sparks
    ld a, [wY]
    add 16
    call AimMark
    jp Sparks
.body:
    call Pair
    ld a, [wHop]
    and a
    jr z, .feet
    inc d
    inc d
    sub 3
    cp 3
    jr c, .feet
    inc d
    inc d
.feet:
    dec e
    ld a, c
    add 8
    ld c, a
    call Pair
    ld a, [wHop]
    and a
    jr nz, .shadow
    call Sight
    jr .effect
.shadow:
    ; Keep the existing two-pixel sight fixed on the destination
    ; through a vertical boarding hop. Other hops keep their shadow.
    ld a, [wDir]
    cp UP
    jr nz, .air
    ld a, [wTarget]
    call Lane
    ld a, [hl]
    cp BOAT
    jr nz, .air
    ld a, [wTarget]
    swap a
    add FIELD_Y + 24
    call AimMark
    jr .effect
.air:
    ld hl, wOAM + 16
    ld a, [wX]
    add 4
    ld b, a
    ld a, [wY]
    add 24
    ld c, a
    ld de, (TShade << 8) | 3
    call Object
.effect:
    ld a, [wEdge]
    and a
    jr z, .normal
    cp 1
    ld b, 8
    jr nz, .left
    ld b, 160
.left:
    ld hl, wOAM + 32
    ld a, [wRow]
    swap a
    add FIELD_Y + 20
    ld c, a
    ld a, [wFrame]
    and 8
    ld de, (TAlert << 8) | 4
    jr z, .drawAlert
    dec e
.drawAlert:
    bit 7, b
    jr nz, .post
    set 5, e
.post:
    jp Object
.normal:
    ld a, [wMode]
    cp DEAD
    jp z, Sparks
    and a
    ret nz
    ld hl, wLanding
    ld a, [hl]
    and a
    jr z, .awards
    dec [hl]
.awards:
    ; Never cover the next hop or the two immersion signals.
    ld a, [wHop]
    ld b, a
    ld a, [wDive]
    or b
    ret nz
    ld a, [wFlash]
    cp 23
    jr c, .feetFall
    ld a, [wFeedback]
    cp EVT_AIM
    jp c, Sparks
.feetFall:
    ld a, [wLanding]
    and a
    ret z
    ld a, [wRow]
    call Lane
    ld a, [hl]
    ld de, (TScuff << 8) | 0
    cp BOAT
    jr nz, .puff
    ld de, (TDrop << 8) | 6
.puff:
    ld a, [wY]
    add 24
    ld c, a
    ld a, [wLanding]
    ld b, a
    ld a, 12
    sub b
    jp Fan

; Hold the aiming point steady beneath the next deck. It follows the
; actor, never the correct landing. Leave the timing to the player.
Sight:
    ld a, [wMode]
    and a
    ret nz
    ld a, [wRow]
    dec a
    call Lane
    ld a, [hl]
    cp BOAT
    ret nz
    ld a, [wY]
    add 8
AimMark:
    ld c, a
    ld a, [wX]
    add 4
    ld b, a
    ld de, (TShadow << 8) | 7
    ld hl, wOAM + 16
    jp Object

Sparks:
    ld de, (TSpark << 8) | 3
    ld a, [wMode]
    cp DEAD
    jr z, .miss
    cp BANKED
    jr z, .gate
    ; Eight ticks of gold lift for a close call, mint for the center.
    ld a, [wFeedback]
    cp EVT_CENTER
    jr nz, .lift
    ld e, 6
.lift:
    ld a, [wFlash]
    sub 23
    ld b, a
    ld a, [wY]
    add 17
    add b
    ld c, a
    ld a, b
    srl a
    ld b, a
    ld a, 13
    sub b
    jr Fan
.gate:
    ; One arch of light inside the 32-tick claim. Keep it below the HUD.
    ld a, [wBankTime]
    dec a
    srl a
    ld b, a
    cp 6
    jr nc, .large
    ld d, TMote
.large:
    ld hl, .arc
    ld c, b
    ld b, 0
    add hl, bc
    ld a, 15
    srl c
    sub c
    ld c, [hl]
    jr Fan
.arc:
    db 32, 31, 29, 28, 27, 26, 25, 25, 24, 24, 25, 26, 27, 28, 29, 31
.miss:
    ld hl, wLanding
    ld a, [hl]
    and a
    jr z, .rest
    dec [hl]
    dec a
    srl a
    ld b, a
    ld a, [wMiss]
    ld de, (TBurst << 8) | 4
    cp MISS_TIME
    jr z, .impact
    cp MISS_CART
    jr z, .impact
    ld de, (TWake << 8) | 5
    ld a, b
    cp 4
    jr nc, .impact
    ld d, TDrop
.impact:
    ld a, [wY]
    add 16
    add b
    ld c, a
    ld a, 15
    sub b
    jr Fan
.rest:
    ld a, [wFrame]
    and 16
    swap a
    ld c, a
    ld a, [wY]
    add 19
    add c
    ld c, a
    ld d, TMote
    ld a, [wMiss]
    cp MISS_CART
    jr z, .place
    ld e, 5
.place:
    ld a, 10

; Two mirrored accents in the existing reward slots. A = radius, C = Y.
Fan:
    ld hl, wOAM + 32
    ld b, a
    ld a, [wX]
    add 4
    sub b
    push bc
    ld b, a
    call Object
    pop bc
    ld a, [wX]
    add 4
    add b
    ld b, a
    set 5, e
    jp Object

; Flank the last board's total with alternating gold stars. Reuse the
; two burst slots so special effects never have to evict another actor.
Victory:
    ld a, [wStage]
    cp BOARD_COUNT
    ret nz
    ld hl, wOAM + 32
    ld de, (TSpark << 8) | 3
    ld a, [wFrame]
    and 16
    rrca
    rrca
    add 62
    ld c, a
    ld b, 28
    call Object
    ld a, 128
    sub c
    ld c, a
    ld b, 148
    jp Object

Lift:
    ; Never cancel the initial downward step with a two-pixel lift.
    db 0, 1, 2, 3, 3, 3, 2, 1, 0
SideLift:
    db 0, 2, 3, 4, 4, 4, 3, 2, 0

Pair:
    bit 5, e
    jr z, .first
    inc d
.first:
    call Object
    ld a, b
    add 8
    ld b, a
    inc d
    bit 5, e
    jr z, .last
    dec d
    dec d
.last:
    call Object
    bit 5, e
    jr z, .restore
    inc d
.restore:
    inc d
    ld a, b
    sub 8
    ld b, a
    ret

Object:
    ld a, c
    ld [hl+], a
    ld a, b
    ld [hl+], a
    ld a, d
    ld [hl+], a
    ld a, e
    ld [hl+], a
    ret
