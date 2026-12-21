; One automatic save with three independently recoverable games.
; The first page of SRAM is unused. Only collection builds include this file.
SECTION "Player records", WRAMX[$d400], BANK[1]
sMagic:: ds 256
sArena:: ds 256
sRiver:: ds 256
ASSERT @ == $d700

SECTION "Run mirrors", HRAM[$ff90]
sCursor:: ds 1             ; one-based stage, also shared by the map
sLimit: ds 1
sLength: ds 1
sChannel: ds 1
sTotal: ds 1
sTarget: ds 1
sMapReturn: ds 1
sEdit:: ds 1               ; map requested Court upgrades instead of a game
sMedals: ds 18
sAwards: ds 1
sScores: ds 3
sSkill: ds 9
sRecord:: ds 1
hMatched: ds 1
sPage: ds 1
hCelebrate: ds 1           ; 1 = offer on this clear, 2 = accepted with A

DEF FORMAT EQU $d2
DEF PAIRED_MAGIC EQU $d3
DEF MARK EQU $a5
DEF MIRROR EQU $80
DEF SRAM_PAGE EQU $a1
ASSERT P_SIZE + 3 <= MIRROR

; CRC-16/CCITT-FALSE. Two aligned tables keep profile commits bounded.
SECTION "Save CRC", ROM0, ALIGN[8]
CrcTable:
    FOR SHIFT_BITS, 0, 16, 8
        FOR I, 256
            DEF REMAINDER = I << 8
            REPT 8
                IF REMAINDER & $8000
                    REDEF REMAINDER = ((REMAINDER << 1) ^ $1021) & $ffff
                ELSE
                    REDEF REMAINDER = (REMAINDER << 1) & $ffff
                ENDC
            ENDR
            db LOW(REMAINDER >> SHIFT_BITS)
            PURGE REMAINDER
        ENDR
    ENDR

SECTION "Save profiles", ROM0
; DE -> payload. Return BC = CRC, DE at the checksum field.
ProfileCrc:
    ld bc,$ffff
    ld h,HIGH(CrcTable)
.chunk:
    REPT 8
        ld a,[de]
        inc e
        xor b
        ld l,a
        ld a,[hl]
        inc h
        ld b,[hl]
        dec h
        ld l,a
        ld a,c
        xor b
        ld b,a
        ld c,l
    ENDR
    ld a,e
    and $7f
    cp P_SIZE
    jr nz,.chunk
    ret
ASSERT P_SIZE % 8 == 0

LoadSaves:
    xor a
    ld [$4000],a
    ld hl,sMedals
    ld b,18
.clear:
    ld [hl+],a
    dec b
    jr nz,.clear
    ld a,10
    ld [$0000],a
    FOR I,3
        ld hl,sMagic+256*I
        ld de,(SRAM_PAGE+I)*256
        ld c,I+1
        call LoadChannel
    ENDR
    xor a
    ld [$0000],a
    call PairMagicRooms
    ; Count pairs after translating older Magic saves. Boot, including
    ; boot with a complete collection, never offers a new ending.
    FOR I,3
        ld a,[sMagic+256*I+P_CLEARS]
        ld [sMagic+256*I+P_VERIFIED],a
    ENDR
    ret

; H is the WRAM page. D is the SRAM page. C is the game ID.
LoadChannel:
    push bc
    push de
    push hl
    ld b,P_FOCUS+1
    xor a
.clear:
    ld [hl+],a
    dec b
    jr nz,.clear
    pop hl
    call ReadCopy
    pop de
    pop bc
    ld e,MIRROR
    call ReadCopy
    ld l,P_VERSION
    ld a,[hl]
    and a ; ReadCopy accepts only known formats.
    jr nz,.valid
    ; No valid copy. Start empty without modifying the cartridge.
    ld a,FORMAT
    ld [hl+],a
    ld a,c
    ld [hl],a
.valid:
    ; A prior release kept unfinished replays here. Leave both cartridge
    ; copies alone on load. Retire only the obsolete fields on a future save.
    ld a,h
    cp HIGH(sMagic)
    ret z ; convert only after the other games' clear counts are known
    cp HIGH(sRiver)
    jp nz,TotalBests
    ld l,P_EXTRA
    ld b,P_VERSION-P_EXTRA
    xor a
.reserve:
    ld [hl+],a
    dec b
    jr nz,.reserve
    jp TotalBests

; Check marker, format, channel and bounds before using any byte as an
; index. Reject a torn or corrupt copy without changing the chosen mirror.
ReadCopy:
    push hl
    push de
    push bc
    ld a,e
    add P_SIZE+2
    ld e,a
    ld a,[de]
    cp MARK
    jr nz,.bad
    ld a,e
    sub P_SIZE+2-P_VERSION
    ld e,a
    ld a,[de]
    ld b,a
    cp FORMAT
    jr z,.game
    cp PAIRED_MAGIC
    jr nz,.bad
    ld a,c
    cp MAGIC_BANK
    jr nz,.bad
.game:
    inc e
    ld a,[de]
    cp c
    jr nz,.bad
    ld a,e
    sub P_GAME
    ld e,a
    ld a,b
    cp PAIRED_MAGIC
    jr z,.paired
    ; Only a legacy Magic record can describe ten to eighteen rooms.
    ld b,MAP_STAGES+1
    ld a,c
    cp MAGIC_BANK
    jr nz,.limit
    ld b,2*MAP_STAGES+1
.limit:
    ld a,[de]
    cp b
    jr nc,.bad
    jr .crc
.paired:
    ld a,[de]
    cp MAP_STAGES+1
    jr nc,.bad
    inc a
    ld b,a
    ; A historical room best must belong to the next playable stop.
    ld a,e
    add P_MAGIC_LEGACY
    ld e,a
    ld a,[de]
    and a
    jr z,.restore
    cp MAP_STAGES+1
    jr nc,.bad
    cp b
    jr nz,.bad
.restore:
    ld a,e
    and MIRROR
    ld e,a
.crc:
    call ProfileCrc
    ld a,[de]
    cp b
    jr nz,.bad
    inc e
    ld a,[de]
    cp c
    jr nz,.bad
    pop bc
    pop de
    pop hl
    ld l,P_VERSION
    ld a,[hl]
    and a
    jr z,.use
    ; Both valid. Generations advance modulo 256, including 255 -> 0.
    ld l,P_SERIAL
    ld a,e
    add P_SERIAL
    ld e,a
    ld a,[de]
    sub [hl]
    ret z
    bit 7,a
    ret nz
    ld e,MIRROR
.use:
    ld l,P_SLOT
    ld [hl],e
    ld l,0
    ld b,P_SIZE
.copy:
    ld a,[de]
    inc e
    ld [hl+],a
    dec b
    jr nz,.copy
    ret
.bad:
    pop bc
    pop de
    pop hl
    ret

; Resolve the two mirrors and their generations before translating a
; room save. This uses only WRAM. A later completed stage is the first
; opportunity to write the new format through the regular verified path.
PairMagicRooms:
    ld hl,sMagic+P_VERSION
    ld a,[hl]
    cp PAIRED_MAGIC
    jp z,TotalBests
    ld [hl],PAIRED_MAGIC

    ; Old thresholds for Spellbound, Triple Threat and Halfway.
    ld a,[sMagic]
    ld b,a
    ld c,0
    cp 3
    jr c,.triple
    set 0,c
.triple:
    and a
    jr z,.half
    ld a,[sArena]
    and a
    jr z,.half
    ld a,[sRiver]
    and a
    jr z,.half
    set 3,c
.half:
    ld a,[sArena]
    add b
    ld hl,sRiver
    add [hl]
    cp 18
    jr c,.pairs
    set 4,c
.pairs:
    push bc
    ld a,b
    srl a
    ld [sMagic],a
    ld b,a
    ld hl,sMagic+P_BESTS
    ld de,sMagic+P_BESTS
    jr z,.remainder
    ; Read six bytes and write three. Stage records never overtake
    ; the unread rooms. Add the two scores in packed decimal tens.
.loop:
    REPT ARCADE_SCORE_BYTES
        ld a,[hl+]
        ld [de],a
        inc e
    ENDR
    ld a,e
    sub ARCADE_SCORE_BYTES
    ld e,a
    and a
    REPT ARCADE_SCORE_BYTES
        ld a,[de]
        adc [hl]
        daa
        ld [de],a
        inc l
        inc e
    ENDR
    jr nc,.next
    ld a,$99
    REPT ARCADE_SCORE_BYTES
        dec e
        ld [de],a
    ENDR
    REPT ARCADE_SCORE_BYTES
        inc e
    ENDR
.next:
    dec b
    jr nz,.loop
.remainder:
    pop bc
    push de
    ; Read the unpaired score before clearing the old high records.
    ; On a new-format save this credit is separate from the nine bests.
    ld de,sMagic+P_MAGIC_CREDIT
    bit 0,b
    jr z,.even
    REPT ARCADE_SCORE_BYTES
        ld a,[hl+]
        ld [de],a
        inc e
    ENDR
    srl b
    inc b
    jr .meta
.even:
    xor a
    ld b,a
    REPT ARCADE_SCORE_BYTES
        ld [de],a
        inc e
    ENDR
.meta:
    ld a,b
    ld [sMagic+P_MAGIC_LEGACY],a
    ld a,c
    ld [sMagic+P_MAGIC_FLAGS],a
    pop hl
.clear:
    ld a,l
    cp P_EXTRA
    jr nc,.tail
    xor a
    ld [hl+],a
    jr .clear
.tail:
    ld l,P_MAGIC_CREDIT+ARCADE_SCORE_BYTES
    ld b,P_VERSION-(P_MAGIC_CREDIT+ARCADE_SCORE_BYTES)
    xor a
.unused:
    ld [hl+],a
    dec b
    jr nz,.unused
    jp TotalBests

; Write the inactive half first. Compare all payload bytes and the CRC
; before committing. Refresh the other copy only after that marker sticks.
CommitProfile::
    call ActiveProfile
    ld a,10
    ld [$0000],a
    ld a,h
    sub HIGH(sMagic)-SRAM_PAGE
    ld d,a
    ; Repeating a lower or equal score with no new skills needs no write.
    ld l,P_SLOT
    ld e,[hl]
    ld l,0
    ld b,P_SIZE
.same:
    ld a,[de]
    cp [hl]
    jr nz,.changed
    inc e
    inc l
    dec b
    jr nz,.same
    ld l,P_ERROR
    ld a,[hl]
    and a
    jr z,.close
.changed:
    ; Freeze any legacy allowance on a real save only. Opening the map,
    ; switching games or tying a record cannot trigger a migration write.
    ld a,h
    cp HIGH(sArena)
    jr nz,.serial
    ld l,P_LEVELS
    ld a,[hl]
    and a
    jr z,.serial
    ld a,[sCourtCredit]
    or COURT_PRICED
    ld l,P_PRICING
    ld [hl],a
.serial:
    ld l,P_SERIAL
    inc [hl]
    push de
    ld d,h
    ld e,0
    call ProfileCrc
    ld h,d
    pop de
    ld l,P_SLOT
    ld a,[hl]
    xor MIRROR
    call .write
    ld l,P_ERROR
    jr z,.verified
    ld [hl],1
    ; A failed attempt must not consume a generation.
    ld l,P_SERIAL
    dec [hl]
    jr .close
.verified:
    ld [hl],0
    ld l,P_SLOT
    ld a,[hl]
    xor MIRROR
    ld [hl],a
    xor MIRROR
    call .write
    call ConfirmChampion
    call RememberPrizes
.close:
    xor a
    ld [$0000],a
    ret
.write:
    ld e,a
    add P_SIZE+2
    ld e,a
    xor a
    ld [de],a
    ld a,[de]
    and a
    ret nz
    ld a,e
    and MIRROR
    ld e,a
    ld l,0
    push bc
    ld b,P_SIZE
.loop:
    ld a,[hl+]
    ld [de],a
    inc e
    dec b
    jr nz,.loop
    pop bc
    ld a,b
    ld [de],a
    inc e
    ld a,c
    ld [de],a
    ld a,e
    and MIRROR
    ld e,a
    ld l,0
    push bc
    ld b,P_SIZE
.verify:
    ld a,[de]
    cp [hl]
    jr nz,.failed
    inc e
    inc l
    dec b
    jr nz,.verify
    pop bc
    ld a,[de]
    cp b
    ret nz
    inc e
    ld a,[de]
    cp c
    ret nz
    inc e
    ld a,MARK
    ld [de],a
    ld a,[de]
    cp MARK
    ret
.failed:
    pop bc
    ret

; H still points at the game whose new slot just verified. The in-memory
; clears can be ahead of the cartridge after NOT SAVED. Conversely, a
; failed high-score replay does not invalidate an earlier saved finish.
ConfirmChampion:
    ld l,P_CLEARS
    ld a,[hl]
    ld l,P_VERIFIED
    cp [hl]
    ret z
    ld [hl],a
    call SavedChampion
    ret nz
    ld a,1
    ldh [hCelebrate],a
    ret

; Z when all three profiles have saved their nine unique stages.
SavedChampion:
    ld a,[sMagic+P_VERIFIED]
    ld hl,sArena+P_VERIFIED
    add [hl]
    ld hl,sRiver+P_VERIFIED
    add [hl]
    cp MAP_STAGES*3
    ret

; Stars are hints, never proof of an unlock. One independent three-byte
; entry per trophy lives outside the six profile slots.
; The one-based acquisition order is written last. A torn entry can lose
; a star, never a score, an unlock, an award or another unread star.
DEF STAR_PAGE EQU $a400
DEF TROPHY_COUNT EQU 18
ASSERT HIGH(STAR_PAGE) >= SRAM_PAGE + 3 && LOW(STAR_PAGE) == 0

; SRAM is still enabled after a verified profile write. Only visit this
; attempt's awards. Earlier awards keep their own unread state.
RememberPrizes:
    ldh a,[hResult]
    and a
    ret z
    ld b,a
    ldh a,[sAwards]
    ld c,a
    ldh a,[hUnread]
    add LOW(hPrizes)-1
    ld l,a
    ld h,$ff
    ld d,HIGH(STAR_PAGE)
.next:
    ld a,[hl-]
    dec a
    ld e,a
    ld a,e
    add TROPHY_COUNT
    ld e,a
    ld a,c
    cpl
    ld [de],a
    ld a,e
    add TROPHY_COUNT
    ld e,a
    xor c
    xor $a5
    ld [de],a
    ld a,e
    sub TROPHY_COUNT*2
    ld e,a
    ld a,c
    ld [de],a
    dec c
    dec b
    jr nz,.next
    ret

; Rebuild the queue in acquisition order, including holes left by
; individual reads. Invalid, unearned and out-of-range entries are inert.
; This is strictly read-only, including when upgrading an older profile.
RestorePrizes:
    ld hl,hPrizes
    ld b,TROPHY_COUNT
    xor a
.empty:
    ld [hl+],a
    dec b
    jr nz,.empty
    ld a,10
    ld [$0000],a
    ld de,STAR_PAGE
.entry:
    ld a,e
    add LOW(sMedals)
    ld l,a
    ld h,$ff
    ld a,[hl]
    and a
    jr z,.next
    ld a,[de]
    and a
    jr z,.next
    ld c,a
    ldh a,[sAwards]
    cp c
    jr c,.next
    ld h,d
    ld a,e
    add TROPHY_COUNT
    ld l,a
    ld a,[hl]
    cpl
    cp c
    jr nz,.next
    ld a,l
    add TROPHY_COUNT
    ld l,a
    xor c
    xor $a5
    cp [hl]
    jr nz,.next
    ld h,$ff
    ld a,c
    add LOW(hPrizes)-1
    ld l,a
    ld a,e
    inc a
    ld [hl],a
.next:
    inc e
    ld a,e
    cp TROPHY_COUNT
    jr c,.entry
    xor a
    ld [$0000],a
    ld hl,hPrizes
    ld d,h
    ld e,l
    ld b,TROPHY_COUNT
.pack:
    ld a,[hl+]
    and a
    jr z,.skip
    ld [de],a
    inc e
    ldh [hFresh],a
.skip:
    dec b
    jr nz,.pack
    ld a,e
    sub LOW(hPrizes)
    ldh [hUnread],a
    ret

; The selected case has already been found in the unread queue.
DismissPrize:
    ldh a,[sCursor]
    ld l,a
    ld h,HIGH(STAR_PAGE)
    ld a,10
    ld [$0000],a
    xor a
    ld [hl],a
    ld [$0000],a
    ret

; Prices are indexed by the stable save/combat IDs, never screen order.
CourtPrices:
    db 3,4 ; Fast Cast
    db 2,3 ; Mongo
    db 1,2 ; Dash Blast

; Map a display row to a zero-based power ID (and vice versa).
CourtIndex::
    ld b,a
    ld a,2
    sub b
    ret

; A = zero-based power ID. Return HL = rank, E = ID, A = price (zero at MAX).
CourtPrice::
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    ld a,[hl]
    cp 2
    jr c,.cost
    xor a
    ret
.cost:
    push hl
    add e
    add e
    ld c,a
    ld b,0
    ld hl,CourtPrices
    add hl,bc
    ld a,[hl]
    pop hl
    ret

; The two high pairs of a score in tens hold its thousands. Store the
; same low/high packed-BCD pairs for both comparison and the next goal.
CourtMilestones:
    dw $0002,$0006,$0012,$0019,$0026
    dw $0034,$0042,$0050,$0058,$0066
    dw $0074,$0082,$0090,$0100,$0112
.end:
DEF COURT_POINTS EQU (CourtMilestones.end-CourtMilestones)/2
ASSERT COURT_POINTS == 1+2 + 2+3 + 3+4
OldCourtMilestones:
    dw $0002,$0010,$0020,$0032,$0045,$0060
.end:

CourtEarned::
    ld hl,CourtMilestones
    ld b,COURT_POINTS
.count:
    ld a,[sArena+P_TOTAL+1]
    ld e,a
    ld a,[sArena+P_TOTAL+2]
    ld d,a
    ld c,0
.next:
    ld a,e
    sub [hl]
    inc hl
    ld a,d
    sbc [hl]
    jr c,.done
    inc hl
    inc c
    dec b
    jr nz,.next
.done:
    ld a,c
    ret

; The credit never grows on replay and cannot leave unusable points.
CourtBudget:
    ld a,[sCourtEarned]
    ld hl,sCourtCredit
    add [hl]
    cp COURT_POINTS
    ret c
    ld a,COURT_POINTS
    ret

; Decode the collection once on entry, independent of map focus.
ReadUpgrades::
    call CourtEarned
    ld [sCourtEarned],a
    xor a
    ld [sCourtCredit],a
    ld bc,0 ; current cost, number of ranks
    ld a,[sArena+P_LEVELS]
    ld hl,sOwned
    FOR I,3
        ld e,a
        and 3
        cp 3
        jp z,.invalid
        ld [hl+],a
        and a
        jr z,.next{d:I}
        dec a
        jr z,.first{d:I}
        ld a,[CourtPrices+I*2+1]
        add b
        ld b,a
        inc c
.first{d:I}:
        ld a,[CourtPrices+I*2]
        add b
        ld b,a
        inc c
.next{d:I}:
        ld a,e
        rrca
        rrca
    ENDR
    and $03
    jr nz,.invalid
    ld a,[sArena+P_PRICING]
    and a
    jr z,.legacy
    sub COURT_PRICED
    cp COURT_POINTS+1
    jr nc,.invalid
    jr .credit
.legacy:
    ; Honor every valid old rank and at least the original unspent
    ; balance. Cover only the difference after applying the new curve.
    ld a,c
    and a
    jr z,.balance
    push bc
    ld hl,OldCourtMilestones
    ld b,(OldCourtMilestones.end-OldCourtMilestones)/2
    call CourtEarned.count
    pop bc
    sub c
    jr c,.invalid
    add b
    ld hl,sCourtEarned
    sub [hl]
    jr c,.balance
.credit:
    ld [sCourtCredit],a
.balance:
    call CourtBudget
    sub b
    jr c,.invalid
    ld [sCourtLeft],a
    ld a,[sArena+P_EQUIP]
    and a
    jr z,.use
    cp 4
    jr nc,.none
    ld e,a
    ld d,0
    ld hl,sOwned-1
    add hl,de
    ld a,[hl]
    and a
    jr z,.none
    ld a,e
.use:
    ld [sEquipped],a
    ret
.invalid:
    xor a
    ld [sCourtCredit],a
    ld a,[sCourtEarned]
    ld [sCourtLeft],a
    xor a
    ld hl,sOwned
    ld [hl+],a
    ld [hl+],a
    ld [hl],a
.none:
    xor a
    jr .use

ActiveProfile:
    ldh a,[hArcadeGame]
    add HIGH(sMagic)-1
    ld h,a
    ld l,0
    ret

; A one-based stage, H profile page. HL addresses the low BCD pair.
BestAddress:
    dec a
    ld l,a
    add a
    add l
    add P_BESTS
    ld l,a
    ret

; DE = Magic's HUD best. Only a full clear can retire a pre-pairing
; room record. Treat it as the previous best, never as live points.
; Keep P_TOTAL intact so CompleteStage credits only an improvement.
ApplyRoomBest::
    ldh a,[sCursor]
    ld hl,sMagic+P_MAGIC_LEGACY
    cp [hl]
    ret nz
    ld [hl],0
    inc l
    ld b,ARCADE_SCORE_BYTES
    call CopyLine
    ldh a,[sCursor]
    call BestAddress
    ld de,sMagic+P_MAGIC_CREDIT
    REPT ARCADE_SCORE_BYTES
        ld a,[de]
        ld [hl+],a
        xor a
        ld [de],a
        inc e
    ENDR
    ret

; Called on every stage entry including retry, before awarding any points.
; A = stage, HL = game's read-only best for the HUD and pause card.
GetStageBest::
    ldh [sCursor],a
    ld d,h
    ld e,l
    xor a
    ldh [hCardKind],a
    ldh [hRibbonIndex],a
    ldh [hRibbonClock],a
    ldh [hRibbonTiles+1],a
    ldh [sRecord],a
    ldh [hMatched],a
    ldh [hResult],a
    ldh [hCelebrate],a
    call ActiveProfile
    ld l,P_FOCUS
    ldh a,[sCursor]
    ld [hl],a
    call BestAddress
    ld b,3
    jp CopyLine

; A crossing can improve a local metric. Only a clear publishes it.
ImproveSkill::
    cp [hl]
    ret c
    ld [hl],a
    ret

; Only a successful clear may enter here. HL = this attempt, DE = HUD best.
; A tie keeps the old record. Unlock only the next contiguous stage.
CompleteStage::
    push de
    push hl
    call ActiveProfile
    ; Compare actual totals so a capped record only announces the
    ; credited points. Never change the profile to obtain a display value.
    ld l,P_TOTAL
    ld de,sGain
    ld b,3
    call CopyLine
    ld l,P_CLEARS
    ldh a,[sCursor]
    ld b,a
    ld a,[hl]
    inc a
    cp b
    jr nz,.compare
    ld [hl],a
.compare:
    ld a,b
    call BestAddress
    inc l
    inc l
    pop de
    inc de
    inc de
    ld b,3
.pair:
    ld a,[de]
    cp [hl]
    jr c,.keep
    jr nz,.new
    dec de
    dec hl
    dec b
    jr nz,.pair
    ld a,1
    ldh [hMatched],a
.keep:
    pop de
    jr .save
.new:
    ld a,1
    ldh [sRecord],a
    ; Rewind both pointers to the low pair and copy all three bytes.
    ld a,b
    dec a
    ld c,a
    ld a,e
    sub c
    ld e,a
    jr nc,.page
    dec d
.page:
    ld a,l
    sub c
    ld l,a
    REPT 3
        ld a,[de]
        ld [hl+],a
        inc de
    ENDR
    pop de
    ld a,l
    sub 3
    ld l,a
    ld b,3
    call CopyLine
    call TotalBests
    ld l,P_TOTAL
    ld de,sGain
    and a
    REPT 3
        ld a,[de]
        ld b,a
        ld a,[hl+]
        sbc b
        daa
        ld [de],a
        inc de
    ENDR
.save:
    call CountAwards
    jp CommitProfile

; Recompute from scratch on load and on improvement. Failed
; attempts, unbanked points and completed runs are never addends.
TotalBests:
    ld l,P_CLEARS
    ld b,[hl]
    ld l,P_TOTAL
    xor a
    ld [hl+],a
    ld [hl+],a
    ld [hl],a
    ld a,h
    cp HIGH(sMagic)
    jr nz,.records
    ld a,[sMagic+P_MAGIC_LEGACY]
    and a
    jr z,.records
    ld l,P_TOTAL
    ld de,sMagic+P_MAGIC_CREDIT
    REPT ARCADE_SCORE_BYTES
        ld a,[de]
        ld [hl+],a
        inc e
    ENDR
.records:
    ld a,b
    and a
    ret z
    ld d,h
    ld e,P_BESTS
.stage:
    ld l,P_TOTAL
    ld a,[de]
    add [hl]
    daa
    ld [hl+],a
    inc e
    ld a,[de]
    adc [hl]
    daa
    ld [hl+],a
    inc e
    ld a,[de]
    adc [hl]
    daa
    ld [hl],a
    jr c,.cap
    inc e
    dec b
    jr nz,.stage
    ret
.cap:
    ld a,$99
    ld [hl-],a
    ld [hl-],a
    ld [hl],a
    ret

; Four ordinary messages indexed by the record and trophy flags.
; A failed readback takes priority over all positive save feedback.
ResultNotice::
    call ActiveProfile
    ld l,P_ERROR
    ld a,[hl]
    and a
    ld a,4
    ret nz
    ldh a,[sRecord]
    add a
    ld b,a
    ldh a,[hResult]
    and a
    jr z,.flag
    ld a,1
.flag:
    or b
    ret

; A new best puts a low C under the Magic and Court clear melodies.
; Puddle uses the other voice so the last gate can finish ringing.
RecordAccent::
    call ResultNotice
    and 2
    ret z
    xor a
    ldh [$ff10],a
    ld a,$80
    ldh [$ff11],a
    ld a,$74
    ldh [$ff12],a
    ld a,LOW(1547) ; C4
    ldh [$ff13],a
    ld a,$86
    ldh [$ff14],a
    ret
