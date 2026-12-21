; Approximate Euclidean distance in pixels. BC and DE hold the two centers.
; Return A = max(dx,dy) + min(dx,dy)/2. BC and HL are preserved.
range:
    ld a,b
    sub d
    jr nc,.x
    cpl
    inc a
.x:
    ld d,a
    ld a,c
    sub e
    jr nc,.y
    cpl
    inc a
.y:
    cp d
    jr c,.small
    ld e,a
    ld a,d
    ld d,e
.small:
    srl a
    add d
    ret

; A ring deals damage as it expands across an actor, once per cast.
burst:
    ld a,[blastStep]
    and a
    ret z
    ld hl,blastSize
    cp [hl]
    jr c,.growing
    jr z,.growing
    xor a
    ld [blastStep],a
    ret
.growing:
    add a
    add a
    add 4
    ld [distance],a
    ld hl,enemies
.loop:
    ld a,l
    ld [entity],a
    ld a,[hl]
    and a
    jr z,.next
    inc l
    ld d,[hl]
    inc l
    ld e,[hl]
    ld a,[blastX]
    ld b,a
    ld a,[blastY]
    ld c,a
    call range
    ld b,a
    ld a,[distance]
    cp b
    jr c,.next
    ld a,[entity]
    add 7
    ld l,a
    ld a,[blastStamp]
    cp [hl]
    jr z,.next
    ld [hl],a
    ld a,[entity]
    ld l,a
    ld a,[blastPower]
    call damageFactor
    ld a,b
    cp [hl]
    call nc,chain
    ld a,[blastPower]
    call damage
.next:
    ld a,[entity]
    add MOB_SIZE
    ld l,a
    ld h,HIGH(enemies)
    cp BOSS_SLOT+MOB_SIZE
    jr c,.loop
    ld hl,blastStep
    inc [hl]
    ret

; The second catch in a blast pays another 10 points. Each additional
; catch increases the bonus again. Keeping the pack together is a choice.
chain:
    push hl
    ld hl,blastChain
    inc [hl]
    ld a,[hl]
    cp 2
    jr c,.done
    ld [chainSize],a
    ld hl,bestChain
    cp [hl]
    jr c,.award
    ld [hl],a
.award:
    dec a
    ld b,a
    ld a,36
    ld [chainTime],a
    ld a,[noLoot]
    and a
    jr nz,.done             ; chains still count for Crowd Control
.more:
    ld a,$01
    call points
    dec b
    jr nz,.more
.done:
    pop hl
    ret

bites:
    ld a,[mongo]
    and a
    ret z
    ; Give the orbit a wider sweep through a pack when Donut actually
    ; moves. Holding into a wall keeps the stationary bite radius.
    ld a,[px]
    ld hl,lastX
    cp [hl]
    jr nz,.moving
    ld a,[py]
    inc hl
    ASSERT lastY == lastX + 1
    cp [hl]
    ld a,8
    jr z,.reach
.moving:
    ld a,11
.reach:
    ld [reach],a
    xor a
    ld [source],a
.start:
    ld a,[source]
    ld e,a
    ld d,0
    ld hl,pals
    add hl,de
    ld b,[hl]
    inc hl
    ld c,[hl]
    ld a,b
    cp 160
    jr nc,.skip
    ld a,c
    sub 12
    cp 120                 ; same floor as optional in sprites.asm
    jr nc,.skip
    ; An inset orbit can pass behind Donut against a wall. Wait until
    ; the companion is back in view before allowing another bite.
    ld a,[px]
    sub b
    add 7
    cp 15
    jr nc,.sweep
    ld a,[py]
    sub c
    add 7
    cp 15
    jr c,.skip
.sweep:
    ld hl,enemies
.loop:
    ld a,[hl]
    and a
    jr z,.next
    ; Reject a distant column without paying for the full distance.
    inc l
    ld d,[hl]
    ld a,b
    sub d
    add 13
    cp 27
    jr nc,.far
    inc l
    ld e,[hl]
    dec l
    dec l
    call range
    ld d,a
    ld a,l
    cp BOSS_SLOT
    ld a,[reach]
    jr nz,.limit
    ld a,13
.limit:
    cp d
    jr c,.next
    ; The cooldown belongs to this enemy. Continue through the pack
    ; until this companion lands one bite or runs out of targets.
    push hl
    ld a,l
    add 6
    ld l,a
    ld a,[hl]
    and a
    jr nz,.cooling
    ld [hl],16
    pop hl
IF DEF(COLLECTION)
    ld a,l
    cp BOSS_SLOT
    jr nz,.ordinary
    ld a,1
    ld [bossBite],a
.ordinary:
ENDC
    ld a,2
    call damage
    jr .skip
.cooling:
    pop hl
    jr .next
.far:
    dec l
.next:
    ld a,l
    add MOB_SIZE
    ld l,a
    cp BOSS_SLOT+MOB_SIZE
    jr c,.loop
.skip:
    ld a,[mongo]
    cp 2
    ret c
    ld a,[source]
    add 2
    cp TRIPLICATE*2
    ret nc
    ld [source],a
    jp .start

; Find a living target nearest BC. Retarget in flight after an early kill.
closest:
    ld a,EMPTY
    ld [nearest],a
    ld [distance],a
    ld hl,enemies
.loop:
    ld a,[hl]
    and a
    jr z,.next
    inc l
    ld d,[hl]
    inc l
    ld e,[hl]
    dec l
    dec l
    call range
    ld d,a
    ld a,[distance]
    cp d
    jr c,.next
    jr z,.next
    ld a,d
    ld [distance],a
    ld a,l
    ld [nearest],a
.next:
    ld a,l
    add MOB_SIZE
    ld l,a
    cp BOSS_SLOT+MOB_SIZE
    jr c,.loop
    ld a,[nearest]
    ret

cast:
    ld a,[fireWait]
    and a
    ret nz
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    call closest
    cp EMPTY
    ret z
    ld hl,rockets
    ld de,4
.find:
    ld a,[hl]
    and a
    jr z,.fire
    add hl,de
    ld a,l
    cp LOW(rockets+SHOTS*4)
    jr c,.find
    ret
.fire:
    ld [hl],51
    inc hl
    ld [hl],b
    inc hl
    ld [hl],c
    inc hl
    ld a,[nearest]
    ld [hl],a
    ; Slow MAX in the crowd, but preserve every boss opening. DE still
    ; has a zero high byte from the four-byte projectile search.
    ld a,[objective]
    cp DUEL
    ld a,[rapid]
    jr nz,.rank
    cp 2
    jr nz,.rank
    inc a
.rank:
    ld e,a
    ld hl,.cadence
    add hl,de
    ld a,[surge]
    and a
    ld a,[hl]
    jr z,.ready
    srl a
.ready:
    ld [fireWait],a
    jp shootSound
.cadence:
    COURT_CAST_INTERVALS

missiles:
    ld hl,rockets
.loop:
    ld a,l
    ld [slot],a
    ld a,[hl]
    and a
    jp z,.next
    dec [hl]
    jp z,.next
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    inc l
    ld a,[hl]
    ld l,a
    ld h,HIGH(enemies)
    ld a,[hl]
    and a
    jr nz,.target
    call closest
    cp EMPTY
    jp z,.retire
    ld e,a
    ld a,[slot]
    add 3
    ld l,a
    ld h,HIGH(rockets)
    ld [hl],e
    ld l,e
    ld h,HIGH(enemies)
.target:
    inc l
    ld d,[hl]
    inc l
    ld e,[hl]
    dec l
    dec l
    push de
    call range
    pop de
    cp 7
    jr c,.hit
    cp 11
    jr nc,.move
    ld a,l
    cp BOSS_SLOT
    jr nz,.move
.hit:
    ld a,l
    cp BOSS_SLOT
    jr nz,.pierce
    call boltGuard
    jr z,.pierce
    call clangSound
    jr .retire
.pierce:
    ld a,1
    call damage
    jr .retire
.move:
    ld a,b
    sub d
    jr nc,.x
    cpl
    inc a
.x:
    ld [distX],a
    ld a,c
    sub e
    jr nc,.y
    cpl
    inc a
.y:
    ld [distY],a
    ld a,[slot]
    inc a
    ld l,a
    ld h,HIGH(rockets)
    ld a,[distY]
    srl a
    ld b,a
    ld a,[distX]
    cp b
    ld c,1
    jr c,.doX
    srl a
    ld b,a
    ld a,[distY]
    cp b
    ld c,4
    jr c,.doX
    ld c,3
.doX:
    call .moveAxis
    ld d,e
    inc l
    ld a,5
    sub c
    ld c,a
    call .moveAxis
    jr .next
.retire:
    ld a,[slot]
    ld l,a
    ld h,HIGH(rockets)
    ld [hl],0
.next:
    ld a,[slot]
    add 4
    ld l,a
    ld h,HIGH(rockets)
    cp LOW(rockets+SHOTS*4)
    jp c,.loop
    ret
.moveAxis:
    ld a,[hl]
    cp d
    ret z
    jr c,.right
    sub c
    ld [hl],a
    ret
.right:
    add c
    ld [hl],a
    ret

; HL points to a living target. Damage, release its occupied scanlines and
; place the star at the cell where the enemy actually fell.
damage:
    ; Keep ordinary hits on the same cycle budget. Only a real boss hit
    ; spends the shield remainder returned by the damage calculation.
    push bc
    ld b,a
    ld a,l
    cp BOSS_SLOT
    jr z,.boss
    call guardDamage
    jr .apply
.boss:
    call bossFactor
    ld a,e
    ld [shieldCarry],a
    ld a,b
    and a
    jr nz,.apply
    pop bc
    jp clangSound
.apply:
    ld a,[hl]
    sub b
    pop bc
    jr z,.gone
    jr c,.gone
    ld [hl],a
    ld a,l
    add 5
    ld l,a
    ld [hl],5
    jp hitSound
.gone:
    ld [hl],0
    ld a,l
    cp BOSS_SLOT
    jr nz,.small
    ld a,1
    ld [bossDown],a
    ld a,[bossPrize]
    ld b,a
.prize:
    ld a,$50
    call points
    dec b
    jr nz,.prize
    ret                     ; the defeat sequence owns the four voices
.small:
    jr rewardFoe

; The Championship visor closes from the first brace until the final impact.
; Only automatic bolts deflect. Mongo, a Dash Blast or Nova can still hit.
; Return NZ while closed. Use the same test for the armor icon.
boltGuard:
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.open
    ld a,[bossState]
    and a
    ret z
    cp 3
    ret
.open:
    xor a
    ret

; Read Donut's side at impact for every Keeper hit, including Nova.
; Behind the shield, hits count in full and double during the star.
damageFactor:
    ld b,a
    ld a,l
    cp BOSS_SLOT
    jp nz,guardDamage
bossFactor:
    ld a,[shieldCarry]
    ld e,a
    call vulnerable
    jr z,.shield
    ld a,[bossState]
    cp 3
    ret nz
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.double
    ld a,b
    add a
    add b
    ld b,a
    ret
.double:
    sla b
    ret
.shield:
    ; The Keeper blocks half of frontal damage. Carry the odd point
    ; across hits so two single bolts still take one point off the bar.
    ld a,e
    add b
    ld b,a
    srl b
    and 1
    ld e,a
    ret
vulnerable:
    ld a,[wave]
    cp KEEPER
    ret nz
    ld a,[guardFace]
    ld d,a
    bit 1,d
    jr nz,.vertical
    ld a,[bx]
    ld c,a
    ld a,[px]
    jr .test
.vertical:
    ld a,[by]
    ld c,a
    ld a,[py]
.test:
    sub c
    ret z
    ld a,0
    adc 0
    xor d
    and 1
    ret
rewardFoe:
    ld a,[objective]
    cp DEFEAT
    jr z,.count
    cp HUNT
    jr nz,.check
    ld a,l
    and a
    jr nz,.check
    ; Count the actual kill in slot zero. The next entrance, its
    ; escorts and the bounty cannot start until the previous crest fell.
    ld a,[huntAge]
    cp 3
    ld a,$30
    jr c,.award
    ld a,[huntAge]
    cp 6
    ld a,$20
    jr c,.award
    ld a,$10
.award:
    ld [bounty],a
    call points
    ld a,82
    ld [huntWait],a
    ld a,[packetSize]
    ld [stock],a
    ld a,[gatePlan]
    cp DOORS
    jr nz,.count
    ld a,[dockSide]
    xor 2
    ld [dockSide],a
    ld [dockPose],a
.count:
    push hl
    ld hl,remaining
    dec [hl]
    pop hl
.check:
    ld a,l
    and a
    jr nz,.reward
    ld [runnerRest],a
    ld a,[runnerWind]
    and a
    jr z,.reward
    xor a
    ld [runnerWind],a
    ld [cueCount],a
.reward:
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    ld a,c
    sub 4
    ld l,a
    ld h,HIGH(traffic)
    REPT 8
        dec [hl]
        inc l
    ENDR
    ld a,[noLoot]
    and a
    jr nz,.spark
    ld a,[surge]
    and a
    ld a,$01
    jr z,.credit
    ld a,$02
.credit:
    call points
.spark:
    xor a
    push bc
    call addSpark
    pop bc
    call drop
    jp killSound

; Map stars use color 3 of the floor ramp, consuming no OAM. Stack on a
; repeated cell. Recycle the oldest occupied slot only after 32 open drops.
drop:
    ld a,b
    and $f8
    add 4
    ld b,a
    ld a,c
    and $f8
    add 4
    ld c,a
    ld hl,drops
    ld d,EMPTY
.check:
    ld a,[hl]
    and a
    jr nz,.used
    ld d,l
    jr .next
.used:
    inc l
    ld a,[hl+]
    cp b
    jr nz,.other
    ld a,[hl]
    cp c
    jr nz,.other
    dec l
    dec l
    ld a,[hl]
    cp $ff
    ret z
    inc [hl]
    inc l
    inc l
    inc l
    ld d,21
    jr .stamp
.other:
    dec l
    dec l
.next:
    ld a,l
    add 4
    ld l,a
    cp DROPS*4
    jr c,.check
    ld a,d
    cp EMPTY
    jr nz,.put
    ld a,[dropHead]
    ld l,a
    add 4
    and DROPS*4-1
    ld [dropHead],a
    push bc
    push hl
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    dec l
    dec l
    call removeDrop
    pop hl
    pop bc
    ld a,l
.put:
    ld l,a
    ld [hl],1
    inc l
    ld [hl],b
    inc l
    ld [hl],c
    inc l
    ld d,20
.stamp:
    ; HL points at the lifetime. A stacked crystal must not erase an
    ; existing heart. The next eligible kill can also promote a stack.
    ld a,[heartSlot]
    cp l
    jr z,.heart
    ld [hl],145
    and a
    jr nz,.gem
    ld a,[waveHeart]
    and a
    jr nz,.gem
    ld a,[heart]
    cp HEARTS
    jr nc,.gem
    ld a,[objective]
    cp DUEL
    jr nz,.normal
    ; One bonus chance from the Keeper's guards or the Champion's
    ; trail, or from a shed blade in the Hunting Grounds. This extra chance belongs to the fight.
    ld a,[wave]
    cp KEEPER
    jr c,.gem
    jr .offer
.normal:
    ; A new chance opens in waves 1, 3 and 5 (only wave 1 in stages
    ; 1-3). Unused chances carry forward, up to one per wave.
    ld a,[wave]
    cp DOCK
    ld a,1
    jr c,.chance
    ld a,[bout]
    inc a
    srl a
.chance:
    ld e,a
    ld a,[heartOffers]
    cp e
    jr nc,.gem
    ; At two hearts, keep the pickup clear of Donut's silhouette.
    ; On her last heart, allow even a point-blank rescue.
    ld a,[heart]
    cp 1
    jr z,.count
    push de
    ld a,[px]
    ld d,a
    ld a,[py]
    ld e,a
    call range
    pop de
    cp 18
    jr c,.gem
.count:
    ld a,[heartOffers]
    inc a
    ld [heartOffers],a
.offer:
    ld a,1
    ld [waveHeart],a
    ld a,l
    ld [heartSlot],a
.heart:
    ld [hl],240 ; eight seconds to sweep it up
    ld hl,heartCell
    call signalCell
    ld a,$80 | ROSE
    ld [heartInk],a
    ld a,26
    jp tileEdit
.gem:
    ld a,d
    jp tileEdit

; HL points at the quantity. Both expiry and recycling restore the
; original attribute (including inlay bank and reflection flags).
removeDrop:
    ld a,l
    or 3
    ld d,a
    ld a,[heartSlot]
    cp d
    jr nz,.tile
    xor a
    ld [heartSlot],a
    ld a,[heartCell]
    add HIGH(floorColors)-$98
    ld h,a
    ld a,[heartCell+1]
    ld l,a
    ld a,[hl]
    or $80
    ld [heartInk],a
.tile:
    xor a
    jp tileEdit

collect:
    ; Run through the crystals to collect them. A dash has a wider sweep.
    ld a,[px]
    ld b,a
    ld a,[lastX]
    cp b
    jr nz,.moving
    ld a,[py]
    ld b,a
    ld a,[lastY]
    cp b
    jr nz,.moving
    xor a
    jr .radius
.moving:
    ld a,[dashTime]
    and a
    ld a,23
    jr nz,.radius
    ld a,[favor]
    cp MAGNET
    ld a,11
    jr nz,.radius
    ld a,18
.radius:
    ld [reach],a
    ld hl,drops
.loop:
    ld a,[hl]
    and a
    jr z,.next
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    dec l
    dec l
    ld a,[px]
    ld d,a
    ld a,[py]
    ld e,a
    call range
    ld e,a
    ld a,[reach]
    cp e
    jr c,.age
    jr z,.age
    ld a,[hl]
    ld [tally],a
    ; One light at the most recent cell. Stacks still pay out in full.
    ld a,b
    ld [takenX],a
    ld a,c
    ld [takenY],a
    ld a,9
    ld [takenTicks],a
    xor a
    ld [hl],a
    push hl
    ld a,l
    or 3
    ld d,a
    ld a,[heartSlot]
    cp d
    call z,collectHeart
    call removeDrop
.stack:
    call pickup
    ld hl,tally
    dec [hl]
    jr nz,.stack
    pop hl
    jr .next
.age:
    ld a,[time]
    and 1
    jr nz,.next
    inc l
    inc l
    inc l
    dec [hl]
    ld a,[hl]
    dec l
    dec l
    dec l
    and a
    jr nz,.next
    ld [hl],a
    push hl
    call removeDrop
    pop hl
.next:
    ld a,l
    add 4
    ld l,a
    cp DROPS*4
    jr c,.loop
    ret

collectHeart:
    ; A scheduled heal may already have filled this heart at the bell.
    ; Leave wasHit set. All crystals still charge Nova exactly once.
    ld a,[heart]
    cp HEARTS
    ret nc
    inc a
    ld [heart],a
    ret

pickup:
    ld hl,stars
    ld a,[hl]
    add 1
    daa
    ld [hl+],a
    ld a,[hl]
    adc 0
    daa
    ld [hl],a
    jr nc,.xpCounted
    ld a,$99
    ld [hl-],a
    ld [hl],a
.xpCounted:
    ; Crystals keep filling both gauges in a duel. No trickle of points
    ; for extending a boss fight, even on the actual knockout tick.
    ld a,[noLoot]
    and a
    jr nz,.refill
    ld a,[surge]
    and a
    ld a,$01
    jr z,.credit
    ld a,$02
.credit:
    call points
.refill:
    ld a,[novaWait]
    sub 12
    jr nc,.store
    xor a
.store:
    ld [novaWait],a
    ld hl,xp
    inc [hl]
    ld a,[hl]
    cp 6
    jp c,pickupSound
    xor a
    ld [hl],a
    ld [novaWait],a
    ld [fireWait],a
    ld a,[wave]
    cp CHAMPIONSHIP
    ld a,HASTE
    jr c,.boost
    ld a,FINAL_HASTE
.boost:
    ld b,a
    ld a,[favor]
    cp LONG_SURGE
    ld a,b
    jr nz,.storeBoost
    add 60
.storeBoost:
    ld [surge],a
    ld a,20
    ld [proc],a
    jp surgeSound

; BC are the center coordinates, A selects kill, dash or impact feedback.
addSpark:
    ld e,a
    ld a,[sparkNext]
    ld d,a
    add 4
    and SPARKS*4-1
    ASSERT SPARKS == 4
    cp TRIPLE_SPARKS*4
    jr nz,.next
    ; Only MAX trades the fourth decorative slot for an attacker.
    ; Every attempt starts with a cleared queue and a fixed loadout.
    ld a,[mongo]
    cp 2
    ld a,TRIPLE_SPARKS*4
    jr c,.next
    xor a
.next:
    ld [sparkNext],a
    ld a,d
    add LOW(spark)
    ld l,a
    ld h,HIGH(spark)
    ld [hl],8
    inc l
    ld [hl],b
    inc l
    ld [hl],c
    inc l
    ld [hl],e
    ret

ASSERT HIGH(rockets) == HIGH(rockets+SHOTS*4)
ASSERT HIGH(spark) == HIGH(spark+SPARKS*4)
