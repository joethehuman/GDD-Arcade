; Arcade Survival. This game shares the campaign's art, pad and sound
; routines. Build with `make survival` independently from the adventure.
INCLUDE "survival/state.inc"

SECTION "Survival", ROMX, BANK[SURVIVAL_BANK]
SurvivalBoot::
boot:
    di
    ld sp,$dfff
    xor a
    ld [$ffff],a
    ldh a,[rLCDC]
    bit 7,a
    call nz,vblank
    xor a
    ldh [rLCDC],a
    ldh [$ff42],a
    ldh [$ff43],a
    ld a,1
    ldh [$ff70],a
    ; Color-only cartridge. Switch once, with joypad lines deselected.
    ld a,$30
    ldh [rP1],a
    ldh a,[$ff4d]
    bit 7,a
    jr nz,.fast
    ld a,1
    ldh [$ff4d],a
    stop
.fast:
    ld hl,allVars
    ld bc,endVars-allVars
    call clear
    RESTORE_BEST best
    CHECK_EXIT best
    ld hl,dmaCode
    ld de,transfer
    ld bc,dmaEnd-dmaCode
    call copy
    ld hl,tiles
    ld de,$8000
    xor a
    ldh [rVBK],a
    BANK_COPY tiles, tilesEnd-tiles
    CHECK_EXIT best
    ld a,1
    ldh [rVBK],a
    ld hl,actors
    ld de,$8000
    BANK_COPY actors, actorsEnd-actors
    CHECK_EXIT best
    xor a
    ldh [rVBK],a
    call initAudio
    call setRamps
IF DEF(COLLECTION)
    ld a,[sArena]
    dec a
    cp 9
    jr nc,.title
    ld hl,sArena+4
    ld de,runVars
    ld bc,waveVars-runVars
    call copy
    ld a,[sArena+14]
    cp CHOOSE
    jr z,.choice
    call startWave
    jr .ready
.choice:
    ld [mode],a
    ld hl,banked
    ld de,score
    ld bc,SCORE_SNAPSHOT
    call copy
    ld a,2
    ld [cursor],a
    call nextPower
.title:
ENDC
    call makeCard
.ready:
    CHECK_EXIT best
    call present
    CHECK_EXIT best
.loop:
    call vblank
    call present
    call input_update
    LEAVE_ON_SELECT best
    ld hl,logicTick
    inc [hl]
    call advance
    call audio
    ldh a,[rLY]
    ld [lastLine],a
    jr .loop

vblank:
.active:
    ldh a,[rLY]
    cp 144
    jr nc,.active
.wait:
    ldh a,[rLY]
    cp 144
    jr c,.wait
    ret

dmaCode:
    ld a,HIGH(shadow)
    ldh [$ff46],a
    ld a,40
.loop:
    dec a
    jr nz,.loop
    ret
dmaEnd:

; HL source, DE destination, BC length. Composition happens outside VBlank.
copy:
    ld a,[hl+]
    ld [de],a
    inc de
    dec bc
    ld a,b
    or c
    jr nz,copy
    ret
clear:
    xor a
    ld [hl+],a
    dec bc
    ld a,b
    or c
    jr nz,clear
    ret

advance:
    ld hl,confirmGuard
    ld a,[hl]
    and a
    jr z,.ready
    dec [hl]
    ; Keep a last-second turn or dash from moving a new card's cursor.
    ; Select was polled first and retry has no delay.
    xor a
    ld [input_pressed],a
.ready:
    ld a,[mode]
    cp PLAY
    jp z,tick
    cp VICTORY
    jp z,bossFinish
    cp CHOOSE
    jr z,.upgrade
    cp PAUSED
    jr z,.resume
    cp NEXT
    jr z,.continue
    cp DEAD
    jr nz,.other
    ld a,[input_pressed]
    and A_PRESS
    ret z
    jp startWave
.other:
    ld a,[input_pressed]
    and CONFIRM
    ret z
IF DEF(COLLECTION)
    ld a,[mode]
    cp WON
    jr nz,.begin
.exit:
    ld hl,best
    jp ArcadeExit
.begin:
ENDC
    jp newRun
.continue:
    ld a,[input_pressed]
    and CONFIRM
    ret z
IF DEF(COLLECTION)
    ld a,[sPractice]
    and a
    jp nz,.exit
ENDC
    jr .advance
.resume:
    ld a,[input_pressed]
    and CONFIRM
    ret z
    ld a,PLAY
    ld [mode],a
    ld a,3
    ld [swapScene],a
    call wakeBass
    ret
.upgrade:
    ld a,[input_pressed]
    and CONFIRM
    jr nz,.accept
    ld a,[input_pressed]
    and %01001001
    jr nz,.down
    ld a,[input_pressed]
    and %00000110
    ret z
    ld a,[cursor]
    and a
    jr nz,.up
    ld a,3
.up:
    dec a
    ld [cursor],a
    call upgradeSlot
    ld a,[hl]
    cp 2
    jr c,.select
    ld a,[cursor]
    and a
    jr nz,.up
    ld a,3
    jr .up
.down:
    call nextPower
.select:
    call click
    jp makeCard
.accept:
IF DEF(COLLECTION)
    ld a,[sPractice]
    and a
    jp nz,.exit
ENDC
    call upgradeSlot
    ld a,[hl]
    cp 2
    ret nc
    inc [hl]
.advance:
    ld hl,wave
    inc [hl]
    jr startWave

; At most three upgrades have been taken on entry to a choice screen.
; At least two rows are therefore always available.
nextPower:
    ld a,[cursor]
    inc a
    cp 3
    jr c,.store
    xor a
.store:
    ld [cursor],a
    call upgradeSlot
    ld a,[hl]
    cp 2
    jr nc,nextPower
    ret
upgradeSlot:
    ld a,[cursor]
    ld e,a
    ld d,0
    ld hl,upgrades
    add hl,de
    ret

newRun:
    ld hl,runVars
    ld bc,endVars-runVars
    call clear
startWave:
    xor a
    ld [confirmGuard],a
    ld hl,waveVars
    ld bc,endVars-waveVars
    call clear
    ld hl,shadow
    ld bc,160
    call clear
    ld hl,enemies
    ld bc,(MOBS+1)*MOB_SIZE
    call clear
    ld hl,traffic
    ld bc,160
    call clear
    ld hl,drops
    ld bc,DROPS*4
    call clear
    ld hl,banked
    ld de,score
    ld bc,SCORE_SNAPSHOT
    call copy
    ld a,PLAY
    ld [mode],a
    ld a,80
    ld [px],a
    ld a,72
    ld [py],a
    ld a,8
    ld [facing],a
    ld a,HEARTS
    ld [heart],a
    ld a,60
    ld [subsecond],a
    ld a,[wave]
    cp DOCK
    jr z,.duration
    add a
    add a
    ld [spawnIndex],a
.duration:
    ld a,[wave]
    ld e,a
    ld d,0
    ld hl,durations
    add hl,de
    ld a,[hl]
    ld [seconds],a
    ld a,4
    ld [tally],a
.seed:
    call spawn
    ld hl,tally
    dec [hl]
    jr nz,.seed
    call startBeat
    CHECK_EXIT best
    call makeFloor
    call friendPos
    call draw
IF DEF(COLLECTION)
    call SaveWave
ENDC
    ld a,2
    ld [swapScene],a
    ret

IF DEF(COLLECTION)
SaveWave:
    ld hl,runVars
    ld de,sArena+4
    ld bc,waveVars-runVars
    call copy
    ld a,[mode]
    ld [sArena+14],a
    cp WON
    jr z,.won
    cp NEXT
    jr nz,.check
    ld hl,sArena+4
    inc [hl]
.check:
    ld a,[sArena+4]
    inc a
    ld hl,sArena+14
    ld b,a
    ld a,[hl]
    cp CHOOSE
    ld a,b
    jr nz,.store
    inc a
    jr .store
.won:
    ld a,$ff
.store:
    ld [sArena],a
    ld hl,best
    jp CommitRun
ENDC
durations: db 20,24,12,22,24,12,26,28,12
ASSERT @ - durations == LAST_WAVE+1
afterWave: db CHOOSE,CHOOSE,NEXT,CHOOSE,NEXT,CHOOSE,NEXT,NEXT,WON
ASSERT @ - afterWave == LAST_WAVE+1

bossRound:
    ld a,[wave]
    cp DOZER
    ret z
    cp KEEPER
    ret z
    cp FINAL
    ret

tick:
    ld a,[input_pressed]
    bit 7,a
    jr z,.run
    ld a,PAUSED
    ld [mode],a
    call silence
    jp makeCard
.run:
    ld hl,time
    inc [hl]
    call clocks
    call steer
    call waveSpawn
    call herd
    call dozer
    call friendPos
    call burst
    call bites
    call cast
    call missiles
    call collect
    call contact
    call record
    ld a,[heart]
    and a
    jp z,loss
    ld a,[bossDown]
    and a
    jp nz,knockout
    ld a,[seconds]
    and a
    jp z,draw
    ld hl,subsecond
    dec [hl]
    jp nz,draw
    ld [hl],60
    ld hl,seconds
    dec [hl]
    jp nz,draw
    call bossRound
    jr nz,waveClear
    call bossEnter
    jp draw
waveClear:
    ld a,[heart]
    ld b,a
.bonus:
    ld a,$10
    call points
    dec b
    jr nz,.bonus
    call record
    ld hl,score
    ld de,banked
    ld bc,SCORE_SNAPSHOT
    call copy
    ld a,[wave]
    ld e,a
    ld d,0
    ld hl,afterWave
    add hl,de
    ld a,[hl]
    cp CHOOSE
    jr nz,.done
    ld a,2
    ld [cursor],a
    call nextPower
    ld a,CHOOSE
.done:
IF DEF(COLLECTION)
    ld b,a
    ld a,[sPractice]
    and a
    ld a,b
    jr z,.normal
    ld a,WON
.normal:
ENDC
    ld [mode],a
    ld a,16
    ld [confirmGuard],a
    call silence
IF DEF(COLLECTION)
    call SaveWave
ENDC
    call victorySound
    jp makeCard
loss:
    ld a,DEAD
    ld [mode],a
    call silence
    call defeatSound
    jp makeCard

; Freeze the ordinary threats for a short final hit. The damaged pose
; breaks into a lavender ring at the exact center where the boss fell.
knockout:
    ld a,VICTORY
    ld [mode],a
    xor a
    ld [cueCount],a
    ld [bossState],a
    ld a,28
    ld [curtain],a
    ld a,[bx]
    ld [blastX],a
    ld a,[by]
    ld [blastY],a
    ld a,5
    ld [blastPower],a
    ld a,1
    ld [blastStep],a
    call silence
    call blastSound
    jp draw
bossFinish:
    ld hl,curtain
    dec [hl]
    jp z,waveClear
    ld hl,time
    inc [hl]
    ld a,[curtain]
    cp 22
    jp nc,draw
    ld b,a
    ld a,22
    sub b
    srl a
    inc a
    ld [blastStep],a
    jp draw

; Score is awarded in packed decimal tens. Clamp instead of wrapping.
points:
    push hl
    ld hl,score
    add [hl]
    daa
    ld [hl+],a
    ld a,[hl]
    adc 0
    daa
    ld [hl+],a
    ld a,[hl]
    adc 0
    daa
    ld [hl],a
    jr nc,.ok
    ld a,$99
    ld [hl-],a
    ld [hl-],a
    ld [hl],a
.ok:
    pop hl
    ret
record:
    ld a,[best+2]
    ld b,a
    ld a,[score+2]
    cp b
    ret c
    jr nz,.new
    ld a,[best+1]
    ld b,a
    ld a,[score+1]
    cp b
    ret c
    jr nz,.new
    ld a,[best]
    ld b,a
    ld a,[score]
    cp b
    ret c
    ret z
.new:
    ld a,[score]
    ld [best],a
    ld a,[score+1]
    ld [best+1],a
    ld a,[score+2]
    ld [best+2],a
    ret

DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "src/input.asm"
INCLUDE "src/sound.asm"
INCLUDE "survival/player.asm"
INCLUDE "survival/crowd.asm"
INCLUDE "survival/combat.asm"
INCLUDE "survival/display.asm"
INCLUDE "survival/signals.asm"
INCLUDE "survival/sprites.asm"
INCLUDE "survival/audio.asm"

SECTION "Survival tiles", ROMX, BANK[SURVIVAL_ART]
tiles: INCBIN "build/survival/tiles.bin"
tilesEnd:
actors: INCBIN "build/survival/sprites.bin"
actorsEnd:
SECTION "Survival boards", ROMX, BANK[12]
boards: INCBIN "build/survival/boards.bin"
ASSERT @ - boards == 2*MAPLEN*(1+LAST_WAVE)
SECTION "Survival data", ROMX, BANK[SURVIVAL_BANK], ALIGN[4]
DockFrames: INCBIN "build/survival/hatches.bin"
ASSERT @ - DockFrames == 6*160
INCLUDE "build/survival/assets.inc"
