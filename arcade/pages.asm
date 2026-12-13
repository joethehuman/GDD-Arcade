; All fields below are menu-only working memory. The dispatcher clears both
; work RAM windows before any banked game can use them.
DEF Caption EQU $c500
DEF MapCoords EQU $c920         ; plane offsets of the 18 possible stops
DEF CrownIndex EQU $c944
DEF CrownInk EQU $c945
DEF FlashTimer EQU $c946
DEF MapSaved EQU $c947
DEF MapActions EQU $c950
DEF MapInfo EQU $c952
DEF MapLabels EQU $c954
DEF MapNodes EQU $c956
DEF MapLegend EQU $c958
DEF ScoreBuffer EQU $c960
ASSERT Caption+60*16 <= MapCoords
ASSERT MotionSource == MapLegend+2
DEF CompletedTile EQU 60
DEF NextTile EQU 61
DEF LockTile EQU 62
DEF CrownTile EQU 63
DEF SavedTile EQU 64

SECTION "Map screen", ROM0
Slot:
    ldh a,[hArcadeChoice]
    add HIGH(sMagic)-1
    ld h,a
    ld l,0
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
    ld a,[hl]
    ldh [sChannel],a
    cp b
    jr z,.full
    inc a
.full:
    ldh [sLimit],a
    ld b,a
    ldh a,[sMapReturn]
    and a
    jr nz,.focus
    ld a,b
.focus:
    ldh [sCursor],a
    xor a
    ldh [hArcadeReady],a
    ldh [hPageClock],a
    ld [FlashTimer],a
    ld [MapSaved],a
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
    ; A result or power card may return with Start or B still held.
    xor a
    ldh [sMapReturn],a
.release:
    call WaitBlank
    call input_update
    and a
    jr nz,.release
.wait:
    call NavKey
    bit 5,a
    jp nz,PickerBack
    bit 6,a
    jp nz,PickerBack
    ld b,a
    bit 4,b
    jp nz,PlayLevel
    bit 7,b
    jp nz,MapStart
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
    ; Do not buzz repeatedly at the same lock on a held direction.
    ldh a,[input_pressed]
    and 15
    jp z,.wait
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
    ; An unfinished replay remains distinct from every other check.
    push af
    ldh a,[hArcadeChoice]
    cp CROSSING_BANK
    jr nz,.ordinary
    ld a,b
    dec a
    add a
    add a
    add P_GATES+1
    ld l,a
    ld h,HIGH(sRiver)
    ld a,[hl]
    and a
    jr z,.ordinary
    ld [MapSaved],a
    pop af
    ld a,SavedTile
    ld c,1
    jr .place
.ordinary:
    pop af
.place:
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
    ld a,[MapSaved]
    and a
    jr z,.default
    ld de,60
    add hl,de
    ldh a,[sChannel]
    cp b
    jr nz,.accent
    ld de,20
    add hl,de
    jr .accent
.default:
    ldh a,[sChannel]
    and a
    jr nz,.status
    ld de,40
    add hl,de
.accent:
    ld c,1
    jr .tint
.status:
    cp b
    jr nz,.key
    ld de,20
    add hl,de
    ld c,2
.tint:
    push hl
    ld hl,Ink+17*32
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
    ; Status 0 = next, 1 = migrated without a record, 2 = best.
    ; The first strip is reserved for a failed cartridge readback.
    ; The court can have a pending pick. Each crossing owns its own mask.
    ld bc,0
    call Slot
    ldh a,[sCursor]
    cp [hl]
    jr c,.cleared
    jr nz,.special
.cleared:
    inc b
    call BestAddress
    ld a,[hl+]
    or [hl]
    inc hl
    or [hl]
    jr z,.special
    inc b
    push bc
    ld de,ScoreBuffer
    ld bc,10
    call ScoreDigits
    pop bc
.special:
    ldh a,[hArcadeChoice]
    cp 2
    jr z,.powers
    cp 3
    jr nz,.context
    ldh a,[sCursor]
    dec a
    add a
    add a
    add P_GATES+1
    ld l,a
    ld h,HIGH(sRiver)
    ld a,[hl]
    and a
    jr z,.context
    ; With one or two set bits, mask & (mask - 1) separates the counts.
    dec a
    and [hl]
    ld a,3
    jr z,.count
    inc a
.count:
    inc c
    bit 1,b
    jr z,.partial
    add 2
.partial:
    ld b,a
    jr .context
.powers:
    ldh a,[sCursor]
    dec a
    jr z,.context
    inc c
    add P_POWERS
    ld l,a
    ld h,HIGH(sArena)
    bit 6,[hl]
    jr z,.context
    ld b,3
.context:
    call Slot
    ld l,P_ERROR
    ld a,[hl]
    and a
    jr z,.regular
    ld b,$ff
.regular:
    push bc
    ld hl,MapInfo
    call Indirect
    ld a,b
    inc a
    ld bc,320
    call Strip
    ld de,Caption+320
    ld b,20
    call Blocks
    pop bc
    push bc
    ; An open stage plays, a checked stop replays, a saved crossing
    ; resumes. A pending Court rank opens the pick before the wave.
    ld a,b
    dec a
    cp 2
    jr nc,.pending
    ldh a,[hArcadeChoice]
    cp 1
    jr nz,.replay
    ld c,1
    jr .action
.replay:
    inc c
    inc c
    jr .action
.pending:
    ldh a,[hArcadeChoice]
    cp 2
    jr nz,.action
    ld a,b
    cp 3
    jr nz,.action
    ld c,4
.action:
    ld hl,MapActions
    call Indirect
    ld a,c
    ld bc,320
    call Strip
    ld b,20
    call Blocks
    pop bc
    ld a,b
    cp $ff
    ret z
    cp 2
    jr z,.best
    cp 5
    ret c
.best:
    ld hl,ScoreBuffer
    ld de,Caption+320+12*16
    ld c,7
.digit:
    ld a,[hl+]
    push hl
    push de
    ld hl,MapDigits
    call Index16
    pop de
    ld b,1
    call Blocks
    pop hl
    dec c
    jr nz,.digit
    ret

; 2 × 320 bytes of path and 960 bytes of lettering. Normal speed.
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
    ld b,59
    jp VideoCopy

MapStart:
    ldh a,[hArcadeChoice]
    cp SURVIVAL_BANK
    jr nz,PlayLevel
    ldh a,[sCursor]
    cp 2
    jr c,PlayLevel
    ld a,1
    jr BeginLaunch
PlayLevel:
    xor a
BeginLaunch:
    ldh [sEdit],a
    call ConfirmSound
    ld hl,Ink+15*32+2
    ld c,2
    ld b,10
    call Paint
    call WaitBlank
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
    jp Launch

CountAwards::
    FOR I,3
        ld a,[sMagic+I*256]
        ldh [sScores+I],a
        ld hl,sMagic+I*256+P_SKILL
        ld de,sSkill+I*3
        ld b,3
        call CopyLine
    ENDR
Recount:
    ldh a,[sScores+2]
    ld hl,sScores
    add [hl]
    inc hl
    add [hl]
    ldh [sTotal],a
    xor a
    ldh [sAwards],a
    ; Process skills first so Grand Champion always has the last word.
    ld hl,sMedals+9
    ld de,sSkill
    FOR GOAL, 0,9
        ld a,[SkillTargets+GOAL]
        ld b,a
        ld a,[de]
        inc e
        cp b
        call Medal
    ENDR
    ld hl,sMedals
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
    push hl
    ld hl,hUnread
    ld a,[hl]
    inc [hl]
    add LOW(hPrizes)
    ld l,a
    ldh a,[hFresh]
    ld [hl],a
    ld hl,hResult
    inc [hl]
    pop hl
    ld a,1
    ldh [hChime],a
.earned:
    ld a,1
.store:
    ld [hl+],a
    ret

SkillTargets:
    db 5,3,1, 5,4,1, 3,3,2
