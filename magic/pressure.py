"""Try four repeating inputs, the bowl approach and opposite finale routes.

No score, actor or controller memory is edited. Pause the emulator in READY,
take a checkpoint there and try each pattern until its first clear, defeat
or twelve seconds. Load that same checkpoint to continue the canonical run.
This diagnostic supplements the two uninterrupted runs in check.py.
"""
import hashlib
import io
import json

from check import (
    BUILT, CELEBRATE, DEAD, NEXT, OUT, PLAY, READY, RESULTS, ROUTES, SCORES,
    Session, decode,
)

PATTERNS = {
    "standing": "720:b",
    "full sweeps": ("77:rab 8:rb 77:lab 8:lb " * 5),
    "two jumps per sweep": ("21:rab 15:rb 21:rab 15:rb 21:lab 15:lb 21:lab 15:lb " * 5),
    "short hops": (("4:rab 22:rb " * 3 + "4:lab 22:lb " * 3) * 5),
}

# Room 15. Stepping the actual controls, the first attempt jumped directly
# under the scavenger. Backing off a few steps made the same ascent safe.
BOWL_HIGH = "54:b 33:rb 6:b 12:b 10:ab 20:b"
BOWL_SIDE = (
    "54:b 33:rb 6:b 9:l 14:ab 18:b 3:rb 9:b 6:d 10:a 5:ra 18:rb 17:r 7:a 2:l "
    "19 4:a 3:rab 13:a 5:l 11:lb 8:l 4:l 2:a 16 23:l 5:d 8:b 4:la 3:l 71"
)

# Room 18. Separate route search with 15-frame holds. Clear the floor pair,
# then climb left or lure the Jikininki onto the right shelf. Require a
# distinct landing on every enemy, even when a quick turn connects the score.
FINALE = {
    "left": ("15:rab 30:rd 15:lb 15:ldb 15:l 15 15:ra 15:la 30:rb 30:rd "
             "15:lab 15:r 15:la 30:r 15:lb 150", [0, 1, 2, 4, 6, 5, 3]),
    "right": ("15:rb 15:ra 15:ld 15:rd 15:rab 15:l 15:ra 15:db 30:ra 30:lb "
              "15:la 15:db 15:lb 15:ldb 15:ld 15:rab 15 15:d 150", [0, 1, 5, 3, 6, 4, 2]),
}


def restore(g, checkpoint):
    checkpoint.seek(0)
    g.gb.load_state(checkpoint)
    g.held.clear()


def alternatives(g, checkpoint):
    evidence = OUT / "evidence"
    evidence.mkdir(exist_ok=True)
    samples = {}
    if g.read("Stage") == 14:
        g.play(BOWL_HIGH)
        assert g.read("Mode") == PLAY and g.read("Hp") == 2
        g.gb.screen.image.save(evidence / "15-hurt.png")
        restore(g, checkpoint)
        g.play(BOWL_SIDE)
        assert g.read("Mode") == RESULTS and g.read("Hp") == 3
        assert g.read("Longest") == 7 and g.read("Pounces") == 5 and g.points() == 87120
        g.gb.screen.image.save(evidence / "15-side.png")
        samples["bowl"] = dict(points=g.points(), pounces=g.read("Pounces"))
        restore(g, checkpoint)
    if g.read("Stage") == 17:
        for name, (route, expected) in FINALE.items():
            order = []

            def watch(game):
                states = [game.read("Actors", 16*i) for i in range(7)]
                assert states.count(2) <= 1 and 3 not in states
                for i, state in enumerate(states):
                    if state == 4 and i not in order:
                        order.append(i)
                        if i == 5:
                            assert (game.read("Actors", 16*i+14) == 3) == (name == "right")

            g.play(route, watch)
            assert order == expected
            assert g.read("Mode") == RESULTS and g.read("Hp") == 3
            assert g.read("Longest") == g.read("Pounces") == 7 and g.points() == 119950
            g.gb.screen.image.save(evidence / f"18-{name}.png")
            samples[name] = dict(points=g.points(), pounces=g.read("Pounces"), order=order)
            restore(g, checkpoint)
    return samples


def replay(g, pattern):
    elapsed = 0
    highest = peak = objects = 0
    mode = READY
    last = None
    for length, buttons in decode(pattern):
        target = set(buttons)
        for button in sorted(g.held-target):
            g.gb.button_release(button)
        for button in sorted(target-g.held):
            g.gb.button_press(button)
        g.held = target
        for _ in range(length):
            g.gb.tick(1, False, False)
            elapsed += 1
            read = g.read
            mode = read("Mode")
            assert not read("MissedShot"), (read("Stage")+1, elapsed, pattern[:24])
            # A fresh jump may retry as soon as the death prompt is
            # presented. The zero-heart picture remains for that frame
            # even if WRAM is already part-way through ResetStage.
            lost = mode == DEAD or bytes(g.gb.memory[0x9803:0x9806]) == bytes((2, 2, 2))
            if mode == PLAY:
                frame = read("Frame")
                if last is not None:
                    assert (frame-last) % 256 == 1, (read("Stage")+1, elapsed)
                last = frame
                highest = max(highest, read("CpuLine"))
                ys = sorted(y for y in g.gb.memory[0xfe00:0xfea0][0::4] if 9 <= y <= 159)
                objects = max(objects, len(ys))
                start = 0
                for i, y in enumerate(ys):
                    while y-ys[start] >= 8:
                        start += 1
                    peak = max(peak, i-start+1)
                assert peak <= 10 and objects <= 40 and highest < 144
            if elapsed == 720 or lost or mode in (CELEBRATE, RESULTS):
                return dict(frames=elapsed, clear=mode in (CELEBRATE, RESULTS),
                            hearts=0 if lost else read("Hp"), line=highest,
                            sprites=objects, scanline=peak)


def run():
    results = {name: [] for name in PATTERNS}
    samples = {}
    with Session(BUILT) as g:
        g.play("205 15:a 2450")
        assert g.read("Mode") == PLAY and not g.read("Seconds") and g.read("Hp") == 3
    with Session(BUILT) as g:
        for room, route in enumerate(ROUTES):
            g.play(NEXT if room else "205")
            assert g.read("Mode") == READY and g.read("Stage") == room and not g.held
            checkpoint = io.BytesIO()
            g.gb.save_state(checkpoint)
            samples.update(alternatives(g, checkpoint))
            for name, pattern in PATTERNS.items():
                result = replay(g, pattern)
                results[name].append(result)
                restore(g, checkpoint)
            g.play(route)
            assert g.read("Mode") == RESULTS and g.points() == SCORES[room]
    all_runs = [row for trials in results.values() for row in trials]
    summary = dict(
        sha256=hashlib.sha256(BUILT.read_bytes()).hexdigest(),
        clears={name: [i+1 for i, trial in enumerate(rows) if trial["clear"]]
                for name, rows in results.items()},
        frames=sum(r["frames"] for r in all_runs),
        peak_line=max(r["line"] for r in all_runs),
        peak_oam=max(r["sprites"] for r in all_runs),
        peak_scanline=max(r["scanline"] for r in all_runs),
        alternatives=samples,
    )
    print(json.dumps(summary))
    (OUT / "pressure.json").write_text(json.dumps(dict(summary, trials=results), indent=2)+"\n")


if __name__ == "__main__":
    run()
