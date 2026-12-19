; The dedication runs once. Its pickup resolves into the title loop.
SECTION "Opening", ROM0
Opening:
    ld a,CROSSING_BANK
    ldh [hArcadeChoice],a
    call input_update
    OPEN_PAGE Dedication
    call ShowPage
    ld hl,GiftMusic
    call MusicStart
    ld c,138
.gift:
    call PageKey
    and $90
    jr nz,.show
    call TitleBeat
    dec c
    jr nz,.gift
.show:
    OPEN_PAGE Title
    call ShowPage
    jr TitleLoop

; Returning to the title starts the tune at the first bar.
MenuTitle:
    call BackSound
    OPEN_PAGE Title
    call ShowPage
TitleLoop:
    ld hl,TitleMusic
    call MusicStart
    xor a
    ldh [hPageClock],a
.loop:
    call PageKey
    and $d0
    jr nz,.choose
    call TitleBeat
    ld hl,hPageClock
    inc [hl]
    ld hl,CrownLight
    ld de,$8000+Tiara*16
    call AccentTick
    jr .loop
.choose:
    and $40
    ldh [sTarget],a
    call MenuSound
    call ConfirmSound
    ldh a,[sTarget]
    and a
    jp nz,Awards
    jp Picker

; HL = six poses of the tiara or heart, DE = the two live patterns.
AccentTick:
    ldh a,[hPageClock]
    and 127
    cp 25
    ret nc
    and 3
    ret nz
    ldh a,[hPageClock]
    and 28
    cp 24
    jr nz,.pose
    xor a
.pose:
    add a
    add a
    add a
    ld c,a
    ld b,0
    add hl,bc
    ld b,1
    jp VideoCopy

MenuSound:
    xor a
    ldh [$ff26],a
    ld a,$80
    ldh [$ff26],a
    ld a,$66
    ldh [$ff24],a
    ld a,$ff
    ldh [$ff25],a
    ret

INCLUDE "arcade/title_music.asm"
