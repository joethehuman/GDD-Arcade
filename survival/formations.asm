; Spawn is the sole path to an occupied actor. A roster advances only
; *after* the safety box, scanline budget and occupancy tests succeed.
roundSpawn:
    ld a,[objective]
    cp DEFEAT
    jp z,finite
    cp HUNT
    jp z,hunt
    ld a,[subsecond]
    cp 60
    jr nz,.waiting
    ld a,[seconds]
    add LOW(events)
    ld l,a
    ld h,HIGH(events)
    ld a,[hl]
    and a
    jr z,.waiting
    cp PINCH
    jr nz,.other
    call pincer
    jr .waiting
.other:
    cp SPRINT
    jr nz,.special
    ld a,[wave]
    cp NIGHT
    jr nz,.ordinary
    ld a,[bout]
    cp 4
    jr nz,.ordinary
    ; In Overtime the first warning is offstage. Lock the lane now,
    ; so a quick change of direction can beat even the short crouch.
    call runnerTarget.far
    ld [runnerGate],a
    ld [tempY],a
    call runnerCues
    call warningSound
    ld a,36
    jr .reserve
.ordinary:
    ld a,46
.reserve:
    ld [runnerDue],a
    jr .waiting
.special:
    ld [special],a
    ld a,48
    ld [specialWait],a
    call dockBell
    ld a,[special]
    cp SWEEP
    jr c,.waiting
    cp FLIP
    jr z,.parade
    cp SWEEP
    jr z,.side
    call laneCues
    jr .waiting
.parade:
    ; The opposite wall signals. Unlike a brief flank, this changes
    ; the *whole* stream until the next warning.
    ld a,[dockSide]
    and a
    ld a,0
    jr nz,.fix
    ld a,159
.fix:
    ld [tempX],a
    call paradeCue
    jr .waiting
.side:
    call flankCues
.waiting:
    ld a,[specialWait]
    and a
    jp nz,formation
    ld hl,formationWait
    ld a,[hl]
    and a
    jr z,.runner
    dec [hl]
    jr nz,.runner
    xor a
    ld [flankLeft],a
    ld [dockGuards],a
    ld [sectionBeat],a
    ld a,[dockSide]
    ld [dockPose],a
.runner:
    ld hl,runnerDue
    ld a,[hl]
    and a
    jp z,waveSpawn.regular
    dec [hl]
    jr z,.expired
    ld a,[runnerGate]
    and a
    jp z,spawn
    ld a,[hl]
    cp 12
    ret nc
    jp spawn
.expired:
    xor a
    ld [runnerGate],a
    ld [cueCount],a
    jp waveSpawn.regular

formation:
    ld hl,specialWait
    dec [hl]
    jp z,.release
    ld a,[special]
    cp SWEEP
    jr c,.lamp
    jr z,.quiet
    cp FLIP
    jr z,.quiet
    ; Six crystals in three pairs. The exact announced gate stays
    ; fixed even if Donut races across the screen to exploit the gap.
    ld a,[hl]
    cp 37
    jr nc,.quiet
    cp 16
    ret c
    and 3
    ret nz
    ld a,[hl]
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
.quiet:
    ret
.lamp:
    ld a,[hl]
    cp 33
    jr nc,.lit
    cp 21
    jr c,.lit
    ld a,[dockSide]
    jr .paint
.lit:
    ld a,[special]
    cp VENTS
    ld a,[dockSide]
    jr z,.flash
    inc a
    jr .paint
.flash:
    srl a
    add 4
.paint:
    ld [dockPose],a
    jp waveSpawn.regular
.release:
    xor a
    ld [cueCount],a
    ld [spawnWait],a
    ld a,42
    ld [formationWait],a
    ld a,[special]
    cp SWEEP
    jr nz,.pair
    ld a,5
    ld [flankLeft],a
    jp spawn
.pair:
    cp SHIFT_DOORS
    jr z,.turn
    cp FLIP
    jr z,.turn
    cp VENTS
    jr nz,.mark
    ld a,3
    ld [dockGuards],a
    jp spawn
.mark:
    sub GOLD_LANE-2
    ld [sectionBeat],a
    call pincer
    ld a,35
    ld [cutWait],a
    jp spawn
.turn:
    ld a,[dockSide]
    xor 2
    ld [dockSide],a
    ld [dockPose],a
    jp spawn

; Defeat. A new pack opens once the previous pack is down to two.
; A dodged runner stays in the arena. No quota depends on a timed event.
finite:
    ld a,[specialWait]
    and a
    jp nz,formation
    ld a,[stock]
    and a
    ret z
    ld hl,spawnWait
    ld a,[hl]
    and a
    jr z,.pack
    dec [hl]
    ret nz
.pack:
    ld a,[packetLeft]
    and a
    jr nz,.next
    ld a,[stock]
    add 2
    ld hl,remaining
    cp [hl]
    ret c
    ld hl,packetIndex
    inc [hl]
    ld a,[wave]
    and a
    jr nz,.regular
    ld a,[hl]
    add a
    add 8
    jr .refill
.regular:
    cp DOCK
    jr nz,.size
    ld a,[dockSide]
    xor 2
    ld [dockSide],a
    ld [dockPose],a
.size:
    ld a,[packetSize]
.refill:
    ld [packetLeft],a
    ld a,48
    ld [spawnWait],a
    ld a,[wave]
    cp CHAMPIONSHIP
    jp nz,dockBell
    ld a,[bout]
    cp 4
    jp nz,dockBell
    ld a,GOLD_LANE
    ld [special],a
    ld a,48
    ld [specialWait],a
    call laneCues
    jp dockBell
.next:
    call roster
    cp RUNNER
    jp nz,spawn
    ld a,1
    ld [runnerDue],a
    jp spawn

; Slot zero is always the living crest. Escort slots have a hard
; budget per target, and never refill while a player waits for Nova.
hunt:
    ld a,[enemies]
    and a
    jr nz,.guard
    ld hl,huntWait
    ld a,[hl]
    and a
    jr z,.entry
    dec [hl]
    jr z,.entry
    ; The first three guards form a screen BEFORE the captain.
    ; Attacking that screen buys a clear line for automatic fire.
    ld a,[stock]
    and a
    ret z
    ld a,[hl]
    cp 46
    jp z,spawn
    cp 30
    jp z,spawn
    cp 14
    ret nz
    jp spawn
.entry:
    ld a,1
    ld [eliteEntry],a
    ld a,[wave]
    cp NIGHT
    jr z,.runner
    cp PEN
    jr z,.mixed
    cp CHAMPIONSHIP
    jp c,spawn
.mixed:
    ld a,[remaining]
    and 1
    jp z,spawn
.runner:
    ld a,1
    ld [runnerDue],a
    jp spawn
.guard:
    ld hl,huntTick
    dec [hl]
    jr nz,.escorts
    ld [hl],60
    ld hl,huntAge
    ld a,[hl]
    cp 6
    jr nc,.escorts
    inc [hl]
.escorts:
    ld a,[stock]
    and a
    ret z
    jp waveSpawn.regular

roster:
    ld a,[typeIndex]
    and 7
    add LOW(castList)
    ld l,a
    ld h,HIGH(castList)
    ld a,[hl]
    ret
ASSERT HIGH(castList)==HIGH(castList+7)

; C = kind, B = normal health. Set up the first escort delay,
; HP and the time bonus only when the crest really enters.
rankEnemy:
    ld a,[eliteEntry]
    and a
    ret z
    sla b
    ld a,c
    cp RUNNER
    ret z
    ld b,8
    ld c,2
    ret

admitted:
    ld hl,typeIndex
    inc [hl]
    ld a,[eliteEntry]
    and a
    jr z,.regular
    xor a
    ld [eliteEntry],a
    ld [huntAge],a
    ld a,[tempX]
    cp 80
    ld a,0
    adc 0
    ld [eliteSide],a
    ld a,60
    ld [huntTick],a
    ; Leave the crest readable before escorts crowd its entrance.
    ld a,18
    ld [spawnWait],a
    jp eliteCall
.regular:
    ld a,[objective]
    cp SURVIVE
    jr z,.timed
    ld hl,stock
    dec [hl]
    cp DEFEAT
    jr nz,.spacing
    ld hl,packetLeft
    dec [hl]
    ld a,[gatePlan]
    cp DOORS
    jr nz,.finiteBeat
    ld a,[packetIndex]
    cp 2
    jr nz,.finiteBeat
    ; The last load changes shutters between ranks, giving a full
    ; pause to read the new side before the next four arrive.
    ld a,[hl]
    and a
    jr z,.finiteBeat
    and 3
    jr nz,.finiteBeat
    ld a,[dockSide]
    xor 2
    ld [dockSide],a
    ld [dockPose],a
.finiteBeat:
    ; Send compact ranks, with room to turn every four arrivals.
    ; Green Room fronts each group with a cluster for the first Nova.
    ld a,[wave]
    and a
    jr nz,.ranks
    ld a,[packetIndex]
    add a
    add 8
    ld b,a
    ld a,[packetLeft]
    ld c,a
    ld a,b
    sub c
    cp 6
    ld b,5
    jr c,.delay
    ld a,[cadence]
    ld b,a
    jr .delay
.ranks:
    ld a,[packetLeft]
    and 3
    ld b,6
    jr nz,.delay
    ld a,[cadence]
    add a
    add 9
    ld b,a
    jr .delay
.timed:
    ld a,[dockGuards]
    and a
    jr nz,.fast
    ld a,[cutoff]
    and a
    jr nz,.fast
    ld a,[flankLeft]
    and a
    jr nz,.fast
.spacing:
    ld a,[cadence]
    ld b,a
    ld a,[objective]
    and a
    jr nz,.beat
    ld a,[seconds]
    cp 7
    jr nc,.beat
    dec b
    dec b
    dec b
.beat:
    ld a,[typeIndex]
    cp 5
    jr c,.delay
    ld a,[wave]
    and a
    jr z,.opening
    ld a,[typeIndex]
    and 15
    cp 5
    jr c,.burst
    cp 6
    jr z,.breath
    jr .accent
.burst:
    ld b,5
    jr .delay
.breath:
    ld a,b
    add 15
    ld b,a
    jr .delay
.opening:
    ld a,[typeIndex]
.accent:
    and 7
    cp 2
    jr c,.fast
    cp 5
    jr nz,.delay
    ld a,[wave]
    and a
    jr z,.delay
.fast:
    ld b,8
.delay:
    ld a,b
    ld [spawnWait],a
    ret

eliteCall:
    ld a,23
    ld [alertWait],a
    ld hl,.call
    jp melody
.call:
    db 6
    dw 1547
    db 5
    dw 1798
    db 10
    dw 1714
    db 0
