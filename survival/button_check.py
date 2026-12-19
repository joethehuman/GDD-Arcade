"""Controller-only checks on the direct game. No score or ability priming."""

from check import Game, ROM, PLAY


def green(g):
    g.play(0, 223)
    g.step(82)
    assert g("mode") == PLAY and g("xp") == g("dashWait") == g("novaWait") == 0
    assert bytes(g.mem[0x9a20:0x9a2b]) == b"\x60DASH\x00\x61NOVA"


def charge():
    for key, field, duration in (("a", "dashWait", 64), ("b", "novaWait", 240)):
        for early in range(8):
            with Game(ROM) as g:
                green(g)
                g.step(1, key)
                assert g(field) == duration
                other = "dashWait" if key == "b" else "novaWait"
                assert not g(other)
                g.step(duration - early - 1)
                # No gems here. A tap up to five frames early should
                # survive in the buffer until charge reaches zero.
                assert g(field) == early+1 and not g.decimal("stars")
                g.step(1, key)
                if early:
                    g.step(early)
                assert g(field) == (duration if early < 6 else 0), (key, early)
        with Game(ROM) as g:
            green(g)
            g.step(duration + 4, key)
            assert g("mode") == PLAY and not g(field)
            assert bytes(g.mem[0x9a20:0x9a2b]) == b"\x60DASH\x00\x61NOVA"
    with Game(ROM) as g:
        green(g)
        g.step(2, "a b")
        assert (g("dashWait"), g("novaWait")) == (63, 239)
        assert (g("blastX"), g("blastY"), g("blastPower")) == (80, 72, 5)
        assert (g("px"), g("py")) == (80, 80)
        assert g.mem[0x9a20] == 109 and g.mem[0x9a26] == 110


def walls():
    for side, away, field, boundary, turn in (("left", "right", "px", 8, "up"),
                                              ("right", "left", "px", 152, "down"),
                                              ("up", "down", "py", 16, "right"),
                                              ("down", "up", "py", 128, "left")):
        for delay in (2, 5, 6):
            with Game(ROM) as g:
                green(g)
                g.step(60, side)
                assert g(field) == boundary
                g.step(2, "a")
                assert not g("dashWait") and not g("invincible")
                assert g(field) == boundary and g.mem[0x9a20] == 35
                if delay > 2:
                    g.step(delay-2)
                g.step(1, away)
                assert (g("dashWait") == 64) == (delay < 6)
                assert (g("invincible") == 16) == (delay < 6)
                assert (abs(g(field)-boundary) == 4) == (delay < 6)
        with Game(ROM) as g:
            green(g)
            g.step(60, side)
            other = "px" if field == "py" else "py"
            start = g(other)
            g.step(8, ("a", side, turn))
            assert g(field) == boundary and abs(g(other)-start) == 24
            assert g("dashWait") == 57 and g("invincible") == 9
    for x in ("left", "right"):
        for y in ("up", "down"):
            with Game(ROM) as g:
                green(g)
                g.step(75, (x, y))
                assert g("px") in (8, 152) and g("py") in (16, 128)
                g.step(9, ("a", x, y))
                assert not (g("dashWait") or g("dashBuffer") or g("invincible"))
                assert bytes(g.mem[0x9a20:0x9a25]) == b"\x60DASH"


def pickup():
    # The current mixed route casts Nova on frame 530, then dashes
    # through the sixth crystal on frame 579 of the Green Room.
    with Game(ROM) as g:
        g.play(0, 549)
        assert g("xp") == 5 and g("novaWait") == 209 and g("blastStamp") == 1
        g.play(549, 579)
        assert g.decimal("stars") == 6 and not g("xp") and not g("novaWait")
        assert g("surge") == 155
        assert bytes(g.mem[0x9a26:0x9a2b]) == b"\x61NOVA"
        assert g.mem[0x9a2e:0x9a34] == [102]*6
        g.step(2, "b")
        assert g("blastStamp") == 2 and g("novaWait") == 239
    # A tap four frames before pickup must fire once on the refill.
    with Game(ROM) as g:
        g.play(0, 574)
        assert g("xp") == 5 and g("novaWait") == 184
        g.step(1, "a b right")
        g.step(3, "a right")
        assert g("novaBuffer") == 3 and g("blastStamp") == 1
        g.step(1, "a right")
        assert g.decimal("stars") == 6 and g("surge") == 155
        assert g("blastStamp") == 2 and not g("novaBuffer") and g("novaWait") == 240


if __name__ == "__main__":
    charge()
    walls()
    pickup()
    print("A and B, six-tick buffers, all walls and corners, glancing dashes and live sixth-gem refills passed.")
