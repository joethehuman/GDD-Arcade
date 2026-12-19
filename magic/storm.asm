; A storm can reach an otherwise safe perch. Lock to one eight-pixel
; column, show it in gold, then strike only that column. Nobody needs
; to read the footer to know where the bolt will land.
StagePressure:
    ld a,[wStage]
    add a
    add a
    ld e,a
    ld d,0
    ld hl,.settings
    add hl,de
    ld a,[hli]
    ld [wPace],a
    ld a,[hli]
    ld [wSealLife],a
    sub SEAL_WAIT
    ld [wRiseAt],a
    ld a,[hli]
    ld [wInterval],a
    ld [wStormWait],a
    ld a,[hl]
    ld [wWarning],a
    ret

; Added sixteenths of a pixel per tick, seal life, quiet ticks, warning.
; Extra trap time in crowded and split-start rooms. Feed Run is the
; faster single-lane break. Keep the storm most frequent in Best in Show.
.settings:
    db   0, 208,   0,   0  ; 1
    db   1, 224,   0,   0  ; 2
    db   0, 216,   0,   0  ; 3
    db   2, 208,   0,   0  ; 4
    db   1, 216,   0,   0  ; 5
    db   2, 208,   0,   0  ; 6
    db   2, 196, 210,  60  ; 7
    db   3, 200, 184,  58  ; 8
    db   4, 192, 168,  56  ; 9
    db   4, 184, 154,  53  ; 10
    db   5, 188, 140,  50  ; 11
    db   5, 180, 126,  48  ; 12
    db   6, 180, 118,  46  ; 13
    db   6, 172, 110,  49  ; 14
    db   7, 164, 102,  43  ; 15
    db   8, 164,  91,  41  ; 16
    db   9, 176,  78,  39  ; 17
    db  10, 144,  66,  36  ; 18
    ASSERT @ - .settings == 4*ROOM_COUNT

DEF STORM_FLASH EQU 12

Storm:
    ld a,[wInterval]
    and a
    ret z
    ld a,[wLeft]
    and a
    ret z
    ld a,[wStormPhase]
    cp 2
    call z,.live
    ld hl,wStormWait
    dec [hl]
    ret nz
    ld a,[wStormPhase]
    and a
    jr z,.mark
    dec a
    jr z,.strike
    xor a
    ld [wStormPhase],a
    ld a,[wInterval]
    ld [hl],a
    ld a,[wSeconds]
    and a
    ret nz
    ; Once the time bonus runs out, halve the gap, never the warning.
    srl [hl]
    ret
.mark:
    ld a,[wWarning]
    ld [hl],a
    ld a,[wX]
    and $f8
    add 4
    ld [wStormX],a
    call .backup
    ld a,1
    ld [wStormPhase],a
    call .prepare
    ; A falling whistle on the movement voice. Leave pop notes alone.
    ld a,10
    ld [wVoiceHold],a
    ld a,$1b
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$72
    ldh [rNR12],a
    ld a,$38
    ldh [rNR13],a
    ld a,$87
    ldh [rNR14],a
    ret
.strike:
    ld [hl],STORM_FLASH
    ld a,2
    ld [wStormPhase],a
    call .prepare
    ld a,$82
    ldh [rNR42],a
    ld a,$33
    ldh [rNR43],a
    ld a,$80
    ldh [rNR44],a
    ret

; Check only after a full frame of the red strike has been sent. The
; pounce's short protection and all links already on a fuse are safe.
.live:
    ld a,[wFuses]
    and a
    ret nz
    ld a,[wGuard]
    and a
    ret nz
    ld a,[wStormX]
    ld b,a
    ld a,[wX]
    sub b
    ld c,a
    call Abs
    cp 8
    ret nc
    jp Hurt.damage

; Build both planes in work RAM outside VBlank. Only the new tiles of
; the background column change. Keep the floor, HUD and sprites intact.
.prepare:
    ld hl,wStormInks
    ld b,15
.color:
    ld [hli],a
    dec b
    jr nz,.color
    ld hl,wStormArt
    ld a,[wStormPhase]
    cp 2
    jr z,.lightning
    ld [hl],16
    inc l
    ld b,14
.dashes:
    ld [hl],17
    inc l
    dec b
    jr nz,.dashes
    ld c,18
    jr .shelves
.lightning:
    ld b,7
.zigzag:
    ld [hl],19
    inc l
    ld [hl],20
    inc l
    dec b
    jr nz,.zigzag
    ld [hl],19
    ld c,21
.shelves:
    ld a,[wLedges]
    ld l,a
    ld a,[wLedges+1]
    ld h,a
    ld a,[wStormX]
    ld b,a
.next:
    ld a,[hli]
    and a
    ret z
    cp FLOOR_Y
    ret nc
    ld d,a
    ld a,b
    cp [hl]
    jr c,.skip
    inc hl
    cp [hl]
    jr nc,.miss
    ld a,d
    rrca
    rrca
    rrca
    add LOW(wStormArt)-1
    ld e,a
    ld d,HIGH(wStormArt)
    ld a,c
    ld [de],a
    jr .miss
.skip:
    inc hl
.miss:
    inc hl
    jr .next
    ASSERT HIGH(wStormArt) == HIGH(wStormInks+14)

; Read both planes from the original stage while outside VBlank.
; Start at row 1, copy rows 1..15 and skip the floor and two HUD rows.
.backup:
    ASSERT LOW(wRoomBuffer) == 0
    rrca
    rrca
    rrca
    and 31
    add 32
    ld l,a
    ld h,HIGH(wRoomBuffer)
    ld de,wStormBackup
    ld bc,32
    call .plane
    ld a,l
    add 96
    ld l,a
.plane:
    REPT 15
        ld a,[hl]
        ld [de],a
        inc e
        add hl,bc
    ENDR
    ret

; Send only 30 bytes on a phase change. A retry can go straight
; from an active bolt to the unmarked field.
PaintStorm:
    ld a,[wStormShown]
    ld b,a
    ld a,[wStormPhase]
    cp b
    ret z
    ld [wStormShown],a
    ld de,wStormArt
    and a
    jr nz,.paint
    ld de,wStormBackup
.paint:
    ld a,[wStormX]
    rrca
    rrca
    rrca
    and 31
    add $20
    ld l,a
    ld h,$98
    ld bc,32
    push hl
    call .write
    pop hl
    ld a,1
    ldh [rVBK],a
    call .write
    xor a
    ldh [rVBK],a
    ret
.write:
    REPT 15
        ld a,[de]
        inc e
        ld [hl],a
        add hl,bc
    ENDR
    ret
    ASSERT HIGH(wStormBackup) == HIGH(wStormBackup+29)
