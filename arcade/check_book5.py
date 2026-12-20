"""Compare the late arenas, paired rooms and boards after cold and mixed launches.

Run after building the collection and three standalone games. Use only the
disposable profile from check_ending. No state loads or game memory patches.
"""
from hashlib import sha256

from check_ending import records
from check_menus import (Crossing, ROM, boot, card_patterns, card_row, field, live,
                         magic_start, platform, powers, room, wave_start)


MAGIC, COURT, PUDDLE = range(3)
PAUSES = ((b"HUMP TOWN", b"THE MASQUERADE"),
          (b"CHAMPIONSHIP", b"HUNTING GROUNDS"),
          (b"THE AKULA", b"RIVER PALACE"))


def choose(c, game, stage, cursor=9):
    c.map(game, cursor)
    if stage != cursor:
        c.tap("left" if stage < cursor else "right")
    assert c["sCursor"] == stage


def sample(c, image, game, stage):
    """Compare actual LCD output, including the cards and the return to play."""
    frames = []

    def capture():
        im = c.p.screen.image
        assert im.size == (160, 144) and len(im.getcolors()) > 1
        frames.append(sha256(im.tobytes()).digest())

    assert bool(c.m[0xff4d] & 128) == (game == COURT)
    assert live(c, game) == (0, c.records(game)[stage-1])
    if game == COURT:
        wave_start(c)
        assert powers(c) == (2, 0, 0)
    elif game == MAGIC:
        magic_start(c, stage, c.records(game)[stage-1])
    else:
        d = Crossing(c)
        assert (d["Stage"], d["Hearts"], d["Count"], d["Row"]) == (stage, 3, 0, 7)
    card_patterns(c, game, image)
    for _ in range(45):
        c.step(1)
        capture()
    c.tap("start", 8)
    assert card_row(c, 4).strip() == PAUSES[game][stage-8]
    capture()
    c.step(1, "b")
    for _ in range(20):
        c.step(1)
        capture()
    if game == MAGIC:
        room(c, platform.ROUTES[2*(stage-1)])
        assert card_row(c, 1)[4:16].strip() == b"ROOM 1 CLEAR"
        capture()
        c.tap("a", 42)
        assert field(c, MAGIC, "wStage") == 2*stage-1
        capture()
        c.tap("start", 8)
        assert card_row(c, 4).strip() == (b"TROPHY HALL" if stage == 8 else b"BEST IN SHOW")
        capture()
        c.tap("b", 8)
        capture()
    c.exit()
    assert c["hArcadeChoice"] == game+1
    capture()
    return frames


def cold(image, save, game, stage, layout):
    # The divider chooses a layout on Puddle entry. Wait on the map until
    # a fresh cartridge has the same one. Do not compare unlike traffic.
    for delay in range(32):
        with boot(image, save) as c:
            c.picker(game)
            choose(c, game, stage)
            c.step(delay)
            c.launch()
            if game == PUDDLE and Crossing(c)["Variant"] != layout:
                continue
            frames = sample(c, image, game, stage)
            assert c.ram() == save
            return frames
    raise AssertionError((stage, layout))


def check(image):
    save = records((9, 9, 9))
    # Exercise every directed game switch, both changes of CPU speed, and
    # return directly from the hunter's replacement sheet to the cup.
    visits = [(COURT, 9), (COURT, 8), (MAGIC, 9), (PUDDLE, 8),
              (COURT, 9), (PUDDLE, 9), (MAGIC, 8), (COURT, 8)]
    stops = [9, 9, 9]
    count = 0
    with boot(image, save) as c:
        c.picker(COURT)
        for game, stage in visits:
            previous = c["hArcadeChoice"] - 1
            if previous != game:
                c.tap("down" if (previous+1) % 3 == game else "up")
            assert c["hArcadeChoice"] == game+1
            choose(c, game, stage, stops[game])
            stops[game] = stage
            c.launch()
            layout = Crossing(c)["Variant"] if game == PUDDLE else None
            actual = sample(c, image, game, stage)
            expected = cold(image, save, game, stage, layout)
            assert len(actual) == len(expected)
            for i, (a, b) in enumerate(zip(actual, expected)):
                assert a == b, (game, stage, layout, i)
            assert c.ram() == save
            count += len(actual)
    print(sha256(image).hexdigest(), len(visits), "launches,", count,
          "cold/mixed frames matched, including pauses, both Magic rooms and Select.")


if __name__ == "__main__":
    check(ROM.read_bytes())
