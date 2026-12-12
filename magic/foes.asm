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
    ld hl,wActors
.each:
    ld a,[hl]
    and a
    jr z,.next
    push hl
    cp ACTIVE
    jr z,.active
    ld b,a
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
    jr z,.slide
    cp RUSHER
    jr z,.rush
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
    sub c
    ld c,a
    FIELD 2
    ld [hl],c
    ld b,11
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
    jr .set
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
.set:
    FIELD 1
    ld [hl],b
    ret

Hop:
    ds 32,0
    db 0,2,4,6,8,10,11,12,13,14,15,15,16,16,16,16
    db 16,16,16,16,15,15,14,13,12,11,10,8,6,4,2,0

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
