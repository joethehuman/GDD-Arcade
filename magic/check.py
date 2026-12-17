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
MOON = "205 20:b 19:ab 14:rb 31:rab 7:bd 145"
FURNACE = "19:rab 17:lb 11:rab 20:b 7:rab 25:lab 34:rab 145"
KEEP = "32:rab 18:b 17:lab 17:b 18:rab 15:lab 16:r 17:rab 20:b 12:lb 145"
FEED = "43:b 48:r 34 4:b 15:a 21:l 5:d 180"
ROUTES = (
    MOON, FURNACE, KEEP, FEED,
    "15:lab 16:lb 32:rab 14:bd 24:ab 10:rb 145",
    "30:rab 19:b 15:lab 17:l 14:ra 49:b 30:ab 145",
    "15:rb 15:ab 13:rb 24:ab 145",
    "15:ab 15:rb 13:ld 15:ab 15:rb 9:lab 25:a 21:lb 7:bd 145",
    "15:ab 29:rb 15:b 17:lab 13:b 55:rab 145",
    "19:b 13:ab 13:lb 60:rab 19:lb 11:b 7:bd 145",
    "15:rb 15:lab 17:l 17:ab 15:rbd 19:lab 19:rab 7:bd 145",
    "15:rb 15:rab 14:b 14:lab 15:rb 15:l 13:lb 11:rb 145",
    "15:rb 15:ab 20:rb 19:ra 12 11:ra 19:lab 15:b 7:rbd 145",
    "15:ra 15:l 15:la 30:lb 15:rbd 35:ab 13:rb 12:ab 28:b 16:rab 7:b 10:rb 145",
    "31:rb 13:rab 14:b 15:lab 13:lb 28:ra 15:lab 15:lbd 22:rbd 145",
    "15:rb 29:r 15:lab 15:rbd 13:ab 14:lb 17:rab 15:rbd 13:lab 145",
    "15:rb 15:lab 18:b 15:rab 15:b 15:lab 14:lb 45:a 15:rbd 145",
    "30:rb 18:ra 15:rb 16:lb 55:ab 10:ld 12:a 7:ab 145",
)

# Take only one target at a time. Let the score bar run out between pounces.
SINGLES = (
    "205 15:rab 14:rd 15:r 30:lbd 38:rbd 15:l 15:la 18:r 30:rb 30:lb 19:ra 15:lb 15:ra 15:b "
     "15:bd 30:lab 38:ab 15:b 15:ab 17:a 130",
    "15:rab 14:r 15:d 30:ra 34:b 15:la 15:a 17:r 15:lb 66:b 15:lab 15:d 13:a 15 15:ld 36:b "
     "30:a 15:r 18:ab 15:l 30:a 38:ab 15:b 15:lb 19 10:a 130",
    "15:rab 14:rbd 30:d 30:b 27:rab 15:a 19:lb 15:rd 30:lab 36:a 15:lb 15:ab 11:b 15:rb 30:a "
     "53:bd 15:a 16:rb 30:l 15:rd 49:rb 15:l 32:a 15:lb 32 30:ab 15:lb 18:rab 15:d 30 34:lab "
     "15:r 15:rb 19:rab 4:r 130",
    "15:ab 14:r 15:bd 66 15:rab 15:lab 17:a 15:rbd 30:rab 38:la 15:bd 15:ra 19:b 15:rbd "
     "30:rd 38:lab 15:r 15:rd 11:a 5:ld 130",
    "15:ab 19:ra 15:rd 30:ld 38:b 15:r 15:lab 11:b 15:la 30:d 34:rb 15:a 15:ld 19:ra 15:lab "
     "30:b 38:bd 15:d 15:la 13 15:rd 30:ld 36:b 15:ab 15:rab 17:lab 130",
    "15:rab 11:rbd 15:la 30:ab 36:la 15:rb 15:la 29:ra 68 15:rd 15:ab 19 15:rbd 30:d 32:rb "
     "15:ab 15:lbd 18:a 15:lbd 30:a 34:r 15:la 15:l 13:lab 15:rbd 30:bd 36:d 15:lb 15:a 19:r "
     "13:a 130",
    "15:ab 47:rd 30:a 17:rb 15:b 15:ra 19:rb 15:b 30:lab 38:ld 15:rab 15:lbd 13:rab 15:r "
     "15:ra 32:d 30:a 15:lb 19:rab 15:r 2:l 130",
    "34:rab 15:d 30:la 34:ld 15:rb 15:ra 17:l 15:rbd 30:lbd 38:ra 15:lb 15:ab 15:l 15:d 30:a "
     "38:rbd 15:d 15:lab 11:rbd 15:a 30 38:a 30:lb 19:ra 5:rd 130",
    "15:rab 13:rbd 15:r 15:lb 38:la 30:a 15:rb 18:a 15:ld 30:rb 36:rd 15:ab 15:ld 19:la "
     "15:ld 30:rbd 38:ra 15:b 15:lab 11:r 15:l 30:d 22:lab 30:bd 15:ra 19:ab 15:la 64:ab "
     "15:ld 15:a 18:rbd 10:la 130",
    "15:rbd 11:rab 15:r 15:ra 32:ab 30 15:la 18:r 15 15:rbd 38:a 30:lbd 15 18:la 15:r 30:rbd "
     "24:d 30:lab 15:d 17:a 15:ld 30 36:b 15:la 15:lb 19:rb 136",
    "15:lab 15:la 15:rbd 30:rb 38:b 15:lbd 27:ab 15:rab 30:d 34:a 15:rbd 15:lbd 17:ra 15:lbd "
     "30:d 34:b 15:la 15:rb 19:la 15:ld 30:l 32:la 15:rd 15:lab 30:la 30:rb 34:a 30:b 14:rb "
     "10:a 130",
    "15:rd 11:la 15:ab 30:r 24:ra 30 15:lbd 18:a 15:b 30:lb 34:b 15 15:la 19:r 15:lbd 30:r "
     "38:lb 15:ra 15:rd 12:l 15:rbd 30 32:b 15:lbd 15:rab 11 15:ra 66:a 15:lb 15:lab 19:ra "
     "15:rbd 30:rb 38:lb 15:ab 15:r 16:rd 130",
    "15:ab 19:r 15:d 30:rb 32:ld 15:la 15:ra 19:rb 15:ld 30:ab 38:rbd 15:rab 15:lbd 12:la "
     "15:d 30:lab 36:b 15:rd 15:lab 13:la 15:ra 30:rd 28:lbd 15:rab 15:rbd 19:lab 143",
    "15:rab 15:rb 15:la 30 17:rab 30:lab 15 18:lab 15:rab 30:ab 38:lb 15:rb 15:la 12:r "
     "15:rbd 30 38:rb 15:ab 15:b 12:lab 15:rd 30:ab 38 30:rab 16:l 15:bd 30:lb 38:la 30 11:ra "
     "2:l 130",
    "15:rab 16:d 15:rb 30:rab 36:ld 15:b 15:rab 17:a 15:d 30:rb 12:lb 30:bd 15:ab 13:lb "
     "15:rd 30:lbd 24:rd 30:a 15:b 13:lab 15 30:rb 36 15:a 15:l 16:a 15 30:d 19:lb 30:la "
     "15:rb 18:a 15:ab 15:ld 36:bd 30:rab 15:rd 16:l 15:ra 130",
    "33:rab 15:lbd 30:rbd 36:rab 15:ld 15:ab 16:a 30:la 15:lbd 28:a 15:rbd 15 18:ab 15:lbd "
     "30:d 36:ab 15:d 15:ab 17:b 15:rb 30:b 38:rab 15:rb 15:lab 15:r 15:lb 30:d 38 15:la "
     "15:lb 13:rab 6:l 130",
    "15:a 11:l 15:bd 30:rab 32:rb 30:lab 19:rab 15:bd 30:la 34:rbd 15:d 15:a 17:ra 15:lbd "
     "30:a 38:l 15:ra 15:r 11:la 15 30:rbd 15:a 30:lb 15:la 12 15:ra 15:ld 36:lab 30:rbd "
     "15:lbd 17:la 15:r 15:lbd 34:lb 30:bd 15:rb 18:a 15:b 3:ld 130",
    "15:rab 11:rd 45:d 30:ra 15 15:rab 19:rb 15 30:lab 34 15:b 15:lab 15:lb 15:r 30:ld 38:la "
     "15:rb 15:ra 17:lab 15:rd 30:ra 32:l 15:rb 15:lab 18:r 15:rb 30:ab 34:d 15:la 15:rd "
     "12:rab 15:ld 30:bd 22:a 30:b 15:bd 18:lab 5:l 130",
)

NEXT = "15:a 60"
CLEAR = f" {NEXT} ".join(ROUTES)
SCORES = (
    2390, 6370, 19940, 22320, 26300, 33470, 35860, 39840, 47020,
    51000, 58180, 71760, 75740, 82910, 96490, 103660, 117240, 130820,
)
SINGLE_SCORES = (
    740, 1560, 2540, 3280, 4100, 5000, 5740, 6560, 7450,
    8270, 9170, 10150, 10970, 11870, 12850, 13750, 14730, 15710,
)
LONGEST = (4, 5, 7, 4, 5, 6, 4, 5, 6, 5, 6, 7, 5, 6, 7, 6, 7, 7)
FAST_MOON = "180 20:b 15:ab 10:b 30:ab 150:rb"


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
        return 10 * int("".join(f"{self.read(symbol, i):02x}" for i in (2, 1, 0)))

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
    def __init__(self, singles=False):
        self.singles = singles
        self.scores = SINGLE_SCORES if singles else SCORES
        self.room_kills = 0
        self.air_frames = 0
        self.drops = [0] * len(ROUTES)
        self.landed = set()
        self.charge_warning = 0
        self.crowded_rooms = []
        self.apex = False
        self.tiles = {k.split()[1]: int(k.split()[3]) for k in
                      (OUT / "art.inc").read_text().splitlines() if k.startswith("DEF ")}
        self.previous = None
        self.peak_line, self.peak_sprites, self.peak_oam = 0, 0, 0
        self.starts, self.cards, self.pops = [], [], []
        self.last_combo = 0
        self.eliminations = 0
        self.pop_notes = []
        self.showing_card = False
        self.arenas = []
        self.active_frames = 0
        self.saw_drop = False
        self.pounces = []
        self.captures = {}

    def snap(self, game, key):
        if self.singles:
            return
        if key not in self.captures:
            self.captures[key] = game.gb.frame_count
            game.gb.screen.image.save(OUT / "evidence" / (key + ".png"))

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
        if not self.singles and mode in (PLAY, CELEBRATE):
            stage = game.read("Stage")
            assert game.read("Timbre") == stage // 3
            note = game.read("LastPop")
            if note and (not self.pop_notes or self.pop_notes[-1] != (stage, note)):
                self.pop_notes.append((stage, note))
        if mode == PLAY:
            self.active_frames += 1
            assert len(ys) >= 4 and game.read("Hp") == 3, frame
            # The first four slots must always be a complete 16×16
            # Donut pose. A fall-through once hid her on the ascent.
            pose = sorted(oam[2:16:4])
            # Include the two passing poses, paw strike and recoil. The
            # first non-play pose is still the card's front portrait.
            assert pose[0] in range(0, self.tiles["CatFront"], 4), frame
            assert pose == list(range(pose[0], pose[0]+4)), frame
            assert 24 <= oam[0] == oam[4] == oam[8]-8 == oam[12]-8 <= 128, frame
            assert 8 <= oam[1] == oam[5]-8 == oam[9] == oam[13]-8 <= 152, frame
            if self.previous and self.previous[0] == PLAY:
                assert (tick - self.previous[1]) % 256 == 1, frame
            else:
                self.starts.append(frame)
            self.peak_line = max(self.peak_line, game.read("CpuLine"))
            assert self.peak_line < 144, frame
            live = [i for i in range(0, 7*16, 16) if game.read("Actors", i) in (1, 2, 3)]
            # LY 0 can sample PopSeal between the actor state and its
            # counter write. Account for just that in-flight burst.
            if len(live) != game.read("Left"):
                pc = game.gb.register_file.PC
                assert SYMBOLS["PopSeal"] < pc < SYMBOLS["PopSeal.counted"], (frame, pc)
                assert len(live)+1 == game.read("Left"), frame
            if self.singles:
                assert game.read("Combo") <= 1
                assert sum(game.read("Actors", i) == 2 for i in live) <= 1
                assert all(game.read("Actors", i) != 3 for i in live)
            self.air_frames += not game.read("Ground")
            room = game.read("Stage")
            for i in live:
                if game.read("Actors", i+14) == 3 and (room, i) not in self.landed:
                    self.landed.add((room, i))
                    self.drops[room] += 1
            if room == 3:
                # The 22-frame warning is entirely visible on the knight,
                # without needing text changes or audio.
                first = self.tiles["Knight"] + 8
                if any(oam[a*4] and t in (first, first+4, self.tiles["KnightIn"]+2) and (oam[a*4+3] & 7) == 7
                       for a, t in enumerate(oam[2::4])):
                    self.charge_warning += 1
            if game.read("MissedShot") and room+1 not in self.crowded_rooms:
                self.crowded_rooms.append(room+1)
            if (room == 16 and self.singles and
                    game.read("Actors", 96) == 2 and game.read("Actors", 98) == 40):
                self.apex = True
                if frame % 16 == 0:
                    game.gb.screen.image.save(OUT / "evidence" / "17-apex.png")
            if bytes(game.read("HUD", i) for i in range(21,29)) == b"TAP DOWN":
                assert game.read("Ground")
                # LY 0 may be inside the next MoveFoes, one decrement
                # after the currently displayed hint was computed.
                pc = game.gb.register_file.PC
                stepping = SYMBOLS["MoveFoes"] <= pc < SYMBOLS["Patrol"]
                assert any(game.read("Actors", i) == 2 and
                           game.read("Actors", i+10) >= 48 - stepping and
                           abs(game.read("Actors", i+1) - game.read("X")) <= 9 and
                           14 <= game.read("Actors", i+2) - game.read("Y") <= 32 for i in live)
                self.saw_drop = True
        # Observe scores from the visible BG map, not mid-update WRAM.
        # The next stage loads behind a card without blanking the LCD.
        card = bool(game.gb.memory[0xff40] & 8)
        if card and not self.showing_card:
            self.cards.append(frame)
            score = bytes(game.gb.memory[0x9c00+11*32+11:0x9c00+11*32+18])
            assert int(score) == self.scores[len(self.cards)-1]
            best = bytes(game.gb.memory[0x9c00+12*32+11:0x9c00+12*32+18])
            assert score == best
            self.pounces.append(game.read("Pounces"))
            bonus = bytes(game.gb.memory[0x9c00+8*32+2:0x9c00+8*32+18])
            assert bonus == (b"ONE POUNCE  +500" if self.pounces[-1] == 1 else b" " * 16)
            tip = bytes(game.gb.memory[0x9c00+14*32:0x9c00+14*32+20])
            assert tip.strip() == {1:b"TAP a TO HOP LOW", 2:b"HOLD a ON A POUNCE",
                                   3:b"TAP DOWN TO DROP"}.get(len(self.cards),b"")
            action = bytes(game.gb.memory[0x9c00+16*32:0x9c00+16*32+20])
            assert action.strip() == (b"a PLAY AGAIN" if len(self.cards)==len(ROUTES) else b"a NEXT STAGE")
        elif not card:
            if self.showing_card or not self.arenas:
                self.arenas.append(frame)
                self.room_kills = 0
            hud = bytes(game.gb.memory[0x9800:0x9814])
            assert hud[:3] == bytes((1, 1, 1))
            assert hud[8] == 3 and hud[9:11].isdigit()
            if hud[4] == 4:
                assert 8 <= hud[6] <= 15 and hud[5:6] in b"1234567"
            else:
                assert hud[4:7].strip() == f"S{len(self.arenas)}".encode(), (frame, hud)
            room = f"{len(self.arenas):02}"
            if frame == self.arenas[-1]+5:
                self.snap(game, room + "-entry")
            if mode == PLAY and frame == self.starts[-1]+33:
                self.snap(game, room + "-play")
            if len(self.arenas) == 4 and mode == PLAY:
                # Feed Run's first seal is flashing while Donut runs
                # past two fresher targets. Keep one steady alert until
                # the burst, even directly above a still-blue seal.
                footer = bytes(game.gb.memory[0x9800+17*32:0x9800+17*32+20]).strip()
                if not self.singles and not game.read("Fuses") and 165 <= game.read("Ticks") <= 166:
                    assert footer == b"ORBS BREAK SOON!", (frame, footer)
                if frame - self.starts[-1] in (12, 55, 98, 115, 125, 145, 160, 172, 185, 194):
                    self.snap(game, room + f"-t{frame-self.starts[-1]:03}")
            combo = int(hud[5:6]) if hud[4] == 4 else 0
            score = int(hud[13:20])
            assert hud[13:20] == f"{score:7d}".encode()
            base = (0, *self.scores)[len(self.arenas)-1]
            # A single kill on the exact expiry frame changes the score
            # even when the visible combo goes straight from 1 to 1.
            change = int(score > base + 100*self.room_kills) if self.singles else combo-self.last_combo
            if change > 0:
                # A single fuse can set off two neighbors on the same frame.
                self.eliminations += change
                self.room_kills += change
                assert score == base + 100 * (self.room_kills if self.singles else 2**combo - 1)
                self.pops.append([frame, combo, score])
                self.snap(game, room + f"-burst{combo}")
            self.last_combo = combo
        if card and frame == self.cards[-1]+5:
            self.snap(game, f"{len(self.cards):02}-card")
        self.showing_card = card
        self.previous = mode, tick


def tour(rom, singles=False):
    (OUT / "evidence").mkdir(exist_ok=True)
    audit = Audit(singles)
    routes = SINGLES if singles else ROUTES
    with Session(rom) as game:
        for stage, (route, score, longest) in enumerate(zip(routes, audit.scores, LONGEST, strict=True)):
            if stage:
                game.play(NEXT, audit)
                assert game.read("Mode") == READY and game.read("Ticks") == 0
            game.play(route, audit)
            assert game.read("Stage") == stage and game.read("Mode") == RESULTS
            assert game.read("Left") == 0 and game.read("Hp") == 3
            # Both LCD-off copies and the upper DMA must have reached
            # VRAM. Also guard against a room upload crossing banks.
            for bank, start, name in ((1, 0x8000, "objects"), (0, 0x8000, "bg"),
                                      (0, 0x8800, f"stage{stage}")):
                data = (OUT / f"{name}.2bpp").read_bytes()
                assert bytes(game.gb.memory[bank, start:start + len(data)]) == data, (stage, name)
            assert game.read("Longest") == (1 if singles else longest)
            assert game.read("RunChain") == (1 if singles else max(LONGEST[:stage+1]))
            shown = game.read("RunChain" if stage == len(routes)-1 else "Longest")
            assert game.gb.memory[0x9c00+9*32+17] == ord("0") + shown
            if singles:
                assert game.read("Pounces") == longest
            assert game.points() == game.points("Best") == score
        assert audit.eliminations == sum(LONGEST)
        if not singles:
            # Even simultaneous arrivals must each get a note.
            assert audit.pop_notes == [(stage, n) for stage, count in enumerate(LONGEST)
                                       for n in range(1, count+1)]
            assert audit.saw_drop and audit.pounces[3] == 1 and audit.charge_warning == 22, (
                audit.saw_drop, audit.pounces, audit.charge_warning)
            assert audit.drops[8] and audit.drops[15] == 2, audit.drops
            assert audit.pounces == [1] * len(ROUTES)
        else:
            assert audit.apex and audit.drops[6] and audit.drops[8] == audit.drops[16] == 2, audit.drops
        assert not audit.crowded_rooms, audit.crowded_rooms
        inputs = game.inputs.copy()
        script = f" {NEXT} ".join(routes)
        assert inputs == [[n, buttons] for n, buttons in decode(script)]
        game.play("45:a 20")
        assert game.read("Stage") == 0 and game.read("Mode") == READY
        assert game.read("RunChain") == 0
        assert game.read("Ticks") == 0 and game.points() == 0 and game.points("Best") == audit.scores[-1]
        game.play("18:b")
        assert game.read("Mode") == PLAY and game.read("Actors") == 2
    return inputs, {key: value for key, value in vars(audit).items()
                    if key not in ("previous", "last_combo", "showing_card", "tiles",
                                   "room_kills", "landed")}


def controls(rom):
    heights = []
    for frames in (1, 5, 6, 8, 9, 11, 12, 15):
        with Session(rom) as game:
            game.play("175")
            y = []
            game.play(f"{frames}:a 45", lambda game: y.append(game.read("Y")))
            heights.append(128-min(y))
            assert game.read("Y") == (128 if frames < 12 else 96)
    assert heights == [19, 22, 23, 23, 27, 31, 33, 39]
    with Session(rom) as game:
        game.play("180 8:a")
        assert game.read("VY") > 128
        assert list(game.gb.memory[0xfe02:0xfe12:4]) == [8, 9, 10, 11]
    with Session(rom) as game:
        game.play("180 20:a 6 4:a")
        assert game.read("Y") < 96 and game.read("VY") > 128  # buffered jump
    with Session(rom) as game:
        game.play("180 20:a 11 19:r")
        assert not game.read("Ground") and game.read("Coyote")
        game.play("15:a 19")
        assert game.read("Y") == 64
        game.play("3:d 12")
        assert game.read("Y") > 96
    with Session(rom) as game:
        # Down during the ascent speeds the fall. Holding it does not
        # skip the landing. A fresh press passes through just this shelf.
        game.play("180 12:a 40:d")
        assert game.read("Y") == 96 and game.read("Ground")
        game.play("2 4:d")
        assert 96 < game.read("Y") < 128 and not game.read("Ground")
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
        assert game.read("Actors", 1) > target and game.read("Actors", 2) == 114
        game.play("67")
        assert game.read("Actors") == 1 and game.read("Actors", 2) == 128
        assert game.points() == 0
    return heights


def warning(rom):
    """Advise a safe drop. Retire the advice before the purple release cue."""
    for wait in (0, 158):
        with Session(rom) as game:
            game.play(f"180 1:r 80 10:b 12:ra 22 {wait+1}")
            assert game.read("Ground") and game.read("Y") == 96
            assert game.read("Actors") == 2 and game.read("Actors", 1) >= 39
            assert game.read("Actors", 10) == 166-wait
            prompt = bytes(game.gb.memory[0x9800+17*32:0x9800+17*32+20]).strip()
            if wait:
                assert prompt == b"ORBS BREAK SOON!", prompt
                game.gb.screen.image.save(OUT / "evidence" / "01-break.png")
                continue
            assert prompt == b"TAP DOWN TO DROP!", prompt
            game.play("1:d 11")
            assert game.points() == 100 and game.read("Hp") == 3


def guidance(rom):
    """The first pair stays readable. Only repeated low misses suggest a climb."""
    def footer():
        return bytes(g.gb.memory[0x9800+17*32:0x9800+17*32+20]).strip()

    with Session(rom) as g:
        g.play("205 100:b")
        assert g.read("Linked") == 2 and footer() == b"a JUMP ON TOP  * 2"
        g.play("83")
        assert footer() == b"ORBS BREAK SOON!"

    with Session(rom) as g:
        g.play("205 20:b 10:ab 15:b 30:ab 150:rb 4:a 32")
        assert g.read("Left") == g.read("ClimbMisses") == 1
        assert not g.read("ClimbTime")
        g.play("4:a 32")
        assert footer() == b"HOLD a TO CLIMB"
        g.play("16:a 24")
        assert g.read("Y") == 96 and g.read("Ground") and not g.read("ClimbTime")
        g.play("12:lb 22:lab 19:lb 6:a 115")
        assert g.read("Mode") == RESULTS and g.read("Hp") == 3
        g.play(NEXT)
        assert not g.read("ClimbMisses")


def recovery(rom):
    with Session(rom) as game:
        game.play(MOON)
        game.play("15:a 60 24:b 30:ra 8:a 18:ra 625:r")
        assert game.read("Mode") == DEAD and game.read("Hp") == 0
        assert not (game.gb.memory[0xff1a] & 0x80)
        assert game.points() == 2490
        # The last goblin reached the actual paw lane. Holding A after the
        # retry must not start moving or start the clock.
        assert game.read("Actors", 18) == game.read("Y")
        assert abs(game.read("Actors", 17) - game.read("X")) <= 7
        game.play("12:b 3 10:b 1")
        assert game.read("Mode") == DEAD and game.read("Stage") == 1
        assert game.points() == 2490 and game.points("Checkpoint") == 2390
        game.play("3:a")
        assert game.read("Mode") == READY and game.read("Hp") == 3
        game.play("50:a 15")
        assert game.read("Stage") == 1 and game.read("Left") == 5
        assert game.read("Ticks") == 0 and game.read("X") == 24
        assert game.points() == 2390 and game.points("Best") == 2490
        game.play("30:b 10:s")
        assert game.read("Mode") == PAUSED
        assert not (game.gb.memory[0xff26] & 15)
        first = bytes(game.gb.memory[SYMBOLS["wActors"]:SYMBOLS["wSession"]])
        frozen = tuple(game.read(k) for k in ("X", "Y", "Ticks", "Fraction"))
        game.play("60:ra 10")
        assert bytes(game.gb.memory[SYMBOLS["wActors"]:SYMBOLS["wSession"]]) == first
        assert frozen == tuple(game.read(k) for k in ("X", "Y", "Ticks", "Fraction"))
        game.play("3:s 20")
        assert game.read("Mode") == PLAY and game.read("Ticks") != frozen[2]
        assert game.gb.memory[0xff1a] & 0x80
    with Session(rom) as game:
        game.play(f"{FAST_MOON} 2:a 18 {FURNACE} 2:a 20 {KEEP}")
        assert game.read("Mode") == RESULTS and game.read("Stage") == 2
        assert game.points() == 19940 and game.read("Hp") == 3
    with Session(rom) as game:
        # A six-digit checkpoint, natural defeat, late casts and
        # single-frame retry in the last room. No WRAM fixtures.
        game.play(" ".join(x+" "+NEXT for x in ROUTES[:-1]))
        assert game.points() == SCORES[-2] == game.points("Checkpoint") >= 100_000
        game.play("12:b 22:r 2:a 40 520:r 8:b 1 8:b")
        assert game.read("Mode") == DEAD and game.read("Stage") == 17
        assert game.points() == game.points("Best") == SCORES[-2]+100
        game.gb.screen.image.save(OUT / "evidence" / "18-loss.png")
        game.play("1:a 18")
        assert game.read("Mode") == READY and game.read("Hp") == 3
        assert game.read("Ticks") == 0 and game.read("Stage") == 17
        assert game.points() == SCORES[-2] and game.points("Best") == SCORES[-2]+100
        game.gb.screen.image.save(OUT / "evidence" / "18-retry.png")
        game.play(ROUTES[-1])
        assert game.read("Mode") == RESULTS and game.points() == SCORES[-1]
    with Session(rom) as game:
        # Earlier seven-link setups should still be acknowledged when
        # the last room was cleared with seven separate, isolated jumps.
        game.play(" ".join(x+" "+NEXT for x in ROUTES[:-1]))
        game.play(SINGLES[-1])
        assert game.read("Mode") == RESULTS and game.read("Longest") == 1
        assert game.read("RunChain") == 7
        assert game.gb.memory[0x9c00+9*32+17] == ord("7")
        game.gb.screen.image.save(OUT / "evidence" / "18-run-best.png")


def firing_lanes(rom):
    """Put a held cast on a physically full row, then fire across two towers."""
    with Session(rom) as g:
        g.play(" ".join(x+" "+NEXT for x in ROUTES[:9]))
        g.play("13:a 18 6:a 3:ab 28:b 27:rb 50:b")
        assert [g.read("Actors", i) for i in range(0, 80, 16)] == [1, 2, 2, 2, 2]
        assert g.read("Y") == 80 and g.read("Hp") == 3
        assert not (g.read("CastWait") or g.read("BoltTime") or g.read("MissedShot"))
        rows = g.gb.memory[0xfe00:0xfea0][0::4]
        assert max(sum(y <= u < y+8 for u in rows) for y in rows if y) == 10
        assert g.read("Linked") == 4
        g.gb.screen.image.save(OUT / "evidence" / "10-full.png")
        g.play("9:ab")
        assert g.read("BoltTime") and not g.read("MissedShot")
        g.play("20:b")
        assert g.read("Pounces") == 1
    with Session(rom) as g:
        g.play(" ".join(x+" "+NEXT for x in ROUTES[:13]))
        # Step up into the towers, then send a bolt under the hornet.
        g.play("16:a 15 7:a 9:ab")
        assert g.read("Hp") == 3 and g.read("BoltTime") and not g.read("MissedShot")
        tiles = Audit().tiles
        oam = g.gb.memory[0xfe00:0xfea0]
        ids = [oam[i+2] for i in range(0, 160, 4) if oam[i]]
        assert tiles["VespaIn"] in ids and tiles["VespaIn"]+1 in ids
        assert any(t in (tiles["Bolt"], tiles["Bolt"]+1) for t in ids)
        g.gb.screen.image.save(OUT / "evidence" / "14-tuck.png")


def dropper(rom):
    """Read the actual tiles while baiting a drop in Bell Tower."""
    prefix = " ".join(x+" "+NEXT for x in ROUTES[:6])
    poses = []
    janitor = Audit().tiles["Janitor"]
    with Session(rom) as g:
        g.play(prefix)
        assert g.read("Mode") == READY and g.read("Stage") == 6

        def frame(g):
            oam = g.gb.memory[0xfe00:0xfea0]
            tops = [(oam[i+2]-janitor, oam[i+3]&7) for i in range(0, 160, 4)
                    if oam[i] and oam[i+2] in range(janitor, janitor+24, 4)]
            assert len(tops) == 1
            poses.append(tops[0])
            if len(poses) in (20, 34, 56, 66, 98):
                g.gb.screen.image.save(OUT / "evidence" / f"07-drop-{len(poses):02}.png")

        g.play("9:b 27:r 11:l 65", frame)
        assert g.read("Hp") == 3 and g.read("Actors", 46) == 4
        assert set(poses) == {(0, 3), (4, 3), (8, 7), (12, 7), (16, 3), (20, 3)}
        assert sum(p == 7 for _, p in poses) == 22+8  # windup and wake-up
        assert poses.count((16, 3)) == 10 and poses.count((20, 3)) == 28
    with Session(rom) as g:
        g.play(prefix+" 9:b 27:r 28")
        assert g.read("Hp") == 2 and g.read("Actors", 46) == 2


def score_music(rom):
    """Hear the whole first 12-bar suite on a safe shelf, then its repeat."""
    with Session(rom) as g:
        g.play("180")
        assert not (g.gb.memory[0xff26] & 15)
        g.play("15:a 17")
        assert g.gb.memory[0xff26] & 4
        address = lambda: g.read("Melody") + 256*g.read("Melody", 1)
        p = address()
        pitches = set()
        for i in range(3):
            g.play("288", lambda g: pitches.add(g.gb.memory[0xff1c] & 0x60))
            assert g.read("Hp") == 3 and g.read("Y") == 96
            assert address() == p+((i+1) % 3)*24
        assert pitches == {0, 0x40, 0x60}


def main(rom):
    image = rom.read_bytes()
    assert image == BUILT.read_bytes()
    assert len(image) == 32768 << image[0x148] and image[0x143] == 0xc0
    assert image[0x147] == 0x19 and image[0x149] == 0
    assert image[0x14d] == (-sum(image[0x134:0x14d]) - 25) & 255
    assert int.from_bytes(image[0x14e:0x150], "big") == (sum(image[:0x14e]) + sum(image[0x150:])) & 65535
    inputs, stats = tour(rom)
    single_inputs, single_stats = tour(rom, singles=True)
    heights = controls(rom)
    warning(rom)
    guidance(rom)
    recovery(rom)
    firing_lanes(rom)
    dropper(rom)
    score_music(rom)
    report = dict(pyboy=version("pyboy"), sha256=hashlib.sha256(image).hexdigest(),
                  frames=sum(n for n, _ in inputs), jump_heights=heights,
                  single_run=dict(frames=sum(n for n, _ in single_inputs), **single_stats), **stats)
    (OUT / "clear.json").write_text(json.dumps(inputs) + "\n")
    (OUT / "singles.json").write_text(json.dumps(single_inputs) + "\n")
    (OUT / "checks.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report))
    print(f"{len(ROUTES)} rooms twice, no damage, score and record, restart, hops, grace, "
          "buffer, drop, seal expiry, pause, natural death and retry passed.")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else BUILT)
