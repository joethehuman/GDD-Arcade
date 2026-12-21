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

; Ticks between automatic shots. Entry 3 keeps MAX's original tempo
; in boss fights. The caster and the Court preview use the same table.
MACRO COURT_CAST_INTERVALS
    db 20,14,12,10
ENDM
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
DEF CARD_LOSS EQU 4

; A = fresh card buttons. Keep the tail of a Trap, Nova or backward hop
; from leaving a clear or loss before the player can see the result.
MACRO RESULT_KEYS
    ld a,[input_held]
    ld b,a
    ld a,[input_pressed]
    call ResultKeys
ENDM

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
DEF MAP_STAGES EQU 9
DEF HALF_STAGES EQU (MAP_STAGES*3+1)/2
DEF P_CLEARS  EQU 0
DEF P_TOTAL   EQU 1
; Bytes 4..6 remain reserved so current records keep their offsets.
DEF P_SKILL   EQU 7       ; three personal high-water marks, one per challenge
DEF P_BESTS   EQU 10
DEF P_EXTRA   EQU P_BESTS + MAP_STAGES * ARCADE_SCORE_BYTES
; Magic uses nine stage bests in $d3. These fields preserve progress
; from the $d2 release, including the first room of an incomplete pair.
DEF P_MAGIC_FLAGS  EQU P_EXTRA     ; earned goals 0, 3 and 4, by trophy index
DEF P_MAGIC_LEGACY EQU P_EXTRA + 1 ; stage with an old single-room best, or zero
DEF P_MAGIC_CREDIT EQU P_EXTRA + 2 ; points already earned in that first room
DEF P_VERSION EQU 77
DEF P_GAME    EQU 78
DEF P_SERIAL  EQU 79
DEF P_SIZE    EQU 80
DEF P_SLOT    EQU P_SIZE  ; active copy offset in WRAM only
DEF P_ERROR   EQU P_SIZE+1 ; failed the last readback, never serialized
DEF P_FOCUS   EQU P_SIZE+2 ; session map position, never written to the cartridge
DEF P_VERIFIED EQU P_SIZE+3 ; last verified clear count, WRAM only
; Court keeps purchased levels and the equipped power independent.
; Leave the nine former per-stage bytes and the original power IDs untouched.
DEF P_LEVELS  EQU P_EXTRA + 9   ; two bits per power
DEF P_EQUIP   EQU P_LEVELS + 1 ; 0 = none, 1 Fast Cast, 2 Mongo, 3 Dash Blast
; Older $d2 saves paid one point per rank. Bit 7 marks current prices.
; Low bits cover only a shortfall on the original purchases, once.
DEF P_PRICING EQU P_EQUIP + 1
DEF COURT_PRICED EQU $80
; River bytes P_EXTRA..P_VERSION-1 are reserved. Gates live in the current attempt only.
ASSERT P_BESTS + 18 * ARCADE_SCORE_BYTES <= P_VERSION
ASSERT P_PRICING < P_VERSION

ENDC

; A live score occupies the last seven columns of the top HUD row.
; Low score address, tile destination, digit zero, space.
MACRO HUD_SCORE
    ld hl,(\1)+2
    ld de,\2
    ld bc,(\3)*256+(\4)
    call ScoreDigits
ENDM
