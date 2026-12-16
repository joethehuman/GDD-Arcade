"""Isolated CGB console and recovery checks for the collection profile.

Use only ROM bytes and disposable in-memory SRAM. No save files, state loads,
instruction patches or writes to the player's WRAM.
"""

from binascii import crc_hqx
from contextlib import contextmanager
from io import BytesIO
import re

from pyboy import PyBoy

from check import GAMES, LINK, ROM, VARS, platform


OUT = ROM.parent / "selector"
SYM = dict(LINK)
PAGES = [SYM[k] for k in ("sMagic", "sArena", "sRiver")]
LENGTHS = (18, 9, 9)
DIGIT, BLANK = [int(re.search(rf"^DEF {name} EQU (\d+)$",
                            (ROM.parent / "menu.inc").read_text(), re.MULTILINE)[1])
                for name in ("MenuDigits", "MenuBlank")]
TOTAL, OLD, SKILL, BESTS, EXTRA = 1, 4, 7, 10, 37


def bcd(points):
    assert 0 <= points <= 9_999_990 and points % 10 == 0
    return bytes.fromhex(f"{points // 10:06}")[::-1]


def points(data):
    return int(bytes(data)[::-1].hex()) * 10


class Cart:
    def __init__(self, image, ram=None):
        self.p = PyBoy(BytesIO(image), ram_file=BytesIO(ram) if ram else None,
                       window="null", sound_emulated=True, log_level="ERROR")
        self.p.set_emulation_speed(0)
        self.m = self.p.memory
        self.keys = set()
        self.step(310)

    def __getitem__(self, name):
        return self.m[SYM[name]]

    def step(self, n, *keys):
        keys = set(keys)
        for key in self.keys - keys:
            self.p.button_release(key)
        for key in keys - self.keys:
            self.p.button_press(key)
        self.keys = keys
        if n:
            assert self.p.tick(n, True, True)

    def tap(self, key, wait=24):
        self.step(3, key)
        self.step(wait)

    def shot(self, name):
        frame = self.p.screen.image
        assert frame.size == (160, 144) and len(frame.getcolors()) > 1
        OUT.mkdir(parents=True, exist_ok=True)
        frame.save(OUT / (name + ".png"))

    def profile(self, game):
        start = PAGES[game]
        return bytes(self.m[start:start+80])

    def records(self, game):
        d = self.profile(game)
        result = [points(d[k:k+3]) for k in range(BESTS, BESTS+3*LENGTHS[game], 3)]
        assert not any(result[d[0]:])
        assert points(d[TOTAL:OLD]) == min(sum(result), 9_999_990)
        return result

    def ram(self):
        # Switch the MBC5 RAM window on only between frames at rest.
        self.m[0] = 10
        data = bytes(self.m[0xa000:0xc000])
        self.m[0] = 0
        return data

    def copies(self, game):
        data = self.ram()
        start = (game+1)*256
        check = encode(self.profile(game))
        for offset in (start, start+128):
            assert data[offset:offset+83] == check
        assert not self.m[PAGES[game]+81]
        return data

    def picker(self, game):
        self.tap("a")
        assert self["hArcadeReady"]
        if game:
            self.tap("down" if game == 1 else "up")
        assert self["hArcadeChoice"] == game+1

    def map(self, game, cursor=None):
        self.tap("a")
        limit = min(self.m[PAGES[game]]+1, LENGTHS[game])
        assert self["sLimit"] == limit and self["sCursor"] == (cursor or limit)

    def launch(self, key="a"):
        self.tap(key, 75)
        assert self["hArcadeGame"] == self["hArcadeChoice"]

    def exit(self):
        self.step(25, "select", "a", "down")
        assert not self["hArcadeGame"] and not self["hArcadeReady"]
        assert not self.m[0xff4d] & 128 and not any(self.m[0xfe00:0xfea0])
        self.step(22)
        assert self["hArcadeReady"]

    def picker_score(self, col=5):
        """Read the current total beside its label, or an archived pair."""
        base = 0x9c00 if self.m[0xff40] & 8 else 0x9800
        addr = base + 32*14 + col
        tiles = self.m[0, addr:addr+7]
        s = "".join(" " if t == BLANK else str(t-DIGIT) for t in tiles)
        assert s == (f"{int(s):<7d}" if col == 5 else f"{int(s):7d}")
        return int(s)


@contextmanager
def boot(image, data=None):
    c = Cart(image, data)
    try:
        yield c
    finally:
        c.p.stop(save=False)


def encode(data):
    assert len(data) == 80
    return bytes(data) + crc_hqx(data, 0xffff).to_bytes(2, "big") + b"\xa5"


def legacy(level, high, seq, extras=bytes(11)):
    data = bytes([level]) + bcd(high) + extras + bytes([seq])
    assert len(data) == 16
    b, c = 19, 73
    for x in data:
        b = (b+x) % 256
        c = (c+b) % 256
    return data + bytes([b, c, 0xd1]) + bytes(13)


STARS = slice(1024, 1024+18*3)


def without_stars(data):
    # Simulate a cartridge from before the optional star metadata.
    copy = bytearray(data)
    copy[STARS] = bytes(18*3)
    return bytes(copy)


def migrate(image):
    old = bytearray(8192)
    # Both v1 checksums pass, and the second generation wraps to zero.
    old[0:64] = legacy(3, 5120, 255) + legacy(4, 17800, 0)
    pending = bytes([1])+bcd(12720)+bytes([80, 0, 3, 0, 1, 0, 2])
    old[64:96] = legacy(3, 12720, 7, pending)
    partial = bcd(1440)+bytes([4, 1, 2, 0, 0, 0, 0, 0])
    old[160:192] = legacy(2, 1440, 3, partial)
    with boot(image, old) as c:
        assert [c.m[p] for p in PAGES] == [3, 2, 1]
        assert c["sAwards"] == 2 and not c["hFresh"]
        for i in range(3):
            assert not any(c.records(i))
        c.picker(0)
        assert c.picker_score(13) == 17800 and c.picker_score(3) == 0
        c.shot("legacy-picker")
        c.map(0)
        c.tap("left")
        c.shot("legacy-room")
        assert c.ram() == old
        c.launch()
        for n, keys in platform.decode(platform.ROUTES[2]):
            c.step(n, *keys)
        assert c.records(0)[:3] == [0, 0, 13570]
        updated = c.copies(0)
        assert updated[:256] == old[:256] and without_stars(updated)[512:] == old[512:]
    with boot(image, updated) as c:
        assert c.records(0)[2] == 13570 and points(c.profile(0)[OLD:SKILL]) == 17800
        c.picker(1)
        c.map(1)
        c.launch()
        v = VARS[GAMES[1]]
        assert c.m[v["mode"]] == 2 and c.m[v["mongo"]] == 1
        c.tap("a", 4)
        assert c.m[v["wave"]] == 2 and c.m[v["rapid"]] == c.m[v["mongo"]] == 1
        assert not any(c.m[v["score"]:v["score"]+5])
        c.exit()
        c.tap("down")
        c.map(2)
        c.launch()
        v = VARS[GAMES[2]]
        assert [c.m[v["w"+s]] for s in ("Bits", "Count", "Falls", "Score")] == [4, 1, 2, 0]
    old[0:64] = legacy(255, 120470, 10) + legacy(18, 106890, 9)
    old[64:96] = legacy(255, 76580, 1)
    old[128:160] = legacy(255, 10300, 4)
    with boot(image, old) as c:
        assert c["sTotal"] == 36 and c["sAwards"] == 9
        assert all(not any(c.records(i)) for i in range(3))
        assert c.ram() == old
    old[0] ^= 1
    old[128:160] = legacy(1, 350, 4, bcd(350)+bytes([2, 1, 0])+bytes(5))
    with boot(image, old) as c:
        assert c["sMagic"] == 17 and c["sRiver"] == 0
        assert c.profile(2)[EXTRA:EXTRA+4] == bytes([0x35, 2, 0, 0])


def recover(image, before, after):
    # Mix real consecutive saves as if power failed during the first or
    # second copy. No data may be accepted without a final marker and CRC.
    start = 256
    older, newer = before[start:start+83], after[start:start+83]
    assert older != newer and (older[79]+1) % 256 == newer[79]
    for first in (True, False):
        for length in (0, 1, 10, 48, 79, 80, 81, 82):
            data = bytearray(before if first else after)
            offset = start+128 if first else start
            data[offset:offset+83] = newer[:length] + older[length:82] + bytes(1)
            with boot(image, data) as c:
                assert c.profile(0) == (older if first else newer)[:80]
                assert c.ram() == data
    for side in (0, 128):
        data = bytearray(after)
        data[start+side+BESTS] ^= 0x10
        with boot(image, data) as c:
            assert c.profile(0) == newer[:80]
        for value in (254, 255):
            data = bytearray(before)
            for target, record, serial in ((side, newer, (value+1) % 256), (128-side, older, value)):
                i = start+target
                data[i:i+83] = encode(record[:79]+bytes([serial]))
            with boot(image, data) as c:
                assert c.profile(0)[:79] == newer[:79]

    # Invalid versions, game ids and progress must fail closed even with
    # a matching checksum. Leave the other two games completely alone.
    for offset, value in ((77, 0xd3), (78, 2), (0, 19)):
        data = bytearray(after)
        bad = bytearray(newer[:80])
        bad[offset] = value
        for a in (256, 384):
            data[a:a+83] = encode(bad)
        with boot(image, data) as c:
            assert not any(c.records(0)) and c["sMagic"] == 0
            assert c.ram() == data


def boundaries(image, full):
    # Synthetic carry and cap checks. Recompute a deliberately stale total.
    for score in (99990, 9999990):
        d = bytearray(full)
        channel = d[256:336]
        channel[0] = 2
        channel[1:4] = bcd(60)
        channel[BESTS:BESTS+54] = bcd(score)+bcd(30)+bytes(48)
        d[256:339] = d[384:467] = encode(channel)
        with boot(image, d) as c:
            c.picker(0)
            c.records(0)
            assert c.picker_score() == min(score+30, 9999990)
            assert c["sArena"] == c["sRiver"] == 9
            c.shot(f"digits-{score}")
    d = bytearray(full)
    channel = d[512:592]
    channel[EXTRA+1] = 0xaa  # six ranks where only one is legal
    d[512:595] = d[640:723] = encode(channel)
    with boot(image, d) as c:
        c.picker(1)
        c.map(1)
        c.tap("up")
        c.tap("up")
        c.tap("left")
        assert c["sCursor"] == 2
        c.launch()
        v = VARS[GAMES[1]]["rapid"]
        assert sum(c.m[v:v+3]) == 1
        c.copies(1)
