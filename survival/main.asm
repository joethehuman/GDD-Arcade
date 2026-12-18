; Arcade Survival. This game shares the campaign's art and pad routines.
; Build with `make survival` independently from the adventure.
INCLUDE "survival/state.inc"

SECTION "Survival", ROMX, BANK[SURVIVAL_BANK]
SurvivalBoot::
boot:
    di
    ld sp,$dfff
    xor a
    ld [$ffff],a
IF !DEF(COLLECTION)
    ldh a,[rLCDC]
    bit 7,a
    call nz,vblank
    xor a
    ldh [rLCDC],a
ELSE
    xor a
ENDC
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
    ld hl,courtStub
    ld de,courtArt
    ld bc,courtStubEnd-courtStub
    call copy
IF DEF(COLLECTION)
    xor a
    ldh [rVBK],a
    ASSERT tilesEnd-tiles > 2048
    BOOT_TILES tiles,$8000,128,SURVIVAL_ART
    BOOT_TILES tiles+2048,$8800,(tilesEnd-tiles)/16-128,SURVIVAL_ART
    ld a,1
    ldh [rVBK],a
    BOOT_TILES actors,$8000,128,SURVIVAL_ART
    ; Load sprite colors with the display active before the final page.
    call setRamps
    BOOT_TILES actors+2048,$8800,(actorsEnd-actors)/16-128,SURVIVAL_ART
ELSE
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
    BANK_COPY actors, 128*16
    ; The LCD is off. Load the upper half in one CGB General DMA
    ; instead of adding another frame of latency to a map retry.
    ld hl,upperPatterns
    call courtArt
    CHECK_EXIT best
ENDC
    xor a
    ldh [rVBK],a
    call initAudio
IF DEF(COLLECTION)
    call enterCourt
    CHECK_EXIT best
    call vblank
    ; Stage entry installs its own background. The lesson and rank
    ; editor use the same HUD inks, but have no game scene to swap.
    ld a,[mode]
    cp PLAY
    call nz,bgRamps
ELSE
    call setRamps
    call makeCard
ENDC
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

; A private call through HL to bank 5. Like the DMA loop this runs
; from RAM, so neither the switch nor the return can page out its own
; instructions. Both entry points keep interrupts disabled. No nested
; calls to the collection while this bank is active.
courtStub:
    ld a,SURVIVAL_ART
    ld [$2000],a
    call courtArt + (.enter - courtStub)
    ld a,SURVIVAL_BANK
    ld [$2000],a
    ret
.enter:
    jp hl
courtStubEnd:
ASSERT courtStubEnd - courtStub <= 16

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
    ; Keep a trailing turn or dash off the upgrade card. Start and
    ; Select stay immediate. The shared clear card guards B separately.
IF DEF(COLLECTION)
    ld a,[input_pressed]
    and B_PRESS | $80
ELSE
    xor a
ENDC
    ld [input_pressed],a
.ready:
    ld a,[mode]
    cp PLAY
    jp z,tick
    cp VICTORY
    jp z,bossFinish
IF DEF(COLLECTION)
    cp POWERS
    jr nz,.pickCard
    call PowerExample
    jp editPowers
.pickCard:
    cp CHOOSE
    jr nz,.cleared
    ; Only a clear uses the Nova-to-Retry guard. A pending choice
    ; opened from the map accepts the first B edge after release.
    ld a,[sEdit]
    and a
    jr z,.result
    ld a,[input_pressed]
    and $a0
    jp nz,ArcadeMap
    jp .upgrade
.cleared:
    cp WON
    jr z,.result
    cp NEXT
    jr nz,.ordinary
.result:
    RESULT_KEYS
    bit 7,a
    jp nz,ArcadeMap
    bit 5,a
    jr z,.action
    jp startWave
.action:
    ld a,[mode]
    cp WON
    jr nz,.ordinary
    ld a,[input_pressed]
    and A_PRESS
    jp nz,ArcadeMap
    ret
.ordinary:
ENDC
    cp CHOOSE
    jp z,.upgrade
    cp PAUSED
    jp z,.resume
    cp NEXT
    jr z,.continue
    cp DEAD
    jr nz,.other
    ld a,[input_pressed]
IF DEF(COLLECTION)
    bit 7,a
    jp nz,ArcadeMap
ENDC
    and A_PRESS
    ret z
    jp startWave
.other:
    ld a,[input_pressed]
IF DEF(COLLECTION)
    bit 5,a
    jp nz,ArcadeMap
ENDC
    and CONFIRM
    ret z
    jp newRun
.continue:
    ld a,[input_pressed]
    and CONFIRM
    ret z
    jp .advance
.resume:
IF DEF(COLLECTION)
    ldh a,[hCardKind]
    cp 3
    jr z,.guide
    ld a,[input_pressed]
    bit 7,a
    jr nz,.continueGame
    bit 5,a
    jr nz,.help
    bit 4,a
    jr nz,.choose
    ld hl,hPauseChoice
    ld c,2
    call MovePause
    ret nc
    jp makeCard
.choose:
    ldh a,[hPauseChoice]
    and a
    jr z,.continueGame
    dec a
    jp z,ArcadeMap
.help:
    xor a
    jr .inspect
.guide:
    call PowerExample
    ld a,[input_pressed]
    bit 5,a
    jp nz,makeCard
    bit 3,a
    jr nz,.next
    bit 2,a
    jr z,.continueGame
    ld a,[cursor]
    and a
    jr nz,.previous
    ld a,3
.previous:
    dec a
    jr .inspect
.next:
    ld a,[cursor]
    inc a
    cp 3
    jr c,.inspect
    xor a
.inspect:
    ld [cursor],a
    ld hl,upgrades
    jp CourtGuide
.continueGame:
ENDC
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
IF DEF(COLLECTION)
    call PowerExample
ENDC
    ld a,[input_pressed]
    and CONFIRM
    jr nz,.accept
    ld a,[input_pressed]
IF DEF(COLLECTION)
    bit 3,a
    jr nz,.down
    bit 2,a
ELSE
    and %01001001
    jr nz,.down
    ld a,[input_pressed]
    and %00000110
ENDC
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
IF DEF(COLLECTION)
    ; Move just the highlight and preview. Keep the ribbon rotation
    ; and B release counter running independently of the D-pad.
    jp makeCard.pick
ELSE
    jp makeCard
ENDC
.accept:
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
IF DEF(COLLECTION)
    ; waveVars was cleared, including score, stars, chain, Surge and XP.
    ld [sEdit],a
    ld a,[wave]
    inc a
    ld hl,best
    call GetStageBest
ELSE
    ld hl,banked
    ld de,score
    ld bc,SCORE_SNAPSHOT
    call copy
ENDC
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
    ; Start the Green Room with a single, unobstructed target to the
    ; left. Let the first two automatic bolts fly before the pack forms.
    ld a,[wave]
    and a
    jr nz,.pack
    ld a,2
    ld [spawnIndex],a
    ld a,1
    jr .count
.pack:
    ld a,4
.count:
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
    call rememberPowers
ENDC
    ld a,2
    ld [swapScene],a
    ret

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
IF DEF(COLLECTION)
    xor a
    ldh [hPauseChoice],a
ENDC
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
IF !DEF(COLLECTION)
    call record
ENDC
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
IF !DEF(COLLECTION)
    call record
    ld hl,score
    ld de,banked
    ld bc,SCORE_SNAPSHOT
    call copy
ENDC
IF DEF(COLLECTION)
    call finishWave
    ld a,[bossDown]
    and a
    jp nz,bossCelebration
showWaveCard:
ENDC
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
    ld [mode],a
    ld a,6
    ld [confirmGuard],a
    call silence
IF DEF(COLLECTION)
    call RecordAccent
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
IF DEF(COLLECTION)
    jp waveClear
bossCelebration:
ENDC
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
    call shatterSound
    jp draw
bossFinish:
    ld hl,curtain
    dec [hl]
IF DEF(COLLECTION)
    jp z,showWaveCard
ELSE
    jp z,waveClear
ENDC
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
IF !DEF(COLLECTION)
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

ENDC
DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "src/input.asm"
INCLUDE "survival/player.asm"
INCLUDE "survival/crowd.asm"
INCLUDE "survival/combat.asm"
INCLUDE "survival/display.asm"
IF DEF(COLLECTION)
INCLUDE "survival/powers.asm"
ENDC
INCLUDE "survival/signals.asm"
INCLUDE "survival/sprites.asm"
INCLUDE "survival/audio.asm"

SECTION "Survival tiles", ROMX, BANK[SURVIVAL_ART], ALIGN[4]
tiles: INCBIN "build/survival/tiles.bin"
tilesEnd:
actors: INCBIN "build/survival/sprites.bin"
actorsEnd:
ASSERT (actors & 15) == 0
ASSERT actorsEnd - actors > 2048 && actorsEnd - actors <= 4096
IF !DEF(COLLECTION)
upperPatterns:
    ld a,HIGH(actors + 2048)
    ldh [$ff51],a
    ld a,LOW(actors + 2048)
    ldh [$ff52],a
    ld a,8
    ldh [$ff53],a
    xor a
    ldh [$ff54],a
    ld a,(actorsEnd - actors - 2048) / 16 - 1
    ldh [$ff55],a
    ret
ENDC
SECTION "Survival boards", ROMX, BANK[12]
boards: INCBIN "build/survival/boards.bin"
ASSERT @ - boards == 2*MAPLEN*(1+LAST_WAVE)
SECTION "Court shutters", ROMX, BANK[SURVIVAL_ART], ALIGN[4]
DockFrames: INCBIN "build/survival/hatches.bin"
ASSERT @ - DockFrames == 6*160
SECTION "Survival data", ROMX, BANK[SURVIVAL_BANK]
INCLUDE "build/survival/assets.inc"
