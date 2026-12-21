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
    ld hl,huntStub
    ld de,courtHunt
    ld bc,huntStubEnd-huntStub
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
    ; Only the upgrade editor opens without an arena to swap in.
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

; Keep the larger hunt routine in Court's map bank. Like courtArt,
; return to the home bank before touching sound, save or card code.
huntStub:
    ld a,BANK(boards)
    ld [$2000],a
    call courtHunt + (.enter - huntStub)
    ld a,SURVIVAL_BANK
    ld [$2000],a
    ret
.enter:
    jp hl
huntStubEnd:
ASSERT huntStubEnd - huntStub <= 16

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
    ; Keep the last turn or dash off a clear. Select stays immediate.
    ; Also guard B separately against a trailing Nova.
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
    cp FAVOR
    jp z,chooseFavor
IF DEF(COLLECTION)
    cp POWERS
    jr nz,.card
    call PowerExample
    jp editPowers
.card:
    cp PAUSED
    jr z,.resume
    RESULT_KEYS
    bit 5,a
    jp nz,ArcadeMap
    bit 7,a
    jp nz,openUpgrades
    bit 4,a
    ret z
    ld a,[mode]
    cp NEXT
    jp z,.advance
    cp WON
    jp z,FinalResult
    jp startWave
ELSE
    cp CHOOSE
    jp z,.upgrade
    cp PAUSED
    jp z,.resume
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
    jp newRun
.continue:
    ld a,[input_pressed]
    and CONFIRM
    ret z
    jp .advance
ENDC
.resume:
IF DEF(COLLECTION)
    ldh a,[hCardKind]
    cp 3
    jr z,.guide
    ld a,[input_pressed]
    bit 7,a
    jr nz,.continueGame
    bit 5,a
    jr nz,.resumeNow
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
    jp CourtGuide
.guide:
    call PowerExample
    ld a,[input_pressed]
    bit 5,a
    jp nz,makeCard
.continueGame:
ENDC
    ld a,[input_pressed]
    and CONFIRM
    ret z
.resumeNow:
    ld a,PLAY
    ld [mode],a
    ld a,3
    ld [swapScene],a
    call wakeBass
    ret
IF !DEF(COLLECTION)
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
    call upgradeSlot
    ld a,[hl]
    cp 2
    ret nc
    inc [hl]
ENDC
.advance:
    ld hl,wave
    inc [hl]
IF DEF(COLLECTION)
    jp startWave
ELSE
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
ENDC

newRun:
IF !DEF(COLLECTION)
    ; A direct encore reuses the boot sheet. A collection launch
    ; always installs the complete sheet itself.
    ld a,[wave]
    cp FINAL
    jr nz,.fresh
    call vblank
    ld hl,restoreVenues
    call courtArt
.fresh:
ENDC
    ld hl,runVars
    ld bc,endVars-runVars
    call clear
startWave:
    ld a,[wave]
    cp FINAL
    jr nz,.regular
    ; While the card or crown is still visible, use its own blank for
    ; the 112 Stage 9 patterns. No artwork streams during the duel.
    call vblank
    ld hl,loadGrounds
    call courtHunt
    CHECK_EXIT best
.regular:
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
    ld [sCourtGain],a
    ld [sCourtFrom],a
    call equipOne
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
    call startTour
    CHECK_EXIT best
    call makeFloor
    call friendPos
    call draw
    ld a,2
    ld [swapScene],a
    ret

IF !DEF(COLLECTION)
afterWave: db CHOOSE,CHOOSE,NEXT,CHOOSE,NEXT,CHOOSE,NEXT,NEXT,WON
ASSERT @ - afterWave == LAST_WAVE+1
ENDC

bossRound:
    ld a,[wave]
    cp DOZER
    ret z
    cp KEEPER
    ret z
    cp CHAMPIONSHIP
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
    ld a,[restTicks]
    and a
    jp nz,rest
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
    jp checkObjective
waveClear:
    ld a,$50
    call points
    ; Transfer the old fourth heart's 100 points to completion.
    ; Full-health clears retain their value on existing scoreboards.
    ld a,$60
    call points
    ld a,[wasHit]
    and a
    jr nz,.hearts
    ld a,$50
    call points
.hearts:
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
    ld a,[wave]
    cp LAST_WAVE
    ld a,NEXT
    jr nz,.done
    ld a,WON
ELSE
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
ENDC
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
IF DEF(COLLECTION)
    call GuardBack
ENDC
    ld a,DEAD
    ld [mode],a
    ld a,12
    ld [confirmGuard],a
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
    ld [hunterEcho],a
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
    call friendPos          ; finish the orbit while the defeated boss breaks up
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
INCLUDE "survival/program.asm"
INCLUDE "survival/rounds.asm"
INCLUDE "survival/announcer.asm"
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
MACRO VENUE_DMA
    ASSERT (\1) % 16 == 0
    ld a,HIGH(\1)
    ldh [$ff51],a
    ld a,LOW(\1)
    ldh [$ff52],a
    ld a,$08
    ldh [$ff53],a
    xor a
    ldh [$ff54],a
    ld a,112-1
    ldh [$ff55],a
    ret
ENDM
IF !DEF(COLLECTION)
restoreVenues:
    VENUE_DMA tiles+128*16
ENDC
SECTION "Survival boards", ROMX, BANK[12], ALIGN[4]
boards: INCBIN "build/survival/boards.bin"
ASSERT @ - boards == 2*MAPLEN*(1+LAST_WAVE)
grounds: INCBIN "build/survival/grounds.bin"
ASSERT @ - grounds == 112*16
loadGrounds:
    VENUE_DMA grounds
PURGE VENUE_DMA
INCLUDE "survival/hunt.asm"
SECTION "Court shutters", ROMX, BANK[SURVIVAL_ART], ALIGN[4]
DockFrames: INCBIN "build/survival/hatches.bin"
ASSERT @ - DockFrames == 6*160
SECTION "Survival data", ROMX, BANK[SURVIVAL_BANK]
INCLUDE "build/survival/assets.inc"
