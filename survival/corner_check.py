"""Check aimed rushes using only controller routes and read-only observations.

The visibility check also uses observe_rush on complete campaigns. Here we
bring Donut into each corner on both headings, then turn after commitment.
"""

from hashlib import sha256
from itertools import product
import json

from check import BUILD, SOURCE, ROM, SYMS, Game, PLAY, check_oam


def intercept(x, y, buttons, gap):
    dx = bool(buttons & 1) - bool(buttons & 2)
    dy = bool(buttons & 8) - bool(buttons & 4)
    lead = gap//2 - gap//8 + 9
    if dx and not dy and (y <= 24 or y >= 120):
        edge = 152 if dx == 1 else 8
        rest = lead - abs(edge-x)
        if rest > 0:
            return edge, (16+rest if y < 72 else 128-rest)
    if dy and not dx and (x <= 16 or x >= 144):
        edge = 128 if dy == 1 else 16
        rest = lead - abs(edge-y)
        if rest > 0:
            return (8+rest if x < 80 else 152-rest), edge
    if dx and dy:
        lead -= lead//4
    return max(8, min(152, x+dx*lead)), max(16, min(128, y+dy*lead))


def path(start, aim, speed, keeper):
    """Round distance along the original line. A wall stops X before Y."""
    x, y = start
    dx, dy = aim[0]-x, aim[1]-y
    if dx == dy == 0:
        dx = 1
    scale = max(abs(dx), abs(dy))

    def position(origin, delta, n):
        steps = (abs(delta)*n + scale//2)//scale
        return origin + (steps if delta >= 0 else -steps)

    for n in range(1, 147):
        nx = position(start[0], dx, n)
        if not 8 <= nx <= 152:
            break
        x = nx
        ny = position(start[1], dy, n)
        if not 16 <= ny <= 128:
            break
        y = ny
        if n % speed == 0:
            yield x, y, False
            if keeper and n == 60:
                break
    yield x, y, True


def observe_rush(g, x, y, raw, slot):
    stage, phase, index = g("wave")+1, g("bossState"), g("rushIndex")
    delay = g("bossDelay")
    assert index in ((0, 1, 2) if stage == 9 else (0,))
    if phase == 0:
        g.active = None
        return
    if phase == 1:
        duration = 36 if stage == 6 else (35, 30, 26)[index]
        if delay == duration:
            assert not g("aimFixed")
            g.active = dict(at=g.frame+1, start=(x, y), rush=index+1, ticks=0)
            g.locks.append(g.active)
        lock = g.active
        assert lock and lock["start"] == (x, y) and duration-lock["ticks"] == delay
        lock["ticks"] += 1
        # Only the attack badge. No reticle or projected floor crosses.
        icon = ((17, 12), (36, 4), (8, 12))[index] if stage == 9 else (16, 12)
        assert tuple(raw[slot+2:slot+4]) == icon and not g("cueCount")
        assert all(not raw[i] or raw[i+2] != 8 for i in range(slot+4, 160, 4))
        px, py = g("px"), g("py")
        if "aim" not in lock:
            gap = max(abs(px-x), abs(py-y))
            window = {3: 16, 6: 11, 9: (6, 6, 4)[index]}[stage]
            if gap <= 36:
                window = 16
            assert bool(g("aimFixed")) == (delay <= window)
            if not g("aimFixed"):
                return
            heading = g("dashDir") if g("dashTime") else g("moveDir")
            aim = intercept(px, py, heading, gap) if index == 1 else (px, py)
            lock.update(player=(px, py), direction=heading, aim=aim, commit=delay)
            g.course = path((x, y), aim, 3+index, stage == 6)
            g.face = g("guardFace")
        assert g("aimFixed") and lock["aim"] == (g("aimX"), g("aimY"))
        g.previous_hp = g("boss")
    elif g.active:
        lock = g.active
        assert lock["ticks"] == (36 if stage == 6 else (35, 30, 26)[lock["rush"]-1])
        nx, ny, stop = next(g.course)
        assert (x, y, phase != 2) == (nx, ny, stop), (g.frame, lock, x, y, phase)
        if stop:
            again = stage == 9 and (lock["rush"] == 1 or
                                    (lock["rush"] == 2 and g.previous_hp < 44))
            if again:
                assert (phase, delay, index) == (4, 10, lock["rush"])
            else:
                assert (phase, delay, index) == (3, {3: 35, 6: 60, 9: 54}[stage], 0)
            g.active = None
            g.stop = (x, y)
        g.previous_hp = g("boss")
    else:
        assert phase in (3, 4) and g.stop == (x, y)
    if stage == 6:
        assert g("guardFace") == g.face


def watch(g):
    if g("mode") != PLAY or not g("boss"):
        return
    raw = g.mem[0xfe00:0xfea0]
    check_oam(raw, False)
    slot = 4*(8 + sum(bool(g.mem[n]) for n in range(SYMS["enemies"], SYMS["boss"], 8)))
    x, y = g.mem[SYMS["boss"]+1:SYMS["boss"]+3]
    observe_rush(g, x, y, raw, slot)


def trial(h, v, vertical):
    with Game(ROM) as g:
        for duration, held in json.loads((SOURCE/"fast-cast.json").read_text()):
            g.step(duration, held)
            if g("wave") == 8 and g("boss"):
                break
        assert g("mode") == PLAY and g("heart") == 3
        g.locks, g.active = [], None
        failures = []

        def guarded(game):
            try:
                watch(game)
            except Exception as error:
                failures.append(error)

        g.gb.hook_register(2, SYMS["input_update"], guarded, g)
        horiz, vert = ("left", "right"), ("up", "down")
        for t in range(255):
            if g("mode") != PLAY or (len(g.locks) == 2 and not g.active):
                break
            if not g.locks:
                keys = [horiz[h], vert[v]]
                if 12 <= t < 20:
                    keys.append("a")
            elif len(g.locks) == 1 or "aim" not in g.locks[-1]:
                keys = [vert[v] if vertical else horiz[h]]
            else:
                keys = [horiz[1-h], vert[1-v]]
            g.step(1, keys, True)
            if failures:
                raise failures[0]
            if g.active and g.active["rush"] == 2 and g.active["ticks"] in (3, 19, 29):
                g.gb.screen.image.save(BUILD/"corners"/f'{h}{v}-{vertical}-{g.frame}.png')
        assert not g.active and len(g.locks) == 2
        return g.locks


if __name__ == "__main__":
    (BUILD/"corners").mkdir(exist_ok=True)
    runs = {f"{h}{v}-{s}": trial(h, v, s) for h, v, s in product(range(2), repeat=3)}
    turns = [lock for run in runs.values() for lock in run if lock["rush"] == 2 and lock["ticks"] == 30]
    directions = {turn["direction"] for turn in turns}
    print(len(turns), "complete second rushes", sorted(directions), flush=True)
    (BUILD/"corners.json").write_text(json.dumps(dict(sha256=sha256(ROM.read_bytes()).hexdigest(),
                                                   runs=runs), indent=2)+"\n")
    assert len(turns) == 8 and directions == {1, 2, 4, 8}
