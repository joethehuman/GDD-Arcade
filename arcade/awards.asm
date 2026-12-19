; Trophy order and unlock rules live in CountAwards. A changing selection
; recolors the cases and updates the title and state below the shelves.
SECTION "Trophy room", ROM0
; sCursor, medals, descriptions and unread prizes always use trophy IDs.
; Translate only for shelf layout, grid movement and card browsing.
CaseSlot:
    push hl
    ld hl,CaseSlots
    jr LookupCase
CaseId:
    push hl
    ld hl,CaseOrder
LookupCase:
    push de
    ld e,a
    ld d,0
    add hl,de
    ld a,[hl]
    pop de
    pop hl
    ret

Awards:
    xor a
    ldh [hArcadeReady],a
    ldh a,[hFresh]
    and a
    jr nz,.fresh
    ld a,[CaseOrder]
    jr .select
.fresh:
    dec a
.select:
    ldh [sCursor],a
    xor a
    ldh [hFresh],a
Shelf:
    xor a
    ldh [hChime],a
    OPEN_PAGE Gallery
    ; Both orderings keep Goals at 0..8 and Skills at 9..17.
    xor a
    ldh [sPage],a
    ldh a,[sCursor]
    cp 9
    jp c,.progress
    ld a,9
    ldh [sPage],a
    ld hl,SkillLabels
    ld de,Plane+1*32+10
    ld b,5
    call CopyLine
    ld de,Plane+16*32+10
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
    ld [Plane+1*32+16],a
    ; Unread stars persist until the corresponding case is opened.
    ld hl,hPrizes
    ldh a,[hUnread]
    ld b,a
.star:
    ld a,b
    and a
    jr z,.arrange
    ld a,[hl+]
    dec b
    dec a
    call CaseSlot
    ld c,a
    ldh a,[sPage]
    ld d,a
    ld a,c
    sub d
    cp 9
    jr nc,.star
    push hl
    ld d,0
    add a
    ld e,a
    ld hl,.sockets
    add hl,de
    call Indirect
    ld [hl],NewStar
    pop hl
    jr .star
.sockets:
    FOR I,9
        dw Plane+(3+(I/3)*3)*32+6+(I%3)*6
    ENDR
.arrange:
    call ArrangeCases
    call DisplayBlank
    call ShelfWords
    call ShowPage
.wait:
    call NavKey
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
    call CaseSlot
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
    call CaseSlot
    sub [hl]
    add 6
    jr .vertical
.down:
    ldh a,[sCursor]
    call CaseSlot
    sub [hl]
    add 3
.vertical:
    cp 9
    jr c,.move
    sub 9
.move:
    add [hl]
    call CaseId
    ldh [sCursor],a
    call Click
    call ArrangeCases
    call WaitBlank
    call SyncShelf
    jp .wait
.turn:
    ldh a,[sCursor]
    call CaseSlot
    add 9
    cp 18
    jr c,.flip
    sub 18
.flip:
    call CaseId
    ldh [sCursor],a
    call Click
    jp Shelf
.view:
    call ConfirmSound
    jp PrizeCard
; Return the latest one-based unread ID in A or zero.
LatestPrize:
    ldh a,[hUnread]
    and a
    ret z
    add LOW(hPrizes)-1
    ld l,a
    ld h,$ff
    ld a,[hl]
    ret

; Carry if already read. Otherwise HL addresses this ID, B is the
; number of later entries. Viewing a card removes only that one ID.
FindPrize:
    ldh a,[sCursor]
    inc a
    ld c,a
    ldh a,[hUnread]
    ld b,a
    ld hl,hPrizes
.find:
    ld a,b
    and a
    scf
    ret z
    dec b
    ld a,[hl+]
    cp c
    jr nz,.find
    dec hl
    ret
DEF SIGNATURE_START EQU 156
DEF SIGNATURE_ANSWER EQU 118
; Three notes, then the quieter answering chime. Pulse 1 has the bell
; and pulse 2 the short supporting interval. All pitches are native APU.
StationID:
    ld a,c
    cp SIGNATURE_START
    ld hl,.first
    jr z,.chord
    cp 147
    ld hl,.second
    jr z,.chord
    cp 138
    ld hl,.third
    jr z,.chord
    cp SIGNATURE_ANSWER
    ret nz
    ld hl,.answer
.chord:
    xor a
    ldh [$ff10],a
    ld a,$40
    ldh [$ff11],a
    ld a,[hl+]
    ldh [$ff12],a
    ld a,[hl+]
    ldh [$ff13],a
    ld a,[hl+]
    ldh [$ff14],a
    ld a,$80
    ldh [$ff16],a
    ld a,[hl+]
    ldh [$ff17],a
    ld a,[hl+]
    ldh [$ff18],a
    ld a,[hl]
    ldh [$ff19],a
    ret

.first:
    db $82
    dw $8000+1849 ; E5
    db $52
    dw $8000+1253 ; E3
.second:
    db $82
    dw $8000+1899 ; A5
    db $52
    dw $8000+1452 ; A3
.third:
    db $84
    dw $8000+1930 ; C#6
    db $65
    dw $8000+1650 ; E4
.answer:
    db $43
    dw $8000+1899
    db $44
    dw $8000+1750 ; A4

ReadPrize:
    call FindPrize
    ret c
    ld a,b
    and a
    jr z,.last
    ld d,h
    ld e,l
    inc hl
    call CopyLine
.last:
    ld hl,hUnread
    dec [hl]
    call DismissPrize
    ; First viewing gets the quiet answering chord. For Grand
    ; Champion, play the whole signature over the engraving.
    ldh a,[sCursor]
    cp 8
    ld a,SIGNATURE_ANSWER
    jr nz,.ready
    ld a,SIGNATURE_START
.ready:
    ldh [hChime],a
    ret
PrizeTick:
    ldh a,[hChime]
    and a
    ret z
    ld c,a
    call StationID
    ld a,c
    dec a
    cp SIGNATURE_ANSWER-1
    jr nz,.save
    xor a
.save:
    ldh [hChime],a
    ret
LeaveGallery:
    xor a
    ldh [hChime],a
    call LatestPrize
    ldh [hFresh],a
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
    call CaseId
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
    push bc
    ld bc,5+Plane-Ink
    add hl,bc
    ld a,[hl]
    cp NewStar
    jr nz,.placed
    ld bc,Ink-Plane
    add hl,bc
    ldh a,[hPage]
    inc a
    ld [hl],a
.placed:
    pop bc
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
    jp .case
; All six illustration ramps stay resident. Only the locked label
; and the bottom of the earned check need the same UI slot.
DEF ShelfShade EQU 2*8 + 2*2
.caption:
    call MedalState
    jr z,.locked
    call FindPrize
    ld hl,GalleryStates+24
    ld c,0
    jr nc,.label
    ld hl,CheckShade
    ld de,GalleryStates+12
    jr .shade
.locked:
    ld hl,GalleryColors+ShelfShade
    ld de,GalleryStates
.shade:
    push de
    ld de,Theme+ShelfShade
    ld b,2
    call CopyLine
    pop hl
    ld c,2
.label:
    ld de,Plane+14*32+4
    ld b,12
    call CopyLine
    ld hl,Ink+14*32+4
    ld b,12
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
; case highlights share one 12-row transfer, then the 20 title tiles.
SyncShelf:
    ld a,$80+ShelfShade
    ldh [$ff68],a
    ld hl,Theme+ShelfShade
    ld a,[hl+]
    ldh [$ff69],a
    ld a,[hl]
    ldh [$ff69],a
    call MapAddress
    inc d
    ld e,192
    xor a
    ldh [rVBK],a
    ld hl,Plane+14*32
    ld b,1
    call VideoCopy
    dec d
    ld e,96
    ld a,1
    ldh [rVBK],a
    ld hl,Ink+3*32
    ld b,23
    call VideoCopy
    call PatternBank
ShelfWords:
    ld hl,Caption
    ld de,$8000
    ld b,19
    jp VideoCopy

PrizeCard:
    xor a
    ldh [hChime],a
    call ReadPrize
    OPEN_PAGE Prize
    ldh a,[hUnread]
    and a
    jr z,.regular
    ld hl,NextPrize
    ld de,Plane+16*32
    ld b,20
    call CopyLine
    ldh a,[hUnread]
    ld de,Plane+16*32+9
    call PrizeNumber
.regular:
    ldh a,[sCursor]
    ld hl,PrizeHeaders
    cp 9
    jr c,.status
    ld hl,PrizeHeaders+32
    cp 12
    jr c,.status
    ld hl,PrizeHeaders+64
    cp 15
    jr c,.status
    ld hl,PrizeHeaders+96
.status:
    push hl
    call MedalState
    pop hl
    jr z,.title
    ld bc,16
    add hl,bc
.title:
    ld de,Plane+34
    ld b,16
    call CopyLine
    call MedalState
    jr nz,.engraved
    call ProgressText
    jp .art
.engraved:
    call CanWatchEnding
    jr nz,.ordinary
    ; Same case, lettering and engraving. The compact layout leaves a
    ; separate row for Start while the normal A / Next footer stays live.
    ld hl,ChampionCaption
    ld de,Caption
    ld b,80
    call Blocks
    FOR R,9,16
        ld de,Plane+R*32
        ld b,20
        call CopyLine
    ENDR
    ld hl,Ink+10*32
    ld b,4*32
    ld c,2
    call Paint
    ld hl,Ink+14*32
    ld b,20
    ld c,0
    call Paint
    jr .case
.ordinary:
    ld hl,Plane+13*32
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
.case:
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
    bit 4,a
    jr z,.pad
    call LatestPrize
    and a
    jr z,.wait
    dec a
    jr .change
.pad:
    ld b,a
    and 3 ; the open card only advertises horizontal browsing
    jr nz,.browse
    bit 7,b
    jr nz,.ending
.idle:
    call PrizeTick
    call MedalState
    call nz,SceneTick
    jr .wait
.browse:
    ldh a,[sCursor]
    call CaseSlot
    bit 0,b
    jr z,.prev
    inc a
    cp 18
    jr c,.slot
    xor a
    jr .slot
.prev:
    and a
    jr nz,.dec
    ld a,18
.dec:
    dec a
.slot:
    call CaseId
.change:
    ldh [sCursor],a
    call Click
    jp PrizeCard
.back:
    call BackSound
    jp Shelf
.ending:
    call CanWatchEnding
    jr nz,.idle
    call LatestPrize
    ldh [hFresh],a
    jp Ending
.glints:
    MOTION Prize

; Start belongs to the earned Grand Champion detail only. Its unread
; star and any unclaimed skill prizes are independent of the replay.
CanWatchEnding:
    ldh a,[sCursor]
    cp 8
    ret nz
    jp SavedChampion

ProgressText:
    ld hl,PrizeProgress
    ld de,Plane+13*32
    ld b,20
    call CopyLine
    call ProgressValues
    push af
    push bc
    ld a,b
    ld de,Plane+13*32+14
    cp 10
    jr nc,.two
    ; A single digit starts directly beside the slash.
    dec de
    add PrizeDigits
    ld [de],a
    jr .meter
.two:
    call PrizeNumber
.meter:
    pop bc
    pop af
    push af
    ; Draw twelve segments using the same exact fraction as the label.
    ld c,a
    ld hl,Plane+14*32+4
    ld d,12
    ; Start with 12 * progress, subtract one target per lit segment.
    add a
    add c
    add a
    add a
    ld c,0
    rl c
    ; Maximum product is 26*12. HL and DE hold the destination and count.
.bar:
    sub b
    jr nc,.lit
    dec c
    bit 7,c
    jr nz,.empty
.lit:
    ld [hl],MeterFull
    inc hl
    dec d
    jr nz,.bar
    jr .digits
.empty:
    ld [hl],MeterEmpty
    inc hl
    dec d
    jr nz,.empty
.digits:
    pop af
    ld de,Plane+13*32+11
PrizeNumber:
    ld c,PrizeDigits
    cp 10
    jp nc,TileNumber
    add c
    ld [de],a
    ret

; Return current progress in A and target in B for the locked card.
ProgressValues:
    ldh a,[sCursor]
    ld e,a
    ld d,0
    ld hl,.targets
    cp 9
    jr c,.target
    ld hl,SkillTargets-9
.target:
    add hl,de
    ld b,[hl]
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
    ld c,0
    FOR I,3
        ldh a,[sScores+I]
        and a
        jr z,:+
        inc c
:
    ENDR
    ld a,c
    jr .show
.total:
    ldh a,[sTotal]
.show:
    ret
.targets:
    db 3,3,3,3,HALF_STAGES,MAP_STAGES,MAP_STAGES,MAP_STAGES,3*MAP_STAGES
