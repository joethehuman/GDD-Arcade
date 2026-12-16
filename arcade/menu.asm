; Only the combined build links these pages. Every direct build retains
; its own cold entry, UI, control polling and score bookkeeping.
INCLUDE "build/arcade/menu.inc"
INCLUDE "arcade/screen.asm"
INCLUDE "arcade/opening.asm"

SECTION "Arcade menu", ROM0
Menu:
    ldh a,[hArcadeChoice]
    and a
    jr z,.cold
    call MenuSound
    ldh a,[sMapReturn]
    and a
    jp nz,MapScreen
    jp Picker
.cold:
    xor a
    ldh [hUnread],a
    ldh [hResult],a
    call LoadSaves
    call CountAwards
    call MenuSound
    xor a
    ; Existing progress is welcome, but it isn't a new unlock.
    ldh [hFresh],a
    ldh [hUnread],a
    ldh [hChime],a
    ldh [hResult],a
    call RestorePrizes
    jp Opening

PickerBack:
    call BackSound
Picker:
    xor a
    ldh [sTarget],a
    OPEN_PAGE Menu
    FOR N, 3
        ld a,[sMagic+256*N]
        ld hl,Status{d:N}
        call Index16
        ld de,Plane+(4+N*4)*32+4
        ld b,10
        call CopyLine
        ld a,[sMagic+256*N]
        ld de,Plane+(4+N*4)*32+15
        call MenuNumber
    ENDR
    call Highlight
    call ShowPage
    ; Returning from a game must consume the whole held chord.
.enter:
    call WaitBlank
    call input_update
    and a
    jr nz,.enter
    inc a
    ldh [hArcadeReady],a
.loop:
    call PageKey
    and a
    jr z,.animate
    ld hl,hChime
    ld [hl],0
    bit 6,a
    jr nz,.gallery
    bit 5,a
    jr nz,.title
    ld b,a
    and $90
    jr nz,.map
    ld a,b
    and 9
    jr nz,.down
    ld a,b
    and 6
    jr nz,.up
.animate:
    call ChimeTick
    call Shine
    jr .loop
.gallery:
    call ConfirmSound
    jp Awards
.title:
    xor a
    ldh [hArcadeReady],a
    jp MenuTitle
.map:
    call ConfirmSound
    jp MapScreen
.up:
    ldh a,[hArcadeChoice]
    dec a
    jr nz,.update
    ld a,3
    jr .update
.down:
    ldh a,[hArcadeChoice]
    inc a
    cp 4
    jr nz,.update
    ld a,1
.update:
    push af
    xor a
    call BadgePose
    pop af
    ldh [hArcadeChoice],a
    call Click
    call Highlight
    call WaitBlank
    call UploadMap
    call PatternBank
    jr .loop

Highlight:
    xor a
    ldh [hPageClock],a
    FOR N,3
        ld a,MenuBlank
        ld [Plane+(N*4+3)*32+19],a
        ld [Plane+(N*4+4)*32+19],a
        ld hl,Ink+(N*4+2)*32+4
        ldh a,[hArcadeChoice]
        cp N+1
        ld c,0
        jr nz,.paint{d:N}
        ld a,CursorTop
        ld [Plane+(N*4+3)*32+19],a
        inc a
        ld [Plane+(N*4+4)*32+19],a
        ld c,3
.paint{d:N}:
        FOR I,4
            ld b,16
            IF I == 2
                ; Palette 2 on quiet rows, 4 on the selection. Both
                ; keep the bar mint, independent of the gold cursor.
                push bc
                ld a,c
                and a
                ld c,2
                jr z,.detail{d:N}
                ld c,4
.detail{d:N}:
                ld b,15
                call Paint
                pop bc
                ld b,1
            ENDC
            call Paint
            ld de,16
            add hl,de
        ENDR
    ENDR
    ld hl,Ink+14*32
    ld c,0
    ld b,20
    call Paint
    call Slot
    ld l,P_ERROR
    ld a,[hl]
    and a
    ld de,Plane+14*32
    jr z,.regular
    ld hl,SaveFailedLabel
    ld b,20
    call CopyLine
    ld hl,Ink+14*32
    ld b,20
    ld c,1
    jp Paint
.regular:
    ; Refresh the entire line, including after a warning or import.
    ld hl,TotalLabel
    ld b,13
    call CopyLine
    call Slot
    ld l,P_TOTAL+2
    ld de,ScoreBuffer
    ld bc,MenuDigits*256+MenuBlank
    call ScoreDigits
    ; Start beside TOTAL even if the player has yet to finish a stage.
    ld b,d
    inc b
    ld de,Plane+14*32+5
    call CopyLine
    call Slot
    ld l,P_OLD
    ld a,[hl+]
    or [hl]
    inc hl
    or [hl]
    jr z,.trophies
    push hl
    ld hl,OldLabel
    ld de,Plane+14*32
    ld b,13
    call CopyLine
    pop hl
    ld bc,MenuDigits*256+MenuBlank
    call ScoreDigits
    call Slot
    ld l,P_TOTAL+2
    ld de,Plane+14*32+3
    ld bc,MenuDigits*256+MenuBlank
    jp ScoreDigits
.trophies:
    ld hl,Ink+14*32+13
    ld b,7
    ld c,1
    call Paint
    ldh a,[hUnread]
    and a
    ld hl,NewsLabel
    jr nz,.label
    ld hl,ShelfLabel
    ldh a,[sAwards]
.label:
    push af
    ld de,Plane+14*32+13
    ld b,7
    call CopyLine
    ; Leave equal breathing room beside NEW for single and double digits.
    ld de,Plane+14*32+16
    ldh a,[hUnread]
    and a
    jr z,.amount
    dec de
.amount:
    pop af
MenuNumber:
    ld c,MenuDigits
    call TileNumber
    cp MenuDigits
    ret nz
    ld a,MenuBlank
    ld [de],a
    ret

; HL at the high BCD pair, DE destination, B zero tile, C blank tile.
; Keep one visible zero but leave the rest of a short score uncluttered.
; Returns HL at the first visible digit and D = number of digits minus one.
ScoreDigits::
    push de
    REPT 3
        ld a,[hl-]
        push af
        swap a
        and 15
        add b
        ld [de],a
        inc de
        pop af
        and 15
        add b
        ld [de],a
        inc de
    ENDR
    ld a,b
    ld [de],a
    pop hl
    ld d,6
.trim:
    ld a,[hl]
    cp b
    ret nz
    ld [hl],c
    inc hl
    dec d
    jr nz,.trim
    ret

; The four original Channel-Badges poses occupy one dedicated tile quartet
; per game. On selection, settle the last icon before moving the highlight.
Shine:
    ld hl,hPageClock
    inc [hl]
    ld a,[hl]
    and 127
    cp 33
    ret nc
    and 7
    ret nz
    ld a,[hl]
    rrca
    rrca
    rrca
    and 3
BadgePose:
    ld b,a
    ldh a,[hArcadeChoice]
    dec a
    ld h,a
    add a
    add a
    add BadgeStart
    swap a
    ld e,a
    and 15
    add $80
    ld d,a
    ld a,e
    and $f0
    ld e,a
    ld a,b
    rrca
    rrca
    ld l,a
    ld bc,BadgeMotion
    add hl,bc
    ld b,3
    jp VideoCopy

; A * 16 + HL. Rows are deliberately aligned to avoid long scans.
Index16:
    swap a
    ld e,a
    and 15
    ld d,a
    ld a,e
    and $f0
    ld e,a
    add hl,de
    ret

; Answer the title melody on the first visit after an unlock. A keypress
; takes priority at every step, including a quick jump into the gallery.
ChimeTick:
    ldh a,[hChime]
    and a
    ret z
    ld hl,hChime
    inc [hl]
    dec a
    cp 24
    jr nc,.done
    ld b,a
    and 7
    ret nz
    ld a,b
    rrca
    rrca
    ld e,a
    ld d,0
    ld hl,.notes
    add hl,de
    ld a,$52
    jr MenuNote
.done:
    xor a
    ldh [hChime],a
    ret
.notes:
    dw $c000+1899,$c000+1930,$c000+1949 ; A5 C#6 E6

Click:
    ldh a,[hArcadeChoice]
    dec a
    ld hl,MenuNotes
    add a
    ld e,a
    ld d,0
    add hl,de
    ld a,$51
    jr MenuNote
ConfirmSound:
    ld hl,MenuNotes+6
    ld a,$62
    jr MenuNote
BackSound:
    ld hl,MenuNotes+8
    ld a,$41
    jr MenuNote
LockedSound:
    ld hl,MenuNotes+10
    ld a,$31
MenuNote:
    ldh [$ff17],a
    ld a,$a0
    ldh [$ff16],a
    ld a,[hl+]
    ldh [$ff18],a
    ld a,[hl]
    ldh [$ff19],a
    ret
MenuNotes:
    dw $c000+1750,$c000+1812,$c000+1849 ; A4 C#5 E5
    dw $c000+1899,$c000+1650,$c000+1253 ; A5 E4 E3

INCLUDE "arcade/pages.asm"
INCLUDE "arcade/awards.asm"
