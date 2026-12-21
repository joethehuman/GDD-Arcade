"""Controller routes, stage records, full-stage retries and cold boots. Run make check-menus.

An optional path must be a byte-identical review copy of the linked ROM.
Every boot uses an in-memory cartridge. Only synthetic or play-earned
test data from this run enters the emulator.
"""

from contextlib import contextmanager
from hashlib import sha256
from itertools import product
import json
from pathlib import Path
import sys

from check import GAMES, ROM, VARS, platform
from check_profiles import (BESTS, CREDIT, EXTRA, LENGTHS, MAGIC_VERSION, ROOM_STAGE, SKILL, STARS,
                            SYM, bcd, boot, boundaries, convert_rooms, encode, fresh_start,
                            points, recover, room_save, without_stars)
from check_routes import ORDERS
from routes import NAMES as STAGE_NAMES
from magic.stages import STAGES as ROOMS
from interface import UI_ICE, UI_NIGHT, UI_RED
from crossing.playtest import Driver, cross, projected, run_tracks


def field(c, game, name):
    return c.m[VARS[GAMES[game]][name]]


def live(c, game):
    g = GAMES[game]
    score, best = [VARS[g][s] for s in (g.score, g.best)]
    return points(c.m[score:score+3]), points(c.m[best:best+3])


def check_heading(c, stage, word):
    """Read the shared STAGE prefix, number and suffix without clipping."""
    expected = bytes(range(102, 107)) + str(stage).encode() + bytes(range(word, word+5))
    assert bytes(c.m[0, 0x9c24:0x9c30]).rstrip(b" ") == expected


def result(c, game, attempt, best, total, improved=True, gain=None):
    """Verify the displayed numbers in the actual active tile map."""
    assert live(c, game) == (attempt, best)
    assert c["sRecord"] == improved
    assert min(sum(c.records(game)), 9_999_990) == total
    base = 0x9c00 if c.m[0xff40] & 8 else 0x9800
    assert c.m[0xff40] == 0x89, "expected the signed scorecard page"
    # Both numbers stay in place on every saved clear. Check both
    # halves of each tall digit and the blanks around them, including
    # at seven digits, so a leftover credit or previous best fails.
    def line(n):
        start = base + n*32
        return bytes(c.m[0, start:start+20])

    labels = 4
    assert line(labels) == b"  STAGE     TOTAL   "
    for row, offset in ((labels+1, 0), (labels+2, 10)):
        expected = bytearray(b" " * 20)
        for center, value in ((5, attempt), (15, total)):
            digits = bytes(offset+int(x) for x in str(value))
            left = center - (len(digits)+1)//2
            expected[left:left+len(digits)] = digits
        assert line(row) == expected, (game, line(row), expected)
        start = base + row*32
        assert [bool(attr & 8) for attr in c.m[1, start:start+20]] == [
            t != 32 for t in expected]
    if improved:
        assert best == attempt
        assert line(8)[3:17] == b"NEW STAGE BEST"
        assert line(8)[2] == line(8)[17] in (1, 2, 32)
        # The internal credit is still exact, even though it is no
        # longer a third player-facing number.
        credit = attempt if gain is None else gain
        assert points(c.m[SYM["sGain"]:SYM["sGain"]+3]) == credit
    else:
        target = b"MATCHED BEST" if best == attempt else f"BEST {best}".encode()
        assert line(8).strip() == target
    if c["sCursor"] != LENGTHS[game]:
        check_heading(c, c["sCursor"], 114)
    assert points(c.profile(game)[1:4]) == total
    c.copies(game)


def ribbon(c, trophies):
    """Check each streamed title and index as the result changes in place."""
    assert c["hResult"] == len(trophies)
    rom = ROM.read_bytes()
    for i, trophy in enumerate(trophies):
        if i:
            c.step(110)
        label = 0x9c00 + 14*32
        assert c.m[0, label+1] == 3
        assert bytes(c.m[0, label+16:label+19]) == f"{i+1}/{len(trophies)}".encode()
        start = 14*0x4000 + SYM["ResultWords"] + 224*(trophy-1)
        assert bytes(c.m[1, 0x9720:0x9800]) == rom[start:start+224], trophy
        assert all(attr & 8 for attr in c.m[1, label+2:label+16])
        assert c.m[0, label+2:label+16] == list(range(114, 128))
        c.shot(f"award-{trophy:02}")


def menu_press(c, button, frames=21):
    for t in range(frames):
        c.step(1, *([button] if t < 3 else []))
        assert c.m[0xff40] & 128 and len(c.p.screen.image.getcolors()) > 1


def transitions(image):
    """A complete logo on every intervening frame, even on a quick return."""
    crown = None
    for game, budget in enumerate((6, 5, 8)):
        with boot(image) as c:
            c.picker(game)
            c.map(game)
            c.step(3, "a")
            for keys in ((), ("select",)):
                seen = 0
                for i in range(16):
                    c.step(1, *(keys if i == 0 else ()))
                    assert c.m[0xff40] & 128
                    frame = c.p.screen.image
                    colors = len(frame.getcolors())
                    assert colors > 1, (game, keys, i)
                    if colors == 4:
                        if crown is None:
                            crown = frame.tobytes()
                            c.shot("transition")
                        assert frame.tobytes() == crown
                        seen += 1
                assert 0 < seen <= budget, (game, keys, seen)
            assert c["hArcadeReady"] and not c["hArcadeGame"]
            assert not any(c.ram())


def display_rgb(code):
    """PyBoy expands the cartridge's five-bit channels with three zero bits."""
    return tuple(v & 0xf8 for v in bytes.fromhex(code))


# Preserve logical IDs while checking display order independently of the compiler.
SHELVES = (2, 0, 1, 3, 4, 7, 5, 6, 8, 15, 16, 17, 9, 10, 11, 12, 13, 14)


def picker_segments(c, counts):
    """Every position, including the active row, uses ice only for clears."""
    for game, stages in enumerate(LENGTHS):
        y = 35 + 32*((game+1) % 3)
        step = 72 // stages
        for i in range(stages):
            color = c.p.screen.image.getpixel((37 + i*step, y))[:3]
            assert (color == display_rgb(UI_ICE)) == (i < counts[game])


def saved_order(image):
    """Mixed progress exposes swapped rows even after migrating an older save."""
    data = room_save(4, 5, 8)
    with boot(image, data) as c:
        c.tap("a")
        for key, game in (("down", 2), ("right", 0), ("down", 1), ("up", 2), ("left", 1)):
            assert c["hArcadeChoice"] == game+1
            picker_segments(c, (2, 5, 8))
            assert c.picker_score() == sum(c.records(game))
            c.map(game, (3, 6, 9)[game])
            c.tap("b")
            c.tap(key)
        assert c["hArcadeChoice"] == 1 and c.ram() == data


def shelf_stars(c, unread):
    """The saved star ID follows its carving, even across a change of shelf."""
    star = next(int(line.split()[-1]) for line in (ROM.parent / "menu.inc").read_text().splitlines()
                if line.startswith("DEF NewStar "))
    base = 0x9c00 if c.m[0xff40] & 8 else 0x9800
    for i in range(9):
        tile = c.m[0, base + (3+3*(i//3))*32 + 6+6*(i%3)]
        assert (tile == star) == (SHELVES[c["sPage"]+i]+1 in unread)


def opening(c):
    c.shot("title")
    menu_press(c, "b")  # No parent. Select opens trophies here and in the picker.
    assert not c["sTarget"]
    menu_press(c, "select")
    assert c["sCursor"] == 2
    c.shot("locked")
    back = (118, 128, 126, 136)
    keycap = c.p.screen.image.crop(back)
    assert sorted(n for n, _ in keycap.getcolors()) == [17, 47]
    goals_button = keycap.tobytes()
    menu_press(c, "left")
    assert c["sCursor"] == 1
    menu_press(c, "up")
    assert c["sCursor"] == 8
    menu_press(c, "start")
    assert c["sCursor"] == 14 and c["sPage"] == 9
    assert c.p.screen.image.crop(back).tobytes() == goals_button, "Skills clipped B"
    c.shot("skills")
    menu_press(c, "a")
    c.shot("skill-goal")
    for key in ("up", "down"):
        menu_press(c, key)
        assert c["sCursor"] == 14
    menu_press(c, "right")
    assert c["sCursor"] == 2
    menu_press(c, "b")
    menu_press(c, "b")
    assert not c["hArcadeReady"]
    menu_press(c, "start")
    assert c["hArcadeReady"]
    c.shot("fresh")
    picker_segments(c, (0, 0, 0))
    assert c["hArcadeChoice"] == 3
    menu_press(c, "down")
    assert c["hArcadeChoice"] == 1
    menu_press(c, "a")
    menu_press(c, "right")
    assert c["sCursor"] == c["sLimit"] == 1
    c.step(12, "a")
    assert not c["hArcadeGame"]
    c.step(24, "a", "select")
    c.step(8, "a")
    assert not c["hArcadeReady"]
    c.step(12)
    assert c["hArcadeReady"] and not c["sTotal"]
    assert not any(c.ram())


def room(c, script):
    for n, keys in platform.decode(script):
        c.step(n, *keys)


def loss_card(c, game):
    """A loss shows the stage and portrait. Only a clear posts a score."""
    stage = c["sCursor"]
    assert c["hCardKind"] == 4 and c.records(game)[stage-1] == live(c, game)[1]
    title = card_row(c, 1)
    assert title[6:14] == b"YOU DIED" and title[4] == title[15] == 119
    # Check the actual screen. Equal tile IDs can still use different game palettes.
    ink = c.p.screen.image.crop((48, 8, 112, 16)).convert("RGB")
    assert sorted(ink.getcolors()) == [(106, display_rgb(UI_RED)), (406, display_rgb(UI_NIGHT))]
    assert card_row(c, 10).strip() == b"MONGO IS APPALLED!"
    label = f"STAGE {stage}"
    name = STAGE_NAMES[game][stage-1]
    if game == 0:
        index = field(c, 0, "wStage")
        label += f"   ROOM {index%2+1}"
        name = ROOMS[index]["name"].upper()
    if game == 1:
        if field(c, 1, "objective") == 3:
            label += "   " + {8: "CHAMPION", 9: "VRAH"}.get(stage, "BOSS")
        else:
            label += f"   WAVE {field(c, 1, 'bout')}"
    assert card_row(c, 12).strip() == label.encode()
    assert card_row(c, 14).strip() == name.encode()
    for y in range(18):
        if y != 14:  # BEST IN SHOW is a Magic room name.
            row = card_row(c, y)
            assert b"SCORE" not in row and b"BEST" not in row
    # The title strip doubles as the portrait, including on return from Upgrades.
    image = ROM.read_bytes()
    pose = bytes(c.m[1, 0x9720:0x9800])
    offsets = [14*0x4000 + SYM["Ghost"+key] for key in ("High", "Down", "Low", "Up")]
    assert any(pose == image[i:i+14*16] for i in offsets)


def interval(c, script, points_so_far, wait=40):
    """Only the second room may publish progress or a new skill."""
    previous = c.ram()
    index = field(c, 0, "wStage")
    stage = c["sCursor"]
    assert index == (stage-1)*2
    assert STAGE_NAMES[0][stage-1] in [r["name"].upper() for r in ROOMS[index:index+2]]
    best = live(c, 0)[1]
    room(c, script)
    assert card_row(c, 1)[4:16] == b"ROOM 1 CLEAR"
    assert card_row(c, 4).strip() == ROOMS[index]["name"].upper().encode()
    assert card_row(c, 6).strip() == f"SCORE {points_so_far}".encode()
    assert card_row(c, 12).strip() == f"STAGE {stage}   ROOM 2".encode()
    assert card_row(c, 13).strip() == ROOMS[index+1]["name"].upper().encode()
    hp = field(c, 0, "wHp")
    assert card_row(c, 10).strip() == (b"***" if hp == 3 else b"+1 HEART")
    assert c.ram() == previous and not c["hResult"]
    c.shot(f"stage-{stage:02}-interval")
    if wait:
        c.step(wait, "a")
    else:
        c.step(160)  # automatic advance
    c.step(4)
    assert c["sCursor"] == stage and field(c, 0, "wStage") == index+1
    assert live(c, 0) == (points_so_far, best) and c.ram() == previous
    assert field(c, 0, "wMode") == 0 and not field(c, 0, "wTicks")
    assert field(c, 0, "wHp") == min(hp+1, 3)


# Finish Moon Court on the last heart, then earn 100 and lose in Furnace.
LAST_HEART = ("1:a 198 36:lab 15:b 11:lab 15:rab 67:rb 30:lab 19:bd 15:ab 15:lab 18:rb 24:b "
              "15:ab 13:lab 30:ab 15:b 15:bd 13:rb 19:bd 15:rab 26:rb 26:lab 15:ab "
              "32:lab 24:rb 15:b 15:lab 18:rb 63")
FURNACE_LOSS = "24:b 30:ra 8:a 18:ra 625:r"


def magic_start(c, stage, best=0):
    assert c["sCursor"] == stage and field(c, 0, "wStage") == (stage-1)*2
    assert live(c, 0) == (0, best)
    assert field(c, 0, "wHp") == 3 and field(c, 0, "wSeconds") == 40
    for name in ("Mode", "Ticks", "Fraction", "StormPhase", "Guard", "Pounces", "Combo",
                 "Longest", "PairChain", "Sweeps", "Buffered", "CastBuffer"):
        assert not field(c, 0, "w"+name), name


def magic_retry(image):
    with boot(image) as c:
        c.picker(0)
        c.map(0)
        c.launch()
        c.step(1, "right")
        c.step(555)
        loss_card(c, 0)
        c.step(35, "a")
        c.step(4)
        magic_start(c, 1)
        for _ in range(2):
            interval(c, LAST_HEART, 1080)
            assert field(c, 0, "wHp") == 2
            c.tap("start", 6)
            assert card_row(c, 4).strip() == b"FURNACE"
            assert card_row(c, 9).strip() == b"ROOM 2   5 LEFT"
            c.tap("start", 6)
            room(c, FURNACE_LOSS)
            loss_card(c, 0)
            assert live(c, 0) == (1180, 0) and not any(c.ram())
            c.step(45, "a")
            c.step(5)
            magic_start(c, 1)
        interval(c, LAST_HEART, 1080)
        room(c, platform.ROUTES[1])
        result(c, 0, 5060, 5060, 5060)
        assert c.profile(0)[SKILL:SKILL+3] == bytes((5, 2, 1))
        c.tap("start", 45)
        magic_start(c, 1, 5060)
    # Abandon a Room 1 sweep via the map, then via A. Clear both rooms
    # with singles to prove neither its chain nor its sweep gets banked.
    with boot(image) as c:
        c.picker(0)
        c.map(0)
        c.launch()
        interval(c, platform.ROUTES[0], 2390)
        room(c, FURNACE_LOSS)
        c.tap("b", 42)
        c.launch()
        assert live(c, 0) == (0, 0) and field(c, 0, "wStage") == 0
        assert not any(c.ram())
        interval(c, platform.ROUTES[0], 2390)
        room(c, FURNACE_LOSS)
        loss_card(c, 0)
        assert field(c, 0, "wSweeps") == 1 and field(c, 0, "wPairChain") == 4
        c.tap("a", 15)
        magic_start(c, 1)
        interval(c, platform.SINGLES[0], 740)
        room(c, platform.SINGLES[1])
        result(c, 0, 1560, 1560, 1560)
        assert c.profile(0)[SKILL:SKILL+3] == bytes((1, 3, 0))
        assert b"POUNCE" not in card_row(c, 12)


def magic(c):
    c.map(0)
    c.launch()
    interval(c, platform.SINGLES[0], 740)
    room(c, platform.ROUTES[1])
    result(c, 0, 4720, 4720, 4720)
    assert card_row(c, 12).strip() == b"ONE POUNCE +500"
    c.shot("first-clear")
    older = c.ram()
    c.step(38, "b")
    assert c["sCursor"] == 1 and not c["hArcadeGame"]
    c.step(6)
    assert c["sLimit"] == 2
    c.shot("map-best")
    c.launch()
    assert live(c, 0) == (0, 4720)
    interval(c, platform.ROUTES[0], 2390)
    room(c, platform.ROUTES[1])
    result(c, 0, 6370, 6370, 6370, gain=1650)
    assert card_row(c, 12).strip() == b"TWO SWEEPS +1000"
    c.shot("record")
    newer = c.ram()
    for script, score in ((platform.SINGLES[0], 740), (platform.ROUTES[0], 2390)):
        c.tap("start", 39)
        assert live(c, 0) == (0, 6370)
        interval(c, script, score)
        room(c, platform.ROUTES[1])
        result(c, 0, score+3980, 6370, 6370, False)
        assert c.ram() == newer
        c.shot("best-kept" if score == 740 else "best-tied")
    c.tap("start", 39)
    interval(c, platform.ROUTES[0], 2390, wait=0)
    room(c, FURNACE_LOSS)
    assert field(c, 0, "wMode") == 2 and live(c, 0) == (2490, 6370)
    assert c.ram() == newer
    loss_card(c, 0)
    c.shot("room-loss")
    c.tap("a", 12)
    magic_start(c, 1, 6370)
    c.exit()
    assert c.picker_score() == 6370
    picker_segments(c, (1, 0, 0))
    c.map(0, 1)
    c.tap("right")
    assert c["sCursor"] == 2
    c.shot("room-map")
    c.launch()
    for first in range(2, 18, 2):
        stage = first//2+1
        if stage > 2:
            c.tap("a", 75)
        assert field(c, 0, "wStage") == first and live(c, 0) == (0, 0)
        c.shot(f"room-{first+1:02}")
        subtotal = platform.SCORES[first-1]
        interval(c, platform.ROUTES[first], platform.SCORES[first]-subtotal)
        assert c["sMagic"] == stage-1
        c.shot(f"room-{first+2:02}")
        room(c, platform.ROUTES[first+1])
        assert c["sMagic"] == stage
        total = platform.SCORES[first+1]
        result(c, 0, total-subtotal, total-subtotal, total)
        c.shot(f"stage-{stage:02}-clear")
    assert c.profile(0)[SKILL:SKILL+3] == bytes([7, 3, 1])
    assert card_row(c, 1)[4:16].strip() == b"ALL 9 STAGES"
    assert card_row(c, 10).strip() == b"THE MASQUERADE"
    c.tap("start", 42)
    assert c["sCursor"] == 9 and field(c, 0, "wStage") == 16
    assert live(c, 0) == (0, 27160)
    c.tap("start", 6)
    c.tap("down", 5)
    c.tap("a", 42)
    assert c["sLimit"] == c["sCursor"] == 9 and not c["hArcadeGame"]
    c.tap("b")
    assert c.picker_score() == 130820
    return older, newer


def lightning(image, data):
    """Play the first and last storms with the collection's own prior clears.
    Read both background planes. An early retry must restore the field
    even if the previous strike lives behind the loss screen.
    """
    with boot(image, data) as c:
        c.picker(0)
        c.map(0)
        c.launch()
        def observe():
            return tuple(field(c, 0, "w"+k) for k in
                         ("StormShown", "StormX", "StormWait", "Hp", "X"))

        def arena():
            return tuple(bytes(c.m[i, 0x9820:0x9a20]) for i in (0, 1))

        room_one = arena()
        best = live(c, 0)[1]
        interval(c, platform.ROUTES[16], 13580)
        assert field(c, 0, "wStage") == 17
        clean = arena()
        assert clean != room_one
        c.step(67, "b")
        assert observe()[:2] == (1, 20)
        marked = arena()
        # Only one column in the arena, never the HUD or the floor.
        for plane, original in zip(marked, clean):
            changed = {x for x in range(len(plane)) if plane[x] != original[x]}
            assert changed and changed <= set(range(2, 15*32, 32))
        c.step(6, "right", "b")
        c.step(1)
        assert observe()[1] == 20 and observe()[-1] > 28
        c.shot("magic-mark")
        c.tap("start", 6)
        paused = observe()
        assert field(c, 0, "wMode") == 5
        c.step(80, "left")  # D-pad alone never resumes
        assert observe() == paused and arena() == marked
        c.step(4)
        c.tap("b", 29)
        assert observe()[0:2] == (2, 20) and observe()[3] == 3
        c.shot("magic-strike")
        c.step(20)
        assert arena() == clean and observe()[3] == 3
        c.step(620, "b")
        assert field(c, 0, "wMode") == 2 and observe()[3] == 0
        c.tap("a", 12)
        magic_start(c, 9, best)
        assert arena() == room_one
        interval(c, platform.ROUTES[16], 13580)
        assert arena() == clean
        c.step(99, "b")
        assert observe()[0] == 1 and observe()[3] == 3
        c.step(11, "b")
        assert observe()[0] == observe()[3] == 2
        c.step(32)
        assert observe()[0] == 0 and arena() == clean
        assert c.ram() == data

    # Stay in Bell Tower past the 40-second score bonus. The quiet
    # interval shortens but a sidestep still gets a full second.
    with boot(image, data) as c:
        c.picker(0)
        c.map(0)
        c.tap("up")
        assert c["sCursor"] == 4
        c.launch()
        c.step(211, "b")  # first input wakes the stage
        for i in range(10):
            assert field(c, 0, "wStormPhase") == 1
            assert field(c, 0, "wStormWait") == 60
            c.step(8, "left" if i % 2 else "right", "b")
            if i % 2:
                c.step(1, "right", "b")  # face the floor goblin
            c.step(52 - i % 2, "b")
            assert field(c, 0, "wStormPhase") == 2
            c.step(12, "b")
            assert field(c, 0, "wHp") == 3 and field(c, 0, "wLeft") == 4
            assert (field(c, 0, "wSeconds") == 0) == (i >= 8)
            quiet = 105 if i >= 8 else 210
            assert field(c, 0, "wStormWait") == quiet
            c.step(quiet, "b")
        assert c.ram() == data


def powers(c):
    return tuple(field(c, 1, x) for x in ("rapid", "mongo", "impact"))


LEVELS = EXTRA + 9
PRICING = LEVELS + 2
PRICES = ((3, 4), (2, 3), (1, 2))  # Save order, the reverse of the displayed rows.
MILESTONES = (2000, 6000, 12000, 19000, 26000, 34000, 42000, 50000,
              58000, 66000, 74000, 82000, 90000, 100000, 112000)
NAMES = (b"NONE", b"FAST CAST", b"MONGO", b"DASH BLAST")
COURT_INPUTS = json.loads(Path("arcade/court-inputs.json").read_text())
TOTALS = (5530, 13680, 22790, 33400, 45560, 57580, 73750, 92070, 112290)
REPLAY_GAIN = 10530 - (TOTALS[2] - TOTALS[1])
REPLAY_TOTAL = TOTALS[-1] + REPLAY_GAIN


def court_steps(key):
    """Ticks and held buttons. No state restoration or emulator memory edits."""
    names = dict(u="up", d="down", l="left", r="right", a="a", b="b")
    for step in COURT_INPUTS[str(key)].split():
        n, _, keys = step.partition(":")
        yield int(n), [names[x] for x in keys]


def court_route(c, key):
    for ticks, keys in court_steps(key):
        c.step(ticks, *keys)


def court_from_map(c, key):
    """Play a recorded Next route from the map, matching its first moving tick."""
    steps = iter(court_steps(key))
    assert [next(steps) for _ in range(3)] == [(3, ["a"]), (5, []), (62, [])]
    c.launch()
    for ticks, keys in steps:
        c.step(ticks, *keys)
    c.step(48)


def card_row(c, y):
    assert c.m[0xff40] == 0x89
    return bytes(c.m[0, 0x9c00+32*y:0x9c14+32*y])


def owned(c):
    return tuple(c.m[SYM["sOwned"]:SYM["sOwned"]+3])


def spent(levels):
    return sum(sum(pair[:rank]) for pair, rank in zip(PRICES, levels))


def editor(c, levels, equipped, credit=0):
    """Read the visible card, including every next price and enabled key."""
    assert field(c, 1, "mode") == 8 and c["hCardKind"] == 2
    total = points(c.profile(1)[1:4])
    earned = sum(total >= n for n in MILESTONES)
    budget = min(len(MILESTONES), earned + credit)
    left = budget - spent(levels)
    assert c["sCourtCredit"] == credit and c["sCourtEarned"] == earned
    assert c["sCourtLeft"] == left >= 0
    head = card_row(c, 1)
    assert head[3:11] == b"UPGRADES" and head[12:14] == f"{left:2d}".encode()
    unit = SYM["UnitPT" if left == 1 else "UnitPTS"]
    assert head[14:17] == bytes(c.m[unit:unit+3])
    if budget < len(MILESTONES):
        assert card_row(c, 3)[6:].strip() == f"{total}/{MILESTONES[earned]}".encode()
    else:
        assert card_row(c, 3).strip() == (b"ALL POINTS EARNED" if left else b"ALL POWERS MAX")
    assert owned(c) == tuple(levels) and c["sEquipped"] == equipped
    assert card_row(c, 5)[8:].strip() == NAMES[equipped]
    focus = 2 - field(c, 1, "cursor")
    if levels[focus] == 1:
        change = (b"4\x04" b"5 SHOTS/S", b"1\x04" b"3 MONGOS", b"2\x04" b"4 DAMAGE")[focus]
        assert card_row(c, 14)[7:].strip() == change
    if focus == 1 and levels[1] == 2:
        assert card_row(c, 14)[7:].strip() == b"THREE MONGOS"
    if focus == 0 and levels[0] == 2:
        assert card_row(c, 14)[7:].strip() == b"5 SHOTS/SEC"
    for i, y in ((2, 8), (1, 10), (0, 12)):
        line = card_row(c, y)
        assert (line[1] == 4) == (focus == i)
        assert line[3:13].strip() == NAMES[i+1]
        assert line[14:17] == (b" { ", b"LV1", b"MAX")[levels[i]]
        price = PRICES[i][levels[i]] if levels[i] < 2 else None
        assert line[18:19] == (str(price).encode() if price else b" ")
        if i == focus:
            buy = price is not None and left >= price
            equip = levels[i] > 0 and i+1 != equipped
            attrs = c.m[1, 0x9e00:0x9e14]
            assert attrs == [15 if buy else 11]*7 + [15 if equip else 11]*8 + [15]*5


def wave_start(c):
    assert live(c, 1)[0] == 0
    assert field(c, 1, "wave")+1 == c["sCursor"] and field(c, 1, "bout") == 1
    for key in ("stars", "bestChain", "xp", "surge", "chainSize", "bossBite", "bossPrize",
                "boss", "bossDown", "favor", "wasHit", "invincible", "dashWait", "novaWait",
                "dashBuffer", "novaBuffer", "heartOffers", "waveHeart", "heartSlot", "dropHead"):
        assert not field(c, 1, key), key
    assert field(c, 1, "heart") == 3


def court(c):
    c.tap("down")
    c.map(1)
    c.tap("right")
    assert c["sCursor"] == 1
    c.launch()
    c.shot("court-opening")
    previous = 0
    for n, total in enumerate(TOTALS, 1):
        if n in (3, 6):
            rank = 1 if n == 3 else 2
            c.tap("start", 8)
            editor(c, (rank-1, 0, 0), rank-1)
            if rank == 1:
                c.tap("down", 5)
                c.tap("down", 5)
            c.tap("a", 7)
            editor(c, (rank, 0, 0), 1)
            c.tap("b", 8)
            assert field(c, 1, "mode") == 6
            assert card_row(c, 12)[8:].strip() == NAMES[1]
            assert c["sCursor"] == n-1
        court_route(c, n)
        c.step(48)
        assert c["sArena"] == c["sCursor"] == n
        assert powers(c) == ((n >= 3) + (n >= 6), 0, 0)
        assert field(c, 1, "mode") == (4 if n == 9 else 6)
        result(c, 1, total-previous, total-previous, total)
        gain = sum(previous < m <= total for m in MILESTONES)
        assert c["sCourtGain"] == gain
        unit = "POINT" if gain == 1 else "PTS" if n == 9 else "POINTS"
        award = card_row(c, 12)
        assert (award[2:18] if n == 9 else award).strip() == f"+{gain} UPGRADE {unit}".encode()
        previous = total
        c.shot(f"wave-{n:02}-clear")
        if n == 1:
            unspent = c.ram()
        if n == 8:
            banked = c.ram()
        if n in (3, 5):
            # The award and trophy have separate rows, including on return.
            before = c.ram()
            trophies = c["hResult"], c["hUnread"], c["hFresh"]
            assert trophies[0] and card_row(c, 14)[1] == 3
            c.tap("start", 6)
            editor(c, (1, 0, 0), 1)
            c.tap("b", 7)
            assert (c["hResult"], c["hUnread"], c["hFresh"]) == trophies
            assert card_row(c, 14)[1] == 3 and c.ram() == before
            c.shot(f"wave-{n:02}-returned")
    assert c.profile(1)[SKILL:SKILL+3] == bytes([6, 4, 0]), c.profile(1)[SKILL:SKILL+3]
    c.exit()
    assert c.picker_score() == TOTALS[-1]
    return unspent, banked


def wave_replay(c):
    """Buy Mongo on the first boss replay. Keep Fast Cast until explicitly switched."""
    c.map(1)
    c.shot("court-map")
    c.tap("up")
    c.tap("up")
    assert c["sCursor"] == 3
    c.launch("start")
    editor(c, (2, 0, 0), 1)
    c.tap("up", 5)
    for level in (1, 2):
        c.tap("a", 8)
        editor(c, (2, level, 0), 1)
    c.tap("start", 7)
    editor(c, (2, 2, 0), 2)
    c.shot("powers")
    c.tap("b", 36)
    assert not c["hArcadeGame"] and c["sCursor"] == 3
    c.launch()
    assert powers(c) == (0, 2, 0)
    court_route(c, "3-mongo")
    c.step(45)
    result(c, 1, 10530, 10530, REPLAY_TOTAL, gain=REPLAY_GAIN)
    assert not c["sCourtGain"] and c["sCourtLeft"] == 3
    assert c.profile(1)[SKILL+2] == 1 and c["hFresh"] == 15
    c.shot("bite-club-replay")
    c.tap("b", 38)
    assert not c["hArcadeGame"] and c["sCursor"] == 3
    c.launch()
    c.step(2100)
    assert field(c, 1, "mode") == 3
    assert live(c, 1)[1] == 10530 and sum(c.records(1)) == REPLAY_TOTAL
    loss_card(c, 1)
    c.shot("wave-loss")
    c.tap("start", 6)
    editor(c, (2, 2, 0), 2)
    c.tap("down", 5)
    c.tap("start", 7)
    editor(c, (2, 2, 0), 1)
    c.tap("b", 8)
    assert field(c, 1, "mode") == 3 and c["sCursor"] == 3
    loss_card(c, 1)
    c.step(2, "a")
    wave_start(c)
    assert powers(c) == (2, 0, 0)
    c.exit()
    return c.copies(1)


class Crossing(Driver):
    """Read the actual collection lane clocks with the original hop planner."""

    def __init__(self, cart):
        self.c = cart
        self.p = cart.p
        self.names = VARS[GAMES[2]]
        self.milestones, self.screenshots = [], False

    def tick(self, n, *buttons):
        if n:
            self.c.step(n, *buttons)


def boards(c):
    c.tap("down")
    c.map(2)
    c.tap("right")
    assert c["sCursor"] == 1
    c.launch()
    d = Crossing(c)
    # Different starts change the speed and precision bonuses. Keep an
    # independent ledger of the three displayed awards on each board.
    total = 0
    for stage, order in enumerate(ORDERS, 1):
        if stage > 1:
            c.tap("a", 94)
        assert d["Stage"] == stage and live(c, 2) == (0, 0)
        c.shot(f"board-{stage:02}")
        value = 0
        for slot in order:
            cross(d, slot, board_records=True)
            value += d["Last"]*10
            if d["Count"] < 3:
                assert c["sRiver"] == stage-1
                assert sum(c.records(2)) == total
                if stage == 1 and d["Count"] == 1:
                    gate = c.ram()
        c.step(70)
        total += value
        assert c.records(2)[stage-1] == value
        result(c, 2, value, value, total)
        c.shot(f"board-{stage:02}-clear")
    assert c["sRiver"] == 9 and c["sTotal"] == 27
    # A new best must leave both voices of the last bell intact.
    assert (c.m[0xff12], c.m[0xff17]) == (0x82, 0x62)
    ribbon(c, [9, 8])  # Grand Champion and Puddle Queen
    assert c["hUnread"] == c["sAwards"] == 17
    assert c.profile(2)[SKILL:SKILL+3] == bytes([3, 1, 3])
    c.exit()
    assert c["hFresh"] == 9 and c.picker_score() == total
    c.shot("grand-picker")
    menu_press(c, "select")
    assert c["sCursor"] == 8 and not c["hFresh"]
    c.shot("goals")
    menu_press(c, "a")
    c.shot("jessie")
    assert c["hUnread"] == 16
    # Leave mid-reprise. No queued notes should leak into the picker.
    assert c["hChime"] and c.m[0xff26] & 3 == 3
    menu_press(c, "select")
    assert c["hFresh"] == 8 and not c["hChime"]
    return gate


def first_board(c):
    c.map(2)
    for key in ("up", "up", "left", "left"):
        c.tap(key)
    assert c["sCursor"] == 1
    c.launch()
    return Crossing(c)


def express(c, d):
    for wait, path, cadence in ((69, "UUUUUUU", 12), (0, "UUUUULLLUU", 11), (57, "UUUUURRRRUU", 14)):
        d.tick(wait)
        for key in path:
            d.tap(dict(U="up", L="left", R="right")[key], cadence)
        assert d["Mode"] == 2 and d["Quick"] == d["Count"]
        d.tick(40 if d["Count"] < 3 else d["BankTime"])
    assert d["Mode"] == 3 and d["Load"] and d.word("Score") == 114


def board_replay(c):
    records = c.records(2)
    d = first_board(c)
    express(c, d)
    assert c["sAwards"] == 18 and c["hFresh"] == 17 and c["hUnread"] == 17
    assert live(c, 2) == (1140, 1150) and c.records(2) == records
    full = c.copies(2)
    # Rapid B must never leave the game. A deliberate Start retry
    # after the buttons settle needs this stage's original graphics.
    c.step(1, "b")
    c.step(22)
    assert d["Mode"] == 3
    c.step(1, "start")
    c.step(28)
    assert d["Stage"] == 1 and d["Count"] == 0 and live(c, 2) == (0, 1150)
    cross(d, 1, board_records=True)
    assert d["Bits"] == 2
    first = c.copies(2)
    c.exit()
    c.map(2, 1)
    for key in ("down", "down", "right", "right"):
        c.tap(key)
    c.launch()
    assert d["Stage"] == 9 and d["Bits"] == 0
    cross(d, 2, board_records=True)
    second = c.copies(2)
    assert second == first == full
    return full, second


def unfinished(image, data, two):
    with boot(image, data) as c:
        c.picker(2)
        c.map(2)
        c.shot("gate-map")
        c.launch()
        d = Crossing(c)
        assert d["Bits"] == d["Count"] == 0 and live(c, 2) == (0, 0)
        cross(d, 0, board_records=True)
        assert d["Bits"] == d["Count"] == 1 and live(c, 2) == (330, 0)
        # Return to the same gold arch by following the first-board lanes.
        d.tick(13)
        d.slide(56)
        run_tracks(d, [6, 5], "entry")
        d.slide(40)
        run_tracks(d, [3], "mid")
        d.slide(24)
        # A taken gate won't save a close departure from this lane.
        gap = projected(d, 1)[0]
        d.tick(next(t for t in range(1, 220) if min(gap(24, t+k) for k in range(8, 26)) >= 2))
        d.tap("up", 12)
        d.tap("up", 12)
        assert d["Feedback"] == 4 and d["Bits"] == d["Count"] == 1
        assert live(c, 2) == (330, 0) and c.ram() == data
        c.shot("duplicate")
        d.tick(240)
        assert d["Mode"] == 0 and d["Hearts"] == 2
        assert d["Row"] == 7 and d["X"] == 72 and not d["Pending"]
        assert d["Bits"] == 1 and c.ram() == data
        for hearts in (1, 0):
            d.tick((d["Seconds"] - 1)*60 + d["Deadline"] + 24)
            assert d["Hearts"] == hearts and not d["Pending"]
            assert d["Mode"] == int(not hearts) and c.ram() == data
        c.tap("a", 12)
        assert d["Hearts"] == 3 and live(c, 2) == (0, 0)
        assert not any(d[k] for k in ("Falls", "Bits", "First", "Pending", "Clean", "Quick", "MostCenters"))
        # Lose a heart in the new attempt. Only this miss cancels its clean bonus.
        d.tick((d["Seconds"]-1)*60 + d["Deadline"] + 24)
        assert d["Hearts"] == 2 and d["Falls"] == 1
        cross(d, 0, board_records=True)
        score = d["Last"]*10
        cross(d, 1, board_records=True)
        score += d["Last"]*10
        assert not any(c.records(2))
        cross(d, 2, quick=True, board_records=True)
        assert d["Load"] and c["sRiver"] == 1
        assert not c.profile(2)[SKILL] and not any(c.profile(2)[EXTRA:EXTRA+4])
        score += d["Last"]*10
        assert live(c, 2)[0] == score
        assert score < 1140 and c.records(2)[0] == score
        c.step(1, "a")
        c.step(36)
        assert d["Stage"] == 2 and live(c, 2) == (0, 0)
        c.exit()
        c.map(2)
        c.tap("left")
        c.launch()
        express(c, d)
        c.step(28)
        result(c, 2, 1140, 1140, 1140, gain=1140-score)
        c.shot("board-improved")
        # Re-enter from the map at the same traffic phase to tie the
        # record. A tie must not announce another best.
        c.tap("b", 46)
        assert c["sCursor"] == 1
        c.launch()
        express(c, d)
        c.step(28)
        result(c, 2, 1140, 1140, 1140, False)
        c.shot("board-best-tied")
        c.tap("b", 46)
        assert c["sCursor"] == 1 and c["sLimit"] == 2
    with boot(image, two) as c:
        c.picker(2)
        d = first_board(c)
        assert d["Bits"] == 0 and live(c, 2) == (0, 1150)
        c.exit()
        c.map(2, 1)
        c.shot("board-map")
        c.launch()
        assert d["Stage"] == 1 and d["Bits"] == d["Count"] == 0
        assert c.ram() == two


def gallery(image, data, puddle_total):
    with boot(image, data) as c:
        assert c["sTotal"] == 27 and c["sAwards"] == 18
        assert not c["hFresh"] and not c["hUnread"]
        assert all(c.m[SYM["sMedals"]:SYM["sMedals"]+18])
        c.picker(0)
        for game, total in enumerate((130820, REPLAY_TOTAL, puddle_total)):
            assert c["hArcadeChoice"] == game + 1
            assert sum(c.records(game)) == total == c.picker_score()
            picker_segments(c, LENGTHS)
            menu_press(c, "down")
        c.shot("picker")
        menu_press(c, "select")
        menu_press(c, "start")
        c.shot("skills")
        menu_press(c, "a")
        for i in range(18):
            cursor = SHELVES[(9+i) % 18]
            assert c["sCursor"] == cursor
            c.shot(f"trophy-{cursor+1:02}")
            menu_press(c, "right")
        menu_press(c, "b")
        menu_press(c, "select")
        assert c["hArcadeReady"] and c.ram() == data
        # A short tap moves once. Holding the same direction repeats
        # after a pause, while a new screen consumes any held chord.
        c.map(0)
        c.step(20, "left")
        assert c["sCursor"] == 8
        c.step(16, "left")
        assert c["sCursor"] == 7
        c.step(22)
        assert c["sCursor"] == 7
        c.step(40, "b", "down")
        c.step(12)
        assert c["hArcadeReady"] and c["hArcadeChoice"] == 1
        c.tap("select")
        c.step(23, "down")
        assert c["sCursor"] == 5
        c.step(30)
        assert c["sCursor"] == 5 and c.ram() == data


def shared_hero(image):
    """Check separately packed poses and display colors on the actual cartridge."""
    def data(bank, label, size, offset=0):
        start = (bank-1)*0x4000 + SYM[label] + offset
        return image[start:start+size]

    colors = data(1, "ObjColors", 16)
    assert data(3, "Palettes", 16, 24) == data(2, "HeroRamps", 16) == colors
    for offset in (16, 32, 48, 64):  # dash, hit, grace and Surge
        assert data(2, "HeroRamps", 2, offset+14) == colors[14:16]

    atlas = data(5, "actors", 24*16, 80*16)
    assert data(4, "Objects", 8*16) == atlas[:8*16]
    assert data(4, "Objects", 4*16, 40*16) == atlas[16*16:20*16]
    # Puddle reuses the duplicated head cells to tuck the feet in flight.
    side = next(int(s.split()[-1]) for s in Path("build/crossing.inc").read_text().splitlines()
                if s.startswith("DEF TDonutSide EQU "))
    for i in range(24):
        if i % 8 not in (4, 5):
            assert data(6, "Covers", 16, (side+i)*16) == atlas[i*16:(i+1)*16]


def card_patterns(c, game, image):
    """Check both sides of the unsigned gameplay / signed card boundary."""
    if game in (0, 1):
        # Court uses every unsigned slot, including the last one at $8ff0.
        sheet = Path("build", ("magic/objects.2bpp", "survival/sprites.bin")[game]).read_bytes()
        assert bytes(c.m[1, 0x8000:0x8000+len(sheet)]) == sheet
    for bank, source, label, size in (
            (0, 13, "CardLetters", 128*16),
            (1, 14, "CardStrips", SYM["CardStripsEnd"] - SYM["CardStrips"])):
        offset = (source-1)*0x4000 + SYM[label]
        expected = image[offset:offset+size]
        if bank == 0:
            # One six-tile badge followed by the last six footer tiles.
            variant = 13*0x4000 + SYM["CardVariants"] + game*12*16
            expected = expected[:6*16] + image[variant:variant+12*16] + expected[18*16:]
        if game == 0 and bank == 1:
            variant = SYM["MagicType"]+13*0x4000
            length = SYM["MagicTypeEnd"] - SYM["MagicType"]
            expected = expected[:-length] + image[variant:variant+length]
        assert bytes(c.m[bank, 0x9000:0x9000+size]) == expected, (game, label)


def pause_cards(image, two):
    # Use the last unlocked stage of each game with the test run's records.
    for game, stage in enumerate(LENGTHS):
        with boot(image, two) as c:
            c.picker(game)
            c.map(game)
            c.launch()
            if game == 0:
                c.tap("right", 4)
            card_patterns(c, game, image)
            patterns = [bytes(c.m[bank, 0x8000:0x9800]) for bank in (0, 1)]
            c.tap("start", 8)
            assert field(c, game, GAMES[game].mode) == (5, 5, 4)[game]
            assert c.m[0xff40] == 0x89
            check_heading(c, stage, 34)
            attempt, target = live(c, game)
            line = bytes(c.m[0, 0x9cc0:0x9cd4])
            assert str(attempt).encode() in line and line.rstrip().endswith(str(target).encode()), line
            assert c["hPauseChoice"] == 0
            assert sum(c.records(game)) == points(c.profile(game)[1:4])
            c.shot(f"{GAMES[game].name}-last-pause")
            c.tap(("start", "a", "b")[game], 4)
            assert field(c, game, GAMES[game].mode) == GAMES[game].play
            assert c.m[0xff40] == 0x93
            for bank in (0, 1):
                assert bytes(c.m[bank, 0x8000:0x9800]) == patterns[bank], (game, bank)
            c.exit()
            assert c.ram() == two


def abandon_replays(image, completed):
    """Abandon a scored replay during play. A map return and cold boot start alike."""
    for game in range(3):
        def fresh(c):
            best = c.records(game)[8]
            assert best and c["sAwards"] == 18 and c["sCursor"] == 9
            assert live(c, game) == (0, best) and c.ram() == completed
            if game == 0:
                magic_start(c, 9, best)
            elif game == 1:
                wave_start(c)
                assert powers(c) == (2, 0, 0)
            else:
                d = Crossing(c)
                assert d["Stage"] == 9 and d["Hearts"] == 3 and d["Row"] == 7
                assert not any(d[k] for k in ("Count", "Bits", "Pending", "Clean", "Falls", "Quick", "MostCenters"))

        with boot(image, completed) as c:
            c.picker(game)
            c.map(game, 9)
            c.tap("a", 13)
            fresh(c)
            if game == 0:
                interval(c, platform.ROUTES[16], 13580)
                c.tap("right", 7)
            elif game == 1:
                for n, keys in list(court_steps(9))[2:]:
                    c.step(n, *keys)
                    if field(c, 1, "favor") and field(c, 1, "mode") == 1:
                        break
                assert field(c, 1, "bout") == 3 and field(c, 1, "favor")
            else:
                d = Crossing(c)
                for slot in (0, 1):
                    cross(d, slot, board_records=True)
                assert d["Count"] == 2
            assert live(c, game)[0] > 0
            mid_stage = c.ram()
            assert mid_stage == completed
            c.tap("start", 7)
            c.tap("down", 7)
            c.tap("a", 32)
            assert not c["hArcadeGame"] and c["sCursor"] == 9
            c.launch()
            fresh(c)
        with boot(image, mid_stage) as c:
            c.picker(game)
            c.map(game, 9)
            c.launch()
            fresh(c)


def map_memory(image, completed):
    """Walk the turns from both sides. A hold never reverses itself."""
    with boot(image, completed) as c:
        c.picker(0)
        for game in range(3):
            width = 3
            c.map(game)
            c.tap("up")
            # A fresh tap from the middle row changes direction once.
            assert c["sCursor"] == width+1
            for button, expected in (("right", width), ("right", width+1),
                                     ("left", 2*width), ("left", 2*width+1),
                                     ("left", 2*width), ("right", width+1)):
                c.step(72, button)
                assert c["sCursor"] == expected, (game, button, expected, c["sCursor"])
                c.step(5)
            c.tap("right")
            c.step(72, "left")
            assert c["sCursor"] == 1
            c.step(5)
            for _ in range(game):
                c.tap("right")
            c.tap("b")
            c.tap("down")
        c.tap("select")
        c.tap("start")
        c.tap("right")
        c.tap("select")
        for game in range(3):
            c.map(game, game+1)
            c.tap("select")
            c.tap("down")
        assert c.ram() == completed


def pause_routes(image, completed):
    """A direction held through Start must never preselect an exit."""
    for game in range(3):
        with boot(image, completed) as c:
            c.picker(game)
            c.map(game)
            for key in ("up", "up"):
                c.tap(key)
            c.step(64, "left")
            c.step(6)
            assert c["sCursor"] == 1
            c.launch()
            g = GAMES[game]
            for resume in ("start", "b"):
                c.step(4, "down", "start")
                c.step(46, "down")
                assert field(c, game, g.mode) == (5, 5, 4)[game] and c["hPauseChoice"] == 0
                c.step(5)
                c.tap("up", 5)
                assert not c["hPauseChoice"]
                c.shot(f"{g.name}-pause")
                if game == 1:
                    c.tap("down", 5)
                    c.tap("down", 5)
                    c.tap("a", 5)
                    assert c["hCardKind"] == 3
                    c.tap("b", 5)
                    assert c["hPauseChoice"] == 2
                    c.tap("up", 5)
                else:
                    c.tap("down", 5)
                assert c["hPauseChoice"] == 1
                c.shot(f"{g.name}-stage-map")
                c.tap(resume, 6)
                assert field(c, game, g.mode) == (0 if game == 0 else g.play)
            c.tap("start", 7)
            c.tap("a", 7)
            assert field(c, game, g.mode) == (0 if game == 0 else g.play)
            if game == 0:
                c.tap("right", 5)
            c.tap("start", 7)
            c.tap("down", 7)
            c.tap("a", 32)
            assert not c["hArcadeGame"] and c["sCursor"] == 1
            c.shot(f"{g.name}-returned")
            c.launch()
            c.tap("start", 7)
            c.exit()
            c.map(game, 1)
            assert c.ram() == completed


def court_choices(image):
    """No pending decision, accidental play or input leakage through B."""
    with boot(image) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, (0, 0, 0), 0)
        c.shot("no-points")
        for key in ("a", "start", "down", "a", "up"):
            c.tap(key, 5)
            editor(c, (0, 0, 0), 0)
        assert not any(c.ram())
        c.step(45, "b")
        c.step(8)
        assert not c["hArcadeGame"] and not c["hArcadeReady"] and c["sCursor"] == 1
        c.launch()
        # The first launch now goes directly to the opening bell.
        assert field(c, 1, "mode") == 1
        court_route(c, 1)
        assert field(c, 1, "mode") == 6 and c["hBackGuard"]
        # Keep tapping the last Nova. Only a deliberate press after release leaves.
        for _ in range(6):
            c.step(2, "b")
            c.step(8)
            assert c["hArcadeGame"] == 2 and c["hBackGuard"]
        c.step(16)
        c.tap("b", 36)
        assert c["sCursor"] == 1 and not c["hArcadeGame"]
        c.tap("right")
        c.shot("unspent-map")
        c.launch()
        assert c["sCursor"] == 2 and field(c, 1, "mode") == 1
        assert not sum(powers(c)) and c["sCourtLeft"] == 1
        c.step(1900, "b")
        assert c["hArcadeGame"] == 2 and field(c, 1, "mode") == 3
        c.step(20)
        c.tap("b", 36)
        assert c["sCursor"] == 2 and not c["hArcadeGame"]


def court_save(total, levels=(0, 0, 0), active=0, clears=1, *, legacy=False):
    """Current-format disposable records, including a former per-stage value."""
    ram, payload = bytearray(8192), bytearray(80)
    payload[0] = clears
    payload[1:4] = payload[BESTS:BESTS+3] = bcd(total)
    payload[EXTRA+1:EXTRA+3] = bytes([0x81, 0x41])
    payload[LEVELS] = sum(n << (2*i) for i, n in enumerate(levels))
    payload[LEVELS+1] = active
    if any(levels) and not legacy:
        payload[PRICING] = 0x80
    payload[77:80] = bytes([0xd2, 2, 7])
    ram[512:595] = ram[640:723] = encode(payload)
    return ram


def upgrade_map(image):
    """The same power stays visible when the balance gives way to a best."""
    bank = (29-1)*0x4000

    def patterns(name, tiles, index=0):
        start = bank + SYM[name] + index*tiles*16
        return image[start:start+tiles*16]

    def shown(c):
        page = (0x9c00 if c.m[0xff40] & 8 else 0x9800) + 14*32
        vram = (c.m[1, page] >> 3) & 1
        return bytes(c.m[vram, 0x8140:0x8280])

    def check(score, levels=(0, 0, 0), active=0):
        data = court_save(score, levels, active)
        left = sum(score >= n for n in MILESTONES) - spent(levels)
        row = 4 + (2*(active-1) + levels[active-1] if active else 0)
        with boot(image, data) as c:
            c.picker(1)
            c.map(1)
            expected = bytearray(patterns("CourtInfo", 20, row))
            if left:
                expected[11*16:19*16] = patterns("CourtSpend", 8, left-1)
            assert shown(c) == expected
            c.tap("left")
            replay = bytearray(patterns("CourtInfo", 20, row+7))
            if not active:
                replay[7*16:10*16] = patterns("CourtLeft", 3, left-1)
            if score < 100000:
                replay[10*16:14*16] = patterns("CourtBest", 4)
            digits = str(score).rjust(5 if score < 100000 else 7)
            for tile, char in enumerate(digits, 19-len(digits)):
                start = SYM["MapDigits"] + 16*"0123456789 ".index(char)
                replay[tile*16:(tile+1)*16] = image[start:start+16]
            assert shown(c) == replay
            c.tap("right")
            assert shown(c) == expected and c.ram() == data

    for active, rank in product(range(1, 4), (1, 2)):
        check(9999990, tuple(rank if active == n else 0 for n in (1, 2, 3)), active)
    for score in (*MILESTONES, 99990, 9999990):
        check(score)
    check(112000, (2, 2, 2), 3)
    check(99990, (0, 0, 2), 3)


@contextmanager
def failed_readback(c):
    """Damage the new copy during verification on a disposable cartridge."""
    addr = SYM["CommitProfile.verify"]

    def fault(_):
        regs = c.p.register_file
        if regs.B == 80:
            c.m[(regs.D << 8) + regs.E] ^= 1

    c.p.hook_register(0, addr, fault, None)
    try:
        yield
    finally:
        c.p.hook_deregister(0, addr)


def purchases(image):
    """Spend all 15 points with A, then equip for free with an empty wallet."""
    data = court_save(112000)
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        levels = [0, 0, 0]
        for i in (2, 1, 0):
            if i != 2:
                c.tap("down", 6)
            for level in (1, 2):
                c.tap("a", 8)
                levels[i] = level
                editor(c, levels, 3)
                assert c.copies(1)[512+PRICING] == 0x80
        assert not c["sCourtLeft"]
        c.tap("start", 8)
        editor(c, levels, 1)
        saved = c.copies(1)
        assert saved[512:512+LEVELS] == data[512:512+LEVELS]
    with boot(image, saved) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, levels, 1)
        assert c.ram() == saved

    # Exactly one short of each purchase. Neither a held A nor Start
    # on the locked or already equipped row may change the save.
    for i, pair in enumerate(PRICES):
        for rank, price in enumerate(pair):
            levels = tuple(rank if j == i else 0 for j in range(3))
            earned = spent(levels) + price - 1
            active = i+1 if rank else 0
            data = court_save(MILESTONES[earned-1] if earned else 0, levels, active)
            with boot(image, data) as c:
                c.picker(1)
                c.map(1)
                c.launch("start")
                if not rank:
                    for _ in range(2-i):
                        c.tap("down", 6)
                assert field(c, 1, "cursor") == 2-i
                c.step(36, "a")
                c.step(5)
                c.tap("start", 8)
                editor(c, levels, active)
                assert c.ram() == data


def old_purchases(image):
    """Grandfather only the shortfall on old one-point purchases."""
    old = (0, 2000, 10000, 20000, 32000, 45000, 60000)
    for levels in product(range(3), repeat=3):
        active = next((i+1 for i, n in enumerate(levels) if n), 0)
        score = old[sum(levels)]
        credit = max(0, spent(levels) - sum(score >= m for m in MILESTONES))
        data = court_save(score, levels, active, legacy=True)
        with boot(image, data) as c:
            c.picker(1)
            c.map(1)
            c.launch("start")
            editor(c, levels, active, credit)
            c.exit()
            assert c.ram() == data

    # An old Fast Cast MAX owner still has their unspent point at 20k.
    # Spending it freezes the allowance. A reload cannot grant it again.
    data = court_save(20000, (2, 0, 0), 1, legacy=True)
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, (2, 0, 0), 1, credit=4)
        assert c["sCourtLeft"] == 1
        c.tap("up", 6)
        c.tap("up", 6)
        c.tap("a", 8)
        editor(c, (2, 0, 1), 1, credit=4)
        saved = c.copies(1)
        assert saved[512:512+LEVELS] == data[512:512+LEVELS]
        assert saved[512+PRICING] == 0x84
    with boot(image, saved) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, (2, 0, 1), 1, credit=4)
        assert not c["sCourtLeft"] and c.ram() == saved

    # A clear can be the first write. Preserve credit calculated *before*
    # the new score, so both crossed milestones are actually spendable.
    data = court_save(10000, (2, 0, 0), 1, clears=2, legacy=True)
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        court_from_map(c, "3-fast-max")
        assert sum(c.records(1)) == 19650
        assert c["sCourtGain"] == c["sCourtLeft"] == 2
        assert c.copies(1)[512+PRICING] == 0x85
        c.tap("start", 8)
        c.tap("up", 6)
        c.tap("a", 8)
        editor(c, (2, 1, 0), 1, credit=5)
        assert not c["sCourtLeft"]

    # A legacy owner with everything at MAX has no more purchases.
    # Crossing a mark never announces a point that cannot be used.
    data = court_save(60000, (2, 2, 2), 1, clears=2, legacy=True)
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        court_from_map(c, "3-fast-max")
        assert sum(c.records(1)) == 69650
        assert not c["sCourtGain"] and b"UPGRADE" not in card_row(c, 12)
        c.tap("start", 8)
        editor(c, (2, 2, 2), 1, credit=6)


def upgrade_awards(image):
    purchases(image)
    old_purchases(image)
    # An improved replay earns only the difference, even if the jump
    # passes two milestones. Repeating the same inputs earns nothing.
    data = court_save(1990, clears=2)
    payload = bytearray(data[512:592])
    payload[BESTS:BESTS+6] = bcd(1900) + bcd(90)
    data[512:595] = data[640:723] = encode(payload)
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        c.tap("left")
        for gain in (2, 0):
            assert c["sCursor"] == 2
            court_from_map(c, 2)
            assert sum(c.records(1)) == 10050
            assert c["sCourtGain"] == gain and c["sCourtLeft"] == 2
            assert (card_row(c, 12).strip() == b"+2 UPGRADE POINTS") == bool(gain)
            c.tap("b", 38)

    # A lower score must also pay nothing while many milestones remain.
    data = court_save(12000, clears=2)
    payload = bytearray(data[512:592])
    payload[BESTS:BESTS+6] = bcd(3000) + bcd(9000)
    data[512:595] = data[640:723] = encode(payload)
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        c.tap("left")
        court_from_map(c, 2)
        assert live(c, 1) == (8150, 9000) and sum(c.records(1)) == 12000
        assert not c["sCourtGain"] and c["sCourtLeft"] == 3

    # Inject a readback fault during a purchase. Report the failure and
    # keep the earlier complete copy available on the next cold boot.
    with boot(image, court_save(2000)) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        with failed_readback(c):
            c.tap("a", 10)
        assert card_row(c, 3).strip() == b"NOT SAVED"
        data = c.ram()
    with boot(image, data) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, (0, 0, 0), 0)
        assert c["sCourtLeft"] == 1


def configurations(image, unspent, banked, replay):
    """Award boundaries, valid purchases, map positions, save recovery and replays."""
    for value in (*MILESTONES, 9999990):
        for total in (value-10, value):
            data = court_save(total)
            with boot(image, data) as c:
                c.picker(1)
                c.map(1)
                c.launch("start")
                editor(c, (0, 0, 0), 0)
                c.exit()
                assert c.ram() == data

    # Every possible permanent split and each legal equipped power. The
    # guide and the arena see one power even with all 15 points invested.
    for levels in product(range(3), repeat=3):
        enabled = [i+1 for i, level in enumerate(levels) if level] or [0]
        data = court_save(MILESTONES[-1], levels, enabled[0], 9)
        with boot(image, data) as c:
            c.picker(1)
            c.map(1)
            for active in enabled:
                c.launch("start")
                editor(c, levels, c["sEquipped"])
                if active:
                    for _ in range(field(c, 1, "cursor") - (3-active)):
                        c.tap("up", 5)
                    c.tap("start", 6)
                    editor(c, levels, active)
                c.tap("b", 30)
                assert c["sCursor"] == 9 and not c["hArcadeGame"]
                c.launch()
                live_levels = tuple(n if i+1 == active else 0 for i, n in enumerate(levels))
                assert field(c, 1, "wave") == 8 and powers(c) == live_levels
                c.tap("start", 7)
                c.tap("down", 5)
                c.tap("down", 5)
                c.tap("a", 7)
                assert c["hCardKind"] == 3
                assert card_row(c, 10)[8:].strip() == NAMES[active]
                if live_levels[0] == 2:
                    assert card_row(c, 13)[7:].strip() == b"5 SHOTS/SEC"
                c.tap("b", 5)
                assert c["hPauseChoice"] == 2 and c["hCardKind"] == 2
                c.tap("up", 5)
                c.tap("a", 34)

    # A single saved build must work on every stop including Green Room.
    with boot(image, replay) as c:
        c.picker(1)
        c.map(1)
        for stage in range(9, 0, -1):
            assert c["sCursor"] == stage
            c.launch()
            assert powers(c) == (2, 0, 0) and field(c, 1, "wave") == stage-1
            c.tap("start", 7)
            c.tap("down", 5)
            c.tap("a", 36)
            if stage > 1:
                c.tap("right" if 4 <= stage <= 6 else "left")
        assert c.ram() == replay

    # Switching is free. The first purchase auto-equips, holding A
    # cannot buy twice, and Select keeps the completed purchase.
    with boot(image, banked) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, (2, 0, 0), 1)
        c.tap("a", 6)
        assert c.ram() == banked
        c.tap("up", 6)
        c.step(45, "a")
        editor(c, (2, 1, 0), 1)
        c.step(4)
        c.tap("start", 8)
        editor(c, (2, 1, 0), 2)
        after = c.copies(1)
        assert after[:512] == banked[:512] and after[768:] == banked[768:]
        c.exit()
    with boot(image, after) as c:
        c.picker(1)
        c.map(1)
        c.launch()
        assert powers(c) == (0, 1, 0) and c["sCursor"] == 9
        c.exit()
        assert c.ram() == after

    with boot(image, unspent) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        editor(c, (0, 0, 0), 0)
        c.step(6, "a", "b")
        c.step(36)
        assert c.ram() == unspent and not c["hArcadeGame"]
        c.launch("start")
        c.tap("a", 8)
        editor(c, (0, 0, 1), 3)
        new = c.copies(1)
        assert new[512:512+LEVELS] == unspent[512:512+LEVELS]
    # A torn update of either mirror leaves the other one bootable.
    for start in (512, 640):
        torn = bytearray(new)
        torn[start+LEVELS] ^= 1
        with boot(image, torn) as c:
            c.picker(1)
            c.map(1)
            c.launch()
            assert powers(c) == (0, 0, 1) and c.ram() == torn


def simultaneous(image, replay):
    # Four Magic stages and nine Court stages. A clean fast first board
    # can finish two goals and two skills at once. Only the fixture is
    # synthetic. All four unlocks must come from the controller route.
    d = bytearray(without_stars(replay))
    magic = d[256:336]
    magic[0] = 4
    magic[1:4] = bcd(platform.SCORES[7])
    magic[BESTS+4*3:EXTRA] = bytes(15)
    d[256:339] = d[384:467] = encode(magic)
    with boot(image, d) as c:
        assert c["sTotal"] == 13 and not c["hUnread"]
        c.picker(2)
        c.map(2)
        c.launch()
        express(c, Crossing(c))
        c.step(35)
        result(c, 2, 1140, 1140, 1140)
        saved = c.copies(2)
        earned = c["sAwards"]
        ribbon(c, [5, 4, 17, 16])
        c.exit()
        assert c["hUnread"] == 4 and c["hFresh"] == 5
        c.shot("four-picker")
        menu_press(c, "select")
        c.shot("four-shelf")
        shelf_stars(c, (5, 4, 17, 16))
        menu_press(c, "start")
        shelf_stars(c, (5, 4, 17, 16))
        menu_press(c, "start")
        for viewed, trophy in enumerate((5, 4, 17, 16)):
            menu_press(c, "a")
            assert c["sCursor"] == trophy-1 and c["hUnread"] == 3-viewed
            c.shot(f"four-read-{3-viewed}")
            assert c.m[0xff17] == 0x44 and not c["hChime"]  # title answer
        menu_press(c, "b")
        menu_press(c, "a")
        assert c.m[0xff17] == 0x62 and not c["hChime"]  # only confirm on a reread
        menu_press(c, "select")
        assert not c["hFresh"] and not c["hUnread"]
        read_all = c.ram()
        assert without_stars(read_all) == without_stars(saved)
    with boot(image, read_all) as c:
        assert not c["hFresh"] and not c["hUnread"] and c.ram() == read_all
    with boot(image, saved) as c:
        assert c["hFresh"] == 5 and c["hUnread"] == 4 and c.ram() == saved
        assert c["hResult"] == c["hChime"] == 0
        c.picker(2)
        menu_press(c, "select")
        menu_press(c, "left")
        menu_press(c, "a")
        one_read = c.ram()
        assert [i for i,(a,b) in enumerate(zip(saved, one_read)) if a != b] == [STARS.start+3]
    with boot(image, one_read) as c:
        assert c["hFresh"] == 5 and c["hUnread"] == 3
        c.tap("select")  # title shortcut
        for trophy in (5, 17, 16):
            menu_press(c, "a")
            assert c["sCursor"] == trophy-1
        assert c.ram() == read_all
    # A torn, unsigned, or corrupted star cannot affect another ID.
    for i in (0, 18, 36):
        bad = bytearray(saved)
        bad[STARS.start+4+i] ^= 0x80
        with boot(image, bad) as c:
            assert c["hUnread"] == 3 and c["hFresh"] == 4
            assert c["sAwards"] == earned and c.ram() == bad
    # Stale metadata on an earlier valid save must not unlock anything.
    d[STARS] = saved[STARS]
    with boot(image, d) as c:
        assert not c["hFresh"] and not c["hUnread"] and c.ram() == d
    d = without_stars(d)
    # Take an ID from the middle of the list before using Next.
    with boot(image, d) as c:
        c.picker(2)
        c.map(2)
        c.launch()
        express(c, Crossing(c))
        c.step(25)
        c.exit()
        menu_press(c, "select")
        menu_press(c, "left")
        menu_press(c, "a")
        assert c["sCursor"] == 3 and c["hUnread"] == 3
        menu_press(c, "select")
        assert c["hFresh"] == 5
        menu_press(c, "select")
        for trophy in (5, 17, 16):
            menu_press(c, "a")
            assert c["sCursor"] == trophy-1
        assert not c["hUnread"] and c.ram() == read_all


def legacy_room_best(image):
    # An intervening replay can save a paired profile before the old
    # unfinished stage is played. Its first room must survive that write.
    old = room_save(7, 2, 1)
    with boot(image, old) as c:
        c.picker(0)
        c.map(0)
        c.shot("magic-legacy-map")
        c.tap("right")
        assert c["sCursor"] == 3
        c.launch()
        interval(c, platform.ROUTES[4], 3980)
        room(c, platform.ROUTES[5])
        assert live(c, 0) == (11150, 11150) and c["sMagic"] == 3
        pending = c.copies(0)
        assert pending[333] == MAGIC_VERSION and pending[335] == 0
        assert pending[256+ROOM_STAGE] == 4 and pending[512:1024] == old[512:1024]
        c.tap("a", 42)
        magic_start(c, 4)
    # A verified new mirror wins across serial 255 -> 0. A torn marker
    # falls back to the old format and the exact same pending room.
    for offset in (256, 384):
        for torn in (False, True):
            mixed = bytearray(old)
            mixed[offset:offset+83] = pending[offset:offset+83]
            if torn:
                mixed[offset+82] = 0
            with boot(image, mixed) as c:
                assert c.profile(0)[79] == (255 if torn else 0)
                assert c.profile(0)[ROOM_STAGE] == 4 and c.ram() == mixed
    with boot(image, pending) as c:
        c.picker(0)
        assert c.picker_score() == 35860
        c.map(0)
        c.launch()
        magic_start(c, 4)
        interval(c, platform.ROUTES[6], 2390)
        room(c, platform.ROUTES[7])
        result(c, 0, 6370, 6370, 39840, gain=3980)
        assert not any(c.profile(0)[ROOM_STAGE:CREDIT+3])
        after = c.copies(0)
    with boot(image, after) as c:
        assert c["sMagic"] == 4 and sum(c.records(0)) == 39840
        c.picker(0)
        c.map(0, 5)
        c.tap("right")
        c.launch()
        assert field(c, 0, "wStage") == 6 and live(c, 0) == (0, 6370)

    # A lower full clear cannot erase a legitimate high from a single
    # room or underflow the total. A later improvement pays only its delta.
    with boot(image, room_save(1)) as c:
        c.picker(0)
        assert c.picker_score() == 2390
        c.map(0)
        c.launch()
        magic_start(c, 1)
        interval(c, platform.SINGLES[0], 740)
        room(c, platform.SINGLES[1])
        result(c, 0, 1560, 2390, 2390, False)
        assert c["sMagic"] == 1 and not any(c.profile(0)[ROOM_STAGE:CREDIT+3])
        before = c.copies(0)
    with boot(image, before) as c:
        c.picker(0)
        assert c.picker_score() == 2390
        c.map(0, 2)
        c.tap("left")
        c.launch()
        magic_start(c, 1, 2390)
        interval(c, platform.ROUTES[0], 2390)
        room(c, platform.ROUTES[1])
        result(c, 0, 6370, 6370, 6370, gain=3980)


def capped_gain(image, data):
    # Recompute the actual credit, including a partially capped total.
    for credit in (0, 10):
        d = bytearray(data)
        magic = d[256:336]
        magic[0] = 2
        magic[BESTS+3:BESTS+6] = bcd(9_999_990-4720-credit)
        d[256:339] = d[384:467] = encode(magic)
        with boot(image, d) as c:
            c.picker(0)
            assert c.picker_score() == 9_999_990-credit
            c.map(0)
            c.tap("left")
            c.tap("left")
            c.launch()
            interval(c, platform.ROUTES[0], 2390)
            room(c, platform.ROUTES[1])
            result(c, 0, 6370, 6370, 9_999_990, gain=credit)
            c.shot(f"stage-cap-{credit}")


def victory_exit(image):
    for index in (0, 1):
        with boot(image) as c:
            c.picker(0)
            c.map(0)
            c.launch()
            if index:
                interval(c, platform.ROUTES[0], 2390)
            for n, keys in platform.decode(platform.ROUTES[index]):
                for _ in range(n):
                    c.step(1, *keys)
                    if field(c, 0, "wMode") == 3:
                        c.exit()
                        assert c.picker_score() == index*6370 and c["sMagic"] == index
                        assert bool(any(c.ram())) == bool(index)
                        break
                else:
                    continue
                break
            else:
                raise AssertionError("no victory animation")


def check(image):
    assert image == ROM.read_bytes(), "rebuild for the exact ROM and link symbols"
    print("SHA-256", sha256(image).hexdigest(), flush=True)
    shared_hero(image)
    transitions(image)
    saved_order(image)
    with boot(image) as c:
        opening(c)
        before, after = magic(c)
        unspent, banked = court(c)
        replay = wave_replay(c)
        gate = boards(c)
        full, two = board_replay(c)
        puddle_total = sum(c.records(2))
    lightning(image, two)
    gallery(image, without_stars(full), puddle_total)
    pause_cards(image, two)
    abandon_replays(image, two)
    map_memory(image, two)
    pause_routes(image, two)
    court_choices(image)
    print("Maps, pause exits, cold returns to scored replays and Court upgrades passed.", flush=True)
    simultaneous(image, replay)
    print("Four simultaneous trophies, rotating titles, individual reads and Next passed.", flush=True)
    print(f"27 stages, 18 rooms, 27 gates and 18 earned trophies. Totals 130820 / {REPLAY_TOTAL} / {puddle_total}.", flush=True)
    upgrade_map(image)
    upgrade_awards(image)
    configurations(image, unspent, banked, replay)
    unfinished(image, gate, two)
    victory_exit(image)
    magic_retry(image)
    print("Pauses, replays, losses, every equipped power, input release and unfinished stages passed.", flush=True)
    fresh_start(image)
    convert_rooms(image)
    legacy_room_best(image)
    recover(image, before, after)
    boundaries(image, full)
    capped_gain(image, before)
    print("Fresh saves, interrupted writes, CRC, generation wrap and seven-digit totals passed.")


if __name__ == "__main__":
    check((Path(sys.argv[1]) if len(sys.argv) == 2 else ROM).read_bytes())
