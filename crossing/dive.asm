; One pontoon in three dips. Advance its left edge by precisely the integer
; displacement used by the deck and its riders. Its entire 40px beam stays
; on screen through both warning steps and the short interval underwater.
DEF DIVE_EARLY EQU 1
DEF DIVE_LATE  EQU 2
DEF DIVE_GONE  EQU 3

InitDive:
    xor a
    ld [wDiveRow], a
    ld [wDive], a
    ld [wDiveX], a
    ld a, [wStage]
    cp 7
    jr z, .fort
    cp 9
    ret nz
    ld hl, wLanes + 2 * LANE_SIZE + PHASE
    ld a, 2
    ld [wDiveRow], a
    ld a, 3 * 72
    sub [hl]
    jr .set
.fort:
    ld hl, wLanes + 4 * LANE_SIZE + PHASE
    ld a, 4
    ld [wDiveRow], a
    ld a, 2 * 80
    sub [hl]
.set:
    ld [wDiveX], a
    call DivePhase
    ld [wDive], a
    ret

MoveDive:
    ld a, [wDiveRow]
    and a
    ret z
    cp 2
    jr z, .east
    ld a, [wLanes + 4 * LANE_SIZE + CARRY_X]
    ld hl, wDiveX
    add [hl]
    cp $ff
    jr nz, .write
    ld a, 3 * 80 - 1
    jr .write
.east:
    ld a, [wLanes + 2 * LANE_SIZE + CARRY_X]
    ld hl, wDiveX
    add [hl]
    cp 3 * 72
    jr c, .write
    xor a
.write:
    ld [hl], a
    call DivePhase
    ld hl, wDive
    cp [hl]
    ret z
    ld [hl], a
    and a
    ret z
    cp DIVE_GONE
    ret nc
    ld a, [wHop]
    and a
    ret nz
    call NearDive
    jp c, BubbleSound
    ret

; The cues last 23px at 9/16 px per tick in the fortress, or 36px at
; 15/16 on the regatta. The finale also stays underwater 18px longer.
DivePhase:
    ld c, a
    ld a, [wDiveRow]
    cp 2
    ld a, c
    jr z, .east
    cp 54
    jr c, .clear
    cp 81
    jr c, .gone
    cp 92
    jr c, .late
    cp 104
    jr c, .early
    jr .clear
.east:
    cp 18
    jr c, .clear
    cp 36
    jr c, .early
    cp 54
    jr c, .late
    cp 99
    jr c, .gone
.clear:
    xor a
    ret
.early:
    ld a, DIVE_EARLY
    ret
.late:
    ld a, DIVE_LATE
    ret
.gone:
    ld a, DIVE_GONE
    ret

; Carry if standing on the dipping pontoon or lining up to board it.
NearDive:
    ld a, [wDiveRow]
    ld c, a
    ld a, [wRow]
    sub c
    cp 2
    ret nc
    ld a, [wDiveX]
    ld c, a
    ld a, [wX]
    sub c
    add 10
    cp 60
    ret

; The lane's other decks remain exactly as drawn. Tile +7 is always a
; clean water sample between the end of this wake and the next pontoon.
; Erase the moving tiles at -1..+6, including any partial edge tiles.
FloodDeck:
    ld a, [wDive]
    cp DIVE_GONE
    ret nz
    ld hl, wMap + FIELD_MAP + 2 * 64
    ld a, [wDiveRow]
    cp 2
    jr z, .x
    ld hl, wMap + FIELD_MAP + 4 * 64
.x:
    ld a, [wDiveX]
    srl a
    srl a
    srl a
    add l
    ld l, a
    call .erase
    ld de, 24
    add hl, de
.erase:
    ld a, l
    add 7
    ld l, a
    ld b, [hl]
    sub 8
    ld l, a
    ld a, b
    REPT 8
        ld [hl+], a
    ENDR
    inc hl
    ret

; Four objects share the unused station signal slots. Drop the near
; and far tips one row, then two. Both sets of bubbles lie beyond the
; player's stance. After the dip, only a short trail of bubbles remains.
DiveSprites:
    ld a, [wMode]
    cp CLEAR
    ret z
    ld a, [wDiveRow]
    swap a
    add FIELD_Y + 16
    ld c, a
    ld a, [wDiveX]
    add 8
    ld b, a
    ld hl, wOAM + 40
    ld a, [wDive]
    cp DIVE_GONE
    jr z, .bubbles
    add TDip - 1
    ld d, a
    ld e, 4
    call Object
    ld a, b
    add 32
    ld b, a
    set 5, e
    call Object
    ld a, b
    sub 39
    ld b, a
    dec c
    dec c
    call .pose
    call Object
    ld a, b
    add 46
    ld b, a
    set 5, e
    jp Object
.bubbles:
    call .pose
    inc c
    inc c
    inc b
    inc b
    call Object
    ld a, b
    add 9
    ld b, a
    inc c
    inc c
    set 5, e
    call Object
    ld a, b
    add 10
    ld b, a
    res 5, e
    call Object
    ld a, b
    add 9
    ld b, a
    dec c
    dec c
    set 5, e
    jp Object
.pose:
    ld a, [wFrame]
    rrca
    rrca
    rrca
    and 1
    add TDip + 2
    ld d, a
    ld e, 5
    ret
