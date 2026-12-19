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
DEF rNR30 EQU $ff1a
DEF rNR32 EQU $ff1c
DEF rNR33 EQU $ff1d
DEF rNR34 EQU $ff1e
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
DEF SENTRY EQU 3
DEF DROPPER EQU 4
DEF SEAL_WAIT EQU 40
DEF SEAL_WARNING EQU 48 ; final 47 steps flash purple
DEF CHAIN_WINDOW EQU 120
DEF TIMER_START EQU 40
DEF SCORE_BYTES EQU 3 ; six packed digits followed by an implied zero
DEF SCORE_WIDTH EQU SCORE_BYTES * 2 + 1

SECTION UNION "Game work", WRAM0[$c000]
wOAM: ds 160
    ds $c100 - @
wActors: ds ACTOR_COUNT * ACTOR_SIZE
; Offsets +0..+10 are state, center, feet, patrol left, patrol right,
; facing left, kind, clock, home row, 4-bit fraction and state lifetime.
; +11 sets the orb's top travel limit, then the multiplier on a burst.
; +12 identifies a connected group by its first actor's address plus one.
; +13 specifies the lower landing. +14 records the dropper's current
; movement. +15 limits the lift of the burst numeral under crowded tiers,
; with bit 7 marking an actor that can share a four-actor scanline.
DEF ACTOR_END EQU LOW(wActors) + ACTOR_COUNT * ACTOR_SIZE

ASSERT @ == $c170
wSession:
input_held: ds 1
input_pressed: ds 1
MagicRoomIndex::
wStage: ds 1        ; zero-based room, also indexes the art, music and pressure tables
wBest: ds SCORE_BYTES
wRunScore: ds SCORE_BYTES ; direct run total through the last completed pair
wFrame: ds 1        ; display cadence, including paused and frozen frames
wCpuLine: ds 1      ; LY after simulation and OAM assembly
wRoomBank: ds 1
wTileBlocks: ds 1
wLedges: ds 2
wCursor: ds 1
wHUD: ds 60
wHeader: ds 20
wTimeText: ds 3
wSweepText: ds 16
wTopText: ds 1
wScoreText: ds SCORE_WIDTH
wBestText: ds SCORE_WIDTH
wActionText: ds 20
wRoomName:: ds 20
wRunChain: ds 1     ; direct run, completed pairs only

; A stage spans two rooms. Only the intermission keeps these fields.
wHp: ds 1
wScore: ds SCORE_BYTES
wPairChain: ds 1
wSweeps: ds 1

; The first paint saves a column. On a retry the previous column
; survives the attempt reset just long enough to restore the wall.
wStormShown: ds 1
wStormX: ds 1

wAttempt:
wPace: ds 1
wSealLife: ds 1
wRiseAt: ds 1
wInterval: ds 1
wWarning: ds 1
wStormWait: ds 1
wStormPhase: ds 1
wMode: ds 1
wCountdown: ds 1
wCombo: ds 1
wLongest: ds 1
wComboTime: ds 1
wPounces: ds 1
wFuses: ds 1
wSeconds: ds 1
wFraction: ds 1
wLeft: ds 1
wLinksDirty: ds 1
wLinked: ds 1
wStarGroup: ds 1
wPending: ds ACTOR_COUNT
wScan: ds 1
wQueued: ds 1
wGroup: ds 1
wHoldOrbs: ds 1
wFreeze: ds 1
wTicks: ds 1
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
wNarrow: ds 1
wMissedShot: ds 1 ; set if an attempt ever exhausts all ten slots under a bolt
wCastWait: ds 1
wNote: ds 1
wNoteTime: ds 1
wMelody: ds 2
wMelodyTime: ds 1
; Sound state is outside the actor and scoring records.
wTimbre: ds 1
wGraceNote: ds 1
wGraceTime: ds 1
wVoiceHold: ds 1
wChimeHold: ds 1
wLastPop: ds 1
wPopGap: ds 1
wGlassStep: ds 1
wAttemptEnd:
ASSERT wAttemptEnd - wSession < 256

; OAM Y includes a 16-pixel origin offset. Keep index and the seven
; following rows in a single page, including partially clipped objects.
    ds $c300 - @
wRows: ds 168
wRowsEnd:

; Row 1 to 15 of one background column, with attributes on the second
; plane. The ceiling and every shelf stay recognizable during a storm.
wStormArt: ds 15
wStormInks: ds 15
wStormBackup: ds 30

    ds $c400 - @
; Retain the unmodified two-plane map. A strike can cache or restore
; both its tiles and its attributes without reading live VRAM.
wRoomBuffer: ds 2 * 576
wPalette: ds 64
wRoomBufferEnd:
    ds $c900 - @
; After the two possible pattern chunks are uploaded, reuse the tile
; scratch space for each catch height, indexed by the low byte of Y.
wRoomTiles: ds 1024
DEF wCatchPage EQU HIGH(wRoomTiles)
ASSERT @ <= $cf00

SECTION UNION "DMA code", HRAM[$ff80]
hTransfer: ds 16
