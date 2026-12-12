"""Replay the exact RGBDS image through PyBoy. Only joypad inputs change play."""

import hashlib
import json
from importlib.metadata import version
from pathlib import Path
import sys

from pyboy import PyBoy

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "magic"
BUILT = OUT / "Magic Platformer.gbc"
KEYS = dict(r="right", l="left", d="down", a="a", b="b", s="start")
READY, PLAY, DEAD, CELEBRATE, RESULTS, PAUSED = range(6)
SYMBOLS = {
    line.split()[1]: int(line.split()[0].split(":")[1], 16)
    for line in (OUT / "game.sym").read_text().splitlines()
    if line.strip() and not line.startswith(";")
}

# Runs of complete held-button sets. Empty means release all inputs.
MOON = ("205 12:b 25 14:b 27 27:ra 8 25:rb 15 11:a 3:lab 17 8:r 25 9:d 180")
FURNACE = ("24:b 30:ra 8:a 14:ra 8:rb 22:b 11:ra 26 7:l 10:lb 15:b 11:lb "
           "10:b 13:la 9:l 8 18:b 9:d 21:l 6:a 9 47:r 180")
KEEP = ("55:b 62 21:a 7:b 20:r 3 7:db 30 7:a 3:lab 13:b 4:r 57:b 5:a 15 "
        "24:r 15:b 17:ra 32 5:a 205")
FAST_MOON = "180 32:b 24:ra 12 21:rb 7:b 13:a 7:ab 10:b 8:d 119"


def decode(script):
    for beat in script.split():
        duration, _, buttons = beat.partition(":")
        yield int(duration), sorted(KEYS[k] for k in buttons)


class Session:
    def __init__(self, rom):
        self.gb = PyBoy(str(rom), window="null", sound_emulated=True)
        self.gb.set_emulation_speed(0)
        self.held = set()
        self.inputs = []

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.gb.stop(False)

    def read(self, symbol, offset=0):
        return self.gb.memory[SYMBOLS["w" + symbol] + offset]

    def points(self, symbol="Score"):
        return 10 * int(f"{self.read(symbol, 1):02x}{self.read(symbol):02x}")

    def play(self, script, observer=None):
        for duration, buttons in decode(script):
            target = set(buttons)
            for k in sorted(self.held - target):
                self.gb.button_release(k)
            for k in sorted(target - self.held):
                self.gb.button_press(k)
            self.held = target
            self.inputs.append([duration, buttons])
            if observer:
                for _ in range(duration):
                    self.gb.tick()
                    observer(self)
            else:
                self.gb.tick(duration)


class Audit:
    """Read OAM and the rendered picture on every frame after startup."""
    def __init__(self):
        self.previous = None
        self.peak_line, self.peak_sprites, self.peak_oam = 0, 0, 0
        self.starts, self.cards, self.pops = [], [], []
        self.last_combo = 0
        self.eliminations = 0
        self.showing_card = False
        self.arenas = []
        self.active_frames = 0
        self.saw_drop = False

    def __call__(self, game):
        frame = game.gb.frame_count
        picture = game.gb.screen.image
        if not self.arenas and (game.gb.memory[0xff40] != 0x93 or len(picture.getcolors()) <= 8):
            return
        assert picture.size == (160, 144) and len(picture.getcolors()) > 8, frame
        oam = game.gb.memory[0xfe00:0xfea0]
        ys = [y for y in oam[0::4] if 9 <= y <= 159]
        self.peak_oam = max(self.peak_oam, len(ys))
        # Include even horizontally offscreen objects in the scanline budget.
        rows = [0] * 144
        for y in ys:
            for row in range(max(y - 16, 0), min(y - 8, 144)):
                rows[row] += 1
        self.peak_sprites = max(self.peak_sprites, max(rows))
        assert self.peak_sprites <= 10 and self.peak_oam <= 40, frame
        mode, tick = game.read("Mode"), game.read("Frame")
        if mode == PLAY:
            self.active_frames += 1
            assert len(ys) >= 4 and game.read("Hp") == 3, frame
            if self.previous and self.previous[0] == PLAY:
                assert (tick - self.previous[1]) % 256 == 1, frame
            else:
                self.starts.append(frame)
            self.peak_line = max(self.peak_line, game.read("CpuLine"))
            assert self.peak_line < 144, frame
            live = [i for i in range(0, 7*16, 16) if game.read("Actors", i) in (1, 2, 3)]
            assert len(live) == game.read("Left"), frame
            if game.read("HUD", 21) == ord("D"):
                assert game.read("Ground")
                assert any(game.read("Actors", i) == 2 and
                           abs(game.read("Actors", i+1) - game.read("X")) <= 10 and
                           14 <= game.read("Actors", i+2) - game.read("Y") <= 32 for i in live)
                self.saw_drop = True
        # Observe scores from the visible BG map, not mid-update WRAM.
        # The next stage loads behind a card without blanking the LCD.
        card = bool(game.gb.memory[0xff40] & 8)
        if card and not self.showing_card:
            self.cards.append(frame)
            score = bytes(game.gb.memory[0x9c00+11*32+13:0x9c00+11*32+18])
            assert int(score) == (1870, 5320, 18360)[len(self.cards)-1]
        elif not card:
            if self.showing_card or not self.arenas:
                self.arenas.append(frame)
            hud = bytes(game.gb.memory[0x9800:0x9814])
            assert hud[0:2] == f"S{len(self.arenas)}".encode(), (frame, hud)
            assert hud[3:6] == bytes((1, 1, 1))
            combo = int(hud[14:15])
            if combo > self.last_combo:
                # A single fuse can set off two neighbors on the same frame.
                self.eliminations += combo - self.last_combo
                score = int(hud[7:12])
                base = (0, 1870, 5320)[len(self.arenas)-1]
                assert score == base + 100 * (2**combo - 1)
                self.pops.append([frame, combo, score])
            self.last_combo = combo
        self.showing_card = card
        self.previous = mode, tick


def tour(rom):
    audit = Audit()
    with Session(rom) as game:
        for stage, (route, score, longest) in enumerate(zip(
                (MOON, FURNACE, KEEP), (1870, 5320, 18360), (4, 5, 7))):
            if stage:
                game.play("15:a 60", audit)
                assert game.read("Mode") == READY and game.read("Ticks") == 0
            game.play(route, audit)
            assert game.read("Stage") == stage and game.read("Mode") == RESULTS
            assert game.read("Left") == 0 and game.read("Hp") == 3
            assert game.read("Longest") == longest
            assert game.points() == game.points("Best") == score
        assert audit.saw_drop and audit.eliminations == 16
        inputs = game.inputs.copy()
        game.play("45:a 20")
        assert game.read("Stage") == 0 and game.read("Mode") == READY
        assert game.read("Ticks") == 0 and game.points() == 0 and game.points("Best") == 18360
        game.play("18:b")
        assert game.read("Mode") == PLAY and game.read("Actors") == 2
    return inputs, {key: value for key, value in vars(audit).items()
                    if key not in ("previous", "last_combo", "showing_card")}


def controls(rom):
    heights = []
    for frames in (1, 5, 6, 8, 9, 12):
        with Session(rom) as game:
            game.play("175")
            y = []
            game.play(f"{frames}:a 45", lambda game: y.append(game.read("Y")))
            heights.append(128-min(y))
            assert game.read("Y") == (128 if frames < 9 else 96)
    assert heights == [18, 23, 26, 31, 33, 39]
    with Session(rom) as game:
        game.play("180 20:a 4 3:a")
        assert game.read("Y") < 96 and game.read("VY") > 128  # buffered jump
    with Session(rom) as game:
        game.play("180 20:a 11 19:r")
        assert not game.read("Ground") and game.read("Coyote")
        game.play("15:a 19")
        assert game.read("Y") == 64
        game.play("3:d 12")
        assert game.read("Y") > 96
    with Session(rom) as game:
        game.play("180 10:b 25:r 12")
        assert game.read("Actors") == 2 and game.read("X") == game.read("Actors", 1)
        assert game.points() == 0 and game.read("Hp") == 3  # safe from the side
        game.play("1:a 21")
        assert game.points() == 100 and game.read("VY") > 128
        game.play("150")
        assert game.read("Combo") == 0 and game.points() == 100
    with Session(rom) as game:
        game.play("180 10:b")
        target = game.read("Actors", 1)
        assert game.read("Actors") == 2
        game.play("140")
        assert game.read("Actors", 1) == target
        game.play("65")
        assert game.read("Actors") == 1 and game.read("Actors", 1) != target
        assert game.points() == 0
    return heights


def recovery(rom):
    with Session(rom) as game:
        game.play(MOON)
        game.play("15:a 60 24:b 30:ra 8:a 18:ra 625:r")
        assert game.read("Mode") == DEAD and game.read("Hp") == 0
        assert game.points() == 1970
        # The last wisp reached the actual paw lane. Holding A after the
        # retry must not start moving or start the clock.
        assert game.read("Actors", 18) == game.read("Y")
        assert abs(game.read("Actors", 17) - game.read("X")) <= 7
        game.play("3:a")
        assert game.read("Mode") == READY and game.read("Hp") == 3
        game.play("50:a 15")
        assert game.read("Stage") == 1 and game.read("Left") == 5
        assert game.read("Ticks") == 0 and game.read("X") == 24
        assert game.points() == 1870 and game.points("Best") == 1970
        game.play("30:b 10:s")
        assert game.read("Mode") == PAUSED
        first = bytes(game.gb.memory[SYMBOLS["wActors"]:SYMBOLS["input_held"]])
        frozen = tuple(game.read(k) for k in ("X", "Y", "Ticks", "Fraction"))
        game.play("60:ra 10")
        assert bytes(game.gb.memory[SYMBOLS["wActors"]:SYMBOLS["input_held"]]) == first
        assert frozen == tuple(game.read(k) for k in ("X", "Y", "Ticks", "Fraction"))
        game.play("3:s 10")
        assert game.read("Mode") == PLAY and game.read("Ticks") != frozen[2]
    with Session(rom) as game:
        game.play(f"{FAST_MOON} 2:a 18 {FURNACE} 2:a 20 {KEEP}")
        assert game.read("Mode") == RESULTS and game.read("Stage") == 2
        assert game.points() == 18370 and game.read("Hp") == 3


def main(rom):
    image = rom.read_bytes()
    assert image == BUILT.read_bytes()
    assert len(image) == 32768 and image[0x143] == 0xc0 and image[0x147:0x14a] == bytes(3)
    assert image[0x14d] == (-sum(image[0x134:0x14d]) - 25) & 255
    assert int.from_bytes(image[0x14e:0x150], "big") == (sum(image[:0x14e]) + sum(image[0x150:])) & 65535
    inputs, stats = tour(rom)
    heights = controls(rom)
    recovery(rom)
    report = dict(pyboy=version("pyboy"), sha256=hashlib.sha256(image).hexdigest(),
                  frames=sum(n for n, _ in inputs), jump_heights=heights, **stats)
    (OUT / "clear.json").write_text(json.dumps(inputs) + "\n")
    (OUT / "checks.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report))
    print("Three stages, no damage, score and record, restart, hops, grace, "
          "buffer, drop, seal expiry, pause, natural death and retry passed.")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else BUILT)
