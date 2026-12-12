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
    cp BURSTING
    jr z,.gone
    ld [hl],ACTIVE
    ld a,1
    ld [wLinksDirty],a
    jr .done
.gone:
    ld [hl],0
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
    ; A bat stays at floor height for half the cycle, then hops.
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
    ; of a frozen bat is still two pixels below Donut's ceiling.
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
    ; The ram at the far end of a pen watches until Donut approaches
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
    ld a,b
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
    FIELD 0
    ld [hl],TRAPPED
    FIELD 10
    ld [hl],SEAL_LIFE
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
; The eight shot rows are [paws-8, paws). D counts stationary effects
; covering them. Labels cannot create a new full row by construction.
; B counts additional bats
; that could spread their wings here during flight. E marks a live foe.
; No other change can add a seal until this shot itself is consumed.
FiringLane:
    ld a,[wY]
    ld c,a
    ld d,0
    ld b,0
    ld e,0
    ld hl,wActors
.each:
    ld a,[hl]
    and a
    jr z,.next
    cp ACTIVE
    jr z,.live
    FIELD 15
    bit 7,[hl]
    jr z,.next
    FIELD 2
    ld a,[hl]
    sub c
    add 7
    cp 23
    jr nc,.bat
    inc d
    jr .next
.live:
    inc e
    FIELD 15
    bit 7,[hl]
    jr z,.next
.bat:
    FIELD 6
    ld a,[hl]
    cp HOPPER
    jr nz,.next
    inc l
    inc l
    ld a,[hl]
    sub c
    add 7
    cp 39
    jr nc,.next
    inc b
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
    ld a,0
    jr c,.room
    inc a
.room:
    ld [wTuckWings],a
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

; Seals stay where they were hit. Only a catch, escape or burst can
; change their links, so cache the sparkle until the next such event.
RefreshLinks:
    ld a,[wLinksDirty]
    and a
    ret z
    xor a
    ld [wLinksDirty],a
    ld [wLinked],a
    ld hl,wActors
.source:
    ld a,[hl]
    cp TRAPPED
    jr nz,.advance
    ld c,l
    inc l
    ld d,[hl]
    inc l
    ld e,[hl]
    FIELD 12
    ld [hl],0
    ld l,LOW(wActors)
.target:
    ld a,l
    cp c
    jr z,.skip
    call InReach
    jr c,.found
.skip:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.target
    jr .restore
.found:
    ld l,c
    FIELD 12
    ld [hl],1
    ld a,1
    ld [wLinked],a
.restore:
    ld l,c
.advance:
    ld a,l
    add ACTOR_SIZE
    ld l,a
    cp ACTOR_END
    jr c,.source
    ret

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
