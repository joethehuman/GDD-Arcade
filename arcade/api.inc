; Included with rgbasm -P for every arcade ROM. Each game remains a separate
; object. Other than the three entry points and these ROM0 calls, labels stay
; local to their object. Game IDs double as home banks.
DEF ARCADE EQU 1
DEF MAGIC_BANK      EQU 1
DEF SURVIVAL_BANK   EQU 2
DEF CROSSING_BANK   EQU 3
DEF MAGIC_ART       EQU 4
DEF SURVIVAL_ART    EQU 5
DEF CROSSING_ART    EQU 6
DEF MENU_ART        EQU 7

; Best scores hold six packed decimal digits in tens, low pair first.
; All games keep three contiguous bytes and add a zero on display.
DEF ARCADE_SCORE_BYTES EQU 3
MACRO RESTORE_BEST
    ld hl,\1
    call ArcadeRestore
ENDM

; input_update returns all held buttons in A. No return through game code.
MACRO LEAVE_ON_SELECT
    bit 6,a
    jr z,.stay\@
    ld hl,\1
    jp ArcadeExit
.stay\@:
ENDM

; Some screen loads last more than a frame. Check only Select there so
; holding A through a card can never count as a new gameplay button.
MACRO CHECK_EXIT
    call ArcadeSelect
    jr nz,.stay\@
    ld hl,\1
    jp ArcadeExit
.stay\@:
ENDM

; HL is a source pointer in the bank of label 1. DE is the destination.
; Count in bytes. The assembly bounds cover at most 255 blocks and a tail.
MACRO BANK_COPY
    ASSERT (\2) > 0 && (\2) < 8192
    ld b,(\2) / 32
    ld c,(\2) % 32
    ld a,BANK(\1)
    call ArcadeCopy
ENDM
