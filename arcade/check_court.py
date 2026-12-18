"""Exercise the nine Court stops and independently count every reward.

Run after building the collection and its direct games. Use byte-identical
ROMs, test cartridges and real joypad input. First play without hooks. The
second run observes each completed display and the events that feed the score.
Neither run loads emulator states or uses a player's save.
"""

from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import sys

from check_menus import (GAMES, ROM, VARS, boot, card_row, court, court_choices,
                         court_save, court_steps, field, live, loss_card,
                         upgrade_awards, wave_replay)
from survival.check import check_oam


PROGRAM = (
    ("S18", "D30"),
    ("D32", "S18", "D36"),
    ("S18", "D32", "B32"),
    ("S18", "D36", "S16", "H3"),
    ("D36", "S20", "H3", "S22"),
    ("H3", "S20", "D36", "B64"),
    ("S18", "D40", "S20", "H4", "S24"),
    ("D36", "S18", "S16", "H4", "D48", "S25"),
    ("S22", "D40", "H4", "S22", "S26", "B88"),
)
RECOVERY = ((1,), (2,), (2,), (2,), (2,), (1, 3), (2, 4), (2, 4), (2, 5))
RAM = VARS[GAMES[1]]
CODE = {line.split()[1]: int(line[3:7], 16)
        for line in ROM.with_suffix(".sym").read_text().splitlines() if line.startswith("02:")}


def observe(c, handler, hooks):
    # Hooks must be registered in Court's own code bank. The three games
    # deliberately share label names. Propagate exceptions out of Cython.
    def watch(callback):
        if handler.error is None:
            try:
                callback()
            except Exception as exc:
                handler.error = exc

    for label, callback in hooks.items():
        c.p.hook_register(2, CODE[label], watch, callback)


class Audit:
    def __init__(self, c):
        self.c = c
        self.error = None
        self.stages = []
        self.last = None
        self.offers = []
        self.mode = 0
        observe(c, self, {
            "startTour": self.start,
            "input_update": self.frame,
            "contact.hurt": self.hit,
            "rewardFoe": self.kill,
            "pickup": self.collect,
            "chain": self.blast,
            "checkObjective.won": self.complete,
            "waveClear": self.finish,
            "finishWave": self.verify,
        })

    def __call__(self, key):
        return field(self.c, 1, key)

    def start(self):
        self.stage = self("wave")+1
        assert self.stage == len(self.stages)+1
        self.plan = PROGRAM[self.stage-1]
        self.points = Counter()
        self.hits = 0
        self.hearts = 4
        self.history = []
        self.stages.append(dict(stage=self.stage, encounters=self.history, points=self.points))
        self.last = None
        self.previous = None
        self.frozen = 0

    def frame(self):
        mode = self("mode")
        if mode == 9 and self.mode != mode:
            assert self("bout") == 3 and self("favor") == 0
            self.offers.append(self.stage)
        self.mode = mode
        if mode != 1:
            self.last = None
            return
        now = self.c.p.frame_count
        if self.last is not None:
            assert now == self.last+1, (self.stage, self("bout"), now, self.last, self("lastLine"))
        self.last = now
        assert self.c.m[0xff40] == 0x93
        n, wait = self("bout"), self("restTicks")
        assert self("boutCount") == len(self.plan) - self.plan[-1].startswith("B")
        assert self("heart") == self.hearts <= 4
        if self.previous != n:
            assert n == len(self.history)+1
            self.previous = n
            self.goal = self.plan[n-1]
            self.limit = int(self.goal[1:])
            assert self("objective") == "SDHB".index(self.goal[0])
            assert self("recoverAfter") == (n in RECOVERY[self.stage-1])
            assert wait == (108 if self.goal.startswith("B") else 78)
            self.round = Counter()
            self.history.append(dict(goal=self.goal, counts=self.round))
        assert bool(self("favor")) == (self.stage >= 4 and n >= 3)
        self.verify()
        raw = self.c.m[0xfe00:0xfea0]
        count, line = check_oam(raw, self.round.pop("recent_damage", 0))
        self.round["objects"] = max(count, self.round["objects"])
        self.round["row"] = max(line, self.round["row"])
        foes = self.c.m[RAM["enemies"]:RAM["boss"]]
        live_slots = [i for i in range(0, len(foes), 8) if foes[i]]
        for j, i in enumerate(live_slots, 8 if self("boss") else 4):
            y, x, tile, flags = raw[4*j:4*j+4]
            assert (x, y) == (foes[i+1]+4, foes[i+2]+12) and flags & 8
        if wait:
            assert not live_slots and not self("boss")
            assert self("surge") >= self.frozen
            self.frozen = self("surge")
            self.round["break"] += 1
            return
        self.frozen = 0
        if self.goal.startswith("B"):
            if not self.round["active"]:
                assert self("boss") == self.limit and self("savedDuel")
        else:
            remaining = self("remaining")
            if self.goal.startswith("S"):
                remaining = self("seconds")
                assert remaining == self.limit-self.round["active"]//60
            elif self.goal.startswith("D"):
                assert remaining == self.limit-self.round["kills"] == self("stock")+len(live_slots)
            else:
                assert remaining == self.limit-self.round["crowns"]
                if self("enemies"):
                    assert raw[18+4*len(live_slots)] == 61
            assert 0 < remaining <= self.limit
            assert bytes(self.c.m[0x980a:0x980c]) == f"{remaining:02}".encode()
        self.round["active"] += 1
        self.round["peak"] = max(len(live_slots), self.round["peak"])

    def hit(self):
        self.hits += 1
        self.hearts -= 1
        self.round["hits"] += 1
        self.round["recent_damage"] = 1

    def ordinary(self, event):
        self.round[event] += 1
        if not self("noLoot"):
            self.points[event] += 20 if self("surge") else 10

    def collect(self):
        self.ordinary("crystals")

    def kill(self):
        self.ordinary("kills")
        if self("objective") == 2 and self.c.p.register_file.HL == RAM["enemies"]:
            self.round["crowns"] += 1
            age = self("huntAge")
            self.points["crowns"] += 300 if age < 3 else 200 if age < 6 else 100

    def blast(self):
        if not self("noLoot"):
            self.points["chains"] += self("blastChain")*10

    def complete(self):
        if self.goal.startswith("S"):
            assert self.round["active"] == self.limit*60
        else:
            assert self.round["crowns" if self.goal.startswith("H") else "kills"] == self.limit
        self.points["waves"] += 500
        if self("bout") in RECOVERY[self.stage-1] and self.hearts < 4:
            self.hearts += 1
            self.round["healed"] += 1

    def finish(self):
        assert len(self.history) == len(self.plan)
        assert bool(self("wasHit")) == bool(self.hits)
        if self.goal.startswith("B"):
            assert self("bossDown") and 2 <= self("bossPrize") <= 9
            self.points["boss"] += self("bossPrize")*500
        self.points["stage"] += 1000
        self.points["hearts"] += self.hearts*100
        self.points["flawless"] += 500 if not self.hits else 0

    def verify(self):
        expected = sum(self.points.values())
        assert live(self.c, 1)[0] == expected, (self.stage, self.goal, self.points, live(self.c, 1))


class Duel:
    """Sample the first playable frame of each boss attempt."""
    def __init__(self, c):
        self.c = c
        self.error = None
        self.starts = []
        self.fighting = False
        observe(c, self, {"input_update": self.frame})

    def frame(self):
        live_boss = field(self.c, 1, "mode") == 1 and field(self.c, 1, "boss") > 0
        if live_boss and not self.fighting:
            m = self.c.m
            self.starts.append((bytes(m[RAM["waveVars"]:RAM["endVars"]]),
                                bytes(m[RAM["tour"]:RAM["tourEnd"]]),
                                bytes(m[RAM["enemies"]:RAM["boss"]+8])))
        self.fighting = live_boss


def boss_retries(image, stage):
    """Die repeatedly, inspect Upgrades, then deliberately change powers."""
    with boot(image, court_save(60000, (2, 0, 0), 1, stage-1)) as c:
        def read(name):
            return field(c, 1, name)

        c.picker(1)
        c.map(1)
        original = c.ram()
        duel = Duel(c)
        # Equalize the map launch with the recording's Next action.
        c.tap("a", 13)
        steps = court_steps(stage)
        launch = next(steps), next(steps)
        assert launch == ((3, ["a"]), (5, []))
        for count, keys in steps:
            c.step(count, *keys)
            if read("boss"):
                break
        assert read("savedDuel") == 1 and read("boss")
        for attempt in range(3):
            c.step(1800)
            if duel.error is not None:
                raise duel.error
            assert len(duel.starts) == attempt+1 and duel.starts[0] == duel.starts[-1]
            assert read("mode") == 3 and c.ram() == original
            loss_card(c, 1)
            if attempt == 2:
                break
            if attempt:
                c.tap("start")
                c.tap("b")
            c.tap("a")
            assert read("savedDuel") == 1 and read("boss")

        # A purchase for the bench leaves the original retry available.
        c.tap("start")
        c.tap("down")
        c.tap("a")
        c.tap("b")
        assert read("savedDuel")
        loss_card(c, 1)
        c.tap("start")
        c.tap("down")
        assert card_row(c, 5).strip() == b"SWAP LOSES RETRY"
        c.tap("start")
        c.tap("b")
        assert not read("savedDuel")
        loss_card(c, 1)
        c.tap("a")
        assert read("bout") == 1 and not read("favor") and read("mongo") == 1


def run(image):
    with boot(image) as c:
        c.picker(0)
        court(c)
        earned = c.ram()
        wave_replay(c)
    court_choices(image)
    upgrade_awards(image)
    for stage in (3, 6, 9):
        boss_retries(image, stage)
    with boot(image) as c:
        report = Audit(c)
        c.picker(0)
        court(c)
        if report.error is not None:
            raise report.error
        assert c.ram() == earned
        assert report.offers == list(range(4, 10))
        assert len(report.stages) == 9
        assert sum(len(row["encounters"]) for row in report.stages) == 37
        return report.stages


if __name__ == "__main__":
    rom = Path(sys.argv[1]) if len(sys.argv) > 1 else ROM
    image = rom.read_bytes()
    assert image == ROM.read_bytes()
    stages = run(image)
    out = ROM.parent / "court.json"
    out.write_text(json.dumps(dict(sha256=sha256(image).hexdigest(), stages=stages), indent=2)+"\n")
    for stage in stages:
        ticks = sum(w["counts"]["active"]+w["counts"]["break"] for w in stage["encounters"])
        print(stage["stage"], ticks, sum(stage["points"].values()), "points")
    print("34 waves, 6 Royal Favors, 3 duels and retries, records, replay, equipment and awards passed.")
