; Map bank 12, called only via courtHunt. No pointers survive a
; bank switch. The ordinary movement, damage and OAM paths stay in 2.
;
; A rust-colored Quill approaches, folds its crest and fixes a point
; ahead of the player. It can neither retarget nor turn during its bound.
; D = number of traffic-checked steps, BC = destination.
quillSlot:
    ld a,[entity]
    REPT 3
        rrca
    ENDR
    add LOW(quillPhase)
    ld l,a
    ld h,HIGH(quillPhase)
    ret

quillMove:
    call quillSlot
    dec [hl]
    jr nz,.phase
    ld [hl],68
.phase:
    ld a,[hl]
    cp 38
    jr c,.fold
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    ld d,1
    ret
.fold:
    cp 37
    jr nz,.locked
    push hl
    ld d,24
    call intercept
    pop hl
    ld a,l
    add MOBS
    ld l,a
    ld [hl],b
    add MOBS
    ld l,a
    ld [hl],c
    ld d,0
    ret
.locked:
    ld d,0
    cp 21
    ret nc
    ld a,l
    add MOBS
    ld l,a
    ld b,[hl]
    add MOBS
    ld l,a
    ld c,[hl]
    ld d,2
    ret

quillPose:
    call quillSlot
    ld a,[hl]
    ld e,5
    ld d,QUILL_TILE+2
    cp 38
    jr c,.mark
    ld d,QUILL_TILE
    ld a,[time]
    add l
    bit 2,a
    jr z,.seek
    inc d
.seek:
    ld a,[px]
    jr .face
.mark:
    cp 21
    jr nc,.fixed
    inc d
.fixed:
    ld a,l
    add MOBS
    ld l,a
    ld a,[hl]
.face:
    cp b
    ret nc
    set 5,e
    ret

; D = lead along either input axis. Retain a 16px margin around
; the target for a four-corner mark and a safe path past the edge.
intercept:
    ld a,[moveDir]
    ld e,a
    ld a,[px]
    bit 0,e
    jr z,.west
    add d
.west:
    bit 1,e
    jr z,.x
    sub d
    jr nc,.x
    xor a
.x:
    cp 16
    jr nc,.right
    ld a,16
.right:
    cp 145
    jr c,.y
    ld a,144
.y:
    ld b,a
    ld a,[py]
    bit 3,e
    jr z,.north
    add d
.north:
    bit 2,e
    jr z,.edge
    sub d
    jr nc,.edge
    xor a
.edge:
    cp 24
    jr nc,.bottom
    ld a,24
.bottom:
    cp 121
    jr c,.point
    ld a,120
.point:
    ld c,a
    ret

; The hunter alternates an aimed jump and a three-thorn spread.
; Mark the ground, fix the mark, then spring. Only the landing cuts.
; NEVER reread Donut's location during a jump. A low-health second
; strike has its own complete tell and precedes the same long star.
huntStep:
    xor a
    ld [hunterEvent],a
    ld hl,bossDelay
    dec [hl]
    ld a,[bossState]
    cp MARK
    jr z,.mark
    cp LEAP
    jp z,.air
    cp SLASH
    jp z,.slice
    cp OPEN_SHELL
    jp z,.rest
    cp PROWL
    jp z,.withdraw
    cp FAN
    jp z,.fan
    cp VOLLEY
    jp z,.fire
    ld a,[hl]
    and a
    jr z,.brace
    bit 0,a
    ret z
    ld d,28
    call intercept
.stride:
    ld a,[time]
    rrca
    rrca
    rrca
    and 1
    ld [hunterPose],a
    ld hl,bx
    ld a,b
    call .step
    inc hl
    ld a,c
.step:
    cp [hl]
    ret z
    jr c,.back
    inc [hl]
    ret
.back:
    dec [hl]
    ret
.brace:
    xor a
    ld [hunterEcho],a
    ld a,[boss]
    cp HUNTER_HP/2
    jr nc,.signal
    ld a,1
    ld [hunterEcho],a
.signal:
    xor a
    ld [aimFixed],a
    ld a,MARK
    ld [bossState],a
    ld [hunterEvent],a
    ld a,2
    ld [hunterPose],a
    ld a,[hunterEcho]
    cp 2
    ld a,36
    jr nz,.time
    ld a,27
.time:
    ld [bossDelay],a
.mark:
    ld a,[bossDelay]
    and a
    jr z,.spring
    ld a,[aimFixed]
    and a
    ret nz
    ld d,0
    ld a,[hunterPass]
    and a
    jr z,.fix
    ; On repeat passes the mark slides ahead of a continuous run.
    ld d,24
.fix:
    call intercept
    ld a,b
    ld [aimX],a
    ld a,c
    ld [aimY],a
    ; The backhand follows the red hooks. A 25-tick fixed target
    ; still leaves time for a turn on foot or a late dash.
    ld a,[hunterEcho]
    cp 2
    ld b,14
    jr nz,.hold
    ld b,9
.hold:
    ld a,[bossDelay]
    cp b
    ret nz
    ld a,1
    ld [aimFixed],a
    ret
.spring:
    ld a,LEAP
    ld [bossState],a
    ld [hunterEvent],a
    ld a,3
    ld [hunterPose],a
    ld a,16
    ld [bossDelay],a
    xor a
    ld [jumpSubX],a
    ld [jumpSubY],a
    ld a,[bx]
    ld [hunterX],a
    ld b,a
    ld a,[aimX]
    call .velocity
    ld a,l
    ld [jumpVelX],a
    ld a,h
    ld [jumpVelX+1],a
    ld a,[by]
    ld [hunterY],a
    ld b,a
    ld a,[aimY]
    call .velocity
    ld a,l
    ld [jumpVelY],a
    ld a,h
    ld [jumpVelY+1],a
    ret
.velocity:
    ; Signed 8.8 per tick. Exactly sixteen steps even at opposite edges.
    ld h,0
    sub b
    jr nc,.forward
    dec h
.forward:
    ld l,a
    REPT 4
        add hl,hl
    ENDR
    ret
.air:
    ld hl,jumpVelX
    ld a,[jumpSubX]
    add [hl]
    ld [jumpSubX],a
    inc hl
    ld a,[hunterX]
    adc [hl]
    ld [hunterX],a
    ld [bx],a
    inc hl
    ld a,[jumpSubY]
    add [hl]
    ld [jumpSubY],a
    inc hl
    ld a,[hunterY]
    adc [hl]
    ld [hunterY],a
    ld b,a
    ld a,[bossDelay]
    ld e,a
    ld d,0
    ld hl,.arc
    add hl,de
    ld a,b
    sub [hl]
    cp 20
    jr nc,.in
    ld a,20
.in:
    ld [by],a
    ld a,e
    and a
    ret nz
    ld a,SLASH
    ld [bossState],a
    ld [hunterEvent],a
    ld a,4
    ld [hunterPose],a
    ld a,7
    ld [bossDelay],a
    ret
.arc: db 0,2,3,4,5,6,7,7,7,7,7,6,5,4,3,2
.slice:
    ld a,[hl]
    and a
    ret nz
    ld a,[hunterEcho]
    cp 1
    jr nz,.open
    inc a
    ld [hunterEcho],a
    jp .signal
.open:
    xor a
    ld [hunterEcho],a
    ld [hl],66
    ld a,OPEN_SHELL
    ld [bossState],a
    ld [hunterEvent],a
    ld a,5
    ld [hunterPose],a
    ret
.rest:
    ld a,[hl]
    and a
    jr z,.recover
    ; Shed two blades beside the opening, leaving the center clear.
    cp 64
    ld b,-20
    jr z,.drop
    cp 62
    ret nz
    ld b,20
.drop:
    ld a,[bx]
    add b
    cp 160
    jr c,.x
    cp 200
    ld a,155
    jr c,.x
    ld a,4
.x:
    ld b,a
    ld a,[by]
    ld c,a
    ld a,8
    ld [hunterEvent],a
    ret
.recover:
    ld [hl],42
    ld a,PROWL
    ld [bossState],a
    ld hl,hunterPass
    ld a,[hl]
    cp 2
    jr nc,.decay
    inc [hl]
    jr .withdraw
.decay:
    ld hl,bossPrize
    ld a,[hl]
    cp 3
    jr c,.withdraw
    dec [hl]
.withdraw:
    ld a,[bossDelay]
    and a
    jr z,.raise
    ; Peel away across Donut's line, making room for a sidestep.
    ld a,[px]
    cp 80
    ld b,136
    jr c,.other
    ld b,24
.other:
    ld a,[py]
    cp 72
    ld c,110
    jp c,.stride
    ld c,34
    jp .stride
.raise:
    ld a,FAN
    ld [bossState],a
    ld [hunterEvent],a
    ld a,6
    ld [hunterPose],a
    ld a,36
    ld [bossDelay],a
    ret
.fan:
    ld a,[hl]
    cp 18
    jp z,aimThorns
    and a
    ret nz
    ld [hl],94
    ld a,VOLLEY
    ld [bossState],a
    ld [hunterPose],a
    ld [hunterEvent],a
    ret
.fire:
    ; A volley into a near wall should not leave a motionless target
    ; once the three thorns have gone. Always finish the throwing pose.
    ld a,[hl]
    cp 62
    jp nc,thornsStep
    ld a,[thorns]
    ld b,a
    ld a,[thorns+8]
    or b
    ld b,a
    ld a,[thorns+16]
    or b
    jp nz,thornsStep
    ld [hl],30
    xor a
    ld [bossState],a
    ld [hunterPose],a
    ret

; Quantize the direction into 32 headings. Divide the shorter axis by
; the longer one in quarter steps (nearest). Reflect across each axis.
aimThorns:
    ld e,0
    ld a,[bx]
    ld b,a
    ld a,[px]
    sub b
    jr nc,.x
    set 0,e
    cpl
    inc a
.x:
    ld c,a
    ld a,[by]
    ld b,a
    ld a,[py]
    sub b
    jr nc,.y
    set 1,e
    cpl
    inc a
.y:
    cp c
    jr c,.flat
    set 2,e
    ld d,c
    ld c,a
    ld a,d
.flat:
    ; C = major, A = minor. Use a ninth bit for near-horizontal shots.
    ld b,0
    ld h,b
    ld l,a
    ld d,b
    ld a,c
    and a
    jr z,.octant
    add hl,hl
    add hl,hl
    srl a
    add l
    ld l,a
    jr nc,.divide
    inc h
.divide:
    ld a,h
    and a
    jr nz,.take
    ld a,l
    cp c
    jr c,.octant
.take:
    ld a,l
    sub c
    ld l,a
    jr nc,.count
    dec h
.count:
    inc d
    jr .divide
.octant:
    bit 2,e
    jr z,.mirror
    ld a,8
    sub d
    ld d,a
.mirror:
    bit 0,e
    jr z,.flip
    ld a,16
    sub d
    ld d,a
.flip:
    ld a,d
    bit 1,e
    jr z,.start
    xor a
    sub d
.start:
    sub 2
    ld [thornDir],a
    ld hl,thorns
.create:
    ld a,[thornDir]
    and 31
    add a
    ld e,a
    ld d,0
    push hl
    ld hl,.polar
    add hl,de
    ld a,[hl+]
    ld d,a
    ld e,[hl]
    pop hl
    ld a,101
    ld [hl+],a
    ld a,[bx]
    ld [hl+],a
    ld a,[by]
    ld [hl+],a
    xor a
    ld [hl+],a
    ld [hl+],a
    ld a,d
    ld [hl+],a
    ld a,e
    ld [hl+],a
    inc l
    ld a,[thornDir]
    add 2
    ld [thornDir],a
    ld a,l
    cp LOW(thorns+3*8)
    jr c,.create
    ; Three amber blades show the exact spread before the volley.
    ld b,8
.preview:
    push bc
    call thornsStep
    pop bc
    dec b
    jr nz,.preview
    ret
.polar:
    ; Two pixels per tick. Signed 4.4 (cos, sin) around the circle.
    db  32,  0,  31,  6,  30, 12,  27, 18
    db  23, 23,  18, 27,  12, 30,   6, 31
    db   0, 32,  -6, 31, -12, 30, -18, 27
    db -23, 23, -27, 18, -30, 12, -31,  6
    db -32,  0, -31, -6, -30,-12, -27,-18
    db -23,-23, -18,-27, -12,-30,  -6,-31
    db   0,-32,   6,-31,  12,-30,  18,-27
    db  23,-23,  27,-18,  30,-12,  31, -6

thornsStep:
    ld hl,thorns
.one:
    ld a,[hl]
    and a
    jr z,.next
    dec [hl]
    jr z,.next
    push hl
    inc l
    call .axis
    sub 4
    cp 152
    jr nc,.expire
    inc l
    call .axis
    sub 12
    cp 120
    jr nc,.expire
    pop hl
    jr .next
.expire:
    pop hl
    ld [hl],0
.next:
    ld a,l
    add 8
    ld l,a
    cp LOW(thorns+3*8)
    jr c,.one
    ret
.axis:
    ; HL = whole pixels. Two bytes later, fraction in the high nibble.
    inc l
    inc l
    inc l
    inc l
    ld a,[hl-]
    swap a
    ld b,a
    and 15
    bit 3,a
    jr z,.positive
    or $f0
.positive:
    ld c,a
    dec l
    ld a,b
    and $f0
    add [hl]
    ld [hl-],a
    dec l
    ld a,c
    adc [hl]
    ld [hl],a
    ret

; Carry on a real hit. The open shell and moving silhouette are safe.
; Center a forgiving octagon on each visibly active threat.
huntContact:
    ld a,[bossState]
    cp LEAP
    jr z,.safe
    cp OPEN_SHELL
    jr z,.safe
    cp PROWL
    jr nz,.active
    ; Allow Donut to finish a point-blank counter as the blades close.
    ld a,[bossDelay]
    cp 31
    jr nc,.safe
    jr .body
.active:
    cp VOLLEY
    jr nz,.body
    ld hl,thorns
.loop:
    ld a,[hl]
    and a
    jr z,.skip
    ld b,7
    ld c,11
    call .touch
    ret c
.skip:
    ld a,l
    add 8
    ld l,a
    cp LOW(thorns+3*8)
    jr c,.loop
.body:
    ld hl,boss
    ld b,11
    ld c,18
    ld a,[bossState]
    cp SLASH
    jr nz,.touch
    ld b,18
    ld c,28
.touch:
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
    ret nc
    add d
    cp c
    ret nc
    ld a,d
    cp b
    ret
.safe:
    and a
    ret
