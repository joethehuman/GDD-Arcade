"""Replay the last two Magic stages on the linked collection. In-memory saves only.

After building all four ROMs, run from the repository root with Python and PyBoy.
The two damage routes are joypad input from the whole-stage retry review.
"""

from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "arcade"))
from check import ROM, objects, platform
from check_menus import (SYM, boot, card_row, field, interval, live, loss_card, magic_start,
                         result, room, room_save)
from routes import NAMES, captions
from trophies import AWARDS


LAST_HEART = (
    "11:br 20:bl 13:ab 26:b 14:bl 15:bd 21:abr 12:br 11:bd 18:bl 13:ab 15:br 12:bl 15:abr "
    "13:br 9:ab 10:bl 11:ar 13:bd 17:bl 17:bdl 19:abl 45:b 11:al 15:b 12:d 21:ab 19:b "
    "15:abr 22:br 20:ab 38:b 9:l 13 18:a 64"
)
SHOW_LOSS = "29:br 16:ar 14:br 36:bl 14:bdl 24:abl 18:b 11:abl 12:br 112"
# wStage is the zero-based room number.
ROOMS = {14: b"HUMP TOWN", 15: b"TROPHY HALL", 16: b"THE MASQUERADE", 17: b"BEST IN SHOW"}


def read(c, name):
    return field(c, 0, "w" + name)


def boxes(c, bank):
    return tuple(bytes(v for y in (0x9820, 0x9840, 0x9860)
                       for v in c.m[bank, y+x:y+x+4]) for x in (0, 16))


def watch(c, image, index, singles):
    """Check the real map planes after each render, including the storm and encore."""
    assert read(c, "Stage") == index and read(c, "Mode") == platform.READY
    name = ROOMS[index]
    at = SYM["wRoomName"]
    assert bytes(c.m[at:at+20]) == name.center(20)
    c.tap("start", 6)
    assert card_row(c, 4).strip() == name
    c.tap("start", 6)
    assert read(c, "Mode") == platform.READY
    ids, inks = boxes(c, 0), boxes(c, 1)
    if index == 17:
        # All four lookups are in the first switchable bank.
        poses = []
        for pose in ("Rest", "Cheer"):
            offsets = [SYM["Box" + side + pose] for side in ("Left", "Right")]
            poses.append(tuple(image[k:k+12] for k in offsets))
        assert poses[0] == ids and all(a != b for a, b in zip(*poses))
    route = (platform.SINGLES if singles else platform.ROUTES)[index]
    peak = (0, 0, 0)
    previous = read(c, "Frame")
    storm, applause = Counter(), Counter()
    for ticks, keys in platform.decode(route):
        for _ in range(ticks):
            c.step(1, *keys)
            mode = read(c, "Mode")
            if mode == platform.RESULTS:
                continue
            assert mode in (platform.PLAY, platform.CELEBRATE)
            frame = read(c, "Frame")
            assert (frame-previous) % 256 == 1
            previous = frame
            count, line = objects(c)
            end = read(c, "CpuLine")
            assert count <= 40 and line <= 10 and end < 144 and not read(c, "MissedShot")
            peak = tuple(map(max, peak, (count, line, end)))
            bolt = read(c, "StormShown")
            storm[bolt] += 1
            if bolt:
                continue
            assert boxes(c, 1) == inks
            if index == 17 and mode == platform.CELEBRATE:
                # The counter ticks immediately after the VBlank writes.
                t = read(c, "Countdown")
                up = (16 < t <= 32, 10 < t <= 26)
                assert boxes(c, 0) == tuple(poses[pose][side] for side, pose in enumerate(up))
                applause[up] += 1
            else:
                assert boxes(c, 0) == ids
    assert read(c, "Mode") == platform.RESULTS and read(c, "Hp") == 3
    assert storm[1] and storm[2] and boxes(c, 0) == ids
    if index == 17:
        assert applause == {(False, False): 14, (True, False): 6, (True, True): 10, (False, True): 6}
    targets = platform.LONGEST[index]
    assert read(c, "Longest") == (1 if singles else targets)
    assert read(c, "Pounces") == (targets if singles else 1)
    assert read(c, "Sweeps") == (0 if singles else 1+index%2)
    return dict(room=name.decode(), score=live(c, 0)[0], hearts=read(c, "Hp"),
                chain=read(c, "Longest"), landings=read(c, "Pounces"),
                objects=peak[0], per_line=peak[1], logic_line=peak[2],
                warning_frames=storm[1], strike_frames=storm[2])


def stage(image, number, singles, report):
    index = (number-1)*2
    # Start from the previous per-room format. Only the clear may migrate it.
    original = room_save(index)
    with boot(image, original) as c:
        c.picker(0)
        c.map(0, number)
        assert NAMES[0][number-1] == ("TROPHY HALL" if number == 8 else "THE MASQUERADE")
        assert bytes(c.m[0, 0x8000:0x8140]) == list(captions(0))[number-1]
        c.launch()
        magic_start(c, number)
        report.append(watch(c, image, index, singles))
        assert card_row(c, 4).strip() == ROOMS[index]
        assert card_row(c, 13).strip() == ROOMS[index+1]
        assert c.ram() == original and not c["hResult"]
        c.step(45, "a")
        c.step(5)
        assert live(c, 0) == (980 if singles else 13580, 0)
        assert read(c, "Hp") == 3 and read(c, "Seconds") == 40
        report.append(watch(c, image, index+1, singles))
        scores = (1880, 1960) if singles else (20750, 27160)
        score = scores[number-8]
        result(c, 0, score, score, platform.SCORES[index-1] + score)
        if number == 9:
            assert card_row(c, 10).strip() == ROOMS[16]
            assert AWARDS[5][:2] == ("BEST IN SHOW", "CLEAR 9 MAGIC STAGES")
            # The first ribbon streams the original sixth trophy into VRAM.
            start = 14*0x4000 + SYM["ResultWords"] + 5*224
            assert c["hResult"] and bytes(c.m[1, 0x9720:0x9800]) == image[start:start+224]
        saved = c.copies(0)
        c.tap("start", 45)
        magic_start(c, number, score)
        c.exit()
        assert c.ram() == saved
        return saved


def retry(image, saved):
    with boot(image, saved) as c:
        c.picker(0)
        c.map(0, 9)
        c.launch()
        magic_start(c, 9, 27160)
        interval(c, LAST_HEART, 6710, wait=0)
        assert read(c, "Hp") == 2
        room(c, SHOW_LOSS)
        loss_card(c, 0)
        assert card_row(c, 14).strip() == ROOMS[17] and live(c, 0) == (7010, 27160)
        c.step(45, "a")
        c.step(5)
        magic_start(c, 9, 27160)
        assert c.copies(0) == saved


def check(image):
    report = {"sha256": sha256(image).hexdigest(), "sweeps": [], "singles": []}
    for number in (8, 9):
        stage(image, number, True, report["singles"])
        saved = stage(image, number, False, report["sweeps"])
    retry(image, saved)
    return report


if __name__ == "__main__":
    summary = check(ROM.read_bytes())
    (ROM.parent / "magic-finale.json").write_text(json.dumps(summary, indent=2) + "\n")
    print("Magic finale passed", summary["sha256"])
