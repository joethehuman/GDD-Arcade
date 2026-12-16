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
IF !DEF(COLLECTION)
    ld hl,\1
    call ArcadeRestore
ENDC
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

IF DEF(COLLECTION)
; Cold game entry from an active map. Advance at most 128 aligned
; patterns per VBlank. The home bank is always back before returning.
; A = ROM bank on entry, or supply the bank as argument 4.
MACRO BOOT_TILES
    ASSERT (\1) % 16 == 0 && (\2) % 16 == 0
    ASSERT (\2) >= $8000 && (\2) + (\3)*16 <= $9000
    ASSERT (\3) > 0 && (\3) <= 128
    ld hl,\1
    ld de,\2
    ld b,(\3)-1
    IF _NARG == 4
        ld a,\4
    ENDC
    call BootTiles
ENDM

; The three profile pages share a prefix. Scores are packed BCD in tens.
DEF P_CLEARS  EQU 0
DEF P_TOTAL   EQU 1
DEF P_OLD     EQU 4
DEF P_SKILL   EQU 7       ; three personal high-water marks, one per challenge
DEF P_BESTS   EQU 10
DEF P_EXTRA   EQU P_BESTS + 9 * ARCADE_SCORE_BYTES
DEF P_VERSION EQU 77
DEF P_GAME    EQU 78
DEF P_SERIAL  EQU 79
DEF P_SIZE    EQU 80
DEF P_SLOT    EQU P_SIZE  ; active copy offset in WRAM only
DEF P_ERROR   EQU P_SIZE+1 ; failed the last readback, never serialized
DEF P_POWERS  EQU P_EXTRA ; one byte per wave, two bits per rank
DEF P_GATES   EQU P_EXTRA ; four bytes per board (score, mask, misses, quick gates)
; Two formerly empty River bytes. One bit per board with two claimed
; doors, set if Carl is to the right of Mongo. A zero-filled RC1 slot
; still describes exactly the same cleared gates, score and progress.
DEF P_ORDER   EQU P_GATES + 9 * 4
DEF POWER_DUE EQU $40
DEF POWER_SET EQU $80
ASSERT P_BESTS + 18 * ARCADE_SCORE_BYTES <= P_VERSION
ASSERT P_ORDER + 2 <= P_VERSION

; The same award wording is encoded in the local character set of each
; game. One space on the left gives the 17-character double award room.
MACRO CARD_NOTICES
    db "    BEST KEPT     "
    db "   NEW TROPHY!    "
    db "   * NEW BEST *   "
    db "NEW BEST + TROPHY "
    db "   SAVE FAILED!   "
ENDM
MACRO CARD_NOTICE
    call ResultNotice
    ld e,a
    swap a
    add e
    add e
    ld e,a
    ld d,0
    ld hl,\1
    add hl,de
ENDM

; Result cards share the picker's right-aligned, unpadded seven places.
; Low score address, tile destination, digit zero, space.
MACRO CARD_SCORE
    ld hl,(\1)+2
    ld de,\2
    ld bc,(\3)*256+(\4)
    call ScoreDigits
ENDM
ENDC
