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
    ret

; Keep the fundamental for headphones and give the small speaker
; a stronger second harmonic. Change timbre only with the DAC off.
strings:
    db $8b,$de,$ff,$dc,$aa,$98,$99,$aa,$86,$54,$65,$43,$21,$11,$23,$56
    db $8a,$ce,$ed,$bb,$ac,$cc,$a8,$78,$87,$56,$65,$42,$32,$11,$24,$56
    db $8b,$df,$ed,$cd,$dd,$bb,$99,$88,$87,$77,$65,$33,$22,$11,$23,$56

silence:
    xor a
    ld [tuneWait],a
    ld [pendingSurge],a
    ld [chainNote],a
    ld [bellHold],a
    ld [noiseHold],a
    ldh [rNR12],a
    ldh [rNR22],a
    ldh [rNR42],a
    ldh [$ff1a],a
    ret

audio:
    ld a,[mode]
    cp PLAY
    call z,accents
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
    ld a,[boss]
    and a
    jr z,.entry
    ; The four duels enter on a downbeat. On a pause preserve the
    ; phrase position, exactly as for an ordinary wave.
    ld a,[duelMusic]
    and a
    jr nz,.duel
    ld [bass],a
    inc a
    ld [duelMusic],a
.duel:
    ld a,12
    ld [bassBeat],a
    ld hl,.finale
    add hl,de
    ld e,[hl]
.entry:
    ld a,e
    cp CHAMPIONSHIP
    jr nz,.phrase
    ld a,[bout]
    cp 5
    jr nz,.phrase
    ld e,13 ; Last Call
.phrase:
    ld hl,bass
    ld a,[hl]
    inc [hl]
    and 63
    ld c,a
    ld b,0
    ld h,d
    ld l,e
    REPT 6
        add hl,hl
    ENDR
    add hl,bc
    ld de,SetList
    add hl,de
    ld a,[hl]
    ld b,a
    and 15
    jr z,.reply
    add a
    ld e,a
    ld d,0
    ld hl,BassPitch
    add hl,de
    ld a,c
    and 3
    ld a,207
    jr z,.accent
    ld a,225
.accent:
    ldh [$ff1b],a
    ld a,$40
    ldh [$ff1c],a
    ld a,[hl+]
    ldh [$ff1d],a
    ld a,[hl]
    or $c0
    ldh [$ff1e],a
.reply:
    ld a,[bellHold]
    and a
    ret nz
    ld a,[alertWait]
    and a
    ret nz
    ld a,[tuneWait]
    and a
    ret nz
    ld a,b
    swap a
    and 15
    ret z
    add a
    ld e,a
    ld d,0
    ld hl,LeadPitch
    add hl,de
    ld a,$40
    ldh [rNR21],a
    ld a,$33
    ldh [rNR22],a
    ld a,[hl+]
    ldh [rNR23],a
    ld a,[hl]
    or $80
    ldh [rNR24],a
    ret
.tempo:  db 15,14,13, 15,14,13, 14,13,12
.finale: db 0,0,9, 0,0,10, 0,11,12
POPS

startBeat:
    call silence
    ld [bass],a
    ld [duelMusic],a
    ld a,[wave]
    ld hl,strings
    ld de,16
.voice:
    cp 3
    jr c,.write
    sub 3
    add hl,de
    jr .voice
.write:
    ld c,$30
    REPT 16
        ld a,[hl+]
        ldh [c],a
        inc c
    ENDR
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
    ld a,[wave]
    cp FINAL
    ld hl,.notes
    jp nz,melody
    ld hl,.encore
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
    dw 1923
    db 0
; Answer the first four notes with a syncopated descent, then turn
; back to the tonic. Only the scorecard uses this voice.
.encore:
    db 6
    dw 1798 ; C5
    db 6
    dw 1849 ; E5
    db 6
    dw 1881 ; G5
    db 10
    dw 1923 ; C6
    db 4
    dw 1899 ; A5
    db 8
    dw 1860 ; F5
    db 6
    dw 1825 ; D5
    db 6
    dw 1881 ; G5
    db 4
    dw 1915 ; B5
    db 15
    dw 1923 ; C6
    db 0
defeatSound:
    ld hl,.notes
    jp melody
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
    jr z,.answer
    ; A warning wins a collision. Resolve the sixth crystal after it.
    ld a,1
    ld [pendingSurge],a
    ret
.answer:
    xor a
    ld [pendingSurge],a
    ld hl,.notes
    jr melody
.notes:
    db 3
    dw 1714
    db 3
    dw 1798
    db 4
    dw 1849
    db 6
    dw 1881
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
    db 5
    dw 1881
    db 5
    dw 1923
    db 0
; Save the repeated alarm for the lock itself. The lower call at the
; bell leaves a little quiet before the first brace.
entranceSound:
    ld a,31
    ld [alertWait],a
    ld hl,.notes
    jp melody
.notes:
    db 6
    dw 1547
    db 5
    dw 1379
    db 8
    dw 1547
    db 11
    dw 1046
    db 0
warningSound:
    ld a,26
    ld [alertWait],a
    ld a,[rushIndex]
    and a
    ld hl,.second
    jr nz,.follow
    ld hl,.notes
    jr melody
.follow:
    dec a
    jr z,melody
    ld hl,.third
    jr melody
.notes:
    db 9
    dw 1547
    db 9
    dw 1547
    db 7
    dw 1673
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
.third:
    db 4
    dw 1745
    db 4
    dw 1798
    db 4
    dw 1849
    db 4
    dw 1798
    db 7
    dw 1871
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
    ld de,1650
    jr chime
pickupSound:
    ld a,[bellHold]
    and a
    ret nz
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
.pickup: dw 1547,1650,1714,1750,1798,1849
chime:
    ld a,6
    ld [bellHold],a
    ld a,$80
    ldh [rNR21],a
    ld a,[alertWait]
    and a
    ld a,$61
    jr z,.set
    ld a,$82
.set:
    ldh [rNR22],a
    ld a,e
    ldh [rNR23],a
    ld a,d
    or $80
    ldh [rNR24],a
    ret

; The strongest multi-kill in a short cluster gets the reply. Never
; steal the lock, crash, Surge or pickup voice to play a bonus note.
accents:
    COOL bellHold
    COOL noiseHold
    ld a,[chainTime]
    cp 36
    jr nz,.alarm
    ld a,[chainSize]
    ld [chainNote],a
.alarm:
    ld a,[alertWait]
    and a
    ret nz
    ld a,[pendingSurge]
    and a
    jp nz,surgeSound
    ld a,[bellHold]
    and a
    ret nz
    ld a,[tuneWait]
    and a
    ret nz
    ld a,[chainNote]
    and a
    ret z
    ld b,a
    xor a
    ld [chainNote],a
    ld a,[chainTime]
    cp 24
    ret c
    ld a,b
    cp 8
    jr c,.prize
    ld a,8
.prize:
    sub 2
    add a
    ld e,a
    ld d,0
    ld hl,.chord
    add hl,de
    ld e,[hl]
    inc hl
    ld d,[hl]
    jp chime
.chord:
    dw 1714,1750,1798,1849,1881,1899,1923

; A quiet pluck on automatic fire. Above seven shots per second group
; the report in pairs instead of retriggering over movement or Nova.
shootSound:
    ld a,[leadWait]
    and a
    ret nz
    ld a,[alertWait]
    and a
    ret nz
    ld a,8
    ld [leadWait],a
    ld a,$1e
    ldh [rNR10],a
    ld a,$40
    ldh [rNR11],a
    ld a,$21
    ldh [rNR12],a
    ld a,$b2
    ldh [rNR13],a
    ld a,$86
    ldh [rNR14],a
    ret

dashSound:
    ; Nova and a dash can start together. Keep the longer spell.
    ld a,[blastStep]
    cp 1
    ret z
    ld a,8
    ld [leadWait],a
    ld a,$25
    ldh [rNR10],a
    ld a,$40
    ldh [rNR11],a
    ld a,$61
    ldh [rNR12],a
    ld a,$d0
    ldh [rNR13],a
    ld a,$85
    ldh [rNR14],a
    ret

; Enemy rushes fall in pitch, in contrast with Donut's rising dash.
rushSound:
    ld a,10
    ld [leadWait],a
    ld a,$2c
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$72
    ldh [rNR12],a
    ld a,$ef
    ldh [rNR13],a
    ld a,$86
    ldh [rNR14],a
    ret

blastSound:
    ld a,[blastPower]
    cp 5
    jr z,.nova
    ld a,4
    ld [noiseHold],a
    ld a,$72
    ld b,$44
    jr noise
.nova:
    ld a,12
    ld [leadWait],a
    ld a,$26
    ldh [rNR10],a
    ld a,$80
    ldh [rNR11],a
    ld a,$82
    ldh [rNR12],a
    ld a,$20
    ldh [rNR13],a
    ld a,$86
    ldh [rNR14],a
    ld a,5
    ld [noiseHold],a
    ld a,$91
    ld b,$46
    jr noise

killSound:
    ld a,[noiseHold]
    and a
    ret nz
    ld a,$41
    ld b,$43
    jr noise
hitSound:
    ld a,[noiseHold]
    and a
    ret nz
    ld a,$21
    ld b,$33
    jr noise
clangSound:
    ld a,[noiseHold]
    and a
    ret nz
    ld a,10
    ld [noiseHold],a
    ld a,$51
    ld b,$29
    jr noise
hurtSound:
    ld a,9
    ld [noiseHold],a
    call rushSound
    ld a,$a2
    ld b,$54
    jr heavy
crashSound:
    ld a,6
    ld [noiseHold],a
    ld a,$82
    ld b,$52
heavy:
    ldh [rNR42],a
    ld a,31
    jr length
noise:
    ldh [rNR42],a
    ld a,54
length:
    ldh [rNR41],a
    ld a,b
    ldh [rNR43],a
    ld a,$c0
    ldh [rNR44],a
    ret

; Audible throughout the existing 28-tick defeat animation. The cue
; gives way to the separate clear fanfare as soon as the card appears.
shatterSound:
    call crashSound
    call rushSound
    ld hl,.pieces
    jp melody
.pieces:
    db 4
    dw 1379
    db 5
    dw 1547
    db 5
    dw 1714
    db 5
    dw 1798
    db 7
    dw 1881
    db 0
