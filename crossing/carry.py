"""Isolated score boundary fixture, separate from every joypad-only clear.

The campaign's maximum is much lower than 99,990. Seed only the two counters,
then use real movement, collision, gate and restart logic on the exact ROM.
No output from this test is used to demonstrate normal completion.
"""
from playtest import BUILD, Driver, ROM, PLAY, cross, retry


def test(tens):
    d = Driver(ROM, detailed=True)
    d.tick(150)
    for label in ("wScore", "wBest"):
        addr = d.names[label]
        d.p.memory[addr:addr + 3] = list(bytes.fromhex(f"{tens:06d}")[::-1])
    d.tick(4)
    # Driver also compares every HUD transfer, including provisional points.
    d.tick(3, "up")
    d.tick(220)
    retry(d, 1)
    assert d.word("Score") == d.word("Best") == tens
    if tens == 9999:
        cross(d, 1)
        assert d.word("Best") == d.word("Score") == tens + d["Last"]
        assert d.word("Best") >= 10000
        d.tick(3, "up")
        d.tick(220)
        retry(d, 1)
        assert d["Bits"] == 2 and d["Mode"] == PLAY
        d.p.screen.image.save(BUILD / "crossing-carry.png")
    print(f"Score fixture {tens * 10:,} → {d.word('Score') * 10:,}, best {d.word('Best') * 10:,}")
    inputs = d.record
    d.stop()
    return inputs


def saturation(tape):
    d = Driver(ROM, detailed=True)
    d.tick(150)
    for label in ("wScore", "wBest"):
        addr = d.names[label]
        d.p.memory[addr:addr + 3] = [0x99] * 3
    for i, (frames, buttons) in enumerate(tape):
        d.tick(frames - (150 if i == 0 else 0), *buttons)
    assert d.word("Score") == d.word("Best") == 999999 and d["Bits"] == 2
    print("Saturated at 9,999,990 through rescue, loss and retry")
    d.stop()


if __name__ == "__main__":
    saturation(test(9999))
