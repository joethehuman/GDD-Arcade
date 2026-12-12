; Arcade Survival. This 32 KiB ROM shares the campaign's art, pad and sound
; routines. Build with `make survival` independently from the adventure.
INCLUDE "survival/state.inc"

IF DEF(ARCADE)
SECTION "Survival", ROMX, BANK[SURVIVAL_BANK]
SurvivalBoot::
ELSE
SECTION "Header", ROM0[$100]
    nop
    jp boot
    ds $150 - @,0

SECTION "Arcade", ROM0[$150]
ENDC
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
IF DEF(ARCADE)
    RESTORE_BEST best
ENDC
    ld hl,dmaCode
    ld de,transfer
    ld bc,dmaEnd-dmaCode
    call copy
    ld hl,tiles
    ld de,$8000
IF DEF(ARCADE)
    xor a
    ldh [rVBK],a
    BANK_COPY tiles, tilesEnd-tiles
ELSE
    ld bc,tilesEnd-tiles
    xor a
    ldh [rVBK],a
    call copy
ENDC
    ld a,1
    ldh [rVBK],a
    ld hl,actors
    ld de,$8000
IF DEF(ARCADE)
    BANK_COPY actors, actorsEnd-actors
ELSE
    ld bc,actorsEnd-actors
    call copy
ENDC
    xor a
    ldh [rVBK],a
    call initAudio
    call setRamps
    call makeCard
    call present
.loop:
    call vblank
    call present
    call input_update
IF DEF(ARCADE)
    LEAVE_ON_SELECT best
ENDC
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
    ; Don't turn a last-second dash into a purchase or a late Nova into a
    ; discarded run. Ignore fresh confirms for a quarter second. Retry
    ; from a loss stays immediate, and a held button never becomes a press.
    ld a,[mode]
    cp DEAD
    ld a,[input_pressed]
    jr z,.retryOnly
    and ~CONFIRM & $ff
    jr .mask
.retryOnly:
    and ~B_PRESS & $ff
.mask:
    ld [input_pressed],a
.ready:
    ld a,[mode]
    cp PLAY
    jp z,tick
    cp CHOOSE
    jr z,.upgrade
    cp PAUSED
    jr z,.resume
    cp DEAD
    jr nz,.other
    ld a,[input_pressed]
    and B_PRESS
    jr nz,newRun
    ld a,[input_pressed]
    and CONFIRM
    ret z
    jr startWave
.other:
    ld a,[input_pressed]
    and CONFIRM
    ret z
    jr newRun
.resume:
    ld a,[input_pressed]
    and CONFIRM
    ret z
    ld a,PLAY
    ld [mode],a
    ld a,3
    ld [swapScene],a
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
    jr .select
.down:
    ld a,[cursor]
    inc a
    cp 3
    jr c,.select
    xor a
.select:
    ld [cursor],a
    call click
    jp makeCard
.accept:
    ld a,[cursor]
    ld e,a
    ld d,0
    ld hl,upgrades
    add hl,de
    inc [hl]
    ld hl,wave
    inc [hl]
    jr startWave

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
    ld bc,5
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
    add a
    add a
    ld [spawnIndex],a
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
IF DEF(ARCADE)
    CHECK_EXIT best
ENDC
    call makeFloor
    call friendPos
    call draw
    ld a,2
    ld [swapScene],a
    ret

durations: db 20,24,12

tick:
    ld a,[input_pressed]
    bit 7,a
    jr z,.run
    ld a,PAUSED
    ld [mode],a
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
    jr z,.lost
    ld a,[bossDown]
    and a
    jr nz,.clear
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
    ld a,[wave]
    cp 2
    jr nz,.clear
    call bossEnter
    jp draw
.clear:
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
    ld bc,5
    call copy
    ld a,[wave]
    cp 2
    ld a,CHOOSE
    jr nz,.done
    ld a,WON
.done:
    ld [mode],a
    ld a,16
    ld [confirmGuard],a
    call victorySound
    jp makeCard
.lost:
    ld a,DEAD
    ld [mode],a
    ld a,16
    ld [confirmGuard],a
    call defeatSound
    jp makeCard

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
    ld [hl],a
    jr nc,.ok
    ld a,$99
    ld [hl-],a
    ld [hl],a
.ok:
    pop hl
    ret
record:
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
.new:
    ld a,[score]
    ld [best],a
    ld a,[score+1]
    ld [best+1],a
    ret

DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "src/input.asm"
INCLUDE "src/sound.asm"
INCLUDE "survival/player.asm"
INCLUDE "survival/crowd.asm"
INCLUDE "survival/combat.asm"
INCLUDE "survival/display.asm"
INCLUDE "survival/sprites.asm"
INCLUDE "survival/audio.asm"

IF DEF(ARCADE)
SECTION "Survival tiles", ROMX, BANK[SURVIVAL_ART]
ELSE
SECTION "Arcade art", ROMX, BANK[1]
ENDC
tiles: INCBIN "build/survival/tiles.bin"
tilesEnd:
actors: INCBIN "build/survival/sprites.bin"
actorsEnd:
IF DEF(ARCADE)
SECTION "Survival data", ROMX, BANK[SURVIVAL_BANK]
ENDC
boards: INCBIN "build/survival/boards.bin"
INCLUDE "build/survival/assets.inc"
