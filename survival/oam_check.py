"""Separate debugger observation on two legal controller routes.

Game.step ends at a PyBoy frame boundary partway through simulating the
next tick. Compare actors and physical OAM immediately after the ROM has
transferred the complete display list, before it reads the new D-pad.
Observe raw damage separately to verify the shield and star multipliers.
The uninstrumented cold-boot playthrough remains in check.py.
"""

import json
from hashlib import sha256

from check import (BUILD, CLEAR, PLAY, ROM, SYMS, WON, Game, boss_order, check_hunter,
                   check_mongo, check_oam, sweep)
from corner_check import observe_rush
from dock_check import enter


def inspect_cues(g, report):
    count = g("cueCount")
    assert count <= 3 and bool(g("storedEnd")) == bool(count)
    start = SYMS["cueMap"]
    # Three cells are reserved for runners and marked entrances.
    cells = {256*g.mem[i] + g.mem[i+1] for i in range(start, start+2*count, 2)}
    if count:
        assert g("cueTile") in (242, 244)
        if g("runnerWind") or g("runnerGate"):
            assert g("wave") in (4, 6, 7, 8) and count in (2, 3)
            report["runners"] += 1
        else:
            assert g("wave") in (1, 6, 7, 8) and count == 3
            report["flank"] += 1
        tile = g("cueTile") + bool(g("time") & 8)
        for address in cells:
            assert 0x9820 <= address < 0x9a20
            assert g.mem[address] == tile and g.mem[1, address] == 5
    # Hazard cues can temporarily cover a heart. Both layers must
    # return when the cue or the heart goes away.
    heart = int.from_bytes(g.mem[SYMS["heartCell"]:SYMS["heartCell"]+2], "big") if g("heartSlot") else 0
    if heart and heart not in cells:
        assert (g.mem[heart], g.mem[1, heart]) == (26, 4)
    # No stale warnings or stray gold attributes on the next visible map.
    for address in g.previous_cues - cells - {heart}:
        assert not 240 <= g.mem[address] <= 245
        assert g.mem[1, address] == g.mem[SYMS["floorColors"]+address-0x9800]
    g.previous_cues = cells
    bar = g.mem[0x9a20:0x9a34]
    if g("restTicks"):
        assert not count and not g("boss")
        assert not any(g.mem[SYMS["enemies"]:SYMS["boss"]:8])
        return
    xp = g("xp")
    assert xp < 6 and bar[14:] == [111]*xp + [102]*(6-xp), (xp, bar)
    colors = g.mem[1, 0x9a20:0x9a34]
    assert colors == [5]+[6]*4+[3, 5]+[7]*4+[5]*3+[6]*6, (g.frame, g("wave"), g("bout"), colors)
    assert bar[5] == 0
    hp = g("heart")
    assert 1 <= hp <= 3 and g.mem[0x9800:0x9803] == [26]*hp + [27]*(3-hp)
    if not (g("wave") == 7 and g("boss")):
        assert not g.mem[0x9803]
    if not g("novaWait"):
        assert bytes(bar[7:11]) == b"NOVA"
    if not g("dashWait"):
        assert bytes(bar[1:5]) == b"DASH"
    boost = (106 if g("noLoot") else 246) if g("surge") else 0
    if g("chainTime"):
        n = g("chainSize")
        assert n >= 2
        report["chains"] += 1
        if xp == 5:
            report["last_gem"] += 1
    if not g("boss") and not g("bossDown"):
        place = [48+g("bout"), 47, 48+g("boutCount")]
        assert g.mem[0x9804:0x9809] == place + [0, 0]
        kind = g("objective")
        value = g("remaining" if kind else "seconds")
        word = (b"SURVIVE ", b"DEFEAT  ", b"HUNT  " + bytes([61]) + b" ")[kind]
        assert bytes(g.mem[0x9809:0x9811]) == word
        amount = f"{value:2}".encode().replace(b" ", b"\0")
        assert bytes(g.mem[0x9811:0x9814]) == amount + (b" " if kind else b"S")
        if kind == 2 and g("enemies"):
            x, y = g.mem[SYMS["enemies"]+1:SYMS["enemies"]+3]
            objects = list(zip(*[iter(g.mem[0xfe00:0xfea0])]*4))
            assert (y + (20 if y < 20 else 4), x+4, 61, 1) in objects
    expected = [0, boost, 0]
    if g("chainTime"):
        expected = [38, *str(n).encode()][-2:] + [boost]
    assert bar[11:14] == expected, (g.frame, g("chainTime"), boost, bar)
    for offset, ready_tile, wait in ((0, 96, "dashWait"), (6, 97, "novaWait")):
        expected = ready_tile + (13 if g(wait) else 0)
        if offset == 0 and not g(wait) and g("dashBuffer"):
            expected = 35
        assert bar[offset] == expected


def behind_keeper(g, x, y):
    face = g("guardFace")
    delta = (g("px")-x, g("py")-y)[face//2]
    return delta > 0 if face & 1 else delta < 0


def verify_impact(g):
    if g.pending is not None:
        assert (g("boss"), g("shieldCarry")) == g.pending, (g.frame, g.pending)
        g.pending = None


def before_hit(g):
    # Observe raw power before the calculation. Verify before the next
    # hit or display, even when multiple attacks land on a single tick.
    verify_impact(g)
    regs = g.gb.register_file
    if regs.HL != SYMS["boss"]:
        return
    x, y = g.mem[regs.HL+1:regs.HL+3]
    stage, phase = g("wave")+1, g("bossState")
    power, carry = regs.A, g("shieldCarry")
    if stage == 6 and not behind_keeper(g, x, y):
        power, carry = divmod(power + carry, 2)
        g.shield_hits += 1
    elif phase == 3:
        power *= 3 if stage == 8 else 2
        g.star_hits.add(stage)
    elif stage == 8 and phase:
        assert power != 1, "auto-cast penetrated the closed visor"
    g.pending = max(0, g("boss")-power), carry


def inspect_boss(g, x, y, raw, slot):
    phase = g("bossState")
    if g("wave") == 8:
        check_hunter(g, g.mem, raw)
    else:
        observe_rush(g, x, y, raw, slot)
    cue = {2: b" DOZER ", 5: b" KEEPER", 7: b"CHAMPION", 8: b"  VRAH "}[g("wave")]
    if g("wave") == 5:
        face = g("guardFace")
        behind = behind_keeper(g, x, y)
        if phase == 3:
            expected = 246 if behind else (39, 40, 41, 44)[face]
        else:
            expected = 37 if behind else 34
        assert g.mem[0x9804] == expected, (g.frame, face, expected)
    assert bytes(g.mem[0x9814-len(cue):0x9814]) == cue, (g.frame, phase, cue)
    # Ordinary points stop at the bell, including pickups and chains.
    if not g.dueling:
        g.entry = g.decimal("score")
        g.dueling = True
    assert g.decimal("score") == g.entry and 2 <= g("bossPrize") <= {2: 9, 5: 9, 7: 13, 8: 19}[g("wave")]


def inspect(g):
    verify_impact(g)
    if g("mode") != PLAY:
        return
    assert g.mem[0xff40] == 0x93
    if g("restTicks") and g("restTicks") < 78:
        assert not g("tileCount")
    start, end = SYMS["enemies"], SYMS["boss"]
    foes = g.mem[start:end]
    poses = ((11, 18, 252), (12, 19, 76, 253), (14, 15, 77, 254), (22, 25, 26, 27),
             (200, 201, 202, 203))
    expected = [(foes[i+1]+4, foes[i+2]+12, poses[foes[i+3]])
                for i in range(0, end-start, 8) if foes[i]]
    raw = g.mem[0xfe00:0xfea0]
    count, line = check_oam(raw, False)
    check_mongo(g, g.mem, raw)
    if g("boss"):
        raw = boss_order(raw)
        x, y = g.mem[end+1], g.mem[end+2]+8
        first = raw[18] & ~3
        if g("wave") == 2:
            assert 28 <= first < 44
        elif g("wave") == 7:
            assert 44 <= first < 60
            icon = [37, 34, 34, 247, 34][g("bossState")]
            assert g.mem[0x9803] == icon, (g.frame, g("bossState"), g.mem[0x9803])
            if g("bossState"):
                assert first == (56 if g("bossState") == 3 else 52)
        elif g("wave") == 5:
            assert 60 <= first < 76 or 104 <= first < 136
        else:
            assert g("wave") == 8 and not expected
        slot = 4*(4 + (9 if g("wave") == 8 else 4) + len(expected))
        inspect_boss(g, x, y-8, raw, slot)
        if g("bossState") == 3:
            assert raw[slot+2] == 23 and raw[slot+3] == 12 + bool(g("time") & 8), (
                g.frame, x, y, g("guardFace"))
        if g("wave") != 8:  # check_hunter verifies the larger silhouette
            flip = bool(raw[19] & 32)
            expected[:0] = [(x+dx, y+dy, (first+(j^flip),)) for j, (dx, dy)
                            in enumerate(((0, 0), (8, 0), (0, 8), (8, 8)))]
    else:
        g.dueling = False
    assert (raw[1], raw[0]) == (g("px"), g("py")+8)
    for i, (x, y, allowed) in enumerate(expected, 4):
        oy, ox, tile, attr = raw[4*i:4*i+4]
        assert (x, y) == (ox, oy) and tile in allowed, (g.frame, i, tile)
        assert bool(attr & 8) == (tile < 200 or tile > 203)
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
    if g("boss") and g("bossState") == 1:
        report["locks"] += 1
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
    report["enemies"] = max(report["enemies"], sum(bool(foes[i]) for i in range(0, len(foes), 8)) + bool(g("boss")))
    report["objects"] = max(report["objects"], count)
    report["line"] = max(report["line"], line)


def observe(triplicate):
    with Game(ROM) as g:
        g.observed = {}
        g.locks, g.active = [], None
        g.pending, g.shield_hits, g.star_hits = None, 0, set()
        g.arrivals, g.glints = set(), 0
        g.previous_cues = set()
        # PyBoy can swallow exceptions raised inside Cython hooks. Reraise
        # outside the hook so even a single bad update fails the check.
        failures = []

        def guarded(callback):
            if not failures:
                try:
                    callback(g)
                except Exception as failure:
                    failures.append(failure)

        g.gb.hook_register(2, SYMS["input_update"], guarded, inspect)
        g.gb.hook_register(2, SYMS["damage"], guarded, before_hit)
        if triplicate:
            enter(g, 1, 1)
            sweep(g)
            g.choose(2)
            sweep(g)
            g.advance()
            sweep(g, favor=1)
            g.choose(2)
            sweep(g, step=7, turn=1, favor=1)
            g.advance()
            sweep(g)
            g.advance()
            sweep(g)
        else:
            g.play(0, sum(frames for frames, _ in CLEAR))
        if failures:
            raise failures[0]
        assert g("mode") == WON and g("mongo") == 2
        assert g.shield_hits and g.star_hits == {3, 6, 8, 9}, (g.shield_hits, g.star_hits)
        assert {lock["rush"] for lock in g.locks} == {1, 2, 3}
        assert g.arrivals == {0, 1, 2} and g.glints
        assert g.observed[4]["ticks"] > 34*60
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
                  mixed=observe(False), triplicate=observe(True))
    (BUILD / "visibility.json").write_text(json.dumps(report, indent=2)+"\n")
    print("All live enemies represented in physical OAM at the expected coordinates.")
    print("Monitored updates", sum(v["ticks"] for key in ("mixed", "triplicate")
                                   for v in report[key].values()))
