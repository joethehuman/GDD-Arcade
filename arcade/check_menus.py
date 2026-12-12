"""Run the independent game routes through the map UI, then power cycle."""

import json
import re
import tempfile
from pathlib import Path

from check import GAMES, LINK, VARS
from check_routes import FAST_CAST, crossing, magic
from pyboy import PyBoy

ROM = Path("build/arcade/arcade.gbc")
OUT = ROM.parent / "selector"
OUT.mkdir(exist_ok=True)
SYM = dict(LINK)
DIGITS = int(re.search(r"^DEF MenuDigits EQU (\d+)$", (ROM.parent / "menu.inc").read_text(), re.MULTILINE)[1])


def boot():
    global p, m
    p = PyBoy(str(cart), window="null", sound_emulated=True, log_level="ERROR")
    p.set_emulation_speed(0)
    m = p.memory
    step(300)


def step(n):
    p.tick(n, True, True)


def press(button, wait=24):
    p.button_press(button)
    step(4)
    p.button_release(button)
    step(wait)


def shot(name):
    p.screen.image.save(OUT / (name + ".png"))


def slots():
    return [m[0xFF90 + i * 16] for i in range(3)]


def shown_record():
    # Read the visible map in VRAM bank zero, even if its artwork uses bank one.
    base = 0x9C00 if m[0xFF40] & 8 else 0x9800
    start = base + 14 * 32 + 13
    tiles = m[0, start : start + 7]
    assert all(DIGITS <= t < DIGITS + 10 for t in tiles)
    return int("".join(str(t - DIGITS) for t in tiles))


def menu_press(button, frames=16):
    # A page turn should never expose an empty or disabled display.
    for n in range(frames):
        if n == 0:
            p.button_press(button)
        if n == 3:
            p.button_release(button)
        step(1)
        assert m[0xFF40] & 128 and len(p.screen.image.getcolors()) > 1


def navigate():
    menu_press("b")
    shot("locked")
    menu_press("left")
    assert m[SYM["sCursor"]] == 2
    menu_press("up")
    assert m[SYM["sCursor"]] == 8
    menu_press("a")
    shot("goal")
    menu_press("right")
    assert m[SYM["sCursor"]] == 0
    menu_press("b")
    menu_press("b")
    assert not m[SYM["hArcadeReady"]]
    menu_press("start")
    assert m[SYM["hArcadeReady"]]
    menu_press("a")
    # Launch waits for neutral. Select cancels, and holding both keys must
    # neither launch the game nor send the player straight to the gallery.
    p.button_press("a")
    step(12)
    assert not m[SYM["hArcadeGame"]]
    p.button_press("select")
    step(18)
    p.button_release("select")
    step(6)
    assert not m[SYM["hArcadeReady"]]
    p.button_release("a")
    step(12)
    assert m[SYM["hArcadeReady"]] and slots() == [0, 0, 0]


def play_route(i, commands, replay=False):
    game = GAMES[i]
    p.button_press("a")
    step(6)
    p.button_release("a")
    held = set()
    for j, (length, keys) in enumerate(commands):
        if replay and i == 1 and j == 1:
            continue  # Practice skips the opening instructions and their A press.
        for key in held - set(keys):
            p.button_release(key)
        for key in set(keys) - held:
            p.button_press(key)
        held = set(keys)
        step(length if j else length - game.shorten)
        if replay:
            if m[VARS[game][game.mode]] == game.end:
                break
            continue
        stage = slots()[i]
        if (i, stage) in ((0, 13), (1, 4), (2, 4), (1, 2)) and (i, stage) not in snapshots:
            snapshot((i, stage))
        if i == 2 and m[0xC0AF] == 1 and "gate" not in snapshots:
            snapshot("gate")
    for key in held:
        p.button_release(key)
    step(24)
    assert m[VARS[game][game.mode]] == game.end
    assert m[SYM["sPractice"]] == replay
    shot(("replay-" if replay else "clear-") + game.name)


def finish_replays(routes, data):
    # Select the first stage on each mid-campaign map, complete it, then
    # leave via the result prompt. Check even the unused portion of SRAM.
    for i, (commands, _) in enumerate(routes):
        if i:
            press("down")
        press("a")
        for key in ("up", "up") if i == 0 else ("up", "left", "left"):
            press(key)
        assert m[SYM["sCursor"]] == 1
        play_route(i, commands, replay=True)
        press("a", 42)
        assert slots() == [13, 4, 4]
        assert m[SYM["hArcadeReady"]] and not m[SYM["hFresh"]]
        snapshot("practice")
        assert snapshots["practice"] == data, GAMES[i].name + " replay changed SRAM"


def exercise():
    boot()
    shot("title")
    navigate()
    assert slots() == [0, 0, 0]
    routes = [
        magic({2, 5, 7, 10, 11, 13, 16, 17}),
        (json.loads(Path("survival/fast-cast.json").read_text()), FAST_CAST),
        crossing(),
    ]
    for i, (commands, expected) in enumerate(routes):
        if i:
            press("down")
        press("a")
        press("right")
        assert m[0xFFC1] == 1, "locked stage selectable"
        play_route(i, commands)
        assert slots()[i] == 255
        p.button_press("select")
        for _ in range(24):
            step(1)
            assert m[0xFF40] & 128, "LCD blanked during return to picker"
        assert not (m[0xFF4D] & 128) and not any(m[0xFE00:0xFEA0])
        assert not m[SYM["hArcadeReady"]] and not m[SYM["hArcadeGame"]]
        p.button_release("select")
        step(36)
        assert m[SYM["hArcadeReady"]] and m[SYM["hArcadeChoice"]] == i + 1
        assert shown_record() == expected[-1]
        assert m[SYM["hFresh"]] == (6, 7, 9)[i]
        shot(f"record-{i}")
    menu_press("select")
    assert m[SYM["sCursor"]] == 8 and not m[SYM["hFresh"]]
    assert m[0xFFC5] == 36 and m[0xFFD0] == 9
    shot("all")
    menu_press("a")
    shot("earned")
    menu_press("select")
    assert m[SYM["hArcadeReady"]]
    p.stop()
    boot()
    assert not m[SYM["hFresh"]], "announced an old trophy"
    press("b")
    assert slots() == [255] * 3
    press("b")
    press("a")
    assert slots() == [255] * 3
    p.stop()

    # Compose one mid-campaign save from three unmodified channel records.
    data = snapshots[0, 13][:64] + snapshots[1, 4][64:128] + snapshots[2, 4][128:]
    ram.write_bytes(data)
    boot()
    press("a")
    assert slots() == [13, 4, 4]
    shot("picker")
    press("select")
    shot("awards")
    press("b", 36)
    press("a")
    shot("map")
    press("left")
    press("a", 90)
    assert m[0xC172] == 11 and m[0xFFC0] == 1
    press("select", 40)
    finish_replays(routes, data)
    p.stop()
    assert ram.read_bytes() == data, "replay changed SRAM"
    boot()
    press("a")
    for i, (addr, length) in enumerate(((0xC176, 3), (0xD310, 10), (0xC0AB, 3))):
        if i:
            press("down")
        press("a")
        slot = 0xFF94 + 16 * i
        entry = m[slot : slot + length]
        press("a", 75)
        assert m[addr : addr + length] == entry
        press("select", 40)
    p.stop()
    ram.write_bytes(snapshots[1, 2])
    boot()
    press("a")
    press("down")
    press("a")
    press("a", 75)
    assert m[0xD302] == 2
    press("a", 55)
    assert m[0xD310] == 1
    p.stop()
    ram.write_bytes(snapshots["gate"])
    boot()
    press("a")
    press("up")
    press("a")
    bits = m[0xFFB7]
    press("a", 75)
    assert m[0xC0AF] == 1 and m[0xC0AE] == bits
    p.stop()
    # Simulate an incomplete write on the latest of two alternate copies.
    broken = bytearray(data)
    newest = 32 if broken[32] == 13 else 0
    broken[newest + 18] = 0
    ram.write_bytes(broken)
    boot()
    press("a")
    assert slots() == [12, 4, 4]
    p.stop()


def snapshot(key):
    # Enable the SRAM read window between input chunks, then close it.
    m[0] = 10
    snapshots[key] = bytes(m[0xA000:0xC000])
    m[0] = 0


with tempfile.TemporaryDirectory() as tmp:
    cart = Path(tmp) / "menus.gbc"
    cart.write_bytes(ROM.read_bytes())
    ram = Path(str(cart) + ".ram")
    snapshots = {}
    exercise()
    print("36 stages / 9 awards / reboot / replay isolation / pending upgrade / gate / recovery passed")
