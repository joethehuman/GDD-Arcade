"""Conservative crossing opportunities from the direct cartridge.

Check two independent ways across. Give a patient pilot two extra pixels
and at least 18 ticks on every deck. Give a second pilot the full legal
surface and insist on seven consecutive launch ticks at every ride and
gate. Check short traffic runs with two ticks either side of a fixed
rhythm. Test the longer streets as two separate, seven-tick openings.
These are route bounds, not human completion rates.
"""

import json
import math
from collections import namedtuple
from hashlib import sha256

import numpy as np

from playtest import BUILD, Driver, HOP, ROM, STAGES
from tiles import STARTS

Lane = namedtuple("Lane", "state pitch speed phase safe")
SEEDS = range(32)


def read_lanes(data, symbols, number, variant=0):
    stage = symbols[f"Stage{number}"]
    gates = list(data[stage:stage + 3])
    rows = {}
    for row in range(6, 0, -1):
        start = stage + 3 + 8 * row
        state, phase, _, speed, pitch, _, _, page = data[start:start + 8]
        if state == 0:
            rows[row] = None
            continue
        speed = (speed + 128) % 256 - 128
        profile = symbols[f"Board{number}Contacts"] + (page - (symbols["wContacts"] >> 8)) * 256
        if not pitch:
            pitch = 256
            setup = symbols[f"Rides{number}"] + 8*variant
            phase = data[setup+row-1]
            if row == data[setup+7]:
                profile = symbols[f"Board{number}Contacts"] + 0x1e00
        contact = np.frombuffer(data, dtype=np.uint8, count=pitch, offset=profile)
        lane = Lane(state, pitch, speed, phase, contact < 128)
        rows[row] = clearance(lane, 2) if state == 1 else lane
    return rows, gates


def clearance(lane, pixels):
    safe = lane.safe.copy()
    for step in range(1, pixels + 1):
        safe &= np.roll(lane.safe, step) & np.roll(lane.safe, -step)
    return lane._replace(safe=safe)


def blocks(rows):
    preceding, group = None, []
    for row, item in list(rows.items()) + [(0, None)]:
        if item is None or item.state != preceding:
            if group:
                yield group
            group = []
        if item:
            group.append(row)
            preceding = item.state


def cycle(lanes):
    lengths = (16 * lane.pitch for lane in lanes)
    return math.lcm(*(length // math.gcd(length, lane.speed) for length, lane in zip(lengths, lanes)))


def wait_times(safe):
    """Cyclic delay to the next valid launch. Axis zero is time."""
    ticks = np.arange(len(safe), dtype=np.int32)[:, None]
    when = np.where(safe, ticks, 2 * len(safe))
    assert (when.min(axis=0) < len(safe)).all(), "never opens"
    next_open = np.minimum.accumulate(when[::-1], axis=0)[::-1]
    return np.minimum(next_open, when.min(axis=0) + len(safe)) - ticks


def dry(lanes):
    period = cycle(lanes)
    ticks = np.arange(period + len(lanes) * 21, dtype=np.int32)[:, None]
    assert len(lanes) <= 3  # longer runs use street_times, including their middle lane
    choices = [(16, 10, 10), *((pace,) * len(lanes) for pace in (9, 10, 11, 13, 15, 18, 21))]
    choices = list({c[:len(lanes)] for c in choices})
    # Horizontal position and the opening offset add before the modulo.
    # Combine equal cases across the 32 seeds and all ten columns.
    x = np.arange(8, 184, dtype=np.int32)[None, :]
    paths = [lane.safe[(x + lane.phase - ticks * lane.speed // 16) % lane.pitch] for lane in lanes]
    launch = np.zeros((period, x.size), dtype=bool)
    generous = np.zeros_like(launch)
    for rhythm in choices:
        good = np.ones_like(launch)
        prep = 0
        for i, cadence in enumerate(rhythm):
            # Include every moment from landing through the next departure.
            for k in range(HOP, cadence + 1):
                good &= paths[i][prep + k:prep + k + period]
            prep += cadence
        launch |= good
        # Exclude routes requiring a frame-perfect launch. Preserve the
        # same repeat or tap rhythm from two ticks early to two ticks late.
        forgiving = good.copy()
        for delta in (-2, -1, 1, 2):
            forgiving &= np.roll(good, delta, axis=0)
        generous |= forgiving
    straight, sidestep = approach(launch)
    tolerant, tolerant_step = approach(generous)
    return dict(cycle=period, worst_straight=straight, worst_with_one_sidestep=sidestep,
                plus_minus_two_straight=tolerant, plus_minus_two_one_sidestep=tolerant_step,
                rhythms=len(choices), launches_checked=len(SEEDS) * 10 * period)


def street_times(lanes, gates):
    """From dock to bank (City) or a specific gate (Tangle), at every phase.

    Hold Up for three hops. Look for at least 12 ticks in the moving gap,
    optionally tap one column sideways and hold Up again. Each hold can
    start three ticks early or late, independently. All lanes already
    exclude two extra pixels at both edges of each hazard.
    """
    assert len(lanes) == (6 if gates else 4)
    period = cycle(lanes)
    t = np.arange(period, dtype=np.int32)[:, None]
    x = np.arange(8, 184, dtype=np.int32)[None, :]
    paths = [l.safe[(x + l.phase - t*l.speed//16) % l.pitch] for l in lanes]

    def after(path, delay):
        return np.roll(path, -delay, axis=0)

    def hold(paths):
        good = True
        for path, start, end in zip(paths, (8, 24, 34), (16, 26, 36)):
            for dt in range(start-3, end+4):
                good = good & after(path, dt)
        return good

    entry = hold(paths[:2])
    exit_wait = wait_times(hold(paths[3:]))
    # Earliest arrival in lane three. Count every tick to the next hazard.
    room = after(wait_times(~paths[2]), 34-3)
    duration = np.full_like(room, 2*period)
    for step in ((0, -1, 1) if gates else (0,)):
        # The load on both ends of a sidestep must fit the same clear gap.
        ready = 34 + 18 + 16*abs(step)
        wait = after(exit_wait, ready)
        safe = entry & (room > ready + 3 - (34-3))
        # Convert starting columns to finishing columns. Tangle's gates
        # are all interior, so a wrapped edge is never a valid target.
        safe = np.roll(safe, 16*step, axis=1) & (room > ready + wait + 3 - (34-3))
        finish = ready + wait + (44 if gates else 24) + 3
        # Include the walk from x72, a look at traffic and the dock wait.
        walk = 36 + 12*np.abs((x-16*step-72)//16)
        cost = np.where(safe, finish+t, 2*period)
        soon = np.minimum.accumulate(cost[::-1], axis=0)[::-1]
        delay = np.minimum(soon, soon[0]+period)-t
        np.minimum(duration, delay[(t+walk) % period, x-8] + walk, out=duration)

    # Pick any bank column in City. In Tangle all three gates must work
    # separately, even as the last rescue of a run.
    cols = np.array(gates or range(8, 153, 16)) - 8
    bounds = np.stack([duration[:, cols+seed] for seed in SEEDS])
    if not gates:
        bounds = bounds.min(axis=2, keepdims=True)
    return dict(cycle=period, launch_window=7, spare_pixels=2,
                worst=bounds.max(axis=(0, 1)).tolist(), collection=bounds[0].max(axis=0).tolist(),
                launches_checked=len(SEEDS)*period*len(cols))


def approach(openings):
    wait = wait_times(openings)
    # A single sidestep on the preceding safe bank takes twelve frames,
    # including the release. Check both sides where the edge permits.
    worst = 0
    for seed in SEEDS:
        direct = wait[:, seed::16][:, :10]
        nearby = np.roll(direct, -12, axis=0) + 12
        best = direct.copy()
        best[:, 1:] = np.minimum(best[:, 1:], nearby[:, :-1])
        best[:, :-1] = np.minimum(best[:, :-1], nearby[:, 1:])
        worst = max(worst, int(best.max()))
    return int(wait.max()), worst


def press_window(values, span):
    """Time to finish if any one of 'span' consecutive inputs may be used.

    The player can react to where that press landed for the next decision.
    Keep the cost of the slowest choice, including how late it was taken.
    """
    n = len(values) - span + 1
    worst = values[:n].copy()
    for delay in range(1, span):
        np.maximum(worst, values[delay:delay+n] + delay, out=worst)
    return worst


def look_ahead(values, length):
    """Cheapest planned departure over each 'length'-tick interval.

    Split each window between two blocks. Prefix and suffix minima keep
    the work linear in the cycle length, even for a long ride.
    """
    n = len(values) - length + 1
    end = math.ceil(len(values) / length) * length
    t = np.arange(end, dtype=np.int32)
    data = values[t % len(values)] + t[:, None, None]
    blocks = data.reshape((-1, length, *values.shape[1:]))
    heads = np.minimum.accumulate(blocks, axis=1).reshape(data.shape)
    tails = np.minimum.accumulate(blocks[:, ::-1], axis=1)[:, ::-1].reshape(data.shape)
    return np.minimum(tails[:n], heads[length-1:length-1+n]) - t[:n, None, None]


def wet(lanes, gates, min_ride, span, inset, aim):
    """Bound ticks from any bank column and lane phase to each gate.

    Work backwards along a deck's path. At time t, source pixel p is at
    x = (p - phase + floor(t*speed/16)) mod 256. Only accept an entire
    window of valid actions, staying on screen and clear of critical.
    Limit travel to 100px so a deck cannot wrap from one visible edge to
    the other. Extend time past a full cycle to handle seams, including
    the 80px crate whose period does not divide 256.
    """
    period = cycle(lanes)
    targets = gates or [None]
    left, right = 4 + inset, 156 - inset
    inf = 20_000
    cost = np.full((period, 256, len(targets)), inf, dtype=np.int32)
    for i, gate in enumerate(targets):
        if gate is None:
            cost[:, left:right+1, i] = HOP
        else:
            cost[:, gate-aim:gate+aim+1, i] = HOP

    for lane in reversed(lanes):
        # The earliest critical alarm is at tick 98 in Royal Regatta.
        duration = min(96, 1600 // abs(lane.speed))
        choices = duration - min_ride - span + 2
        assert choices > 0
        ticks = np.arange(period + duration, dtype=np.int32)[:, None]
        drift = ticks * lane.speed // 16
        p = np.arange(256, dtype=np.int32)
        if lane.pitch == 256:
            p = p[lane.safe]
        x = (p - lane.phase + drift) % 256
        onward = cost[ticks % period, x]
        onward[(x < left) | (x > right)] = inf
        feasible = press_window(onward[min_ride:], span)
        best = look_ahead(feasible, choices) + min_ride + HOP
        start = x[:period]
        if lane.pitch != 256:
            support = lane.safe[(start + lane.phase - drift[:period]) % lane.pitch]
            best[~support] = inf
        cost.fill(inf)
        cost[ticks[:period], start] = best
        cost[:, :left] = inf
        cost[:, right+1:] = inf
        cost = np.roll(cost, -HOP, axis=0)

    # Allow any walk along the stationary bank. Include the walk, a
    # fifteen-tick look, the wait for an opening and every hop to the exit.
    options = cost[:, 8:153:16]
    time = np.arange(period * 2 + span - 1)
    launches = press_window(options[time % period], span)
    ready = look_ahead(launches, period)[:period]
    columns = np.arange(10)
    starts = []
    for start in columns:
        walk = np.abs(columns - start) * 12 + 15
        available = ready[(time[:period, None] + walk) % period, columns]
        starts.append((available + walk[None, :, None]).min(axis=1))
    bounds = np.stack(starts)
    assert bounds.max() < inf, (gates, "unreachable")
    return dict(cycle=period, bank_states=10 * period, min_dwell=min_ride, window=span,
                spare_pixels=inset, gate_tolerance=aim,
                worst_from_any_column=bounds.max(axis=(0, 1)).tolist(),
                worst_from_center=bounds[4].max(axis=0).tolist(),
                p95=np.percentile(bounds, 95, axis=(0, 1)).tolist())


def run():
    driver = Driver(ROM)
    labels = driver.names | driver.rom
    driver.stop()
    data = ROM.read_bytes()
    results, crossings = [], []
    ceiling = 0
    for board in range(1, len(STAGES) + 1):
        approaches = {}
        all_starts = []
        limit = 60 * data[labels["CrossingTimes"] + board - 1]
        for variant in range(4 if board in STARTS else 1):
            rows, gates = read_lanes(data, labels, board, variant)
            assert len(rows) == 6 and rows[1] and list(rows.values()).count(None) <= 2
            if not variant:
                active = sum(l is not None for l in rows.values())
                ceiling += 3 * (170 + 150 + active*20) + 100
            all_starts.append(rows)
            precise = flexible = 0
            for group in blocks(rows):
                lanes = [rows[k] for k in group]
                if lanes[0].state == 1:
                    if not variant:
                        if len(lanes) > 3:
                            report = street_times(lanes, gates if group[-1] == 1 else [])
                            bound = max(report["worst"])
                        else:
                            report = dry(lanes)
                            # A final run must line up with the actual gate.
                            # Budget a full bank traversal, then no sidestep.
                            wait = (9*12 + report["plus_minus_two_straight"] if group[-1] == 1
                                    else report["plus_minus_two_one_sidestep"])
                            bound = 15 + wait + 2 + 21*len(lanes) + HOP
                        approaches[tuple(group)] = bound
                        results.append(dict(board=board, lanes=group, **report))
                    precise += approaches[tuple(group)]
                    flexible += approaches[tuple(group)]
                    continue
                target = gates if group[-1] == 1 else []
                patient = wet([clearance(l, 2) for l in lanes], target, 18, 1, 2, 5)
                window = wet(lanes, target, 12, 7, 0, 8)
                precise += max(patient["worst_from_any_column"])
                flexible += max(window["worst_from_any_column"])
                results.append(dict(board=board, plan=variant, lanes=group,
                                    patient=patient, flexible=window))
            print(board, variant, "patient", precise, "window", flexible, "of", limit, flush=True)
            assert max(precise, flexible) < limit
            crossings.append(dict(board=board, plan=variant, patient=precise,
                                  flexible=flexible, ticks=limit))
        if board in STARTS:
            # Equal slopes make this invariant over time. There must be no
            # one boarding position that works in all four arrangements.
            for row, lane in rows.items():
                if lane and lane.state == 2:
                    masks = [np.roll(r[row].safe, -r[row].phase) for r in all_starts]
                    assert not np.logical_and.reduce(masks).any(), (board, row)
    assert ceiling == 12120
    record = dict(sha256=sha256(data).hexdigest(), run_offsets=list(SEEDS), ceiling=ceiling,
                  blocks=results, crossings=crossings)
    (BUILD / "crossing-timing.json").write_text(json.dumps(record, indent=2) + "\n")


if __name__ == "__main__":
    run()
