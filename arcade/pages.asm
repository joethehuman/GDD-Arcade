; All fields below are menu-only working memory. The dispatcher clears both
; work RAM windows before any banked game can use them.
DEF Caption EQU $c500
DEF MapCoords EQU $c820         ; plane offsets of the 18 possible stops
DEF CrownIndex EQU $c844
DEF CrownInk EQU $c845
DEF FlashTimer EQU $c846
DEF MapActions EQU $c850
DEF MapInfo EQU $c852
DEF MapLabels EQU $c854
DEF MapNodes EQU $c856
DEF MapLegend EQU $c858
ASSERT MotionSource == MapLegend+2
DEF CompletedTile EQU 50
DEF NextTile EQU 51
DEF LockTile EQU 52
DEF CrownTile EQU 53

SECTION "Map screen", ROM0
CountClears:
    ld a,[hl]
    and a
    ret z
    cp $ff
    jr z,.all
    dec a
    ret
.all:
    ld a,b
    ret
Slot:
    ldh a,[hArcadeChoice]
    dec a
    swap a
    add LOW(sMagic)
    ld l,a
    ld h,$ff
    ret
MapScreen:
    call Slot
    ld b,9
    ldh a,[hArcadeChoice]
    cp 1
    jr nz,.short
    ld b,18
.short:
    ld a,b
    ldh [sLength],a
    call CountClears
    ldh [sChannel],a
    cp b
    jr z,.full
    inc a
.full:
    ldh [sLimit],a
    ldh [sCursor],a
    xor a
    ldh [hArcadeReady],a
    ldh [hPageClock],a
    ld [FlashTimer],a
    ldh a,[hArcadeChoice]
    cp 2
    jr z,.arena
    cp 3
    jr z,.river
    OPEN_PAGE Spires
    ld hl,.spiresData
    jr .paint
.arena:
    OPEN_PAGE Court
    ld hl,.courtData
    jr .paint
.river:
    OPEN_PAGE Regatta
    ld hl,.regattaData
.paint:
    ld de,MapActions
    ld b,MotionTarget+2-MapActions
    call CopyLine
    call DrawPath
    call MarkStage
    call CaptionText
    call DisplayBlank
    call UploadCaption
    call ShowPage
.wait:
    call PageKey
    bit 5,a
    jp nz,PickerBack
    bit 6,a
    jp nz,PickerBack
    ld b,a
    and $90
    jp nz,PlayLevel
    ld a,b
    and 15
    jr nz,.move
    call SceneTick
    ld hl,FlashTimer
    ld a,[hl]
    and a
    jr z,.wait
    dec [hl]
    jr nz,.wait
    call SyncInks
    jr .wait
.move:
    ld e,3
    ldh a,[sLength]
    cp 9
    jr z,.size
    ld e,6
.size:
    ldh a,[sCursor]
    bit 2,b
    jr nz,.up
    bit 3,b
    jr nz,.down
    ld c,a
    ld a,e
    cp c
    jr nc,.straight
    add e
    cp c
    jr c,.straight
    ld a,b
    xor 3
    ld b,a
.straight:
    ld a,c
    dec a
    bit 0,b
    jr z,.try
    add 2
    jr .try
.up:
    cp e
    jr c,.wait
    jr z,.wait
    sub e
    jr .flip
.down:
    add e
.flip:
    ; Reflect column when changing rows on the winding path.
    ld c,0
.row:
    cp e
    jr c,.col
    jr z,.col
    sub e
    inc c
    jr .row
.col:
    ld d,a
    ld a,e
    inc a
    sub d
.sum:
    dec c
    bit 7,c
    jr nz,.try
    add e
    jr .sum
.try:
    and a
    jp z,.wait
    ld b,a
    ldh a,[sLimit]
    cp b
    jr c,.blocked
    push bc
    call ClearMark
    pop bc
    ld a,b
    ldh [sCursor],a
    call Click
    call MarkStage
    call CaptionText
    call WaitBlank
    call SyncPath
    call UploadCaption
    jp .wait
.blocked:
    ldh a,[sLength]
    cp b
    jp c,.wait
    ; Light the actual lock for twelve frames. Do not move, stall the
    ; selector or change the saved route. The next tap still wins.
    ld a,b
    call StagePosition
    ld hl,Ink
    add hl,de
    ld a,[hl]
    push af
    push hl
    ldh a,[hPage]
    inc a
    ld [hl],a
    call LockedSound
    call SyncInks
    pop hl
    pop af
    ld [hl],a
    ld a,12
    ld [FlashTimer],a
    jp .wait
.spiresData:
    dw SpiresActions,SpiresInfo,SpiresLabels,SpiresNodes,SpiresLegend
    MOTION Spires
.courtData:
    dw CourtActions,CourtInfo,CourtLabels,CourtNodes,CourtLegend
    MOTION Court
.regattaData:
    dw RegattaActions,RegattaInfo,RegattaLabels,RegattaNodes,RegattaLegend
    MOTION Regatta

; The three pages use identical pattern IDs for dynamic text and nodes.
; Walk the one-based path once. Cache node addresses for navigation.
DrawPath:
    ld hl,MapNodes
    call Indirect
    ld b,1
.stage:
    ld e,[hl]
    inc hl
    ld d,[hl]
    inc hl
    push hl
    ld a,b
    dec a
    add a
    add LOW(MapCoords)
    ld l,a
    ld h,HIGH(MapCoords)
    ld [hl],e
    inc l
    ld [hl],d
    ldh a,[sChannel]
    cp b
    ld a,CompletedTile
    ld c,2
    jr nc,.node
    ldh a,[sLimit]
    cp b
    jr nz,.locked
    ld a,NextTile
    ld c,1
.node:
    ld hl,Plane
    add hl,de
    ld [hl],a
    call TintMapCell
.locked:
    pop hl
.path:
    ld e,[hl]
    inc hl
    ld d,[hl]
    inc hl
    ld a,d
    cp $ff
    jr z,.turn
    ldh a,[sChannel]
    cp b
    jr c,.path
    push hl
    ld c,2
    call TintMapCell
    pop hl
    jr .path
.turn:
    inc b
    ldh a,[sLength]
    cp b
    jr nc,.stage
    ld hl,MapLegend
    call Indirect
    ldh a,[sLength]
    ld b,a
    ldh a,[sChannel]
    cp b
    jr nz,.key
    ld de,20
    add hl,de
    push hl
    ld hl,Ink+17*32
    ld c,2
    ld b,20
    call Paint
    pop hl
.key:
    ld de,Plane+17*32
    ld b,20
    jp CopyLine

TintMapCell:
    ld hl,Ink
    add hl,de
    ldh a,[hPage]
    or c
    ld [hl],a
    ret

StagePosition:
    dec a
    add a
    add LOW(MapCoords)
    ld l,a
    ld h,HIGH(MapCoords)
    ld e,[hl]
    inc l
    ld d,[hl]
    ret

; The crown floats one tile above its stop. Keep the exact background
; (including a lit vertical connector) so leaving it restores both planes.
CrownPosition:
    ldh a,[sCursor]
    call StagePosition
    ld hl,Plane-32
    add hl,de
    ret
MarkStage:
    call CrownPosition
    ld a,[hl]
    ld [CrownIndex],a
    ld [hl],CrownTile
    ld hl,Ink-32
    add hl,de
    ld a,[hl]
    ld [CrownInk],a
    ldh a,[hPage]
    inc a
    ld [hl],a
    ret
ClearMark:
    call CrownPosition
    ld a,[CrownIndex]
    ld [hl],a
    ld hl,Ink-32
    add hl,de
    ld a,[CrownInk]
    ld [hl],a
    ret

Indirect:
    ld a,[hl+]
    ld h,[hl]
    ld l,a
    ret
; Select a fixed-size text strip by index A, times BC bytes.
Strip:
    and a
    ret z
.next:
    add hl,bc
    dec a
    jr nz,.next
    ret
CaptionText:
    ld hl,MapLabels
    call Indirect
    ld bc,320
    ldh a,[sCursor]
    dec a
    call Strip
    ld de,Caption
    ld b,20
    call Blocks
    ldh a,[sCursor]
    ld b,a
    ldh a,[sChannel]
    cp b
    ld c,2
    ld a,2
    jr nc,.context
    call Slot
    ld a,[hl]
    ld c,0
    and a
    jr z,.context
    inc c
    ldh a,[hArcadeChoice]
    cp 3
    jr z,.gates
    cp 2
    jr nz,.saved
    ld a,[sArena+14]
    cp 2 ; CHOOSE, before a pending arena upgrade
    ld a,3
    jr z,.context
.saved:
    ld a,1
    jr .context
.gates:
    ld a,[sRiver+8]
    and a
    jr z,.saved
    add 2
.context:
    push bc
    push af
    ld hl,MapInfo
    call Indirect
    pop af
    ld bc,320
    call Strip
    ld b,20
    call Blocks
    pop bc
    ld hl,MapActions
    call Indirect
    ld a,c
    ld bc,160
    call Strip
    ld b,10
    jp Blocks

; 2 × 320 bytes of path and 800 bytes of lettering. Normal speed.
SyncPath:
    call MapAddress
    ld e,64
    xor a
    ldh [rVBK],a
    ld hl,Plane+64
    ld b,19
    call VideoCopy
SyncInks:
    call MapAddress
    ld e,64
    ld a,1
    ldh [rVBK],a
    ld hl,Ink+64
    ld b,19
    call VideoCopy
    jp PatternBank
UploadCaption:
    ld hl,Caption
    ld de,$8000
    ld b,49
    jp VideoCopy

PlayLevel:
    call ConfirmSound
    xor a
    ldh [hResult],a
    ld hl,Ink+15*32+2
    ld c,2
    ld b,10
    call Paint
    call MapAddress
    ld a,1
    ldh [rVBK],a
    ld hl,Ink
    ld b,35
    call VideoCopy
.release:
    call WaitBlank
    call input_update
    bit 6,a
    jp nz,PickerBack
    and a
    jr nz,.release
    ldh a,[sCursor]
    ld b,a
    ldh a,[sChannel]
    cp b
    jp c,Launch
    ; Practice is volatile. A menu return always reloads the original slots.
    ld a,1
    ldh [sPractice],a
    call Slot
    ld [hl],b
    ld a,l
    add 4
    ld l,a
    xor a
    REPT 11
        ld [hl+],a
    ENDR
    ldh a,[hArcadeChoice]
    cp 2
    jp nz,Launch
    ld a,b
    dec a
    ldh [sArena+4],a
    ; Standard practice loadout, one rank at each earned upgrade.
    cp 1
    jp c,Launch
    ld hl,sArena+11
    inc [hl]
    cp 2
    jp c,Launch
    inc l
    inc [hl]
    cp 4
    jp c,Launch
    inc l
    inc [hl]
    cp 6
    jp c,Launch
    ld hl,sArena+11
    inc [hl]
    jp Launch

; A = stage just cleared, one-based. Update the presentation counters only.
; A restored upgrade has already been counted. Replays cannot earn trophies.
; Return 0 for saved, 1 for a new award, 2 for a replay.
StageNotice::
    ld b,a
    ldh a,[sPractice]
    and a
    ld a,2
    ret nz
    ldh a,[hArcadeGame]
    add LOW(sScores)-1
    ld l,a
    ld h,$ff
    ld a,b
    cp [hl]
    jr z,.same
    ld [hl],a
    xor a
    ldh [hResult],a
    call Recount
.same:
    ldh a,[hResult]
    ret

CountAwards:
    ld hl,sMagic
    ld b,18
    call CountClears
    ldh [sScores],a
    ld hl,sArena
    ld b,9
    call CountClears
    ldh [sScores+1],a
    ld hl,sRiver
    ld b,9
    call CountClears
    ldh [sScores+2],a
Recount:
    ldh a,[sScores+2]
    ld hl,sScores
    add [hl]
    inc hl
    add [hl]
    ldh [sTotal],a
    ld hl,sMedals
    xor a
    ldh [sAwards],a
    ldh a,[sScores]
    cp 3
    call Medal
    ldh a,[sScores+1]
    cp 3
    call Medal
    ldh a,[sScores+2]
    cp 3
    call Medal
    ld de,sScores
    ld b,3
.each:
    ld a,[de]
    and a
    jr z,.missing
    inc e
    dec b
    jr nz,.each
    and a
    jr .all
.missing:
    scf
.all:
    call Medal
    ldh a,[sTotal]
    cp 18
    call Medal
    ldh a,[sScores]
    cp 18
    call Medal
    ldh a,[sScores+1]
    cp 9
    call Medal
    ldh a,[sScores+2]
    cp 9
    call Medal
    ldh a,[sTotal]
    cp 36
    jp Medal
Medal:
    ld a,0
    jr c,.store
    ldh a,[sAwards]
    inc a
    ldh [sAwards],a
    ld a,[hl]
    and a
    jr nz,.earned
    ld a,l
    sub LOW(sMedals)-1
    ldh [hFresh],a
    ld a,1
    ldh [hChime],a
    ldh [hResult],a
.earned:
    ld a,1
.store:
    ld [hl+],a
    ret
