; One profile, three independently recoverable channels. Only collection
; builds include this file. Never touch the v1 $a000..$a0bf region.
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
sEdit:: ds 1
sMedals: ds 18
sAwards: ds 1
sScores: ds 3
sSkill: ds 9
sRecord:: ds 1
sPage: ds 1

DEF FORMAT EQU $d2
DEF MARK EQU $a5
DEF MIRROR EQU $80
DEF SRAM_PAGE EQU $a1
ASSERT P_SIZE + 3 <= MIRROR

; CRC-16/CCITT-FALSE. Two aligned tables keep gate commits bounded.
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

SECTION "Checkpoints", ROM0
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
    ret

; H is the WRAM page. D is the SRAM page. C is the game ID.
LoadChannel:
    push bc
    push de
    push hl
    ld b,P_ERROR+1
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
    cp FORMAT
    jr z,.valid
    ; Convert only into WRAM. The first actual save writes the new format.
    ld a,FORMAT
    ld [hl+],a
    ld a,c
    ld [hl],a
    call ImportOld
.valid:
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
    cp FORMAT
    jr nz,.bad
    inc e
    ld a,[de]
    cp c
    jr nz,.bad
    ld a,e
    sub P_GAME
    ld e,a
    ld a,[de]
    cp 10
    jr c,.crc
    cp 19
    jr nc,.bad
    dec c
    jr nz,.bad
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

; Original menu records have 16 bytes, two running sums and marker $d1.
; Read both before choosing. Never divide a historical high across stages.
ImportOld:
    ld a,c
    dec a
    rrca
    rrca
    ld e,a
    ld d,$a0
    push de
    call OldValid
    pop de
    jr c,.first
    set 5,e
    push de
    call OldValid
    pop de
    ret nc
    jr .convert
.first:
    set 5,e
    push de
    call OldValid
    pop de
    jr nc,.older
    ld a,e
    add 15
    ld e,a
    ld a,[de]
    ld b,a
    res 5,e
    ld a,[de]
    inc a
    cp b
    jr nz,.base
    set 5,e
.base:
    ld a,e
    sub 15
    ld e,a
    jr .convert
.older:
    res 5,e
.convert:
    ld a,[de]
    and a
    ret z
    ld b,9
    ld a,c
    cp 1
    jr nz,.short
    ld b,18
.short:
    ld a,[de]
    cp $ff
    jr z,.complete
    dec a
    cp b
    ret nc
    ld b,a
.complete:
    ld l,P_CLEARS
    ld [hl],b
    ld l,P_OLD
    REPT 3
        inc e
        ld a,[de]
        ld [hl+],a
    ENDR
    ld a,c
    cp 1
    ret z
    ld a,b
    cp 9
    ret nc
    ld a,c
    cp 2
    jr z,.arena
    ; A partial first board has an unambiguous score. Later v1 scores
    ; include all prior boards. Keep the actual gates and miss count only.
    ld a,b
    add a
    add a
    add P_GATES
    ld l,a
    inc e
    ld a,b
    and a
    jr nz,.mask
    ld a,[de]
    ld [hl],a
.mask:
    inc l
    inc e
    inc e
    inc e
    ld a,[de]
    and 7
    cp 7
    ret z
    ld [hl+],a
    inc e
    inc e
    ld a,[de]
    ld [hl],a
    ret
.arena:
    ld a,b
    add P_POWERS
    ld l,a
    ld a,e
    add 8
    ld e,a
    ld a,[de] ; Fast Cast, Mongo, Dash Blast
    ld b,a
    inc e
    ld a,[de]
    add a
    add a
    or b
    ld b,a
    inc e
    ld a,[de]
    swap a
    or b
    and $3f
    ld b,a
    inc e
    ld a,[de]
    cp 2
    ld a,POWER_SET
    jr nz,.pack
    ld a,POWER_DUE
.pack:
    or b
    ld [hl],a
    ret

OldValid:
    push bc
    ld b,19
    ld c,73
    REPT 16
        ld a,[de]
        inc e
        add b
        ld b,a
        add c
        ld c,a
    ENDR
    ld a,[de]
    cp b
    jr nz,.bad
    inc e
    ld a,[de]
    cp c
    jr nz,.bad
    inc e
    ld a,[de]
    cp $d1
    jr nz,.bad
    scf
    pop bc
    ret
.bad:
    and a
    pop bc
    ret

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

; Stars are hints, never proof of an unlock. One independent three-byte
; entry per trophy lives outside the legacy region and all six $d2 slots.
; The one-based acquisition order is written last. A torn entry can lose
; a star, never a score, a checkpoint, an award or another unread star.
DEF STAR_PAGE EQU $a400
DEF TROPHY_COUNT EQU 18
ASSERT HIGH(STAR_PAGE) >= SRAM_PAGE + 3 && LOW(STAR_PAGE) == 0

; SRAM is still enabled after a verified profile write. Only visit this
; attempt's awards. An earlier gate may already have recorded its star.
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

; Called on every stage entry including retry, before awarding any points.
; A = stage, HL = game's read-only best for the HUD or the loss card.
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
    ldh [hResult],a
    call ActiveProfile
    ldh a,[sCursor]
    call BestAddress
    ld b,3
    jp CopyLine

; Update an achievement metric only from a legitimate clear or gate.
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

; Recompute from scratch on load and on improvement. Old highs, failed
; attempts, unbanked points and completed runs are never addends.
TotalBests:
    ld l,P_CLEARS
    ld b,[hl]
    ld l,P_TOTAL
    xor a
    ld [hl+],a
    ld [hl+],a
    ld [hl],a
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

; All three games already have a clear flourish. On a new best, add a
; brief, quiet high harmony on the free square channel.
RecordAccent::
    call ActiveProfile
    ld l,P_ERROR
    ld a,[hl]
    and a
    ret nz
    ld a,[sRecord]
    and a
    ret z
    xor a
    ldh [$ff10],a
    ld a,$80
    ldh [$ff11],a
    ld a,$62
    ldh [$ff12],a
    ld a,LOW(1965)
    ldh [$ff13],a
    ld a,$87
    ldh [$ff14],a
    ret
