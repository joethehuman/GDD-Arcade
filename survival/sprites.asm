; Reserve the two 16x16 silhouettes and all dangerous actors first. Only
; optional sparks and magic can be suppressed by a full scanline. An 8x8
; object on every row of an actor's box counts, even over transparent pixels.
draw:
    xor a
    ld [oamPos],a
    ld hl,traffic
    ld de,lines
    ld bc,144
    call copy
    call donut
    call drawBoss
    call drawHerd
    call showAim
    call showPals
    ld a,[bossDown]
    and a
    jr nz,.victory
    call showMissiles
.victory:
    call showBlast
    call showSparks
    call showInlay
    ld a,[oamPos]
    ld l,a
    ld h,HIGH(shadow)
    cp 160
    jp nc,hud
.hide:
    ld [hl],0
    ld a,l
    add 4
    ld l,a
    cp 160
    jr c,.hide
    jp hud
; The main ring still fits at peak load. Secondary glints use leftover slots.
ASSERT 4+4+MOBS+1+2+SHOTS+8+SPARKS <= 40

; A guaranteed 8x8 object centered on BC. D is a tile, E is its OBJ ramp,
; facing and bank. Preserve BCDE.
put:
    ld a,[oamPos]
    ld l,a
    ld h,HIGH(shadow)
    ld a,c
    add 12
    ld [hl+],a
    ld a,b
    add 4
    ld [hl+],a
    ld [hl],d
    inc l
    ld [hl],e
    inc l
    ld a,l
    ld [oamPos],a
    ret

optional:
    ld a,[oamPos]
    cp 160
    ret nc
    ld a,b
    cp 160
    ret nc
    ld a,c
    sub 12
    cp 120
    ret nc
    add 8
    ld l,a
    ld h,HIGH(lines)
    REPT 8
        ld a,[hl+]
        cp 10
        ret nc
    ENDR
    REPT 8
        dec l
        inc [hl]
    ENDR
    jr put

; BC center, D first tile. E and A are the top and bottom attributes.
large:
    ld [attr],a
    ld a,c
    sub 8
    ld l,a
    ld h,HIGH(lines)
    REPT 16
        inc [hl]
        inc [hl]
        inc l
    ENDR
    ld a,b
    sub 4
    ld b,a
    ld a,c
    sub 4
    ld c,a
    call .row
    inc d
    ld a,[attr]
    ld e,a
    ld a,c
    add 8
    ld c,a
.row:
    bit 5,e
    jr z,.first
    inc d
.first:
    call put
    ld a,b
    add 8
    ld b,a
    inc d
    bit 5,e
    jr z,.second
    dec d
    dec d
.second:
    call put
    bit 5,e
    jr z,.back
    inc d
.back:
    ld a,b
    sub 8
    ld b,a
    ret

donut:
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    ld e,9
    ld d,80
    ld a,[facing]
    bit 1,a
    jr z,.right
    set 5,e
    jr .phase
.right:
    bit 0,a
    jr nz,.phase
    ld d,88
    bit 2,a
    jr nz,.phase
    ld d,96
.phase:
    ld a,[stride]
    bit 3,a
    jr z,.color
    ld a,d
    add 4
    ld d,a
.color:
    ; Keep the silhouette solid. Differentiate hit protection, dash and
    ; double-score play without repeatedly making Donut disappear.
    ld a,[hurt]
    cp 77
    ld a,32
    jr nc,.tint
    ld a,[dashTime]
    and a
    ld a,16
    jr nz,.tint
    ld a,[hurt]
    and a
    ld a,48
    jr nz,.tint
    ld a,[invincible]
    and a
    ld a,16
    jr nz,.tint
    ld a,[surge]
    and a
    jr z,.tint
    ld a,64
.tint:
    ld [heroRamp],a
    ld a,e
    dec a
    jp large

drawBoss:
    ld a,[boss]
    and a
    jr nz,.visible
    ld a,[curtain]
    cp 15
    ret c
.visible:
    ld a,[bx]
    ld b,a
    ld a,[by]
    ld c,a
    ld d,28
    ld e,12
    ld a,[wave]
    cp KEEPER
    jr nz,.track
    ld a,[guardFace]
    cp 2
    ld d,104
    jr z,.pose
    ld d,120
    jr nc,.pose
    ld d,60
    and a
    jr z,.pose
    jr .left
.track:
    cp FINAL
    jr nz,.direction
    ld d,44
.direction:
    ld a,[bossState]
    and a
    jr nz,.locked
    ld a,[bossDown]
    and a
    jr z,.chase
.locked:
    ld a,[rushX]
    bit 7,a
    jr z,.pose
    jr .left
.chase:
    ld a,[px]
    cp b
    jr nc,.pose
.left:
    set 5,e
.pose:
    ld a,[bossDown]
    and a
    jr z,.live
    ld a,[curtain]
    and 4
    jr z,.broken
    ld a,e
    or 2
    ld e,a
.broken:
    ld a,12
    add d
    ld d,a
    jr .draw
.live:
    ld a,[bossState]
    cp 3
    ld a,12
    jr nc,.apply
    ld a,[bossState]
    cp 1
    ld a,8
    jr z,.apply
    ld a,[time]
    rrca
    and 4
.apply:
    add d
    ld d,a
    ld a,[boss+5]
    and a
    jr nz,.flash
    ld a,[bossState]
    cp 1
    jr nz,.draw
    ld a,[time]
    and 15
    cp 5
    jr nc,.draw
.flash:
    inc e
.draw:
    ld a,e
    jp large

showAim:
    ld a,[bossState]
    cp 3
    jr z,.stunned
    cp 1
    ret nz
    ; First reserve a tell outside both bodies, including a point-blank
    ; lock. The exact target is an OBJ and three guide ticks are BG marks.
    call .above
    ld d,16
    ld a,[wave]
    cp FINAL
    jr nz,.alarm
    inc d
.alarm:
    call .separate
    ld e,12
    call optional
    ld hl,marks
    ld d,8
    ld e,12
    ld b,[hl]
    inc hl
    ld c,[hl]
    jp optional
.above:
    ld a,[bx]
    ld b,a
    ld a,[by]
    cp 26
    jr c,.below
    sub 14
    jr .center
.below:
    add 14
.center:
    ld c,a
    ret
.stunned:
    call .above
    ld a,[wave]
    cp KEEPER
    jr nz,.star
    ld a,[guardFace]
    cp 2
    jr z,.top
    jr nc,.bottom
    ld a,[by]
    ld c,a
    ld a,[guardFace]
    and a
    ld a,b
    jr nz,.right
    sub 14
    jr c,.leftEdge
    cp 4
    jr nc,.x
.leftEdge:
    ld a,4
    jr .x
.right:
    add 14
    cp 156
    jr c,.x
    ld a,155
.x:
    ld b,a
    jr .star
.top:
    ld a,[by]
    sub 14
    cp 12
    jr nc,.y
    ld a,12
    jr .y
.bottom:
    ld a,[by]
    add 14
    cp 132
    jr c,.y
    ld a,131
.y:
    ld c,a
.star:
    call .separate
    ld d,21
    ld e,12
    jp optional

; Keep the small badge clear of Donut's 16px silhouette. Offset along
; the open edge of the shield, never move the actual target reticle.
.separate:
    ld a,[px]
    sub b
    add 11
    cp 23
    jr nc,.pack
    ld a,[py]
    sub c
    add 11
    cp 23
    jr c,.move
.pack:
    ; A guard directly in front of a small badge would hide it.
    push de
    ld a,b
    ld [tempX],a
    ld a,c
    ld [tempY],a
    ld a,BOSS_SLOT
    ld [entity],a
    call occupied
    pop de
    ret nc
.move:
    ld a,[wave]
    cp KEEPER
    jr nz,.side
    ld a,[bossState]
    cp 3
    jr nz,.side
    ld a,[guardFace]
    cp 2
    jr nc,.side
    ld a,c
    call .offset
    ld c,a
    ret
.side:
    ld a,b
    call .offset
    ld b,a
    ret
.offset:
    cp 72
    jr nc,.negative
    add 23
    ret
.negative:
    sub 23
    ret

drawHerd:
    ld hl,enemies
.loop:
    ld a,l
    ld [entity],a
    ld a,[hl]
    and a
    jr z,.next
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    inc l
    ld a,[hl+]
    ld e,10
    ld d,18
    and a
    jr nz,.bat
    ld a,[px]
    cp b
    jr nc,.anim
    set 5,e
    jr .anim
.bat:
    ld d,19
    ld e,15
    cp 1
    jr z,.anim
    cp RUNNER
    jr nz,.armor
    ld e,14
    ld a,[runnerDir]
    bit 7,a
    jr z,.running
    set 5,e
.running:
    ld a,[runnerWind]
    and a
    ld d,26
    jr z,.stride
    ld d,20
    cp 10
    jr nc,.pose
    ld d,25
    jr .pose
.stride:
    ld a,[time]
    and 4
    jr z,.pose
    inc d
    jr .pose
.armor:
    ld d,14
    ld e,12
.anim:
    ld a,[time]
    add l
    bit 3,a
    jr z,.pose
    ld a,d
    cp 14
    jr nz,.alt
    inc d
    jr .pose
.alt:
    sub 7
    ld d,a
.pose:
    inc l
    ld a,[hl]
    and a
    jr z,.draw
    ld a,e
    and 32
    or 13
    ld e,a
.draw:
    call put
.next:
    ld a,[entity]
    add MOB_SIZE
    ld l,a
    ld h,HIGH(enemies)
    cp BOSS_SLOT
    jp c,.loop
    ret

showPals:
    ld a,[mongo]
    and a
    ret z
    ld hl,pals
    call .draw
    ld a,[mongo]
    cp 2
    ret c
    ld hl,pals+2
.draw:
    ld b,[hl]
    inc hl
    ld c,[hl]
    ld e,11
    ld d,142
    ld a,[time]
    bit 2,a
    jr z,.dir
    inc d
.dir:
    ld a,[py]
    cp c
    jr nc,.show
    set 5,e
.show:
    jp optional

showMissiles:
    ld hl,rockets
.loop:
    ld a,l
    ld [slot],a
    ld a,[hl]
    and a
    jr z,.next
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    ld a,[time]
    rrca
    and 1
    ld d,a
    ld e,14
    ld a,[surge]
    and a
    jr z,.draw
    ld e,9
.draw:
    call optional
.next:
    ld a,[slot]
    add 4
    ld l,a
    ld h,HIGH(rockets)
    cp LOW(rockets+SHOTS*4)
    jr c,.loop
    ret

showInlay:
    ld hl,BlastInlay
    ld a,1
    jr showRing
showBlast:
    ld hl,BlastVectors
    xor a
showRing:
    ld [stamp],a
    ld a,[blastStep]
    cp 2
    ret c
    sub 2
    swap a
    ld e,a
    ld d,0
    add hl,de
    ld a,8
    ld [ringIndex],a
.loop:
    ld a,[blastX]
    add [hl]
    ld b,a
    inc hl
    ld a,[blastY]
    add [hl]
    ld c,a
    inc hl
    push hl
    ld e,14
    ld a,[blastPower]
    cp 5
    jr z,.big
    ld e,15
.big:
    ld a,[stamp]
    and a
    ld d,0
    jr nz,.place
    ld a,[time]
    and 1
    add 2
    ld d,a
.place:
    call optional
    pop hl
    ld a,[ringIndex]
    dec a
    ld [ringIndex],a
    jr nz,.loop
    ret

showSparks:
    ld hl,spark
.loop:
    ld a,l
    ld [slot],a
    ld a,[hl]
    and a
    jr z,.next
    dec [hl]
    ld d,[hl]
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    inc l
    ld a,[hl]
    cp 1
    jr z,.dash
    ld e,9
    and a
    jr z,.flash
    ld e,12
.flash:
    ld a,d
    cp 4
    ld d,6
    jr nc,.draw
    inc d
    jr .draw
.dash:
    ld e,15
    ld a,d
    cp 4
    ld d,4
    jr nc,.draw
    inc d
.draw:
    call optional
.next:
    ld a,[slot]
    add 4
    ld l,a
    ld h,HIGH(spark)
    cp LOW(spark+SPARKS*4)
    jr c,.loop
    ret
