"""Conservative crossing opportunities measured from the linked ROM.

Use two pixels of spare clearance beyond the already forgiving paw contact
and test real repeat and tap cadences. A successful dry route goes straight
through the moving lanes. Water allows riding and vertical transfers but no
horizontal hops on a deck. Never board the diving platform, even while it
is still solid. The counts describe possible routes. A first-time player
must also recognize the opportunity.
"""

import json
import math
from collections import namedtuple
from hashlib import sha256

import numpy as np

from playtest import BUILD, Driver, HOP, ROM, STAGES

Lane = namedtuple("Lane", "state pitch speed phase safe tagged")
SEEDS = range(32)


def read_lanes(data, symbols, number):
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
        contact = np.frombuffer(data, dtype=np.uint8, count=pitch, offset=profile)
        safe = (contact < 128) & (np.roll(contact, 2) < 128) & (np.roll(contact, -2) < 128)
        tagged = {(7, 4): 160, (9, 2): 216}.get((number, row))
        rows[row] = Lane(state, pitch, speed, phase, safe, tagged)
    return rows, gates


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
    lengths = (16 * lane.pitch * (3 if lane.tagged else 1) for lane in lanes)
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


def transfers(lane, seed, exit_mask, min_ride=12):
    """A bit per gate. Propagate each legal transfer backward along a ride.

    A constant signed lane advances by zero or one pixel at each tick. Start
    with the outgoing edge. For each inward column the next changed position
    has already been examined at all times. Resolve the short intervening
    holds. Finally require enough time aboard to see the next decision.
    """
    period = len(exit_mask)
    ticks = np.arange(period, dtype=np.int32)
    x = np.arange(4, 157, dtype=np.int32)[None, :]
    displacement = ticks * lane.speed // 16
    safe = lane.safe[(x + seed + lane.phase - displacement[:, None]) % lane.pitch]
    if lane.tagged:
        # Remove every third ride from this lane. This stronger guarantee
        # includes every timing of its early warning and immersion.
        left = lane.tagged - lane.phase - seed + displacement
        safe &= (x - left[:, None]) % (3 * lane.pitch) >= 40
    delta = (ticks + 1) * lane.speed // 16 - displacement
    can_go = np.where(safe, exit_mask, 0).astype(np.uint8)
    choices = np.zeros_like(can_go)
    changed = delta != 0
    shift = math.ceil(16 / abs(lane.speed))
    previous = np.zeros(period, dtype=np.uint8)
    for col in range(152, -1, -1) if lane.speed > 0 else range(153):
        safe_now = safe[:, col]
        direct = can_go[:, col]
        later = np.roll(previous, -1)
        best = direct
        for _ in range(shift):
            best = np.where(safe_now, direct | np.where(changed, later, np.roll(best, -1)), 0)
        choices[:, col] = best
        previous = best
    for _ in range(min_ride):
        later = np.roll(choices, -1, axis=0)
        if lane.speed > 0:
            later[changed, :-1] = later[changed, 1:]
            later[changed, -1] = 0
        else:
            later[changed, 1:] = later[changed, :-1]
            later[changed, 0] = 0
        choices = np.where(safe, later, 0)
    return np.roll(choices, -HOP, axis=0)


def wet(lanes, gates):
    period = cycle(lanes)
    x = np.arange(4, 157, dtype=np.int32)
    initial = np.full((period, x.size), 0 if gates else 7, dtype=np.uint8)
    for i, gate in enumerate(gates):
        initial[:, abs(x - gate) <= 5] |= 1 << i
    maximum = np.zeros(3, dtype=np.int32)
    bank_wait = np.zeros(3, dtype=np.int32)
    center_wait = np.zeros(3, dtype=np.int32)
    xs = np.arange(10)
    times = np.arange(period, dtype=np.int32)[:, None]
    for seed in SEEDS:
        allowed = initial
        for lane in reversed(lanes):
            allowed = transfers(lane, seed, allowed)
        # Use any of the ten aligned starting squares on the preceding bank.
        launch = np.bitwise_or.reduce(allowed[:, 4::16], axis=1)
        mask = (launch[:, None] & np.array([1, 2, 4])) != 0
        maximum = np.maximum(maximum, wait_times(mask).max(axis=0))
        # Include travel along the bank. A legal sidestep takes twelve
        # frames here. A starting column never teleports to an opening.
        for g in range(3 if gates else 1):
            free = (allowed[:, 4::16] & (1 << g)) != 0
            possible = free.any(axis=0)
            cols = xs[possible]
            delay = wait_times(free[:, possible])
            for start in xs:
                walking = abs(cols - start) * 12
                arrival = (times + walking) % period
                wait = int(np.min(walking + delay[arrival, np.arange(len(cols))], axis=1).max())
                bank_wait[g] = max(bank_wait[g], wait)
                if start == 4:
                    center_wait[g] = max(center_wait[g], wait)
    return dict(cycle=period, worst_opening=maximum.tolist() if gates else int(maximum[0]),
                worst_from_any_column=bank_wait.tolist() if gates else int(bank_wait[0]),
                worst_from_center=center_wait.tolist() if gates else int(center_wait[0]),
                min_dwell=12, avoids_diving_deck=any(lane.tagged for lane in lanes),
                launches_checked=len(SEEDS) * 10 * period)


def run():
    driver = Driver(ROM)
    labels = driver.names | driver.rom
    driver.stop()
    data = ROM.read_bytes()
    results = []
    for board in range(1, len(STAGES) + 1):
        rows, gates = read_lanes(data, labels, board)
        for group in blocks(rows):
            lanes = [rows[k] for k in group]
            report = dry(lanes) if lanes[0].state == 1 else wet(lanes, gates if group[-1] == 1 else [])
            results.append(dict(board=board, lanes=group, **report))
            print(board, group, report, flush=True)
    record = dict(sha256=sha256(data).hexdigest(), run_offsets=list(SEEDS), blocks=results)
    (BUILD / "crossing-timing.json").write_text(json.dumps(record, indent=2) + "\n")


if __name__ == "__main__":
    run()
