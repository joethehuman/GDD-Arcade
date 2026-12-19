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
                         editor, powers, result, TOTALS, upgrade_awards, upgrade_map,
                         wave_replay, wave_start)
from check_profiles import SKILL, SYM, encode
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
            "cast.ready": self.cast,
            "contact.hurt": self.hit,
            "rewardFoe": self.kill,
            "pickup": self.collect,
            "drop.offer": self.offer,
            "collectHeart": self.heal,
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
        self.offered = None
        self.hearts = 3
        self.crystals = 0
        self.refill = None
        self.history = []
        self.stages.append(dict(stage=self.stage, encounters=self.history, points=self.points))
        self.last = None
        self.previous = None
        self.frozen = 0

    def frame(self):
        if self.refill is not None:
            assert self("novaWait") == self.refill
            if self.crystals % 6 == 0:
                assert self("fireWait") == 0 and self("surge")
            self.refill = None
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
        assert self("heart") == self.hearts <= 3
        assert self.c.m[0, 0x9800:0x9803] == [26]*self.hearts + [27]*(3-self.hearts)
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
                assert self("boss") == self.limit and not self("bossDown")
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
            hud = bytes(self.c.m[0x9800:0x9814])
            assert hud[4:7] == f"{n}/{self('boutCount')}".encode()
            assert hud[9:].startswith((b"SURVIVE", b"DEFEAT", b"HUNT")[self("objective")])
            assert hud[17:19].replace(b"\0", b" ") == f"{remaining:2}".encode(), hud
            if self.goal.startswith("S"):
                assert hud[19] == ord("S")
            if self.goal.startswith("H"):
                assert hud[15] == 61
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

    def offer(self):
        assert self.hearts < 3 and not self("heartSlot") and not self.round["drops"]
        self.round["drops"] += 1
        self.offered = self.round
        if self.goal.startswith("B"):
            assert self.stage in (6, 9)
        else:
            budget = 1 if self.stage <= 3 else (self("bout")+1)//2
            assert self("heartOffers") <= budget

    def heal(self):
        # Walking and collecting continue through the following break.
        # A scheduled recovery may have topped up the last heart first.
        assert self.offered["drops"] == 1 and self("wasHit")
        assert not self.offered["pickups"]
        self.hearts = min(3, self.hearts+1)
        self.offered["pickups"] += 1

    def cast(self):
        # The cooldown loaded by a real shot. An empty field, three shots
        # in flight or a sixth crystal can change the time to the next one.
        interval = (20, 14, 10 if self.goal.startswith("B") else 12)[self("rapid")]
        if self("surge"):
            interval //= 2
            self.round["surge_casts"] += 1
        assert self.c.p.register_file.A == interval
        self.round["casts"] += 1

    def collect(self):
        assert self("xp") == self.crystals % 6
        self.crystals += 1
        self.refill = max(0, self("novaWait")-12) if self.crystals % 6 else 0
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
        if self("bout") in RECOVERY[self.stage-1] and self.hearts < 3:
            self.hearts += 1
            self.round["healed"] += 1

    def finish(self):
        assert len(self.history) == len(self.plan)
        assert bool(self("wasHit")) == bool(self.hits)
        if self.goal.startswith("B"):
            assert self("bossDown") and 2 <= self("bossPrize") <= 9
            self.points["boss"] += self("bossPrize")*500
        self.points["stage"] += 1100
        self.points["hearts"] += self.hearts*100
        self.points["flawless"] += 500 if not self.hits else 0

    def verify(self):
        expected = sum(self.points.values())
        assert live(self.c, 1)[0] == expected, (self.stage, self.goal, self.points, live(self.c, 1))


class Bites:
    """Check each companion's first available target before damage changes the pack."""
    def __init__(self, c):
        self.c = c
        self.error = None
        self.seen = set()
        observe(c, self, {"bites.start": self.aim, "bites.ordinary": self.strike,
                          "bites.skip": self.done})

    def aim(self):
        def read(key):
            return field(self.c, 1, key)

        self.expected = None
        m = self.c.m
        pal = RAM["pals"] + read("source")
        x, y = m[pal:pal+2]
        if x >= 160 or not 12 <= y < 132:
            return
        moved = (read("px"), read("py")) != (read("lastX"), read("lastY"))
        cooling = False
        for addr in range(RAM["enemies"], RAM["boss"]+8, 8):
            if not m[addr]:
                continue
            dx, dy = abs(x-m[addr+1]), abs(y-m[addr+2])
            distance = max(dx, dy) + min(dx, dy)//2
            if addr == RAM["boss"]:
                if distance > 13:
                    continue
            elif distance > 8:
                if distance > 11:
                    continue
                if not moved:
                    self.seen.add("wall" if read("moveDir") else "idle")
                    continue
                self.seen.add("moving")
            if m[addr+6]:
                cooling = True
                continue
            if cooling:
                self.seen.add("second target")
            self.expected = addr
            break

    def strike(self):
        addr = self.c.p.register_file.HL
        assert addr == self.expected and self.c.m[addr+6] == 16
        self.seen.add("twin" if field(self.c, 1, "source") else "mongo")
        self.expected = None

    def done(self):
        assert self.expected is None


def mongo_reach(image):
    # A diagonal into the wall, a turn through the pack, then stop.
    for rank, stage in ((1, 9), (2, 7)):
        with boot(image, court_save(60000, (0, rank, 0), 2, stage-1)) as c:
            c.picker(1)
            c.map(1)
            c.launch()
            audit = Bites(c)
            c.step(80)
            c.step(135, "left", "up")
            c.step(40, "right")
            c.step(55, "down")
            c.step(130)
            c.step(30, "right", "up")
            if audit.error is not None:
                raise audit.error
            assert {"moving", "idle", "mongo"} <= audit.seen
            if rank == 1:
                assert "wall" in audit.seen and "twin" not in audit.seen
            else:
                assert {"twin", "second target"} <= audit.seen


def boss_retries(image, stage):
    """Lose a real duel. A must recreate the first wave of this map stop."""
    with boot(image, court_save(60000, (2, 0, 0), 1, stage-1)) as c:
        def read(name):
            return field(c, 1, name)

        def resources():
            # Compare the same tick of two openings, including enemies, drops,
            # charges, shots, temporary bonuses and the scheduled wave data.
            return tuple(bytes(c.m[RAM[first]:RAM[first]+size]) for first, size in (
                ("enemies", 15*8), ("drops", 32*4), ("waveVars", RAM["endVars"]-RAM["waveVars"]),
                ("tour", RAM["tourEnd"]-RAM["tour"])))

        c.picker(1)
        c.map(1)
        original = c.ram()
        c.tap("a", 13)
        wave_start(c)
        fresh = resources()
        steps = list(court_steps(stage))
        assert steps[:2] == [(3, ["a"]), (5, [])]
        for count, keys in steps[2:]:
            c.step(count, *keys)
            if read("boss"):
                break
        assert read("boss") and read("objective") == 3 and live(c, 1)[0] > 0
        assert bool(read("favor")) == (stage >= 4)
        c.tap("start", 7)
        assert read("mode") == 5
        fight = resources()
        c.tap("down", 5)
        c.tap("down", 5)
        c.tap("a", 7)
        assert card_row(c, 13)[7:].strip() == b"6 SHOTS/SEC"
        c.tap("b", 5)
        assert resources() == fight
        c.tap("b", 5)
        c.step(1800)
        assert read("mode") == 3 and read("heart") == 0 and c.ram() == original
        loss_card(c, 1)
        c.shot(f"boss-{stage}-loss")
        if stage == 3:
            # The editor always shows normal balance information, even on
            # an active purchase or a switch. B returns to the same loss.
            c.tap("start")
            editor(c, (2, 0, 0), 1)
            c.tap("down")
            c.tap("a")
            editor(c, (2, 1, 0), 1)
            c.tap("start")
            editor(c, (2, 1, 0), 2)
            c.tap("a")
            editor(c, (2, 2, 0), 2)
            c.tap("b")
            loss_card(c, 1)
            purchased = c.copies(1)
            c.step(28, "a")
            wave_start(c)
            assert powers(c) == (0, 2, 0) and read("bout") == 1
            assert c.ram() == purchased
        else:
            if stage == 6:
                c.tap("start")
                editor(c, (2, 0, 0), 1)
                c.tap("b")
                loss_card(c, 1)
            c.tap("a", 5)
            wave_start(c)
            assert read("mode") == 1 and read("time") == 7 and read("restTicks") == 71
            assert resources() == fresh and powers(c) == (2, 0, 0) and c.ram() == original
            c.shot(f"boss-{stage}-retry")
            # No second attempt at the duel alone. Play the whole stage,
            # pick another favor and earn the original clear score exactly.
            for count, keys in steps[2:]:
                c.step(count, *keys)
            c.step(48)
            assert read("favor") and c["sArena"] == stage
            score = TOTALS[stage-1] - TOTALS[stage-2]
            result(c, 1, score, score, 60000+score)
            return
    with boot(image, purchased) as c:
        c.picker(1)
        c.map(1, stage)
        c.launch()
        wave_start(c)
        assert powers(c) == (0, 2, 0) and c.ram() == purchased


def heart_expiry(image):
    """Miss one heart in Last Call. Let the mirrored floor show through again."""
    with boot(image, court_save(60000, (2, 0, 0), 1, 7)) as c:
        c.picker(1)
        c.map(1)
        c.launch()
        c.step(7)
        c.step(84, "left", "up")
        slot = field(c, 1, "heartSlot")
        assert slot and field(c, 1, "heart") == 2
        cell = int.from_bytes(c.m[RAM["heartCell"]:RAM["heartCell"]+2], "big")
        life = RAM["drops"]+slot
        assert c.m[life] == 240 and (c.m[0, cell], c.m[1, cell]) == (26, 4)
        # Clear the next pack from the corner without collecting the heart.
        c.step(110, "left", "up")
        c.step(3, "left", "up", "b")
        c.step(365, "left", "up")
        assert c.m[life] == 1 and (c.m[0, cell], c.m[1, cell]) == (26, 4)
        c.step(1, "left", "up")
        assert not field(c, 1, "heartSlot") and field(c, 1, "heart") == 2
        for bank, key in enumerate(("floorMap", "floorColors")):
            assert c.m[bank, cell] == c.m[RAM[key]+cell-0x9800]
        assert field(c, 1, "waveHeart") == field(c, 1, "heartOffers") == 1


def velvet_rope(image):
    """A former 3/4 finish is still short of the award. A prior 4/4 keeps it."""
    for record, display in enumerate((0, 1, 2, 2, 3)):
        ram = court_save(20000, clears=3)
        payload = ram[512:592]
        payload[SKILL+1] = record
        ram[512:595] = ram[640:723] = encode(payload)
        with boot(image, ram) as c:
            assert c.m[SYM["sSkill"]+4] == display
            assert c.m[SYM["sMedals"]+13] == (record == 4)
            assert c.profile(1)[SKILL+1] == record and c.ram() == ram


def run(image):
    mongo_reach(image)
    heart_expiry(image)
    velvet_rope(image)
    with boot(image) as c:
        c.picker(0)
        court(c)
        earned = c.ram()
        wave_replay(c)
    court_choices(image)
    upgrade_map(image)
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
        final = report.stages[-1]["encounters"]
        assert final[-1]["counts"]["pickups"] and any(w["counts"]["pickups"] for w in final[:-1])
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
    print("34 waves, 6 Royal Favors, 3 duels and Wave 1 retries, records, replay, equipment and awards passed.")
