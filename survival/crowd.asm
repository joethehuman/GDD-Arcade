; Spawn from alternating sides in deterministic formations. Never enter on
; top of a player, another foe, or a row with a full danger budget.
waveSpawn:
    ld hl,spawnWait
    ld a,[hl]
    and a
    jr z,spawn
    dec [hl]
    ret nz
spawn:
    ld hl,enemies
.space:
    ld a,[hl]
    and a
    jr z,.found
    ld a,l
    add MOB_SIZE
    ld l,a
    cp BOSS_SLOT
    jr c,.space
    ret
.found:
    ld a,l
    ld [entity],a
    ld hl,spawnIndex
    ld a,[hl]
    inc [hl]
    and 31
    add a
    ld e,a
    ld d,0
    ld hl,.gates
    add hl,de
    ld a,[hl+]
    ld [tempX],a
    ld b,a
    ld a,[hl]
    ld [tempY],a
    ld c,a
    ld a,[px]
    sub b
    add 47
    cp 95
    jr nc,.safe
    ld a,[py]
    sub c
    add 47
    cp 95
    ret c
.safe:
    ld a,c
    sub 4
    ld l,a
    ld h,HIGH(traffic)
    ld b,8
.scan:
    ld a,[hl+]
    cp CROWD_CAP
    ret nc
    dec b
    jr nz,.scan
    call occupied
    ret c
    ld a,[tempY]
    sub 4
    ld l,a
    ld h,HIGH(traffic)
    REPT 8
        inc [hl]
        inc l
    ENDR
    ld a,[wave]
    swap a
    ld b,a
    ld hl,typeIndex
    ld a,[hl]
    inc [hl]
    and 15
    add b
    ld e,a
    ld d,0
    ld hl,.types
    add hl,de
    ld a,[hl]
    ld c,a
    ld e,a
    ld hl,.life
    add hl,de
    ld b,[hl]
    ld a,[entity]
    ld l,a
    ld h,HIGH(enemies)
    ld [hl],b
    inc l
    ld a,[tempX]
    ld [hl+],a
    ld a,[tempY]
    ld [hl+],a
    ld [hl],c
    inc l
    ld a,[time]
    ld [hl+],a
    xor a
    ld [hl+],a
    ld [hl+],a
    ld [hl],a
    ld a,[wave]
    add a
    ld e,a
    ld d,0
    ld a,[seconds]
    cp 11
    jr nc,.initial
    inc e
.initial:
    ld hl,.pace
    add hl,de
    ld b,[hl]
    ; Short packets break up the steady trickle. The initial four enter
    ; together, then come in pairs in wave one and wider fans thereafter.
    ld a,[typeIndex]
    cp 5
    jr c,.cadence
    and 7
    jr z,.pack
    cp 1
    jr z,.pack
    cp 5
    jr nz,.cadence
    ld a,[wave]
    and a
    jr z,.cadence
.pack:
    ld b,6
.cadence:
    ld a,b
    ld [spawnWait],a
    ret
.pace: db 36,26, 23,17, 18,15
.life: db 2,1,4
.types:
    db 0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0
    db 1,0,1,0, 0,1,0,0, 1,1,0,0, 1,0,0,0
    db 2,1,0,1, 0,2,1,1, 0,0,2,1, 1,0,2,1
.gates:
    db 12,12, 147,131, 4,91, 155,52, 79,12, 33,131, 155,100, 4,33
    db 122,12, 74,131, 4,63, 155,79, 38,12, 114,131, 155,23, 4,116
    db 155,115, 4,44, 66,131, 109,12, 4,78, 155,68, 22,131, 55,12
    db 155,42, 4,104, 142,12, 93,131, 4,21, 155,91, 41,131, 86,12

; A one-pixel step may expose just one new scanline. Saturation changes the
; path of the trailing enemy, rather than making a live enemy blink out.
herd:
    ld hl,enemies
.each:
    ld a,l
    ld [entity],a
    ld a,[hl]
    and a
    jp z,.next
    inc l
    ld a,[hl+]
    ld [tempX],a
    ld a,[hl+]
    ld [tempY],a
    ld a,[hl+]
    ld e,a
    ld a,[wave]
    add a
    add a
    add e
    ld e,a
    ld d,0
    push hl
    ld hl,.speed
    add hl,de
    ld a,[hl]
    pop hl
    add [hl]
    ld [hl+],a
    push af
    call fade
    pop af
    jp nc,.next
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    ; Bats lead a moving target. Slow ghosts head directly for Donut.
    ld a,[entity]
    add 3
    ld l,a
    ld h,HIGH(enemies)
    ld a,[hl]
    cp 1
    jr nz,.track
    ld a,[moveDir]
    bit 0,a
    jr z,.west
    ld a,b
    add 16
    cp 156
    jr nc,.west
    ld b,a
.west:
    ld a,[moveDir]
    bit 1,a
    jr z,.north
    ld a,b
    sub 16
    cp 156
    jr nc,.north
    cp 4
    jr c,.north
    ld b,a
.north:
    ld a,[moveDir]
    bit 2,a
    jr z,.south
    ld a,c
    sub 16
    cp 132
    jr nc,.south
    cp 12
    jr c,.south
    ld c,a
.south:
    ld a,[moveDir]
    bit 3,a
    jr z,.track
    ld a,c
    add 16
    cp 132
    jr nc,.track
    ld c,a
.track:
    ld a,[tempX]
    sub b
    jr nc,.absX
    cpl
    inc a
.absX:
    ld d,a
    ld a,[tempY]
    sub c
    jr nc,.absY
    cpl
    inc a
.absY:
    ld e,a
    srl a
    cp d
    jr nc,.checkY
    ld a,[tempX]
    cp b
    jr nc,.less
    inc a
    jr .saveX
.less:
    dec a
.saveX:
    ld [tempX],a
.checkY:
    ld a,d
    srl a
    cp e
    jr nc,.ready
    ld a,[tempY]
    cp c
    jr nc,.up
    inc a
    jr .saveY
.up:
    dec a
.saveY:
    ld [tempY],a
.ready:
    call occupied
    jr c,.next
    ld a,[entity]
    inc a
    ld l,a
    ld h,HIGH(enemies)
    ld a,[tempX]
    ld [hl+],a
    ld a,[tempY]
    cp [hl]
    jr z,.next
    ld b,l
    jr c,.movedUp
    add 3
    ld l,a
    ld h,HIGH(traffic)
    ld a,[hl]
    cp CROWD_CAP
    jr nc,.next
    inc [hl]
    ld a,l
    sub 8
    jr .drop
.movedUp:
    sub 4
    ld l,a
    ld h,HIGH(traffic)
    ld a,[hl]
    cp CROWD_CAP
    jr nc,.next
    inc [hl]
    ld a,l
    add 8
.drop:
    ld l,a
    dec [hl]
    ld l,b
    ld h,HIGH(enemies)
    ld a,[tempY]
    ld [hl],a
.next:
    ld a,[entity]
    add MOB_SIZE
    ld l,a
    ld h,HIGH(enemies)
    cp BOSS_SLOT
    jp c,.each
    ret
.speed:
    db 91,0,0,0, 126,195,0,0, 145,212,100,0

; Test the candidate center against the other small enemies. Nearby enemies
; briefly queue at choke points instead of merging into one damaging pixel.
occupied:
    ld a,[entity]
    ld d,a
    ld a,[tempX]
    ld b,a
    ld a,[tempY]
    ld c,a
    ld hl,enemies
.loop:
    ld a,l
    cp d
    jr z,.next
    ld a,[hl]
    and a
    jr z,.next
    inc l
    ld a,b
    sub [hl]
    dec l
    add 5
    cp 11
    jr nc,.next
    inc l
    inc l
    ld a,c
    sub [hl]
    dec l
    dec l
    add 5
    cp 11
    ret c
.next:
    ld a,l
    add MOB_SIZE
    ld l,a
    cp BOSS_SLOT
    jr c,.loop
    ret

fade:
    ld a,[hl]
    and a
    jr z,.timer
    dec [hl]
.timer:
    inc l
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret

bossEnter:
    ld a,BOSS_HP
    ld [boss],a
    ld a,[px]
    cp 80
    ld a,8
    jr nc,.west
    ld a,152
.west:
    ld [bx],a
    ld a,[py]
    ld [by],a
    ld a,BOSS
    ld [boss+3],a
    ld a,55
    ld [bossDelay],a
    jp warningSound

; Chase -> lock direction and telegraph -> rush to the wall -> vulnerability.
dozer:
    ld a,[boss]
    and a
    ret z
    ld hl,boss+5
    call fade
    ld hl,bossDelay
    dec [hl]
    ld a,[bossState]
    cp 3
    jr z,.rest
    cp 2
    jp z,.rush
    cp 1
    jp z,.aim
    ld a,[hl]
    and a
    jr z,.lock
    ld a,[time]
    bit 0,a
    ret z
    ld a,[px]
    ld hl,bx
    call .approach
    ld a,[py]
    ld hl,by
.approach:
    cp [hl]
    ret z
    jr c,.lower
    inc [hl]
    ret
.lower:
    dec [hl]
    ret
.rest:
    ld a,[hl]
    and a
    ret nz
    ld [hl],45
    xor a
    ld [bossState],a
    ret
.lock:
    ld a,1
    ld [bossState],a
    ld [hl],35
    ; Freeze the target for the whole warning. Aim through its actual center
    ; instead of choosing a horizontal or vertical lane that can miss by
    ; half the screen. The marks are midpoints along that same vector.
    ld a,[px]
    ld [marks],a
    ld b,a
    ld a,[bx]
    ld c,a
    call .vector
    ld [rushDX],a
    ld a,d
    ld [rushX],a
    ld hl,marks+2
    call .positions
    ld a,[py]
    ld [marks+1],a
    ld b,a
    ld a,[by]
    ld c,a
    call .vector
    ld [rushDY],a
    ld a,d
    ld [rushY],a
    ld hl,marks+3
    call .positions
    ld a,[rushDX]
    ld b,a
    ld a,[rushDY]
    cp b
    jr nc,.major
    ld a,b
.major:
    and a
    jr nz,.ready
    ; A point-blank lock still starts a valid horizontal sweep.
    inc a
    ld [rushDX],a
.ready:
    ld [rushMajor],a
    srl a
    ld [rushErrors],a
    ld [rushErrors+1],a
    jp warningSound
.vector:
    ld a,b
    ld d,1
    sub c
    ret nc
    ld d,$ff
    cpl
    inc a
    ret
.positions:
    ld a,b
    add c
    rra
    ld [hl+],a
    inc hl
    ld d,a
    add c
    rra
    ld [hl+],a
    inc hl
    ld a,d
    add b
    rra
    ld [hl],a
    ret
.aim:
    ld a,[hl]
    and a
    ret nz
    ld a,2
    ld [bossState],a
    ld [hl],51
    call dashSound
.rush:
    ; Three separate Bresenham steps, even against a nearby wall. Keep the
    ; exact direction beyond the old target, with no homing during the rush.
    ld c,3
    ld a,[rushMajor]
    ld b,a
.segment:
    ld hl,rushErrors
    ld a,[rushDX]
    call .step
    jr c,.y
    ld a,[rushX]
    ld hl,bx
    add [hl]
    sub 8
    cp 145
    jr nc,.stop
    add 8
    ld [hl],a
.y:
    ld hl,rushErrors+1
    ld a,[rushDY]
    call .step
    jr c,.next
    ld a,[rushY]
    ld hl,by
    add [hl]
    sub 16
    cp 113
    jr nc,.stop
    add 16
    ld [hl],a
.next:
    dec c
    jr nz,.segment
    ret
.step:
    add [hl]
    jr c,.move
    ld [hl],a
    cp b
    ret c
.move:
    sub b
    ld [hl],a
    and a
    ret
.stop:
    ld a,3
    ld [bossState],a
    ld a,35
    ld [bossDelay],a
    jp sfx_hit
