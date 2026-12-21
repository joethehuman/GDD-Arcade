"""Reproduce the survival playtests on the cartridge with only joypad input.

Usage from the source checkout:
    python survival/check.py [--rom PATH] [--variants]

RGBDS symbols are used only for observation. The recorded tape plays
without them and contains the duration and complete held set of each segment.
"""

import argparse
import hashlib
import json
import math
from pathlib import Path
from io import BytesIO

from pyboy import PyBoy


ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build" / "survival"
SOURCE = ROOT / "survival"
ROM = BUILD / "arcade-survival.gbc"
CLEAR = json.loads((SOURCE / "clear.json").read_text())
GREEN_CARD = 2113
READY, PLAY, CHOOSE, DEAD, WON, PAUSED, NEXT, VICTORY, POWERS, FAVOR = range(10)
SYMS = {
    name: int(location.split(":")[1], 16)
    for line in (BUILD / "game.sym").read_text().splitlines()
    if line and not line.startswith(";")
    for location, name in [line.split()]
}


class Game:
    def __init__(self, path, sound=False):
        self.gb = PyBoy(BytesIO(path.read_bytes()), window="null", sound_emulated=sound, log_level="ERROR")
        self.gb.set_emulation_speed(0)
        self.mem = self.gb.memory
        self.held = set()
        self.frame = 0
        self.sound = sound

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.gb.stop(save=False)

    def __call__(self, name):
        return self.mem[SYMS[name]]

    def decimal(self, name):
        addr = SYMS[name]
        width = 3 if name in ("score", "best", "banked") else 2
        return int(bytes(reversed(self.mem[addr:addr+width])).hex())

    def step(self, frames=1, keys=(), render=False):
        buttons = set(keys.split() if isinstance(keys, str) else keys)
        for key in sorted(self.held - buttons):
            self.gb.button_release(key)
        for key in sorted(buttons - self.held):
            self.gb.button_press(key)
        self.held = buttons
        self.gb.tick(frames, render, self.sound)
        self.frame += frames

    def play(self, start, end):
        at = 0
        for count, keys in CLEAR:
            duration = min(at + count, end) - max(start, at)
            if duration > 0:
                self.step(duration, keys)
            at += count
            if at >= end:
                break

    def mongo_choice(self):
        assert self("mode") == CHOOSE
        row = 0x9c00 + 9*32 + 4
        label = b"THREE MONGOS  " if self("mongo") else b"ORBIT AND BITE"
        assert bytes(self.mem[0, row:row+14]) == label

    def choose(self, index):
        assert self("mode") == CHOOSE
        before = [self(key) for key in ("rapid", "mongo", "impact")]
        assert before[index] < 2 and before[self("cursor")] < 2
        self.step(86)
        self.mongo_choice()
        self.step(4, ("", "down", "up")[(index-self("cursor")) % 3])
        self.step(45)
        assert self("cursor") == index
        # Preserve the short taps from the four-wave regression.
        quick = self("wave") <= 1
        self.step(2 if quick else 3, "a")
        self.step(1 if quick else 3)
        assert self("mode") == PLAY
        before[index] += 1
        assert before == [self(key) for key in ("rapid", "mongo", "impact")]

    def advance(self):
        assert self("mode") == NEXT
        self.step(32)
        self.step(3, "a")
        self.step(3)
        assert self("mode") == PLAY


def boss_order(raw):
    """Return the actor list with any foreground Mongo after the boss and signals."""
    if raw[16] and raw[18] in (142, 143) and raw[19] & 15 == 11:
        return raw[:16] + raw[20:] + raw[16:20]
    return raw


def check_oam(items, hit):
    assert items[0] and items[4] and items[8] and items[12]
    # Physical OAM counts even an object with X outside the display.
    rows = sorted(y for y in items[::4] if 8 < y < 160)
    peak = first = 0
    for index, y in enumerate(rows):
        while y - rows[first] >= 8:
            first += 1
        peak = max(peak, index - first + 1)
    assert peak <= 10
    if hit:
        # Reconstruct displayed centers from OBJ coordinates, independently
        # of the game's internal positions. Donut is a four-object square.
        items = boss_order(items)
        x, y = items[1], items[0] - 8
        touching = []
        for i in range(16, 160, 4):
            sy, sx, tile, flags = items[i:i+4]
            if not sy:
                continue
            if flags & 8:
                if i == 16 and (28 <= tile < 76 or 104 <= tile < 136):
                    dx, dy, reach, limit = x-sx, y-sy+8, 11, 18
                elif tile in (11, 12, 14, 15, 18, 19, 22, 25, 26, 27, 76, 77, 252, 253, 254):
                    dx, dy, reach, limit = x-sx+4, y-sy+12, 7, 11
                else:
                    continue
            elif i == 16 and 128 <= tile < 200:
                pose, offset = divmod(tile-128, 9)
                assert not offset
                if pose in (3, 5):  # air and open shell
                    continue
                dx, dy = x-sx-4, y-sy+4
                reach, limit = (18, 28) if pose == 4 else (11, 18)
            elif tile in (200, 201, 202, 203, 206):  # Quill or live thorn
                dx, dy, reach, limit = x-sx+4, y-sy+12, 7, 11
            else:
                continue
            if max(abs(dx), abs(dy)) < reach and abs(dx) + abs(dy) < limit:
                touching.append((tile, dx, dy))
        assert touching, "Lost HP with no visible contact"
    return len(rows), peak


def check_mongo(read, mem, raw):
    """Independently reconstruct the orbit and match both hit centers and hardware objects."""
    rank, t = read("mongo"), read("time")
    cx, cy = read("px"), read("py")
    if rank == 2:
        cx, cy = min(136, max(24, cx)), min(111, max(32, cy))
        assert not mem[SYMS["spark"]+12]
    expected = []
    for j, phase in enumerate(((), (0,), (0, 21, -21))[rank]):
        angle = math.tau * ((t+phase) % 64) / 64
        x = cx + round(20*math.cos(angle))
        y = cy + round(20*math.sin(angle))
        p = SYMS["pals"] + 2*j
        assert mem[p:p+2] == [x % 256, y % 256]
        if rank == 2:
            assert 4 <= x <= 156 and 12 <= y <= 131
        if 0 <= x < 160 and 12 <= y < 132:
            expected.append((y+12, x+4, 142+bool(t & 4), 11+32*(y > cy)))
    actual = [(y, x, tile, flags) for y, x, tile, flags in zip(*[iter(raw)]*4)
              if y and (tile in (142, 143) if flags & 8 else tile in (63, 64))]
    assert sorted(actual) == sorted(expected), (rank, t, actual, expected)
    if rank == 2 and read("boss"):
        x, y = mem[SYMS["boss"]+1:SYMS["boss"]+3]
        ordered = boss_order(raw)
        start = 52 if read("wave") == 8 else 32
        hazards = (11, 18, 252, 12, 19, 76, 253, 14, 15, 77, 254, 22, 25, 26, 27)
        others = [(oy, ox) for oy, ox, n, f in zip(*[iter(ordered[start:])]*4)
                  if oy and ((f & 8 and n in hazards + (0, 1, 13, 16, 17, 8, 23))
                             or (not f & 8 and n in (36, 204, 205, 206, 207)))]
        for obj in expected:
            close = max(abs(obj[1]-4-x), abs(obj[0]-12-y)) <= 8
            clear = all(max(abs(obj[1]-ox), abs(obj[0]-oy)) >= 8 for oy, ox in others)
            assert (tuple(raw[16:20]) == obj) == (close and clear)


def check_hunter(read, mem, raw):
    """Every tile and threat must survive OAM arbitration at its actual position."""
    assert not any(mem[SYMS["enemies"]:SYMS["boss"]:8])
    state, pose = read("bossState"), read("hunterPose")
    assert pose in ((0, 1), (2,), (3,), (5,), (6,), (4,), (0, 1), (7,))[state]
    x, y = mem[SYMS["boss"]+1:SYMS["boss"]+3]
    assert 16 <= x <= 144 and 20 <= y <= 120
    assert bytes(mem[0x980d:0x9814]) == b"  VRAH "
    assert mem[0x9804] == (246 if state == 3 else 37)
    filled = (read("boss")*64+159)//160
    assert mem[0x9805:0x980d] == [112 + min(8, max(0, filled-i)) for i in range(0, 64, 8)]
    for i in range(9):
        sy, sx, tile, flags = raw[16+4*i:20+4*i]
        assert (sy, sx, tile) == (y+4+8*(i//3), x-4+8*(i%3), 128+pose*9+i)
        assert flags in (2, 4, 5)
        if i in (0, 2, 3, 5):
            assert (flags == 4) == (read("hunterEcho") == 1)
    if state in (1, 2, 5):
        ax, ay = read("aimX"), read("aimY")
        if state == 5:
            assert (x, y) == (ax, ay)
        fixed = read("aimFixed")
        for i in range(4):
            left, top = i & 1, i >> 1
            expected = [ay+24*top, ax-8+24*left, 204+fixed, (4 if fixed else 7)+32*i]
            assert raw[52+4*i:56+4*i] == expected, (ax, ay, raw[52:68], expected)
    if state in (4, 7):
        slot = 52
        for base in range(SYMS["thorns"], SYMS["thorns"]+24, 8):
            if mem[base]:
                tile, ramp = (207, 5) if state == 4 else (206, 4)
                assert raw[slot:slot+4] == [mem[base+2]+12, mem[base+1]+4, tile, ramp]
                slot += 4
    if state == 3:
        assert raw[54] == 23 and raw[55] in (12, 13)


def clear_run(path):
    events = []
    peak_count = peak_line = latest = hits = 0
    timer = previous_hp = None
    mode = READY
    dozer = sound = False
    with Game(path, sound=True) as g:
        for count, keys in CLEAR:
            for _ in range(count):
                g.step(1, keys, True)
                if g.frame < 180:
                    continue
                if mode != g("mode"):
                    mode = g("mode")
                    events.append((g.frame, mode, g("wave") + 1, g.decimal("score") * 10))
                    previous_hp = timer = None
                if mode != PLAY:
                    continue
                if timer is not None:
                    assert (g("time") - timer) % 256 == 1, ("missed update", g.frame)
                timer = g("time")
                if g("lastLine") < 144:
                    latest = max(latest, g("lastLine"))
                if g("boss"):
                    dozer = True
                sound |= bool(g.gb.sound.ndarray.any())
                if g.mem[0xff40] == 0x93:
                    hit = previous_hp is not None and g("heart") < previous_hp
                    hits += hit
                    previous_hp = g("heart")
                    objects, line = check_oam(g.mem[0xfe00:0xfea0], hit)
                    peak_count, peak_line = max(peak_count, objects), max(peak_line, line)
                    assert g.gb.screen.image.size == (160, 144)
        assert events == [
            (222, 1, 1, 0), (2113, 2, 1, 5500), (2287, 1, 2, 5500),
            (5181, 2, 2, 13610), (5360, 1, 3, 13610), (8163, 7, 3, 21640),
            (8190, 6, 3, 22940), (8240, 1, 4, 22940), (10410, 9, 4, 28030),
            (10466, 1, 4, 28030), (12077, 2, 4, 33850), (12257, 1, 5, 33850),
            (14624, 9, 5, 39400), (14681, 1, 5, 39400), (16675, 6, 5, 47200),
            (16747, 1, 6, 47200), (18769, 9, 6, 52120), (18829, 1, 6, 52120),
            (20850, 7, 6, 56530), (20877, 2, 6, 57730), (21025, 1, 7, 57730),
            (23297, 9, 7, 62910), (23350, 1, 7, 62910), (26953, 6, 7, 74390),
            (27027, 1, 8, 74390), (28802, 9, 8, 78010), (28857, 1, 8, 78010),
            (32710, 7, 8, 92050), (32737, 6, 8, 93250), (32787, 1, 9, 93250),
            (34313, 9, 9, 96680), (34373, 1, 9, 96680), (37811, 7, 9, 113260),
            (37838, 4, 9, 114560),
        ], events
        assert dozer and sound and hits == 11 and g("heart") == 2, hits
        assert g.decimal("stars") == 1635 and g("bestChain") == 6
        assert (g("rapid"), g("mongo"), g("impact")) == (1, 2, 1)
        print(f"{g.frame} frames, {events}")
        print(f"OAM {peak_count}/40, scanline {peak_line}/10, latest active LY {latest}, {hits} contacts")
        g.step(3, "a")
        g.step(3)
        assert g("mode") == PLAY and g("wave") == 0 and g.decimal("score") == 0
        assert g.decimal("best") == 11456 and not any(g(n) for n in ("rapid", "mongo", "impact"))


def controls(path):
    with Game(path) as g:
        g.step(350)
        assert g("mode") == READY and g("time") == 0
        g.step(3, "a")
        g.step(4)
        for keys, dx, dy in (("left", -11, 0), ("right", 11, 0), ("up", 0, -11),
                             ("down", 0, 11), ("left up", -8, -8), ("right down", 8, 8),
                             ("left down", -8, 8), ("right up", 8, -8)):
            x, y = g("px"), g("py")
            g.step(8, keys)
            g.step(2)
            assert (g("px") - x, g("py") - y) == (dx, dy), keys
        g.step(8, "right a")
        g.step(3)
        assert g("px") == 112 and 0 < g("dashWait") < 64
        g.step(5, "a b")
        g.step(2)
        assert g("px") == 112 and 0 < g("novaWait") < 240
        g.step(3, "start")
        g.step(3)
        assert g("mode") == PAUSED
        snapshot = [g(k) for k in ("time", "heart", "px", "py", "dashWait", "novaWait")]
        g.step(90, "right b")
        assert [g(k) for k in ("time", "heart", "px", "py", "dashWait", "novaWait")] == snapshot
        g.step(3, "start")
        g.step(2)
        assert g("mode") == PLAY

    with Game(path) as g:
        g.step(220)
        g.step(3, "a")
        while g("mode") == PLAY and g.frame < 2600:
            g.step()
        assert g("mode") == DEAD and g.decimal("stars") == 0
        g.step(12, "b")
        g.step(2)
        assert g("mode") == DEAD  # A late Nova must not discard the run.
        g.step(3, "a")
        g.step(2)
        assert g("mode") == PLAY and g("heart") == 3 and g.decimal("score") == 0

    with Game(path) as g:
        g.play(0, GREEN_CARD)
        g.step(3, "down a")
        g.step(2)
        assert g("mode") == CHOOSE and g("cursor") == 0
        g.choose(1)
        while g("mode") == PLAY and g.frame < 5600:
            g.step()
        assert g("mode") == DEAD and g("wave") == 1
        record = g.decimal("best")
        g.step(34, "right")
        g.step(9, "right b")
        g.step(2)
        assert g("mode") == DEAD and g("wave") == 1 and g("mongo") == 1
        g.step(3, "a")
        g.step(2)
        assert g("wave") == 1 and g("heart") == 3 and g("mongo") == 1
        assert g.decimal("score") == 550 and g.decimal("stars") == 66
        assert g.decimal("best") == record
        g.step(3600)
        g.step(3, "b")
        g.step(2)
        assert g("mode") == DEAD and g("wave") == 1 and g("mongo") == 1
        g.step(3, "select")
        g.step(48)
        assert g("mode") == READY
        g.step(3, "a")
        g.step(2)
        assert g("wave") == 0 and g("mongo") == 0 and g.decimal("score") == 0
        assert g.decimal("best") == record
    print("Ready, eight directions, cooldowns, pause, idle, guards, retry and best score passed")


def choose_favor(g, choice=3):
    g.step(22)
    for _ in range(choice-1):
        g.step(3, "down")
        g.step(12)
    g.step(3, "a")
    g.step(4)
    assert g("mode") == PLAY and g("favor") == choice


def sweep(g, step=9, turn=0, favor=3):
    """Follow crystals, saving Nova for a cluster or a nearby threat."""
    elapsed = 0
    while g("mode") in (PLAY, FAVOR) and elapsed < 15000:
        if g("mode") == FAVOR:
            choose_favor(g, favor)
            elapsed += 29 + 15*(favor-1)
            continue
        x, y = g("px"), g("py")
        addr = SYMS["drops"]
        cells = g.mem[addr:addr + 128]
        targets = [(abs(px-x) + abs(py-y), px, py)
                   for n, px, py in zip(cells[::4], cells[1::4], cells[2::4]) if n]
        if targets:
            _, px, py = min(targets)
            keys = ("right " if px-x > 3 else "left " if x-px > 3 else "")
            keys += ("down" if py-y > 3 else "up" if y-py > 3 else "")
        elif elapsed < 34:
            keys = ("left up", "right down", "left", "down", "right", "up")[turn]
        else:
            t = (elapsed-34+turn*22) % 196
            keys = "right" if t < 55 else "down" if t < 98 else "left" if t < 153 else "up"
        foes = g.mem[SYMS["enemies"]:SYMS["boss"]+8]
        distances = []
        for hp, fx, fy in zip(foes[::8], foes[1::8], foes[2::8]):
            if hp:
                dx, dy = abs(fx-x), abs(fy-y)
                distances.append(max(dx, dy)+min(dx, dy)/2)
        near = min(distances, default=160) < 19
        crowd = sum(d < 38 for d in distances)
        if not g("novaWait") and (near or crowd >= 2 or (g("xp") >= 4 and crowd)):
            keys += " b"
        elif keys and not g("dashWait") and ((near and not g("invincible")) or
                                             (targets and targets[0][0] > 30 and g("impact"))):
            keys += " a"
        g.step(step, keys)
        elapsed += step
    g.step(37)
    assert g("mode") in (DEAD, CHOOSE, NEXT, WON)


def passive(path):
    for keys in ("up", "down", "left", "right", "up left", "up right", "down left", "down right"):
        with Game(path) as g:
            g.step(220)
            g.step(3, "a")
            g.step(2500, keys)
            assert g("mode") == DEAD, keys
    # Fast Cast once made camping a corner viable through Feeding Time.
    with Game(path) as g:
        g.play(0, GREEN_CARD+38)
        g.choose(0)
        for keys in ("up left", "up right", "down left", "down right"):
            g.step(4000, keys)
            assert g("mode") == DEAD, keys
            g.step(3, "a")
            g.step(3)
            assert g("mode") == PLAY
    # Test both opening stages with and without a stationary player
    # triggering Nova each time its cooldown ends.
    for power in (None, 0, 1, 2):
        for use_nova in (False, True):
            with Game(path) as g:
                if power is None:
                    g.step(220)
                    g.step(2, "a")
                    g.step(2)
                else:
                    g.play(0, GREEN_CARD+38)
                    g.choose(power)
                for elapsed in range(0, 3600, 5):
                    if g("mode") != PLAY:
                        break
                    cast = use_nova and not g("restTicks") and not g("novaWait")
                    g.step(5, "b" if cast else "")
                assert g("mode") == DEAD, (power, use_nova)
    print("Holding one direction and stationary Nova checks passed")


def no_final_xp(path):
    tape = json.loads((SOURCE / "no-wave3-xp.json").read_text())
    with Game(path) as g:
        for count, keys in tape:
            g.step(count, keys)
            assert g("mode") != DEAD
            # The stage index changes before the new arena is ready.
            if g("wave") == 2 and g("mode") in (PLAY, NEXT):
                assert g.decimal("stars") == 184 and not g("surge")
        g.step(38)
        assert g("mode") == NEXT and g.decimal("score") == 2091
        assert g("heart") == 1 and g("rapid") == 0 and g("mongo") == 2
    print("Dozer defeated without collecting any crystals in wave three")


def fast_cast(path):
    """Replay a frozen collector trace. Observe all four bosses and wave awards."""
    tape = json.loads((SOURCE / "fast-cast.json").read_text())
    settled = []
    bosses = set()
    mode = READY
    with Game(path, sound=True) as g:
        for count, keys in tape:
            for _ in range(count):
                g.step(1, keys, True)
                if g.frame < 180:
                    continue
                assert g("mode") != DEAD
                if g("boss"):
                    bosses.add(g("wave")+1)
                if g("mode") != mode:
                    mode = g("mode")
                    if mode in (CHOOSE, NEXT, WON):
                        settled.append((g.frame, g("wave")+1, g.decimal("score")*10))
        assert settled == [
            (2113, 1, 5500), (5116, 2, 13410), (7782, 3, 23610),
            (11596, 4, 34190), (16163, 5, 46830), (20030, 6, 58050),
            (26122, 7, 73900), (32008, 8, 92720), (37019, 9, 114560),
        ], settled
        assert bosses == {3, 6, 8, 9} and mode == WON and g("heart") == 3
        assert (g("rapid"), g("mongo"), g("impact")) == (2, 0, 2)
        assert g.decimal("stars") == 1525 and g("bestChain") == 6
        assert g.decimal("best") == 11456
        print(f"Fast Cast II and Dash Blast II in {g.frame} frames, {settled}")
        # The direct cartridge can return to the Green Room without the
        # collection launcher. Restore the original upper scenery window.
        assert bytes(g.mem[0, 0x8800:0x8f00]) == (BUILD / "grounds.bin").read_bytes()
        g.step(36)
        g.step(3, "a")
        g.step(15)
        assert g("mode") == PLAY and g("wave") == 0 and g("bout") == 1
        assert g("heart") == 3 and not g.decimal("score") and g.decimal("best") == 11456
        assert bytes(g.mem[0, 0x8800:0x8f00]) == (BUILD / "tiles.bin").read_bytes()[128*16:240*16]


def variants(path):
    for first in range(3):
        for second in range(3):
            with Game(path) as g:
                g.play(0, GREEN_CARD+38)
                g.choose(first)
                sweep(g)
                g.choose(second)
                sweep(g)
                assert g("mode") == NEXT, (first, second)
                g.advance()
                sweep(g)
                assert g("mode") == CHOOSE, (first, second)
                g.mongo_choice()
                print(f"Upgrades {first}/{second} cleared the Dock with {g('heart')} HP")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--rom", type=Path, default=ROM)
    parser.add_argument("--variants", action="store_true")
    args = parser.parse_args()
    data = args.rom.read_bytes()
    assert data[0x143] == 0xc0 and data[0x147] == 0x19
    assert 0 <= data[0x148] <= 7 and len(data) == (32768 << data[0x148])
    assert data[0x14d] == (-25 - sum(data[0x134:0x14d])) % 256
    assert int.from_bytes(data[0x14e:0x150], "big") == (sum(data[:0x14e]) + sum(data[0x150:])) % 65536
    print(hashlib.sha256(data).hexdigest())
    clear_run(args.rom)
    controls(args.rom)
    if args.variants:
        fast_cast(args.rom)
        passive(args.rom)
        variants(args.rom)
        no_final_xp(args.rom)
    (BUILD / "clear.json").write_bytes((SOURCE / "clear.json").read_bytes())
