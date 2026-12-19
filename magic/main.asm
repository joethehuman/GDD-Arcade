; Magic Platformer • shared game object for direct boot and the collection.
INCLUDE "magic/defs.inc"
INCLUDE "build/magic/art.inc"

SECTION "Magic tiles", ROMX, BANK[MAGIC_ART], ALIGN[4]
Background: INCBIN "build/magic/bg.2bpp"
.end:
Objects: INCBIN "build/magic/objects.2bpp"
.end:
; Five rooms fit per bank even when every local pattern slot is used.
ASSERT ROOM_COUNT <= 20
FOR I, ROOM_COUNT
SECTION "Magic room {d:I}", ROMX, BANK[8 + I / 5]
Map{d:I}: INCBIN "build/magic/stage{d:I}.map"
    INCBIN "build/magic/stage{d:I}.pal"
    INCBIN "build/magic/stage{d:I}.2bpp"
.end:
    ASSERT (.end - Map{d:I}) % 32 == 0 && .end - Map{d:I} <= 3264
ENDR
SECTION "Magic data", ROMX, BANK[MAGIC_BANK], ALIGN[4]
ObjColors: INCBIN "build/magic/objects.pal"
ResultMap:
IF DEF(COLLECTION)
    INCBIN "build/magic/records.map"
ELSE
    INCBIN "build/magic/results.map"
ENDC
FOR I, ROOM_COUNT
Actors{d:I}: INCBIN "build/magic/stage{d:I}.dat"
ENDR
Stages:
    INCLUDE "build/magic/stages.inc"


SECTION "Magic", ROMX, BANK[MAGIC_BANK]
MagicBoot::
Boot:
    di
    ld sp,$d000
IF !DEF(COLLECTION)
    ldh a,[rLCDC]
    bit 7,a
    call nz,WaitBlank
    xor a
    ldh [rLCDC],a
ELSE
    xor a
ENDC
    ldh [rSCX],a
    ldh [rSCY],a
    ldh [rVBK],a
    ld hl,wSession
    ld b,wAttemptEnd-wSession
    call Clear
    RESTORE_BEST wBest
    CHECK_EXIT wBest
    ld hl,DMA
    ld de,hTransfer
    ld b,DMA.end-DMA
    call Copy
    call InitGraphics
    call InitSound
IF DEF(COLLECTION)
    ldh a,[sCursor]
    call ChoosePair
ENDC
    call LoadStage
    call Draw
    CHECK_EXIT wBest
IF DEF(COLLECTION)
    call WaitBlank
    call Tint
ENDC
    call Present
    CHECK_EXIT wBest
.frame:
    call WaitBlank
IF DEF(COLLECTION)
    ; All signed cards borrow the lantern ramp for their controls.
    ; Leave even a live storm column frozen while the card is up.
    ld a,[wMode]
    cp DEAD
    jr z,.card
    cp RESULTS
    jr nc,.card
    ldh a,[rLCDC]
    bit 3,a
    jr nz,.resume
ENDC
    call input_update
    ; Hold the decorative lantern ink for the three column transfers.
    ; This leaves room for the HUD in VBlank even at normal CPU speed.
    ld a,[wStormShown]
    ld b,a
    ld a,[wStormPhase]
    cp b
    call z,LightRoom
    call Present
IF DEF(COLLECTION)
.logic:
ENDC
    ld a,[input_held]
    LEAVE_ON_SELECT wBest
    call Update
    call Draw
    ldh a,[rLY]
    ld [wCpuLine],a
    ld hl,wFrame
    inc [hl]
    jr .frame
IF DEF(COLLECTION)
.card:
    ; Transfer the card before polling to leave time for a trophy or
    ; ghost pose in this blank. BG 0–3 retain the four live HUD ramps.
    ldh a,[rLCDC]
    bit 3,a
    ld hl,ActionColors
    call z,LastRamp
    call SendScorecard
    jr .poll
.resume:
    ; GetStageBest already cancels any queued portrait on a retry.
    ; A simple unpause only needs to retire the card.
    xor a
    ldh [hCardKind],a
    ld hl,wPalette+7*8
    call LastRamp
    ; Match the current lantern phase on the very first playable frame.
    ; Clearing a storm column still takes priority over that accent.
    ld a,[wStormShown]
    ld b,a
    ld a,[wStormPhase]
    cp b
    call z,LightRoom
    call Present
.poll:
    call input_update
    jr .logic
ENDC

; The card stays up on the second map with its own static font. Stage
; map and attributes, then up to two pattern chunks, go into unused VRAM
; during separate VBlanks. All MBC5 changes stay inside ArcadeCopy.
LoadStage:
    xor a
    ld [wStormShown],a
    call StageEntry
    ld a,[hli]
    ld d,[hl]
    ld e,a
    inc hl
    ld a,[hli]
    ld [wRoomBank],a
    ld a,[hli]
    ld [wTileBlocks],a
    ld h,d
    ld l,e
    ld de,wRoomBuffer
    ld b,(wRoomBufferEnd-wRoomBuffer)/32
    call .stage
    push hl
    ld hl,wRoomBuffer
    ld de,$9800
    call CopyPage
IF DEF(COLLECTION)
    ; Only the first map needs the cast colors. Two map planes cost
    ; 72 x 32 dots and the palette 64 x 20, leaving 976 for setup.
    ld a,[wMode]
    and a
    call z,LoadObjectPalette
ENDC
    pop hl
    CHECK_EXIT wBest
    ld de,$8800
.tiles:
    ld a,[wTileBlocks]
    cp 32
    jr c,.last
    ld a,32
.last:
    ld b,a
    add a
    dec a
    push de
    push af
    ld a,[wTileBlocks]
    sub b
    ld [wTileBlocks],a
    ld de,wRoomTiles
    call .stage
    pop af
    pop de
    push hl
    ld hl,wRoomTiles
    call Blit
    pop hl
    ld de,$8c00
    ld a,[wTileBlocks]
    and a
    jr nz,.tiles
    ; At most 64 GDMA blocks × 32 dots and 64 palette pairs × 20
    ; dots here, with the remaining 1232 dots for setup and polling.
IF DEF(COLLECTION)
    ; The first map stays behind the crown until its HUD is ready.
    ; Later loads only change BG 4–6 here. BG 7 still colors the footer.
    ld a,[wMode]
    and a
    call nz,NextRoomInks
ELSE
    call Tint
ENDC
    CHECK_EXIT wBest
    jr ResetStage
.stage:
    ld c,0
    ld a,[wRoomBank]
    call ArcadeCopy
    CHECK_EXIT wBest
    ldh a,[rLCDC]
    bit 7,a
    ret z
    call WaitBlank
    CHECK_EXIT wBest
    ret
ResetStage:
    ld hl,wAttempt
    ld b,wAttemptEnd-wAttempt
    call Clear
IF DEF(COLLECTION)
    ld a,[wStage]
    srl a
    inc a
    ld hl,wBest
    call GetStageBest
ENDC
    ld hl,wCheckpoint
    ld de,wScore
    ld b,SCORE_BYTES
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
    ld a,[wStage]
    bit 0,a
    ld a,3
    jr z,.fresh
    ld a,[wEntryHp]
.fresh:
    ld [wHp],a
    call StagePressure
    ld a,TIMER_START
    ld [wSeconds],a
    ld a,[wStage]
    ld c,a
    ld b,0
    ld h,b
    ld l,c
    add hl,hl
    add hl,hl
    add hl,bc
    add hl,hl
    add hl,hl
    ld de,RoomNames
    add hl,de
    ld de,wRoomName
    ld b,20
    call Copy
    jp CueWaltz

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
IF DEF(COLLECTION)
    bit PAD_START,a
    jr nz,.pause
ENDC
    and %00110011
    ret z
    jr .go
.resume:
IF DEF(COLLECTION)
    ld a,[input_pressed]
    bit PAD_B,a
    jr nz,.restore
    bit PAD_START,a
    jr nz,.restore
    bit PAD_A,a
    jr nz,.choose
    ld hl,hPauseChoice
    ld c,1
    jp MovePause
.choose:
    ldh a,[hPauseChoice]
    and a
    jp nz,ArcadeMap
.restore:
    ldh a,[hPauseFrom]
ELSE
    ld a,[input_pressed]
    bit PAD_START,a
    ret z
    ld a,PLAY
ENDC
    ld [wMode],a
    ret
.retry:
IF DEF(COLLECTION)
    RESULT_KEYS
    bit PAD_B,a
    jp nz,ArcadeMap
ELSE
    ld a,[input_pressed]
ENDC
    bit PAD_A,a
    jp nz,ResetStage
    ret
.playing:
    ld a,[input_pressed]
    bit PAD_START,a
    jr z,.go
IF DEF(COLLECTION)
.pause:
    ld a,[wMode]
    ldh [hPauseFrom],a
    xor a
    ldh [hPauseChoice],a
ENDC
    ld a,PAUSED
    ld [wMode],a
    jp Hush
.go:
    ld a,PLAY
    ld [wMode],a
    call Waltz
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
    call Storm
    call Hurt
    ld a,[wHp]
    and a
    jr nz,.checkClear
    xor a
    ld [wStormPhase],a
IF DEF(COLLECTION)
    call GuardBack
ENDC
    ld a,DEAD
    ld [wMode],a
    jp StopWaltz
.checkClear:
    ld a,[wLeft]
    and a
    ret nz
IF DEF(COLLECTION)
    ; Apply both room bonuses. Only the second room banks a stage.
    call RoomPayout
ENDC
    ld a,CELEBRATE
    ld [wMode],a
    ld a,37
    ld [wCountdown],a
    xor a
    ld [wBoltTime],a
    ld [wStormPhase],a
    ld [wVX],a
    jp StopWaltz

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
IF DEF(COLLECTION)
    ld a,[wStage]
    bit 0,a
    call nz,RecordAccent
    jp ShowCard

RoomPayout:
ENDC
    ; A room-wide detonation from a single landing beats splitting an
    ; equally quick combo. Every room uses this rule, with no quota.
    ld a,[wPounces]
    cp 1
    jr nz,.time
    ld bc,$0050
    call Award
.time:
    ; Round the visible time to tens of points. No pass/fail timer.
    ld a,[wSeconds]
    call Decimal
    ld c,a
    ld b,0
    call Award
IF DEF(COLLECTION)
    ld hl,wPairChain
    ld a,[wLongest]
    call ImproveSkill
    ld a,[wPounces]
    cp 1
    jr nz,.room
    ld hl,wSweeps
    inc [hl]
.room:
    ld a,[wStage]
    bit 0,a
    ret z

    ; Only a finished pair publishes its best chain, final hearts and
    ; single-room sweep. Nothing in a failed attempt reaches the profile.
    ld hl,sMagic+P_SKILL
    ld a,[wPairChain]
    call ImproveSkill
    inc l
    ld a,[wHp]
    call ImproveSkill
    inc l
    ld a,[wSweeps]
    and a
    ld a,1
    call nz,ImproveSkill
    ldh a,[sCursor]
    ld hl,sMagic+P_MAGIC_RESUME
    cp [hl]
    jr nz,.bank
    ; Keep the old total until CompleteStage has measured the gain.
    ld b,1+SCORE_BYTES
    call Clear
.bank:
    ld hl,wScore
    ld de,wBest
    jp CompleteStage

; A = one-based stop. An older save with an unmatched room keeps its
; points and opens its partner exactly once, with a full allotment of HP.
ChoosePair:
    ASSERT ROOM_COUNT == 2*MAP_STAGES
    ld c,a
    dec a
    add a
    ld [wStage],a
    xor a
    ld [wPairChain],a
    ld [wSweeps],a
    ld hl,wCheckpoint
    ld b,SCORE_BYTES
    call Clear
    ld a,[sMagic+P_MAGIC_RESUME]
    cp c
    ret nz
    ld a,3
    ld [wEntryHp],a
    ld hl,wStage
    inc [hl]
    ld hl,sMagic+P_MAGIC_CREDIT
    ld de,wCheckpoint
    ld b,SCORE_BYTES
    jp Copy
ENDC

ShowCard:
    ld a,RESULTS
    ld [wMode],a
    ld a,120
    ld [wCountdown],a
    call FormatCard
    jp Fanfare

NextStage:
    ld a,[wStage]
    bit 0,a
    jr z,.interval
IF DEF(COLLECTION)
    RESULT_KEYS
    bit PAD_B,a
    jp nz,ArcadeMap
    bit PAD_START,a
    jr nz,.replay
    bit PAD_A,a
    ret z
    ldh a,[sCursor]
    cp MAP_STAGES
    jp z,FinalResult
    inc a
    jr .choose
.replay:
    ldh a,[sCursor]
.choose:
    call ChoosePair
    jp LoadStage
ELSE
    ld a,[input_pressed]
    bit PAD_A,a
    ret z
    ld a,[wStage]
    cp ROOM_COUNT-1
    jr nz,.advance
    xor a
    ld [wStage],a
    ld [wRunChain],a
    ld hl,wCheckpoint
    ld b,SCORE_BYTES
    call Clear
    jp LoadStage
ENDC
.interval:
    ; A skips the brief intermission. READY still needs a new button.
    ld a,[input_pressed]
    bit PAD_A,a
    jr nz,.heal
    ld hl,wCountdown
    dec [hl]
    ret nz
.heal:
    ld a,[wHp]
    cp 3
    jr nc,.full
    inc a
.full:
    ld [wEntryHp],a
.advance:
    ld hl,wStage
    inc [hl]
    ld hl,wScore
    ld de,wCheckpoint
    ld b,SCORE_BYTES
    call Copy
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

; BC is a packed BCD award in tens. Carry through all three bytes.
; The 18 stages bound a perfect run at 131,200. Saturate even if later
; expansions exceed the seven-digit display.
Award:
    ld hl,wScore
    ld a,[hl]
    add c
    daa
    ld [hli],a
    ld a,[hl]
    adc b
    daa
    ld [hli],a
    ld a,[hl]
    adc 0
    daa
    ld [hl],a
    jr nc,.compare
    ld a,$99
    ld [hl-],a
    ld [hl-],a
    ld [hl+],a
    inc hl
.compare:
IF DEF(COLLECTION)
    ret
ELSE
    ld de,wBest+SCORE_BYTES-1
    ld b,SCORE_BYTES
.digit:
    ld a,[de]
    cp [hl]
    jr c,.update
    ret nz
    dec de
    dec hl
    dec b
    jr nz,.digit
    ret
.update:
    ld hl,wScore
    ld de,wBest
    ld b,SCORE_BYTES
    jp Copy
ENDC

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

; Retain the campaign's debounced pad.
INCLUDE "src/input.asm"
DirVec:
    db 0,-1, 0,1, -1,0, 1,0, -1,-1, 1,-1, -1,1, 1,1
INCLUDE "magic/donut.asm"
INCLUDE "magic/foes.asm"
INCLUDE "magic/storm.asm"
INCLUDE "magic/display.asm"
INCLUDE "magic/lighting.asm"
INCLUDE "magic/audio.asm"
INCLUDE "magic/waltz.asm"
