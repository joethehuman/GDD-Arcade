"""Joypad-only Dungeon Crossing routes, checks and a cold-boot video replay.

Read the RGBDS symbols to aim at legal openings. Record the actual inputs,
then replay them in a fresh emulator. Nothing writes to emulator memory.
"""
import argparse
import hashlib
import itertools
import json
import math
from pathlib import Path

from pyboy import PyBoy

from tiles import STAGES, profile

PLAY, DEAD, BANKED, CLEAR, PAUSE = range(5)
BUILD = Path("build")
ROM = BUILD / "dungeon-crossing.gbc"
PICTURES = BUILD / "crossing-evidence"
HOP = 8


class Driver:
    def __init__(self, rom, detailed=False, screenshots=False):
        self.p = PyBoy(str(rom), window="null", log_level="ERROR", sound_emulated=True)
        self.p.set_emulation_speed(0)
        self.names = {}
        for line in ROM.with_suffix(".sym").read_text().splitlines():
            if line and not line.startswith(";"):
                address, name = line.split()
                self.names[name] = int(address.split(":")[1], 16)
        self.keys = set()
        self.record = []
        self.detailed = detailed
        self.screenshots = screenshots
        self.frame = None
        self.line = 0
        self.oam = 0
        self.busy = 0
        self.audio = 0
        self.milestones = []

    def __getitem__(self, field):
        return self.p.memory[self.names["w" + field]]

    def word(self, field):
        addr = self.names["w" + field]
        return self.p.memory[addr] + 256 * self.p.memory[addr + 1]

    def tick(self, count, *buttons):
        if not count:
            return
        assert count > 0
        for key in self.keys - set(buttons):
            self.p.button_release(key)
        for key in set(buttons) - self.keys:
            self.p.button_press(key)
        self.keys = set(buttons)
        if self.record and self.record[-1][1] == sorted(buttons):
            self.record[-1][0] += count
        else:
            self.record.append([count, sorted(buttons)])
        if not self.detailed:
            self.p.tick(count, True)
            return
        for _ in range(count):
            self.p.tick(1, True, True)
            if self.p.frame_count >= 85:
                self.monitor()

    def monitor(self):
        """Check every scanline's sprite load, every BG/OAM DMA and frame cadence."""
        p = self.p
        if self.frame is not None:
            assert self["Frame"] == (self.frame + 1) % 256, ("logic stall", p.frame_count)
        self.frame = self["Frame"]
        self.bg = bytes(p.memory[0xc200:0xc440])
        self.attr = bytes(p.memory[0xc440:0xc680])
        self.obj = bytes(p.memory[0xc000:0xc0a0])
        assert self.bg == bytes(p.memory[0, 0x9800:0x9a40]), ("BG transfer", p.frame_count)
        assert self.attr == bytes(p.memory[1, 0x9800:0x9a40]), ("attributes", p.frame_count)
        assert self.obj == bytes(p.memory[0xfe00:0xfea0]), ("OAM transfer", p.frame_count)
        count = [0] * 144
        visible = 0
        for oy in self.obj[::4]:
            if 8 < oy < 160:
                visible += 1
                for y in range(max(0, oy - 16), min(144, oy - 8)):
                    count[y] += 1
        self.oam = max(self.oam, visible)
        self.busy = max(self.busy, max(count))
        self.line = max(self.line, self["LogicLY"])
        assert self.busy <= 10
        assert self.line < 144 and 144 <= self["UploadLY"] < 154
        assert self.bg[5:9] == bytes(27 + int(c) for c in f"{self.word('Score') + self['Pending']:03}0")
        assert self.bg[16:20] == bytes(27 + int(c) for c in f"{self.word('Best'):03}0")
        if p.sound.ndarray.any():
            self.audio += 1

    def note(self, name):
        frame = self.p.frame_count
        rec = (frame, self["Stage"], name, self["X"], self["Row"], self["Mode"],
               self.word("Score") * 10, self["Bits"], self["Miss"])
        self.milestones.append(rec)
        if self.screenshots:
            PICTURES.mkdir(exist_ok=True)
            print(*rec, flush=True)
            self.p.screen.image.save(PICTURES / f"{frame:05}-{name}.png")

    def tap(self, direction, frames=13):
        self.tick(3, direction)
        self.tick(frames - 3)
        assert self["Mode"] != DEAD and not self["Hop"], (direction, self.p.frame_count, self["Miss"])

    def slide(self, x):
        assert (self["X"] - x) % 16 == 0
        while self["X"] != x:
            self.tap("left" if x < self["X"] else "right", 12)
        self.tick(5)

    def stop(self):
        self.p.stop(save=False)


def projected(d, row):
    """Read the lane clock once. Use visible cart edges to choose a route."""
    profile_name, period, speed, _ = STAGES[d["Stage"] - 1][1][row - 1]
    addr = d.names["wLanes"] + row * 8
    phase, fraction = d.p.memory[addr + 1:addr + 3]
    lengths = [(start, len(rows[0])) for start, rows in profile(profile_name)]

    def local(x, t):
        return (x + phase - drift(t)) % period

    def gap(x, t):
        return min(min((local(x, t) - start) % period - width - 3,
                       period - (local(x, t) - start) % period - 3)
                   for start, width in lengths)

    def drift(t):
        return (fraction + speed * t) // 16

    def center(x, t):
        return abs(local(x, t) - lengths[0][1] // 2)

    return gap, drift, center


def run_tracks(d, lanes, name, direction="up", near=False):
    """Find an opening through fixed tracks between two safe islands."""
    gaps = [projected(d, r)[0] for r in lanes]
    x = d["X"]
    choices = []
    for wait in range(9, 320):
        if choices and wait > min(choices)[0] + 110:
            break
        for cadence in (14, 17, 11, 9, 20, 24):
            safe, hits = True, 0
            for i, gap in enumerate(gaps):
                enter = wait + cadence * i + HOP
                leave = wait + cadence * (i + 1)
                if min(gap(x, enter), gap(x, leave)) < 2:
                    safe = False
                    break
                if gap(x, leave) <= 5:
                    hits += 1
            if safe and (not near or hits > 0):
                choices.append((wait + abs(cadence - 15) * 3 - hits * 53, wait, cadence))
    assert choices, ("no gap", d["Stage"], lanes, x)
    _, wait, cadence = min(choices)
    d.tick(wait)
    d.note(name + "-opening")
    for i in range(len(lanes)):
        d.tap(direction, cadence)
        d.note(name + "-lane" + str(i))
    d.tap(direction, 12)
    d.note(name + "-out")


def board(d, gate, swept=False):
    _, drift1, center1 = projected(d, 1)
    if d["Stage"] == 2:
        launch = gate - 32
        d.slide(launch)
        starts = [t for t in range(20, 220) if center1(launch, t + HOP) <= 3]
        wait = starts[0]
        d.tick(wait)
        d.note("boat-approach")
        if swept:
            d.tick(25, "up")
            assert d["Row"] == 1 and not d["Hop"] and not d["Hold"]
        else:
            d.tap("up", 12)
        d.note("on-boat")
    else:
        _, drift2, center2 = projected(d, 2)
        options = []
        for launch in (gate - 16, gate, gate + 16, gate - 32, gate + 32):
            if not 8 <= launch <= 152:
                continue
            shift = abs(d["X"] - launch) // 16 * 12 + 5
            for wait in range(16, 225):
                first = shift + wait + HOP
                center_a = center2(launch, first)
                if center_a > 11:
                    continue
                for ride in range(16, 95):
                    second = first + ride
                    takeoff = launch + drift2(second) - drift2(first)
                    if not gate + 10 <= takeoff <= min(152, gate + 55):
                        continue
                    center_b = center1(takeoff, second + HOP)
                    if center_b > 10:
                        continue
                    cost = wait + shift + abs(ride - 44) // 2 + 5 * (center_a + center_b)
                    options.append((cost, launch, wait, ride))
        assert options, ("no boat", gate)
        _, launch, wait, ride = min(options)
        d.slide(launch)
        d.tick(wait)
        d.note("change-approach")
        d.tap("up", 12)
        d.note("first-boat")
        d.tick(ride + HOP - 12)
        d.note("change-rafts")
        d.tap("up", 12)
        d.note("second-boat")
    if swept:
        warnings = 0
        for _ in range(350):
            if d["Mode"] == DEAD:
                break
            warnings += d["Edge"] != 0
            d.tick(1)
        assert warnings > 0
        return
    for _ in range(220):
        if abs(d["X"] - gate) <= 2:
            break
        d.tick(1)
    assert d["Mode"] == PLAY and abs(d["X"] - gate) <= 2
    d.note("boat-exit")
    d.tap("up", 12)


def cross(d, slot, swept=False, soak=False):
    stage, bits, banked = d["Stage"], d["Bits"], d.word("Score")
    gate = STAGES[stage - 1][0][slot]
    d.tick(13)
    if stage == 1:
        d.slide([56, 72, 104][slot])
        run_tracks(d, [6, 5], "yard-entry")
        d.slide([40, 72, 120][slot])
        run_tracks(d, [3], "yard-mid")
        d.slide(gate)
        run_tracks(d, [1], "yard-gate")
    elif stage == 2:
        d.slide([24, 88, 120][slot])
        run_tracks(d, [6], "canal-entry")
        d.slide([40, 72, 104][slot])
        run_tracks(d, [4, 3], "canal-mid")
        if soak:
            _, _, center = projected(d, 1)
            wait = next(i for i in range(12, 240) if center(d["X"], i + HOP) > 24)
            d.tick(wait)
            d.tick(4, "up")
            d.tick(9)
            return
        board(d, gate, swept)
    else:
        d.slide([40, 72, 120][slot])
        run_tracks(d, [6, 5, 4], "vault-entry")
        board(d, gate, swept)
    if swept:
        return
    d.tick(13)
    d.note("claimed")
    assert d["Mode"] == BANKED and d["Bits"] == bits | 1 << slot
    clean = 10 if d["Count"] == 3 and not d["Falls"] else 0
    assert d.word("Score") - banked == d["Last"]
    extra = d["Last"] - 17 - d["Bonus"] - clean
    assert 0 <= extra <= 10 and extra % 2 == 0
    assert d.word("Best") >= d.word("Score")
    d.tick(24)
    assert d["Mode"] == (CLEAR if d["Bits"] == 7 else PLAY)


def retry(d, reason):
    d.tick(8)
    d.note("miss")
    assert d["Mode"] == DEAD and d["Miss"] == reason, (d["Mode"], d["Miss"], reason)
    saved = d["Bits"], d.word("Score"), d.word("Best"), d["Stage"]
    d.tick(1, "a")
    assert d["Mode"] == PLAY
    d.tick(5)
    d.note("retry")
    assert (d["Row"], d["X"], d["Bonus"], d["Pending"]) == (7, 72, 15, 0)
    assert saved == (d["Bits"], d.word("Score"), d.word("Best"), d["Stage"])


def route(d, order, failures=False):
    d.tick(150)
    for stage in (1, 2, 3):
        assert d["Stage"] == stage
        d.note("start")
        for i, slot in enumerate(order):
            if failures and i == 1:
                if stage == 1:
                    d.tick(3, "up")
                    d.tick(240)
                    retry(d, 1)
                elif stage == 2:
                    cross(d, slot, soak=True)
                    retry(d, 2)
                    cross(d, slot, swept=True)
                    retry(d, 3)
                else:
                    cross(d, slot, swept=True)
                    retry(d, 3)
            cross(d, slot)
        d.note("results")
        d.tick(140 if stage == 3 else 95)
        if stage < 3:
            d.tick(4, "a")
            d.tick(86)
    assert d["Mode"] == CLEAR
    d.note("finish")


def controls(d):
    d.tick(100)
    d.tick(1, "right")
    d.tick(29)
    assert d["X"] == 88 and d["Row"] == 7
    d.tick(3, "right")
    d.tick(2, "left")
    d.tick(20)
    assert d["X"] == 88 and d["Row"] == 7 and d["Dir"] == 2
    d.tick(35, "left")
    d.tick(8)
    assert d["X"] == 40 and d["Row"] == 7
    d.tick(4, "right")
    d.tick(1, "start")
    assert d["Mode"] == PAUSE
    freeze = d["X"], d["Hop"], d["Clock"], d.p.memory[0xc100:0xc140]
    d.tick(97)
    assert freeze == (d["X"], d["Hop"], d["Clock"], d.p.memory[0xc100:0xc140])
    d.tick(1, "start")
    d.tick(8)
    assert d["Mode"] == PLAY and d["X"] == 56
    run_tracks(d, [6, 5], "test")
    run_tracks(d, [3], "near", near=True)
    assert d["Feedback"] == 1
    pending = d["Pending"]
    run_tracks(d, [3], "back", direction="down")
    run_tracks(d, [3], "repeat", near=True)
    assert d["Pending"] == pending


def geometry(data, labels):
    """Compare every phase with the actual tram body and full-width deck lip.

    Check the central eight paw pixels against carts at y=7. For the narrower
    deck at y=3, both pixels at the centre must be supported by the bright lip.
    """
    scenery = labels["Scenery"]
    checked = 0
    for label, page in labels.items():
        if not label.startswith("Strip_"):
            continue
        _, kind, length, mirror = label.split("_")
        period = int(length)
        boat = kind.startswith("boat")
        for offset in range(period):
            start = page + (offset % 8) * 32 + offset // 8
            row = []
            for tile in data[start:start + 20]:
                idx = scenery + tile * 16 + (7 if boat else 15)
                pixels = [bool(data[idx] & (128 >> i)) for i in range(8)]
                row.extend(pixels[::-1] if int(mirror) else pixels)
            for x in range(4, 157):
                marker = data[page + 512 + offset + x]
                if boat:
                    miss = not (row[x - 1] and row[x])
                else:
                    miss = any(row[x - 4:x + 4])
                assert miss == bool(marker & 128), (label, offset, x)
                checked += 1
    print(f"aligned contact and visible hull across {checked} lane positions")


def openings(data, labels):
    """Bound waits for straight runs into the Vault, including tight starts.

    Each row has a hazard page at phase + two pages. Require two extra pixels
    on both sides throughout contact. The first round repeats after 1024 ticks.
    """
    lanes = []
    for row in (6, 5, 4):
        start = labels["Stage3"] + 3 + row * 8
        _, phase, _, speed, period, page = data[start:start + 6]
        speed = (speed + 128) % 256 - 128
        lanes.append((phase, speed, period, (page + 2) * 256))
    cycle = math.lcm(*(p * 16 // math.gcd(p * 16, v) for _, v, p, _ in lanes))
    patterns = ((16, 10, 10), (12,) * 3, (16,) * 3, (10,) * 3, (13,) * 3, (9,) * 3)
    worst = 0
    for x in range(8, 153, 16):
        safe = []
        for phase, speed, period, page in lanes:
            path = []
            for t in range(cycle + 48):
                foot = page + x + (phase - t * speed // 16) % period
                path.append(all(v < 128 for v in data[foot - 2:foot + 3]))
            safe.append(path)
        def valid(t, rhythm):
            for path, interval in zip(safe, rhythm):
                if not all(path[t + HOP:t + interval + 1]):
                    return False
                t += interval
            return True

        starts = [t for t in range(cycle) if any(valid(t, rhythm) for rhythm in patterns)]
        assert starts, x
        worst = max(worst, max(b - a for a, b in zip(starts, starts[1:] + [starts[0] + cycle])))
    assert worst <= 80, worst
    print(f"Vault timing model: {cycle} ticks, ten columns, longest interval {worst} ticks")


def main():
    args = argparse.ArgumentParser()
    args.add_argument("--rom", type=Path, default=ROM)
    args.add_argument("--checks", action="store_true")
    args.add_argument("--images", action="store_true")
    opt = args.parse_args()
    data = opt.rom.read_bytes()
    assert len(data) == 32768 and data[0x143] == 0xc0 and data[0x147:0x14a] == bytes(3)
    assert data[0x14d] == (-sum(data[0x134:0x14d]) - 25) % 256
    assert int.from_bytes(data[0x14e:0x150], "big") == (sum(data[:0x14e]) + sum(data[0x150:])) % 65536
    print("ROM", hashlib.sha256(data).hexdigest())
    d = Driver(opt.rom, screenshots=opt.images)
    route(d, [1, 0, 2])
    replay = BUILD / "crossing-clear.json"
    replay.write_text(json.dumps(d.record) + "\n")
    (BUILD / "crossing-frames.json").write_text(json.dumps(d.milestones) + "\n")
    expected = d.word("Score")
    d.stop()
    d = Driver(opt.rom, detailed=True)
    for count, buttons in json.loads(replay.read_text()):
        d.tick(count, *buttons)
    assert d["Mode"] == CLEAR and d["Stage"] == 3 and d.word("Score") == expected
    print(f"clear: {d.p.frame_count} frames, {expected * 10} points, {d.oam} objects, "
          f"peak {d.busy}/line, latest logic LY {d.line}, {d.audio} frames with audio")
    d.tick(2, "a")
    d.tick(10)
    assert d["Stage"] == 1 and d["Mode"] == PLAY and d.word("Score") == 0 and d.word("Best") == expected
    d.stop()
    if opt.checks:
        assert ROM.read_bytes() == data, "RGBDS symbols require this exact build"
        geometry(data, d.names)
        openings(data, d.names)
        d = Driver(opt.rom, detailed=True)
        controls(d)
        d.stop()
        print("tap, queue, hold, pause, repeat scoring OK")
        for order in itertools.permutations(range(3)):
            d = Driver(opt.rom)
            route(d, order, failures=True)
            print("after crashes, splash and two off-screen rides:", order, d.word("Score") * 10)
            d.stop()


if __name__ == "__main__":
    main()
