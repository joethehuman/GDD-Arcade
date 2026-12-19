; PAUSE owns the twelve central tile rows. Leave the clock, the claimed
; gates and the dock in place. Neither menu advances a crossing.
DEF PAUSE_CONFIRM EQU 1
DEF PAUSE_RELOAD  EQU 2

PauseInput:
    ld a, [wPausePage]
    cp PAUSE_RELOAD
    jr nz, .buttons
IF !DEF(COLLECTION)
    call RestoreRunScore
ENDC
    jp NewStage
.buttons:
    ; Select was handled before Update, even with another button held.
    ld a, [input_pressed]
    bit 7, a
    jp nz, ResumeBoard
    bit 5, a
    jr nz, .back
    cp $10
    jr z, .accept
    ; Do not arm a restart by holding A and leaning on the pad.
    ld a, [input_held]
    bit 4, a
    ret nz
IF DEF(COLLECTION)
    ld a, [wPausePage]
    and a
    jr nz, .twoChoices
    ld a, [input_pressed]
    ld hl, wChoice
    ld c, 2
    jp MovePause
.twoChoices:
ENDC
    ld a, [input_pressed]
    and UP | DOWN
    ret z
    cp DOWN
    ld a, 0
    jr nz, .choose
    inc a
.choose:
    ld [wChoice], a
    ret
.accept:
    ld a, [wChoice]
    and a
    jr z, .back
    ld a, [wPausePage]
    cp PAUSE_CONFIRM
IF DEF(COLLECTION)
    jr z, .approve
    ld a, [wChoice]
    dec a
    jp z, ArcadeMap
    jr .confirm
.approve:
ELSE
    jr nz, .confirm
ENDC
    ; Final approval needs a fresh A on its own after selecting Restart.
    ld a, [input_held]
    cp $10
    ret nz
    jr RestartBoard
.back:
    ld a, [wPausePage]
    cp PAUSE_CONFIRM
    jr nz, ResumeBoard
    xor a
    jr SetPausePage
.confirm:
    ld a, PAUSE_CONFIRM
SetPausePage:
    ld [wPausePage], a
    xor a
    ld [wChoice], a
    ret

IF !DEF(COLLECTION)
RestoreRunScore:
    ld hl, wBefore
    ld de, wScore
    ld bc, 3
    jp Copy
ENDC

RestartBoard:
    ; No cartridge transaction. Reset this attempt on the next frame.
    ld a, PAUSE_RELOAD
    ld [wPausePage], a
    ret

ResumeBoard:
    ; Restore just the covered rows, including static banks. Render then
    ; fills all moving lanes from the still-frozen phases. Preserve wAim
    ; even when pausing halfway through a hop onto a fixed bank.
    xor a
    ld [wMode], a
    FOR part, 0, 2
        ld hl, Stage1 + GRID_OFFSET + (3 + part * 18) * 32
        ld de, wMap + (3 + part * 18) * 32
        ld bc, 12 << 8
        ld a, [wStageBank]
        call ArcadeCopy
    ENDR
    ret

PauseCard:
    ld a, [wPausePage]
    cp PAUSE_RELOAD
    ret z
IF DEF(COLLECTION)
    ; Reuse the exact running score from the HUD. The card has no
    ; effect on the stage map, gates, lanes or confirm guard.
    ld hl,wScore
    ld a,[wPending]
    call RunningScore
    ld [sLivePoints+2],a
    ld a,b
    ld [sLivePoints+1],a
    ld a,c
    ld [sLivePoints],a
    ld a,[wCount]
    ld b,a
    ld a,[wChoice]
    ld c,a
    ld a,[wPausePage]
    jp PuddlePause
ELSE
    call GateSprites
    call HUD
    ld hl, wMap + 3 * 32
    ld b, 12
    call EraseRows
    ld hl, wAttrs + 3 * 32
    ld b, 12
    call EraseRows
    ld hl, wMap + 3 * 32 + 2
    ld de, wMap + 14 * 32 + 2
    REPT 16
        ld a, TCap
        ld [hl+], a
        ld a, TSill
        ld [de], a
        inc de
    ENDR
    ld hl, wAttrs + 5 * 32
    ld de, wAttrs + 13 * 32
    REPT 20
        ld a, 1
        ld [hl+], a
        ld a, 2
        ld [de], a
        inc de
    ENDR
    ld a, [wPausePage]
    cp PAUSE_CONFIRM
    jr z, .confirm
    call StageTitle
    ld de, wMap + 5 * 32 + 2
    call Text
    ld hl, PauseStats
    ld de, wMap + 7 * 32 + 1
    call Text
    ld a, [wFalls]
    call Two
    ld a, [wCount]
    add TDigit
    ld [wMap + 7 * 32 + 7], a
    ld hl, PauseStart
    ld de, wMap + 9 * 32 + 4
    call Text
    ld hl, PauseResume
    jr .menu
.confirm:
    ld hl, PauseTitle
    ld de, wMap + 5 * 32 + 2
    call Text
    ld a, [wStage]
    call Two
    ld hl, PauseLoss
    ld de, wMap + 7 * 32 + 2
    call Text
    ld a, [wCount]
    add TDigit
    ld [wMap + 7 * 32 + 17], a
    ld hl, PauseLost
    ld de, wMap + 8 * 32 + 2
    call Text
    call PausePoints
    ld hl, PauseKeep
    ld de, wMap + 9 * 32 + 3
    call Text
    ld hl, wAttrs + 9 * 32 + 3
    ld a, 2
    REPT 14
        ld [hl+], a
    ENDR
    ld hl, PauseCancel
.menu:
    ld de, wMap + 11 * 32 + 4
    call Text
    ld hl, PauseRestart
    ld de, wMap + 12 * 32 + 4
    call Text
    ld hl, wMap + 11 * 32 + 2
    ld a, [wChoice]
    and a
    jr z, .mark
    ld de, 32
    add hl, de
.mark:
    ld [hl], TSpark
    ld de, wAttrs - wMap
    add hl, de
    ld a, 1
    REPT 15
        ld [hl+], a
    ENDR
    ld hl, PauseHelp
    ld a, [wPausePage]
    cp PAUSE_CONFIRM
    jr nz, .help
    ld a, [wChoice]
    and a
    jr z, .help
    ld hl, PauseReady
.help:
    ld a, 1
    ld [wAttrs + 13 * 32 + 2], a
    ld [wAttrs + 13 * 32 + 12], a
    ld de, wMap + 13 * 32 + 2
    jp Text
ENDC

; Same live total as the HUD, including provisional points. Solo has a
; running score, so subtract prior boards before showing the loss.
PausePoints:
    ld hl, wScore
    ld a, [wPending]
    call RunningScore
IF !DEF(COLLECTION)
    ld hl, wBefore
    ld a, c
    sub [hl]
    daa
    ld c, a
    inc hl
    ld a, b
    sbc [hl]
    daa
    ld b, a
ENDC
    ld de, wMap + 8 * 32 + 14
    ld a, b
    add TDigit
    ld [de], a
    inc de
    ld a, c
    call DigitPair
    call DigitZero
    ld hl, wMap + 8 * 32 + 14
    ld b, 3
.trim:
    ld a, [hl]
    cp TDigit
    ret nz
    xor a
    ld [hl+], a
    dec b
    jr nz, .trim
    ret

PauseStats:   db "GATES 0/3 MISSES ", $ff
PauseStart:   db "START RESUMES", $ff
PauseResume:  db "RESUME", $ff
PauseTitle:   db "RESTART STAGE ", $ff
PauseLoss:    db "GATES LOST", $ff
PauseLost:    db "POINTS LOST", $ff
PauseKeep:    db "BESTS ARE SAFE", $ff
PauseCancel:  db "CANCEL", $ff
PauseRestart: db "RESTART STAGE", $ff
PauseHelp:    db "a CHOOSE  b BACK", $ff
PauseReady:   db "a ALONE   b BACK", $ff
