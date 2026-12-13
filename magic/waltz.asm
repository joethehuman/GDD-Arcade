; "Paws in Three" · original waltz for the wave channel.
; 12 frames per eighth, three beats per bar. Four bars per room.
; A lingering player hears the other two variations in this area.
; Six 32-sample instruments, one per suite. Keep both sides of the
; zero crossing close so held notes loop cleanly.
Instruments:
    ; Round pluck / hollow wood / glass bell
    db $8a,$cd,$ee,$ed,$dc,$bb,$aa,$98,$87,$65,$54,$43,$22,$11,$12,$35
    db $89,$bd,$ef,$ee,$cb,$a9,$9a,$98,$87,$65,$56,$54,$32,$11,$12,$46
    db $8c,$ee,$cb,$ac,$ee,$da,$77,$89,$86,$67,$85,$21,$13,$55,$32,$15
    ; Reed / muted strings / gilded harpsichord
    db $8b,$cd,$dd,$cd,$dc,$cd,$cb,$a9,$86,$54,$32,$22,$32,$22,$34,$56
    db $89,$bd,$ee,$ed,$ba,$99,$99,$99,$87,$66,$66,$65,$43,$11,$12,$46
    db $8d,$ff,$db,$9a,$cd,$b8,$78,$99,$86,$56,$87,$42,$35,$62,$01,$25
.end:
    ASSERT .end-Instruments == 6*16

Hush:
    xor a
    ld [wPopGap],a
    ld [wVoiceHold],a
    ld [wChimeHold],a
    ld [wGraceTime],a
    ldh [rNR12],a
    ldh [rNR22],a
    ldh [rNR42],a
StopWaltz:
    xor a
    ldh [rNR32],a
    ldh [rNR30],a
    ret

CueWaltz:
    call Hush
    ; Channel three's DAC stays off throughout the instrument change.
    ld hl,Instruments
    ld de,16
    ld a,[wStage]
    ld b,0
.suite:
    cp 3
    jr c,.upload
    sub 3
    add hl,de
    inc b
    jr .suite
.upload:
    ld a,b
    ld [wTimbre],a
    FOR OFFSET, 16
        ld a,[hli]
        ldh [$ff30 + OFFSET],a
    ENDR
    ld a,[wStage]
    add a
    ld c,a
    ld b,0
    ld hl,Phrases
    add hl,bc
    ld a,[hli]
    ld [wMelody],a
    ld a,[hl]
    ld [wMelody+1],a
    ret

Waltz:
    call SecondBeat
    ld hl,wMelodyTime
    ld a,[hl]
    and a
    jr z,.eighth
    dec [hl]
    jr z,.eighth
    ld a,[hl]
    cp 9
    jr nz,.gate
    ; Soften the accented bass and leave rests silent.
    ldh a,[rNR32]
    and $60
    ret z
    ld a,$60
    ldh [rNR32],a
    ret
.gate:
    cp 2
    ret nz
    call PhrasePointer
    ld a,[hl]
    cp mTie
    ret z
    xor a
    ldh [rNR32],a
    ret
.eighth:
    ld [hl],12
    call PhrasePointer
    ld a,[hli]
    cp $ff
    jr nz,.symbol
    ld a,[hli]
    ld h,[hl]
    ld l,a
    ld a,[hli]
.symbol:
    ld b,a
    ld a,l
    ld [wMelody],a
    ld a,h
    ld [wMelody+1],a
    ld a,b
    cp mTie
    ret z
    and a
    jr nz,.pluck
    ldh [rNR32],a
    ret
.pluck:
    ld e,$60
    bit 7,b
    jr z,.pitch
    ld e,$40
    ; Let the downbeat answer on beat two when the ice voice is free.
    and $7f
    ld [wGraceNote],a
    ld a,24
    ld [wGraceTime],a
    ld a,b
.pitch:
    and $7f
    sub mC3
    add a
    ld c,a
    ld b,0
    ld hl,Pitches
    add hl,bc
    ld a,$80
    ldh [rNR30],a
    ld a,e
    ldh [rNR32],a
    ld a,[hli]
    ldh [rNR33],a
    ld a,[hl]
    or $80
    ldh [rNR34],a
    ret
SecondBeat:
    ld hl,wGraceTime
    ld a,[hl]
    and a
    ret z
    dec [hl]
    ret nz
    ld a,[wChimeHold]
    and a
    ret nz
    ld a,[wGraceNote]
    call PulsePitch
    ld b,$23
    jp Chime

PhrasePointer:
    ld a,[wMelody]
    ld l,a
    ld a,[wMelody+1]
    ld h,a
    ret

; 65536 / (2048 - period). Middle C = period 1798.
Pitches:
    dw 1547, 1575, 1602, 1627, 1650, 1673, 1694, 1714, 1732, 1750, 1767, 1783
    dw 1798, 1812, 1825, 1837, 1849, 1860, 1871, 1881, 1890, 1899, 1907, 1915
    dw 1923, 1930, 1936, 1943, 1949, 1954, 1959, 1964, 1969, 1974, 1978, 1982
DEF mRest EQU 0
DEF mTie EQU 1
DEF Accent EQU $80
DEF mC3 EQU 2
DEF mCs3 EQU 3
DEF mD3 EQU 4
DEF mEb3 EQU 5
DEF mE3 EQU 6
DEF mF3 EQU 7
DEF mFs3 EQU 8
DEF mG3 EQU 9
DEF mAb3 EQU 10
DEF mA3 EQU 11
DEF mBb3 EQU 12
DEF mB3 EQU 13
DEF mC4 EQU 14
DEF mCs4 EQU 15
DEF mD4 EQU 16
DEF mEb4 EQU 17
DEF mE4 EQU 18
DEF mF4 EQU 19
DEF mFs4 EQU 20
DEF mG4 EQU 21
DEF mAb4 EQU 22
DEF mA4 EQU 23
DEF mBb4 EQU 24
DEF mB4 EQU 25
DEF mC5 EQU 26
DEF mCs5 EQU 27
DEF mD5 EQU 28
DEF mEb5 EQU 29
DEF mE5 EQU 30
DEF mF5 EQU 31
DEF mFs5 EQU 32
DEF mG5 EQU 33
DEF mAb5 EQU 34
DEF mA5 EQU 35
DEF mBb5 EQU 36
DEF mB5 EQU 37

Phrases:
    dw TuneCourt, TuneFurnace, TuneKeep
    dw TuneFeed, TuneCages, TuneShells
    dw TuneBell, TuneMarket, TuneRoofs
    dw TunePlatform, TuneTransfer, TuneIron
    dw TuneCastle, TuneTower, TuneTown
    dw TuneTrophy, TuneStage, TuneCrown
.end:
    ASSERT Phrases.end-Phrases >= 2*ROOM_COUNT

TuneCourt: ; Moonlit waltz
    db Accent+mC3, mE4, mG4, mTie, mE4, mD4
    db Accent+mG3, mRest, mD4, mE4, mC4, mRest
    db Accent+mF3, mA3, mC4, mE4, mD4, mC4
    db Accent+mG3, mD4, mB3, mRest, mA3, mB3

TuneFurnace: ; A skipping answer
    db Accent+mC3, mG3, mE4, mD4, mG4, mE4
    db Accent+mA3, mRest, mC5, mB4, mA4, mG4
    db Accent+mF3, mC4, mA4, mTie, mG4, mE4
    db Accent+mG3, mB3, mD4, mRest, mG4, mRest

TuneKeep: ; Leap to the cadence
    db Accent+mA3, mE4, mC5, mB4, mA4, mE4
    db Accent+mD3, mA3, mF4, mTie, mA4, mC5
    db Accent+mG3, mD4, mB4, mA4, mG4, mD4
    db Accent+mC3, mG3, mE4, mG4, mC5, mTie
    db $ff
    dw TuneCourt

TuneFeed: ; A step, a pause
    db Accent+mF3, mRest, mA3, mC4, mF4, mRest
    db Accent+mC3, mE4, mG4, mTie, mE4, mD4
    db Accent+mD3, mF4, mA4, mC5, mA4, mRest
    db Accent+mG3, mD4, mB3, mRest, mC4, mE4

TuneCages: ; Opposing arcs
    db Accent+mF3, mA3, mC4, mE4, mF4, mA4
    db Accent+mA3, mC5, mB4, mA4, mG4, mE4
    db Accent+mD3, mA3, mF4, mRest, mD4, mF4
    db Accent+mG3, mRest, mG4, mE4, mD4, mC4

TuneShells: ; The split rhythm
    db Accent+mF3, mC4, mTie, mA4, mTie, mF4
    db Accent+mE3, mD4, mTie, mG4, mTie, mE4
    db Accent+mD3, mF4, mA4, mRest, mF4, mD4
    db Accent+mC3, mE4, mG4, mC5, mA4, mG4
    db $ff
    dw TuneFeed

TuneBell: ; Pendulum
    db Accent+mD3, mA4, mTie, mF4, mTie, mD4
    db Accent+mA3, mE4, mCs4, mE4, mRest, mG4
    db Accent+mD3, mF4, mA4, mC5, mA4, mF4
    db Accent+mA3, mE4, mCs4, mTie, mRest, mE4

TuneMarket: ; High lanterns
    db Accent+mBb3, mD4, mF4, mA4, mF4, mC5
    db Accent+mF3, mC4, mA4, mTie, mG4, mE4
    db Accent+mG3, mD4, mBb4, mA4, mG4, mD4
    db Accent+mA3, mCs4, mE4, mRest, mG4, mE4

TuneRoofs: ; Passing shadows
    db Accent+mD3, mA3, mF4, mE4, mD4, mRest
    db Accent+mG3, mBb3, mD4, mF4, mG4, mBb4
    db Accent+mA3, mCs4, mE4, mG4, mF4, mE4
    db Accent+mD3, mA3, mD4, mA4, mD5, mTie
    db $ff
    dw TuneBell

TunePlatform: ; Steady wheels
    db Accent+mE3, mRest, mB3, mE4, mG4, mB4
    db Accent+mB3, mRest, mD4, mFs4, mA4, mFs4
    db Accent+mA3, mRest, mC4, mE4, mG4, mE4
    db Accent+mB3, mD4, mFs4, mB4, mA4, mFs4

TuneTransfer: ; A staggered echo
    db Accent+mE3, mB3, mG4, mTie, mB4, mRest
    db Accent+mC3, mG3, mE4, mTie, mG4, mRest
    db Accent+mD3, mF4, mA4, mF4, mA4, mC5
    db Accent+mB3, mFs4, mD4, mRest, mFs4, mA4

TuneIron: ; Converging lines
    db Accent+mE3, mG3, mB3, mD4, mE4, mG4
    db Accent+mA3, mC4, mE4, mG4, mA4, mC5
    db Accent+mB3, mFs4, mD4, mFs4, mB4, mA4
    db Accent+mE3, mB3, mE4, mG4, mB4, mE5
    db $ff
    dw TunePlatform

TuneCastle: ; The terraces
    db Accent+mA3, mE4, mC5, mTie, mB4, mA4
    db Accent+mF3, mC4, mA4, mTie, mG4, mE4
    db Accent+mE3, mB3, mG4, mA4, mB4, mG4
    db Accent+mE3, mRest, mE4, mD4, mC4, mB3

TuneTower: ; The long watch
    db Accent+mA3, mC4, mE4, mRest, mA4, mC5
    db Accent+mD3, mA3, mF4, mRest, mA4, mD5
    db Accent+mG3, mD4, mB4, mA4, mG4, mD4
    db Accent+mC3, mE4, mG4, mTie, mC5, mRest

TuneTown: ; Back down the steps
    db Accent+mF3, mC4, mA4, mG4, mF4, mC4
    db Accent+mD3, mF4, mA4, mC5, mA4, mF4
    db Accent+mE3, mB3, mE4, mFs4, mG4, mB4
    db Accent+mA3, mE4, mA4, mTie, mE4, mC4
    db $ff
    dw TuneCastle

TuneTrophy: ; Return of the theme
    db Accent+mC3, mE4, mG4, mC5, mE5, mD5
    db Accent+mG3, mD4, mB4, mTie, mG4, mE4
    db Accent+mF3, mA3, mC4, mE4, mF4, mA4
    db Accent+mG3, mD4, mG4, mRest, mB4, mD5

TuneStage: ; Curtain call
    db Accent+mA3, mE4, mC5, mB4, mA4, mE4
    db Accent+mD3, mA3, mF4, mTie, mA4, mC5
    db Accent+mG3, mD4, mB4, mD5, mB4, mG4
    db Accent+mC3, mE4, mG4, mTie, mA4, mB4

TuneCrown: ; Final flourish
    db Accent+mC3, mG3, mE4, mG4, mC5, mE5
    db Accent+mF3, mC4, mA4, mC5, mF5, mE5
    db Accent+mG3, mB3, mD4, mG4, mB4, mD5
    db Accent+mC3, mE4, mG4, mC5, mTie, mRest
    db $ff
    dw TuneTrophy
