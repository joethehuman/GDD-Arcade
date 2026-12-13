"""Additional cold-boot checks for start times, transitions and incoming lamps."""

import argparse
import hashlib
import itertools
import json

from playtest import BUILD, CLEAR, Driver, PAUSE, PLAY, ROM, STAGES, cross, hulls, route


class Observer(Driver):
    def __init__(self):
        super().__init__(ROM, detailed=True)
        self.data = ROM.read_bytes()
        self.pages = []
        self.lamps = {}
        self.uploads = {}
        self.rewards = [0, 0]
        self.prompts = {"RIDE MINT DECKS": 0, "TAP UP AT GOLD": 0, "BUBBLES = DIP": 0}
        self.font = {line[9]: int(line.split(", ")[1])
                     for line in (BUILD / "crossing.inc").read_text().splitlines()
                     if line.startswith("CHARMAP ")}
        self.sights = 0
        self.tiles = {line.split()[1]: int(line.split()[3])
                      for line in (BUILD / "crossing.inc").read_text().splitlines()
                      if line.startswith("DEF T")}
        self.caps = self.tiles["TDip"]
        self.water = {7: [0] * 4, 9: [0] * 4}

    def monitor(self):
        super().monitor()
        stage, frame, mem = self["Stage"], self.p.frame_count, self.p.memory
        page = self["Transfer"]
        group = "map" if not page else "palette" if page == 8 else "tiles"
        self.uploads[group] = max(self.uploads.get(group, 0), self["UploadLY"])
        if page:
            assert self["Mode"] == CLEAR and page == len(self.pages) % 8 + 1
            self.pages.append(page)
            base = 0x4000 * self["NextBank"]
            if page == 8:
                assert bytes(mem[0xc700:0xcc28]) == self.data[base:base + 1320], ("contacts", frame)
            else:
                source = base + 0x1400 + (page - 1) * 1024
                bank = int(page > 3)
                dest = 0x8000 + (page - 4) * 1024 if bank else 0x8600 + (page - 1) * 1024
                size = 512 if page == 3 else 1024
                block = bytes(mem[bank, dest:dest + size])
                assert block == self.data[source:source + size], ("tiles", frame, page)
        signals = {(self.obj[i], self.obj[i + 1]) for i in range(40, 56, 4) if self.obj[i]}
        if self["Mode"] == PAUSE:
            # Gate markers stay above the card. No warnings obscure the menu.
            assert not signals and not any(self.obj[:20])
            assert self.bg[32:38] == bytes(self.font[c] for c in "PAUSED")
            return
        if self["Mode"] == CLEAR:
            assert not signals
            return
        if self["Mode"] == PLAY:
            self.inspect_rewards()
        if stage in self.water:
            self.inspect_water()
            return
        assert not self["DiveRow"] and not self["Dive"]
        for i, lane in enumerate(STAGES[stage-1][1], 1):
            if not lane or lane[0] not in ("Train", "Express"):
                continue
            name, pitch, speed, _ = lane
            width = hulls(name)[0][1]
            at = self.names["wLanes"] + 8 * i
            phase, fraction = mem[at+1:at+3]
            edge = 0 if speed > 0 else 159
            lead = ((28 * abs(speed) + 15) // 16 * 16 + abs(speed) - 1) // abs(speed)
            eta = next((t for t in range(lead + 1)
                        if 1 <= (edge + phase - (fraction + t * speed) // 16) % pitch <= width - 2), 99)
            post = (i * 16 + 36, 8 if speed > 0 else 160)
            lit = post in signals
            # A fractional step can start the cue up to two frames early.
            assert lit == (0 < eta <= 28) or (lit and 28 < eta <= lead), (name, i, frame, eta)
            if lit:
                signals.remove(post)
                lamps = self.lamps.setdefault(f"{stage}-{i}", {})
                lamps[eta] = lamps.get(eta, 0) + 1
        assert not signals, (frame, signals)

    def inspect_rewards(self):
        # The first boat and first timed deck need to explain the move
        # even when a near miss or precision award is still flashing.
        if not (self["Count"] or self["Edge"] or self["Dive"]):
            prompt = {(2, 2): "RIDE MINT DECKS", (2, 1): "TAP UP AT GOLD",
                      (7, 5): "BUBBLES = DIP"}.get((self["Stage"], self["Row"]))
            warning = self["Flash"] and self["Feedback"] >= 3
            if prompt and not warning:
                assert self.bg[32:47] == bytes(self.font[c] for c in prompt.ljust(15)), self.bg[32:47]
                self.prompts[prompt] += 1
        # The narrow aim and the short precision flash have separate
        # OAM slots. Keep the flash out of the way during urgent cues.
        if not self["Hop"]:
            lane = self.names["wLanes"] + 8 * (self["Row"] - 1)
            if self.p.memory[lane] == 2:
                assert self.obj[16:20] == bytes([self["Y"] + 8, self["X"] + 4,
                                                self.tiles["TShadow"], 7])
                self.sights += 1
            else:
                assert not self.obj[16]
        elif self["Dir"] == 4:
            lane = self.names["wLanes"] + 8 * self["Target"]
            if self.p.memory[lane] == 2:
                # The two paw pixels stay at the destination while the body rises.
                assert self.obj[16:20] == bytes([16*self["Target"] + 40, self["X"] + 4,
                                                self.tiles["TShadow"], 7])
        awarded = self["Flash"] >= 23 and self["Feedback"] in (1, 2)
        glints = sum(bool(self.obj[i]) and self.obj[i + 2] == self.tiles["TSpark"]
                     for i in (32, 36))
        if awarded and not (self["Edge"] or self["Hop"] or self["Dive"]):
            assert glints == 2
            self.rewards[self["Feedback"] - 1] += 1
        else:
            assert not glints

    def inspect_water(self):
        stage = self["Stage"]
        row = 4 if stage == 7 else 2
        x, cue = self["DiveX"], self["Dive"]
        assert self["DiveRow"] == row
        lane = self.names["wLanes"] + 8 * row
        pitch = self.p.memory[lane + 4]
        assert x < 3 * pitch and (self.p.memory[lane + 1] + x) % pitch == 0
        if 54 <= x <= 80:
            expected = 3
        elif stage == 7 and 81 <= x <= 103:
            expected = 1 if x >= 92 else 2
        elif stage == 9 and 28 <= x <= 53:
            expected = 1 if x <= 40 else 2
        else:
            expected = 0
        assert cue == expected, (self.p.frame_count, x, cue)
        self.water[stage][cue] += 1
        marks = [self.obj[i:i + 4] for i in range(40, 56, 4) if self.obj[i]]
        if not cue:
            assert not marks
            return
        assert len(marks) == 4
        if cue == 3:
            for line in (0, 1):
                at = (2 + row * 2 + line) * 32 + x // 8 - 1
                assert self.bg[at:at + 8] == bytes([self.bg[at + 8]]) * 8, ("dip", at)
            assert all(m[3] & 7 == 5 for m in marks)
        else:
            for j, offset in enumerate((8, 40)):
                y, ox, tile, attr = marks[j]
                assert (y, ox) == (32 + 16 * row, x + offset)
                assert attr == (4 if j == 0 else 36)
                assert tile == self.caps + cue - 1
            # Both bubbles and at least one whole tip remain visible even
            # with Donut on the deck, without exceeding the object limit.
            assert [m[1] for m in marks[2:]] == [x + 1, x + 47]
            if self["Row"] == row and not self["Hop"]:
                assert max(abs(self["X"] - pos) for pos in (x + 4, x + 36)) >= 16


def check_preload():
    d = Observer()
    try:
        route(d, [1, 0, 2])
        assert len(d.pages) == 8 * len(STAGES)
        assert all(set(range(1, 29)) <= set(lamps) for lamps in d.lamps.values())
        assert len(d.lamps) == sum(row and row[0] in ("Train", "Express") or 0
                                  for _, lanes in STAGES for row in lanes)
        assert all(min(count) for count in d.water.values())
        assert all(d.rewards) and d.sights
        assert all(d.prompts.values())
        return dict(frames=d.p.frame_count, rewards=d.rewards, sights=d.sights,
                    prompts=d.prompts,
                    uploads=d.uploads, verified_pages=len(d.pages), water=d.water,
                    lamps={key: [min(ticks), max(ticks), sum(ticks.values())]
                           for key, ticks in d.lamps.items()})
    finally:
        d.stop()


def check_order(seed, order):
    d = Driver(ROM)
    d.tick(150 + seed)
    try:
        for stage in range(1, len(STAGES) + 1):
            assert d["Stage"] == stage and d["Count"] == 0
            for i, slot in enumerate(order):
                d.tick((seed * (stage + i * 7)) % 173)
                cross(d, slot, quick=True)
            assert d["Mode"] == CLEAR and d["Transfer"] == 0 and d["Load"] == 1
            score = d.word("Score")
            # A single press as the results card arrives must survive the
            # tile upload and advance immediately afterward.
            d.tick(1, "a")
            assert d["Advance"] and d["Transfer"] == 1
            d.tick(8)
            assert d["Mode"] == PLAY and d["X"] == 72 and d["Row"] == 7 and not d["Bits"]
            assert d.word("Best") == score
        assert d["Stage"] == 1 and d["Run"] == 11 and d.word("Score") == 0
        return dict(offset=seed, order=order, frames=d.p.frame_count, points=score * 10)
    finally:
        d.stop()


class Repeater(Driver):
    """Confirm the free-running game counter through every input span."""
    def tick(self, count, *buttons):
        before = self["Frame"] if self.p.frame_count >= 100 else None
        super().tick(count, *buttons)
        if before is not None:
            assert self["Frame"] == (before + count) % 256, (self.p.frame_count, self["Run"])
            self.line = max(self.line, self["LogicLY"])
            assert self.line < 144 and 144 <= self["UploadLY"] < 154


def check_rounds():
    d = Repeater(ROM)
    d.tick(150)
    high, seen = 0, set()
    orders = list(itertools.permutations(range(3)))
    try:
        for turn in range(32):
            assert d["Run"] == turn * 11 % 32 and not d.word("Score")
            seen.add(d["Run"])
            for stage in range(1, len(STAGES) + 1):
                assert d["Stage"] == stage and not d["Bits"] and not d["Falls"]
                for slot in orders[(turn + stage) % len(orders)]:
                    cross(d, slot, quick=True)
                score = d.word("Score")
                high = max(high, score)
                assert d["Mode"] == CLEAR and d.word("Best") == high
                d.tick(1, "a")
                d.tick(8)
                assert d["Mode"] == PLAY and d.word("Best") == high
            print(turn + 1, d.p.frame_count, score * 10, high * 10, d.line, flush=True)
        assert len(seen) == 32 and not d["Run"] and not d.word("Score") and d["Stage"] == 1
        return dict(offsets=len(seen), frames=d.p.frame_count, latest_sampled_ly=d.line,
                    best=high * 10)
    finally:
        d.stop()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--matrix", action="store_true", help="all six orders at nine timing offsets")
    parser.add_argument("--sessions", action="store_true", help="one continuous 32-round run")
    args = parser.parse_args()
    result = dict(sha256=hashlib.sha256(ROM.read_bytes()).hexdigest(), replay=check_preload())
    print(result, flush=True)
    result["runs"] = []
    for seed in ([0, 1, 7, 13, 29, 56, 97, 151, 221] if args.matrix else [7]):
        for order in itertools.permutations(range(3)):
            details = check_order(seed, order)
            result["runs"].append(details)
            print(details, flush=True)
    if args.sessions:
        result["continuous"] = check_rounds()
        print(result["continuous"])
    (BUILD / "crossing-probes.json").write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
