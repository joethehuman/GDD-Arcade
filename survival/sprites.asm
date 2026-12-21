; Reserve the two 16x16 silhouettes and all dangerous actors first. Only
; optional sparks and magic can be suppressed by a full scanline. An 8x8
; object on every row of an actor's box counts, even over transparent pixels.
draw:
    xor a
    ld [oamPos],a
    ld hl,traffic
    ld de,lines
    ; Both row tables are page aligned. Copy eight counters per trip
    ; to leave time for all three target searches on a crowded frame.
    ASSERT LOW(traffic) == 0 && LOW(lines) == 0
    ld b,144/8
.rows:
    REPT 8
        ld a,[hl+]
        ld [de],a
        inc e
    ENDR
    dec b
    jr nz,.rows
    call donut
    call drawBoss
    call drawHerd
    call showCrest
    call showAim
    ld a,[bossDown]
    and a
    jr nz,.victory
    call showMissiles
.victory:
    call showPals
    call showBlast
    call showSparks
    call surgeGlints
    call takenGlint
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
ASSERT 4+4+MOBS+1+1+SHOTS+8+SPARKS <= 40
ASSERT 4+4+MOBS+1+TRIPLICATE+SHOTS+8+TRIPLE_SPARKS <= 40
; The lone hunter replaces every mob. Its four marks and three
; thorns are mutually exclusive. Reserve the larger set here.
ASSERT 4+9+4+1+TRIPLICATE+SHOTS+8+TRIPLE_SPARKS <= 40

; A guaranteed 8x8 object centered on BC. D is a tile, E is its OBJ ramp,
; facing and bank. Preserve BCDE.
put:
    ld a,[oamPos]
    ld l,a
    ld h,HIGH(shadow)
    add 4
    ld [oamPos],a
.at:
    ld a,c
    add 12
    ld [hl+],a
    ld a,b
    add 4
    ld [hl+],a
    ld [hl],d
    inc l
    ld [hl],e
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
.reserve:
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
    ld a,[dashTime]
    and a
    ld a,[dashDir]
    jr nz,.heading
    ld a,[facing]
.heading:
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
    ld a,[dashTime]
    and a
    jr z,.walk
    ; Poses 240, 244, 248. The heading stays locked for the dash.
    ld a,d
    sub 80
    srl a
    add 240
    ld d,a
    jr .color
.walk:
    ; Keep the two planted poses and put a passing foot between them.
    ld a,[stride]
    and 12
    jr z,.color
    cp 8
    ld a,d
    jr z,.step
    add 216-80
    ld d,a
    ld a,[stride]
    bit 3,a
    jr z,.color
    ld a,d
.step:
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
    cp 5
    ret c
    cp 22
    jp c,scatter
.visible:
    ld a,[bx]
    ld b,a
    ld a,[by]
    ld c,a
    ld d,28
    ld e,12
    ld a,[wave]
    cp FINAL
    jp z,drawHunter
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
    cp CHAMPIONSHIP
    jr nz,.direction
    ld d,44
.direction:
    ld a,[bossState]
    and a
    jr z,.chase
    ld a,[aimFixed]
    and a
    jr z,.chase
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
    inc a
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
    jr z,.apply
    ; The visor stays shut through the whole sequence. The cracked
    ; panel means 3× is live.
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.brace
    ld a,[bossState]
    and a
    ld a,8
    jr nz,.apply
.brace:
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
    ld a,[aimFixed]
    and a
    jr nz,.flash            ; solid flash when the heading is fixed
    ld a,[bossDelay]
    and 15
    cp 5
    jr nc,.draw
.flash:
    inc e
.draw:
    ; Keep each silhouette in two materials until its warm hit flash.
    ; The original Dozer has a green driver and a red wheel. The arena
    ; rematch has blue treads. The Keeper has a copper helm and plate.
    ld a,e
    and 7
    cp 4
    jr nz,.plain
    ld a,[wave]
    cp DOZER
    jr z,.driver
    ld a,e
    or 3
    jp large
.driver:
    ld a,e
    res 2,e
    set 1,e
    jp large
.plain:
    ld a,e
    jp large

; The winning hit uses the existing 28 ticks. Separate the machine into
; four pieces, fall under gravity, then reduce each piece to an ember.
; Bias the burst back into the arena at a wall. Use the scanline guard
; for each flying piece, even when the champion dies on a packed row.
scatter:
    ld a,[curtain]
    ld b,a
    ld a,22
    sub b
    ld e,a
    ld d,0
    ld a,[bx]
    call .bias
    ld [tempX],a
    ld a,[by]
    add 8
    call .bias
    sub 8
    ld [tempY],a
    ld a,e
    dec a
    add a
    add a
    ld l,a
    ld h,0
    add hl,hl
    ld de,.arc
    add hl,de
    ld a,4
    ld [ringIndex],a
.piece:
    ld a,[tempX]
    add [hl]
    ld b,a
    inc hl
    ld a,[tempY]
    add [hl]
    ld c,a
    inc hl
    push hl
    ld e,13
    ld a,[curtain]
    cp 10
    ld d,138
    jr c,.show
    cp 16
    ld d,137
    jr c,.show
    ld a,[ringIndex]
    and 1
    add 136
    ld d,a
    ld a,[wave]
    cp FINAL
    jr nz,.old
    ld d,BLADE_TILE
    ld e,5
    jr .show
.old:
    cp KEEPER
    jr nz,.machine
    ld a,d
    cp 136
    jr nz,.show
    ld d,141
    ld e,15
    jr .show
.machine:
    ld e,12
.show:
    call optional
    pop hl
    ld a,[ringIndex]
    dec a
    ld [ringIndex],a
    jr nz,.piece
    ret
.bias:
    cp 30
    jr c,.plus
    cp 130
    ret c
    sub e
    ret
.plus:
    add e
    ret
.arc:
    FOR frame, 1, 18
        DEF fall = frame * frame / 12
        db -4-frame, -4-frame+fall, 4+frame, -4-frame/2+fall
        db -4-frame/2, 4+fall, 4+frame, 4-frame/2+fall
        PURGE fall
    ENDR

showAim:
    ld a,[bossState]
    cp 3
    jr z,.stunned
    cp 1
    ret nz
    ld a,[wave]
    cp FINAL
    ret z ; the four ground marks already show the attack
    ; Indicate the incoming attack over the boss. Leave the floor clear.
    call .above
    ld d,16
    ld e,12
    ld a,[wave]
    cp CHAMPIONSHIP
    jr nz,.alarm
    inc d
    ld a,[rushIndex]
    and a
    jr z,.alarm
    ld d,8                  ; three bars on the last shield
    dec a
    jr nz,.alarm
    ld d,36                 ; two bars on the second shield
    res 3,e
.alarm:
    call .separate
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
    cp FINAL
    jr nz,.classic
    ld a,[by]
    cp 28
    jr nc,.cap
    add 32
.cap:
    sub 16
    ld c,a
    jr .star
.classic:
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
    ld d,23
    ld e,12
    ld a,[time]
    and 8
    jp z,optional
    inc e
    jp optional

; Keep the small badge clear of Donut's 16px silhouette. Offset along
; the open edge so the star still points to the rear of the shield.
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
    ; A Knight directly in front of a small badge would hide it.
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

; Hunt and duel are disjoint. A crest takes the reserved aim slot,
; following the actor even through a hit flash. Keep the HUD clear.
showCrest:
    ld a,[objective]
    cp HUNT
    ret nz
    ld a,[enemies]
    and a
    ret z
    ld a,[enemies+1]
    ld b,a
    ld a,[enemies+2]
    cp 20
    jr nc,.above
    add 16
.above:
    sub 8
    ld c,a
    ld d,61
    ld e,1
    jp optional

drawHerd:
    ld hl,enemies
.loop:
    ld a,l
    ld [entity],a
    ld a,[hl]
    and a
    jp z,.next
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    inc l
    ld a,[hl+]
    ld e,10
    ld d,18
    and a
    jr nz,.vespa
    ld a,[px]
    cp b
    jr nc,.anim
    set 5,e
    jr .anim
.vespa:
    ld d,19
    ld e,15
    cp 1
    jr nz,.ground
    ; Wing pair, passing sweep, downstroke, sweep. Offset adjacent wasps.
    ld a,[time]
    add l
    and 12
    jr z,.pose
    cp 8
    ld d,12
    jr z,.pose
    ld d,76
    jr .pose
.ground:
    cp QUILL
    jr nz,.old
    push hl
    ld hl,quillPose
    call courtHunt
    pop hl
    jr .injury
.old:
    cp RUNNER
    jr nz,.armor
    ld e,15                 ; navy suit and pale hands, independent of spell ink
    ld a,[runnerDir]
    bit 7,a
    jr z,.running
    set 5,e
.running:
    ld a,[runnerRest]
    and a
    ld d,22
    jr nz,.pose
    ld a,[runnerWind]
    and a
    ld d,26
    jr z,.stride
    ld d,22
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
    ld a,[time]
    add l
    and 12
    cp 12
    jr nz,.anim
    ld d,77
    jr .pose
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
    ; Keep the chosen facing, palette and hit flash through the entrance.
    push hl
    ld a,[entity]
    REPT 3
        rrca
    ENDR
    add LOW(entryTicks)
    ld l,a
    ld h,HIGH(entryTicks)
    ld a,[hl]
    and a
    jr z,.regular
    dec [hl]
    pop hl
    dec l
    ld a,[hl+]
    add 252
    ld d,a
    jr .injury
.regular:
    pop hl
.injury:
    inc l
    ld a,[hl]
    and a
    jr z,.draw
    ; Retain the texture bank through the injury flash. The new
    ; orange raptor blinks red, other actors keep their warm flash.
    bit 3,e
    ld a,e
    jr z,.red
    and 32
    or 13
    jr .blink
.red:
    and 32
    or 4
.blink:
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
    ld d,142
    ld a,[time]
    bit 2,a
    jr z,.ready
    inc d
.ready:
    ld hl,pals
    call .draw
    ld a,[mongo]
    cp 2
    ret c
    ld hl,pals+2
    call .draw
    ld hl,pals+4
.draw:
    ld b,[hl]
    inc hl
    ld c,[hl]
    ld e,11                 ; all three use the original bank-1 atlas pair
    ld a,[orbitY]
    cp c
    jr nc,.show
    set 5,e
.show:
    ; A boss can completely cover a raptor inside its silhouette.
    ; At MAX bring that one Mongo forward through the crossing.
    ; Reserve its rows AFTER every threat, cue and shot as usual.
    ld a,[boss]
    and a
    jp z,optional
    ld a,[mongo]
    cp 2
    jp c,optional
    ld a,[bx]
    sub b
    add 8
    cp 17
    jp nc,optional
    ld a,[by]
    sub c
    add 8
    cp 17
    jp nc,optional
    ld a,[oamPos]
    push af
    call optional
    ld hl,oamPos
    pop af
    cp [hl]
    ret z
    ; Leave the usual order intact when another enemy, mark, thorn or
    ; missile shares the 8x8 box. Only the boss may move behind Mongo.
    push de
    ld e,a
    ld hl,shadow + (4+4)*4
    ld a,[wave]
    cp FINAL
    jr nz,.check
    ld l,(4+9)*4
.check:
    ld a,e
    cp l
    jr z,.front
    ld a,[hl+]
    sub 12-7
    sub c
    cp 15
    jr nc,.next
    ld a,[hl]
    add 7-4
    sub b
    cp 15
    jr nc,.next
    pop de
    ret
.next:
    inc l
    inc l
    inc l
    jr .check
.front:
    ; Insert just behind Donut. Preserve the order, count and positions
    ; of the entire boss, its warnings and all other actors.
    dec a
    ld l,a
    ld h,HIGH(shadow)
    add 4
    ld e,a
    ld d,h
.shift:
    REPT 4
        ld a,[hl-]
        ld [de],a
        dec e
    ENDR
    ld a,l
    cp 4*4-1
    jr nz,.shift
    inc l
    pop de
    jp put.at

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
    ; Point the bright tip along the longest axis to the current
    ; target. A close diagonal uses both flip bits, still one object.
    inc l
    ld l,[hl]
    ld h,HIGH(enemies)
    inc l
    ld e,14
    ld a,[surge]
    and a
    jr z,.angle
    ; A Surge bolt stays amber through a dash, hit or grace period.
    ; Use the pickup glint ramp instead of borrowing Donut's coat.
    ld e,13
.angle:
    ld a,[hl+]
    sub b
    jr nc,.x
    set 5,e
    cpl
    inc a
.x:
    ld d,a
    ld a,[hl]
    sub c
    jr nc,.y
    set 6,e
    cpl
    inc a
.y:
    ld l,a
    srl a
    cp d
    jr nc,.vertical
    srl d
    ld a,l
    cp d
    ld d,0
    jr c,.draw
    ld d,13
    jr .draw
.vertical:
    ld d,1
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

; Two gold glints rise from the tiara on the sixth pickup. This
; acknowledgement has lower priority than threats, allies and impacts.
surgeGlints:
    ld a,[proc]
    and a
    ret z
    ld d,79
    cp 13
    jr nc,.rise
    ld d,9
    cp 6
    jr nc,.rise
    ld d,10
.rise:
    srl a
    add -16
    ld c,a
    ld a,[py]
    add c
    ld c,a
    ld a,[px]
    sub 10
    ld b,a
    ld e,13
    call optional
    ld a,b
    add 20
    ld b,a
    jp optional

; A crystal leaves a short rising pin of light at the collection point.
; Turn it toward the floor on the top row. Give the sixth to the tiara.
takenGlint:
    ld hl,takenTicks
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ld a,[proc]
    cp 12
    ret nc
    ld a,[hl]
    ld d,255
    cp 6
    jr nc,.rise
    ld d,9
    cp 3
    jr nc,.rise
    ld d,10
.rise:
    ld c,a
    ld a,[takenY]
    cp 20
    jr c,.down
    add c
    sub 8
    jr .light
.down:
    sub c
    add 8
.light:
    ld c,a
    ld a,[takenX]
    ld b,a
    ld e,13
    jp optional

showInlay:
    ; Inside the first sixteen pixels only the advancing edge is
    ; visible. Reserve the air around the crown and approaching foes.
    ld a,[blastStep]
    cp 6
    ret c
    ld hl,BlastInlay
    ld a,1
    jr showRing
showBlast:
    ld a,[blastStep]
    cp 2
    ret c
    ld a,[blastX]
    ld [tempX],a
    ld a,[blastY]
    ld [tempY],a
    ld a,[bossDown]
    and a
    jr z,.start
    ; Only after the fight is over, turn a wall impact inward so
    ; most of the farewell ring stays on screen even in a corner.
    ld a,[blastStep]
    ld b,a
    add a
    add b
    inc a
    ld b,a
    ld a,159
    sub b
    ld c,a
    ld a,[tempX]
    call .clamp
    ld [tempX],a
    ld a,143
    sub b
    sub 8
    ld c,a
    ld a,b
    add 8
    ld b,a
    ld a,[tempY]
    call .clamp
    ld [tempY],a
.start:
    ld hl,BlastVectors
    xor a
    jr showRing
.clamp:
    cp b
    jr nc,.max
    ld a,b
.max:
    cp c
    ret c
    ld a,c
    ret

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
    ld a,[tempX]
    add [hl]
    ld b,a
    inc hl
    ld a,[tempY]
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
    jr z,.arc
    ld a,[blastStep]
    cp 9
    ld d,10
    jr nc,.place
    ld d,9
    jr .place
.arc:
    ld a,[ringIndex]
    dec a
    add a
    ld l,a
    ld h,0
    push de
    ld de,.facets
    ld a,[blastPower]
    cp 5
    jr z,.rim
    ld de,.dashes
.rim:
    add hl,de
    pop de
    jr z,.read
    res 3,e
.read:
    ld a,[hl+]
    ld d,a
    ld a,[hl]
    or e
    ld e,a
.place:
    call optional
    pop hl
    ld a,[ringIndex]
    dec a
    ld [ringIndex],a
    jr nz,.loop
    ret

.facets:
    ; NE, N, NW, W, SW, S, SE, E. Advance clockwise from the right.
    db 3,$40, 24,$40, 3,$60, 2,$20
    db 3,$20, 24,0,   3,0,   2,0
.dashes:
    db 92,$40, 93,$40, 92,$60, 91,$20
    db 92,$20, 93,0,   92,0,   91,0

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
    srl a
    ld l,a
    ld h,0
    ld a,e
    ld de,.burst
    add hl,de
    ld d,[hl]
    ld e,a
    jr .draw
.burst:
    db 78,7,6,79
.dash:
    ld e,15
    ld a,d
    cp 4
    ld d,5
    jr c,.draw
    ld a,[dashDir]
    cp 4
    ld d,4
    jr c,.draw
    ld d,140
    jr z,.draw
    cp 8
    jr z,.draw
    ld d,139
    cp 5
    jr z,.draw
    cp 10
    jr z,.draw
    set 5,e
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

; The 24px hunter appears alone. At most two Donut objects and three
; hunter objects share a line before warnings. Submit every hazard
; before optional effects, even during Nova and Dash Blast.
drawHunter:
    ld a,[hunterPose]
    ld e,2
    ld hl,bossDown
    bit 0,[hl]
    jr z,.live
    ld a,5
    jr .warm
.live:
    ld hl,boss+5
    bit 2,[hl]
    jr z,.body
.warm:
    ld e,5
.body:
    ld d,a
    add a
    add a
    add a
    add d
    add SCYTHE_TILE
    ld d,a
    ld a,b
    sub 8
    ld b,a
    ld a,c
    sub 12
    ld l,a
    ld h,HIGH(lines)
    ld a,24
.count:
    inc [hl]
    inc [hl]
    inc [hl]
    inc l
    dec a
    jr nz,.count
    ld a,c
    sub 8
    ld c,a
    ; Red hooks around a green face warn that another mark follows
    ; this landing. The open sternum glows before a three-blade fan.
    ld a,[hunterEcho]
    cp 1
    jr nz,.first
    ld e,4
.first:
    call .row
    ld a,[bossState]
    cp FAN
    jr nz,.middle
    ld e,5
.middle:
    call .row
    ld a,[boss+5]
    bit 2,a
    ld e,2
    jr z,.feet
    ld e,5
.feet:
    call .row
    ld a,[bossState]
    cp MARK
    jr z,.mark
    cp LEAP
    jr z,.mark
    cp SLASH
    jr z,.mark
    cp FAN
    jr z,.shots
    cp VOLLEY
    ret nz
.shots:
    ld hl,thorns
.loop:
    ld a,[hl]
    and a
    jr z,.next
    push hl
    inc l
    ld b,[hl]
    inc l
    ld c,[hl]
    ld e,4
    ld d,THORN_TILE
    ld a,[bossState]
    cp FAN
    jr nz,.armed
    inc e
    ld d,BLADE_TILE
.armed:
    call optional
    pop hl
.next:
    ld a,l
    add 8
    ld l,a
    cp LOW(thorns+3*8)
    jr c,.loop
    ret
.row:
    call put
    ld a,b
    add 8
    ld b,a
    inc d
    push de
    ld a,[hunterEcho]
    cp 1
    jr nz,.face
    ld e,2
    ld a,[boss+5]
    bit 2,a
    jr z,.face
    ld e,5
.face:
    call put
    pop de
    ld a,b
    add 8
    ld b,a
    inc d
    call put
    ld a,b
    sub 16
    ld b,a
    ld a,c
    add 8
    ld c,a
    inc d
    ret
.mark:
    ld d,CUT_TILE
    ld e,4
    cp SLASH
    jr z,.corners
    ld a,[aimFixed]
    and a
    jr nz,.corners
    ld e,7
    ld d,SIGHT_TILE
.corners:
    ld a,[aimX]
    sub 12
    ld b,a
    ld a,[aimY]
    sub 12
    ld c,a
    call .pair
    set 6,e
    ld a,c
    add 24
    ld c,a
.pair:
    call .corner
    set 5,e
    ld a,b
    add 24
    ld b,a
    call .corner
    res 5,e
    ld a,b
    sub 24
    ld b,a
    ret
.corner:
    ; Fixed centers 4..156 and 12..132. The last bracket row covers
    ; y=128..135 inclusive. The bottom HUD begins at 136. All four
    ; fit before effects (17 objects, at most seven on one scanline).
    ld a,c
    sub 12
    jp optional.reserve
