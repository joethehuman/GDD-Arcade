; Spawn from alternating sides in deterministic formations. Never enter on
; top of a player, another foe, or a row with a full danger budget.
waveSpawn:
    ld hl,cutWait
    ld a,[hl]
    and a
    jr z,.start
    dec [hl]
    jr nz,.start
    xor a
    ld [cutoff],a
.start:
    ld a,[boss]
    and a
    jr nz,.boss
    ld a,[wave]
    cp FINAL
    jp z,.arena
    cp NIGHT
    jr z,.night
    cp LAST_CALL
    jr z,.last
    cp PEN
    jp z,.pens
    cp DOCK
    jp nz,.regular
    call dockTiming
    ld a,[dockGuards]
    and a
    jp nz,spawn
    jp .regular
.boss:
    ld a,[wave]
    cp FINAL
    jr nz,.budget
    ; After the lesson, one announced flank on each of the next two
    ; approaches. Admit only in the gap before the next locked target.
    ld a,[bossState]
    and a
    ret nz
    ld a,[bossDelay]
    cp 11
    ret nc
    ld a,[cueCount]
    and a
    jr z,.budget
    xor a
    ld [cueCount],a
    ld [spawnWait],a
    ld a,[lastPack]
    ld b,a
    ld a,3
    sub b                   ; a Knight and Vespa, then a lone Vespa
    ld [bossAdds],a
    ld [cutoff],a
.budget:
    ld a,[bossAdds]
    and a
    ret z
    jp .regular
.night:
    ld a,[seconds]
    cp 20
    jr z,.cue
    cp 14
    jr z,.cue
    cp 8
    jp z,.late
    cp 5
    jp z,.late
    jr .waiting
.last:
    ld a,[seconds]
    cp 22
    jp z,.quiet
    cp 15
    jr z,.preview
    cp 12
    jr z,.preview
    cp 8
    jr z,.preview
    cp 5
    jr z,.preview
    cp 21
    jp z,.change
    cp 14
    jp z,.change
    cp 7
    jp z,.change
    cp 11
    jp z,.repeat
    cp 4
    jp z,.repeat
    cp 18
    jr z,.cue
    cp 16
    jr nz,.waiting
.cue:
    ld a,[subsecond]
    cp 60
    jr nz,.waiting
    ; The final crouch must end before the next gate warning.
    ld a,[wave]
    cp LAST_CALL
    ld a,60
    jr nz,.reserve
    ld a,46
.reserve:
    ld [runnerDue],a
.waiting:
    ld hl,runnerDue
    ld a,[hl]
    and a
    jp z,.regular
    dec [hl]
    jp nz,spawn
    xor a                   ; a blocked, announced runner skips its turn
    ld [runnerGate],a
    ld [cueCount],a
    jp .regular
.late:
    ; Split the tell. The late runner waits offstage for 24 ticks, then
    ; crouches in view for 18. It is vulnerable as soon as it appears.
    ld a,[subsecond]
    cp 60
    jr z,.warn
    cp 36
    jr c,.waiting
    ret nz
    ld a,12
    jr .reserve
.warn:
    call runnerTarget.far
    ld [runnerGate],a
    ld [tempY],a
    call runnerCues
    jp warningSound
.preview:
    ld a,[subsecond]
    cp 36
    jr z,.signal
    jr nc,.waiting
    ; One crystal per tick at most. Three double drops form a visible
    ; return lane behind the two Knights or Vespas. Leave the far end free.
    cp 16
    ret c
.plant:
    and 3
    ret nz
    ; Remaining 36,32 -> center. 28,24 -> middle. 20,16 -> gate.
    ld a,[subsecond]
    ld b,76
    cp 32
    jr nc,.mirror
    ld b,52
    cp 24
    jr nc,.mirror
    ld b,28
.mirror:
    ld a,[flankX]
    cp 80
    jr c,.gem
    ld a,160
    sub b
    ld b,a
.gem:
    ld a,[flankY]
    ld c,a
    jp drop
.signal:
    call laneCues
    call dockBell
    ld a,36
    jr .plant
.quiet:
    ld a,[subsecond]
    cp 37
    ret c
    jr .waiting
.change:
    ld a,[subsecond]
    cp 60
    jr nz,.waiting
    ld hl,sectionBeat
    inc [hl]
    xor a
    ld [typeIndex],a
    ld [spawnWait],a
    call dockBell
    ld a,[sectionBeat]
    cp 1
    jp z,.cue
    jr .send
.repeat:
    ld a,[subsecond]
    cp 60
    jp nz,.regular
.send:
    xor a
    ld [cueCount],a
    ld [spawnWait],a
    call pincer
    ld a,28
    ld [cutWait],a
    jr .regular
.arena:
    ld a,[seconds]
    cp 10
    jr z,.cut
    cp 7
    jr z,.cut
    cp 3
    jr nz,.regular
.cut:
    ld a,[subsecond]
    cp 60
    call z,pincer
    jr .regular
.pens:
    ld a,[seconds]
    cp 20
    jr z,.cut
    cp 6
    jr z,.cut
    cp 14
    jr nz,.flank
    ld a,[subsecond]
    cp 36
    jr nz,.regular
    call flankCues
    call dockBell
    jr .regular
.flank:
    cp 13
    jr nz,.regular
    ld a,[subsecond]
    cp 60
    jr nz,.regular
    xor a
    ld [cueCount],a
    ld [spawnWait],a
    ld a,5
    ld [flankLeft],a
.regular:
    ld hl,spawnWait
    ld a,[hl]
    and a
    jr z,spawn
    dec [hl]
    ret nz
spawn:
    ld hl,enemies
    ld a,[runnerDue]
    and a
    jr nz,.runner
    ld a,[wave]
    cp NIGHT
    jr z,.reserve
    cp LAST_CALL
    jr nz,.space
.reserve:
    ld l,MOB_SIZE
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
    ld a,[cutoff]
    and a
    jr z,.ordinaryGate
    call flankingGate
    jp .place
.ordinaryGate:
    ld a,[wave]
    cp DOCK
    jp z,.shutters
    cp PEN
    jr z,.corners
    cp LAST_CALL
    jp nz,.circuit
    ld a,[sectionBeat]
    cp 3
    ld de,.flight
    jr z,.group
    cp 2
    jp nz,.circuit
    ld de,.sides
    jr .group
.corners:
    ld a,[flankLeft]
    and a
    ld de,.pens
    jr z,.group
    ld a,[flankX]
    ld b,a
    ld [tempX],a
    ld hl,spawnIndex
    ld a,[hl]
    inc [hl]
    and 7
    add a
    add a
    add a
    add a
    add 16
    jp .place
.group:
    ld hl,spawnIndex
    ld a,[hl]
    inc [hl]
    and 15
    add a
    ld l,a
    ld h,0
    add hl,de
    jr .read
.runner:
    ld a,[hl]
    and a
    ret nz
    ld [entity],a
    ld a,[runnerGate]
    and a
    jr nz,.announced
    call runnerTarget
    jp .place
.announced:
    ld a,[runnerDir]
    bit 7,a
    ld b,4
    jr z,.origin
    ld b,155
.origin:
    ld a,b
    ld [tempX],a
    ld a,[runnerGate]
    jp .place
.circuit:
    ld hl,spawnIndex
    ld a,[hl]
    inc [hl]
    and 31
    add a
    ld e,a
    ld d,0
    ld hl,.gates
    add hl,de
.read:
    ld a,[hl+]
    ld [tempX],a
    ld b,a
    ld a,[hl]
    jr .place
.shutters:
    ld hl,dockGuards
    ld a,[hl]
    and a
    jr z,.side
    ld b,80
    ld a,b
    ld [tempX],a
    ld a,[hl]
    cp 2
    ld a,12
    jr z,.place
    bit 1,[hl]
    jr z,.lower
    ld a,[py]
    cp 72
    ld a,12
    jr nc,.place
.lower:
    ld a,131
    jr .place
.side:
    ld a,[dockSide]
    and a
    ld a,4
    jr z,.left
    ld a,155
.left:
    ld b,a
    ld [tempX],a
    ld hl,spawnIndex
    ld a,[hl]
    inc [hl]
    and 15
    ld e,a
    ld d,0
    ld hl,.hatches
    add hl,de
    ld a,[hl]
.place:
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
    ld a,[runnerDue]
    and a
    jr z,.guard
    xor a
    ld [runnerDue],a
    call pincer
    ld a,[runnerGate]
    and a
    jr nz,.short
    call runnerCues
    call warningSound
    ld a,37
    jr .wind
.short:
    xor a
    ld [runnerGate],a
    ld a,19
.wind:
    ld [runnerWind],a
    ld d,0
    ld a,RUNNER
    jp .type
.guard:
    ld hl,dockGuards
    ld a,[hl]
    and a
    jr z,.ordinary
    ld a,[tempY]
    cp 12
    ld a,1
    jr z,.remove
    inc a
.remove:
    and [hl]
    ld [hl],a
    ld d,0
    ld a,2
    jr .type
.ordinary:
    ld hl,cutoff
    ld a,[hl]
    and a
    jr z,.flank
    dec [hl]
    ld a,[boss]
    and a
    jr nz,.boss
    ld d,0
    ld a,[sectionBeat]
    cp 3
    ld a,1
    jr z,.type
    ld a,[sectionBeat]
    cp 2
    ld a,2
    jr z,.type
    ld a,[wave]
    cp PEN
    ld a,2
    jr z,.type
    ld a,[hl]
    inc a
    jr .type
.flank:
    ld hl,flankLeft
    ld a,[hl]
    and a
    jr z,.boss
    dec [hl]
    ld d,0
    ld a,1
    jr .type
.boss:
    ld a,[boss]
    and a
    jr z,.mix
    ld hl,bossAdds
    dec [hl]
    ld a,[wave]
    cp FINAL
    jr nz,.mix
    ld d,0
    ld a,[cutoff]
    inc a
    jr .type
.mix:
    ld a,[wave]
    swap a
    ld b,a
    ld hl,typeIndex
    ld a,[hl]
    inc [hl]
    and 15
    ld e,a
    ld a,[wave]
    cp LAST_CALL
    ld a,e
    jr nz,.lookup
    and 3
    ld e,a
    ld a,[sectionBeat]
    add a
    add a
    add e
.lookup:
    add b
    ld e,a
    ld d,0
    ld hl,.types
    add hl,de
    ld a,[hl]
.type:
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
    ; A fresh silhouette even when an occupied slot is recycled.
    ; The runner already has a timed crouch and warning.
    ld a,[entity]
    REPT 3
        rrca
    ENDR
    add LOW(entryTicks)
    ld l,a
    ld h,HIGH(entryTicks)
    ld a,c
    cp RUNNER
    ld a,0
    jr z,.posture
    ld a,5
.posture:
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
    ld a,[cutoff]
    and a
    jr z,.later
    ld a,[sectionBeat]
    cp 2
    jr c,.pack
    ld b,12
    jr .cadence
.later:
    ld a,[flankLeft]
    and a
    jr nz,.quick
    ld a,[boss]
    and a
    jr z,.accent
    ld a,[wave]
    cp FINAL
    jr nz,.accent
.quick:
    ld b,9
    jr .cadence
.accent:
    ; A Vespa flight has three close beats and space to cross afterwards.
    ld a,[sectionBeat]
    cp 3
    jr nz,.normal
    ld a,[typeIndex]
    and 3
    jr nz,.pack
    ld b,31
    jr .cadence
.normal:
    ; Late Feeding Time. Separate the two Vespas by moving the short
    ; beat after the second one. Same roster and total admission time.
    ld a,[wave]
    cp FEEDING
    jr nz,.packet
    ld a,[seconds]
    cp 11
    jr nc,.packet
    ld a,[typeIndex]
    and 15
    cp 9
    jr z,.cadence
    cp 10
    jr z,.pack
.packet:
    ; Keep the first four Green Room arrivals distinct. Short packets
    ; break up the steady trickle once the first shots are easy to see.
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
.pace: db 32,22, 21,16, 17,14, 17,14, 18,15, 18,15, 20,18, 15,14, 17,15
.life: db 2,1,4,3
.types:
    db 0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0
    db 1,0,1,0, 0,1,2,0, 1,1,0,0, 1,2,0,0
    db 2,1,0,0, 0,2,1,0, 0,1,2,0, 1,0,2,1
    db 2,0,0,1, 0,1,2,0, 2,1,1,0, 0,2,0,1
    db 2,1,0,2, 0,2,1,0, 1,0,2,0, 2,1,0,2
    db 2,0,2,0, 0,2,1,2, 2,0,2,0, 0,2,1,2
    db 2,0,2,0, 0,2,2,0, 2,0,2,0, 2,2,0,0
    db 0,2,0,2, 2,1,2,2, 2,0,2,2, 1,2,1,2
    db 2,1,0,0, 1,0,2,1, 0,1,2,0, 1,2,0,2
.pens:
    db 12,12, 147,131, 4,28, 155,115, 12,131, 147,12, 4,115, 155,28
    db 139,131, 20,12, 155,123, 4,20, 139,12, 20,131, 155,20, 4,123
.sides:
    db 48,12, 112,131, 4,68, 155,76, 80,12, 80,131, 4,44, 155,100
    db 112,12, 48,131, 155,60, 4,84, 68,12, 92,131, 155,36, 4,108
.flight:
    db 4,60, 80,12, 155,60, 80,131, 4,36, 155,108, 4,108, 155,36
    db 155,52, 4,92, 155,68, 4,76, 60,131, 100,12, 100,131, 60,12
.hatches:
    db 68,20,116,76, 28,124,68,116, 20,76,124,28, 116,68,20,76
.gates:
    db 12,12, 147,131, 4,91, 155,52, 79,12, 33,131, 155,100, 4,33
    db 122,12, 74,131, 4,63, 155,79, 38,12, 114,131, 155,23, 4,116
    db 155,115, 4,44, 66,131, 109,12, 4,78, 155,68, 22,131, 55,12
    db 155,42, 4,104, 142,12, 93,131, 4,21, 155,91, 41,131, 86,12

; Exchange the next two ordinary arrivals for a diagonal cut. One
; approaches along the nearest side wall, one along the nearest end.
; A player can step inward to dodge instead of relying on the perimeter.
pincer:
    ld a,2
    ld [cutoff],a
    ld a,45
    ld [cutWait],a
    ret

flankingGate:
    ld a,[boss]
    and a
    jr nz,markedGate
    ld a,[sectionBeat]
    cp 2
    jr nc,markedGate
    ld a,[cutoff]
    and 1
    jr nz,.side
    ld a,[px]
    cp 60
    jr c,.east
    cp 100
    jr nc,.west
    ld a,[moveDir]
    bit 0,a
    ld a,[px]
    jr nz,.east
.west:
    sub 56
    jr .end
.east:
    add 56
.end:
    ld b,a
    ld [tempX],a
    ld a,[py]
    cp 72
    ld a,12
    ret c
    ld a,131
    ret
.side:
    ld a,[px]
    cp 80
    ld b,4
    jr c,.wall
    ld b,155
.wall:
    ld a,b
    ld [tempX],a
    ld a,[py]
    cp 64
    jr c,.south
    cp 80
    jr nc,.north
    ld a,[moveDir]
    bit 3,a
    ld a,[py]
    jr nz,.south
.north:
    sub 52
    ret
.south:
    add 52
    ret

; The warning fixes both coordinates. A blocked gate may wait or expire,
; never slide after a player has committed to the other half.
markedGate:
    ld a,[flankX]
    ld [tempX],a
    ld b,a
    ld a,[cutoff]
    and 1
    ld a,[flankY]
    jr z,.upper
    add 16
    ret
.upper:
    sub 16
    ret

; Change sides on a fixed six-second schedule, regardless of pack size.
; Pulse the incoming shutters for 48 ticks so the next lane is visible even
; when every actor slot is occupied. A blocked spawn retries on the next tick.
dockTiming:
    ld a,[seconds]
    cp 14
    jr z,.vent
    cp 8
    jr z,.vent
    cp 2
    jr z,.vent
    cp 17
    jr z,.warning
    cp 11
    jr z,.warning
    cp 5
    jr z,.warning
    cp 16
    jr z,.turn
    cp 10
    jr z,.turn
    cp 4
    ret nz
.turn:
    ld a,[subsecond]
    cp 60
    ret nz
    ld a,[dockSide]
    xor 2
    ld [dockSide],a
    ld [dockPose],a
    ld a,[seconds]
    and 15
    ld [spawnIndex],a
    ld [typeIndex],a
    call spawn
    call spawn
    xor a
    ld [spawnWait],a
    ret
.warning:
    ld a,[subsecond]
    cp 49
    ret nc
    cp 48
    jr nz,.signal
    call dockBell
    ld a,[subsecond]
.signal:
    cp 33
    jr nc,.flash
    cp 21
    jr nc,.dark
.flash:
    ld a,[dockSide]
    inc a
.set:
    ld [dockPose],a
    ret

; The center is open for the first sweep. Subsequent pairs cut across the
; habitual vertical lap. Keep a four-hit Knight beyond the 48-pixel safe box.
.vent:
    ld a,[subsecond]
    cp 60
    call z,dockBell
    ld a,[subsecond]
    cp 24
    jr nz,.show
    ld a,3
    ld [dockGuards],a
.show:
    ld a,[subsecond]
    cp 10
    jr c,.closed
    cp 25
    jr c,.light
    sub 25
    and 8
    jr nz,.dark
.light:
    ld a,[dockSide]
    srl a
    add 4
    jr .set
.closed:
    xor a
    ld [dockGuards],a
.dark:
    ld a,[dockSide]
    jr .set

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
    cp RUNNER
    jr nz,.follow
    call runLane
    jp .next
.follow:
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
    ; Wasps lead a moving target. Goblins head directly for Donut.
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
    db 113,0,0,0, 138,206,106,0, 148,214,116,0
    db 152,215,128,0
    db 154,216,126,0, 145,212,106,0, 164,218,148,0
    db 176,222,156,0, 148,215,104,0

runnerTarget:
    ; Take the forward entrance if safe. Read a vertical move one beat
    ; ahead and pin that lane for the entire crouch and run.
    ld a,[px]
    cp 52
    jr c,.fromRight
    cp 108
    jr nc,.fromLeft
    ld a,[moveDir]
    bit 0,a
    jr nz,.fromRight
    bit 1,a
    jr nz,.fromLeft
    ld a,[runnerDir]
    cp 2
    jr z,.fromRight
    jr .fromLeft
.far:
    ld a,[px]
    cp 80
    jr c,.fromRight
.fromLeft:
    ld b,4
    ld a,2
    jr .lockY
.fromRight:
    ld b,155
    ld a,-2
.lockY:
    ld [runnerDir],a
    ld a,b
    ld [tempX],a
    ld a,[moveDir]
    ld c,a
    ld a,[py]
    bit 3,c
    jr z,.up
    add 36
    jr .snap
.up:
    bit 2,c
    jr z,.snap
    sub 36
    jr c,.top
    cp 16
    jr nc,.snap
.top:
    ld a,16
.snap:
    and $f8
    add 4
    cp 132
    ret c
    ld a,124
    ret

; A runner owns slot zero and its original eight rows until it is hit or
; runs out of room. It can pass through the pack. Its silhouette gets
; priority over the other foes so the committed line stays visible.
runLane:
    inc l
    call fade
    ld hl,runnerWind
    ld a,[hl]
    and a
    jr z,.move
    dec [hl]
    ret nz
    xor a
    ld [cueCount],a
    call rushSound
.move:
    ld hl,enemies+1
    ld a,[runnerDir]
    add [hl]
    sub 4
    cp 152
    jr nc,.leave
    add 4
    ld [hl],a
    ret
.leave:
    xor a
    ld [enemies],a
    ld a,[tempY]
    sub 4
    ld l,a
    ld h,HIGH(traffic)
    REPT 8
        dec [hl]
        inc l
    ENDR
    ret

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
    ; Win by the end of the first star for the full 4,500. The same
    ; prize covers the whole duel, independent of reinforcement kills.
    ld a,9
    ld [bossPrize],a
    ld a,[wave]
    cp DOZER
    ld b,25
    ld c,55
    ld a,BOSS_HP
    jr z,.setup
    ld a,[wave]
    cp KEEPER
    ld b,0
    jr nz,.champion
    ; Make room for circling behind the shield after the first rush.
    ld b,6
    ld c,60
    ld a,64
    jr .setup
.champion:
    ld a,CHAMPION_HP
.setup:
    ld [boss],a
    ld a,b
    ld [bossAdds],a
    ld a,c
    ld [bossDelay],a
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
    call faceGuard
    jp entranceSound

; Face Donut on the larger axis. Return the gap on that axis in A.
; The Keeper holds this facing from commitment through recovery.
faceGuard:
    ld a,[bx]
    ld b,a
    ld a,[px]
    ld d,0
    sub b
    jr nc,.x
    inc d
    cpl
    inc a
.x:
    ld c,a
    ld a,[by]
    ld b,a
    ld a,[py]
    ld e,2
    sub b
    jr nc,.y
    inc e
    cpl
    inc a
.y:
    cp c
    jr c,.wide
    jr z,.set
    ld d,e
    jr .set
.wide:
    ld a,c
.set:
    ld e,a
    ld a,d
    ld [guardFace],a
    ld a,e
    ret

; Chase -> brace and track -> commit -> straight rush -> brake or star.
dozer:
    ld a,[boss]
    and a
    ret z
    ld hl,boss+5
    call fade
    ld hl,bossDelay
    dec [hl]
    ld a,[bossState]
    cp 4
    jr z,.recoil
    cp 3
    jr z,.rest
    cp 2
    jp z,.rush
    cp 1
    jp z,.aim
    call faceGuard
.recoil:
    ld a,[hl]
    and a
    jr z,.brace
    ld a,[bossState]
    and a
    ret nz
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
    ld hl,bossPrize
    ld a,[hl]
    cp 3
    ret c                   ; even a patient clear gets 1,000
    dec [hl]
    ld a,[wave]
    cp FINAL
    ret nz
    ld hl,lastPack
    ld a,[hl]
    cp 2
    ret nc
    inc [hl]
    call laneCues
    jp dockBell
.brace:
    xor a
    ld [aimFixed],a
    ld [cueCount],a
    ld [hl],35
    ld a,1
    ld [bossState],a
    ld a,[wave]
    cp DOZER
    jr z,.signal
    cp KEEPER
    jr nz,.sequence
    inc [hl]
    jr .signal
.sequence:
    xor a                   ; don't retry blocked entrants during the rushes
    ld [bossAdds],a
    ld [cutoff],a
    ld a,[rushIndex]
    and a
    jr z,.signal
    ld [hl],30
    dec a
    jr z,.signal
    ld [hl],26
.signal:
    jp warningSound

.aim:
    ld a,[hl]
    and a
    jp z,.launch
    ld a,[aimFixed]
    and a
    ret nz
    call faceGuard
    ; Leave room for an ordinary sidestep at short range, even on rush 3.
    ld c,a
    ld b,16
    cp 37
    jr c,.window
    ld a,[wave]
    cp DOZER
    jr z,.window
    ld b,11
    cp KEEPER
    jr z,.window
    ld b,6
    ld a,[rushIndex]
    cp 2
    jr nz,.window
    ld b,4
.window:
    ; Read Donut exactly once when the remaining time enters this window.
    ; C holds the current gap and HL still points to bossDelay.
    ld a,b
    cp [hl]
    ret c
    ld a,1
    ld [aimFixed],a
    ld a,c
    call markTarget
    ld a,[aimX]
    ld b,a
    ld a,[bx]
    ld c,a
    call .vector
    ld [rushDX],a
    ld a,d
    ld [rushX],a
    ld a,[aimY]
    ld b,a
    ld a,[by]
    ld c,a
    call .vector
    ld [rushDY],a
    ld a,d
    ld [rushY],a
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
    ret
.vector:
    ld a,b
    ld d,1
    sub c
    ret nc
    ld d,$ff
    cpl
    inc a
    ret
.launch:
    ld a,2
    ld [bossState],a
    ld [hl],20
    call rushSound
.rush:
    ; Keep stepping on the committed heading all the way to the wall.
    ; No reads of Donut's position or D-pad during the rush.
    ld a,[wave]
    cp FINAL
    call z,chargeTrail
    ld a,[wave]
    cp KEEPER
    jr nz,.roll
    ld a,[bossDelay]
    and a
    jr z,.stop
.roll:
    ; Dozer and Keeper always use index zero. The Champion accelerates
    ; across a sequence, taking three, four, then five pixel steps.
    ld a,[rushIndex]
    add 3
    ld c,a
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
    ld a,[wave]
    cp FINAL
    jr nz,.single
    ld a,[rushIndex]
    and a
    jr z,.again
    cp 2
    jr z,.open
    ; Test only at the second wall. Never cancel an earned star.
    ld a,[boss]
    cp CHAMPION_HP / 2
    jr c,.again
.open:
    xor a
    ld [rushIndex],a
    ld b,54
    jr .crash
.again:
    ld hl,rushIndex
    inc [hl]
    ; A short brake separates each impact from the next full warning.
    ld a,4
    ld [bossState],a
    ld a,10
    jr .delay
.single:
    cp KEEPER
    ld b,35
    jr nz,.crash
    ld b,52
.crash:
    ld a,3
    ld [bossState],a
    call starSound
    ld a,b
.delay:
    ld [bossDelay],a
    jp crashSound

; The first run scatters up to three real crystals behind the treads.
; Cut back across that line for Nova, or avoid the return charge.
chargeTrail:
    ld a,[rushIndex]
    and a
    ret nz
    ld a,[bossDelay]
    cp 17
    ret nc
    and 7
    ret nz
    ld a,[bx]
    ld b,a
    ld a,[by]
    ld c,a
    jp drop

; The second rush alone tries to meet a moving Donut. Estimate travel
; from the major-axis gap (A) plus the remaining brace. Lead a run
; along the rail around one corner, and shorten diagonal leads.
markTarget:
    ; At four steps per tick a walking target covers roughly 3/8 of
    ; the gap in flight, plus nine pixels over the final six ticks.
    srl a
    ld h,a
    srl a
    srl a
    ld l,a
    ld a,h
    sub l
    add 9
    ld d,a                  ; 9..63 pixels, shorter than either wall
    ld a,[px]
    ld b,a
    ld a,[py]
    ld c,a
    ld a,[rushIndex]
    cp 1
    jp nz,.save
    ld a,[dashTime]
    and a
    ld a,[dashDir]
    jr nz,.heading
    ld a,[moveDir]
.heading:
    ld e,a
    cp 4
    jr nc,.vertical
    and a
    jr z,.normal
    ld a,c
    cp 25
    jr c,.horizontal
    cp 120
    jr c,.normal
.horizontal:
    bit 1,e
    ld a,b
    jr nz,.west
    add d
    cp 153
    jp c,.x
    sub 152
    ld b,152
    jr .side
.west:
    sub 8
    cp d
    jp nc,.x
    ld h,a
    ld a,d
    sub h
    ld b,8
.side:
    ld h,a
    ld a,c
    cp 72
    ld a,h
    jr nc,.floor
    add 16
    jr .sideDone
.floor:
    ld a,128
    sub h
.sideDone:
    ld c,a
    jp .save
.vertical:
    and 3
    jr nz,.normal
    ld a,b
    cp 17
    jr c,.updown
    cp 144
    jr c,.normal
.updown:
    bit 2,e
    ld a,c
    jr nz,.north
    add d
    cp 129
    jp c,.up
    sub 128
    ld c,128
    jr .barrier
.north:
    sub 16
    cp d
    jp nc,.up
    ld h,a
    ld a,d
    sub h
    ld c,16
.barrier:
    ld h,a
    ld a,b
    cp 80
    ld a,h
    jr nc,.far
    add 8
    ld b,a
    jp .save
.far:
    ld a,152
    sub h
    ld b,a
    jp .save
.normal:
    ld a,e
    and 3
    jr z,.up
    ld a,e
    and 12
    jr z,.x
    ld a,d
    srl a
    srl a
    ld h,a
    ld a,d
    sub h
    ld d,a
.x:
    ld a,b
    bit 1,e
    jr nz,.left
    add d
    cp 152
    jr c,.putX
    ld a,152
    jr .putX
.left:
    sub d
    jr c,.minX
    cp 8
    jr nc,.putX
.minX:
    ld a,8
.putX:
    ld b,a
.up:
    ld a,e
    and 12
    jr z,.save
    ld a,c
    bit 2,e
    jr nz,.top
    add d
    cp 128
    jr c,.putY
    ld a,128
    jr .putY
.top:
    sub d
    jr c,.minY
    cp 16
    jr nc,.putY
.minY:
    ld a,16
.putY:
    ld c,a
.save:
    ld a,b
    ld [aimX],a
    ld a,c
    ld [aimY],a
    ret
