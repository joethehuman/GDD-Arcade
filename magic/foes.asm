; Actor records fit a single page. Select a field of the current actor
; without a temporary pointer. A is scratch.
MACRO FIELD
    ld a,l
    and $f0
IF \1 != 0
    or \1
ENDC
    ld l,a
ENDM

MoveFoes:
    ld a,[wFuses]
    ld [wHoldOrbs],a
    xor a
    ld [wLure],a
    ld [wFuses],a
    ld hl,wActors
.each:
    ld a,[hl]
    and a
    jr z,.next
    push hl
    cp ACTIVE
    jr z,.active
    cp TRAPPED
    jr z,.trapped
    ld b,a
    cp FUSE
    jr nz,.tick
    ld a,1
    ld [wFuses],a
.tick:
    FIELD 10
    dec [hl]
    jr nz,.done
.expire:
    FIELD 0
    ld a,b
    cp FUSE
    jr z,.detonate
    ld [hl],0
    jr .done
.trapped:
    ; A displayed connection cannot break midway down its fuse.
    ld a,[wHoldOrbs]
    and a
    jr nz,.done
    FIELD 10
    dec [hl]
    jr z,.release
    call FloatOrb
    jr .done
.release:
    FIELD 0
    ld [hl],ACTIVE
    ld a,1
    ld [wLinksDirty],a
    jr .done
.detonate:
    call PopSeal
    jr .done
.active:
    call Patrol
.done:
    pop hl
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.each
    ret

; Give a nearby player time for a straight hop. Then rise and drift
; inwards within the patrol, first slowly, then one pixel per four
; ticks. The violet shell comes to rest on its original plane before
; release. Never re-aim the hands of a committed dropper.
FloatOrb:
    ld a,[hl]
    cp 17
    jr c,.settle
    ld b,a
    ld a,[wRiseAt]
    cp b
    ret c
    ld a,b
    cp SEAL_WARNING
    ret c
    bit 2,a
    jr z,.beat
    cp 136
    ret nc
.beat:
    and 3
    ret nz
    FIELD 11
    ld b,[hl]
    FIELD 2
    ld a,[hl]
    cp b
    jr z,.carry
    ld h,wCatchPage
    ld a,[hl]
    ld h,HIGH(wActors)
    sub [hl]
    cp 16
    jr nc,.carry
    dec [hl]
    ld a,1
    ld [wLinksDirty],a
.carry:
    FIELD 14
    ld a,[hl]
    dec a
    cp 2
    ret c
    FIELD 1
    ld a,[hl]
    cp 80
    ret z
    ld b,a
    jr c,.right
    inc l
    inc l
    cp [hl]
    ret z
    dec b
    jr .move
.right:
    inc l
    inc l
    inc l
    cp [hl]
    ret z
    inc b
.move:
    FIELD 1
    ld [hl],b
    jr .changed
.settle:
    FIELD 2
    ld h,wCatchPage
    ld a,[hl]
    ld h,HIGH(wActors)
    cp [hl]
    ret z
    inc [hl]
.changed:
    ld a,1
    ld [wLinksDirty],a
    ret

Patrol:
    FIELD 7
    inc [hl]
    ld c,[hl]
    dec l
    ld a,[hl]
    ld b,6
    and a
    jp z,.slide
    cp RUSHER
    jp z,.rush
    cp SENTRY
    jp z,.sentry
    cp DROPPER
    jp z,Dropper
    ; A Vespa stays at floor height for half the cycle, then hops.
    push hl
    ld a,c
    and 63
    ld c,a
    ld b,0
    ld hl,Hop
    add hl,bc
    ld c,[hl]
    pop hl
    FIELD 8
    ld a,[hl]
    ; A high perch leaves an eight-pixel wing beat. At y40 the top
    ; of a trapped Vespa is still two pixels below Donut's ceiling.
    cp 56
    jr nc,.full
    srl c
.full:
    sub c
    ld c,a
    FIELD 2
    ld [hl],c
    ld b,11
    jr .slide
.sentry:
    ; The knight at the far end of a pen watches until Donut approaches
    ; at floor height. It plants its feet before committing left. A
    ; miss is recoverable: it walks back to the post and watches again.
    ld b,10
    ld a,c
    and 127
    cp 102
    jr nc,.running
    cp 80
    jr nc,.paw
    FIELD 1
    ld d,[hl]
    FIELD 4
    ld a,[hl]
    cp d
    jr nz,.slide
    ld a,1
    ld [wLure],a
    inc l
    ld [hl],1
    FIELD 7
    ld a,c
    and 63
    ld [hl],a
    ld a,[wX]
    sub d
    call Abs
    cp 49
    ret nc
    ld a,[wY]
    ld b,a
    FIELD 2
    ld a,[hl]
    sub b
    call Abs
    cp 10
    ret nc
    FIELD 7
    ld [hl],80
.paw:
    ld a,2
    ld [wLure],a
    ret
.running:
    ld a,3
    ld [wLure],a
    ld b,27
    jr .slide
.rush:
    ld b,10
    ld a,c
    and 127
    cp 80
    jr c,.slide
    cp 102
    ret c
    ld b,27
.slide:
    FIELD 9
    ld a,[wPace]
    add b
    call Integrate
    and a
    ret z
    ld b,a
    FIELD 5
    bit 0,[hl]
    jr nz,.left
    FIELD 1
    ld a,[hl]
    add b
    ld b,a
    FIELD 4
    ld a,b
    cp [hl]
    jr c,.set
    ld b,[hl]
    inc l
    ld [hl],1
    jr .turn
.left:
    FIELD 1
    ld a,[hl]
    sub b
    ld b,a
    FIELD 3
    ld a,b
    cp [hl]
    jr nc,.set
    ld b,[hl]
    FIELD 5
    ld [hl],0
.turn:
    inc l
    ld a,[hl]
    cp SENTRY
    jr z,.home
    cp RUSHER
    jr nz,.set
    ; Hitting an end post spends the charge. A fast return needs a
    ; second visible windup, even on a short rail.
    inc l
    ld a,[hl]
    and 127
    cp 102
    jr c,.set
    ld [hl],0
    jr .set
.home:
    ; The pen sentry must not reverse at rush speed on the retreat.
    FIELD 5
    bit 0,[hl]
    jr nz,.set
    FIELD 7
    ld [hl],0
    xor a
    ld [wLure],a
.set:
    FIELD 1
    ld [hl],b
    ret

; A Jikininki patrols the marked inner edge until Donut crosses below
; it. Lock X on approach, so stepping aside always dodges the fall.
; Both patrol planes and the landing position are checked at build time.
Dropper:
    FIELD 14
    ld a,[hl]
    cp 1
    jr z,.crouch
    cp 2
    jr z,.drop
    cp 3
    jr z,.recover
    and a
    jr nz,.walk
    FIELD 1
    ld a,[wX]
    sub [hl]
    call Abs
    cp 23
    jr nc,.walk
    inc l
    ld a,[wY]
    sub [hl]
    cp 12
    jr c,.walk
    cp 128
    jr nc,.walk
    FIELD 13
    ld a,[hl]
    add 9
    ld b,a
    ld a,[wY]
    cp b
    jr nc,.walk
    inc l
    inc [hl]
    FIELD 7
    ld [hl],0
    ret
.crouch:
    ld a,c
    cp 22
    ret c
    inc [hl]
.drop:
    FIELD 13
    ld d,[hl]
    FIELD 2
    ld a,[hl]
    add 3
    cp d
    jr nc,.land
    ld [hl],a
    ret
.land:
    ld [hl],d
    FIELD 14
    inc [hl]
    FIELD 7
    ld [hl],0
    ret
.recover:
    ld a,c
    cp 36
    ret c
    inc [hl]
.walk:
    ld b,5
    jp Patrol.slide

; A horizontal spell stops on the first mobile enemy. Sealed enemies
; let the next bolt through, so a held cast can set up several targets.
Magic:
    ld hl,wCastWait
    call CountDown
    ld hl,wBoltTime
    ld a,[hl]
    and a
    jr z,.cast
    dec [hl]
    jr z,.cast
    ld a,[wBoltDir]
    and a
    ld a,[wBoltX]
    jr nz,.moveLeft
    add 5
    jr .place
.moveLeft:
    sub 5
    jr .place
.cast:
    ld a,[input_held]
    bit PAD_B,a
    jr nz,.requested
    ld a,[wCastBuffer]
    and a
    ret z
.requested:
    ld a,[wCastWait]
    and a
    ret nz
    ld a,[wStun]
    and a
    ret nz
    call FiringLane
    ret z
.fire:
    call CastSound
    xor a
    ld [wCastBuffer],a
    ld a,15
    ld [wCastWait],a
    ld [wBoltTime],a
    ld a,[wY]
    sub 4
    ld [wBoltY],a
    ld a,[wLeftward]
    ld [wBoltDir],a
    and a
    ld a,[wX]
    jr nz,.castLeft
    add 5
    jr .place
.castLeft:
    sub 5
.place:
    cp 160
    jr c,.find
    xor a
    ld [wBoltTime],a
    ret
.find:
    ld [wBoltX],a
    ld d,a
    ld a,[wBoltY]
    add 4
    ld e,a
    ld hl,wActors
.each:
    ld a,[hl]
    cp ACTIVE
    jr nz,.next
    inc l
    ld a,d
    sub [hl]
    call Abs
    cp 7
    jr nc,.skip
    inc l
    ld a,e
    sub [hl]
    call Abs
    cp 8
    jr nc,.skip
    ld a,[hl]
    ld h,wCatchPage
    ld [hl],a
    ld h,HIGH(wActors)
    FIELD 0
    ld [hl],TRAPPED
    FIELD 10
    ld a,[wSealLife]
    ld [hl],a
    ld a,1
    ld [wLinksDirty],a
    xor a
    ld [wBoltTime],a
    jp SealSound
.skip:
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.each
    ret

; Keep one real object available for a live bolt throughout its flight.
; The eight shot rows are [paws-8, paws). D counts effects that could
; cover them. Include the future lift of each score label within a
; crowded tier as well as moving orbs. B counts wide live actors.
; E marks a live foe.
; No other change can add a seal until this shot itself is consumed.
FiringLane:
    ld a,[wY]
    ld c,a
    ld d,0
    ld b,0
    ld e,0
    xor a
    ld [wNarrow],a
    ld hl,wActors
.each:
    ld a,[hl]
    and a
    jr z,.next
    cp ACTIVE
    jr z,.live
    cp TRAPPED
    jr z,.moving
    FIELD 15
    bit 7,[hl]
    jr z,.next
    ld a,[hl]
    and 15
    add c
    add 15
    push af
    FIELD 2
    pop af
    cp [hl]
    jr c,.next
    ld a,[hl]
    add 7
    cp c
    jr c,.next
    inc d
    jr .next
.moving:
    FIELD 15
    bit 7,[hl]
    jr z,.next
    FIELD 11
    ld a,c
    add 15
    ; A trapped target may enter the fuse and start showing its
    ; score during this shot. Build-time envelope checks rule out
    ; labels creating another group above this crowded depth.
    cp [hl]
    jr c,.next
    inc l
    inc l
    ld a,[hl]
    add 7
    cp c
    jr c,.next
    inc d
    jr .next
.live:
    inc e
    FIELD 15
    bit 7,[hl]
    jr z,.next
    ; A cast can only turn a live actor into a wide seal by ending
    ; the shot. One live actor can thus tuck for its whole flight.
    inc b
    ld a,[wNarrow]
    and a
    jr nz,.next
    ld a,l
    and $f0
    inc a
    ld [wNarrow],a
.next:
    ld a,l
    and $f0
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.each
    ; Four seals plus Donut fill a row. Save the shot for an escape
    ; or another tier, even if someone is still alive elsewhere.
    ld a,d
    cp 4
    jr c,.check
    xor a
    ret
.check:
    add b
    cp 4
    jr nc,.room
    xor a
    ld [wNarrow],a
.room:
    ld a,e
    and a
    ret

; The sealed target has no solid sides. Sweep the paws through a band
; near the top of the ice, giving a little leeway on the outer curve.
Pounce:
    ld a,[wBeforeY]
    ld b,a
    ld a,[wY]
    cp b
    ret c
    ret z
    ld c,a
    ld hl,wActors
.each:
    ld a,[hl]
    cp TRAPPED
    jr nz,.next
    inc l
    ld a,[wX]
    sub [hl]
    call Abs
    cp 11
    jr nc,.skip
    inc l
    ld a,[hl]
    sub 9
    cp b
    jr c,.skip
    ld a,[hl]
    sub 14
    cp c
    jr z,.land
    jr nc,.skip
.land:
    ld [wY],a
    ld a,[wPounces]
    inc a
    ld [wPounces],a
    FIELD 0
    ld a,-64
    call Launch
    ld a,2
    ld [wJumpKind],a
    ld a,[wGuard]
    cp 12
    jr nc,.spring
    ld a,12
    ld [wGuard],a
.spring:
    jp PopSeal
.skip:
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.each
    ret

; Give each reached trap a short fuse. Its own burst can reach through
; to the next one. Actor state makes every award exactly once.
PopSeal:
    ld [hl],BURSTING
    ld a,1
    ld [wLinksDirty],a
    ld a,3
    ld [wFreeze],a
    ld a,CHAIN_WINDOW
    ld [wComboTime],a
    ld a,[wLeft]
    dec a
    ld [wLeft],a
.counted:
    ld a,[wCombo]
    inc a
    ld [wCombo],a
    ld b,a
    ld a,[wLongest]
    cp b
    jr nc,.recorded
    ld a,b
    ld [wLongest],a
.recorded:
    FIELD 10
    ld [hl],27
    inc l
    ld [hl],b
    FIELD 1
    ld a,[hli]
    ld d,a
    ld e,[hl]
    ld hl,wActors
.each:
    call InReach
    jr nc,.next
    ld [hl],FUSE
    ld a,1
    ld [wFuses],a
    FIELD 10
    ld [hl],6
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.each
    ld a,[wCombo]
    dec a
    add a
    ld c,a
    ld b,0
    ld hl,Points
    add hl,bc
    ld a,[hli]
    ld b,[hl]
    ld c,a
    call Award
    jp PopSound
Points:
    dw $0010, $0020, $0040, $0080, $0160, $0320, $0640

; The preview and the propagation use the exact same geometry.
; Source center D,E. Candidate HL. Carry marks a trapped neighbor.
InReach:
    ld a,[hl]
    cp TRAPPED
    jr nz,.far
    push hl
    inc l
    ld a,d
    sub [hl]
    call Abs
    cp 49
    jr nc,.outside
    ld b,a
    inc l
    ld a,e
    sub [hl]
    call Abs
    cp 33
    jr nc,.outside
    add b
    cp 61
    pop hl
    ret
.outside:
    pop hl
.far:
    and a
    ret

; Build the connected components of the live orbs. Mark exactly one
; largest component with stars. Its size in the footer predicts a single
; landing, independent of the running score chain in the top bar.
RefreshLinks:
    ld a,[wLinksDirty]
    and a
    ret z
    xor a
    ld [wLinksDirty],a
    ld [wLinked],a
    ld [wStarGroup],a
    ld hl,wActors+12
.clear:
    ld [hl],0
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.clear
    ld l,LOW(wActors)
.seed:
    ld a,[hl]
    cp TRAPPED
    jp nz,.advance
    FIELD 12
    ld a,[hl]
    and a
    jp nz,.advance
    FIELD 0
    push hl
    ld a,l
    ld [wPending],a
    inc a
    ld [wGroup],a
    ld b,a
    FIELD 12
    ld [hl],b
    ld a,LOW(wPending)
    ld [wScan],a
    inc a
    ld [wQueued],a
.search:
    ld a,[wScan]
    ld l,a
    ld h,HIGH(wPending)
    inc a
    ld [wScan],a
    ld a,[hl]
    ld l,a
    ld h,HIGH(wActors)
    inc l
    ld d,[hl]
    inc l
    ld e,[hl]
    ld l,LOW(wActors)
.check:
    ld a,[hl]
    cp TRAPPED
    jr nz,.next
    FIELD 12
    ld a,[hl]
    and a
    jr nz,.next
    FIELD 0
    call InReach
    jr nc,.next
    ld c,l
    FIELD 12
    ld a,[wGroup]
    ld [hl],a
    ld a,[wQueued]
    ld l,a
    ld h,HIGH(wPending)
    ld [hl],c
    inc a
    ld [wQueued],a
    ld h,HIGH(wActors)
    ld l,c
.next:
    ld a,l
    and $f0
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.check
    ld a,[wScan]
    ld hl,wQueued
    cp [hl]
    jr nz,.search
    sub LOW(wPending)
    pop hl
    cp 2
    jr c,.advance
    ld b,a
    ld a,[wLinked]
    cp b
    jr nc,.advance
    ld a,b
    ld [wLinked],a
    ld a,[wGroup]
    ld [wStarGroup],a
.advance:
    ld a,l
    and $f0
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jp c,.seed
    ret
    ASSERT HIGH(wPending) == HIGH(wPending+ACTOR_COUNT)

Hurt:
    ld a,[wGuard]
    and a
    ret nz
    ld a,[wX]
    ld d,a
    ld a,[wY]
    ld e,a
    ld hl,wActors
.each:
    ld a,[hl]
    cp ACTIVE
    jr nz,.next
    inc l
    ld a,d
    sub [hl]
    ld c,a
    call Abs
    cp 8
    jr nc,.skip
    inc l
    ld a,e
    sub [hl]
    add 5
    cp 15
    jr nc,.skip
    ; When jumping through a one-way ledge, the shelf shields the
    ; upward crossing. Land clear, or trap its patrol before descending.
    ld a,[wVY]
    bit 7,a
    jr z,.hurt
    ld a,[wLiftFrom]
    sub [hl]
    cp 12
    jr c,.hurt
    cp 128
    jr c,.skip
.hurt:
    ; A flattened dropper is still catchable, but harmless until it
    ; gets back on its feet. All other species leave this field at 0.
    FIELD 14
    ld a,[hl]
    cp 3
    jr z,.skip
.damage:
    ld a,[wHp]
    dec a
    ld [wHp],a
    ld a,70
    ld [wGuard],a
    ld a,7
    ld [wStun],a
    ld a,4
    ld [wFreeze],a
    xor a
    ld [wCombo],a
    ld [wComboTime],a
    bit 7,c
    ld a,28
    jr z,.bump
    ld a,-28
.bump:
    ld [wVX],a
    ld a,-39
    call Launch
    jp HurtSound
.skip:
    FIELD 0
.next:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.each
    ret
