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
.triangle: db $01,$23,$45,$67,$89,$ab,$cd,$ef,$fe,$dc,$ba,$98,$76,$54,$32,$10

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
    ld hl,bassBeat
    dec [hl]
    ret nz
    ld a,[wave]
    ld b,a
    ld a,15
    sub b
    ld [hl],a
    ld hl,bass
    ld a,[hl]
    inc [hl]
    and 15
    add a
    ld e,a
    ld d,0
    ld hl,.rhythm
    add hl,de
    ld a,[hl+]
    ld b,a
    ld a,[hl]
    and a
    ret z
    ld a,227
    ldh [$ff1b],a
    ld a,$60
    ldh [$ff1c],a
    ld a,b
    ldh [$ff1d],a
    ld a,[hl]
    or $c0
    ldh [$ff1e],a
    ret
.rhythm:
    dw 1452,0,1750,1547, 1452,0,1649,0, 1379,0,1714,1547, 1338,1649,0,1416

startBeat:
    xor a
    ld [bass],a
    ld [tuneWait],a
    inc a
    ld [bassBeat],a
    ld de,1745
    jp chime

victorySound:
    ld hl,.notes
    jr melody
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
warningSound:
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
pickupSound:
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
    ld a,$71
    ldh [rNR22],a
    ld a,e
    ldh [rNR23],a
    ld a,d
    or $80
    ldh [rNR24],a
    ret
shootSound:
    ld a,$1e
    ldh [rNR10],a
    ld a,$40
    ldh [rNR11],a
    ld a,$41
    ldh [rNR12],a
    ld a,$13
    ldh [rNR13],a
    ld a,$87
    ldh [rNR14],a
    ret
dashSound:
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
    call sfx_item
    ld a,$b1
    ld b,$46
    jr noise
killSound:
    ld a,$61
    ld b,$45
    jr noise
hitSound:
    ld a,$31
    ld b,$23
noise:
    ldh [rNR42],a
    ld a,54
    ldh [rNR41],a
    ld a,b
    ldh [rNR43],a
    ld a,$c0
    ldh [rNR44],a
    ret
