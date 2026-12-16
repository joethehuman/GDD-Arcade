; Fast Cast, Mongo and Dash Blast occupy two bits each, low to high.
; Keep the Batch 1 defaults for absent or invalid entries. A pending rank
; still has the previous wave's legal split until the player confirms.
rankBudgets: db 0,1,2,2,3,3,4,4,4
rankDefaults: db $00,$01,$05,$05,$15,$15,$19,$19,$19
ASSERT rankDefaults - rankBudgets == LAST_WAVE+1
ASSERT @ - rankDefaults == LAST_WAVE+1

waveSlot:
    ld a,[wave]
    add P_POWERS
    ld l,a
    ld h,HIGH(sArena)
    ret

packRanks:
    ld a,[impact]
    swap a
    ld b,a
    ld a,[mongo]
    add a
    add a
    or b
    ld b,a
    ld a,[rapid]
    or b
    ret

unpackRanks:
    ld hl,rapid
    REPT 3
        ld b,a
        and 3
        ld [hl+],a
        ld a,b
        rrca
        rrca
    ENDR
    ret

; Validate the saved split C against zero-based wave A. No SRAM writes
; while choosing. Even an imported single-checkpoint profile may have
; uninitialized slots on earlier waves.
loadRanks:
    ld e,a
    ld d,0
    ld a,c
    call unpackRanks
    ld hl,rapid
    ld b,0
    REPT 3
        ld a,[hl+]
        cp 3
        jr nc,.fallback
        add b
        ld b,a
    ENDR
    ld hl,rankBudgets
    add hl,de
    ld a,[hl]
    cp b
    ret z
.fallback:
    ld hl,rankDefaults
    add hl,de
    ld a,[hl]
    jp unpackRanks

enterCourt:
    ld a,[sCursor]
    dec a
    ld [wave],a
    jr nz,.ranks
    ld a,[sArena]
    and a
    jp z,makeCard ; retain the opening control lesson on first play
    jp startWave
.ranks:
    call waveSlot
    ld a,[hl]
    and $3f
    ld c,a
    bit 6,[hl]
    jr z,.full
    ld a,[wave]
    dec a
    ld e,a
    ld d,0
    ld hl,afterWave
    add hl,de
    ld a,[hl]
    cp CHOOSE
    jr nz,.full
    ld a,e
    call loadRanks
    ld a,[sEdit]
    and a
    jr z,.due
    ; Start opens the entire budget, with the new point still free.
    ld [editLeft],a
    jr .edit
.due:
    ld hl,wave
    dec [hl]
    ld a,2
    ld [sEdit],a
    ld [cursor],a
    call nextPower
    ld a,CHOOSE
    ld [mode],a
    jp makeCard
.full:
    ld a,[wave]
    call loadRanks
    ld a,[sEdit]
    and a
    jp z,startWave
.edit:
    ld a,POWERS
    ld [mode],a
    jp makeCard

; A plays only a fully spent split. Use edges, one operation per press.
; B and Select leave before rememberPowers can touch the profile.
editPowers:
    ld a,[input_pressed]
    bit 5,a
    jp nz,ArcadeMap
    bit 4,a
    jr z,.pad
    ld a,[editLeft]
    and a
    jp z,startWave
    ret
.pad:
    ld hl,cursor
    bit 3,a
    jr nz,.down
    bit 2,a
    jr z,.trade
    ld a,[hl]
    and a
    jr nz,.up
    ld [hl],3
.up:
    dec [hl]
    jr .update
.down:
    inc [hl]
    ld a,[hl]
    cp 3
    jr c,.update
    ld [hl],0
    jr .update
.trade:
    and 3
    ret z
    ld b,a
    call upgradeSlot
    ld a,[hl]
    bit 1,b
    jr z,.invest
    and a
    ret z
    dec [hl]
    ld hl,editLeft
    inc [hl]
    jr .update
.invest:
    cp 2
    ret nc
    ld a,[editLeft]
    and a
    ret z
    inc [hl]
    ld hl,editLeft
    dec [hl]
.update:
    call click
    jp makeCard

rememberPowers:
    ld a,[wave]
    and a
    ret z
    call waveSlot
    call packRanks
    or POWER_SET
    cp [hl]
    jr nz,.save
    ld a,[sArena+P_ERROR]
    and a
    ret z
    jp CommitProfile
.save:
    ld [hl],a
    jp CommitProfile

finishWave:
    ld a,[wave]
    cp LAST_WAVE
    jr z,.skills
    ld hl,sArena
    cp [hl]
    jr nz,.skills ; a replay can't replace another wave's saved setup
    call waveSlot
    inc hl
    call packRanks
    ld b,a
    ld a,[wave]
    ld e,a
    ld d,0
    push hl
    ld hl,afterWave
    add hl,de
    ld a,[hl]
    pop hl
    cp CHOOSE
    ld a,POWER_SET
    jr nz,.commit
    ld a,POWER_DUE
.commit:
    or b
    ld [hl],a
.skills:
    ld hl,sArena+P_SKILL
    ld a,[bestChain]
    call ImproveSkill
    inc l
    ld a,[wave]
    cp DOZER
    jr c,.friend
    ld a,[heart]
    call ImproveSkill
.friend:
    inc l
    ld a,[bossBite]
    call ImproveSkill
    ld hl,score
    ld de,best
    jp CompleteStage

; Keep rank counters fixed as the cursor, hints and enabled action change.
buildCard:
    ld hl,.body
    call writeCard
    ld a,[wave]
    ld e,a
    ld d,0
    add '1'
    ld [cardMap+1*32+8],a
    ld hl,rankBudgets
    add hl,de
    ld a,[hl]
    add '0'
    ld [cardMap+3*32+17],a
    ld a,[editLeft]
    add '0'
    ld [cardMap+3*32+15],a
    cp '0'
    ld hl,.play
    jr z,.buttons
    ld hl,.spend
.buttons:
    call writeCard
    FOR I,3
        ld a,[upgrades+I]
        add '0'
        ld [cardMap+(5+3*I)*32+15],a
    ENDR
    ; Show the effect of the split on this very card, before committing.
    ld hl,.rates
    ld a,[rapid]
    ld e,a
    ld d,0
    add hl,de
    ld a,[hl]
    ld [cardMap+6*32+4],a
    ld a,[mongo]
    cp 2
    ld hl,.pair
    call z,writeCard
    ld a,[impact]
    cp 2
    ld hl,.wide
    call z,writeCard
    ld hl,cardMap+5*32+1
    ld de,3*32
    call highlightPower
    jp makeCard.finish
.body:
    ROW 3,1,GOLD,"WAVE 1 POWERS"
    ROW 2,3,SPLIT,"RANKS LEFT"
    ROW 15,3,GOLD,"0/0"
    GLYPH 2,5,LILAC,105
    ROW 4,5,MINT,"FAST CAST"
    ROW 15,5,MINT,"0/2"
    ROW 4,6,SPLIT,"3 CASTS / SEC"
    GLYPH 2,8,ROSE,104
    ROW 4,8,MINT,"MONGO"
    ROW 15,8,MINT,"0/2"
    ROW 4,9,SPLIT,"ORBIT AND BITE"
    GLYPH 2,11,GOLD,106
    ROW 4,11,MINT,"DASH BLAST"
    ROW 15,11,MINT,"0/2"
    ROW 4,12,SPLIT,"BURST AFTER A"
    GLYPH 1,14,LILAC,59
    ROW 2,14,LILAC,"PICK"
    ROW 7,14,LILAC,"<REFUND"
    ROW 15,14,LILAC,">ADD"
    GLYPH 10,16,GOLD,97
    ROW 12,16,GOLD,"CANCEL"
    dw 0
.play:
    GLYPH 2,16,GOLD,96
    ROW 4,16,GOLD,"PLAY"
    dw 0
.rates: db "346"
.pair:
    ROW 4,9,SPLIT,"2 RAPTORS BITE"
    dw 0
.wide:
    ROW 4,12,SPLIT,"WIDE 2X BLAST"
    dw 0
.spend:
    ROW 1,16,ROSE,"USE ALL"
    dw 0

highlightPower:
    ld a,[cursor]
    and a
    jr z,.point
.move:
    add hl,de
    dec a
    jr nz,.move
.point:
    ld [hl],62
    ld a,h
    add HIGH(cardColors)-HIGH(cardMap)
    ld h,a
    ld b,18
.glow:
    ld [hl],GOLD
    inc hl
    dec b
    jr nz,.glow
    ret

waveCard:
    ld a,[sEdit]
    and a
    jr z,.result
    ld hl,.pending
    call writeCard
    ld a,[wave]
    add '2'
    ld [cardMap+2*32+12],a
    jr .power
.result:
    ld a,[bossPrize]
    and a
    jr z,.totals
    ld hl,.prizeLine
    call writeCard
    ld hl,cardMap+3*32+14
    call prizeDigits
.totals:
    ld hl,.scores
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+1*32+8],a
    CARD_SCORE score,cardMap+4*32+11,'0',' '
    CARD_SCORE best,cardMap+5*32+11,'0',' '
    CARD_SCORE sArena+P_TOTAL,cardMap+6*32+11,'0',' '
    call ResultNotice
    add a
    ld e,a
    ld d,0
    ld hl,.notice
    add hl,de
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    call writeCard
    ld a,[mode]
    cp WON
    jr z,.won
    ld hl,.actions
    call writeCard
    ld a,[mode]
    cp CHOOSE
    jr z,.power
    ld a,[wave]
    inc a
    jp makeCard.lesson
.won:
    ld hl,.champion
    jp makeCard.compose
.power:
    ld hl,.options
    call writeCard
    FOR I,3
        ld a,[upgrades+I]
        cp 2
        jr c,.plus{d:I}
        ld hl,.max{d:I}
        call writeCard
        jr .ok{d:I}
.plus{d:I}:
        add '1'
        ld [cardMap+(9+I)*32+17],a
.ok{d:I}:
    ENDR
    ld hl,cardMap+9*32+1
    ld de,32
    call highlightPower
    call upgradeSlot
    ld a,[cursor]
    add a
    add [hl]
    add a
    ld e,a
    ld d,0
    ld hl,.hints
    add hl,de
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    jp makeCard.compose
.notice:
    dw .kept,.prize,.record,.both,.failed
.failed:
    ROW 4,2,ROSE,"SAVE FAILED!"
    dw 0
.kept:
    ROW 5,2,MINT,"BEST KEPT"
    dw 0
.prize:
    ROW 4,2,MINT,"NEW TROPHY!"
    dw 0
.record:
    ROW 4,2,MINT,"* NEW BEST *"
    dw 0
.both:
    ROW 1,2,MINT,"NEW BEST + TROPHY"
    dw 0
.prizeLine:
    ROW 2,3,LILAC,"BOSS BONUS +0000"
    dw 0
.scores:
    ROW 3,1,GOLD,"WAVE 1 CLEAR!"
    ROW 2,4,SPLIT,"SCORE"
    ROW 2,5,GOLD,"BEST     0000000"
    ROW 2,6,MINT,"TOTAL    0000000"
    dw 0
.pending:
    ROW 6,2,GOLD,"WAVE  2"
    ROW 3,5,MINT,"POWER EARNED!"
    GLYPH 2,15,GOLD,96
    ROW 4,15,GOLD,"PLAY"
    GLYPH 12,15,GOLD,97
    ROW 14,15,GOLD,"MAP"
    dw 0
.options:
    GLYPH 2,8,LILAC,22
    ROW 4,8,LILAC,"PICK A POWER"
    GLYPH 3,9,LILAC,105
    ROW 5,9,MINT,"FAST CAST"
    GLYPH 3,10,ROSE,104
    ROW 5,10,MINT,"MONGO"
    GLYPH 3,11,GOLD,106
    ROW 5,11,MINT,"DASH BLAST"
    dw 0
    FOR I,3
.max{d:I}:
        ROW 15,9+I,LILAC,"MAX"
        dw 0
    ENDR
.hints:
    dw .fast,.faster,.bite,.twin,.land,.wide
.fast:
    ROW 3,13,SPLIT,"3 TO 4 PER SEC"
    dw 0
.faster:
    ROW 3,13,SPLIT,"4 TO 6 PER SEC"
    dw 0
.bite:
    ROW 3,13,SPLIT,"ORBIT AND BITE"
    dw 0
.twin:
    ROW 3,13,SPLIT,"CLOCKWORK TWIN"
    dw 0
.land:
    ROW 3,13,SPLIT,"BURST AFTER A"
    dw 0
.wide:
    ROW 3,13,SPLIT,"WIDER 2X BLAST"
    dw 0
.champion:
    ROW 2,9,GOLD,"ARENA CHAMPION!"
    ROW 1,11,MINT,"ALL WAVES CLEARED"
    GLYPH 2,15,GOLD,96
    ROW 4,15,GOLD,"MAP"
    GLYPH 11,15,GOLD,97
    ROW 13,15,GOLD,"RETRY"
    dw 0
.actions:
    GLYPH 2,15,GOLD,96
    ROW 4,15,GOLD,"NEXT"
    GLYPH 11,15,GOLD,97
    ROW 13,15,GOLD,"RETRY"
    ROW 5,16,LILAC,"START MAP"
    dw 0
