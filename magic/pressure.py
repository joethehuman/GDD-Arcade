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
    Session, SYMBOLS, decode,
)

PATTERNS = {
    "standing": "720:b",
    "full sweeps": ("77:rab 8:rb 77:lab 8:lb " * 5),
    "two jumps per sweep": ("21:rab 15:rb 21:rab 15:rb 21:lab 15:lb 21:lab 15:lb " * 5),
    "short hops": (("4:rab 22:rb " * 3 + "4:lab 22:lb " * 3) * 5),
}

# Room 15. Let the middle goblin catch Donut as she comes back down.
# Then bring that same foe into the middle of a seven-step streak.
BOWL_HIGH = "54:b 33:rb 18 17:a 25"
BOWL_SIDE = (
    "12:ab 15:rb 12 12:rab 15:ra 12:rd 12:lb 14:lbd 12:rb 12:ra 11:rd 12:ab 12:rbd 9:la "
     "12:lab 12:bd 16:lab 12:l 12:lb 4:lbd 130"
)

# Room 18. Climb left or trigger the Jikininki on the right. Require
# a distinct pounce on every enemy even when the streak carries over.
FINALE = {
    "left": (
        "12:rab 14:rb 12:d 12:ab 15:rd 12:lbd 12:lab 11:ab 12:la 23:rab 12:ra 12:rbd "
         "11:rab 12:rb 12:b 13:lab 7:lbd 130",
        [0, 1, 2, 4, 6, 3, 5],
    ),
    "right": (
        "12:r 14:ra 12:rd 12:rab 8:b 12:ra 12:d 12:la 12:lbd 12:r 14:lab 24:lbd 10:la "
         "12:rab 12:lab 10:b 12:rab 7:ld 130",
        [1, 3, 5, 0, 2, 4, 6],
    ),
}


def restore(g, checkpoint):
    checkpoint.seek(0)
    g.gb.load_state(checkpoint)
    g.held.clear()


def shelf(g, room, checkpoint):
    """Compare a recently caught goblin under both sizes of one-way shelf."""
    offset, extra, high, plane = {4: (9, 6, 12, 96), 13: (24, 12, 9, 104)}[room]
    for length in range(1, 27):
        g.play(f"16:b {offset}:r {extra}")
        assert g.read("Actors") == 2 and abs(g.read("Actors", 1) - g.read("X")) <= 4
        g.play(f"{length}:a {75-length}")
        assert g.read("Ground") and g.read("Hp") == 3
        assert g.read("Y") == (128 if length < high else plane), (room, length)
        assert g.read("Pounces") == (length < high)
        restore(g, checkpoint)
    # Drop while still over the moving target.
    g.play(f"16:b {offset}:r {extra} 12:a 22")
    assert g.read("Ground") and g.read("Y") == plane
    g.play("1:d 40")
    assert g.read("Pounces") == 1 and g.read("Hp") == 3
    restore(g, checkpoint)


def check_links(g):
    """Independently group captured actors from their post-update positions."""
    if g.read("Mode") != PLAY:
        return
    # During a chain, freeze the orbs and protect Donut from lightning.
    # That protection must end as soon as the last fuse has resolved.
    if g.read("Fuses"):
        assert any(g.read("Actors", i) in (3, 4) for i in range(0, 7*16, 16))
    ice = {}
    for i in range(0, 7*16, 16):
        if g.read("Actors", i) == 2:
            x, y = g.read("Actors", i+1), g.read("Actors", i+2)
            assert g.read("Actors", i+3) <= x <= g.read("Actors", i+4)
            assert g.read("Actors", i+11) <= y <= g.read("Actors", i+13)
            ice[i] = x, y
    groups = []
    for i, (x, y) in ice.items():
        joins = {i}
        for j, (u, v) in ice.items():
            dx, dy = abs(x-u), abs(y-v)
            if dx <= 52 and dy <= 34 and dx+dy <= 64:
                joins.add(j)
        touched = [a for a in groups if a & joins]
        groups = [a for a in groups if not a & joins] + [joins.union(*touched)]
    main = max(groups, key=lambda a: (len(a), -min(a)), default=set())
    marked = {i for i in ice if g.read("Actors", i+12) == g.read("StarGroup")}
    assert marked == (main if len(main) >= 2 else set())
    assert len(marked) == g.read("Linked")


def crowded(g, checkpoint):
    # A later cast used to lose its core under the rising burst
    # numbers. This is a field trace of approach, retreat and return.
    g.play("47:br 11:ab 12:bl 17:br 10:abl 18:b 6:br 17:b 15:ab 8:abl 10:b 12:bl "
           "11:abl 10:ab 24:b 11:abl 9:abr 29:b 17:br 29:abr 11:bl 8:bd 8:abr 11:ab "
           "12:b 12:br 7:bdl 8:abl 13:abr 29:br 8:abr 9:bl 9:b 12:abr 17:bl 7:br "
           "18:abr 11:ab 21:bl 19:abl 30:bl 25:br 12:abl 10:ab 11:b 12:bd 11:ab "
           "20:b 8:bd 9:br 19:bl 7:bd 10:b")
    assert not g.read("MissedShot")
    restore(g, checkpoint)


def alternatives(g, checkpoint):
    evidence = OUT / "evidence"
    evidence.mkdir(exist_ok=True)
    samples = {}
    if g.read("Stage")+1 in (4, 13):
        shelf(g, g.read("Stage")+1, checkpoint)
    if g.read("Stage") == 9:
        crowded(g, checkpoint)
    if g.read("Stage") == 14:
        g.play(BOWL_HIGH)
        assert g.read("Mode") == PLAY and g.read("Hp") == 2
        g.gb.screen.image.save(evidence / "15-hurt.png")
        restore(g, checkpoint)
        g.play(BOWL_SIDE)
        assert g.read("Mode") == RESULTS and g.read("Hp") == 3
        assert g.read("Longest") == 7 and g.read("Pounces") == 7 and g.points() == SCORES[13]+13070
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
            assert g.read("Longest") == g.read("Pounces") == 7 and g.points() == SCORES[16]+13070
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
            lost = mode == DEAD or bytes(g.gb.memory[0x9800:0x9803]) == bytes((2, 2, 2))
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
        # Observe only at the end of an update. At LCD line zero a
        # partly advanced group may not have been reclassified yet.
        g.gb.hook_register(1, SYMBOLS["Boot.frame"], check_links, g)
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
