"""Joypad-only Dungeon Crossing routes, checks and a cold-boot video replay.

Read the RGBDS symbols to aim at legal openings. Record the actual inputs,
then replay them in a fresh emulator. Nothing writes to emulator memory.
"""
import argparse
import hashlib
import itertools
import io
import json
import math
from pathlib import Path

from pyboy import PyBoy

from tiles import STAGES, hulls, formation
from visibility import check as geometry

PLAY, DEAD, BANKED, CLEAR, PAUSE = range(5)
BUILD = Path("build")
ROM = BUILD / "dungeon-crossing.gbc"
PICTURES = BUILD / "crossing-evidence"
HOP = 8


def hud_font():
    return {line[9]: int(line.split(", ")[1])
            for line in (BUILD / "crossing.inc").read_text().splitlines()
            if line.startswith("CHARMAP ")}


class Driver:
    def __init__(self, rom, detailed=False, screenshots=False):
        self.p = PyBoy(io.BytesIO(rom.read_bytes()), window="null", log_level="ERROR", sound_emulated=True)
        self.p.set_emulation_speed(0)
        self.names = {}
        self.rom = {}
        for line in ROM.with_suffix(".sym").read_text().splitlines():
            if line and not line.startswith(";"):
                address, name = line.split()
                bank, ptr = (int(v, 16) for v in address.split(":"))
                self.names[name] = ptr
                if ptr < 0x8000:
                    self.rom[name] = ptr + max(bank - 1, 0) * 0x4000
        self.font = hud_font()
        self.hearts = [int(line.split()[-1]) for line in (BUILD / "crossing.inc").read_text().splitlines()
                       if line.startswith(("DEF THeart ", "DEF TEmptyHeart "))]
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
        return int(bytes(self.p.memory[addr:addr + 3])[::-1].hex())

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
        assert self.line < 129 and 144 <= self["UploadLY"] < 154
        points = 10 * min(999999, self.word("Score") + self["Pending"])
        full, empty = self.hearts
        assert self.bg[:3] == bytes([full]*self["Hearts"] + [empty]*(3-self["Hearts"]))
        heading = f" S{self['Stage']}  {self['Count']}/3  {points:7}"
        assert self.bg[3:20] == bytes(self.font[c] for c in heading), (p.frame_count, heading)
        assert self.attr[:20] == bytes([4]*3 + [0, 5, 5, 0, 0] + [6]*3 + [0]*9)
        if self["Mode"] == PLAY or (self["Mode"] == DEAD and self["Hearts"]):
            assert self.bg[544:559] == bytes(self.font[c] for c in " a UP   b DOWN ")
            timer = ("!" if self["Seconds"] < 4 else " ") + f"~{self['Seconds']:02}S"
            assert self.bg[559:564] == bytes(self.font[c] for c in timer)
        elif self["Mode"] == DEAD:
            assert self.bg[560:564] == bytes(4)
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
    lengths = hulls(profile_name)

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


def street(d, gate=None):
    """Two ordinary Up holds with a look around on the slow third lane.

    Over City can exit anywhere on the canopy bank. Iron Tangle must
    line up with a gate, possibly with one sidestep in the moving gap.
    Leave at least three ticks either side of each hold and two pixels
    clear of traffic. Releasing on the fifth tick of the last hop stops
    the repeat in the middle of its ten-tick interval.
    """
    gaps = [projected(d, r)[0] for r in range(6, 0 if gate else 2, -1)]
    def clear(gap, x, a, b):
        return min(gap(x, a-3), gap(x, b+3)) >= 2

    def hold(hops):
        d.tick(21 + (hops-2)*10, "up")
        d.tick(3)

    best = None
    deadline = (d["Seconds"]-1)*60 + d["Deadline"]
    starts = (gate, gate-16, gate+16) if gate else range(8, 153, 16)
    for x in starts:
        aim = gate or x
        walk = abs(d["X"]-x)//16 * 12 + 5
        hop = 16 if x != aim else 0
        for t in range(walk+15, deadline):
            if best and t + 52 + hop >= best[0]:
                break
            if not (clear(gaps[0], x, t+8, t+16) and clear(gaps[1], x, t+24, t+26)):
                continue
            # Both ends of a sideways hop must fit the same broad gap.
            ready = t + 34 + 18 + hop
            if not all(clear(gaps[2], col, t+34, ready) for col in {x, aim}):
                continue
            for leave in range(ready, min(ready+220, deadline)):
                if gaps[2](aim, leave+3) < 2:
                    break
                if not clear(gaps[3], aim, leave+8, leave+16):
                    continue
                if gate and not (clear(gaps[4], aim, leave+24, leave+26)
                                 and clear(gaps[5], aim, leave+34, leave+36)):
                    continue
                plan = leave, x, t-walk, leave-t-34-hop
                best = min(best or plan, plan)
                break
    assert best, ("no street route", d["Stage"], gate, deadline)
    _, start, wait, rest = best
    d.slide(start)
    d.tick(wait)
    d.note("street-entry")
    hold(3)
    assert d["Mode"] == PLAY and d["Row"] == 4
    d.note("street-gap")
    d.tick(18)
    if gate and start != gate:
        d.tap("right" if start < gate else "left", 16)
    d.tick(rest-18)
    assert d["Mode"] == PLAY and d["Row"] == 4
    hold(4 if gate else 2)
    assert d["Mode"] == (BANKED if gate else PLAY), (best, gate, d["Miss"])
    d.note("street-out")


def board(d, gate, swept=False):
    """The introductory crate stays on the original regular pitch."""
    launch = gate - 32
    d.slide(launch)
    _, _, center1 = projected(d, 1)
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
    if swept:
        return swept_away(d)
    for _ in range(220):
        if abs(d["X"] - gate) <= 2:
            break
        d.tick(1)
    assert d["Mode"] == PLAY and abs(d["X"] - gate) <= 2
    d.note("boat-exit")
    d.tap("up", 12)


def route_on_rides(d, rows, gate):
    """A deliberately patient pilot, given the current stage and gate.

    Use the actual phase of each lane. Try grid positions, then ride in
    place, with a fresh tap for each transfer. No sideways hops on water.
    Rank by elapsed time and center margin. The last westbound ride may
    need a quick exit at the far right.
    """
    forecasts = []
    for r in rows:
        name, pitch, speed, _ = STAGES[d["Stage"]-1][1][r-1]
        phase, frac = d.p.memory[d.names["wLanes"]+8*r+1:d.names["wLanes"]+8*r+3]
        drift = [(frac + speed*t) // 16 for t in range(1024)]
        centers = {}
        for start, width in formation(d["Stage"], r, d["Variant"]):
            for local in range(6, width-5):
                centers[start + local] = abs(local - width//2)
        support = [centers.get(x, 255) for x in range(pitch)]
        forecasts.append((drift, phase, support, speed))

    best = None
    def choose(i, x, t, cost, legs):
        nonlocal best
        drift, phase, support, speed = forecasts[i]
        if best and cost >= best[0]:
            return
        miss = support[(x + phase - drift[t]) % len(support)]
        if miss == 255:
            return
        cost += 3*miss
        if i == len(rows)-1:
            if gate is None:
                dwell = 28
                end = x + drift[t+dwell] - drift[t]
                if not 8 <= end <= 152:
                    return
                score = cost + abs(end - 72)//2
            else:
                dwell = max(12, round((gate-x)*16 / speed))
                if dwell > 200:
                    return
                end = x + drift[t+dwell] - drift[t]
                if abs(end - gate) > 4:
                    return
                score = cost + dwell//2 + 4*abs(end - gate) + 2*max(0, 21-dwell)
            best = min(best or (10**6, []), (score, legs + [dwell]))
            return
        # Let even the last stage's marked float go before critical.
        for dwell in (24, 32, 18, 40, 14, 48, 56, 64, 72, 80, 88, 94):
            x2 = x + drift[t+dwell] - drift[t]
            if 6 <= x2 <= 154:
                choose(i+1, x2, t+dwell+HOP, cost+dwell//2+max(0, 22-dwell), legs+[dwell])

    for launch in range(8, 153, 16):
        walk = abs(d["X"] - launch) // 16 * 12 + 5
        for wait in range(14, 300, 2):
            if best and walk + wait >= best[0]:
                break
            choose(0, launch, walk+wait+HOP, walk+wait, [launch, wait])
    assert best, ("no transfer", d["Stage"], gate, d.p.frame_count)
    return best[1]


def rides(d, rows, gate, swept=False):
    x, wait, *rests = route_on_rides(d, rows, gate)
    d.slide(x)
    d.tick(wait)
    for r, rest in zip(rows, rests):
        d.note(f"row{r}-approach")
        d.tap("up", 12)
        assert d["Row"] == r
        d.note(f"row{r}-aboard")
        if swept and r == 1:
            return swept_away(d)
        d.tick(rest + HOP - 12)
        d.note(f"row{r}-launch")
    d.tap("up", 12)


def swept_away(d):
    warnings = 0
    for _ in range(350):
        if d["Mode"] == DEAD:
            break
        warnings += d["Edge"] != 0
        d.tick(1)
    assert warnings > 0


def cross(d, slot, swept=False, soak=False, quick=False, *, board_records=False):
    previous = d.word("Best")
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
        if d["Row"] == 7:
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
    elif stage == 3:
        if d["Row"] == 7:
            d.slide([40, 72, 120][slot])
            run_tracks(d, [6, 5, 4], "vault-entry")
        rides(d, [2, 1], gate, swept)
    elif stage == 4:
        if d["Row"] == 7:
            street(d)
        rides(d, [1], gate, swept)
    elif stage == 5:
        d.slide([40, 72, 104][slot])
        run_tracks(d, [6, 5], "station-entry")
        d.slide(gate)
        run_tracks(d, [3, 2, 1], "station-gate")
    elif stage == 6:
        street(d, gate)
    elif stage == 7:
        d.slide([56, 72, 104][slot])
        run_tracks(d, [6], "fortress-pier")
        rides(d, [4], None)
        rides(d, [2, 1], gate)
    elif stage == 8:
        d.slide([40, 72, 104][slot])
        run_tracks(d, [6, 5], "hull-entry")
        rides(d, [3, 2, 1], gate)
    elif stage == 9:
        d.slide([40, 72, 104][slot])
        run_tracks(d, [6, 5, 4], "regatta-entry")
        rides(d, [2, 1], gate)
    else:
        raise AssertionError(stage)
    if swept:
        return
    d.tick(13)
    d.note("claimed")
    assert d["Mode"] == BANKED and d["Bits"] == bits | 1 << slot
    clean = 10 if d["Count"] == 3 and not d["Falls"] else 0
    assert d.word("Score") - banked == d["Last"]
    extra = d["Last"] - 17 - d["Bonus"] - clean
    active = sum(lane is not None for lane in STAGES[stage-1][1])
    assert 0 <= extra <= 2 * active and extra % 2 == 0
    if board_records:
        # In the collection, only a full stage can set a record.
        expected = max(previous, d.word("Score")) if d["Count"] == 3 else previous
        assert d.word("Best") == expected
    else:
        assert d.word("Best") >= d.word("Score")
    d.tick(d["BankTime"] if quick else 24)
    assert d["Mode"] == (CLEAR if d["Bits"] == 7 else PLAY)


def retry(d, reason):
    d.note("miss")
    assert d["Mode"] == DEAD and d["Miss"] == reason, (d["Mode"], d["Miss"], reason)
    saved = d.word("Best"), d["Stage"]
    claims = d["Bits"], d.word("Score")
    if d["Hearts"]:
        lanes = d.names["wLanes"]
        phases = bytes(d.p.memory[lanes:lanes+64])
        hearts, falls, variant = d["Hearts"], d["Falls"], d["Variant"]
        assert not d["Pending"]
        d.tick(d["Landing"] + 1)
        assert phases == bytes(d.p.memory[lanes:lanes+64])
        assert (hearts, falls, variant) == (d["Hearts"], d["Falls"], d["Variant"])
        assert (d["Row"], d["X"], d["Farthest"]) == (7, 72, 7)
        assert not any(d[k] for k in ("Pending", "Centers", "Started", "Hold", "Queue", "Hop"))
        assert (d["Bonus"], d["Clock"], d["Deadline"]) == (15, 60, 60)
        assert d["Seconds"] == max(11, 19-d["Stage"])
    else:
        claims = 0, d.word("Before")
        d.tick(1, "a")
        assert (d["Row"], d["X"], d["Bonus"], d["Pending"], d["Hearts"]) == (7, 72, 15, 0, 3)
        assert not any(d[k] for k in ("Count", "First", "Falls", "Quick", "Clean", "MostCenters"))
    assert d["Mode"] == PLAY
    d.tick(5)
    d.note("retry")
    assert saved == (d.word("Best"), d["Stage"])
    assert claims == (d["Bits"], d.word("Score"))


def traffic_miss(d):
    d.tick(3, "up")
    for _ in range(240):
        if d["Mode"] == DEAD:
            break
        d.tick(1)
    retry(d, 1)


def route(d, order, failures=False):
    d.tick(150)
    for stage in range(1, len(STAGES) + 1):
        assert d["Stage"] == stage
        d.note("start")
        for i, slot in enumerate(order):
            if failures and i == 1:
                if stage == 1:
                    traffic_miss(d)
                elif stage == 2:
                    cross(d, slot, soak=True)
                    retry(d, 2)
                    cross(d, slot, swept=True)
                    retry(d, 3)
                elif stage in (3, 4):
                    cross(d, slot, swept=True)
                    retry(d, 3)
                else:
                    traffic_miss(d)
            cross(d, slot)
        d.note("results")
        d.tick(140 if stage == len(STAGES) else 95)
        if stage < len(STAGES):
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


def traffic_group(data, labels, stage, rows):
    lanes = []
    for row in rows:
        start = labels[f"Stage{stage}"] + 3 + row * 8
        kind, phase, _, speed, period = data[start:start + 5]
        assert kind == 1, (stage, row)
        speed = (speed + 128) % 256 - 128
        page = labels[f"Board{stage}Contacts"] + (data[start + 7] - 0xc7) * 256
        lanes.append((phase, speed, period, page))
    cycle = math.lcm(*(p * 16 // math.gcd(p * 16, v) for _, v, p, _ in lanes))
    return lanes, cycle


def straight(data, lanes, x, t, rhythm):
    # Use the actual contact bytes, from touchdown until takeoff.
    for (phase, speed, period, page), interval in zip(lanes, rhythm):
        for tick in range(t + HOP, t + interval + 1):
            if data[page + x + (phase - tick * speed // 16) % period] >= 128:
                return False
        t += interval
    return True


def late_traffic(data, labels):
    """Compare the three-lane runs using one unbroken hold and slower taps.

    On Iron Tangle each route must reach a specific gate. On Royal Regatta
    every column leads to a bank. Count launch ticks over one whole cycle
    at each eligible column. No sidesteps or rhythm changes mid-run.
    """
    for rhythm in ((16, 10, 10), (24, 24, 24)):
        bounds = []
        for stage, rows in ((6, (3, 2, 1)), (9, (6, 5, 4))):
            lanes, cycle = traffic_group(data, labels, stage, rows)
            start = labels[f"Stage{stage}"]
            columns = data[start:start + 3] if stage == 6 else range(8, 153, 16)
            counts = [sum(straight(data, lanes, x, t, rhythm) for t in range(cycle))
                      for x in columns]
            assert min(counts) > 1, (stage, rhythm, counts)
            bounds.append((min(counts) / cycle, max(counts) / cycle))
            print(f"Stage {stage} {rhythm}: {min(counts)}..{max(counts)} / {cycle} launches")
        assert bounds[0][0] > bounds[1][1], (rhythm, bounds)


def openings(data, labels):
    """Bound straight-run waits through the three-lane stampede in Flooded Pens."""
    lanes, cycle = traffic_group(data, labels, 3, (6, 5, 4))
    through = [straight(data, lanes, 72, t, (16, 10, 10)) for t in range(cycle)]
    widths = [(through + through).index(False, i) - i for i in range(cycle)
              if through[i] and not through[i - 1]]
    assert cycle == 480 and sorted(widths) == [7, 11, 23, 27, 33], widths
    # Give three windows per cycle where six ticks of error in either
    # direction still get Donut through. The two quick cuts stay optional.
    assert sum(max(0, n - 12) for n in widths) == 47
    print(f"Pens center openings: {sum(through)}/{cycle} launches, widths {widths}")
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
    # With the visually joined stampede there is one opening, not two,
    # every 96 ticks. Allow one ordinary tap of slack. See timing.py
    # for the shifted starts and the choice to sidestep before committing.
    assert worst <= 110, worst
    print(f"Pens timing model: {cycle} ticks, ten columns, longest interval {worst} ticks")


def main():
    args = argparse.ArgumentParser()
    args.add_argument("--rom", type=Path, default=ROM)
    args.add_argument("--checks", action="store_true")
    args.add_argument("--images", action="store_true")
    opt = args.parse_args()
    data = opt.rom.read_bytes()
    assert len(data) == 32768 << data[0x148] and data[0x143] == 0xc0
    assert data[0x147] == 0x19 and data[0x149] == 0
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
    assert d["Mode"] == CLEAR and d["Stage"] == len(STAGES) and d.word("Score") == expected
    print(f"clear: {d.p.frame_count} frames, {expected * 10} points, {d.oam} objects, "
          f"peak {d.busy}/line, latest logic LY {d.line}, {d.audio} frames with audio")
    d.tick(2, "a")
    d.tick(10)
    assert d["Stage"] == 1 and d["Mode"] == PLAY and d.word("Score") == 0 and d.word("Best") == expected
    d.stop()
    if opt.checks:
        assert ROM.read_bytes() == data, "RGBDS symbols require this exact build"
        geometry(data)
        openings(data, d.rom)
        late_traffic(data, d.rom)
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
