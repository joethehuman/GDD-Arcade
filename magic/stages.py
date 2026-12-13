"""Magic Platformer. Positions are pixels in the visible 160 by 144 field.

Ledges use [left, right), and stand on the row's first pixel. Enemies use
(center, feet), inclusive patrol limits, initial direction, kind and clock.
"""

GOBLIN, RAM, BAT, SENTRY, JIKININKI = range(5)
LEFT, RIGHT = 1, 0
HOP = (0,)*32 + (
    0, 2, 4, 6, 8, 10, 11, 12, 13, 14, 15, 15, 16, 16, 16, 16,
    16, 16, 16, 16, 15, 15, 14, 13, 12, 11, 10, 8, 6, 4, 2, 0,
)

STAGES = [
    {
        "name": "Moon Court",
        "set": "Moon-Court",
        "start": 21,
        "ledges": [(64, 32, 128), (96, 0, 48), (96, 96, 160), (128, 0, 160)],
        "foes": [
            (70, 128, 8, 76, LEFT, GOBLIN, 0),
            (112, 128, 92, 152, LEFT, GOBLIN, 32),
            (130, 96, 102, 150, LEFT, GOBLIN, 6),
            (72, 64, 43, 117, RIGHT, GOBLIN, 16),
        ],
        "colors": [
            ("211f3a", "2a2945", "343454", "43436d"),
            ("282144", "675990", "b39ee2", "f5ddff"),
            ("26213c", "564474", "926493", "eda0b0"),
            ("211f3a", "393461", "585185", "8479ad"),
        ],
    },
    {
        "name": "Furnace",
        "set": "Furnace",
        "start": 24,
        "ledges": [(40, 0, 64), (40, 104, 160), (72, 32, 128), (96, 0, 56),
                    (96, 104, 160), (128, 0, 160)],
        "foes": [
            (105, 128, 8, 152, LEFT, RAM, 102),
            (116, 96, 110, 152, RIGHT, GOBLIN, 22),
            (50, 72, 38, 73, RIGHT, GOBLIN, 6),
            (113, 72, 89, 122, LEFT, RAM, 29),
            (27, 40, 7, 57, RIGHT, GOBLIN, 16),
        ],
        "colors": [
            ("291b2b", "382238", "4a2941", "633249"),
            ("362339", "8f4946", "dc814b", "ffe39c"),
            ("361d2e", "643448", "c4553d", "f98751"),
            ("291b2b", "502b3d", "874044", "b65640"),
        ],
    },
    {
        "name": "High Keep",
        "set": "High-Keep",
        "start": 20,
        "ledges": [(40, 0, 40), (40, 112, 160), (64, 40, 80), (72, 80, 120),
                    (96, 0, 56), (104, 88, 152), (128, 0, 160)],
        "foes": [
            (67, 128, 8, 74, LEFT, GOBLIN, 5),
            (135, 128, 90, 151, LEFT, RAM, 82),
            (27, 96, 7, 48, RIGHT, BAT, 0),
            (96, 104, 92, 148, RIGHT, RAM, 0),
            (58, 64, 46, 74, LEFT, GOBLIN, 40),
            (105, 72, 90, 114, RIGHT, BAT, 35),
            (124, 40, 118, 153, RIGHT, RAM, 33),
        ],
        "colors": [
            ("102840", "14324a", "18405a", "245273"),
            ("10394a", "246682", "49b9b1", "a6f4d2"),
            ("142a4a", "245174", "38788e", "57bea2"),
            ("102840", "1f4a6b", "2e6883", "488490"),
        ],
    },
    {
        "name": "Feed Run",
        "set": "Feed-Run",
        "start": 16,
        "ledges": [(96, 16, 144), (128, 0, 160)],
        "foes": [
            (42, 128, 30, 43, LEFT, GOBLIN, 0),
            (67, 128, 59, 69, RIGHT, GOBLIN, 16),
            (90, 128, 85, 93, LEFT, GOBLIN, 32),
            (145, 128, 109, 145, LEFT, SENTRY, 0),
        ],
        "colors": [
            ("102338", "143346", "1a4957", "286071"),
            ("32273a", "955437", "df904f", "ffda8a"),
            ("233238", "5a593e", "9e9056", "f3cd76"),
            ("102338", "22444d", "4c6860", "918765"),
        ],
    },
    {
        "name": "Open Cages",
        "set": "Open-Cages",
        "start": 80,
        "ledges": [(48, 16, 56), (48, 104, 144), (72, 56, 104),
                    (96, 0, 56), (96, 104, 160), (128, 0, 160)],
        "foes": [
            (36, 128, 9, 62, RIGHT, GOBLIN, 0),
            (130, 128, 94, 152, LEFT, RAM, 36),
            (40, 96, 8, 46, RIGHT, BAT, 12),
            (120, 96, 114, 152, LEFT, BAT, 44),
            (75, 72, 62, 98, RIGHT, GOBLIN, 8),
        ],
        "colors": [
            ("16203a", "20304a", "294357", "36606b"),
            ("3a2538", "99504b", "f5855f", "ffe3a5"),
            ("272338", "79454e", "aa6456", "faad75"),
            ("16203a", "413044", "744850", "986251"),
        ],
    },
    {
        "name": "Hatchery",
        "set": "Hatchery",
        "start": 18,
        "ledges": [(48, 96, 152), (72, 24, 104), (96, 0, 48),
                    (104, 80, 160), (128, 0, 160)],
        "foes": [
            (56, 128, 8, 70, LEFT, GOBLIN, 0),
            (125, 128, 86, 152, LEFT, RAM, 38),
            (113, 104, 86, 152, RIGHT, GOBLIN, 16),
            (21, 96, 7, 42, RIGHT, BAT, 13),
            (75, 72, 58, 98, LEFT, RAM, 66),
            (132, 48, 103, 146, LEFT, GOBLIN, 8),
        ],
        "colors": [
            ("142334", "1a3241", "224a4e", "356365"),
            ("373434", "926239", "dfa74c", "fff7ae"),
            ("213433", "60613e", "9e9454", "f7d470"),
            ("142334", "3e4240", "6a6258", "a4936d"),
        ],
    },
    {
        "name": "Bell Tower",
        "set": "Bell-Tower",
        "start": 16,
        "ledges": [(64, 72, 144), (96, 40, 120), (128, 0, 160)],
        "foes": [
            (52, 128, 8, 52, LEFT, GOBLIN, 0),
            (128, 128, 108, 152, RIGHT, GOBLIN, 8),
            (78, 96, 68, 92, LEFT, JIKININKI, 0, 128),
            (99, 64, 78, 138, RIGHT, GOBLIN, 16),
        ],
        "colors": [
            ("1a2240", "233358", "374679", "535889"),
            ("2c2443", "714766", "cf7680", "ffddb0"),
            ("2c2443", "534265", "985969", "e6ac77"),
            ("1a2240", "423352", "785263", "b47e59"),
        ],
    },
    {
        "name": "Sky Market",
        "set": "Sky-Market",
        "start": 80,
        "ledges": [(48, 0, 48), (48, 112, 160), (72, 48, 112),
                    (96, 0, 64), (96, 96, 160), (128, 0, 160)],
        "foes": [
            (25, 128, 8, 27, RIGHT, GOBLIN, 0),
            (132, 128, 132, 152, LEFT, GOBLIN, 8),
            (57, 96, 48, 57, LEFT, JIKININKI, 0, 128),
            (107, 96, 103, 116, LEFT, JIKININKI, 0, 128),
            (76, 72, 54, 106, RIGHT, BAT, 23),
        ],
        "colors": [
            ("272044", "3d2a56", "59356a", "79507b"),
            ("3a233c", "8b3a5c", "df7390", "ffddc2"),
            ("482841", "724566", "c1656f", "ffaf82"),
            ("272044", "4f2c54", "8a4569", "be795c"),
        ],
    },
    {
        "name": "Rooftops",
        "set": "Rooftops",
        "start": 16,
        "ledges": [(40, 64, 96), (72, 48, 112), (96, 0, 64),
                    (96, 96, 160), (128, 0, 160)],
        "foes": [
            (98, 128, 8, 152, LEFT, RAM, 22),
            (39, 96, 8, 39, RIGHT, GOBLIN, 6),
            (134, 96, 124, 152, LEFT, RAM, 55),
            (58, 72, 55, 60, RIGHT, JIKININKI, 0, 96),
            (104, 72, 100, 108, LEFT, JIKININKI, 0, 96),
            (76, 40, 69, 91, RIGHT, GOBLIN, 18),
        ],
        "colors": [
            ("251932", "422346", "673858", "94516a"),
            ("341e39", "844258", "d7686c", "ffd19c"),
            ("341e39", "5c314d", "ab5060", "f59165"),
            ("251932", "59354c", "8b4f57", "b97955"),
        ],
    },
    {
        "name": "Platform 83",
        "set": "Platform-83",
        "start": 16,
        "ledges": [(56, 0, 40), (56, 120, 160), (80, 16, 144),
                    (104, 0, 32), (104, 128, 160), (128, 0, 160)],
        "foes": [
            (122, 128, 8, 152, LEFT, RAM, 30),
            (37, 80, 23, 40, RIGHT, GOBLIN, 0),
            (65, 80, 56, 68, LEFT, GOBLIN, 12),
            (95, 80, 84, 98, RIGHT, GOBLIN, 24),
            (127, 80, 114, 137, LEFT, GOBLIN, 36),
        ],
        "colors": [
            ("142139", "1d314b", "244a60", "396884"),
            ("1a2c45", "326380", "62bac6", "cbfcff"),
            ("22283d", "364f69", "597e93", "deb568"),
            ("142139", "234459", "417281", "74aaa6"),
        ],
    },
    {
        "name": "Transfer",
        "set": "Transfer",
        "start": 78,
        "ledges": [(40, 56, 104), (64, 24, 64), (72, 96, 136),
                    (96, 8, 64), (96, 96, 152), (128, 0, 160)],
        "foes": [
            (28, 128, 8, 70, RIGHT, RAM, 15),
            (133, 128, 90, 152, LEFT, RAM, 67),
            (36, 96, 15, 57, RIGHT, BAT, 18),
            (125, 72, 101, 131, LEFT, BAT, 50),
            (80, 40, 62, 98, LEFT, GOBLIN, 7),
        ],
        "colors": [
            ("101d32", "192840", "263e57", "405c74"),
            ("252b43", "464f7a", "819aca", "bee6ff"),
            ("2e2545", "42446b", "6a73a4", "e29a66"),
            ("101d32", "463343", "87544a", "ca8454"),
        ],
    },
    {
        "name": "Iron Tangle",
        "set": "Iron-Tangle",
        "start": 16,
        "ledges": [(40, 16, 80), (72, 32, 128), (96, 88, 160),
                    (104, 0, 72), (128, 0, 160)],
        "foes": [
            (53, 128, 9, 72, LEFT, GOBLIN, 0),
            (132, 128, 88, 152, LEFT, RAM, 39),
            (30, 104, 8, 64, RIGHT, BAT, 4),
            (126, 96, 126, 152, LEFT, BAT, 36),
            (93, 72, 89, 110, LEFT, RAM, 76),
            (43, 72, 38, 50, RIGHT, GOBLIN, 16),
            (66, 40, 66, 73, LEFT, JIKININKI, 0, 72),
        ],
        "colors": [
            ("20192d", "33243d", "533751", "785462"),
            ("311e37", "803851", "e37350", "ffd699"),
            ("2f2136", "553755", "915051", "e8924b"),
            ("20192d", "553249", "905549", "c67e4c"),
        ],
    },
    {
        "name": "Sand Castle",
        "set": "Sand-Castle",
        "start": 16,
        "ledges": [(56, 64, 96), (80, 40, 120), (104, 16, 144), (128, 0, 160)],
        "foes": [
            (61, 128, 8, 72, LEFT, GOBLIN, 0),
            (122, 128, 88, 152, LEFT, GOBLIN, 18),
            (35, 104, 22, 62, RIGHT, BAT, 12),
            (133, 104, 98, 138, LEFT, BAT, 44),
            (83, 56, 69, 91, LEFT, GOBLIN, 5),
        ],
        "colors": [
            ("2e1e37", "4a2a43", "6d3a4c", "895050"),
            ("3d263d", "9b514b", "eba35d", "fff1ac"),
            ("3d263d", "814346", "cc7850", "f6bd6d"),
            ("2e1e37", "56354b", "945450", "bf855b"),
        ],
    },
    {
        "name": "Watchtower",
        "set": "Watchtower",
        "start": 80,
        "ledges": [(48, 8, 56), (48, 104, 152), (80, 8, 72), (80, 120, 160),
                    (104, 48, 120), (128, 0, 160)],
        "foes": [
            (32, 128, 8, 72, RIGHT, RAM, 37),
            (130, 128, 88, 152, LEFT, RAM, 3),
            (57, 80, 48, 68, LEFT, BAT, 14),
            (135, 80, 130, 153, RIGHT, BAT, 46),
            (31, 48, 15, 32, RIGHT, JIKININKI, 0, 80),
            (112, 48, 107, 114, LEFT, JIKININKI, 0, 104),
        ],
        "colors": [
            ("281732", "40223d", "602e42", "823e48"),
            ("3a2133", "944045", "f38a52", "ffe08c"),
            ("3a2133", "683646", "aa4c41", "f09d51"),
            ("281732", "5a3242", "87453a", "cb7744"),
        ],
    },
    {
        "name": "Hump Town",
        "set": "Hump-Town",
        "start": 16,
        "ledges": [(48, 56, 104), (72, 16, 64), (72, 96, 144), (96, 0, 40),
                    (96, 120, 160), (104, 48, 112), (128, 0, 160)],
        "foes": [
            (49, 128, 8, 52, RIGHT, RAM, 2),
            (85, 128, 68, 98, LEFT, RAM, 45),
            (132, 128, 114, 152, LEFT, RAM, 88),
            (81, 104, 54, 106, RIGHT, GOBLIN, 18),
            (41, 72, 22, 44, LEFT, BAT, 8),
            (117, 72, 116, 138, RIGHT, BAT, 40),
            (76, 48, 60, 100, RIGHT, GOBLIN, 12),
        ],
        "colors": [
            ("1c2041", "31264b", "52345c", "704966"),
            ("3a2344", "845076", "d68a78", "ffdaa0"),
            ("2e2640", "594267", "9c6574", "e6a578"),
            ("1c2041", "493054", "7f505e", "bc7b65"),
        ],
    },
    {
        "name": "Trophy Hall",
        "set": "Trophy-Hall",
        "start": 16,
        "ledges": [(40, 88, 152), (56, 0, 96), (80, 64, 160),
                    (104, 0, 88), (128, 0, 160)],
        "foes": [
            (72, 128, 70, 86, LEFT, GOBLIN, 6),
            (116, 128, 102, 152, LEFT, BAT, 23),
            (50, 104, 20, 54, RIGHT, JIKININKI, 0, 128),
            (132, 80, 104, 152, LEFT, BAT, 55),
            (76, 56, 68, 88, LEFT, JIKININKI, 0, 80),
            (115, 40, 94, 146, LEFT, GOBLIN, 9),
        ],
        "colors": [
            ("25162f", "401d3b", "5b2850", "773b60"),
            ("33213b", "7d415c", "d69258", "fff3af"),
            ("33213b", "632b50", "ab4162", "eba363"),
            ("25162f", "52354c", "805151", "af7e5b"),
        ],
    },
    {
        "name": "Backstage",
        "set": "Backstage",
        "start": 80,
        "ledges": [(48, 40, 120), (72, 16, 64), (72, 96, 144),
                    (104, 0, 64), (104, 96, 160), (128, 0, 160)],
        "foes": [
            (34, 128, 8, 70, RIGHT, GOBLIN, 0),
            (131, 128, 90, 152, LEFT, RAM, 27),
            (43, 104, 43, 59, RIGHT, RAM, 70),
            (129, 104, 129, 154, LEFT, GOBLIN, 15),
            (27, 72, 20, 27, RIGHT, JIKININKI, 0, 104),
            (113, 72, 100, 113, LEFT, JIKININKI, 0, 104),
            (93, 48, 47, 113, RIGHT, BAT, 37),
        ],
        "colors": [
            ("171735", "281f49", "3e2c61", "5f3f7f"),
            ("2c2240", "6b467e", "c77f9e", "ffe5ae"),
            ("2c2240", "513967", "965b94", "e8a4a0"),
            ("171735", "422346", "6c3156", "9c4969"),
        ],
    },
    {
        "name": "Best in Show",
        "set": "Best-in-Show",
        "start": 21,
        "ledges": [(48, 48, 112), (72, 16, 64), (72, 96, 144),
                    (96, 104, 160), (104, 0, 56), (128, 0, 160)],
        "foes": [
            (66, 128, 8, 78, LEFT, GOBLIN, 5),
            (118, 128, 94, 152, LEFT, RAM, 68),
            (36, 104, 8, 50, RIGHT, BAT, 7),
            (132, 96, 132, 152, RIGHT, BAT, 39),
            (48, 72, 22, 58, RIGHT, RAM, 32),
            (108, 72, 107, 116, LEFT, JIKININKI, 0, 96),
            (80, 48, 54, 106, RIGHT, GOBLIN, 19),
        ],
        "colors": [
            ("211d3f", "362651", "55336a", "764a88"),
            ("3b233d", "995047", "eeaa48", "fff7ad"),
            ("392242", "6c3e6e", "c05b8d", "f6b668"),
            ("211d3f", "543654", "8c5a56", "c48e57"),
        ],
    },
]


def compile_stage(stage):
    """Emit one source of truth for ledges, collision and actor setup."""
    assert len(stage["foes"]) <= 7
    assert all(0 <= left < right <= 160 and not (y | left | right) % 8
               for y, left, right in stage["ledges"])
    def patrol(y, lo, hi):
        return any(y == tier and left+3 <= lo <= hi < right-3
                   for tier, left, right in stage["ledges"])

    records = bytearray()
    rows = [0] * 144
    actors = []
    for x, y, lo, hi, facing, kind, phase, *target in stage["foes"]:
        assert lo <= x <= hi and 4 <= lo and hi < 157, (stage["name"], x)
        assert patrol(y, lo, hi), (stage["name"], x, y, lo, hi)
        landing = y
        if kind == JIKININKI:
            landing, = target
            assert y < landing and patrol(landing, lo, hi)
        else:
            assert not target
        peak = y - ((8 if y < 56 else 16) if kind == BAT else 0)
        assert peak >= 40, (stage["name"], "seal under ceiling", peak)
        # Include the full 16 px width of a spell seal at both ends
        # of every patrol. Even two cornered enemies remain distinct.
        for top, foot, _x, _y, left, right, *_ in actors:
            assert max(peak-foot, top-landing, lo-right, left-hi) >= 16, (
                stage["name"], (x, y), (_x, _y))
        # Include a 16×16 seal at every possible hop and drop position.
        # Leave the last two objects per scanline for Donut.
        for row in range(peak-16, landing):
            rows[row] += 2
        actors.append((peak, landing, x, y, lo, hi, facing, kind, phase))
    assert max(rows) + 2 <= 10, stage["name"]
    for peak, landing, x, y, lo, hi, facing, kind, phase in actors:
        # Let the number rise 13 px if it won't create a four-wide row.
        # A moving label can never close the last slot under a live bolt.
        rise = 0
        for row in range(peak-17, max(7, peak-30), -1):
            if rows[row] >= 6:
                break
            rows[row] += 2
            rise += 1
        feet = y - ((HOP[phase % 64] >> (y < 56)) if kind == BAT else 0)
        records += bytes((1, x, feet, lo, hi, facing, kind, phase, y, 0, 0, 0, 0,
                          landing, 0, rise))
    # Mark just the actors that can share a four-wide scanline. Their
    # full seals together with Donut would use every OAM slot there.
    envelopes = [range(peak-16, landing) for peak, landing, *_ in actors]
    bands = {tuple(i for i, env in enumerate(envelopes) if y in env)
             for y, width in enumerate(rows) if width == 8}
    assert len(bands) <= 1, (stage["name"], "two crowded groups")
    for group in bands:
        assert len(group) == 4
        # Never defer a cast if a fifth actor could actually be hit.
        for shot in range(24, 129):
            if all(envelopes[i].start < shot <= envelopes[i].stop+7 for i in group):
                assert not any(peak-7 <= shot <= landing+7
                               for i, (peak, landing, *_) in enumerate(actors)
                               if i not in group), (stage["name"], shot)
        for i in group:
            records[16*i+15] |= 128
    records += bytes((7 - len(stage["foes"])) * 16)
    for y, left, right in sorted(stage["ledges"]):
        records += bytes((y, max(left - 3, 0), right + 3))
    return records + b"\0"
