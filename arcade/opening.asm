; The dedication runs once. Its pickup resolves into the title loop.
SECTION "Opening", ROM0
Opening:
    ld a,1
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
    and $b0
    jr nz,.choose
    call TitleBeat
    ld hl,hPageClock
    inc [hl]
    ld a,[hl]
    and 127
    cp 25
    jr nc,.loop
    and 3
    jr nz,.loop
    ld a,[hl]
    and 28
    cp 24
    jr nz,.pose
    xor a
.pose:
    add a
    add a
    add a
    ld e,a
    ld d,0
    ld hl,CrownLight
    add hl,de
    ld de,$8000+Tiara*16
    ld b,1
    call VideoCopy
    jr .loop
.choose:
    and $20
    ldh [sTarget],a
    call MenuSound
    call ConfirmSound
    ldh a,[sTarget]
    and a
    jp nz,Awards
    jp Picker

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
