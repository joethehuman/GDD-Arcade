; Flow inside a map stop. This state machine only runs in PLAY. The
; full scorecard and selector path still belong to the whole stage.
startTour:
    ld hl,tour
    ld bc,tourEnd-tour
    call clear
    ld a,1
    ld [bout],a
    call loadBout
    ld a,78
    ld [restTicks],a
    jp startBeat

loadBout:
    ld hl,boutData
    ld bc,tourEnd-boutData
    call clear
    ld hl,readBill
    call courtArt
    ld a,[targetCount]
    ld [remaining],a
    ld [stock],a
    ld [seconds],a
    ld a,60
    ld [subsecond],a
    ld [huntTick],a
    ld a,[packetSize]
    ld [packetLeft],a
    ld a,[wave]
    add a
    add a
    ld b,a
    ld a,[bout]
    add a
    add b
    ld [spawnIndex],a
    ld a,[objective]
    cp HUNT
    ret nz
    ld a,52
    ld [huntWait],a
    ld a,[packetSize]
    ld [stock],a
    ret

; A fatal collision always takes precedence over an objective.
checkObjective:
    ld a,[objective]
    cp DUEL
    jp z,draw
    and a
    jr nz,.count
    ld hl,subsecond
    dec [hl]
    jp nz,draw
    ld [hl],60
    ld hl,seconds
    dec [hl]
    jp nz,draw
    jr .won
.count:
    ld a,[remaining]
    and a
    jp nz,draw
.won:
    ld a,$50
    call points
    ld a,[boutCount]
    ld hl,bout
    cp [hl]
    jr nz,.break
    call bossRound
    jp nz,waveClear
.break:
    ; No kills, contact or rewards for enemies cleared at the bell.
    call emptyRing
    xor a
    ld [cueCount],a
    ld [chainTime],a
    ld [blastStep],a
    ld [novaBuffer],a
    ld [healed],a
    ld hl,rockets
    ld bc,SHOTS*4
    call clear
    ld a,[recoverAfter]
    and a
    jr z,.time
    ld hl,heart
    ld a,[hl]
    cp HEARTS
    jr nc,.time
    inc [hl]
    ld a,1
    ld [healed],a
.time:
    ld a,120
    ld [restTicks],a
    call interlude
    jp draw

emptyRing:
    ld hl,enemies
    ld bc,(MOBS+1)*MOB_SIZE
    call clear
    ld hl,traffic
    ld bc,160
    jp clear

; First part of a break pays the previous wave, last part previews the
; next. Keep walking, sweeping up crystals and recharging. Surge is held.
rest:
    ld hl,time
    inc [hl]
    COOL invincible
    COOL hurt
    COOL dashWait
    COOL novaWait
    COOL fireWait
    COOL dashBuffer
    COOL proc
    COOL leadWait
    COOL alertWait
    ; Dashes can cross the opening bell. Hold Nova for live enemies.
    ld hl,input_pressed
    res 5,[hl]
    call steer
    call friendPos
    call burst
    call collect
    ld hl,restTicks
    dec [hl]
    jp z,openBout
    ld a,[hl]
    cp 78
    jp nz,draw
    ld a,[objective]
    cp DUEL
    jp z,draw
    ; Restore the board at the very end, including any unclaimed drops.
    ld hl,bout
    inc [hl]
    call loadBout
    ld a,[objective]
    cp DUEL
    jr nz,.choice
    ld a,108
    ld [restTicks],a
    call dockBell
    jp draw
.choice:
    ld a,[bout]
    cp 3
    jp nz,draw
    ld a,[wave]
    cp DOCK
    jp c,draw
    call draw
    xor a
    ld [cursor],a
    ld a,FAVOR
    ld [mode],a
    ld a,12
    ld [confirmGuard],a
    call silence
    call starSound
    jp favorCard

; Draw a fresh floor at each opening. Drop expiry, any cues on those
; cells and transient attack sprites from the collection break end here.
openBout:
    call goalColors
    ld hl,drops
    ld bc,DROPS*4
    call clear
    ld hl,spawnWait
    ld bc,dockLast-spawnWait
    ld a,[spawnIndex]
    push af
    call clear
    pop af
    ld [spawnIndex],a
    xor a
    ld [dockGuards],a
    ld [dropHead],a
    ld [waveHeart],a
    ld [heartSlot],a
    ld [heartInk],a
    ld [blastStep],a
    ld [tileCount],a
    ld [storedEnd],a
    ld [takenTicks],a
    ld [healed],a
    ld [barTint],a
    ld hl,runnerDue
    ld bc,storedEnd-runnerDue
    call clear
    ld hl,spark
    ld bc,SPARKS*4
    call clear
    ld a,2
    ld [swapScene],a
    ld a,[objective]
    and 2
    ld [noLoot],a
    ld a,[objective]
    cp DUEL
    jr z,.boss
    call click
    jp draw
.boss:
    ; Snapshot before the boss (or its first shot) exists. No crystal
    ; drops at entry and no clock cycles charged during a retry card.
    ld a,1
    ld [savedDuel],a
    xor a
    ld [seconds],a
    ld hl,waveVars
    ld de,duelVars
    ld bc,endVars-waveVars
    call copy
    ld hl,tour
    ld de,duelTour
    ld bc,tourEnd-tour
    call copy
enterDuel:
    ; Both first entry and retries open on exactly the same downbeat.
    call startBeat
    call bossEnter
    call friendPos
    jp draw

retryStage:
    ld a,[savedDuel]
    and a
    jp z,startWave
    call emptyRing
    ld hl,drops
    ld bc,DROPS*4
    call clear
    ld hl,duelVars
    ld de,waveVars
    ld bc,endVars-waveVars
    call copy
    ld hl,duelTour
    ld de,tour
    ld bc,tourEnd-tour
    call copy
IF DEF(COLLECTION)
    xor a
    ld [sCourtFrom],a
ENDC
    ld a,PLAY
    ld [mode],a
    ld a,2
    ld [swapScene],a
    jp enterDuel

interlude:
    ld a,28
    ld [alertWait],a
    ld hl,.notes
    jp melody
.notes:
    db 5
    dw 1547
    db 5
    dw 1714
    db 6
    dw 1798
    db 10
    dw 1881
    db 0
