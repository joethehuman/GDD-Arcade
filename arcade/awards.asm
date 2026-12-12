; Trophy order and unlock rules live in CountAwards. A changing selection
; only recolors the cases and transfers the two lines below the shelves.
SECTION "Trophy room", ROM0
Awards:
    xor a
    ldh [hArcadeReady],a
    ldh a,[hFresh]
    and a
    jr z,.first
    dec a
.first:
    ldh [sCursor],a
    xor a
    ldh [hFresh],a
Shelf:
    OPEN_PAGE Gallery
    ; Global IDs 0..17. sPage is the first ID on the current shelf.
    xor a
    ldh [sPage],a
    ldh a,[sCursor]
    cp 9
    jp c,.progress
    ld a,9
    ldh [sPage],a
    ld hl,SkillLabels
    ld de,Plane+2*32+2
    ld b,7
    call CopyLine
    ld de,Plane+17*32+10
    ld b,5
    call CopyLine
    ld hl,SkillCases
    FOR I,9
        ld de,Plane+(3+(I/3)*3)*32+3+(I%3)*6
        ld b,2
        call CopyLine
        ld de,Plane+(4+(I/3)*3)*32+3+(I%3)*6
        ld b,2
        call CopyLine
    ENDR
.progress:
    ldh a,[sPage]
    add LOW(sMedals)
    ld l,a
    ld h,$ff
    xor a
    REPT 9
        add [hl]
        inc l
    ENDR
    add GalleryDigits
    ld [Plane+2*32+1],a
    ldh a,[sTotal]
    ld de,Plane+2*32+11
    ld c,GalleryDigits
    call TileNumber
    call ArrangeCases
    call DisplayBlank
    call ShelfWords
    call ShowPage
.wait:
    call PageKey
    ld b,a
    and $60
    jp nz,LeaveGallery
    ld a,b
    bit 7,b
    jr nz,.turn
    bit 4,b
    jr nz,.view
    ld a,b
    and 15
    jr z,.wait
    ; Use screen coordinates. Wrap within a row or column.
    ld hl,sPage
    ld c,0
    bit 2,b
    jr nz,.up
    bit 3,b
    jr nz,.down
    ldh a,[sCursor]
    sub [hl]
.column:
    cp 3
    jr c,.step
    sub 3
    inc c
    inc c
    inc c
    jr .column
.step:
    bit 0,b
    jr nz,.right
    add 2
    jr .wrap
.right:
    inc a
.wrap:
    cp 3
    jr c,.apply
    sub 3
.apply:
    add c
    jr .move
.up:
    ldh a,[sCursor]
    sub [hl]
    add 6
    jr .vertical
.down:
    ldh a,[sCursor]
    sub [hl]
    add 3
.vertical:
    cp 9
    jr c,.move
    sub 9
.move:
    add [hl]
    ldh [sCursor],a
    call Click
    call ArrangeCases
    call WaitBlank
    call SyncShelf
    jp .wait
.turn:
    ldh a,[sCursor]
    add 9
    cp 18
    jr c,.flip
    sub 18
.flip:
    ldh [sCursor],a
    call Click
    jp Shelf
.view:
    call ConfirmSound
    jp PrizeCard
LeaveGallery:
    ldh a,[sTarget]
    and a
    jp z,PickerBack
    jp MenuTitle

; C is the first digit in the page's tile sheet.
TileNumber:
    ld b,c
.loop:
    cp 10
    jr c,.digits
    inc b
    sub 10
    jr .loop
.digits:
    add c
    ld [de],a ; units
    ld a,b
    dec de
    ld [de],a
    ret

MedalState:
    ldh a,[sCursor]
    add LOW(sMedals)
    ld l,a
    ld h,$ff
    ld a,[hl]
    and a
    ret
MedalColor:
    call MedalState
    ld c,3
    ret z
    ld hl,PrizeColorsById
    ldh a,[sCursor]
    ld e,a
    ld d,0
    add hl,de
    ld c,[hl]
    ret

ArrangeCases:
    ld hl,Ink+3*32+1
    ld d,0
.case:
    push hl
    ld c,3
    ldh a,[sPage]
    add d
    ld e,a
    ldh a,[sCursor]
    cp e
    jr nz,.frame
    ld c,1
.frame:
    REPT 3
        ld b,6
        call Paint
        ld a,l
        add 26
        ld l,a
        jr nc,:+
        inc h
:
    ENDR
    ld a,e
    add LOW(sMedals)
    ld l,a
    ld h,$ff
    ld c,3
    ld a,[hl]
    and a
    jr z,.dim
    push de
    ld d,0
    ld hl,PrizeColorsById
    add hl,de
    ld c,[hl]
    pop de
.dim:
    pop hl
    push hl
    inc hl
    inc hl
    ld b,2
    call Paint
    ld a,l
    add 30
    ld l,a
    jr nc,:+
    inc h
:
    ld b,2
    call Paint
    pop hl
    inc d
    ld a,d
    cp 9
    jr z,.caption
    ld bc,6
    cp 3
    jr z,.row
    cp 6
    jr nz,.next
.row:
    ld bc,3*32-12
.next:
    add hl,bc
    jr .case
.caption:
    call MedalState
    ld hl,GalleryStates
    ld c,0
    jr z,.label
    ld bc,10
    add hl,bc
    ld c,2
.label:
    ld de,Plane+15*32+5
    ld b,10
    call CopyLine
    ld hl,Ink+15*32+5
    ld b,10
    call Paint
AwardWords:
    ld a,BANK(TrophyWords)
    ld [$2000],a
    ld hl,TrophyWords
    ld bc,640
    ldh a,[sCursor]
    call Strip
    ld de,Caption
    ld b,40
    call Blocks
    ; Color IDs and the large carvings live with the cases.
    ld a,BANK(GalleryColors)
    ld [$2000],a
    ret

; Only the lock label changes tile indices. Its attributes and the
; case highlights share one 13-row transfer, then 40 title/goal tiles.
SyncShelf:
    call MapAddress
    inc d
    ld e,224
    xor a
    ldh [rVBK],a
    ld hl,Plane+15*32
    ld b,1
    call VideoCopy
    dec d
    ld e,96
    ld a,1
    ldh [rVBK],a
    ld hl,Ink+3*32
    ld b,25
    call VideoCopy
    call PatternBank
ShelfWords:
    ld hl,Caption
    ld de,$8000
    ld b,39
    jp VideoCopy

PrizeCard:
    OPEN_PAGE Prize
    call MedalState
    ld hl,PrizeHeaders
    jr z,.title
    ld bc,32
    add hl,bc
.title:
    ld de,Plane+2
    ld b,16
    call CopyLine
    ld de,Plane+34
    ld b,16
    call CopyLine
    call MedalState
    jr nz,.engraved
    call ProgressText
    jr .art
.engraved:
    ld hl,Plane+12*32
    ld a,40
    REPT 2
        REPT 20
            ld [hl+],a
            inc a
        ENDR
        ld bc,12
        add hl,bc
    ENDR
    ld a,BANK(Inscriptions)
    ld [$2000],a
    ld hl,Inscriptions
    ld bc,640
    ldh a,[sCursor]
    call Strip
    ld de,Caption+40*16
    ld b,40
    call Blocks
.art:
    call AwardWords
    call MedalColor
    FOR I,4
        ld hl,Ink+32*(I+3)+8
        ld b,4
        call Paint
    ENDR
    ld hl,BigPrizes
    ldh a,[sCursor]
    add h
    ld h,a
    ld de,Caption+80*16
    ld b,16
    call Blocks
    call DisplayBlank
    ld hl,Caption
    ld de,$8000
    ld b,95
    call VideoCopy
    ld a,BANK(PrizeMotion)
    ld [$2000],a
    ld hl,.glints
    ld de,MotionSource
    ld b,4
    call CopyLine
    xor a
    ldh [hPageClock],a
    call ShowPage
.wait:
    call PageKey
    bit 6,a
    jp nz,LeaveGallery
    bit 5,a
    jr nz,.back
    ld b,a
    and 15
    jr nz,.browse
    call MedalState
    call nz,SceneTick
    jr .wait
.browse:
    ld a,b
    and 9
    ldh a,[sCursor]
    jr z,.prev
    inc a
    cp 18
    jr c,.change
    xor a
    jr .change
.prev:
    and a
    jr nz,.dec
    ld a,18
.dec:
    dec a
.change:
    ldh [sCursor],a
    call Click
    jp PrizeCard
.back:
    call BackSound
    jp Shelf
.glints:
    MOTION Prize

ProgressText:
    ld hl,PrizeProgress
    ld de,Plane+12*32
    ld b,20
    call CopyLine
    ldh a,[sCursor]
    ld e,a
    ld d,0
    ld hl,.targets
    cp 9
    jr c,.target
    ld hl,SkillTargets-9
.target:
    add hl,de
    ld a,[hl]
    ld de,Plane+12*32+14
    ld c,PrizeDigits
    call TileNumber
    ldh a,[sCursor]
    cp 9
    jr c,.progress
    add LOW(sSkill)-9
    jr .metric
.progress:
    cp 3
    jr c,.group
    jr z,.triple
    cp 4
    jr z,.total
    cp 8
    jr z,.total
    sub 5
.group:
    add LOW(sScores)
.metric:
    ld l,a
    ld h,$ff
    ld a,[hl]
    jr .show
.triple:
    ld b,0
    FOR I,3
        ldh a,[sScores+I]
        and a
        jr z,:+
        inc b
:
    ENDR
    ld a,b
    jr .show
.total:
    ldh a,[sTotal]
.show:
    ld de,Plane+12*32+11
    ld c,PrizeDigits
    jp TileNumber
.targets:
    db 3,3,3,3,18,18,9,9,36
