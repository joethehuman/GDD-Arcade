"""Magic Platformer. Positions are pixels in the visible 160 by 144 field.

Ledges use [left, right), and stand on the row's first pixel. Enemies use
(center, feet), inclusive patrol limits, initial direction, kind and clock.
"""

WISP, RAM, BAT = range(3)
LEFT, RIGHT = 1, 0

STAGES = [
    {
        "name": "Moon court",
        "start": 21,
        "ledges": [(64, 32, 128), (96, 0, 48), (96, 96, 160), (128, 0, 160)],
        "foes": [
            (70, 128, 8, 80, LEFT, WISP, 0),
            (112, 128, 92, 152, LEFT, WISP, 32),
            (130, 96, 102, 150, LEFT, WISP, 6),
            (72, 64, 43, 117, RIGHT, WISP, 16),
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
        "start": 24,
        "ledges": [(40, 0, 64), (40, 104, 160), (72, 32, 128), (96, 0, 56),
                    (96, 104, 160), (128, 0, 160)],
        "foes": [
            (105, 128, 8, 152, LEFT, RAM, 102),
            (126, 96, 110, 152, RIGHT, WISP, 22),
            (50, 72, 38, 73, RIGHT, WISP, 6),
            (105, 72, 85, 122, LEFT, RAM, 54),
            (27, 40, 7, 57, RIGHT, WISP, 16),
        ],
        "colors": [
            ("291b2b", "382238", "4a2941", "633249"),
            ("362339", "8f4946", "dc814b", "ffe39c"),
            ("361d2e", "643448", "c4553d", "f98751"),
            ("291b2b", "502b3d", "874044", "b65640"),
        ],
    },
    {
        "name": "High keep",
        "start": 20,
        "ledges": [(40, 0, 40), (40, 112, 160), (64, 40, 80), (72, 80, 120),
                    (96, 0, 56), (104, 88, 152), (128, 0, 160)],
        "foes": [
            (67, 128, 8, 78, LEFT, WISP, 5),
            (135, 128, 90, 151, LEFT, RAM, 82),
            (27, 96, 7, 48, RIGHT, BAT, 0),
            (111, 104, 95, 144, LEFT, RAM, 59),
            (58, 64, 46, 74, LEFT, WISP, 40),
            (105, 72, 86, 114, RIGHT, BAT, 35),
            (124, 40, 118, 153, RIGHT, RAM, 28),
        ],
        "colors": [
            ("102840", "14324a", "18405a", "245273"),
            ("10394a", "246682", "49b9b1", "a6f4d2"),
            ("142a4a", "245174", "38788e", "57bea2"),
            ("102840", "1f4a6b", "2e6883", "488490"),
        ],
    },
]


def compile_stage(stage):
    """Emit one source of truth for ledges, collision and actor setup."""
    assert len(stage["foes"]) <= 7
    assert all(0 <= left < right <= 160 and not (y | left | right) % 8
               for y, left, right in stage["ledges"])
    records = bytearray()
    rows = [0] * 144
    for x, y, lo, hi, facing, kind, phase in stage["foes"]:
        assert lo <= x <= hi and 4 <= lo and hi < 157
        assert any(y == tier and left + 3 <= lo <= hi < right - 3
                   for tier, left, right in stage["ledges"])
        # A burst's number rises 29 pixels above the feet. Include all
        # bat hop phases and count both halves, even for a lone 8px foe.
        for row in range(y - 29 - (16 if kind == BAT else 0), y):
            assert 0 <= row < 144
            rows[row] += 2
        records += bytes((1, x, y, lo, hi, facing, kind, phase, y, 0, 0, 0, 0, 0, 0, 0))
    assert max(rows) + 2 + 2 <= 10  # Donut, then a cast or landing dust
    records += bytes((7 - len(stage["foes"])) * 16)
    for y, left, right in sorted(stage["ledges"]):
        records += bytes((y, max(left - 3, 0), right + 3))
    return records + b"\0"
