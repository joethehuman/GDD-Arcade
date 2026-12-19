; Both entry points are in the launcher, at normal speed. The first
; comes through the same exit as Select. Replay comes from a read case.
SECTION "Collection ending", ROM0
Ending:
    xor a
    ldh [hChime],a
    OPEN_PAGE Champion
    ld hl,.portrait
    call .show
    ld hl,ChampionMusic
    call MusicStart
.bow:
    call .tick
    bit 6,a
    jr nz,.done
    bit 4,a
    jr nz,.credits
    ld hl,AwardLight
    ld de,$8000+AwardTiara*16
    call AccentTick
    jr .bow
.credits:
    OPEN_PAGE Credits
    ld hl,.sky
    call .show
    ld a,$44
    ldh [$ff24],a
    ld hl,CreditsMusic
    call MusicCue
.last:
    call .tick
    and a
    jr nz,.done
    ld hl,HeartLift
    ld de,$8000+HeartTiles*16
    call AccentTick
    jr .last
.done:
    call MenuSound
    jp Picker
.portrait:
    MOTION Champion
.sky:
    MOTION Credits
.show:
    ld de,MotionSource
    ld b,4
    call CopyLine
    xor a
    ldh [hPageClock],a
    jp ShowPage

; ShowPage clears hRepeat. Here there is no repeating D-pad, so use it
; to require a neutral sample on the new page. Keep music and glints
; running even if the player holds A (or Start on a replay) indefinitely.
.tick:
    call PageKey
    and $50
    ld b,a
    ldh a,[hRepeat]
    and a
    jr nz,.active
    ldh a,[input_held]
    and a
    jr nz,.animate
    inc a
    ldh [hRepeat],a
.active:
    ld a,b
    and a
    ret nz
.animate:
    call TitleBeat
    call SceneTick
    xor a
    ret

; Nine Lives at the Midway, final bow. Take the opening bells up to
; high E, then let the two squares answer in thirds over the wave bass.
; Both scores live with their pages for the entire time they are heard.
SECTION "Final bow", ROMX, BANK[15]
    ASSERT BANK(ChampionColors) == BANK(ChampionMusic)
    ASSERT BANK(CreditsColors) == BANK(CreditsMusic)
ChampionMusic:
    db E5, A3, A2, kick,  A5, Cs5,  0, hat
    db Cs6,E5, A3, rim,    0,   0, E3, 0
    db E6, A5, A2, kick,   0,   0,  0, 0
    db Cs6,A4, A3, rim,   A5, Cs5,  0, hat
    db B5, Fs5,D3, kick,   0,   0, A3, 0
    db A5, D5, D3, rim,  Fs5,  A4,  0, hat
    db E5, B4, E3, kick, Gs5,  D5, B2, 0
    db B5, E5, E3, rim,  Cs6,  E5,  0, hat
    db RING|A5, Cs5, A2, kick,  0, RING|E5, 0, 0
    db $fe

; The same pickup an octave lower. Let the answering bells breathe.
CreditsMusic:
    db RING|E4, Cs4, A2, 0,   0, A3, 0, 0
    db A4,  E4,  0, 0,      Cs5,  0, 0, 0
    db B4,  D4, D3, 0,       A4,  0, 0, 0
    db Fs4, A3,  0, 0,        0, D4, 0, 0
    db E4,  B3, E3, 0,        0,Gs3, 0, 0
    db Gs4, D4,  0, 0,       B4,  0, 0, 0
    db RING|A4, Cs4, A2, 0,   0, RING|E4, 0, 0
    db $fe
