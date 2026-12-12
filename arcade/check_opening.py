"""Validate the native opening plates, their skip boundary and the menu handoff."""
from contextlib import closing
from hashlib import sha256
import json
from check import ROM, OUT, Pad, labels


def plate(pad, name):
    loc = dict(labels(ROM.with_suffix(".sym")))
    data = ROM.read_bytes()

    def source(label, count):
        offset = loc[name + label] + 6 * 16384
        return data[offset:offset+count]

    n = loc[name+"End"] - loc[name+"Tiles"]
    assert pad.m[0xff40] == 0x91
    assert bytes(pad.m[0, 0x8000:0x8000+n]) == source("Tiles", n)
    assert bytes(pad.m[0, 0x9800:0x9a40]) == source("Map", 576)
    assert bytes(pad.m[1, 0x9800:0x9a40]) == source("Attrs", 576)
    assert pad.menu("Choice") == 1 and not pad.menu("Ready")
    pad.g.screen.image.save(OUT / f"{name}-actual.png")
    return dict(tiles=n // 16, frame=pad.g.frame_count, rgba_sha256=sha256(pad.pixels()).hexdigest())


def badges(p):
    """Check every selected animation against the packed Aseprite frames."""
    addresses = dict(labels(ROM.with_suffix(".sym")))
    data = ROM.read_bytes()
    first = addresses["MenuTiles"]+6*16384+96*16
    start = addresses["BadgeMotion"]+6*16384
    normal = data[first:first+192]
    samples = 0
    for choice in (2, 3, 1):
        p.step(3, "down")
        assert p.menu("Choice") == choice
        for tick in range(38):
            p.step(1)
            phase = (p.m[addresses["hBadgeClock"]] % 128) // 8
            expected = bytearray(normal)
            if 0 < phase < 4:
                dest = (choice-1)*64
                source = start + 3*dest + (phase-1)*64
                expected[dest:dest+64] = data[source:source+64]
            assert bytes(p.m[0x8600:0x86c0]) == expected, (choice, tick, phase)
            assert not any(p.m[0xfe00:0xfea0])
            samples += 1
    return samples


def check():
    with closing(Pad(ROM)) as p:
        p.step(125)
        gift = plate(p, "Dedication")
        p.step(99)
        title = plate(p, "Title")
        assert (p.m[0xff26] & 3) and p.g.sound.ndarray[:800].any()
        assert gift["rgba_sha256"] != title["rgba_sha256"]
        p.step(180)
        assert p.menu("Ready") and not p.menu("Game")
        assert not (p.m[0xff26] & 15) and not p.g.sound.ndarray[:800].any()
        menu = p.pixels()
        p.g.screen.image.save(OUT / "opening-menu.png")
        badge_samples = badges(p)
    count = 0
    for start in (105, 233):
        for confirm in ("a", "start"):
            with closing(Pad(ROM)) as p:
                p.step(start)
                p.step(40, confirm, "down")
                assert p.pixels() == menu and not p.menu("Ready") and not p.menu("Game")
                p.step(12, "down")
                assert p.pixels() == menu and not p.menu("Ready")
                p.step(3)
                assert p.menu("Ready") and p.menu("Choice") == 1
                p.step(4, confirm)
                p.step(24)
                assert p.menu("Game") == 1
                p.step(5, "select")
                p.step(22)
                assert p.pixels() == menu and p.menu("Ready") and not p.menu("Game")
                count += 1
    result = dict(sha256=sha256(ROM.read_bytes()).hexdigest(), dedication=gift,
                  title=title, skipped_and_returned=count, badge_samples=badge_samples,
                  audio="chime then silent menu")
    (OUT / "opening.json").write_text(json.dumps(result, indent=2)+"\n")
    print(result)


if __name__ == "__main__":
    check()
