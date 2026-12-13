; Short arcade voices. Pulse 1 handles casts, pulse 2 handles pickup pitches,
; warnings and victory arpeggios. Wave supplies the soft rhythmic bass pulse.
initAudio:
    xor a
    ldh [$ff26],a
    ld a,$80
    ldh [$ff26],a
    ld a,$66
    ldh [$ff24],a
    ld a,$ff
    ldh [$ff25],a
    xor a
    ldh [$ff1a],a
    ld hl,.triangle
    ld c,$30
    REPT 16
        ld a,[hl+]
        ldh [c],a
        inc c
    ENDR
    ld a,$80
    ldh [$ff1a],a
    ret
.triangle: db $8a,$cd,$ef,$fe,$dc,$cb,$ba,$a9,$86,$43,$21,$01,$23,$34,$45,$67

silence:
    xor a
    ld [tuneWait],a
    ldh [rNR12],a
    ldh [rNR22],a
    ldh [rNR42],a
    ldh [$ff1a],a
    ret

audio:
    ld a,[tuneWait]
    and a
    jr z,.beat
    dec a
    ld [tuneWait],a
    jr nz,.beat
    ld a,[tune]
    ld l,a
    ld a,[tune+1]
    ld h,a
    ld a,[hl+]
    and a
    jr z,.beat
    ld [tuneWait],a
    ld a,[hl+]
    ld e,a
    ld a,[hl+]
    ld d,a
    ld a,l
    ld [tune],a
    ld a,h
    ld [tune+1],a
    call chime
.beat:
    ld a,[mode]
    cp PLAY
    ret nz
    ld hl,playBeat
    jp courtArt

PUSHS
SECTION "Court beat", ROMX, BANK[SURVIVAL_ART]
playBeat:
    ld hl,bassBeat
    dec [hl]
    ret nz
    ld a,[wave]
    ld e,a
    ld d,0
    ld hl,.tempo
    add hl,de
    ld a,[hl]
    ld [bassBeat],a
    ld hl,.phrases
    add hl,de
    ld b,[hl]
    ld a,[boss]
    and a
    jr z,.index
    ld b,3
    ld a,12
    ld [bassBeat],a
.index:
    ld hl,bass
    ld a,[hl]
    inc [hl]
    and 63
    rrc b
    rrc b
    or b
    ld e,a
    ld d,0
    ld hl,SetList
    add hl,de
    ld a,[hl]
    and a
    ret z
    add a
    ld e,a
    ld hl,BassPitch
    add hl,de
    ld a,[hl+]
    ld b,a
    ld a,[hl]
    and a
    ret z
    ld a,217
    ldh [$ff1b],a
    ld a,$40
    ldh [$ff1c],a
    ld a,b
    ldh [$ff1d],a
    ld a,[hl]
    or $c0
    ldh [$ff1e],a
    ret
.tempo:   db 15,14,13, 15,14,13, 14,13,12
.phrases: db 0,0,0, 1,1,1, 2,2,2
POPS

startBeat:
    call silence
    ld a,[wave]
    add a
    add a
    add a
    ld [bass],a
    call wakeBass
    ld de,1745
    jp chime

wakeBass:
    ld a,$80
    ldh [$ff1a],a
    ld a,1
    ld [bassBeat],a
    ret

victorySound:
    ld hl,.notes
    jp melody
.notes:
    db 6
    dw 1798
    db 6
    dw 1849
    db 6
    dw 1881
    db 8
    dw 1923
    db 8
    dw 1881
    db 15
    dw 1943
    db 0
defeatSound:
    ld hl,.notes
    jr melody
.notes:
    db 8
    dw 1649
    db 9
    dw 1547
    db 16
    dw 1379
    db 0
surgeSound:
    ld a,[alertWait]
    and a
    ret nz
    ld hl,.notes
    jr melody
.notes:
    db 3
    dw 1798
    db 3
    dw 1849
    db 3
    dw 1881
    db 6
    dw 1923
    db 0
; A clean, high fifth after the crash. Never confuse the brake with
; the opening, even when the player scoops up crystals on that tick.
starSound:
    ld a,16
    ld [alertWait],a
    ld hl,.notes
    jr melody
.notes:
    db 5
    dw 1798
    db 10
    dw 1881
    db 0
warningSound:
    ld a,26
    ld [alertWait],a
    ld a,[doubleCharge]
    and a
    ld hl,.second
    jr nz,melody
    ld hl,.notes
    jr melody
.notes:
    db 9
    dw 1547
    db 9
    dw 1547
    db 7
    dw 1668
    db 0
.second:
    db 5
    dw 1649
    db 5
    dw 1649
    db 6
    dw 1745
    db 8
    dw 1798
    db 0
melody:
    ld a,l
    ld [tune],a
    ld a,h
    ld [tune+1],a
    ld a,1
    ld [tuneWait],a
    ret
click:
    ld de,1858
    jr chime
dockBell:
    xor a
    ld [tuneWait],a
    ld a,8
    ld [alertWait],a
    ld de,1649
    jr chime
pickupSound:
    ld a,[alertWait]
    and a
    ret nz
    ld a,[tuneWait]
    and a
    ret nz
    ld a,[xp]
    add a
    ld e,a
    ld d,0
    ld hl,.pickup
    add hl,de
    ld e,[hl]
    inc hl
    ld d,[hl]
    jr chime
.pickup: dw 1745,1798,1849,1881,1899,1923
chime:
    ld a,$80
    ldh [rNR21],a
    ld a,$61
    ldh [rNR22],a
    ld a,e
    ldh [rNR23],a
    ld a,d
    or $80
    ldh [rNR24],a
    ret
shootSound:
    ld a,[leadWait]
    and a
    ret nz
    ld a,$1e
    ldh [rNR10],a
    ld a,$40
    ldh [rNR11],a
    ld a,$21
    ldh [rNR12],a
    ld a,$13
    ldh [rNR13],a
    ld a,$87
    ldh [rNR14],a
    ret
dashSound:
    ld a,8
    ld [leadWait],a
    ld a,$13
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$81
    ldh [rNR12],a
    ld a,$f0
    ldh [rNR13],a
    ld a,$85
    ldh [rNR14],a
    ret
blastSound:
    ld a,9
    ld [leadWait],a
    ld a,$15
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$91
    ldh [rNR12],a
    ld a,$60
    ldh [rNR13],a
    ld a,$86
    ldh [rNR14],a
    ld a,$b1
    ld b,$46
    jr noise
killSound:
    ld a,$41
    ld b,$45
    jr noise
hitSound:
    ld a,$21
    ld b,$23
    jr noise
hurtSound:
    ld a,$b1
    ld b,$54
noise:
    ldh [rNR42],a
    ld a,54
    ldh [rNR41],a
    ld a,b
    ldh [rNR43],a
    ld a,$c0
    ldh [rNR44],a
    ret
