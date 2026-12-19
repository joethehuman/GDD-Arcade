PlayFrame:
    ld a, [input_pressed]
    bit 7, a
    jr z, .go
    ld a, PAUSE
    ld [wMode], a
    xor a
    ld [wQueue], a
    ld [wHold], a
    ld [wPausePage], a
    ld [wChoice], a
    ret
.go:
    ld hl, wFlash
    ld a, [hl]
    and a
    jr z, .read
    dec [hl]
.read:
    ; Give an eight-tick hop its landing if it left before time ran out.
    ; The separate speed award still counts from the first legal move.
    ld a, [wSeconds]
    and a
    jr nz, .time
    ld a, [wHop]
    and a
    ld b, MISS_TIME
    jp z, Miss
    jr .travel
.time:
    ld hl, wDeadline
    dec [hl]
    jr nz, .buttons
    ld [hl], 60
    ld hl, wSeconds
    dec [hl]
    ld a, [hl]
    and a
    jr z, .buttons
    cp 4
    call c, TickSound
.buttons:
    call ReadHop
    ld a, [wHop]
    and a
    call z, TryHop
.travel:
    ; Departure uses the position just shown. A successful vertical hop
    ; leaves that track immediately, even on its last safe pixel.
IF DEF(COLLECTION)
    ; On the final landing the arch is already locked in. Freeze the
    ; displayed lanes for the victory chime. Render can reuse both map
    ; planes while the cartridge commits the record and awards.
    ld a, [wHop]
    cp 1
    jr nz, .drift
    ld a, [wTarget]
    and a
    jr nz, .drift
    ld a, [wCount]
    cp 2
    jr z, .bonus
.drift:
ENDC
    call MoveLanes
    call MoveDive
.bonus:
    ld a, [wStarted]
    and a
    jr z, .move
    ld hl, wClock
    dec [hl]
    jr nz, .move
    ld [hl], 60
    ld hl, wBonus
    ld a, [hl]
    and a
    jr z, .move
    dec [hl]
.move:
    ld a, [wHop]
    and a
    jp nz, Hop
    call Drift
    jp c, OverEdge
    call Contact
    bit 7, a
    jp nz, Miss
    ret

; A fresh direction wins over repeats. Retain just one requested turn so a
; thumb roll cannot build an unseen sequence. Tap and hold have distinct delays.
HopDirection:
    ; Explicit D-pad turns take priority. Two face buttons cancel.
    ld c, a
    and 15
    ret nz
    ld a, c
    and $30
    cp $30
    jr z, .both
    srl a
    srl a
    ret
.both:
    xor a
    ret

ReadHop:
    ld a, [input_pressed]
    call HopDirection
    jr z, .held
    bit 2, a
    jr nz, .up
    bit 3, a
    jr nz, .down
    bit 0, a
    jr nz, .right
    ld a, LEFT
    jr .new
.up:
    ld a, UP
    jr .new
.down:
    ld a, DOWN
    jr .new
.right:
    ld a, RIGHT
.new:
    ld [wQueue], a
    ld [wHold], a
    ld a, 16
    ld [wRepeat], a
    ret
.held:
    ld a, [wHold]
    and a
    ret z
    ld b, a
    ld a, [input_held]
    call HopDirection
    and b
    jr nz, .wait
    ld [wHold], a
    ret
.wait:
    ld hl, wRepeat
    dec [hl]
    ret nz
    ld [hl], 10
    ld a, b
    ld [wQueue], a
    ret

TryHop:
    ld a, [wQueue]
    and a
    ret z
    ld [wDir], a
    xor a
    ld [wQueue], a
    ld [wClose], a
    ld a, [wRow]
    ld [wTarget], a
    ld a, [wDir]
    cp UP
    jr z, .up
    cp DOWN
    jr z, .down
    cp LEFT
    ld a, [wX]
    jr z, .left
    cp 141
    ret nc
    jr .launch
.left:
    cp 20
    ret c
    jr .launch
.down:
    ld a, [wRow]
    cp 7
    ret z
    inc a
    jr .vertical
.up:
    call Contact
    bit 0, a
    jr z, .safe
    ld a, b
    cp TRACK
    jr nz, .safe
    ld a, 1
    ld [wClose], a
.safe:
    ld a, [wRow]
    dec a
    jr z, .gate
.vertical:
    ld [wTarget], a
    call Lane
    ld a, [hl]
    and a
    ld a, [wX]
    jr nz, .aim
    ; Step off the boat onto the nearest fixed bank cell.
    and $f0
    add 8
.aim:
    ld [wAim], a
.launch:
    ; Capture a stationary takeoff only. A retreat cannot re-award a row.
    ld a,[wRow]
    call Lane
    ld a,[hl]
    and a
    jr nz,.moving
    ld a,[wRow]
    ld [wSafeRow],a
    ld a,[wX]
    ld [wSafeX],a
    ld a,[wPending]
    ld [wSafePoints],a
    ld a,[wCenters]
    ld [wSafeCenters],a
    ld a,[wFarthest]
    ld [wSafeBestRow],a
.moving:
    ld a, 8
    ld [wHop], a
    ld a, 1
    ld [wStarted], a
    jp HopSound
.gate:
    ld hl, wGates
    ld b, 1
    ld c, 3
.search:
    ld a, [wX]
    sub [hl]
    add 8
    cp 17
    jr c, .inside
    inc hl
    sla b
    dec c
    jr nz, .search
    ld a, EVT_AIM
    jr .blocked
.inside:
    ld a, [wBits]
    and b
    jr nz, .used
    ld a, b
    ld [wGate], a
    xor a
    ld [wTarget], a
    ld a, [hl]
    jr .aim
.used:
    ld a, EVT_TAKEN
.blocked:
    ld [wFeedback], a
    xor a
    ld [wHold], a
    ld a, 32
    ld [wFlash], a
    jp BumpSound

; A = logical row, returns its WRAM record in HL.
Lane:
    add a
    add a
    add a
    ld l, a
    ld h, HIGH(wLanes)
    ret

; Integrate sixteenths. Display phase is the source pixel at screen X=0,
; so it moves against the traffic. Riders take the signed integer displacement.
MoveLanes:
    ld hl, wLanes + LANE_SIZE
    ld c, 6
.next:
    ld a, [hl]
    and a
    jr z, .skip
    inc l
    inc l
    ld a, [hl+]
    add [hl]
    ld b, a
    dec l
    and 15
    ld [hl-], a
    ld a, b
    REPT 4
        sra a
    ENDR
    ld b, a
    ld a, [hl]
    sub b
    inc l
    inc l
    inc l
    ; A zero length encodes a 256px group. The natural byte wrap
    ; also handles two-pixel steps in either direction.
    bit 7, a
    jr z, .positive
    add [hl]
    jr .store
.positive:
    cp [hl]
    jr c, .store
    sub [hl]
.store:
    dec l
    dec l
    dec l
    ld [hl], a
    ld a, l
    add CARRY_X - PHASE
    ld l, a
    ld [hl], b
    inc l
    inc l
    jr .count
.skip:
    ld a, l
    add LANE_SIZE
    ld l, a
.count:
    dec c
    jr nz, .next
    ret

; B = type. Bit 7 hits the cart/water, bit 0 marks the scoring band.
; X + phase never needs a modulo: the table is expanded to a full page.
Contact:
    ld a, [wRow]
    call Lane
    ld a, [hl+]
    ld b, a
    and a
    ret z
    cp BOAT
    jr nz, .hull
    ld a, [wDive]
    cp DIVE_GONE
    jr nz, .hull
    ld a, [wDiveRow]
    ld c, a
    ld a, [wRow]
    cp c
    jr nz, .hull
    ld a, [wDiveX]
    ld c, a
    ld a, [wX]
    sub c
    cp FLOAT_BEAM
    jr nc, .hull
    ld b, MISS_DIVE
    ld a, $80
    ret
.hull:
    ld a, [wX]
    add [hl]
    ld c, a
    REPT HULL - PHASE
        inc l
    ENDR
    ld h, [hl]
    ld l, c
    ld a, [wAlternate]
    ld c, a
    ld a, [wRow]
    cp c
    jr nz, .read
    ld h, HIGH(wOtherContacts)
.read:
    ld a, [hl]
    ret

; Carry set if the paws leave the frame. Lateral hops inherit the boat’s
; momentum. A vertical departure keeps the X chosen when the button was read.
Drift:
    ld a, [wRow]
    call Lane
    ld a, [hl]
    cp BOAT
    jr z, .riding
    and a
    ret
.riding:
    ld a, l
    add CARRY_X
    ld l, a
    ld a, [wX]
    add [hl]
    ld [wX], a
    cp 4
    ret c
    cp 157
    ccf
    ret

Hop:
    call HopPitch
    ld a, [wDir]
    cp UP
    jr z, .up
    cp DOWN
    jr z, .down
    cp RIGHT
    ld a, [wX]
    jr z, .right
    sub 2
    jr .side
.right:
    add 2
.side:
    ld [wX], a
    call Drift
    jp c, OverEdge
    call Contact
    ld c, a
    ld a, b
    cp TRACK
    jr nz, .time
    bit 7, c
    jp nz, Miss
    jr .time
.up:
    ld a, [wY]
    sub 2
    jr .vertical
.down:
    ld a, [wY]
    add 2
.vertical:
    ld [wY], a
    ld hl, wX
    ld a, [wAim]
    cp [hl]
    jr z, .time
    jr c, .minus
    inc [hl]
    jr .time
.minus:
    dec [hl]
.time:
    ld hl, wHop
    dec [hl]
    ret nz
    ld a, [wTarget]
    ld [wRow], a
    call Contact
    bit 7, a
    jp nz, Miss
    ld c, a
    ; A brief puff on a bank or a splash on a deck. Keep traffic clear.
    ld a, b
    cp TRACK
    ld a, 5
    jr nz, .mark
    xor a
.mark:
    ld [wLanding], a
    call LandSound
    ; Let a held run board a raft without automatically jumping off.
    ; Preserve any deliberate second tap buffered during the hop.
    ld a, b
    cp BOAT
    jr nz, .credit
    xor a
    ld [wHold], a
    push bc
    call BoardFloat
    pop bc
.credit:
    ld a, [wFarthest]
    ld hl, wRow
    cp [hl]
    ret c
    ret z
    ld a, [hl]
    ld [wFarthest], a
    ld hl, wPending
    inc [hl]
    ; Progress and precision both require a new furthest row. Retreating
    ; onto a safe island then repeating a near miss never earns points twice.
    ld a, [wClose]
    and a
    jr nz, .near
    ld a, b
    cp BOAT
    jr nz, .done
    bit 0, c
    jr z, .done
IF DEF(COLLECTION)
    push hl
    ld hl,wCenters
    inc [hl]
    pop hl
ENDC
    ld a, EVT_CENTER
    jr .skill
.near:
    ld a, EVT_NEAR
.skill:
    inc [hl]
    inc [hl]
    ld [wFeedback], a
    ld a, 30
    ld [wFlash], a
    call BonusSound
.done:
    ld a, [wRow]
    and a
    ret nz

Claim:
IF DEF(COLLECTION)
    ; This is reached once per unique gate (TryHop rejects a lit gate).
    ld a,[wBonus]
    cp 13 ; at least +130, before the third one-second deduction
    jr c,.precision
    ld hl,wQuick
    inc [hl]
.precision:
    ld a,[wCenters]
    ld hl,wMostCenters
    call ImproveSkill
    ld a,[wFalls]
    and a
    jr nz,.rescued
    ld hl,wClean
    inc [hl]
.rescued:
ENDC
    ld hl, wBits
    ld a, [wGate]
    or [hl]
    ld [hl], a
    ld hl, wCount
    inc [hl]
    ld a, [hl]
    cp 1
    jr nz, .counted
    ld a, [wGate]
    ld [wFirst], a
.counted:
    ld a, [wBonus]
    ld b, a
    ; One clean-boarding bonus per stage. A miss does not erase the
    ; destinations already lit, but it matters to the score chase.
    ld a, [wCount]
    cp 3
    jr nz, .ordinary
    ld a, [wFalls]
    and a
    jr nz, .ordinary
    ld a, b
    add 10
    ld b, a
.ordinary:
    ld hl, wPending
    ld a, b
    add [hl]
    add 10
    ld [wLast], a
    ld [hl], 0
    ld hl, wScore
    call RunningScore
    ld d, a
    ld [hl-], a
    ld a, b
    ld [hl-], a
    ld [hl], c
IF !DEF(COLLECTION)
    ld hl, wBest
    ld a, [hl+]
    sub c
    ld a, [hl+]
    sbc b
    ld a, [hl]
    sbc d
    jr nc, .keep
    ld a, d
    ld [hl-], a
    ld a, b
    ld [hl-], a
    ld [hl], c
.keep:
ENDC
    ld a, BANKED
    ld [wMode], a
    ld a, 32
    ld [wBankTime], a
IF DEF(COLLECTION)
    ld a,[wCount]
    cp 3
    call z,FinishCrossing
ENDC
    call LightGate
    jp Chime

IF DEF(COLLECTION)
; Publish all three skill marks, the stage record and the next unlock
; in the same verified write. A miss, restart or exit writes nothing.
FinishCrossing:
    ld hl,sRiver+P_SKILL
    ld a,[wClean]
    call ImproveSkill
    inc l
    ld a,[wQuick]
    call ImproveSkill
    inc l
    ld a,[wMostCenters]
    call ImproveSkill
    ld hl,wScore
    ld de,wBest
    jp CompleteStage
ENDC
OverEdge:
    ld b, MISS_EDGE
Miss:
    ld a, 16
    ld [wLanding], a
    ld a, b
    ld [wMiss], a
    ld hl,wHearts
    dec [hl]
IF DEF(COLLECTION)
    call z,GuardBack
ENDC
    ld a, DEAD
    ld [wMode], a
    xor a
    ld [wHop], a
    ; Remove only the failed stretch from the visible score.
    ld a,[wHearts]
    and a
    jr z,.pending
    ld a,[wSeconds]
    and a
    jr z,.pending
    ld a,[wSafePoints]
.pending:
    ld [wPending], a
    ld hl, wFalls
    ld a, [hl]
    cp 99
    jr nc, .sound
    inc [hl]
.sound:
    jp MissSound

; The impact freezes play for sixteen frames. Keep both clocks and motion
; phases. On timeout start a fresh climb even with hearts remaining.
RecoverCrossing:
    ld a,[wLanding]
    and a
    ret nz
    ld a,[wSeconds]
    and a
    jp z,Spawn
    ; A last-second collision must not cost a second heart before
    ; another hop is possible. This never restores the speed bonus.
    cp 2
    jr nc,.bank
    ld a,2
    ld [wSeconds],a
    ld a,60
    ld [wDeadline],a
.bank:
    call ReleaseFloat
    xor a
    ld [wMode],a
    ld [wMiss],a
    ld [wFlash],a
    ld [wQueue],a
    ld [wHold],a
    ld [wRepeat],a
    ld [wClose],a
    ld a,[wSafeRow]
    ld [wRow],a
    ld [wTarget],a
    swap a
    add FIELD_Y
    ld [wY],a
    ld a,[wSafeX]
    ld [wX],a
    ld [wAim],a
    ld a,[wSafeCenters]
    ld [wCenters],a
    ld a,[wSafeBestRow]
    ld [wFarthest],a
    ld a,UP
    ld [wDir],a
    ret

; Add the provisional or rescued points to the score addressed by HL.
; A is binary tens (under 100 on a climb). Return packed BCD in A:B:C,
; leave HL pointing to the highest pair and preserve the HUD destination DE.
RunningScore:
    ld b, 0
.convert:
    cp 10
    jr c, .ready
    sub 10
    ld c, a
    ld a, b
    add $10
    ld b, a
    ld a, c
    jr .convert
.ready:
    or b
    add [hl]
    daa
    ld c, a
    inc hl
    ld a, [hl+]
    adc 0
    daa
    ld b, a
    ld a, [hl]
    adc 0
    daa
    ret nc
    ld a, $99
    ld bc, $9999
    ret
