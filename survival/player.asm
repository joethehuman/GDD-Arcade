; All movement is sampled at the display rate. Once a dash starts, its heading
; stays locked for eight frames. Taps just before a gauge refills are buffered.
MACRO COOL
    ld hl,\1
    ld a,[hl]
    and a
    jr z,.idle\@
    dec [hl]
.idle\@:
ENDM
clocks:
    COOL invincible
    COOL hurt
    COOL chainTime
    COOL dashWait
    COOL novaWait
    COOL fireWait
    COOL surge
    COOL dashBuffer
    COOL novaBuffer
    COOL proc
    COOL leadWait
    COOL alertWait
    ret

steer:
    ld a,[px]
    ld [lastX],a
    ld a,[py]
    ld [lastY],a
    ld a,[input_held]
    and 15
    ld e,a
    ld d,0
    ld hl,.valid
    add hl,de
    ld a,[hl]
    ld [moveDir],a
    and a
    jr z,.buttons
    ld [facing],a
.buttons:
    ld a,[input_pressed]
    bit 4,a
    jr z,.noA
    ld a,6
    ld [dashBuffer],a
.noA:
    ld a,[input_pressed]
    bit 5,a
    jr z,.noB
    ld a,6
    ld [novaBuffer],a
.noB:
    ld a,[novaBuffer]
    and a
    jr z,.tryDash
    ld a,[novaWait]
    and a
    call z,nova
.tryDash:
    ld a,[dashBuffer]
    and a
    jr z,.moving
    ld a,[dashWait]
    and a
    jr nz,.moving
    ld a,[facing]
    ; Spend A only if some part of the dash can move. The original
    ; six-frame tap is still live for a turn away from a blocked wall.
    ld e,a
    ld a,[px]
    cp 8
    jr nz,.east
    res 1,e
.east:
    cp 152
    jr nz,.north
    res 0,e
.north:
    ld a,[py]
    cp 16
    jr nz,.south
    res 2,e
.south:
    cp 128
    jr nz,.room
    res 3,e
.room:
    ld a,e
    and a
    jr z,.moving
    ; Keep the original speed along a wall for a glancing diagonal.
    ld a,[facing]
    ld [dashDir],a
    ld a,8
    ld [dashTime],a
    ld a,[favor]
    cp QUICK_DASH
    ld a,64
    jr nz,.cooldown
    ld a,48
.cooldown:
    ld [dashWait],a
    ; Dash Blast keeps the landing protected through its last ring.
    ld a,[impact]
    and a
    ld b,16
    jr z,.protect
    ld b,20
.protect:
    ld a,[invincible]
    cp b
    jr nc,.already
    ld a,b
    ld [invincible],a
.already:
    xor a
    ld [dashBuffer],a
    call dashSound
.moving:
    ld a,[dashTime]
    and a
    jr z,.foot
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    ld a,1
    call addSpark
    ld a,[dashDir]
    ld e,a
    call .diagonal
    ld d,3
    jr nz,.go
    inc d
    jr .go
.foot:
    ld a,[moveDir]
    and a
    jr nz,.step
    ld [stride],a
    ret
.step:
    ld e,a
    ld hl,stride
    inc [hl]
    call .diagonal
    ld d,1
    jr nz,.go
    ; 11 px every eight frames, near the diagonal's 11.31.
    ld a,[time]
    and 7
    cp 6
    jr nc,.go
    bit 0,a
    jr z,.go
    inc d
.go:
    ld a,[px]
    bit 0,e
    jr z,.left
    add d
    cp 153
    jr c,.x
    ld a,152
.left:
    bit 1,e
    jr z,.x
    sub d
    cp 8
    jr nc,.x
    ld a,8
.x:
    ld [px],a
    ld a,[py]
    bit 2,e
    jr z,.down
    sub d
    cp 16
    jr nc,.y
    ld a,16
.down:
    bit 3,e
    jr z,.y
    add d
    cp 129
    jr c,.y
    ld a,128
.y:
    ld [py],a
    ld hl,dashTime
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret nz
    ld a,[impact]
    and a
    ret z
    ld a,[blastStep]
    and a
    ret nz                 ; Never interrupt an active full-size Nova.
    ld a,[impact]
    cp 2
    ld b,7
    ld c,2
    jr c,launch
    ld b,10
    ld c,4
    jr launch
.diagonal:
    ld a,e
    and 3
    ret z
    ld a,e
    and 12
    ret
.valid:
    db 0,1,2,0,4,5,6,4,8,9,10,8,0,1,2,0

nova:
    xor a
    ld [novaBuffer],a
    ld a,240
    ld [novaWait],a
    ld a,[invincible]
    cp 16
    jr nc,.safe
    ld a,16
    ld [invincible],a
.safe:
    ld b,NOVA_STEPS
    ld c,5
launch:
    ld a,b
    ld [blastSize],a
    ld a,c
    ld [blastPower],a
    ld a,[px]
    ld [blastX],a
    ld a,[py]
    ld [blastY],a
    xor a
    ld [blastChain],a
    inc a
    ld [blastStep],a
    ld hl,blastStamp
    inc [hl]
    jr nz,.sweep
    inc [hl]
.sweep:
    jp blastSound

; One 64-tick orbit. The two clockwork copies are 21 steps ahead and
; behind (118/124/118 degrees). Keep the complete MAX ring on the floor,
; moving the center in from each rail. Both drawing and bites read pals.
friendPos:
    ld a,[mongo]
    and a
    ret z
    cp 2
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    jr c,.start
    ld a,b
    cp 24
    jr nc,.east
    ld b,24
.east:
    cp 137
    jr c,.north
    ld b,136
.north:
    ld a,c
    cp 32
    jr nc,.south
    ld c,32
.south:
    cp 112
    jr c,.start
    ld c,111
.start:
    ld a,c
    ld [orbitY],a
    ld de,pals
    ld a,[time]
    call .pair
    ld a,[mongo]
    cp 2
    ret c
    ld a,[time]
    add 21
    call .pair
    ld a,[time]
    sub 21
.pair:
    and 63
    add a
    add LOW(Orbit)
    ld l,a
    ld a,HIGH(Orbit)
    adc 0
    ld h,a
    ld a,[hl+]
    add b
    ld [de],a
    inc de
    ld a,[hl]
    add c
    ld [de],a
    inc de
    ret

; Donut is a 16x16 silhouette with a narrow body. The crown, tail and open
; corners do not hurt. Use a clipped rectangle for the smaller enemies, and
; widen by four pixels in both axes for the Dozer.
contact:
    ld a,[invincible]
    and a
    ret nz
    ld a,[wave]
    cp FINAL
    jr nz,.pack
    ld a,[boss]
    and a
    jr z,.pack
    ld hl,huntContact
    call courtHunt
    jr c,.hurt
    ret
.pack:
    ld hl,enemies
.loop:
    ld a,[hl]
    and a
    jr z,.next
    ld b,7
    ld c,11
    ld a,l
    cp BOSS_SLOT
    jr nz,.small
    ld b,11
    ld c,18
.small:
    inc l
    ld a,[px]
    sub [hl]
    jr nc,.x
    cpl
    inc a
.x:
    ld d,a
    inc l
    ld a,[py]
    sub [hl]
    jr nc,.y
    cpl
    inc a
.y:
    dec l
    dec l
    cp b
    jr nc,.next
    add d
    cp c
    jr nc,.next
    ld a,d
    cp b
    jr c,.hurt
.next:
    ld a,l
    add MOB_SIZE
    ld l,a
    cp BOSS_SLOT+MOB_SIZE
    jr c,.loop
    ret
.hurt:
    ld a,1
    ld [wasHit],a
    ld hl,heart
    dec [hl]
    ld a,83
    ld [invincible],a
    ld [hurt],a
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    ld a,2
    call addSpark
    jp hurtSound
