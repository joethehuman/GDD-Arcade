"""Controller routes, stage records, local retries and cold boots. Run make check-menus.

An optional path must be a byte-identical review copy of the linked ROM.
Every boot uses an in-memory cartridge. Only synthetic or play-earned
test data from this run enters the emulator.
"""

from hashlib import sha256
from itertools import product
import json
from pathlib import Path
import sys

from check import GAMES, ROM, VARS, platform
from check_profiles import (BESTS, EXTRA, SKILL, SYM, bcd, boot, boundaries,
                            encode, fresh_start, points, recover, STARS, without_stars)
from check_routes import FAST_CAST, ORDERS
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

    choice = game == 1 and field(c, 1, "mode") == 2
    assert c["hCompact"] == choice
    labels = 3 if choice else 4
    assert line(labels) == (b" NEW BEST   TOTAL   " if choice and improved else b"  STAGE     TOTAL   ")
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
        if not choice:
            assert line(8)[3:17] == b"NEW STAGE BEST"
            assert line(8)[2] == line(8)[17] in (1, 2, 32)
        # The internal credit is still exact, even though it is no
        # longer a third player-facing number.
        credit = attempt if gain is None else gain
        assert points(c.m[SYM["sGain"]:SYM["sGain"]+3]) == credit
    elif not choice or not c["hResult"]:
        target = b"MATCHED BEST" if best == attempt else f"BEST {best}".encode()
        assert line(6 if choice else 8).strip() == target
    if c["sCursor"] != (18, 9, 9)[game]:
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
        label = 0x9c00 + (6 if c["hCompact"] else 14)*32
        assert c.m[0, label+1] == 3
        assert bytes(c.m[0, label+16:label+19]) == f"{i+1}/{len(trophies)}".encode()
        start = 14*0x4000 + SYM["PowerWords" if c["hCompact"] else "ResultWords"] + 224*(trophy-1)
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


def picker_segments(c, counts):
    """Every position, including the active row, uses mint only for clears."""
    for game, stages in enumerate((18, 9, 9)):
        y = 35 + 32*game
        step = 72 // stages
        for i in range(stages):
            r, g, b = c.p.screen.image.getpixel((37 + i*step, y))[:3]
            assert (g > 180 and b > 160 and r < g) == (i < counts[game])


def opening(c):
    c.shot("title")
    menu_press(c, "b")
    c.shot("locked")
    menu_press(c, "left")
    assert c["sCursor"] == 2
    menu_press(c, "up")
    assert c["sCursor"] == 8
    menu_press(c, "start")
    assert c["sCursor"] == 17 and c["sPage"] == 9
    menu_press(c, "a")
    c.shot("skill-goal")
    for key in ("up", "down"):
        menu_press(c, key)
        assert c["sCursor"] == 17
    menu_press(c, "right")
    assert c["sCursor"] == 0
    menu_press(c, "b")
    menu_press(c, "b")
    assert not c["hArcadeReady"]
    menu_press(c, "start")
    assert c["hArcadeReady"]
    c.shot("fresh")
    picker_segments(c, (0, 0, 0))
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
    """Keep the stage and actual record visible at the retry decision."""
    def row(y):
        start = 0x9c00 + y*32
        return bytes(c.m[0, start:start+20])

    attempt, best = live(c, game)
    assert row(4).strip() == f"STAGE {c['sCursor']}".encode()
    assert row(6).strip() and row(13).strip()
    assert row(8)[:10].strip() == b"SCORE"
    assert row(8)[10:].strip() == (b"BEST" if best else b"")
    assert not row(9).strip()
    assert row(10)[:10].strip() == str(attempt).encode()
    assert row(10)[10:].strip() == (str(best).encode() if best else b"")


def magic(c):
    c.map(0)
    c.launch()
    room(c, platform.SINGLES[0])
    result(c, 0, 740, 740, 740)
    c.shot("first-clear")
    c.tap("a", 75)
    assert live(c, 0) == (0, 0)
    room(c, platform.ROUTES[1])
    result(c, 0, 3980, 3980, 4720)
    c.shot("second-clear")
    older = c.ram()
    c.step(38, "start")
    assert c["sCursor"] == 2 and not c["hArcadeGame"]
    c.step(6)
    c.tap("left")
    assert c["sCursor"] == 1 and c["sLimit"] == 3
    c.shot("map-best")
    c.launch()
    assert live(c, 0) == (0, 740)
    room(c, platform.ROUTES[0])
    result(c, 0, 2390, 2390, 6370, gain=1650)
    c.shot("record")
    newer = c.ram()
    for script, score in ((platform.SINGLES[0], 740), (platform.ROUTES[0], 2390)):
        c.tap("b", 39)
        assert live(c, 0) == (0, 2390)
        room(c, script)
        result(c, 0, score, 2390, 6370, False)
        assert c.ram() == newer
        c.shot("best-kept" if score == 740 else "best-tied")
    c.tap("a", 75)
    room(c, "24:b 30:ra 8:a 18:ra 625:r")
    assert field(c, 0, "wMode") == 2 and live(c, 0) == (100, 3980)
    assert c.ram() == newer
    loss_card(c, 0)
    c.shot("room-loss")
    c.tap("a", 12)
    assert live(c, 0) == (0, 3980)
    c.exit()
    assert c.picker_score() == 6370
    picker_segments(c, (2, 0, 0))
    c.map(0, 2)
    c.tap("right")
    assert c["sCursor"] == 3
    c.shot("room-map")
    c.launch()
    for stage, script in enumerate(platform.ROUTES[2:], 3):
        if stage > 3:
            c.tap("a", 75)
        assert field(c, 0, "wStage") == stage-1 and live(c, 0) == (0, 0)
        c.shot(f"room-{stage:02}")
        room(c, script)
        assert c["sMagic"] == stage
        total = platform.SCORES[stage-1]
        award = total-platform.SCORES[stage-2]
        result(c, 0, award, award, total)
        c.shot(f"room-{stage:02}-clear")
    assert c.profile(0)[SKILL:SKILL+3] == bytes([7, 3, 1])
    c.tap("a", 42)
    assert c["sLimit"] == c["sCursor"] == 18 and not c["hArcadeGame"]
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
        assert field(c, 0, "wStage") == 17

        def observe():
            return tuple(field(c, 0, "w"+k) for k in
                         ("StormShown", "StormX", "StormWait", "Hp", "X"))

        def arena():
            return tuple(bytes(c.m[i, 0x9820:0x9a20]) for i in (0, 1))

        clean = arena()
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
        c.step(80, "left", "b")  # A now chooses Resume
        assert observe() == paused and arena() == marked
        c.step(4)
        c.tap("start", 29)
        assert observe()[0:2] == (2, 20) and observe()[3] == 3
        c.shot("magic-strike")
        c.step(20)
        assert arena() == clean and observe()[3] == 3
        c.step(620, "b")
        assert field(c, 0, "wMode") == 2 and observe()[3] == 0
        c.tap("a", 12)
        assert field(c, 0, "wMode") == 0 and arena() == clean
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
        assert c["sCursor"] == 7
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


def shown_ranks(c, pick):
    """Read all ranks from the displayed card, including the selected row."""
    assert c.m[0xff40] == 0x89
    cursor = field(c, 1, "cursor")
    ranks = powers(c)
    rom = ROM.read_bytes()
    if pick:
        assert ranks[cursor] < 2
        layout = ((10, 0), (11, 3), (12, 4), (13, 2)) if c["hCompact"] else ((6, 0), (8, 1), (10, 2))
        for y, row in layout:
            i = row if row < 3 else 1
            addr = 0x9c00 + y*32 + 1
            start = SYM["ChoiceRows"] + (row*3 + ranks[i])*18
            expected = bytearray(rom[start:start+18])
            if i != cursor:
                expected[0] = 32
            assert bytes(c.m[0, addr:addr+18]) == expected, (y, i, ranks, cursor)
            ink = c.m[1, addr:addr+18]
            assert ink[3] == (5 if i == cursor else 7 if ranks[i] == 2 else 3)
            assert all(bool(a & 8) == (row >= 3 or ranks[i] == 1) for a in ink[-4:])
            if row < 3 and ranks[i] != 1:
                assert expected[-3:] == (b"ADD" if not ranks[i] else b"MAX")
        return
    for i, level in enumerate(ranks):
        guide = c["hCardKind"] == 3
        if guide and i == 1:
            for half in (0, 1):
                at = 0x9c00 + (10+half)*32
                glyph = SYM[f"GuideMongo{half}"]
                expected = bytearray(rom[glyph:glyph+8])
                if cursor != 1:
                    expected[0] = 32
                assert bytes(c.m[0, at+1:at+9]) == expected
                assert c.m[1, at+4] == (5 if cursor == 1 else 3)
                base = 114+half*4
                assert c.m[0, at+15:at+18] == [base+level, base+3, base+2]
                assert all(v & 8 for v in c.m[1, at+15:at+18])
            continue
        at = 0x9c00 + ((9, 10, 12)[i] if guide else 6+2*i)*32
        assert c.m[0, at+2] == (5, 30, 31)[i]
        name = (b"FAST CAST", b"MONGO", b"DASH BLAST")[i]
        assert bytes(c.m[0, at+4:at+15]).rstrip() == name
        assert bytes(c.m[0, at+15:at+18]) == f"{level}/2".encode()
        assert (c.m[0, at+1] == 4) == (cursor == i)


def wave_start(c):
    assert live(c, 1)[0] == 0
    for key in ("stars", "bestChain", "xp", "surge", "chainSize", "bossBite"):
        assert not field(c, 1, key), key
    assert field(c, 1, "heart") == 4


def court(c):
    c.tap("down")
    c.map(1)
    c.tap("right")
    assert c["sCursor"] == 1
    c.launch()
    c.shot("court-lesson")
    shown, previous = set(), 0
    for n, keys in json.loads(Path("survival/fast-cast.json").read_text()):
        c.step(n, *keys)
        mode = field(c, 1, "mode")
        stage = field(c, 1, "wave")+1
        if mode == 1 and previous != 1:
            wave_start(c)
            assert sum(powers(c)) == (0, 1, 2, 2, 3, 3, 4, 4, 4)[stage-1]
        if mode == 1 and field(c, 1, "seconds") <= 10 and stage not in shown:
            c.shot(f"wave-{stage:02}")
            shown.add(stage)
        if mode == 7 and previous == 1:
            assert c["sArena"] == stage
            if stage == 3:
                boss = c.copies(1)
        if mode in (2, 4, 6) and (mode == previous or previous == 7):
            total = FAST_CAST[stage-1]
            award = total-(FAST_CAST[stage-2] if stage > 1 else 0)
            result(c, 1, award, award, total)
            assert c["sArena"] == stage
            c.shot(f"wave-{stage:02}-clear")
            if mode == 2:
                shown_ranks(c, True)
            if stage == 1:
                pending = c.ram()
        previous = mode
    assert len(shown) == 9 and c["sArena"] == 9
    result(c, 1, 8890, 8890, FAST_CAST[-1])
    c.shot("wave-09-clear")
    assert c.profile(1)[SKILL:SKILL+3] == bytes([6, 4, 0])
    c.exit()
    assert c.picker_score() == FAST_CAST[-1]
    return pending, boss


def allocate(c, target):
    """Edit one rank at a time, checking the unspent count after each tap."""
    budget = (0, 1, 2, 2, 3, 3, 4, 4, 4)[field(c, 1, "wave")]
    assert sum(target) == budget and field(c, 1, "mode") == 8
    for sign, button in ((1, "left"), (-1, "right")):
        for i, rank in enumerate(target):
            n = sign * (powers(c)[i] - rank)
            if n <= 0:
                continue
            delta = (i - field(c, 1, "cursor")) % 3
            if delta:
                c.tap("down" if delta == 1 else "up", 4)
            assert field(c, 1, "cursor") == i
            for _ in range(n):
                c.tap(button, 4)
                assert sum(powers(c)) + field(c, 1, "editLeft") == budget
    assert powers(c) == target and field(c, 1, "editLeft") == 0
    check_heading(c, c["sCursor"], 123)
    shown_ranks(c, False)


def wave_replay(c):
    c.map(1)
    c.shot("court-map")
    c.tap("up")
    c.tap("up")
    assert c["sCursor"] == 3
    c.launch("start")
    assert powers(c) == (2, 0, 0)
    allocate(c, (0, 1, 1))
    c.shot("powers")
    # Play the recorded Dozer segment with Mongo and Dash Blast.
    # A single press commits the build and starts at the same tick.
    for i, (n, keys) in enumerate(json.loads(Path("survival/clear.json").read_text())[180:274]):
        c.step(n, *keys)
        if i == 0:
            wave_start(c)
    result(c, 1, 9820, 9820, 88010, gain=1170)
    assert c.profile(1)[SKILL+2] == 1 and c["hFresh"] == 15
    c.shot("bite-club-replay")
    c.tap("b", 4)
    wave_start(c)
    c.step(1600)
    assert field(c, 1, "mode") == 3
    assert live(c, 1)[1] == 9820 and sum(c.records(1)) == 88010
    loss_card(c, 1)
    c.shot("wave-loss")
    c.tap("start", 45)
    assert c["sCursor"] == 3
    c.launch()
    assert powers(c) == (0, 1, 1)
    c.exit()
    return c.copies(1)


def court_retry(image):
    """Exercise both sides of the input boundary on the first earned card."""
    route = json.loads(Path("survival/clear.json").read_text())
    for held in ((), ("a", "b", "down")):
        with boot(image) as c:
            c.picker(1)
            c.map(1)
            c.launch()
            # Leave three ticks on the timer before the final turn.
            remaining = sum(n for n, _ in route[:2]) + 20*60 - 3
            for n, keys in route:
                c.step(min(n, remaining), *keys)
                remaining -= min(n, remaining)
                if not remaining:
                    break
            assert field(c, 1, "seconds") == 1 and field(c, 1, "subsecond") == 3
            c.step(3, *held)
            assert field(c, 1, "mode") == 2 and field(c, 1, "confirmGuard")
            if held:
                c.step(20, *held)
                assert field(c, 1, "mode") == 2 and not field(c, 1, "cursor")
                c.step(2)
            # Even a series of new Nova taps cannot restart the stage.
            # A later deliberate B replays without spending the upgrade.
            for _ in range(8):
                c.step(2, "b")
                c.step(10)
                assert field(c, 1, "mode") == 2
            retry = 0x9c00 + 16*32 + c["hRetryCol"]
            assert c["hRetryGuard"] and c.m[1, retry:retry+6] == [8+3]*6
            c.step(18)
            assert not c["hRetryGuard"] and c.m[1, retry:retry+6] == [8+5]*6
            c.step(2, "b")
            assert field(c, 1, "mode") == 1 and not field(c, 1, "wave")
            c.step(16, "b")
            assert not field(c, 1, "novaWait") and c.profile(1)[EXTRA+1] == 0x40


def court_guide(image, saved):
    """The pause guide is read-only and every illustrated power is live."""
    with boot(image, saved) as c:
        c.picker(1)
        c.map(1)
        c.launch()
        c.step(80, "left")
        c.tap("start", 8)
        assert field(c, 1, "mode") == 5
        original = bytes(c.m[0, 0x9c00:0x9e40])
        def state():
            return (c.ram(), powers(c), live(c, 1),
                    tuple(field(c, 1, f) for f in ("time", "heart", "px", "py", "dashWait",
                                                  "novaWait", "xp", "seconds", "subsecond")))
        frozen = state()
        c.tap("b", 6)
        for i in range(3):
            assert c["hCardKind"] == 3 and field(c, 1, "cursor") == i
            shown_ranks(c, False)
            frames = set()
            for _ in range(16):
                c.step(4)
                frames.add(tuple(t for row in (13, 14, 15)
                                 for t in c.m[0, 0x9c01+32*row:0x9c06+32*row]))
            if i != 1 or powers(c)[1]:
                assert len(frames) > 1, i
            assert state() == frozen
            c.shot(f"court-guide-{i}")
            c.tap("down", 8)
        c.tap("b", 8)
        assert bytes(c.m[0, 0x9c00:0x9e40]) == original and state() == frozen
        c.tap("b", 8)
        c.step(12, "a")
        assert field(c, 1, "mode") == 1 and not field(c, 1, "dashWait")
        assert c.ram() == frozen[0]
        c.exit()


def configurations(image, pending, boss, replay):
    court_retry(image)
    court_guide(image, replay)
    with boot(image, pending) as c:
        c.picker(1)
        c.map(1)
        c.shot("power-due-map")
        c.launch("start")
        assert powers(c) == (0, 0, 0) and field(c, 1, "editLeft") == 1
        c.tap("a")
        assert field(c, 1, "mode") == 8
        allocate(c, (0, 0, 1))
        c.tap("b", 46)
        assert c.ram() == pending
        c.launch()
        assert field(c, 1, "mode") == 2 and powers(c) == (0, 0, 0)
        c.shot("power-due")
        assert bytes(c.m[0, 0x9c24:0x9c30]) == b"PICK A POWER"
        shown_ranks(c, True)
        c.tap("down")
        shown_ranks(c, True)
        # Clear Feeding Time with Mongo, then return via its map, change to
        # Fast Cast and improve it without playing the opening again.
        for i, (n, keys) in enumerate(json.loads(Path("survival/clear.json").read_text())[82:175]):
            c.step(n, *keys)
            if i == 0:
                wave_start(c)
                assert field(c, 1, "wave") == 1 and powers(c) == (0, 1, 0)
                assert c.records(1)[:2] == [4350, 0]
        result(c, 1, 9640, 9640, 13990)
        # Moving the cursor on a scored pick must leave both numbers,
        # the record announcement and the underlying save intact.
        earned = c.ram()
        for _ in range(3):
            c.tap("down")
            shown_ranks(c, True)
            result(c, 1, 9640, 9640, 13990)
            assert c.ram() == earned
        due = c.profile(1)[EXTRA+2]
        c.tap("start", 40)
        c.launch("start")
        allocate(c, (1, 0, 0))
        for n, keys in json.loads(Path("survival/fast-cast.json").read_text())[80:179]:
            c.step(n, *keys)
        result(c, 1, 9670, 9670, 14020, gain=30)
        assert c.profile(1)[EXTRA+2] == due
    with boot(image, boss) as c:
        assert c["sArena"] == 3 and c.records(1)[2] == 8650
    with boot(image, replay) as c:
        # The Fast Cast II replay is lower scoring. Save the
        # chosen ranks, keep the record and leave every other slot alone.
        c.picker(1)
        c.map(1)
        c.tap("up")
        c.tap("up")
        assert c["sCursor"] == 3
        before = c.profile(1)[EXTRA:EXTRA+9]
        c.launch("start")
        allocate(c, (2, 0, 0))
        for n, keys in json.loads(Path("survival/fast-cast.json").read_text())[180:315]:
            c.step(n, *keys)
        result(c, 1, 8650, 9820, 88010, False)
        c.shot("wave-best-kept")
        after = c.profile(1)[EXTRA:EXTRA+9]
        assert after == before[:2] + bytes([0x82]) + before[3:]
    with boot(image, replay) as c:
        c.picker(1)
        c.map(1)
        for stage, budget in zip(range(9, 1, -1), (4, 4, 4, 3, 3, 2, 2, 1)):
            assert c["sCursor"] == stage
            c.launch("start")
            assert field(c, 1, "mode") == 8
            if stage == 3:
                assert powers(c) == (0, 1, 1)
            legal = {r for r in product(range(3), repeat=3) if sum(r) == budget}
            start = powers(c)
            c.tap("right", 4)  # nothing left to spend
            assert powers(c) == start
            for split in sorted(legal):
                allocate(c, split)
            # The last split has at least one Fast Cast rank.
            old = powers(c)[0]
            if field(c, 1, "cursor"):
                c.tap("down" if field(c, 1, "cursor") == 2 else "up", 4)
            c.step(20, "left")
            c.step(3)
            c.tap("a")
            assert powers(c)[0] == old - 1 and field(c, 1, "editLeft") == 1
            assert field(c, 1, "mode") == 8
            c.tap("b", 46)
            assert c.ram() == replay  # cancelling the edit changes nothing
            c.tap("right" if 4 <= stage <= 6 else "left")
        assert c["sCursor"] == 1
        c.launch("start")
        assert powers(c) == (0, 0, 0) and field(c, 1, "mode") == 1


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
    totals = (1150, 2250, 3440, 4530, 5670, 6830, 7960, 9140, 10280)
    for stage, order in enumerate(ORDERS, 1):
        if stage > 1:
            c.tap("a", 94)
        assert d["Stage"] == stage and live(c, 2) == (0, 0)
        c.shot(f"board-{stage:02}")
        for slot in order:
            cross(d, slot, board_records=True)
            if d["Count"] < 3:
                assert c["sRiver"] == stage-1
                assert sum(c.records(2)) == (totals[stage-2] if stage > 1 else 0)
                if stage == 1 and d["Count"] == 1:
                    gate = c.ram()
        c.step(70)
        value = totals[stage-1]-(totals[stage-2] if stage > 1 else 0)
        result(c, 2, value, value, totals[stage-1])
        c.shot(f"board-{stage:02}-clear")
    assert c["sRiver"] == 9 and c["sTotal"] == 36
    # A new best must leave both voices of the last bell intact.
    assert (c.m[0xff12], c.m[0xff17]) == (0x82, 0x62)
    ribbon(c, [9, 8])  # Grand Champion and Puddle Queen
    assert c["hUnread"] == c["sAwards"] == 17
    assert c.profile(2)[SKILL:SKILL+3] == bytes([3, 2, 3])
    c.exit()
    assert c["hFresh"] == 9 and c.picker_score() == 10280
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
    d = first_board(c)
    express(c, d)
    assert c["sAwards"] == 18 and c["hFresh"] == 17 and c["hUnread"] == 17
    assert live(c, 2) == (1140, 1150) and sum(c.records(2)) == 10280
    full = c.copies(2)
    # Rapid B must never trigger another replay. A deliberate retry
    # after the buttons settle needs this stage's original graphics.
    c.step(1, "b")
    c.step(22)
    assert d["Mode"] == 3
    c.step(1, "b")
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
        assert d["Mode"] == 1 and not d["Pending"]
        assert c.ram() == data
        c.tap("a", 12)
        assert d["Falls"] == 1 and d["Bits"] == 1 and not d["Pending"]
        cross(d, 1, board_records=True)
        assert not any(c.records(2))
        cross(d, 2, quick=True, board_records=True)
        assert d["Load"] and c["sRiver"] == 1
        assert c.profile(2)[SKILL] < 3 and not any(c.profile(2)[EXTRA:EXTRA+4])
        score = live(c, 2)[0]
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
        c.tap("start", 46)
        assert c["sCursor"] == 1
        c.launch()
        express(c, d)
        c.step(28)
        result(c, 2, 1140, 1140, 1140, False)
        c.shot("board-best-tied")
        c.tap("start", 46)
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


def gallery(image, data):
    with boot(image, data) as c:
        assert c["sTotal"] == 36 and c["sAwards"] == 18
        assert not c["hFresh"] and not c["hUnread"]
        assert all(c.m[SYM["sMedals"]:SYM["sMedals"]+18])
        c.picker(0)
        for game, total in enumerate((130820, 88010, 10280)):
            assert c["hArcadeChoice"] == game + 1
            assert sum(c.records(game)) == total == c.picker_score()
            picker_segments(c, (18, 9, 9))
            menu_press(c, "down")
        c.shot("picker")
        menu_press(c, "select")
        menu_press(c, "start")
        c.shot("skills")
        menu_press(c, "a")
        for i in range(18):
            cursor = (9+i) % 18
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
        assert c["sCursor"] == 17
        c.step(16, "left")
        assert c["sCursor"] == 14
        c.step(22)
        assert c["sCursor"] == 14
        c.step(40, "b", "down")
        c.step(12)
        assert c["hArcadeReady"] and c["hArcadeChoice"] == 1
        c.tap("select")
        c.step(23, "down")
        assert c["sCursor"] == 6
        c.step(30)
        assert c["sCursor"] == 6 and c.ram() == data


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
        if game == 0 and bank == 1:
            variant = SYM["MagicType"]+13*0x4000
            length = SYM["MagicTypeEnd"] - SYM["MagicType"]
            expected = expected[:-length] + image[variant:variant+length]
        assert bytes(c.m[bank, 0x9000:0x9000+size]) == expected, (game, label)


def pause_cards(image, two):
    # Use the last unlocked stage of each game with the test run's records.
    for game, stage in enumerate((18, 9, 9)):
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


def map_memory(image, completed):
    """Walk the turns from both sides. A hold never reverses itself."""
    with boot(image, completed) as c:
        c.picker(0)
        for game, width in enumerate((6, 3, 3)):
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
            for _ in range(2):
                c.step(4, "down", "start")
                c.step(46, "down")
                assert field(c, game, g.mode) == (5, 5, 4)[game] and c["hPauseChoice"] == 0
                c.step(5)
                c.tap("up", 5)
                assert not c["hPauseChoice"]
                c.shot(f"{g.name}-pause")
                if game == 0:
                    c.tap("b", 4)
                    assert field(c, game, g.mode) == 5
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
                c.tap("start", 6)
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
    """The lesson, a quick exit from a clear, then the first fresh B."""
    with boot(image) as c:
        c.picker(1)
        c.map(1)
        c.launch()
        c.tap("b", 28)
        assert not c["hArcadeGame"] and c["sCursor"] == 1
        c.launch()
        for n, keys in json.loads(Path("survival/fast-cast.json").read_text()):
            c.step(n, *keys)
            if field(c, 1, "mode") == 2:
                break
        assert c["hRetryGuard"]
        saved = c.ram()
        c.tap("start", 90)
        assert c["sCursor"] == 1
        c.tap("right")
        c.step(3, "a")
        for _ in range(32):
            c.step(1)
            if c["hArcadeGame"] == 2 and c["hCardKind"] == 2 and c.m[0xff40] == 0x89:
                break
        c.step(2)
        assert field(c, 1, "mode") == 2
        c.tap("b", 32)
        assert not c["hArcadeGame"] and c["sCursor"] == 2 and c.ram() == saved
    # Recreate the Stage 4 result. A uses the last highlighted row.
    # B preserves the original split. Start leaves a pending Stage 5.
    for button in ("a", "b", "start"):
        with boot(image) as c:
            c.picker(1)
            c.map(1)
            c.launch()
            for n, keys in json.loads(Path("survival/fast-cast.json").read_text()):
                c.step(n, *keys)
                if c["sCursor"] == 4 and field(c, 1, "mode") == 2 and field(c, 1, "cursor") == 2:
                    break
            c.step(18)
            assert c["hFresh"] == 13 and c["hResult"] == 1
            assert powers(c) == (2, 0, 0) and sum(c.records(1)) == 33270
            saved = c.ram()
            top = bytes(c.m[0, 0x9c00:0x9d20])
            shown_ranks(c, True)
            c.shot("court-dash")
            c.tap("up", 4)
            shown_ranks(c, True)
            assert field(c, 1, "cursor") == 1 and not c["hRetryGuard"]
            c.step(132)
            assert field(c, 1, "cursor") == 1 and c.ram() == saved
            assert bytes(c.m[0, 0x9c00:0x9d20]) == top
            c.shot("court-mongo")
            c.tap(button, 40)
            if button == "start":
                assert not c["hArcadeGame"] and c["sCursor"] == 4 and c.ram() == saved
                c.tap("left")
                c.launch()
                assert field(c, 1, "mode") == 2 and c["sCursor"] == 5
                c.tap("down", 8)
                assert field(c, 1, "cursor") == 2
                c.shot("court-pending-dash")
                c.tap("a", 40)
            assert field(c, 1, "mode") == 1
            assert c["sCursor"] == (4 if button == "b" else 5)
            assert powers(c) == {"a": (2, 1, 0), "b": (2, 0, 0), "start": (2, 0, 1)}[button]
            assert c.records(1)[3] == 10600 and c["hFresh"] == 13
            # A caption temporarily takes the place of some control
            # patterns on the result. The first pause needs all of them.
            c.tap("start", 8)
            assert field(c, 1, "mode") == 5 and not c["hLastEffect"]
            card_patterns(c, 1, image)


def simultaneous(image, replay):
    # Eight Magic rooms and nine Court waves. A clean fast first board
    # can finish two goals and two skills at once. Only the fixture is
    # synthetic. All four unlocks must come from the controller route.
    d = bytearray(without_stars(replay))
    magic = d[256:336]
    magic[0] = 8
    magic[1:4] = bcd(platform.SCORES[7])
    magic[BESTS+8*3:BESTS+18*3] = bytes(30)
    d[256:339] = d[384:467] = encode(magic)
    with boot(image, d) as c:
        assert c["sTotal"] == 17 and not c["hUnread"]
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
        c.tap("b")  # title shortcut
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


def capped_gain(image, data):
    # Recompute the actual credit, including a partially capped total.
    for credit in (0, 10):
        d = bytearray(data)
        magic = d[256:336]
        magic[BESTS+3:BESTS+6] = bcd(9_999_990-740-credit)
        d[256:339] = d[384:467] = encode(magic)
        with boot(image, d) as c:
            c.picker(0)
            assert c.picker_score() == 9_999_990-credit
            c.map(0)
            c.tap("left")
            c.tap("left")
            c.launch()
            room(c, platform.ROUTES[0])
            result(c, 0, 2390, 2390, 9_999_990, gain=credit)
            c.shot(f"stage-cap-{credit}")


def victory_exit(image):
    with boot(image) as c:
        c.picker(0)
        c.map(0)
        c.launch()
        for n, keys in platform.decode(platform.ROUTES[0]):
            for _ in range(n):
                c.step(1, *keys)
                if field(c, 0, "wMode") == 3:
                    c.exit()
                    assert c.picker_score() == 2390 and c["sMagic"] == 1
                    return
        raise AssertionError("no victory animation")


def check(image):
    assert image == ROM.read_bytes(), "rebuild for the exact ROM and link symbols"
    print("SHA-256", sha256(image).hexdigest(), flush=True)
    shared_hero(image)
    transitions(image)
    with boot(image) as c:
        opening(c)
        before, after = magic(c)
        pending, boss = court(c)
        replay = wave_replay(c)
        gate = boards(c)
        full, two = board_replay(c)
    lightning(image, two)
    gallery(image, without_stars(full))
    pause_cards(image, two)
    map_memory(image, two)
    pause_routes(image, two)
    court_choices(image)
    print("Map bends, per-game cursor memory, pause exits and direct Court choices passed.", flush=True)
    simultaneous(image, replay)
    print("Four simultaneous trophies, rotating titles, individual reads and Next passed.", flush=True)
    print("36 stages, 27 gates and 18 earned trophies. Totals 130820 / 88010 / 10280.", flush=True)
    configurations(image, pending, boss, replay)
    unfinished(image, gate, two)
    victory_exit(image)
    print("Pauses, replays, losses, rank combinations, input release and unfinished stages passed.", flush=True)
    fresh_start(image)
    recover(image, before, after)
    boundaries(image, full)
    capped_gain(image, before)
    print("Fresh saves, interrupted writes, CRC, generation wrap and seven-digit totals passed.")


if __name__ == "__main__":
    check((Path(sys.argv[1]) if len(sys.argv) == 2 else ROM).read_bytes())
