"""Exercise the room-four decision using the exact direct-boot ROM.

Every named scenario starts at power-on using only buttons. The timing survey
branches from an emulator checkpoint created with the very same image.
"""
from io import BytesIO
from hashlib import sha256
import json
from check import BUILT, OUT, FEED, ROUTES, SINGLES, NEXT, Session, READY, PLAY, DEAD, RESULTS

TRIAL = OUT / "feed"
INTRO = f" {NEXT} ".join(ROUTES[:3]) + " " + NEXT
SINGLE = SINGLES[3]
EARLY = "40:rb 19:b 1:a 18 40:r 9:d 20 10:lb 6:a 140"
APPROACH = "34:rb 17:r 16"
SHORT = APPROACH + " 1:a 24"
TALL = APPROACH + " 14:a 17"
SHELF = TALL + " 6:d 18:b 6:a 140"


def clock_and_objects(g, stats):
    seq = g.read("Frame")
    if g.read("Mode") == PLAY:
        if "last" in stats:
            assert (seq-stats["last"]) % 256 == 1
        stats["last"] = seq
        stats["line"] = max(stats["line"], g.read("CpuLine"))
        assert stats["line"] < 144
    rows = sorted(y for y in g.gb.memory[0xfe00:0xfea0:4] if 8 < y < 160)
    peak = 0
    i = 0
    for j, y in enumerate(rows):
        while y-rows[i] >= 8:
            i += 1
        peak = max(peak, j-i+1)
    assert peak <= 10 and len(rows) <= 40
    stats["peak"] = max(stats["peak"], peak)


def scenario(name, script, mode, hp, score, pounces, longest):
    stats = dict(line=0, peak=0)
    with Session(BUILT) as g:
        g.play(INTRO)
        assert g.read("Mode") == READY and g.read("Stage") == 3
        g.play(script, lambda game: clock_and_objects(game, stats))
        assert g.read("Mode") == mode and g.read("Hp") == hp, name
        assert g.read("Pounces") == pounces and g.read("Longest") == longest, name
        assert g.points() == score, (name, g.points())
        if mode == RESULTS:
            award = bytes(g.gb.memory[0x9c00+8*32+2:0x9c00+8*32+18])
            assert award == (b"ONE POUNCE  +500" if pounces == 1 else b" " * 16)
        if name == "retry":
            assert g.read("Stage") == 2 and not g.read("Ticks")
        if name == "tall":
            assert g.read("Y") == 96 and g.read("Ground")
        if name == "hold":
            # The controls stay put even while the Knight is charging.
            assert g.read("Actors", 49) == 152 and g.read("Actors", 55) < 64
            assert bytes(g.gb.memory[0x9a20:0x9a34]) == b"a JUMP b TRAP 4 LEFT"
        g.gb.screen.image.save(TRIAL / (name + ".png"))
        (TRIAL / (name + ".json")).write_text(json.dumps(g.inputs) + "\n")
    stats.pop("last", None)
    return dict(score=score, hp=hp, longest=longest, pounces=pounces, **stats)


def window():
    # Neutralize the pad at the final step toward the knight. Vary only the
    # wait before firing. The jump, return path and drop remain fixed.
    with Session(BUILT) as g:
        g.play(INTRO + " 43:b 48:r 2")
        assert not g.held and g.read("Actors", 55) == 80
        snapshot = BytesIO()
        g.gb.save_state(snapshot)
        wins = []
        for n in range(2, 62):
            snapshot.seek(0)
            g.gb.load_state(snapshot)
            g.held.clear()
            if n > 2:
                g.play(str(n-2))
            g.play("4:b 15:a 21:l 5:d 140")
            if g.read("Mode") == RESULTS and g.read("Pounces") == 1 and g.read("Hp") == 3:
                wins.append(n)
        # Anchor the leading and trailing misses too. A cast at the
        # first glint should still leave a gap, and a late cast costs HP.
        assert wins == list(range(29, 44)), wins
        return wins


def main():
    TRIAL.mkdir(exist_ok=True)
    runs = dict(
        isolated=scenario("single", SINGLE, RESULTS, 3, 20680, 4, 1),
        early=scenario("early", EARLY, RESULTS, 3, 21820, 2, 4),
        lure=scenario("lure", FEED, RESULTS, 3, 22320, 1, 4),
        short=scenario("short", SHORT, PLAY, 2, 19940, 0, 0),
        tall=scenario("tall", TALL, PLAY, 3, 19940, 0, 0),
        counter=scenario("counter", SHELF, RESULTS, 3, 22320, 1, 4),
        hold=scenario("hold", "350:b", PLAY, 3, 19940, 0, 0),
        death=scenario("death", "43:b 54:r 515", DEAD, 0, 19940, 0, 0),
        retry=scenario("retry", "43:b 54:r 515 45:a 20", READY, 3, 6370, 0, 0))
    assert runs["lure"]["score"] > runs["early"]["score"]
    data = dict(sha256=sha256(BUILT.read_bytes()).hexdigest(), runs=runs,
                successful_waits_of_60=window())
    (TRIAL / "report.json").write_text(json.dumps(data, indent=2) + "\n")
    print(json.dumps(data))


if __name__ == "__main__":
    main()
