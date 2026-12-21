"""Isolated CGB console and recovery checks for the collection save.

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
LENGTHS = (9, 9, 9)
DIGIT, BLANK = [int(re.search(rf"^DEF {name} EQU (\d+)$",
                            (ROM.parent / "menu.inc").read_text(), re.MULTILINE)[1])
                for name in ("MenuDigits", "MenuBlank")]
TOTAL, SKILL, BESTS, EXTRA = 1, 7, 10, 37
FLAGS, ROOM_STAGE, CREDIT = EXTRA, EXTRA+1, EXTRA+2
LEGACY_VERSION, MAGIC_VERSION = 0xd2, 0xd3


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
        credit = points(d[CREDIT:CREDIT+3]) if game == 0 and d[ROOM_STAGE] else 0
        assert points(d[TOTAL:TOTAL+3]) == min(sum(result)+credit, 9_999_990)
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
        assert self["hArcadeChoice"] == 3  # Puddle, Magic, Court
        if game != 2:
            self.tap("down" if game == 0 else "up")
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

    def picker_score(self):
        """Read the total beside the active game."""
        base = 0x9c00 if self.m[0xff40] & 8 else 0x9800
        addr = base + 32*14 + 5
        tiles = self.m[0, addr:addr+7]
        s = "".join(" " if t == BLANK else str(t-DIGIT) for t in tiles)
        assert s == f"{int(s):<7d}"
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
    # Leave all earned trophies in place, with an empty unread queue.
    copy = bytearray(data)
    copy[STARS] = bytes(18*3)
    return bytes(copy)


def fresh_start(image):
    """No earlier score format can grant stages, scores or trophies."""
    old = bytearray(8192)
    for n in range(3):
        start = n*64
        old[start:start+64] = legacy(255, 11500, 255) + legacy(3, 17800, 0)
    for empty in (bytes(8192), b"\xff"*8192, old):
        with boot(image, empty) as c:
            assert not any(c[k] for k in ("sTotal", "sAwards", "hUnread", "hFresh"))
            c.picker(0)
            for game in range(3):
                assert c.picker_score() == 0 and not any(c.records(game))
                c.map(game, 1)
                assert c["sLimit"] == 1
                c.tap("b")
                c.tap("down")
            assert c.ram() == empty
    # Confirm that the first current-format record stands on its own.
    with boot(image, old) as c:
        c.picker(0)
        c.map(0)
        c.launch()
        for n, keys in platform.decode(platform.SINGLES[0]+" "+platform.NEXT+" "+platform.SINGLES[1]):
            c.step(n, *keys)
        updated = c.copies(0)
        assert updated[:256] == old[:256] and without_stars(updated)[512:] == old[512:]
    with boot(image, updated) as c:
        assert c.records(0)[:2] == [1560, 0]
        c.picker(0)
        assert c.picker_score() == 1560
        c.map(0, 2)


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
    for offset, value in ((77, 0xd4), (78, 2), (0, 10), (0, 19), (ROOM_STAGE, 1), (ROOM_STAGE, 10)):
        data = bytearray(after)
        bad = bytearray(newer[:80])
        bad[offset] = value
        for a in (256, 384):
            data[a:a+83] = encode(bad)
        with boot(image, data) as c:
            assert not any(c.records(0)) and c["sMagic"] == 0
            assert c.ram() == data


def room_save(rooms, court=0, puddle=0):
    """Previous collection format, including per-room bests in decimal tens."""
    ram = bytearray(8192)
    for game, count in enumerate((rooms, court, puddle), 1):
        d = bytearray(80)
        d[0] = count
        d[77:80] = bytes((LEGACY_VERSION, game, 255))
        if game == 1 and rooms:
            d[SKILL:SKILL+3] = bytes((4, 2, 1))
            previous = 0
            for i, total in enumerate(platform.SCORES[:rooms]):
                start = BESTS + 3*i
                d[start:start+3] = bcd(total-previous)
                previous = total
            d[1:4] = bcd(previous)
        start = 256*game
        ram[start:start+83] = ram[start+128:start+211] = encode(d)
    return ram


def convert_rooms(image):
    # Exercise every valid old stopping point, including the last unmatched
    # room. No write on boot, map, launch, pause or return to the picker.
    totals = (0, *platform.SCORES)
    for n in range(19):
        data = room_save(n)
        with boot(image, data) as c:
            profile = c.profile(0)
            assert profile[77] == MAGIC_VERSION and profile[0] == n//2
            assert profile[SKILL:SKILL+3] == data[256+SKILL:256+SKILL+3]
            assert c.records(0)[:n//2] == [totals[i]-totals[i-2] for i in range(2, n+1, 2)]
            assert profile[ROOM_STAGE] == (n//2+1 if n%2 else 0)
            credit = totals[n]-totals[n-1] if n%2 else 0
            assert points(profile[CREDIT:CREDIT+3]) == credit
            c.picker(0)
            assert c.picker_score() == totals[n]
            c.map(0)
            c.launch()
            assert c["MagicRoomIndex"] == min(16, n - n%2)
            score = VARS[GAMES[0]]["wScore"]
            assert points(c.m[score:score+3]) == 0 and c["wHp"] == 3
            c.tap("start", 5)
            c.exit()
            assert c.ram() == data

    # Old thresholds can grant awards the shorter progress bars would miss.
    for old, trophy in (((3, 0, 0), 0), ((1, 1, 1), 3), ((17, 1, 0), 4)):
        data = room_save(*old)
        with boot(image, data) as c:
            assert c.profile(0)[FLAGS] & (1 << trophy)
            assert c.m[SYM["sMedals"]+trophy] and not c["hUnread"]
            assert c.ram() == data

    # An invalid old length or a paired format on another game cannot
    # claim a checksum-valid slot. The other channels still load.
    for channel, index, invalid in ((1, 0, 19), (2, 77, MAGIC_VERSION), (3, 77, MAGIC_VERSION)):
        ram = room_save(2, 1, 1)
        start = 256*channel
        d = ram[start:start+80]
        d[index] = invalid
        ram[start:start+83] = ram[start+128:start+211] = encode(d)
        with boot(image, ram) as c:
            assert c["sTotal"] == 2 and c.profile(channel-1)[0] == 0 and c.ram() == ram

    # Saturate the sum of a pair in the same way as an ordinary stage.
    ram = room_save(2)
    d = ram[256:336]
    d[BESTS:BESTS+6] = bcd(9_999_990)+bcd(10)
    ram[256:339] = ram[384:467] = encode(d)
    with boot(image, ram) as c:
        assert c.records(0)[0] == 9_999_990 and c.ram() == ram


def boundaries(image, full):
    # Synthetic carry and cap checks. Recompute a deliberately stale total.
    for score in (99990, 9999990):
        d = bytearray(full)
        channel = d[256:336]
        channel[0] = 2
        channel[1:4] = bcd(60)
        channel[BESTS:EXTRA] = bcd(score)+bcd(30)+bytes(21)
        d[256:339] = d[384:467] = encode(channel)
        with boot(image, d) as c:
            c.picker(0)
            c.records(0)
            assert c.picker_score() == min(score+30, 9999990)
            assert c["sArena"] == c["sRiver"] == 9
            c.shot(f"digits-{score}")
    d = bytearray(full)
    channel = d[512:592]
    # A valid checksum with an impossible level must leave all 15
    # points available, with no active power and no write on launch.
    channel[EXTRA+9:EXTRA+11] = bytes((0x03, 1))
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
        assert sum(c.m[v:v+3]) == 0
        assert c["sCourtLeft"] == 15 and not c["sEquipped"]
        assert c.ram() == d
        c.copies(1)
