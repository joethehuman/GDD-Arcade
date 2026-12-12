"""Isolated WRAM boundary fixtures. Kept separate from all controller-only evidence."""
from check import BUILT, MOON, SYMBOLS, Session, DEAD, OUT, READY, RESULTS
import hashlib
import json


def fixture(game, points):
    """Seed only the running number. Every award and retry uses real game code."""
    assert 0 <= points <= 9_999_990 and points % 10 == 0
    encoded = bytes.fromhex(f"{points // 10:06d}")[::-1]
    for i, v in enumerate(encoded):
        game.gb.memory[SYMBOLS["wScore"] + i] = v


def digits(game, where):
    return bytes(game.gb.memory[where:where+7]).decode("ascii")


def probe():
    with Session(BUILT) as game:
        game.play("180")
        assert game.read("Mode") == READY
        fixture(game, 99_990)
        game.play("10:b 25:r 12 1:a 21")
        assert game.points() == game.points("Best") == 100_090
        assert digits(game, 0x9807) == "0100090"
        game.gb.screen.image.save(OUT / "score-carry.png")
    with Session(BUILT) as game:
        game.play("180")
        fixture(game, 99_990)
        game.play(MOON)
        assert game.read("Mode") == RESULTS
        assert game.points() == game.points("Best") == 101_860
        for y in (11, 12):
            assert digits(game, 0x9c00 + y*32 + 11) == "0101860"
        game.gb.screen.image.save(OUT / "score-result.png")
        game.play("15:a 60 24:b 30:ra 8:a 18:ra 625:r")
        assert game.read("Mode") == DEAD and game.points() == 101_960
        assert game.points("Checkpoint") == 101_860
        game.play("3:a 30")
        assert game.read("Mode") == READY
        assert game.points() == 101_860 and game.points("Best") == 101_960
        assert digits(game, 0x9807) == "0101860"
        game.gb.screen.image.save(OUT / "score-retry.png")
    with Session(BUILT) as game:
        game.play("180")
        fixture(game, 9_999_990)
        game.play(MOON)
        assert game.read("Mode") == RESULTS
        assert game.points() == game.points("Best") == 9_999_990
        for y in (11, 12):
            assert digits(game, 0x9c00 + y*32 + 11) == "9999990"
        game.gb.screen.image.save(OUT / "score-cap.png")
    report = dict(sha256=hashlib.sha256(BUILT.read_bytes()).hexdigest(),
                  fixture="set wScore in WRAM at ready", first_award=100_090,
                  room_one=101_860, retry=101_860, retained_best=101_960,
                  saturation=9_999_990)
    (OUT / "score-bounds.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report))


if __name__ == "__main__":
    probe()
