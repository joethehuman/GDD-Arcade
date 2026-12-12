; Packed ranks from low to high: Fast Cast, Mongo, Dash Blast. The cycle
; contains every legal split, not just recommended combinations. Starting
; a wave always validates the saved ranks against the wave's own budget.
powerLists:
    dw .zero,.one,.two,.two,.three,.three,.four,.four,.four
.zero:  db $00,$ff
.one:   db $01,$04,$10,$ff
.two:   db $05,$02,$11,$20,$14,$08,$ff
.three: db $15,$06,$09,$18,$24,$21,$12,$ff
.four:  db $19,$0a,$16,$22,$25,$28,$ff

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

; Select the legal list for wave A. Find packed ranks C, default to the
; first entry on an absent or impossible loadout. Return HL and start DE.
findRanks:
    add a
    ld e,a
    ld d,0
    ld hl,powerLists
    add hl,de
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    ld d,h
    ld e,l
.find:
    ld a,[hl]
    cp c
    ret z
    inc a
    jr z,.first
    inc hl
    jr .find
.first:
    ld h,d
    ld l,e
    ret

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
    ld a,[sEdit]
    and a
    jr nz,.full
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
    ; A power was earned but not yet chosen. Recreate the original
    ; three-way choice, without replaying the wave or awarding any XP.
    ld a,[wave]
    dec a
    ld [wave],a
    call findRanks
    ld a,[hl]
    call unpackRanks
    ld a,2
    ld [sEdit],a
    ld [cursor],a
    call nextPower
    ld a,CHOOSE
    ld [mode],a
    jp makeCard
.full:
    ld a,[wave]
    call findRanks
    ld a,[hl]
    call unpackRanks
    ld a,[sEdit]
    and a
    jp z,startWave
    ld a,POWERS
    ld [mode],a
    jp makeCard

editPowers:
    ld a,[input_pressed]
    bit 5,a
    jp nz,ArcadeMap
    and CONFIRM
    jp nz,startWave
    ld a,[input_pressed]
    and 15
    ret z
    call packRanks
    ld c,a
    ld a,[wave]
    call findRanks
    ld a,[input_pressed]
    and 9
    jr z,.prev
    inc hl
    ld a,[hl]
    inc a
    jr nz,.apply
    ld h,d
    ld l,e
    jr .apply
.prev:
    ld a,l
    cp e
    jr nz,.back
.last:
    ld a,[hl+]
    inc a
    jr nz,.last
    dec hl
.back:
    dec hl
.apply:
    ld a,[hl]
    call unpackRanks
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

; One tap cycles a whole valid combination. No points to spend, no empty
; slots, no way to bring more upgrades to an earlier wave.
buildCard:
    ld hl,.body
    call writeCard
    ld a,[wave]
    add '1'
    ld [cardMap+2*32+8],a
    FOR I,3
        ld a,[upgrades+I]
        add '0'
        ld [cardMap+(5+3*I)*32+15],a
    ENDR
    jp makeCard.finish
.body:
    ROW 3,2,GOLD,"WAVE 1 POWERS"
    GLYPH 2,5,LILAC,105
    ROW 4,5,MINT,"FAST CAST"
    ROW 15,5,GOLD,"0/2"
    ROW 4,6,SPLIT,"FIRE FASTER"
    GLYPH 2,8,ROSE,104
    ROW 4,8,MINT,"MONGO"
    ROW 15,8,GOLD,"0/2"
    ROW 4,9,SPLIT,"ORBIT AND BITE"
    GLYPH 2,11,GOLD,106
    ROW 4,11,MINT,"DASH BLAST"
    ROW 15,11,GOLD,"0/2"
    ROW 4,12,SPLIT,"BLAST ON STOP"
    GLYPH 6,14,LILAC,22
    ROW 8,14,LILAC,"CHANGE"
    GLYPH 2,16,GOLD,96
    ROW 4,16,GOLD,"PLAY"
    GLYPH 12,16,GOLD,97
    ROW 14,16,GOLD,"MAP"
    dw 0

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
    ld a,[cursor]
    ld hl,cardMap+9*32+1
    ld de,32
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
    ROW 3,13,SPLIT,"SECOND RAPTOR"
    dw 0
.land:
    ROW 3,13,SPLIT,"BLAST ON STOP"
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
