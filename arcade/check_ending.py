"""Stage nine, verified collection completion and trophy replay on disposable saves."""
from hashlib import sha256

from check_menus import (Crossing, LEVELS, ORDERS, ROM, SYM, TOTALS, boot, card_row,
                         court_steps, cross, display_rgb, failed_readback, field,
                         live, platform, result, ribbon, room, room_save, without_stars)
from check_profiles import BESTS, MAGIC_VERSION, bcd, encode
from interface import UI_ACTIONS
from lettering import Canvas


def records(counts):
    """Current-format stage bests, Fast Cast II and no skill trophies or stars."""
    data = bytearray(8192)
    for game, count in enumerate(counts):
        p = bytearray(80)
        if game == 1 and count:
            p[LEVELS:LEVELS+2] = bytes((2, 1))
        p[0] = count
        p[77:] = bytes((0xd2 if game else MAGIC_VERSION, game+1, 1))
        score = (7000, 13000, 1000)[game]
        p[BESTS:BESTS+count*3] = bcd(score)*count
        p[1:4] = bcd(count*score)
        start = 256*(game+1)
        data[start:start+83] = data[start+128:start+211] = encode(p)
    return bytes(data)


def ninth(c, game):
    """Play from the map and return the expected score for this attempt."""
    c.map(game, 9)
    if game == 0:
        c.launch()
        room(c, platform.ROUTES[16])
        c.tap("a", 42)
        room(c, platform.ROUTES[17])
        score = 27160
    elif game == 1:
        # Replace the route's A Next with A Play. Match the first moving tick.
        c.tap("a", 13)
        assert field(c, 1, "time") == 6
        for ticks, keys in list(court_steps(9))[2:]:
            c.step(ticks, *keys)
        c.step(48)
        score = TOTALS[-1] - TOTALS[-2]
    else:
        c.launch()
        d = Crossing(c)
        # Launch timing changes ride layouts and the speed and precision
        # bonuses. Count each rescue award in tens before the next crossing.
        score = 0
        for count, gate in enumerate(ORDERS[8], 1):
            cross(d, gate, board_records=True)
            assert d["Count"] == count
            score += d["Last"] * 10
        assert d["Count"] == 3
        c.step(48)
    assert c["sCursor"] == c.profile(game)[0] == 9
    return score


def footer(c, game, ending):
    """Compare all 1,280 pixels, including the join between signed pattern banks."""
    assert c["hCelebrate"] == ending
    row = Canvas(160, 8)
    row.button(5, 0, "A")
    row.text(16, 1, "ENDING" if ending else "GAMES", narrow=True)
    x, start = (52, 85) if game == 1 else (60, 97)
    row.button(x, 0, "B")
    row.text(x+11, 1, "MAP", narrow=True)
    row.button(start, 0, "START")
    row.text(start+27, 1, "UPGRADES" if game == 1 else "REPLAY", narrow=True)
    colors = [bytes(display_rgb(color)) for color in UI_ACTIONS]
    actual = c.p.screen.image.crop((0, 128, 160, 136)).convert("RGB")
    assert actual.tobytes() == b"".join(colors[i] for line in row.rows for i in line)


def page(c, image, name):
    assert not c["hArcadeGame"] and not c["hArcadeReady"]
    assert c.m[0xff40] in (0x91, 0x99) and not c.m[0xff4d] & 128
    base = 0x9c00 if c.m[0xff40] & 8 else 0x9800
    for bank, suffix in enumerate(("Map", "Attrs")):
        offset = 14*0x4000 + SYM[name+suffix]
        flag = c["hPage"] if bank else 0
        assert bytes(c.m[bank, base:base+576]) == bytes(v | flag for v in image[offset:offset+576])


def watch(c, image, key):
    """Hold each action past the last note. Advance only after release."""
    saved, unread, game = c.ram(), c["hUnread"], c["hArcadeChoice"]
    for name, button in (("Champion", key), ("Credits", "a")):
        c.step(40, button)
        page(c, image, name)
        assert c.p.sound.ndarray.any()
        c.step(312, "a")  # includes Start directly into A on the trophy route
        page(c, image, name)
        assert not c.p.sound.ndarray.any()
        c.step(4)
        assert c.ram() == saved
        c.shot("ending-"+name.lower())
    c.step(50, "a", "down")
    assert not c["hArcadeReady"] and c["hArcadeChoice"] == game
    c.step(22)
    assert c["hArcadeReady"] and not c["hChime"] and not c["hCelebrate"]
    assert c["hUnread"] == unread and c.ram() == saved
    assert c.picker_score() == sum(c.records(game-1))


def no_replay(c):
    """Start on a locked or unverified case must leave its caption intact."""
    assert c["sCursor"] == 8
    caption = (0, 72, 160, 144)
    before = c.p.screen.image.crop(caption).tobytes()
    c.tap("start")
    assert c.p.screen.image.crop(caption).tobytes() == before


def collection(image, game):
    counts = [9]*3
    counts[game] = 8
    with boot(image, records(counts)) as c:
        assert c["sTotal"] == 26 and not c["hCelebrate"]
        c.picker(game)
        prior = (56000, 104000, 8000)[game]
        score = ninth(c, game)
        assert c.records(game)[8] == score
        result(c, game, score, score, prior+score)
        saved = c.copies(game)
        assert c["sTotal"] == 27 and c["sAwards"] < 18 and c["hFresh"] == 9
        footer(c, game, True)
        first = SYM["hPrizes"]
        prizes = list(reversed(c.m[first:first+c["hUnread"]]))
        assert prizes[:2] == [9, 6+game]
        if game == 2:
            # This clean route also earns Perfect Balance and Dry Clean Only.
            assert prizes == [9, 8, 18, 16]
        ribbon(c, prizes)
        if game == 1:
            c.tap("start")
            c.tap("b")
            footer(c, game, True)
        watch(c, image, "a")
        assert c.ram() == saved and c["hFresh"] == 9
        c.tap("select")
        c.tap("a")
        assert c["sCursor"] == 8 and c["hUnread"] == len(prizes)-1
        assert [i for i, (a, b) in enumerate(zip(saved, c.ram())) if a != b] == [0x408]
        watch(c, image, "start")
        assert c["hFresh"] == prizes[1]
        # Replaying the very same final stage cannot offer a second ending.
        replay = ninth(c, game)
        best = max(score, replay)
        assert c.records(game)[8] == best
        result(c, game, replay, best, prior+best, improved=replay > score, gain=best-score)
        footer(c, game, False)
        assert not c["hResult"]
        c.tap("a", 42)
        assert c["hArcadeReady"] and c["hArcadeChoice"] == game+1
    # Reboot from the result. The usual A Next action and arrows still work.
    with boot(image, saved) as c:
        c.tap("select")
        c.tap("a")
        assert c["sCursor"] == 8
        assert c.records(game)[8] == score
        assert sum(c.records(game)) == prior+score
        c.tap("a")
        assert c["sCursor"] == prizes[1]-1 and c["hUnread"] == len(prizes)-2
        c.tap("right")
        assert c["sCursor"] == (6, 8, 5)[game]  # next displayed case after the game clear
        c.tap("b")
        c.tap("select")
        assert not c["hArcadeReady"]  # entered from the title
    return saved


def ordinary(image, game):
    counts = [0]*3
    counts[game] = 8
    with boot(image, records(counts)) as c:
        c.picker(game)
        ninth(c, game)
        footer(c, game, False)
        c.shot(("magic", "court", "puddle")[game]+"-nine")
        saved = c.ram()
        c.tap("start", 70)
        if game == 1:
            c.tap("b")
            footer(c, game, False)
            c.tap("b", 46)
            assert c["sCursor"] == 9 and not c["hArcadeGame"]
            c.launch()
        assert c["sCursor"] == 9 and live(c, game)[0] == 0
        assert c["hArcadeGame"] == game+1 and c.ram() == saved
        c.exit()
        ninth(c, game)
        c.tap("b", 44)
        assert not c["hArcadeGame"] and c["sCursor"] == 9


def existing(image, data):
    with boot(image, data) as c:
        assert c["sTotal"] == 27 and not c["hCelebrate"] and not c["hUnread"]
        c.picker(0)
        for key in ("select", "up", "left", "a"):
            c.tap(key)
        assert c["sCursor"] == 8
        c.shot("ending-trophy")
        watch(c, image, "start")
        assert c.ram() == data


def back_out(image):
    # An old single-room best unlocks no ending. Read the locked case,
    # finish the pair, then leave via the map instead of watching.
    with boot(image, room_save(17, 9, 9)) as c:
        assert c["sTotal"] == 26
        c.picker(0)
        for key in ("select", "up", "left", "a"):
            c.tap(key)
        no_replay(c)
        c.tap("select")
        c.map(0, 9)
        c.launch()
        assert field(c, 0, "wStage") == 16 and live(c, 0) == (0, 0)
        room(c, platform.ROUTES[16])
        assert not c["hCelebrate"] and c["sTotal"] == 26
        c.tap("a", 42)
        room(c, platform.ROUTES[17])
        result(c, 0, 27160, 27160, platform.SCORES[-1], gain=13580)
        footer(c, 0, True)
        c.copies(0)
        c.tap("b", 44)
        assert not c["hCelebrate"] and c["sCursor"] == 9
        for key in ("b", "select", "a", "start"):
            c.tap(key)
        page(c, image, "Champion")
        c.tap("select")
        assert c["hArcadeReady"]


def failed(image):
    data = records((8, 9, 9))
    with boot(image, data) as c:
        c.picker(0)
        with failed_readback(c):
            ninth(c, 0)
        assert card_row(c, 4).strip() == b"NOT SAVED"
        footer(c, 0, False)
        c.tap("a", 42)
        assert c["hArcadeReady"]
        c.tap("select")
        c.tap("a")
        no_replay(c)
        c.tap("select")
        assert c["hArcadeReady"]
        ninth(c, 0)
        c.copies(0)
        footer(c, 0, True)
    # A failed score improvement must not take a previous clear away.
    with boot(image, records((9, 9, 8))) as c:
        c.picker(0)
        with failed_readback(c):
            ninth(c, 0)
        assert card_row(c, 4).strip() == b"NOT SAVED"
        c.exit()
        c.tap("up")
        ninth(c, 2)
        footer(c, 2, True)
        c.tap("start", 65)
        assert not c["hCelebrate"] and live(c, 2)[0] == 0


if __name__ == "__main__":
    image = ROM.read_bytes()
    for game in range(3):
        ordinary(image, game)
        saved = collection(image, game)
    existing(image, without_stars(saved))
    existing(image, records((9, 9, 9)))
    existing(image, room_save(18, 9, 9))
    back_out(image)
    failed(image)
    print(sha256(image).hexdigest(), "All three finishes, replays, existing saves and input release passed.")
