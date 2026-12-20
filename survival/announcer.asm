; The intermission uses the two existing status strips. No playfield
; tile, crystal or moving silhouette gets covered by an announcement.
marquee:
    ld a,[restTicks]
    cp 120
    jr z,.won
    cp 78
    jr z,.wave
    cp 108
    jr nz,.copy
    ld a,[objective]
    cp DUEL
    jr z,.wave
    jr .copy
.won:
    ld a,1
    jr .color
.wave:
    ld a,2
.color:
    ld [barTint],a
.copy:
    ld hl,writeMarquee
    call courtArt
    ld a,[restTicks]
    cp 79
    ret c
    ld a,[objective]
    cp DUEL
    ret z
    HUD_SCORE score,floorMap+17*32+13,'0',0
    ret

; A single ink update on a quiet transition. Ordinary play restores
; the original two rows as part of the clean arena upload.
tintBars:
    ld b,a
    ld a,1
    ldh [rVBK],a
    ld hl,$9804
    ld a,GOLD
    REPT 16
        ld [hl+],a
    ENDR
    ; The red dagger belongs to the Hunter Killer introduction only.
    ld a,b
    cp 2
    jr nz,.lower
    ld a,[wave]
    cp FINAL
    jr nz,.lower
    ld a,[bout]
    cp 3
    jr nz,.lower
    ld a,ROSE
    ld [$9804],a
.lower:
    ld hl,$9a20
    dec b
    jr z,.result
    ld a,SPLIT
    REPT 9
        ld [hl+],a
    ENDR
    ld a,MINT
    REPT 11
        ld [hl+],a
    ENDR
    ld a,[objective]
    cp HUNT
    jr nz,.done
    ld a,GOLD
    ld [$9a2f],a
    jr .done
.result:
    ; +1 heart, score label and value use their ordinary HUD inks.
    ld a,MINT
    REPT 4
        ld [hl+],a
    ENDR
    ld a,ROSE
    ld [hl+],a
    ld a,SPLIT
    REPT 15
        ld [hl+],a
    ENDR
.done:
    xor a
    ldh [rVBK],a
    ld [barTint],a
    ret

chooseFavor:
    ld a,[input_pressed]
    bit 4,a
    jr nz,.confirm
    and 12
    ret z
    ld hl,cursor
    bit 3,a
    jr z,.up
    inc [hl]
    ld a,[hl]
    cp 3
    jr c,.change
    xor a
    ld [hl],a
    jr .change
.up:
    ld a,[hl]
    and a
    jr nz,.step
    ld [hl],3
.step:
    dec [hl]
.change:
    call click
    jr favorCard
.confirm:
    ld a,[cursor]
    inc a
    ld [favor],a
    ld a,PLAY
    ld [mode],a
    ld a,3
    ld [swapScene],a
    call wakeBass
    jp starSound

favorCard:
    ld hl,makeFavor
    call courtArt
    ld a,1
    ld [swapScene],a
    ret

PUSHS
SECTION "Court marquee", ROMX, BANK[SURVIVAL_ART]
writeMarquee:
    ld de,floorMap+4
    ld b,16
    xor a
    call fillBar
    ld de,floorMap+17*32
    ld b,20
    xor a
    call fillBar
    ld a,[objective]
    cp DUEL
    jr z,.name
    ld a,[restTicks]
    cp 79
    jr c,.name
    ld de,floorMap+5
    ld hl,.won
    ld b,15
    call textBar
    ld de,floorMap+17*32+1
    ld a,[healed]
    and a
    ld hl,.points
    jr z,.lower
    ld hl,.heal
.lower:
    ld b,18
    jp textBar
.name:
    ld de,floorMap+5
    ld hl,waveTitle
    ld b,15
    call textBar
    ld a,[wave]
    cp FINAL
    jr nz,.goal
    ld a,[bout]
    cp 3
    jr nz,.goal
    ld a,BLADE_TILE
    ld [floorMap+4],a
.goal:
    ld a,[objective]
    cp DUEL
    jr z,.boss
    ld de,floorMap+17*32
    ld hl,.wave
    ld b,9
    call textBar
    ld a,[bout]
    add '0'
    ld [floorMap+17*32+5],a
    ld a,[boutCount]
    add '0'
    ld [floorMap+17*32+7],a
    ld a,[objective]
    ld hl,.survive
    and a
    jr z,.show
    dec a
    ld hl,.defeat
    jr z,.show
    ld hl,.hunt
.show:
    ld b,11
    call textBar
    ld a,[targetCount]
    ld b,'0'-1
.tens:
    inc b
    sub 10
    jr nc,.tens
    add 10+'0'
    ld [floorMap+17*32+18],a
    ld a,b
    cp '0'
    ret z
    ld [floorMap+17*32+17],a
    ret
.boss:
    ld de,floorMap+17*32
    ld hl,.dozer
    ld a,[wave]
    cp DOZER
    jr z,.hp
    ld hl,.keeper
    cp KEEPER
    jr z,.hp
    ld hl,.champion
    cp CHAMPIONSHIP
    jr z,.hp
    ld hl,.hunter
.hp:
    ld b,20
    jp textBar
.won:      db "WAVE CLEAR +500"
.points:   db "      SCORE       "
.heal:     db "+1 ",26,"  SCORE       "
.wave:     db "WAVE 1/1 "
.survive:  db "SURVIVE  0S"
.defeat:   db "DEFEAT   0 "
.hunt:     db "HUNT  ",61,"  0 "
.dozer:    db "    BOSS   32 HP    "
.keeper:   db "    BOSS   64 HP    "
.champion: db "    BOSS   88 HP    "
.hunter:   db "    BOSS  ",STRFMT("%d",HUNTER_HP)," HP    "
    ASSERT @ - .dozer == 80

fillBar:
    ld [de],a
    inc de
    dec b
    jr nz,fillBar
    ret
textBar:
    ld a,[hl+]
    ld [de],a
    inc de
    dec b
    jr nz,textBar
    ret

; Place short runs directly on the unsigned instruction page. The
; colors of this card use the same fixed ramps as the two HUD strips.
MACRO FAVOR_LINE
    ASSERT \1+STRLEN(\4)<=20
    dw cardMap+\2*32+\1
    db \3,\4,0
ENDM
makeFavor:
    ld de,cardMap
    ld hl,cardColors
    ld c,18
.row:
    ld b,32
.loop:
    xor a
    ld [de],a
    inc de
    ld a,SPLIT
    ld [hl+],a
    dec b
    jr nz,.loop
    dec c
    jr nz,.row
    ld hl,.layout
    call .print
    ld a,[cursor]
    ld de,cardMap+5*32+1
    ld hl,.dash
    and a
    jr z,.mark
    ld de,cardMap+7*32+1
    ld hl,.magnet
    dec a
    jr z,.mark
    ld de,cardMap+9*32+1
    ld hl,.surge
.mark:
    ld a,62
    ld [de],a
    ld a,d
    add HIGH(cardColors)-HIGH(cardMap)
    ld d,a
    ld a,GOLD
    ld b,18
    call fillBar
.print:
    ld a,[hl+]
    ld e,a
    ld a,[hl+]
    ld d,a
    and a
    ret z
    ld a,[hl+]
    ld b,a
.char:
    ld a,[hl+]
    and a
    jr z,.print
    ld [de],a
    ld a,d
    add HIGH(cardColors)-HIGH(cardMap)
    ld d,a
    ld a,b
    ld [de],a
    ld a,d
    sub HIGH(cardColors)-HIGH(cardMap)
    ld d,a
    inc de
    jr .char
.layout:
    FAVOR_LINE 0,0,SPLIT,"____________________"
    FAVOR_LINE 1,1,GOLD,"=  ROYAL FAVOR   ="
    FAVOR_LINE 3,3,MINT,"THIS STAGE ONLY"
    FAVOR_LINE 3,5,SPLIT,"QUICK DASH"
    FAVOR_LINE 18,5,MINT,"("
    FAVOR_LINE 3,7,SPLIT,"CRYSTAL MAGNET"
    FAVOR_LINE 18,7,MINT,"o"
    FAVOR_LINE 3,9,SPLIT,"LONG SURGE"
    FAVOR_LINE 18,9,GOLD,"j"
    FAVOR_LINE 0,11,SPLIT,"____________________"
    FAVOR_LINE 3,16,GOLD,";"
    FAVOR_LINE 5,16,SPLIT,"MOVE"
    FAVOR_LINE 11,16,GOLD,"`"
    FAVOR_LINE 13,16,SPLIT,"PICK"
    FAVOR_LINE 0,17,SPLIT,"____________________"
    dw 0
.dash:
    FAVOR_LINE 2,12,MINT,"DASH RECHARGES IN"
    FAVOR_LINE 2,13,MINT,"3/4 OF THE TIME"
    dw 0
.magnet:
    FAVOR_LINE 3,12,MINT,"WIDER PICKUP"
    FAVOR_LINE 6,13,MINT,"RANGE"
    dw 0
.surge:
    FAVOR_LINE 3,12,MINT,"SURGE DURATION"
    FAVOR_LINE 5,13,MINT,"+1 SECOND"
    dw 0
PURGE FAVOR_LINE
POPS

; The Keeper's sentries face into the arena from their entrance.
; A flank doubles the hit. As for the boss, use Donut's side at impact.
guardDamage:
    ld a,l
    and a
    ret nz
    ld a,[objective]
    cp HUNT
    ret nz
    ld a,[wave]
    cp KEEPER
    ret nz
    call guardRear
    ret z
    sla b
    ret
guardRear:
    ld a,[enemies+1]
    ld c,a
    ld a,[px]
    cp c
    ret z
    ld a,0
    adc 0
    ld c,a
    ld a,[eliteSide]
    xor c
    xor 1
    ret
