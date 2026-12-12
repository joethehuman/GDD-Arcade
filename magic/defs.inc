; GBC ports shared by the project input and sound drivers.
DEF rP1   EQU $ff00
DEF rNR10 EQU $ff10
DEF rNR11 EQU $ff11
DEF rNR12 EQU $ff12
DEF rNR13 EQU $ff13
DEF rNR14 EQU $ff14
DEF rNR21 EQU $ff16
DEF rNR22 EQU $ff17
DEF rNR23 EQU $ff18
DEF rNR24 EQU $ff19
DEF rNR41 EQU $ff20
DEF rNR42 EQU $ff21
DEF rNR43 EQU $ff22
DEF rNR44 EQU $ff23
DEF rNR50 EQU $ff24
DEF rNR51 EQU $ff25
DEF rNR52 EQU $ff26
DEF rLCDC EQU $ff40
DEF rSCY  EQU $ff42
DEF rSCX  EQU $ff43
DEF rLY   EQU $ff44
DEF rDMA  EQU $ff46
DEF rVBK  EQU $ff4f
DEF rHDMA1 EQU $ff51
DEF rHDMA2 EQU $ff52
DEF rHDMA3 EQU $ff53
DEF rHDMA4 EQU $ff54
DEF rHDMA5 EQU $ff55
DEF rBGPI EQU $ff68
DEF rBGPD EQU $ff69
DEF rOBPI EQU $ff6a
DEF rOBPD EQU $ff6b

DEF PAD_A EQU 4
DEF PAD_B EQU 5
DEF PAD_START EQU 7
DEF PAD_DOWN EQU 3
DEF READY EQU 0
DEF PLAY EQU 1
DEF DEAD EQU 2
DEF CELEBRATE EQU 3
DEF RESULTS EQU 4
DEF PAUSED EQU 5
DEF FLIP_X EQU $20
DEF OBJ_BANK EQU $08
DEF WALL_LEFT EQU 8
DEF WALL_RIGHT EQU 152
DEF FLOOR_Y EQU 128
DEF CEILING EQU 24

; Actors use one page of short addresses, 16 bytes per record.
DEF ACTOR_COUNT EQU 7
DEF ACTOR_SIZE EQU 16
DEF ACTIVE EQU 1
DEF TRAPPED EQU 2
DEF FUSE EQU 3
DEF BURSTING EQU 4
DEF RUSHER EQU 1
DEF HOPPER EQU 2
DEF SEAL_LIFE EQU 180
DEF CHAIN_WINDOW EQU 120
DEF TIMER_START EQU 40

SECTION UNION "Game work", WRAM0[$c000]
wOAM: ds 160
    ds $c100 - @
wActors: ds ACTOR_COUNT * ACTOR_SIZE
; Offsets +0..+10 are state, center, feet, patrol left, patrol right,
; facing left, kind, clock, home row, 4-bit fraction and state lifetime.
; +11 remembers the multiplier as the burst rises. +12 marks linked ice.
DEF ACTOR_END EQU LOW(wActors) + ACTOR_COUNT * ACTOR_SIZE

ASSERT @ == $c170
wSession:
input_held: ds 1
input_pressed: ds 1
wStage: ds 1
wBest: ds 2         ; packed BCD, omitting a fixed trailing zero
wCheckpoint: ds 2
wFrame: ds 1        ; display cadence, including paused and frozen frames
wCpuLine: ds 1      ; LY after simulation and OAM assembly
wPalette: ds 2
wLedges: ds 2
wCursor: ds 1
wHUD: ds 60
wHeader: ds 20
wTimeText: ds 3
wTopText: ds 1
wScoreText: ds 5
wBestText: ds 5
wActionText: ds 20

wAttempt:
wMode: ds 1
wCountdown: ds 1
wScore: ds 2
wCombo: ds 1
wLongest: ds 1
wComboTime: ds 1
wSeconds: ds 1
wFraction: ds 1
wLeft: ds 1
wLinksDirty: ds 1
wLinked: ds 1
wFreeze: ds 1
wTicks: ds 1
wHp: ds 1
wX: ds 1
wY: ds 1
wBeforeY: ds 1
wSubX: ds 1
wSubY: ds 1
wVX: ds 1
wVY: ds 1
wLeftward: ds 1
wGround: ds 1
wCoyote: ds 1
wBuffered: ds 1
wCastBuffer: ds 1
wLiftFrom: ds 1
wJumpKind: ds 1
wSoftLanding: ds 1
wSteps: ds 1
wGuard: ds 1
wStun: ds 1
wBoltTime: ds 1
wBoltX: ds 1
wBoltY: ds 1
wBoltDir: ds 1
wCastWait: ds 1
wNote: ds 1
wNoteTime: ds 1
wAttemptEnd:

SECTION UNION "DMA code", HRAM[$ff80]
hTransfer: ds 16
