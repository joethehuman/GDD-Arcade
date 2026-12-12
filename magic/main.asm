; Magic Platformer • standalone CGB arcade experiment for Goddamnit Donut.
; The project keeps its original campaign target. This image is ROM-only.
INCLUDE "magic/defs.inc"
INCLUDE "build/magic/art.inc"

IF DEF(ARCADE)
SECTION "Magic tiles", ROMX, BANK[MAGIC_ART]
ELSE
SECTION "Arcade data", ROMX[$4000], BANK[1]
ENDC
Background: INCBIN "build/magic/bg.2bpp"
.end:
Objects: INCBIN "build/magic/objects.2bpp"
.end:
IF DEF(ARCADE)
SECTION "Magic data", ROMX, BANK[MAGIC_BANK], ALIGN[4]
ENDC
ObjColors: INCBIN "build/magic/objects.pal"
ResultMap: INCBIN "build/magic/results.map"
FOR I, 3
Map{d:I}: INCBIN "build/magic/stage{d:I}.map"
Colors{d:I}: INCBIN "build/magic/stage{d:I}.pal"
ENDR
FOR I, 3
Actors{d:I}: INCBIN "build/magic/stage{d:I}.dat"
ENDR
Stages:
    INCLUDE "build/magic/stages.inc"


IF DEF(ARCADE)
SECTION "Magic", ROMX, BANK[MAGIC_BANK]
MagicBoot::
ELSE
SECTION "Cartridge", ROM0[$100]
    nop
    jp Boot
    ds $150 - @, 0

SECTION "Magic", ROM0[$150]
ENDC
Boot:
    di
    ld sp,$d000
    ldh a,[rLCDC]
    bit 7,a
    call nz,WaitBlank
    xor a
    ldh [rLCDC],a
    ldh [rSCX],a
    ldh [rSCY],a
    ldh [rVBK],a
    ld hl,wSession
    ld b,wAttemptEnd-wSession
    call Clear
IF DEF(ARCADE)
    RESTORE_BEST wBest
ENDC
    ld hl,DMA
    ld de,hTransfer
    ld b,DMA.end-DMA
    call Copy
    call InitGraphics
    call InitSound
    call LoadStage
    call Draw
    call Present
.frame:
    call WaitBlank
    call input_update
    call Present
IF DEF(ARCADE)
    ; Keep the OAM and HUD writes at the original VBlank offset.
    ld a,[input_held]
    LEAVE_ON_SELECT wBest
ENDC
    call Update
    call Draw
    ldh a,[rLY]
    ld [wCpuLine],a
    ld hl,wFrame
    inc [hl]
    jr .frame

; The result screen uses the second map. Swap the next arena into the
; hidden map in one blanking period, then restore play at the next one.
LoadStage:
    call StageEntry
    ld a,[hli]
    ld d,[hl]
    ld e,a
    inc hl
    ld a,[hli]
    ld [wPalette],a
    ld a,[hli]
    ld [wPalette+1],a
    ld h,d
    ld l,e
    ldh a,[rLCDC]
    bit 7,a
    call nz,WaitBlank
    ld de,$9800
    call CopyPage
IF DEF(ARCADE)
    CHECK_EXIT wBest
ENDC
    ldh a,[rLCDC]
    bit 7,a
    call nz,WaitBlank
    call Tint
IF DEF(ARCADE)
    CHECK_EXIT wBest
ENDC
ResetStage:
    ld hl,wAttempt
    ld b,wAttemptEnd-wAttempt
    call Clear
    ld hl,wCheckpoint
    ld de,wScore
    ld b,2
    call Copy
    call StageEntry
    ld de,4
    add hl,de
    ld a,[hli]
    ld e,a
    ld a,[hli]
    ld d,a
    ld a,[hli]
    ld [wX],a
    ld a,[hl]
    ld [wLeft],a
    ld h,d
    ld l,e
    ld de,wActors
    ld b,ACTOR_COUNT*ACTOR_SIZE
    call Copy
    ld a,l
    ld [wLedges],a
    ld a,h
    ld [wLedges+1],a
    ld a,FLOOR_Y
    ld [wY],a
    ld a,1
    ld [wGround],a
    ld a,5
    ld [wCoyote],a
    ld a,3
    ld [wHp],a
    ld a,TIMER_START
    ld [wSeconds],a
    ret

StageEntry:
    ld a,[wStage]
    add a
    add a
    add a
    ld c,a
    ld b,0
    ld hl,Stages
    add hl,bc
    ret

Update:
    call Music
    ld a,[wMode]
    cp RESULTS
    jp z,NextStage
    cp CELEBRATE
    jp z,Celebrate
    cp DEAD
    jr z,.retry
    cp PAUSED
    jr z,.resume
    cp READY
    jr nz,.playing
    ; A held through a retry/result cannot wake a new arena. Require
    ; a fresh movement, jump or cast before the first enemy takes a step.
    ld a,[input_pressed]
    and %00110011
    ret z
    jr .go
.resume:
    ld a,[input_pressed]
    bit PAD_START,a
    ret z
    ld a,PLAY
    ld [wMode],a
    ret
.retry:
    ld a,[input_pressed]
    bit PAD_A,a
    jp nz,ResetStage
    ret
.playing:
    ld a,[input_pressed]
    bit PAD_START,a
    jr z,.go
    ld a,PAUSED
    ld [wMode],a
    ret
.go:
    ld a,PLAY
    ld [wMode],a
    ld a,[input_pressed]
    bit PAD_B,a
    jr z,.jump
    ld a,7
    ld [wCastBuffer],a
.jump:
    ld a,[input_pressed]
    bit PAD_A,a
    jr z,.impact
    ld a,7
    ld [wBuffered],a
.impact:
    ld hl,wFreeze
    ld a,[hl]
    and a
    jr z,.step
    dec [hl]
    ret
.step:
    call Clock
    call MoveFoes
    call MoveDonut
    call Magic
    ld hl,wCastBuffer
    call CountDown
    call Pounce
    call RefreshLinks
    call Hurt
    ld a,[wHp]
    and a
    jr nz,.checkClear
    ld a,DEAD
    ld [wMode],a
    ret
.checkClear:
    ld a,[wLeft]
    and a
    ret nz
    ld a,CELEBRATE
    ld [wMode],a
    ld a,37
    ld [wCountdown],a
    xor a
    ld [wBoltTime],a
    ld [wVX],a
    ret

Celebrate:
    ld hl,wCountdown
    dec [hl]
    jr z,.bonus
    ld hl,wTicks
    inc [hl]
    ld hl,wGuard
    call CountDown
    ld hl,wSoftLanding
    call CountDown
    call MoveFoes
    jp Fall
.bonus:
    ; Round the visible time to tens of points. No pass/fail timer.
    ld a,[wSeconds]
    call Decimal
    ld c,a
    ld b,0
    call Award
    ld a,RESULTS
    ld [wMode],a
    call FormatCard
    jp Fanfare

NextStage:
    ld a,[input_pressed]
    bit PAD_A,a
    ret z
    ld a,[wStage]
    inc a
    cp 3
    jr z,.again
    ld [wStage],a
    ld hl,wScore
    ld de,wCheckpoint
    ld b,2
    call Copy
    jp LoadStage
.again:
    xor a
    ld [wStage],a
    ld [wCheckpoint],a
    ld [wCheckpoint+1],a
    jp LoadStage

Clock:
    ld hl,wTicks
    inc [hl]
    ld hl,wComboTime
    ld a,[hl]
    and a
    jr z,.clock
    dec [hl]
    jr nz,.clock
    xor a
    ld [wCombo],a
.clock:
    ld hl,wFraction
    inc [hl]
    ld a,[hl]
    cp 60
    ret c
    ld [hl],0
    ld hl,wSeconds
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret

; BC is a BCD value in tens. The longest possible round fits five digits.
Award:
    ld hl,wScore
    ld a,[hl]
    add c
    daa
    ld [hli],a
    ld a,[hl]
    adc b
    daa
    ld [hl],a
    ld b,a
    ld a,[wBest+1]
    cp b
    jr c,.update
    ret nz
    ld a,[wBest]
    ld b,a
    ld a,[wScore]
    cp b
    ret c
.update:
    ld hl,wScore
    ld de,wBest
    ld b,2
    jp Copy

; A = 0..99 => packed BCD.
Decimal:
    ld b,0
.tens:
    cp 10
    jr c,.units
    sub 10
    inc b
    jr .tens
.units:
    swap b
    or b
    ret

Copy:
    ld a,[hli]
    ld [de],a
    inc de
    dec b
    jr nz,Copy
    ret

Clear:
    xor a
.loop:
    ld [hli],a
    dec b
    jr nz,.loop
    ret

; Retain the campaign's debounced pad and effect drivers.
INCLUDE "src/input.asm"
DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "src/sound.asm"
INCLUDE "magic/donut.asm"
INCLUDE "magic/foes.asm"
INCLUDE "magic/display.asm"
INCLUDE "magic/audio.asm"
