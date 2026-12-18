; At most three floor marks share the ordinary BG with crystals. Save the
; actual tile and attribute at display time. Undo the old marks in reverse
; order before the next XP edits, including coincident close-range marks.
; The next frame can then paint a cue over a new crystal safely.
restoreCues:
    ld a,[storedEnd]
    and a
    ret z
    ld h,HIGH(storedCues)
    ld l,a
.loop:
    ld a,[hl-]
    ld d,a
    ld a,[hl-]
    ld e,a
    ld a,[hl-]
    ld [de],a
    ld a,1
    ldh [rVBK],a
    ld a,[hl-]
    ld [de],a
    xor a
    ldh [rVBK],a
    ld a,l
    cp LOW(storedCues)-1
    jr nz,.loop
    xor a
    ld [storedEnd],a
    ret

showCues:
    ld a,[cueCount]
    and a
    ret z
    ld b,a
    ld a,[cueTile]
    ld c,a
    ld a,[time]
    and 8
    jr z,.bright
    inc c
.bright:
    ld a,c
    ld [stamp],a
    ld c,LOW(cueMap)
    ld hl,storedCues
.loop:
    push hl
    ld h,HIGH(cueMap)
    ld l,c
    ld a,[hl+]
    ld d,a
    ld a,[hl+]
    ld e,a
    ld c,l
    pop hl
    ld a,1
    ldh [rVBK],a
    ld a,[de]
    ld [hl+],a
    ld a,GOLD
    ld [de],a
    xor a
    ldh [rVBK],a
    ld a,[de]
    ld [hl+],a
    ld a,[stamp]
    ld [de],a
    ld a,e
    ld [hl+],a
    ld a,d
    ld [hl+],a
    dec b
    jr nz,.loop
    dec l
    ld a,l
    ld [storedEnd],a
    ret

; HL receives the BG address for center BC. All cues sit on the arena.
signalCell:
    ld a,c
    and $f8
    ld e,a
    ld d,0
    sla e
    rl d
    sla e
    rl d
    ld a,b
    rrca
    rrca
    rrca
    and 31
    add e
    ld e,a
    ld a,d
    add $98
    ld [hl+],a
    ld a,e
    ld [hl+],a
    ret

; Two arrows ahead of a crouching runner. The separate service lamps
; that frame the Pen Break Vespa flank use three arrows down the same wall.
runnerCues:
    ld a,2
    ld [cueCount],a
    ld hl,cueMap
    ld a,[tempY]
    ld c,a
    ld a,[tempX]
    cp 80
    ld a,242
    ld b,12
    jr c,.left
    ld a,244
    ld b,147
.left:
    ld [cueTile],a
    call signalCell
    ld a,[runnerDir]
    add a
    add a
    add b
    ld b,a
    call signalCell
    ld a,[runnerGate]
    and a
    ret z
    ld a,3
    ld [cueCount],a
    ld b,76
    jp signalCell

; Two entrances bracket the valuable lane. Warn on the far side of
; the screen, in the half of the arena the player currently occupies.
laneCues:
    call chooseWall
    ld a,[py]
    cp 72
    ld a,36
    jr c,.upper
    ld a,108
.upper:
    ld [flankY],a
    sub 16
    ld c,a
    call signalCell
    ld a,c
    add 16
    ld c,a
    call signalCell
    ld a,c
    add 16
    ld c,a
    jp signalCell

chooseWall:
    ld a,3
    ld [cueCount],a
    ld hl,cueMap
    ld a,[px]
    cp 80
    ld b,147
    ld a,244
    jr c,.right
    ld a,242
    ld b,12
.right:
    ld [cueTile],a
    ld a,b
    ld [flankX],a
    ret
flankCues:
    call chooseWall
    FOR y,36,101,32
        ld c,y
        call signalCell
    ENDR
    ret

paradeCue:
    ld a,3
    ld [cueCount],a
    ld hl,cueMap
    ld a,[tempX]
    and a
    ld b,12
    ld a,242
    jr z,.mark
    ld b,147
    ld a,244
.mark:
    ld [cueTile],a
    FOR y,36,101,32
        ld c,y
        call signalCell
    ENDR
    ret
