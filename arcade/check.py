"""Run real joypad clears through the menu and compare with all three originals.

Use make check-arcade. No cartridge patches, memory writes, save files or
checkpoints. Game symbols can share names because RAM is overlaid. Read
their private address lists and confirm the addresses in the combined link.
"""
from collections import namedtuple
from contextlib import closing
from hashlib import sha256
from importlib.metadata import version
from pathlib import Path
import json
import sys

from pyboy import PyBoy

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "crossing"))
from magic import check as platform
from crossing.playtest import Driver, route

OUT = Path("build/arcade")
ROM = OUT / "arcade.gbc"
Game = namedtuple("Game", "number name rom sym shorten stage mode tick line score best initial play dead end")


def labels(path):
    return [(name, int(address.split(":")[1], 16))
            for line in path.read_text().splitlines() if line and line[0] != ";"
            for address, name in [line.split()]]


GAMES = [
    Game(1, "magic", "magic/Magic Platformer.gbc", "magic/game.sym", 64, "wStage", "wMode",
         "wFrame", "wCpuLine", "wScore", "wBest", 0, 1, 2, 4),
    Game(2, "survival", "survival/arcade-survival.gbc", "survival/game.sym", 64, "wave", "mode",
         "logicTick", "lastLine", "score", "best", 0, 1, 3, 4),
    Game(3, "crossing", "dungeon-crossing.gbc", "dungeon-crossing.sym", 64, "wStage", "wMode",
         "wFrame", "wLogicLY", "wScore", "wBest", 1, 0, 1, 3),
]
# Explicit expectations are independent of the emulator under test. A new
# room, award or route must also update the scoreboard for that run.
SCORES = {
    "magic": platform.SCORES,
    "survival": (4350, 12710, 22270, 32210, 42230, 51360, 61900, 74050, 82770),
    "crossing": (1150, 2270, 3400, 4460, 5580, 6750, 7860, 9040, 10200),
}
LINK = set(labels(ROM.with_suffix(".sym")))
MENU = {k: v for k, v in LINK if k.startswith("hArcade")}
VARS = {g: dict(labels(Path("build") / g.sym)) for g in GAMES}
for game, symbols in VARS.items():
    for name, addr in symbols.items():
        if addr >= 0xc000:
            assert (name, addr) in LINK, (game.name, name, addr)


def tape(game):
    if game.name == "magic":
        return list(platform.decode(platform.CLEAR))
    if game.name == "survival":
        return json.loads(Path("survival/clear.json").read_text())
    # Generate once on the standalone. Replay the fixed buttons verbatim.
    driver = Driver(Path("build") / game.rom)
    try:
        route(driver, [1, 0, 2])
        return driver.record
    finally:
        driver.stop()


class Pad:
    def __init__(self, rom):
        self.g = PyBoy(str(rom), window="null", log_level="ERROR", sound_emulated=True)
        self.g.set_emulation_speed(0)
        self.m = self.g.memory
        self.held = set()
        self.record = []

    def close(self):
        self.g.stop(save=False)

    def press(self, keys):
        now = set(keys)
        for button in sorted(self.held - now):
            self.g.button_release(button)
        for button in sorted(now - self.held):
            self.g.button_press(button)
        self.held = now

    def advance(self, count=1):
        assert self.g.tick(count, True, True)
        keys = sorted(self.held)
        if self.record and self.record[-1][1] == keys:
            self.record[-1][0] += count
        else:
            self.record.append([count, keys])

    def step(self, count, *keys):
        self.press(keys)
        self.advance(count)

    def pixels(self):
        return self.g.screen.ndarray.tobytes()

    def menu(self, field):
        return self.m[MENU["hArcade" + field]]

    def packed(self, addr):
        return int.from_bytes(bytes(self.m[addr:addr+3]), "little")

    def digits(self, game):
        addr = 0x9800 + 32 * (2 + 3 * game.number) + 12
        return bytes(self.m[addr:addr+7])

    def bank(self, number):
        data = ROM.read_bytes()
        start = 16384 * number
        assert bytes(self.m[0x4000:0x4040]) == data[start:start+64]

    def choose(self, game, button="a"):
        assert self.menu("Ready") == 1 and self.menu("Game") == 0
        distance = (game.number - self.menu("Choice")) % 3
        if distance:
            self.step(4, "down" if distance == 1 else "up")
            self.step(5)
        assert self.menu("Choice") == game.number
        before = self.pixels()
        self.step(6, button)
        assert self.menu("Ready") == 0 and self.menu("Game") == 0
        assert self.pixels() != before, "no confirmation while held"

    def leave(self, game):
        self.step(25, "select", "a", "down")
        assert self.menu("Game") == self.menu("Ready") == 0
        assert self.menu("Choice") == game.number
        self.step(4)
        self.bank(7)
        assert self.menu("Ready") == 1 and self.menu("Game") == 0
        assert self.m[0xff40] == 0x91 and not (self.m[0xff4d] & 128)
        assert not any(self.m[0xfe00:0xfea0]) and not (self.m[0xff26] & 15)
        assert not any(self.m[0xc000:0xcf00]) and not any(self.m[0xd000:0xdfff])


def objects(pad):
    lcd = pad.m[0xff40]
    if not lcd & 2:
        return 0, 0
    height = 16 if lcd & 4 else 8
    rows = sorted(y for y in pad.m[0xfe00:0xfea0:4] if 16-height < y < 160)
    peak = first = 0
    for i, y in enumerate(rows):
        while y - rows[first] >= height:
            first += 1
        peak = max(peak, i - first + 1)
    return len(rows), peak


def video_page(pad, bank):
    # PyBoy 2.7 validates the exclusive end of a slice as a VRAM address.
    return bytes(pad.m[bank, 0x8000:0x9fff]) + bytes([pad.m[bank, 0x9fff]])


def player_pose(pad, game, frame, first_tile):
    """The first four entries must form a complete 16 x 16 player.

    Detect a missing rise, unintentional blink, dropped quadrant or
    out-of-bounds anchor even if both builds exhibit the same regression.
    """
    assert pad.m[0xff40] & 0x86 == 0x82
    data = pad.m[0xfe00:0xfe10]
    tiles = sorted(data[2::4])
    assert tiles[0] in range(first_tile, first_tile+24, 4), (game.name, frame, data)
    assert tiles == list(range(tiles[0], tiles[0]+4)), (game.name, frame, data)
    x, y = min(data[1::4]), min(data[0::4])
    assert 8 <= x <= 152 and 16 <= y <= 144, (game.name, frame, x, y)
    assert set(zip(data[1::4], data[::4])) == {(x+dx, y+dy)
        for dx in (0, 8) for dy in (0, 8)}, (game.name, frame, data)
    return tiles[0]


def compare(pad, game, commands, expected=None):
    source = Path("build") / game.rom
    commands = list(commands)
    address = VARS[game]
    assert commands[0][1] == [] and commands[0][0] > game.shorten
    pad.choose(game)
    count = busy = line = peak = crossing_load = 0
    scores = SCORES[game.name] if expected is None else expected
    stages, events, results, verified_vram = {}, [], {}, []
    poses = {}
    first_tile = (0, 80, next(int(s.split()[-1]) for s in Path("build/crossing.inc")
                         .read_text().splitlines() if s.startswith("DEF TDonutSide EQU")))[game.number-1]
    last_state = None
    previous = None
    end = 0xdfff if game.number == 2 else 0xd000
    low = end
    with closing(Pad(source)) as ref:
        # Skip only the standalone boot time. First and all subsequent
        # button presses are identical from the first active game tick.
        ref.step(game.shorten)
        commands[0] = (commands[0][0] - game.shorten, [])
        for frames, keys in commands:
            pad.press(keys)
            ref.press(keys)
            for _ in range(frames):
                ref.advance()
                pad.advance()
                frame = ref.g.frame_count
                if frame < 80:
                    continue
                count += 1
                assert pad.menu("Game") == game.number
                assert (pad.m[0xff4d] & 128 != 0) == (game.number == 2)
                assert pad.pixels() == ref.pixels(), ("pixels", game.name, frame)
                if pad.m[0xff40] & 2:
                    assert pad.m[0xfe00:0xfea0] == ref.m[0xfe00:0xfea0], ("OAM", game.name, frame)
                assert pad.m[0xff10:0xff26] == ref.m[0xff10:0xff26], ("APU", game.name, frame)
                for key in (game.mode, game.stage, game.tick):
                    k = address[key]
                    assert ref.m[k] == pad.m[k], (key, game.name, frame)
                for key in (game.score, game.best):
                    k = address[key]
                    assert pad.packed(k) == ref.packed(k), (key, game.name, frame)
                low = min(low, pad.g.register_file.SP)
                visible, per_line = objects(pad)
                busy = max(busy, per_line)
                peak = max(peak, visible)
                mode, tick = pad.m[address[game.mode]], pad.m[address[game.tick]]
                level = pad.m[address[game.stage]] - game.initial + 1
                assert 1 <= level <= len(scores), (game.name, frame, level)
                assert mode != game.dead, ("expected a clean route", game.name, level, frame)
                state = level, mode
                if state != last_state:
                    events.append(dict(frame=frame, level=level, mode=mode))
                    last_state = state
                # Settle all outstanding DMA before checking both map buffers,
                # including tiles that the selected LCD map does not show.
                if frame == events[-1]["frame"] + 24:
                    for bank in (0, 1):
                        assert video_page(pad, bank) == video_page(ref, bank), (
                            "VRAM", game.name, level, mode, frame, bank)
                    verified_vram.append(frame)
                if mode in ((2, 6, 4) if game.number == 2 else (game.end,)):
                    results[level] = int(format(pad.packed(address[game.score]), "x")) * 10
                if game.number == 3:
                    crossing_load = max(crossing_load, pad.m[address[game.line]])
                    assert crossing_load < 144
                    assert 144 <= pad.m[address["wUploadLY"]] < 154
                if mode == game.play:
                    pose = player_pose(pad, game, frame, first_tile)
                    poses[pose] = poses.get(pose, 0) + 1
                    sample = stages.setdefault(level, dict(first=frame, ticks=0, line=0,
                                                           peak_objects=0, peak_row=0))
                    sample["ticks"] += 1
                    sample["peak_objects"] = max(sample["peak_objects"], visible)
                    sample["peak_row"] = max(sample["peak_row"], per_line)
                    if previous is not None:
                        assert (tick - previous) % 256 == 1, ("cadence", game.name, frame)
                        line = max(line, pad.m[address[game.line]])
                        sample["line"] = max(sample["line"], pad.m[address[game.line]])
                    previous = tick
                else:
                    previous = None
    assert list(stages) == list(range(1, len(scores)+1)), stages
    assert list(results) == list(stages) and tuple(results.values()) == scores, results
    assert pad.m[address[game.mode]] == game.end
    assert busy <= 10 and peak <= 40 and line < 144
    pad.bank(game.number)
    raw = pad.packed(address[game.score])
    assert raw == pad.packed(address[game.best])
    points = int(format(raw, "x")) * 10
    assert points == scores[-1]
    # Both stack reservations start zeroed. A nonzero byte is evidence of a
    # write. Zero-valued pushes and short calls between samples may be deeper.
    stack = bytes(pad.m[end-255:end])
    touched = len(stack.lstrip(b"\0"))
    assert end - low < 255 and touched < 255
    pad.g.screen.image.save(OUT / f"{game.name}-win.png")
    pad.leave(game)
    assert pad.packed(MENU["hArcadeBest"] + (game.number-1)*3) == raw
    assert pad.digits(game) == f"{points:07}".encode()
    return dict(standalone_sha256=sha256(source.read_bytes()).hexdigest(),
                matching_frames=count, score=points, max_objects=peak, max_per_line=busy,
                levels=stages, states=events, vram_checks=verified_vram, results=results,
                player_pose_frames=poses, player_frames=sum(poses.values()),
                latest_play_line=line, latest_crossing_line=crossing_load or None,
                sampled_stack_bytes=end-low, nonzero_stack_depth=touched)


def switching(pad):
    original = bytes(pad.m[MENU["hArcadeBest"]:MENU["hArcadeBest"]+9])
    # Starting with C selected, cover every directed pair including A→A,
    # B→B and C→C. Alternate the two launch buttons and release late.
    counts = [0, 0, 0]
    for n, number in enumerate((3, 2, 1, 2, 2, 3, 1, 1, 3)):
        game = GAMES[number-1]
        fields = VARS[game]
        pad.choose(game, "start" if n % 2 else "a")
        pad.step(8, "left")
        assert pad.menu("Game") == 0 and pad.menu("Choice") == number
        pad.step(25)
        pad.bank(number)
        assert pad.menu("Game") == number and pad.m[fields[game.stage]] == game.initial
        assert pad.packed(fields[game.score]) == 0 and pad.packed(fields[game.best]) > 0
        pad.step(4, ("right", "a", "up")[number-1])
        pad.step(7)
        assert pad.m[fields[game.mode]] == game.play
        counts[number-1] += 1
        if counts[number-1] == 2:
            pad.step(3, "start")
            pad.step(12)
            assert pad.m[fields[game.mode]] == (4 if number == 3 else 5)
        elif counts[number-1] == 3:
            for _ in range(150):
                if pad.m[fields[game.mode]] == game.dead:
                    break
                pad.step(10)
            assert pad.m[fields[game.mode]] == game.dead, game.name
        pad.leave(game)
        assert bytes(pad.m[MENU["hArcadeBest"]:MENU["hArcadeBest"]+9]) == original


def loading_exits(rom, game, commands, states):
    # One-frame Select taps while ordinary pad sampling is interrupted by a
    # stage load. Counts refer to the unshortened standalone route. Check
    # short taps around both the first and final stage transfers.
    transfers = [event["frame"] for a, event in zip(states, states[1:]) if event["level"] > a["level"]]
    assert len(transfers) == len(SCORES[game.name]) - 1
    targets = sorted({n + offset for n in (transfers[0], transfers[-1]) for offset in (0, 1, 2)})
    if game.number == 2:
        targets.extend((states[1]["frame"] + 1, states[-1]["frame"] + 2))
    for target in targets:
        with closing(Pad(rom)) as pad:
            pad.step(415)
            pad.choose(game)
            left = target - game.shorten - 1
            for index, (count, keys) in enumerate(commands):
                size = min(left, count - (0 if index else game.shorten))
                pad.step(size, *keys)
                left -= size
                if not left:
                    break
            assert not left and pad.menu("Game") == game.number
            expected = pad.packed(VARS[game][game.best])
            pad.step(1, "select")
            pad.step(20)
            assert pad.menu("Game") == 0 and pad.menu("Ready") == 1, (game.name, target)
            assert pad.packed(MENU["hArcadeBest"] + 3*(game.number-1)) == expected
            assert not (pad.m[0xff26] & 15) and not pad.g.sound.ndarray[:800].any()
    return targets


def main(rom):
    assert rom.read_bytes() == ROM.read_bytes(), "review copy differs from the linked cartridge"
    report = dict(pyboy=version("pyboy"), sha256=sha256(rom.read_bytes()).hexdigest())
    with closing(Pad(rom)) as pad:
        pad.step(415, "a", "down")
        assert pad.menu("Game") == 0 and pad.menu("Ready") == 0
        pad.step(6)
        assert pad.menu("Choice") == 1 and pad.menu("Ready") == 1
        assert all(pad.digits(g) == b"0000000" for g in GAMES)
        pad.g.screen.image.save(OUT / "menu.png")
        for game in GAMES:
            commands = tape(game)
            (OUT / (game.name + "-inputs.json")).write_text(json.dumps(commands)+"\n")
            report[game.name] = compare(pad, game, commands)
            entry = report[game.name]
            entry["select_taps"] = loading_exits(rom, game, commands, entry["states"])
            print(game.name, "frames", entry["matching_frames"], "results", entry["results"],
                  "line", entry["latest_play_line"], "taps", len(entry["select_taps"]), flush=True)
        pad.g.screen.image.save(OUT / "records.png")
        switching(pad)
        assert [int(pad.digits(g)) for g in GAMES] == [SCORES[g.name][-1] for g in GAMES]
        (OUT / "inputs.json").write_text(json.dumps(pad.record) + "\n")
    (OUT / "checks.json").write_text(json.dumps(report, indent=2) + "\n")
    print("All stage clears matched. Select, button release, every switch pair and records passed.")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else ROM)
