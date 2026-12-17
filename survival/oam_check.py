"""Separate debugger observation on two legal controller routes.

Game.step ends at a PyBoy frame boundary partway through simulating the
next tick. Compare actors and physical OAM immediately after the ROM has
transferred the complete display list, before it reads the new D-pad.
The uninstrumented cold-boot playthrough remains in check.py.
"""

import json
from hashlib import sha256

from check import BUILD, CLEAR, PLAY, ROM, SYMS, WON, Game, check_oam, sweep
from dock_check import enter


def inspect_cues(g, report):
    count = g("cueCount")
    assert count <= 3 and bool(g("storedEnd")) == bool(count)
    start = SYMS["cueMap"]
    # Locks, runners and marked entrances all reuse the same three cells.
    cells = {256*g.mem[i] + g.mem[i+1] for i in range(start, start+2*count, 2)}
    if count:
        if g("cueTile") == 240:
            assert g("boss") and g("bossState") == 1
            report["locks"] += 1
        elif g("runnerWind") or g("runnerGate"):
            assert g("wave") in (4, 7) and count in (2, 3)
            report["runners"] += 1
        else:
            assert g("wave") in (6, 7, 8) and count == 3
            report["flank"] += 1
        tile = g("cueTile") + bool(g("time") & 8)
        for address in cells:
            assert 0x9820 <= address < 0x9a20
            assert g.mem[address] == tile and g.mem[1, address] == 5
    # No stale warnings or stray gold attributes on the next visible map.
    for address in g.previous_cues - cells:
        assert not 240 <= g.mem[address] <= 245
        assert g.mem[1, address] == g.mem[SYMS["floorColors"]+address-0x9800]
    g.previous_cues = cells
    bar = g.mem[0x9a20:0x9a34]
    xp = g("xp")
    assert xp < 6 and bar[14:] == [111]*xp + [102]*(6-xp), (xp, bar)
    assert g.mem[1, 0x9a20:0x9a34] == [6]*5+[0]+[7]*5+[5]*3+[6]*6
    assert bar[5] == 0
    if not g("boss"):
        score = str(g.decimal("score")*10).encode().rjust(7, b"\0")
        assert bytes(g.mem[0x980d:0x9814]) == score
    if not g("novaWait"):
        assert bytes(bar[7:11]) == b"NOVA"
    if not g("dashWait"):
        assert bytes(bar[1:5]) == b"DASH"
    boost = (106 if g("bossPrize") else 246) if g("surge") else 0
    if g("chainTime"):
        n = g("chainSize")
        assert n >= 2
        report["chains"] += 1
        if xp == 5:
            report["last_gem"] += 1
    if not g("boss") and not g("bossDown"):
        place = [38, *str(n).encode()] if g("chainTime") else [ord("S"), 49+g("wave")]
        assert g.mem[0x9804:0x9808] == [0]*(3-len(place)) + place + [0]
    expected = [0, boost, 0]
    if g("bossPrize") and g("chainTime"):
        expected = [38, *str(n).encode()][-2:] + [boost]
    assert bar[11:14] == expected, (g.frame, g("chainTime"), boost, bar)
    for offset, ready_tile, wait in ((0, 96, "dashWait"), (6, 97, "novaWait")):
        expected = ready_tile + (13 if g(wait) else 0)
        if offset == 0 and not g(wait) and g("dashBuffer"):
            expected = 35
        assert bar[offset] == expected


def inspect_boss(g, x, y, raw, slot):
    phase = g("bossState")
    if phase == 1:
        marks = g.mem[SYMS["marks"]:SYMS["marks"]+8]
        destination = (g("crashX"), g("crashY"))
        # The reticle indicates aim. Quarter marks span the trip to the
        # actual crash, even for a short shield rush or a diagonal exit.
        assert raw[slot+4:slot+6] == [marks[1]+12, marks[0]+4]
        for k, start in enumerate((x, y)):
            mid = (start + destination[k]) // 2
            assert marks[2+k::2] == [mid, (start+mid)//2, (mid+destination[k])//2]
        warning = 36 if g("wave") == 5 else 35
        if g("bossDelay") == warning:
            g.lock = (marks, destination)
            g.remaining = warning
        assert g.lock == (marks, destination) and g.remaining == g("bossDelay")
        g.remaining -= 1
    elif phase in (2, 3, 4):
        assert not g.remaining
        if phase != 2:
            assert (x, y) == g.lock[1]
    if phase == 0:
        cue = {2: b" DOZER ", 5: b" KEEPER", 8: b" CHAMP!"}[g("wave")]
    elif phase == 3:
        cue = b" HIT X3" if g("wave") == 8 else b" HIT X2"
    elif g("wave") == 8:
        cue = b" RUSH 2" if g("doubleCharge") else b" RUSH 1"
    else:
        cue = b" DODGE "
    if phase == 3 and g("wave") == 5:
        face = g("guardFace")
        delta = (g("px")-x, g("py")-y)[face//2]
        behind = delta > 0 if face & 1 else delta < 0
        if not behind:
            cue = b" BEHIND"
        expected = 246 if behind else (39, 40, 41, 44)[face]
        assert g.mem[0x9804] == expected, (g.frame, face, delta, expected)
    assert bytes(g.mem[0x980d:0x9814]) == cue, (g.frame, phase, cue)
    # Ordinary points stop at the bell, including pickups and chains.
    if not g.dueling:
        g.entry = g.decimal("score")
        g.dueling = True
    assert g.decimal("score") == g.entry and 2 <= g("bossPrize") <= 9


def inspect(g):
    if g("mode") != PLAY:
        return
    assert g.mem[0xff40] == 0x93
    start, end = SYMS["enemies"], SYMS["boss"]
    foes = g.mem[start:end]
    poses = ((11, 18, 252), (12, 19, 76, 253), (14, 15, 77, 254), (22, 25, 26, 27))
    expected = [(foes[i+1]+4, foes[i+2]+12, poses[foes[i+3]])
                for i in range(0, end-start, 8) if foes[i]]
    raw = g.mem[0xfe00:0xfea0]
    count, line = check_oam(raw, False)
    if g("boss"):
        x, y = g.mem[end+1], g.mem[end+2]+8
        first = raw[18] & ~3
        if g("wave") == 2:
            assert 28 <= first < 44
        elif g("wave") == 8:
            assert 44 <= first < 60
            icon = [37, 34, 34, 247, 34][g("bossState")]
            assert g.mem[0x9804] == icon, (g.frame, g("bossState"), g.mem[0x9804])
            if g("bossState"):
                assert first == (56 if g("bossState") == 3 else 52)
        else:
            assert g("wave") == 5 and (60 <= first < 76 or 104 <= first < 136)
        slot = 4*(4+4+len(expected))
        inspect_boss(g, x, y-8, raw, slot)
        if g("bossState") == 1:
            shield = [16, 12]
            if g("wave") == 8:
                shield = [36, 4] if g("doubleCharge") else [17, 12]
            assert raw[slot+2:slot+4] == shield and raw[slot+6] == 8
            assert g("cueCount") == 3 and g("cueTile") == 240
        if g("bossState") == 3:
            assert raw[slot+2] == 23 and raw[slot+3] == 12 + bool(g("time") & 8), (
                g.frame, x, y, g("guardFace"))
        flip = bool(raw[19] & 32)
        expected[:0] = [(x+dx, y+dy, (first+(j^flip),)) for j, (dx, dy)
                        in enumerate(((0, 0), (8, 0), (0, 8), (8, 8)))]
    else:
        g.dueling = False
    assert (raw[1], raw[0]) == (g("px"), g("py")+8)
    for i, (x, y, allowed) in enumerate(expected, 4):
        oy, ox, tile, attr = raw[4*i:4*i+4]
        assert (x, y) == (ox, oy) and tile in allowed and attr & 8, (g.frame, i, tile)
    wave = g("wave")+1
    report = g.observed.setdefault(wave, dict(ticks=0, enemies=0, objects=0, line=0,
                                             locks=0, runners=0, flank=0, chains=0, last_gem=0))
    if not report["ticks"]:
        # A drop can replace a cell in either bank without an attribute
        # update. Verify the copies in actual VRAM and the first floor.
        assert g.mem[1, 0x8140:0x8160] == g.mem[0, 0x8140:0x8160]
        for row in range(4):
            p = 0x9800 + (row+7)*32+8
            base = 144 + (wave-1)*8 + row*2
            assert g.mem[1, p:p+4] == [8, 8, 40, 40]
            assert g.mem[p:p+4] == [base, base+1, base+1, base]
    inspect_cues(g, report)
    # A fresh enemy has four more held frames after the first display.
    # The designated runner keeps its existing crouch and sprint.
    slot = 32 if g("boss") else 16
    for i in range(0, len(foes), 8):
        if foes[i]:
            left = g.mem[SYMS["entryTicks"] + i//8]
            assert left <= 4
            if left:
                assert foes[i+3] < 3 and raw[slot+2] == 252 + foes[i+3]
                g.arrivals.add(foes[i+3])
            slot += 4
    for n in range(0, 160, 4):
        if raw[n] and raw[n+2] == 255:
            assert 6 <= g("takenTicks") <= 8 and raw[n+1] == g("takenX")+4
            assert 24 <= raw[n] <= 143 and raw[n+3] == 13
            g.glints += 1
    # Bolts are drawn ahead of optional flourishes. Validate their
    # orientation tiles and positions on both crowded routes.
    base = SYMS["rockets"]
    live = sorted((g.mem[n+1]+4, g.mem[n+2]+12)
                  for n in range(base, base+12, 4) if g.mem[n])
    visible = sorted((raw[i+1], raw[i]) for i in range(0, 160, 4)
                     if raw[i] and raw[i+2] in (0, 1, 13))
    assert live == visible, (g.frame, wave, live, visible)
    report["ticks"] += 1
    report["enemies"] = max(report["enemies"], len(expected)-3*bool(g("boss")))
    report["objects"] = max(report["objects"], count)
    report["line"] = max(report["line"], line)


def observe(twins):
    with Game(ROM) as g:
        g.observed = {}
        g.arrivals, g.glints = set(), 0
        g.previous_cues = set()
        # PyBoy can swallow exceptions raised inside Cython hooks. Reraise
        # outside the hook so even a single bad update fails the check.
        failures = []

        def guarded(game):
            if not failures:
                try:
                    inspect(game)
                except Exception as failure:
                    failures.append(failure)

        g.gb.hook_register(2, SYMS["input_update"], guarded, g)
        if twins:
            enter(g, 1, 1)
            sweep(g, 5)
            g.choose(2)
            sweep(g, 5)
            g.advance()
            sweep(g, 5)
            g.choose(2)
            sweep(g, 11)  # let the pair pass in Pen Break
            g.advance()
            sweep(g, 5)
            g.advance()
            sweep(g, 5)
        else:
            g.play(0, sum(frames for frames, keys in CLEAR))
        if failures:
            raise failures[0]
        assert g("mode") == WON and g("mongo") == 2
        assert g.arrivals == {0, 1, 2} and g.glints
        assert g.observed[4]["ticks"] == 1320
        assert all(report["objects"] <= 40 and report["line"] <= 10
                   for report in g.observed.values())
        assert max(report["objects"] for report in g.observed.values()) >= 36
        # Exercise a live link number plus five lit gems in multiple
        # waves, including a late wave with the shorter Surge.
        busy = [w for w, row in g.observed.items() if row["last_gem"]]
        assert len(busy) >= 4 and any(w >= 8 for w in busy), busy
        return g.observed


if __name__ == "__main__":
    report = dict(sha256=sha256(ROM.read_bytes()).hexdigest(),
                  hand=observe(False), twins=observe(True))
    (BUILD / "visibility.json").write_text(json.dumps(report, indent=2)+"\n")
    print("All live enemies represented in physical OAM at the expected coordinates.")
    print("Monitored updates", sum(v["ticks"] for key in ("hand", "twins")
                                   for v in report[key].values()))
