; Nine Lives at the Midway. The two short bells over Jessie's name become
; the pickup to a 16-bar, swung arcade tune. All four channels
; play in the center so the line survives a single handheld speaker.
SECTION "Title music state", HRAM
hMusicStep: ds 2
hMusicWait: ds 1
hMusicSwing: ds 1

SECTION "Title music", ROM0
MusicStart:
    call MenuSound
    call MusicCue
    ; The DAC is off after MenuSound. Install a rounded plucked bass.
    ld hl,.wave
    ld c,$30
.copy:
    ld a,[hl+]
    ldh [c],a
    inc c
    bit 6,c
    jr z,.copy
    ret
.wave:
    db $89,$ac,$df,$ff,$ed,$cc,$ba,$98
    db $76,$53,$20,$00,$12,$33,$45,$67

; Change score without cutting a note at the page turn.
MusicCue:
    ld a,l
    ldh [hMusicStep],a
    ld a,h
    ldh [hMusicStep+1],a
    xor a
    ldh [hMusicWait],a
    ldh [hMusicSwing],a
    ret

; Once per PageKey. Preserve C for the dedication timer. No waits or
; bank changes and no contact with the launcher's input/repeat state.
; RING lengthens the decay of an individual bell for a final chord.
DEF RING EQU $80
TitleBeat:
    ldh a,[hMusicWait]
    and a
    jr z,.play
    dec a
    ldh [hMusicWait],a
    ret
.play:
    ldh a,[hMusicSwing]
    xor 4
    ldh [hMusicSwing],a
    add 11
    ldh [hMusicWait],a
    ldh a,[hMusicStep]
    ld l,a
    ldh a,[hMusicStep+1]
    ld h,a
    ld a,[hl]
    cp $fe ; one-shot coda, let the last envelopes decay
    ret z
    cp $ff
    jr nz,.lead
    ld hl,TitleMusic
.lead:
    ld a,[hl+]
    and a
    jr z,.answer
    ld b,a
    call .pitch
    ld a,$40
    ldh [$ff11],a
    ld a,$73
    bit 7,b
    jr z,.first
    ld a,$77
.first:
    ldh [$ff12],a
    ld a,e
    ldh [$ff13],a
    ld a,d
    ldh [$ff14],a
.answer:
    ld a,[hl+]
    and a
    jr z,.bass
    ld b,a
    call .pitch
    ld a,$80
    ldh [$ff16],a
    ld a,$42
    bit 7,b
    jr z,.second
    ld a,$46
.second:
    ldh [$ff17],a
    ld a,e
    ldh [$ff18],a
    ld a,d
    ldh [$ff19],a
.bass:
    ld a,[hl+]
    and a
    jr z,.snare
    ; A wave pitch uses half the period of a pulse at the same pitch.
    ; Use the pulse entry one octave higher, with length enabled.
    add 12
    call .pitch
    ld a,$80
    ldh [$ff1a],a
    ld a,154
    ldh [$ff1b],a
    ld a,$60
    ldh [$ff1c],a
    ld a,e
    ldh [$ff1d],a
    ld a,d
    or $40
    ldh [$ff1e],a
.snare:
    ld a,[hl+]
    and a
    jr z,.next
    ldh [$ff22],a
    cp $30
    ld a,$11
    jr c,.tap
    ld a,$31
.tap:
    ldh [$ff21],a
    ld a,$80
    ldh [$ff23],a
.next:
    ld a,l
    ldh [hMusicStep],a
    ld a,h
    ldh [hMusicStep+1],a
    ret
.pitch:
    push hl
    add a ; two bytes per pitch, dropping RING
    ld e,a
    ld d,0
    ld hl,.notes-2
    add hl,de
    ld a,[hl+]
    ld e,a
    ld d,[hl]
    pop hl
    ret
.notes:
    ; A2 through E6. Score values are semitone indices starting at 1.
    ; $8800 - round(131072 / Hz). Rows start on successive As.
    dw $8358,$839b,$83da,$8416,$844e,$8483,$84b5,$84e5,$8511,$853b,$8563,$8589
    dw $85ac,$85ce,$85ed,$860b,$8627,$8642,$865b,$8672,$8689,$869e,$86b2,$86c4
    dw $86d6,$86e7,$86f7,$8706,$8714,$8721,$872d,$8739,$8744,$874f,$8759,$8762
    dw $876b,$8773,$877b,$8783,$878a,$8790,$8797,$879d

; Zero lets the last envelope decay. Each two steps take 28 frames.
; Melody, harmony, bass and brush. Bass names include the lower octave.
    DEF hat EQU $19
    DEF rim EQU $37
    DEF kick EQU $54
    DEF A2 EQU 1
    DEF B2 EQU 3
    DEF Cs3 EQU 5
    DEF D3 EQU 6
    DEF E3 EQU 8
    DEF Fs3 EQU 10
    DEF Gs3 EQU 12
    DEF A3 EQU 13
    DEF B3 EQU 15
    DEF Cs4 EQU 17
    DEF D4 EQU 18
    DEF E4 EQU 20
    DEF Fs4 EQU 22
    DEF Gs4 EQU 24
    DEF A4 EQU 25
    DEF B4 EQU 27
    DEF Cs5 EQU 29
    DEF D5 EQU 30
    DEF E5 EQU 32
    DEF Fs5 EQU 34
    DEF Gs5 EQU 36
    DEF A5 EQU 37
    DEF B5 EQU 39
    DEF Cs6 EQU 41
    DEF D6 EQU 42
    DEF E6 EQU 44

GiftMusic:
    db E5, A3, 0, 0,   A5, E4, 0, 0
    db Cs6,A4, 0, 0,    0,  0, 0, 0
    db 0,   0, 0, 0,   B5,Gs4, 0, 0
    db A5, E4, 0, 0,    0,Cs4, 0, 0
    db 0,   0, 0, 0,    0,  0, 0, 0
    db $ff

; Write each bar as three eight-note parts. Leave the bell exposed
; every fourth bar by dropping the backbeat.
MACRO MIDWAY_BAR
    FOR i, 8
        REDEF j = i+1
        REDEF k = i+9
        REDEF m = i+17
        db \<j>,\<k>,\<m>
        IF i == 0
            db kick
        ELIF i == 2 || i == 6
            db \<25>
        ELIF i == 3 || i == 7
            db hat
        ELSE
            db 0
        ENDC
    ENDR
ENDM
TitleMusic:
    ; A • F#m • Bm • E7
    MIDWAY_BAR E5,0,A5,Cs6,0,B5,A5,E5,   0,Cs5,0,E5,0,Cs5,0,A4,    A2,0,0,E3,A3,0,E3,0, rim
    MIDWAY_BAR Fs5,0,0,A5,Gs5,Fs5,E5,0,   0,Cs5,A4,0,0,A4,0,Cs5,    Fs3,0,Cs3,0,Fs3,0,E3,0, rim
    MIDWAY_BAR D5,Fs5,B5,0,0,A5,Fs5,D5,   B3,0,D5,0,Fs4,0,D5,0,     B2,0,0,Fs3,B3,0,Fs3,0, rim
    MIDWAY_BAR E5,0,Gs5,0,B5,0,0,Gs5,     0,B4,0,D5,0,Gs4,B4,0,     E3,0,B2,0,E3,0,0,0, 0
    ; A • C#m • D E • A
    MIDWAY_BAR A5,0,E5,A5,0,Cs6,B5,A5,    0,E5,0,Cs5,0,A4,0,Cs5,    A2,0,E3,0,A3,0,E3,0, rim
    MIDWAY_BAR Gs5,0,0,E5,Gs5,B5,0,Gs5,   0,B4,Cs5,0,E5,0,B4,0,     Cs3,0,0,Gs3,Cs3,0,Gs3,0, rim
    MIDWAY_BAR Fs5,A5,0,Fs5,E5,D5,B4,0,   D5,0,A4,0,Gs4,0,E4,Gs4,   D3,0,A2,0,E3,0,B2,0, rim
    MIDWAY_BAR Cs5,0,A4,0,0,0,Cs5,E5,     0,E4,0,Cs4,E4,A4,0,0,     A2,0,0,E3,A3,0,0,0, 0
    ; Give the answer to the lower register.
    MIDWAY_BAR Fs5,0,0,0,A5,0,Fs5,E5,     0,D4,Fs4,A4,0,D5,0,A4,    D3,0,A2,0,D3,0,A2,0, rim
    MIDWAY_BAR Cs5,0,0,0,E5,0,Cs5,0,      0,Cs4,E4,A4,0,B4,0,E4,    Cs3,0,0,E3,A2,0,E3,0, rim
    MIDWAY_BAR D5,0,B4,D5,Fs5,0,A5,0,     0,Fs4,0,B3,0,D5,0,Fs4,    B2,0,Fs3,0,B2,0,D3,0, rim
    MIDWAY_BAR Gs5,0,B5,A5,0,Gs5,E5,0,    0,E4,0,D5,0,B4,0,Gs4,     E3,0,B2,0,E3,0,B2,0, 0
    ; Return with a high turn and a three-note pickup.
    MIDWAY_BAR A5,Cs6,E6,0,0,Cs6,A5,E5,   0,A4,0,Cs5,E5,0,0,Cs5,    A2,0,0,E3,A3,0,E3,0, rim
    MIDWAY_BAR D6,0,Cs6,A5,0,Fs5,A5,0,    Fs4,0,A4,0,Cs5,0,Fs4,A4,  Fs3,0,Cs3,0,Fs3,0,A2,0, rim
    MIDWAY_BAR B5,0,Fs5,D5,E5,0,Gs5,B5,   0,D5,0,B4,0,Gs4,0,D5,     B2,0,Fs3,0,E3,0,B2,0, rim
    MIDWAY_BAR A5,0,0,E5,Cs5,0,B4,Cs5,    0,E5,Cs5,0,A4,0,Gs4,0,    A2,0,E3,0,A3,0,E3,0, 0
    ASSERT @ - TitleMusic == 16*8*4
    db $ff
