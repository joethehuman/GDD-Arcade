"""Reproduce the survival playtests on the cartridge with only joypad input.

Usage from the source checkout:
    python survival/check.py [--rom PATH] [--variants]

RGBDS symbols are used only for observation. The hand-steered tape plays
without them and contains the duration and complete held set of each segment.
"""

import argparse
import hashlib
import json
from pathlib import Path

from pyboy import PyBoy


ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build" / "survival"
SOURCE = ROOT / "survival"
ROM = BUILD / "arcade-survival.gbc"
CLEAR = json.loads((SOURCE / "clear.json").read_text())
READY, PLAY, CHOOSE, DEAD, WON, PAUSED = range(6)
SYMS = {
    name: int(location.split(":")[1], 16)
    for line in (BUILD / "game.sym").read_text().splitlines()
    if line and not line.startswith(";")
    for location, name in [line.split()]
}


class Game:
    def __init__(self, path, sound=False):
        self.gb = PyBoy(str(path), window="null", sound_emulated=sound, log_level="ERROR")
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
        return int(f"{self.mem[addr+1]:02x}{self.mem[addr]:02x}")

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

    def choose(self, index):
        assert self("mode") == CHOOSE
        self.step(86)
        self.step(4, ("", "down", "up")[index])
        self.step(45)
        assert self("cursor") == index
        self.step(2, "a")
        self.step(2)
        assert self("mode") == PLAY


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
        x, y = items[1], items[0] - 8
        touching = []
        for i in range(16, 160, 4):
            sy, sx, tile, _ = items[i:i+4]
            if sy and tile in (11, 12, 14, 15, 18, 19, 21):
                big = tile == 21
                dx = abs(x - sx + (0 if big else 4))
                dy = abs(y - sy + (8 if big else 12))
                if max(dx, dy) < (11 if big else 7) and dx + dy < (18 if big else 11):
                    touching.append((tile, dx, dy))
        assert touching, "Lost HP with no visible contact"
    return len(rows), peak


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
                if g.frame < 150:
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
        assert events == [(222, PLAY, 1, 0), (1423, CHOOSE, 1, 4350),
                          (1577, PLAY, 2, 4350), (3018, CHOOSE, 2, 12720),
                          (3204, PLAY, 3, 12720), (4096, WON, 3, 19760)], events
        assert dozer and sound and hits == 4 and g("heart") == 2
        assert g.decimal("stars") == 176 and g("bestChain") == 4
        assert (g("rapid"), g("mongo"), g("impact")) == (0, 1, 1)
        print(f"{g.frame} frames, {events}")
        print(f"OAM {peak_count}/40, scanline {peak_line}/10, latest active LY {latest}, {hits} contacts")
        g.step(3, "a")
        g.step(3)
        assert g("mode") == PLAY and g("wave") == 0 and g.decimal("score") == 0
        assert g.decimal("best") == 1976 and not any(g(n) for n in ("rapid", "mongo", "impact"))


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
        while g("mode") == PLAY and g.frame < 1450:
            g.step()
        assert g("mode") == DEAD and g.decimal("stars") == 0
        g.step(3, "b")
        g.step(2)
        assert g("mode") == DEAD  # A late Nova must not discard the run.
        g.step(3, "a")
        g.step(2)
        assert g("mode") == PLAY and g("heart") == 4 and g.decimal("score") == 0

    with Game(path) as g:
        g.play(0, 1423)
        g.step(3, "a")
        g.step(2)
        assert g("mode") == CHOOSE
        g.choose(1)
        g.step(1500)
        assert g("mode") == DEAD and g("wave") == 1
        record = g.decimal("best")
        g.step(3, "a")
        g.step(2)
        assert g("wave") == 1 and g("heart") == 4 and g("mongo") == 1
        assert g.decimal("score") == 435 and g.decimal("stars") == 40
        assert g.decimal("best") == record
        g.step(1500)
        g.step(3, "b")
        g.step(2)
        assert g("wave") == 0 and g("mongo") == 0 and g.decimal("score") == 0
        assert g.decimal("best") == record
    print("Ready, eight directions, cooldowns, pause, idle, guards, retry and best score passed")


def sweep(g, step):
    # Optional variant checks. A simple collector follows visible XP and
    # uses each ability when ready. No memory writes or scene loads.
    elapsed = 0
    addr = SYMS["drops"]
    while g("mode") == PLAY and elapsed < 5200:
        x, y = g("px"), g("py")
        cells = g.mem[addr:addr + 128]
        targets = [(abs(px-x) + abs(py-y), px, py)
                   for n, px, py in zip(cells[::4], cells[1::4], cells[2::4]) if n]
        if targets:
            _, px, py = min(targets)
            keys = ("right " if px-x > 3 else "left " if x-px > 3 else "")
            keys += ("down" if py-y > 3 else "up" if y-py > 3 else "")
        elif elapsed < 34:
            keys = "left up"
        else:
            t = (elapsed-34) % 196
            keys = "right" if t < 55 else "down" if t < 98 else "left" if t < 153 else "up"
        if elapsed > 60 and not g("novaWait"):
            keys += " b"
        if elapsed > 75 and not g("dashWait"):
            keys += " a"
        g.step(step, keys)
        elapsed += step
    g.step(4)


def passive(path):
    for keys in ("up", "down", "left", "right", "up left", "up right", "down left", "down right"):
        with Game(path) as g:
            g.step(220)
            g.step(3, "a")
            g.step(1240, keys)
            assert g("mode") == DEAD, keys
    # Test the first wave and each wave-two build with and without a
    # stationary player triggering Nova each time its cooldown ends.
    for power in (None, 0, 1, 2):
        for use_nova in (False, True):
            with Game(path) as g:
                if power is None:
                    g.step(220)
                    g.step(2, "a")
                    g.step(2)
                else:
                    g.play(0, 1430)
                    g.choose(power)
                for elapsed in range(0, 1500, 5):
                    if g("mode") != PLAY:
                        break
                    cast = use_nova and elapsed > 60 and not g("novaWait")
                    g.step(5, "b" if cast else "")
                assert g("mode") == DEAD, (power, use_nova)
    print("Holding one direction and stationary Nova checks passed")


def no_final_xp(path):
    tape = json.loads((SOURCE / "no-wave3-xp.json").read_text())
    with Game(path) as g:
        for count, keys in tape:
            g.step(count, keys)
            assert g("mode") != DEAD
            if g("wave") == 2:
                assert g.decimal("stars") == 110 and not g("surge")
        assert g("mode") == WON and g.decimal("score") == 1750
        assert g("heart") == 2 and g("rapid") == g("mongo") == 1
    print("Dozer defeated without collecting any XP in the final wave")


def variants(path):
    for first in range(3):
        for second in range(3):
            with Game(path) as g:
                g.play(0, 1430)
                g.choose(first)
                sweep(g, 5)
                g.choose(second)
                sweep(g, 9 if first == second == 2 else 5)
                assert g("mode") == WON, (first, second)
                print(f"Upgrades {first}/{second} won with {g('heart')} HP")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--rom", type=Path, default=ROM)
    parser.add_argument("--variants", action="store_true")
    args = parser.parse_args()
    data = args.rom.read_bytes()
    assert len(data) == 32768 and data[0x143] == 0xc0
    assert data[0x14d] == (-25 - sum(data[0x134:0x14d])) % 256
    assert int.from_bytes(data[0x14e:0x150], "big") == (sum(data[:0x14e]) + sum(data[0x150:])) % 65536
    print(hashlib.sha256(data).hexdigest())
    clear_run(args.rom)
    controls(args.rom)
    if args.variants:
        passive(args.rom)
        variants(args.rom)
        no_final_xp(args.rom)
    (BUILD / "clear.json").write_bytes((SOURCE / "clear.json").read_bytes())
