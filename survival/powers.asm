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
