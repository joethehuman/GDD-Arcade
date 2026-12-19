; Collection only. Purchased levels belong to Donut. The combat code sees
; exactly one effect, projected into its existing three counters at entry.
enterCourt:
    xor a
    ld [savedDuel],a
    call ReadUpgrades
    ld a,[sCursor]
    dec a
    ld [wave],a
    ld a,[sEdit]
    and a
    jr nz,.menu
    jp startWave
.menu:
    xor a
    ldh [hResult],a
    jr openUpgrades

equipOne:
    xor a
    ld [rapid],a
    ld [mongo],a
    ld [impact],a
    ld a,[sEquipped]
    and a
    ret z
    dec a
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    ld a,[hl]
    ld hl,upgrades
    add hl,de
    ld [hl],a
    ret

openUpgrades:
    ld a,[mode]
    ld [sCourtFrom],a
    ld a,[sEquipped]
    and a
    jr z,.first
    dec a
.first:
    ld [cursor],a
    ld a,POWERS
    ld [mode],a
    xor a
    ld [confirmGuard],a
    jp makeCard

; One press buys one level. The first power is equipped automatically.
; Later purchases never unequip the current power. Start switches for free.
editPowers:
    ld a,[input_pressed]
    bit 5,a
    jr nz,.back
    cp $80
    jr z,.equip
    cp A_PRESS
    jr z,.buy
    ld hl,cursor
    ld c,2
    call MovePause
    ret nc
    jr .update
.back:
    ld a,[sCourtFrom]
    and a
    jp z,ArcadeMap
    ld [mode],a
    ; Redraw the same loss/clear. Do not re-run completion or pay again.
    call makeCard
    xor a
    ldh [hBackGuard],a
    ret
.buy:
    call .selected
    ld a,[hl]
    cp 2
    jp nc,LockedSound
    ld a,[sCourtLeft]
    and a
    jp z,LockedSound
    dec a
    ld [sCourtLeft],a
    inc [hl]
    ld a,[sEquipped]
    and a
    jr nz,.save
    jr .wear
.equip:
    call .selected
    ld a,[hl]
    and a
    jp z,LockedSound
.wear:
    ld a,[cursor]
    inc a
    ld [sEquipped],a
.save:
    ; Browsing, confirming the same power and buying a bench level
    ; leave the entrance intact. Any change to the active build starts
    ; a fresh attempt, even if the player then changes back.
    ld a,[savedDuel]
    and a
    jr z,.write
    ld a,[sEquipped]
    dec a
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    ld a,[hl]
    ld hl,upgrades
    add hl,de
    cp [hl]
    jr z,.write
    xor a
    ld [savedDuel],a
.write:
    ld a,[sOwned+2]
    swap a
    ld b,a
    ld a,[sOwned+1]
    add a
    add a
    or b
    ld b,a
    ld a,[sOwned]
    or b
    ld [sArena+P_LEVELS],a
    ld a,[sEquipped]
    ld [sArena+P_EQUIP],a
    call CommitProfile
.update:
    call click
    jp makeCard
.selected:
    ld a,[cursor]
    ld e,a
    ld d,0
    ld hl,sOwned
    add hl,de
    ret

finishWave:
    ld hl,sArena+P_SKILL
    ld a,[bestChain]
    call ImproveSkill
    inc l
    ld a,[wave]
    cp DOZER
    jr c,.friend
    ld a,[heart]
    ; Retain the save format's full-health marker, including on
    ; cartridges with a three-out-of-four record from a prior build.
    cp HEARTS
    jr nz,.record
    ld a,4
.record:
    call ImproveSkill
.friend:
    inc l
    ld a,[bossBite]
    call ImproveSkill
    ld hl,score
    ld de,best
    call CompleteStage
    ld a,[sCourtEarned]
    push af
    call ReadUpgrades
    pop bc
    ld a,[sCourtEarned]
    sub b
    ld [sCourtGain],a
    ret
