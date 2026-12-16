; Donut's origin is the center of her paws at floor height. X and Y
; retain four fractional bits so acceleration never depends on animation.
MoveDonut:
    ld hl,wGuard
    call CountDown
    ld hl,wSoftLanding
    call CountDown
    ld hl,wStun
    ld a,[hl]
    and a
    jr z,.controls
    dec [hl]
    call ApplyX
    jp Fall
.controls:
    call Steer
    call ApplyX
    ld a,[input_pressed]
    bit PAD_DOWN,a
    jr z,.jump
    ld a,[wGround]
    and a
    jr z,.jump
    ld a,[wY]
    cp FLOOR_Y
    jr z,.jump
    ; Step one pixel below the support plane. No switch to hold down.
    inc a
    ld [wY],a
    ld a,16
    ld [wVY],a
    xor a
    ld [wGround],a
    ld [wCoyote],a
    ld [wBuffered],a
.jump:
    ld hl,wBuffered
    ld a,[hl]
    and a
    jr z,.cut
    dec [hl]
    ld a,[wCoyote]
    and a
    jr z,.cut
    ld a,-52
    call Launch
    ld a,1
    ld [wJumpKind],a
    call JumpSound
.cut:
    ; Let the button choose a hop before crossing the lowest shelf.
    ; The held arc still clears 32 px. A released pounce is a little
    ; kick off the shell, with a full spring only if A stays down.
    ld a,[input_held]
    bit PAD_A,a
    jr nz,.fast
    ld a,[wJumpKind]
    and a
    jr z,.fast
    ld c,a
    xor a
    ld [wJumpKind],a
    ld a,[wVY]
    bit 7,a
    jr z,.fast
    ; A rising seal may have just 18 px of headroom left.
    ; Leave a pixel under the catwalk after a released pounce.
    ld b,-16
    bit 1,c
    jr nz,.cap
    ld b,-20
    cp -26
    jr nc,.cap
    add 52
    srl a
    cp 9
    jr nc,.higher
    ld hl,wLowHop
    ld [hl],1
.higher:
    ld c,a
    ld b,0
    ld hl,HopCut
    add hl,bc
    ld a,[hl]
    jr .clip
.cap:
    cp b
    jr nc,.fast
    ld a,b
.clip:
    ld [wVY],a
.fast:
    ld a,[input_held]
    bit PAD_DOWN,a
    jr z,Fall
    ld a,[wGround]
    and a
    jr nz,Fall
    ld a,[wVY]
    bit 7,a
    jr nz,Fall
    ld a,64
    ld [wVY],a

Fall:
    ld a,[wY]
    ld [wBeforeY],a
    ld a,[wVY]
    ld hl,wSubY
    call Integrate
    ld b,a
    ld a,[wY]
    add b
    ld [wY],a
    ld a,[wVY]
    bit 7,a
    jr z,.descending
    ld a,[wY]
    cp CEILING
    jr nc,.gravity
    ld a,CEILING
    ld [wY],a
    xor a
    ld [wSubY],a
    ld [wVY],a
    jr .gravity
.descending:
    ; A landing crosses the *top* row. A ledge is one-way even when
    ; entering from its side, and its painted bounds drive this test.
    ld a,[wLedges]
    ld l,a
    ld a,[wLedges+1]
    ld h,a
    ld a,[wBeforeY]
    ld b,a
    ld a,[wY]
    ld c,a
    ld a,[wX]
    ld d,a
.ledge:
    ld a,[hli]
    and a
    jr z,.miss
    cp b
    jr c,.skip
    ld e,a
    ld a,c
    cp e
    jr c,.miss
    ld a,d
    cp [hl]
    jr c,.skip
    inc hl
    cp [hl]
    jr c,.land
    inc hl
    jr .ledge
.skip:
    inc hl
    inc hl
    jr .ledge
.land:
    ld a,e
    ld [wY],a
    ld a,[wGround]
    and a
    jr nz,.stay
    call CheckClimb
    ld a,[wVY]
    cp 28
    jr c,.stay
    ld a,3
    ld [wSoftLanding],a
    call LandSound
.stay:
    xor a
    ld [wSubY],a
    ld [wVY],a
    inc a
    ld [wGround],a
    ld a,5
    ld [wCoyote],a
    ret
.miss:
    xor a
    ld [wGround],a
    ld hl,wCoyote
    call CountDown
.gravity:
    ld a,[wVY]
    ; A gentler initial impulse buys three extra steps of hop control.
    ; Only a held jump has this arc. Fall, hurt and spring use +4.
    cp -52
    jr c,.normal
    cp -26
    jr nc,.normal
    ld hl,wJumpKind
    bit 0,[hl]
    jr z,.normal
    add 2
    jr .velocity
.normal:
    add 4
    bit 7,a
    jr nz,.velocity
    cp 64
    jr c,.velocity
    ld a,64
.velocity:
    ld [wVY],a
    ret

; Q4 caps on release at launch (buffered), then after steps 1..12.
; A tap clears a grounded seal. Steps 6..8 coast just below 24 px.
HopCut:
    db -46,-42,-38,-36,-32,-27,-23,-16,-6,-14,-14,-14,-14

; A = initial upward velocity, Q4.
Launch:
    ld [wVY],a
    ld a,[wY]
    ld [wLiftFrom],a
    xor a
    ld [wJumpKind],a
    ld [wLowHop],a
    ld [wGround],a
    ld [wCoyote],a
    ld [wSubY],a
    ld [wSoftLanding],a
    ld [wBuffered],a
    ret

; Only a landing can confirm a failed climb. A rebound or hit replaces
; the launch, and landing higher retires the cue even during its timer.
CheckClimb:
    ld hl,wLowHop
    ld c,[hl]
    ld [hl],0
    ld a,[wY]
    ld hl,wLiftFrom
    cp [hl]
    jr nc,.miss
    xor a
    ld [wClimbTime],a
    jr .reset
.miss:
    ld a,c
    and a
    jr z,.reset
    ld a,[wLeft]
    cp 1
    jr nz,.reset
    ld hl,wActors
.find:
    ld a,[hl]
    cp ACTIVE
    jr z,.check
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.find
.reset:
    ld hl,wClimbMisses
    ld a,[hl]
    cp 2
    ret nc
    ld [hl],0
    ret
.check:
    inc l
    inc l
    ld a,[wLiftFrom]
    sub [hl]
    jr c,.reset
    cp 24
    jr c,.reset
    ld hl,wClimbMisses
    ld a,[hl]
    cp 2
    ret nc
    inc [hl]
    and a
    ret z
    ld a,120
    ld [wClimbTime],a
    ret

CountDown:
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret

Steer:
    ld a,[input_held]
    and 3
    jr z,.brake
    cp 3
    jr z,.brake
    dec a
    ld b,a
    ld a,[wLeftward]
    cp b
    jr z,.accelerate
    ld a,b
    ld [wLeftward],a
    xor a
    ld [wVX],a
.accelerate:
    ld a,[wVX]
    call Abs
    add 16
    cp 30
    jr c,.direction
    ld a,30
    jr .direction
.brake:
    ld a,[wVX]
    call Abs
    sub 16
    jr nc,.direction
    xor a
.direction:
    ld b,a
    ld a,[wLeftward]
    and a
    ld a,b
    jr z,.save
    cpl
    inc a
.save:
    ld [wVX],a
    ret

ApplyX:
    ld a,[wVX]
    ld hl,wSubX
    call Integrate
    ld b,a
    ld a,[wX]
    add b
    cp WALL_LEFT
    jr nc,.right
    ld a,WALL_LEFT
    jr .set
.right:
    cp WALL_RIGHT + 1
    jr c,.set
    ld a,WALL_RIGHT
.set:
    ld hl,wX
    cp [hl]
    ret z
    ld [hl],a
    ld hl,wSteps
    inc [hl]
    ret

; Add signed A to the four-bit fraction at HL and return a signed
; whole-pixel displacement in A, rounded toward negative infinity.
Integrate:
    add [hl]
    ld b,a
    and 15
    ld [hl],a
    ld a,b
    swap a
    and 15
    bit 3,a
    ret z
    or $f0
    ret

Abs:
    bit 7,a
    ret z
    cpl
    inc a
    ret
