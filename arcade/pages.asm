; All fields below are menu-only working memory. The dispatcher clears both
; work RAM windows before any banked game can use them.
DEF Caption EQU $c500
DEF MapCoords EQU $c920         ; plane offsets of the nine stops
DEF CrownIndex EQU $c944
DEF CrownInk EQU $c945
DEF FlashTimer EQU $c946
DEF MapActions EQU $c952
DEF MapInfo EQU $c954
DEF MapLabels EQU $c956
DEF MapNodes EQU $c958
DEF ScoreBuffer EQU $c960
ASSERT Caption+60*16 <= MapCoords
ASSERT MotionSource == MapNodes+2
DEF CompletedTile EQU 60
DEF NextTile EQU 61
DEF LockTile EQU 62
DEF CrownTile EQU 63

SECTION "Map screen", ROM0
Slot:
    ldh a,[hArcadeChoice]
    add HIGH(sMagic)-1
    ld h,a
    ld l,0
    ret
MapScreen:
    call Slot
    ld b,MAP_STAGES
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
    ; Direct returns use the active stage. The picker recalls each
    ; game's last stop independently, even after browsing trophies.
    ldh a,[sMapReturn]
    and a
    jr nz,.clamp
    ld l,P_FOCUS
    ld a,[hl]
    and a
    jr z,.latest
.clamp:
    cp b
    jr c,.focus
.latest:
    ld a,b
.focus:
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
    call ReadUpgrades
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
    ld e,3 ; three turns of three on every map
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
    ; Stop horizontal autorepeat at both ends of each vertical
    ; connector. A new tap can take the turn, once. Leave the shared
    ; shelf repeat and vertical map movement alone. E = row width.
    ldh a,[input_held]
    and 12
    jr nz,.moveMark
    ld a,b
    cp e
    jr z,.turn
    dec a
    cp e
    jr z,.turn
    sub e
    cp e
    jr z,.turn
    inc a
    cp e
    jr nz,.moveMark
.turn:
    xor a
    ldh [hRepeat],a
.moveMark:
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
    dw SpiresActions,SpiresInfo,SpiresLabels,SpiresNodes
    MOTION Spires
.courtData:
    dw CourtActions,CourtInfo,CourtLabels,CourtNodes
    MOTION Court
.regattaData:
    dw RegattaActions,RegattaInfo,RegattaLabels,RegattaNodes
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
    ret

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
    call Slot
    ld l,P_FOCUS
    ldh a,[sCursor]
    ld [hl],a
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
    ; Status 0 = next, 1 = replay without points, 2 = best.
    ; The first strip is reserved for a failed cartridge readback.
    ld bc,0
    call Slot
    ldh a,[sCursor]
    cp [hl]
    jr c,.cleared
    jr z,.cleared
    ; A pending second room can come from an older Magic save.
    ld a,h
    cp HIGH(sMagic)
    jr nz,.special
    ld a,[sMagic+P_MAGIC_RESUME]
    ld hl,sCursor
    cp [hl]
    jr nz,.special
    ld b,3
    jr .action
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
    ; A always starts the selected stage. On Court, show the shared
    ; balance or equipped power on a new stop. Keep stage bests on replays.
    ldh a,[hArcadeChoice]
    cp SURVIVAL_BANK
    jr z,.court
    ld a,b
    and a
    jr z,.action
    inc c
    jr .action
.court:
    ld a,[sEquipped]
    and a
    jr z,.emptySlot
    ; Six balances followed by LV1 and MAX for each owned power.
    dec a
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    add a
    add [hl]
    add 6
    jr .balance
.emptySlot:
    ld a,[sCourtLeft]
    and a
    jr z,.action
.balance:
    ; Indices 3..14 for new stops, 15..26 for stops with a best.
    add 2
    bit 1,b
    jr z,.set
    add 12
.set:
    ld b,a
.action:
    call Slot
    ld l,P_ERROR
    ld a,[hl]
    and a
    jr z,.regular
    ld b,$ff
.regular:
    push bc
    ld a,b
    and a
    jr nz,.info
    ldh a,[sChannel]
    and a
    jr z,.info
    ; Clear the status left by an adjacent replay on a new stop.
    ld hl,Caption+320
    ld b,20
    xor a
.empty:
    REPT 16
        ld [hl+],a
    ENDR
    dec b
    jr nz,.empty
    ld de,Caption+640
    jr .keys
.info:
    ld hl,MapInfo
    call Indirect
    ld a,b
    inc a
    ld bc,320
    call Strip
    ld de,Caption+320
    ld b,20
    call Blocks
.keys:
    pop bc
    push bc
    ld hl,MapActions
    call Indirect
    ld a,c
    ld bc,320
    call Strip
    ld b,20
    call Blocks
    pop bc
    ld a,b
    cp 2
    jr z,.best
    cp 9
    ret c
    cp 15
    jr c,.equipped
    cp 27        ; $ff is a save warning
    ret nc
    ; With five digits or fewer, use the blank leading places to
    ; separate BEST from the rank and give it full-height lettering.
    ld a,[ScoreBuffer+1]
    cp 10
    jr nz,.best
    ld hl,CourtBest
    ld de,Caption+320+10*16
    ld b,4
    call Blocks
    ld hl,ScoreBuffer+2
    ld c,5
    jr .digit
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

; A new stop has no best yet. If there are points left, pair the
; equipped power with "N TO SPEND" from the matching NO POWER strip.
; The warning, stage count and best strips never reach here.
.equipped:
    ld a,[sCourtLeft]
    and a
    ret z
    dec a
    ld hl,CourtInfo+4*320+11*16
    ld bc,320
    call Strip
    ld de,Caption+320+11*16
    ld b,8
    jp Blocks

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
    ld a,1
    jr BeginLaunch
PlayLevel:
    xor a
BeginLaunch:
    ldh [sEdit],a
    call ConfirmSound
    ; The Court footer starts Upgrades in tile five. Keep its flash
    ; separate from Play, and stop before the Games button.
    ld hl,Ink+16*32
    ld b,7
    ldh a,[hArcadeChoice]
    cp SURVIVAL_BANK
    jr nz,.flash
    ld b,5
    ldh a,[sEdit]
    and a
    jr z,.flash
    ld hl,Ink+16*32+5
    ld b,9
.flash:
    ld c,2
    call Paint
    call WaitBlank
    call MapAddress
    ld a,1
    ldh [rVBK],a
    ld hl,Ink
    ld b,35
    call VideoCopy
    ; The footer flash and the game's signed type share this blank.
    ; Only bank 0 supplies the crown. No active map tiles are replaced.
    ld a,BANK(CardStrips)
    ld [$2000],a
    ld hl,CardStrips+GameTypeStart*16
    ldh a,[hArcadeChoice]
    dec a
    jr nz,.type
    ld hl,MagicType
.type:
    ld de,$9000+GameTypeStart*16
    ld b,114-GameTypeStart-1
    ASSERT BANK(CardStrips) == BANK(MagicType)
    ASSERT MagicTypeEnd-MagicType == (114-GameTypeStart)*16
    ASSERT 36+114-GameTypeStart+12 <= 96
    call VideoCopy
    ; Six patterns for the emblem, six for the tail of the final footer.
    xor a
    ldh [rVBK],a
    ldh a,[hArcadeChoice]
    dec a
    ld hl,CardVariants
    ld bc,12*16
    call Strip
    ASSERT BANK(CardVariants) == BANK(CardStrips)
    ASSERT CardStrips-CardVariants == 3*12*16
    ld de,$9060
    ld b,11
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
    ; Existing Court records distinguish 3/4 from a full finish (4).
    ; Map them to 2/3 and 3/3 in the trophy view only.
    ld hl,sSkill+4
    ld a,[hl]
    cp 3
    jr c,Recount
    dec [hl]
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
    ; Keep older achievements even when two rooms now count as one
    ; stage. New progress is always measured against the nine-stop maps.
    ld hl,sMedals
    ld a,[sMagic+P_MAGIC_FLAGS]
    and 1
    jr nz,.spell
    ldh a,[sScores]
    cp 3
.spell:
    call Medal
    ldh a,[sScores+1]
    cp 3
    call Medal
    ldh a,[sScores+2]
    cp 3
    call Medal
    ld a,[sMagic+P_MAGIC_FLAGS]
    and 1 << 3
    jr nz,.all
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
    ld a,[sMagic+P_MAGIC_FLAGS]
    and 1 << 4
    jr nz,.half
    ldh a,[sTotal]
    cp HALF_STAGES
.half:
    call Medal
    ldh a,[sScores]
    cp MAP_STAGES
    call Medal
    ldh a,[sScores+1]
    cp MAP_STAGES
    call Medal
    ldh a,[sScores+2]
    cp MAP_STAGES
    call Medal
    ldh a,[sTotal]
    cp 3*MAP_STAGES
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
    db 5,3,1, 5,3,1, 3,3,2
