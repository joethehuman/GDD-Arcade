; Each channel has two 32-byte copies in bank 0. Commit marker is last.
; Mirror: level (0 empty, ff finished), best BCD, 10 bytes of game state,
; transition flag, generation. Only checkpoint data, never live pointers.
SECTION "Run mirrors", HRAM[$ff90]
sMagic:: ds 16
sArena:: ds 16
sRiver:: ds 16
sPractice:: ds 1
sCursor: ds 1
sLimit: ds 1
sLength: ds 1
sChannel: ds 1
sTotal: ds 1
sTarget: ds 1
sMedals: ds 9
sAwards: ds 1
sScores: ds 3

SECTION "Checkpoints", ROM0
LoadSaves:
    xor a
    ld [$4000],a
    ldh [sPractice],a
    ld a,10
    ld [$0000],a
    ld hl,sMagic
    ld de,$a000
    ld c,3
.row:
    push bc
    push hl
    ld b,16
    xor a
.clear:
    ld [hl+],a
    dec b
    jr nz,.clear
    pop hl
    call .read
    jr c,.second
    ld a,e
    add 32
    ld e,a
    call .read
    jr .next
.second:
    ld a,e
    add 32
    ld e,a
    push hl
    ld a,l
    add 15
    ld l,a
    ld a,[hl]
    pop hl
    inc a
    ld b,a
    ld a,e
    add 15
    ld e,a
    ld a,[de]
    ld c,a
    ld a,e
    sub 15
    ld e,a
    ld a,c
    cp b
    call z,.read
.next:
    ld a,e
    add 32
    ld e,a
    ld a,l
    add 16
    ld l,a
    pop bc
    dec c
    jr nz,.row
    xor a
    ld [$0000],a
    ret
.read:
    push de
    push hl
    ld h,d
    ld l,e
    call Sum16
    ld a,[hl+]
    cp b
    jr nz,.bad
    ld a,[hl+]
    cp c
    jr nz,.bad
    ld a,[hl]
    cp $d1
    jr nz,.bad
    pop hl
    pop de
    push hl
    push de
    ld b,16
.copy:
    ld a,[de]
    inc e
    ld [hl+],a
    dec b
    jr nz,.copy
    pop de
    pop hl
    scf
    ret
.bad:
    pop hl
    pop de
    and a
    ret

Sum16:
    ld b,19
    ld c,73
    REPT 16
        ld a,[hl+]
        add b
        ld b,a
        add c
        ld c,a
    ENDR
    ret

; HL = game's live record. Called only on transitions and Select.
CommitRun::
    ldh a,[sPractice]
    and a
    ret nz
    push hl
    ldh a,[hArcadeGame]
    dec a
    swap a
    add LOW(sMagic)
    ld l,a
    ld h,$ff
    inc l
    ld d,h
    ld e,l
    pop hl
    REPT 3
        ld a,[hl+]
        ld [de],a
        inc e
    ENDR
    ld a,e
    add 11
    ld l,a
    ld h,d
    inc [hl]
    ld a,[hl]
    and 1
    swap a
    add a
    ld c,a
    ld a,l
    and $f0
    ld l,a
    sub LOW(sMagic)
    add a
    add a
    add c
    ld e,a
    ld d,$a0
    ld a,10
    ld [$0000],a
    ld a,e
    add 18
    ld e,a
    xor a
    ld [de],a
    ld a,e
    sub 18
    ld e,a
    push hl
    call Sum16
    pop hl
    REPT 16
        ld a,[hl+]
        ld [de],a
        inc e
    ENDR
    ld a,b
    ld [de],a
    inc e
    ld a,c
    ld [de],a
    inc e
    ld a,$d1
    ld [de],a
    xor a
    ld [$0000],a
    ret
