"""Check displayed UI colors on a disposable cartridge. Run make check-colors."""
from contextlib import nullcontext

from check_menus import (Crossing, ROM, boot, card_row, court_route, court_save,
                         cross, display_rgb, failed_readback, platform, room, room_save)
from interface import (UI_AMBER, UI_CREAM, UI_CROWN, UI_GOLD, UI_HEART, UI_ICE,
                       UI_LILAC, UI_MUTED, UI_NIGHT, UI_RED, UI_SELECTED)


def inks(c, row, *roles, left=0, right=160):
    """Check the exact palette in a strip, including the space between letters."""
    box = (left, 8*row, right, 8*row+8)
    colors = c.p.screen.image.crop(box).convert("RGB").getcolors()
    actual = {color for _, color in colors}
    assert actual == set(map(display_rgb, roles)), (c["hArcadeGame"], box, colors, roles)


def ending(image):
    # The last case of the Goals shelf on an older completed save.
    with boot(image, room_save(18, 9, 9)) as c:
        for button in ("select", "up", "left", "a"):
            c.tap(button)
        inks(c, 15, UI_NIGHT, UI_GOLD, UI_CREAM)
        c.tap("start")
        inks(c, 0, UI_NIGHT, UI_AMBER, UI_GOLD, UI_CREAM)
        inks(c, 2, UI_NIGHT, UI_ICE)
        inks(c, 12, UI_NIGHT, UI_CREAM)
        inks(c, 14, UI_NIGHT, UI_GOLD)
        inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM)
        c.tap("a")
        inks(c, 7, UI_NIGHT, UI_GOLD, left=56, right=104)
        inks(c, 13, UI_NIGHT, UI_CREAM)
        inks(c, 15, UI_NIGHT, UI_AMBER, UI_GOLD, UI_CREAM)
        inks(c, 16, UI_NIGHT, UI_GOLD, left=144)


def menus(image, game):
    with boot(image) as c:
        c.picker(game)
        inks(c, 3+4*((game+1) % 3), UI_SELECTED, UI_GOLD, left=37, right=125)
        inks(c, 14, UI_NIGHT, UI_ICE, right=104)
        inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM)
        c.map(game)
        inks(c, 12, UI_NIGHT, UI_GOLD, right=56)
        inks(c, 12, UI_NIGHT, UI_ICE, left=56)
        inks(c, 14, UI_NIGHT, UI_ICE)
        inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM)
        if game == 1:
            c.launch("start")
            inks(c, 16, UI_NIGHT, UI_MUTED, UI_CREAM, right=120)
            inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM, left=120)
            c.tap("b", 36)
        c.launch()
        if game == 1:
            c.step(60)
        c.tap("start", 10)
        inks(c, 4, UI_NIGHT, UI_ICE)
        inks(c, 6, UI_NIGHT, UI_CREAM)
        inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM)
        c.tap("down", 7)
        # Moving focus dims RESUME while the B shortcut remains available.
        y = 12 if game == 0 else 10
        inks(c, y, UI_NIGHT, UI_CREAM, left=32, right=96)
        inks(c, y, UI_NIGHT, UI_GOLD, left=120, right=128)
        if game == 2:
            c.tap("down", 7)
            c.tap("a", 7)
            inks(c, 10, UI_NIGHT, UI_RED)
            c.tap("b", 7)
        c.tap("start", 7)
        inks(c, 0, UI_NIGHT, UI_RED, UI_HEART[2], right=24)
        if game == 1:
            inks(c, 0, UI_NIGHT, UI_GOLD, left=32, right=56)
            inks(c, 0, UI_NIGHT, UI_CREAM, left=72, right=136)
            inks(c, 0, UI_NIGHT, UI_ICE, left=136)
            inks(c, 17, UI_NIGHT, left=40, right=48)
            inks(c, 17, UI_NIGHT, UI_LILAC, left=56, right=88)
        elif game == 2:
            inks(c, 17, UI_NIGHT, UI_GOLD, UI_CREAM, right=120)
            c.step(900)
            inks(c, 17, UI_NIGHT, UI_RED, UI_HEART[2], left=120)
        else:
            inks(c, 0, UI_NIGHT, UI_GOLD, left=32, right=56)
            inks(c, 0, UI_NIGHT, UI_ICE, left=56, right=72)
            inks(c, 0, UI_NIGHT, left=72, right=80)
            inks(c, 17, UI_NIGHT, UI_GOLD, UI_CREAM, right=112)
            inks(c, 17, UI_NIGHT, UI_ICE, left=112)
        c.exit()


def upgrades(image):
    with boot(image, court_save(5530)) as c:
        c.picker(1)
        c.map(1)
        c.launch("start")
        inks(c, 1, UI_NIGHT, UI_ICE, left=96, right=136)
        inks(c, 3, UI_NIGHT, UI_CREAM)
        inks(c, 5, UI_NIGHT, UI_ICE, UI_CREAM)
        inks(c, 7, UI_NIGHT, UI_MUTED)
        inks(c, 8, UI_NIGHT, UI_AMBER, UI_GOLD, left=24, right=136)
        inks(c, 8, UI_NIGHT, UI_ICE, left=144, right=152)
        inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM, right=56)
        c.tap("down", 7)
        inks(c, 10, UI_NIGHT, UI_AMBER, UI_GOLD, left=24, right=136)
        inks(c, 10, UI_NIGHT, UI_CREAM, left=144, right=152)
        inks(c, 16, UI_NIGHT, UI_MUTED, UI_CREAM, right=120)


def mongo_preview(image):
    """Compare every displayed pixel over a whole turn, including phase changes."""
    ring = ((2, 0), (3, 0), (4, 1), (3, 2), (2, 2), (1, 2), (0, 1), (1, 0))

    def turn(c, row, trio, crest):
        # Match the selected power icon, including its shadow and empty last row.
        # A stray write into the list, caption or footer fails the full-screen match.
        page = c.p.screen.image.convert("RGB")
        y = row * 8
        donut = page.crop((24, y+8, 32, y+16))
        assert donut != crest and len(donut.getcolors()) > 1
        page.paste(display_rgb(UI_NIGHT), (8, y, 48, y+24))
        page.paste(donut, (24, y+8))
        frames = {}
        for phase in range(8):
            expected = page.copy()
            for offset in ((0, 3, 5) if trio else (0,)):
                x, dy = ring[(phase+offset) % 8]
                expected.paste(crest, (8+x*8, y+dy*8))
            frames[expected.tobytes()] = phase
        # Start anywhere in the animation. Each stop lasts exactly eight frames.
        observed = []
        for tick in range(64):
            pixels = c.p.screen.image.convert("RGB").tobytes()
            assert pixels in frames, (row, trio, tick)
            observed.append(frames[pixels])
            c.step(1)
        cycle = [i // 8 for i in range(64)]
        assert any(observed == cycle[i:]+cycle[:i] for i in range(64)), observed

    for rank in (0, 1, 2):
        with boot(image, court_save(26000, (0, rank, 0), 2 if rank else 0)) as c:
            c.picker(1)
            c.map(1)
            c.launch("start")
            if not rank:
                c.tap("down")
            inks(c, 10, *UI_CROWN, left=16, right=24)
            crest = c.p.screen.image.crop((16, 80, 24, 88)).convert("RGB")
            assert crest.crop((0, 7, 8, 8)).getcolors() == [(8, display_rgb(UI_NIGHT))]
            turn(c, 13, rank > 0, crest)
            if rank:
                c.tap("b", 36)
                c.launch()
                for button in ("start", "down", "down", "a"):
                    c.tap(button, 10)
                assert card_row(c, 13)[7:].strip() == (b"AUTO BITES" if rank == 1 else b"THREE MONGOS")
                turn(c, 12, rank == 2, crest)


def clear(image, game, fail):
    with boot(image) as c:
        c.picker(game)
        c.map(game)
        c.launch()
        with failed_readback(c) if fail else nullcontext():
            if game == 0:
                room(c, platform.SINGLES[0])
                inks(c, 1, UI_NIGHT, UI_GOLD, left=32, right=128)
                inks(c, 4, UI_NIGHT, UI_ICE)
                inks(c, 6, UI_NIGHT, UI_CREAM)
                inks(c, 10, UI_NIGHT, UI_RED, UI_HEART[2])
                inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM)
                c.tap("a", 45)
                room(c, platform.SINGLES[1])
            elif game == 1:
                court_route(c, 1)
            else:
                d = Crossing(c)
                for gate in range(3):
                    cross(d, gate, board_records=True)
        c.step(50)
        inks(c, 16, UI_NIGHT, UI_GOLD, UI_CREAM)
        if fail:
            inks(c, 4, UI_NIGHT, UI_RED)
            inks(c, 14, UI_NIGHT, UI_RED)
            c.tap("b", 47)
            inks(c, 14, UI_NIGHT, UI_RED)
            c.tap("b", 35)
            inks(c, 14, UI_NIGHT, UI_RED)
        else:
            inks(c, 4, UI_NIGHT, UI_CREAM, right=80)
            inks(c, 4, UI_NIGHT, UI_ICE, left=80)
            inks(c, 8, UI_NIGHT, UI_GOLD, left=24, right=136)


if __name__ == "__main__":
    image = ROM.read_bytes()
    with boot(image) as c:
        c.tap("select")
        inks(c, 14, UI_NIGHT, UI_MUTED, left=72, right=120)
        c.tap("a")
        inks(c, 1, UI_NIGHT, UI_MUTED, left=16, right=144)
    for game in range(3):
        menus(image, game)
        clear(image, game, False)
        clear(image, game, True)
    upgrades(image)
    mongo_preview(image)
    ending(image)
    print("Shared colors passed on the launcher, HUDs, cards, ending, controls and save warnings.")
