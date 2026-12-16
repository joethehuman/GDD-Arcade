"""Observe the Loading Dock’s warnings, alternate inputs and busy lines.

Run after make survival. Reaches wave four through controller input and
deliberately loses the wave to test recovery. No state edits or jump codes.
"""

from check import BUILD, ROM, CLEAR, Game, PLAY, NEXT, CHOOSE, WON, DEAD, check_oam, sweep
from hashlib import sha256
from itertools import combinations_with_replacement
import json


class Crowd(Game):
    def __init__(self):
        super().__init__(ROM)
        self.monitor = False
        self.peaks = {}
        self.last = None
        self.changes = []
        self.lastPose = None
        self.hatches = (BUILD / "hatches.bin").read_bytes()

    def step(self, frames=1, keys=(), render=False):
        if not self.monitor:
            return super().step(frames, keys, render)
        for _ in range(frames):
            super().step(1, keys, True)
            if self("mode") != PLAY or self.mem[0xff40] != 0x93:
                self.last = None
                continue
            if self.last is not None:
                assert (self("logicTick") - self.last) % 256 == 1, self.frame
            self.last = self("logicTick")
            group = self("wave")+1, self("mongo")
            peaks = self.peaks.setdefault(f"wave{group[0]}_mongo{group[1]}", [0, 0, 0, 0])
            oam = self.mem[0xfe00:0xfea0]
            count, line = check_oam(oam, False)
            ly = self("lastLine")
            assert ly < 144, (self.frame, ly)
            # The clockwork echo shares numbers with the Keeper, in the other bank.
            mongo = sum(1 for y, tile, flags in zip(oam[::4], oam[2::4], oam[3::4])
                        if y and (tile in (142, 143) if flags & 8 else tile in (63, 64)))
            peaks[:] = [max(old, new) for old, new in zip(peaks, (count, line, ly, mongo))]
            if group[0] != 4:
                continue
            pose = self("dockLast")
            assert pose < 6
            assert not self.mem[0xff4f] & 1
            assert bytes(self.mem[0x8800:0x88a0]) == self.hatches[160*pose:160*pose+160], self.frame
            if pose != self.lastPose:
                self.changes.append((self.frame, pose))
                self.lastPose = pose


def enter(g, first, second):
    g.play(0, 1430)
    g.choose(first)
    g.monitor = isinstance(g, Crowd)
    sweep(g, 5)
    assert g("mode") == CHOOSE
    g.choose(second)
    sweep(g, 9 if first == second == 2 else 5)
    assert g("mode") == NEXT
    g.step(32)
    g.step(2, "a")
    g.step(3)
    assert g("mode") == PLAY and g("wave") == 3 and g("heart") == 4


def pressure():
    results = {}
    for first, second in combinations_with_replacement(range(3), 2):
        with Game(ROM) as g:
            enter(g, first, second)
            checkpoint = tuple(g.decimal(n) for n in ("score", "stars"))
            powers = [g(n) for n in ("rapid", "mongo", "impact")]
            report = {}
            for route in ("idle", "stationary_nova", "square40", "vertical"):
                toward_top = False
                for t in range(0, 1330, 5):
                    if g("mode") != PLAY:
                        break
                    keys = ""
                    if route == "stationary_nova" and t > 50 and not g("novaWait"):
                        keys = "b"
                    if route == "square40":
                        keys = ("right", "down", "left", "up")[(t//40)%4]
                    if route == "vertical":
                        if g("py") <= 28:
                            toward_top = False
                        elif g("py") >= 116:
                            toward_top = True
                        keys = "up" if toward_top else "down"
                    g.step(5, keys)
                g.step(4)
                report[route] = {"hp": g("heart"), "tick_sample": t,
                                 "wave_points": (g.decimal("score")-checkpoint[0])*10}
                if route == "vertical":
                    break
                assert g("mode") == DEAD, (first, second, route)
                high = g.decimal("best")
                g.step(2, "a")
                g.step(3)
                assert (g("mode"), g("wave"), g("heart")) == (PLAY, 3, 4)
                assert checkpoint == tuple(g.decimal(n) for n in ("score", "stars"))
                assert powers == [g(n) for n in ("rapid", "mongo", "impact")]
                assert g.decimal("best") == high
            results[f"{first}{second}"] = report
    return results


def timing():
    evidence = BUILD / "dock"
    evidence.mkdir(exist_ok=True)
    with Crowd() as g:
        g.monitor = True
        snapshots = {4180: "next", 4263: "opening", 4574: "warning",
                     4620: "turn", 4670: "return", 4694: "surge",
                     4750: "vent", 4776: "guards", 5099: "crowd", 5580: "result"}
        for n, keys in CLEAR:
            for _ in range(n):
                g.step(1, keys)
                if g.frame in snapshots:
                    g.gb.screen.image.save(evidence / (snapshots[g.frame]+".png"))
        turns = []
        for i, (frame, pose) in enumerate(g.changes):
            if pose in (0, 2) and i and g.changes[i-1][1] == (3 if pose == 0 else 1):
                turns.append(frame)
                assert (frame-48, 3 if pose == 0 else 1) in g.changes
        assert len(turns) == 3
        assert all(b-a == 360 for a, b in zip(turns, turns[1:]))
        assert all((frame+120, 4+int(i % 2 == 0)) in g.changes for i,frame in enumerate(turns))
        output = {"turns": turns, "poses": g.changes, "replay_peaks": g.peaks}
    with Crowd() as g:
        enter(g, 1, 1)
        sweep(g, 5)
        assert g("mode") in (WON, CHOOSE)
        assert g.peaks["wave4_mongo2"][3] == 2
        output["twin_peaks"] = g.peaks
    return output


if __name__ == "__main__":
    output = {"sha256": sha256(ROM.read_bytes()).hexdigest(),
              "peaks": ["objects", "on_one_line", "last_ly", "visible_mongo"]}
    output.update(timing())
    output["pressure"] = pressure()
    (BUILD / "dock.json").write_text(json.dumps(output, indent=2)+"\n")
    print("Loading Dock passed, including hatch VRAM, 18 retries and twin Mongo")
    print(output["turns"], output["twin_peaks"])
