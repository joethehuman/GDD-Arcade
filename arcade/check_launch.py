"""Test Select on every launch frame with earned scores already in the menu.

Run after make check-arcade. The single recorded input stream replays from
power-on without any emulator state files or memory writes.
"""
from contextlib import closing
from hashlib import sha256
from itertools import product
import json
from check import Pad, ROM, OUT, MENU, GAMES, VARS


def earn(p, game):
    p.choose(game)
    commands = json.loads((OUT/(game.name+"-inputs.json")).read_text())
    for i, (n,keys) in enumerate(commands):
        p.step(n - (0 if i else game.shorten), *keys)
        if p.packed(VARS[game][game.best]):
            break
    else:
        raise AssertionError((game.name, "no early score"))
    p.leave(game)
    assert int(p.digits(game)) > 0


def verify_menu(p, original, choice):
    assert p.menu("Ready") and p.menu("Game") == 0 and p.menu("Choice") == choice
    assert bytes(p.m[MENU["hArcadeBest"]:MENU["hArcadeBest"]+9]) == original
    for i,game in enumerate(GAMES):
        points = int(original[3*i:3*i+3][::-1].hex()) * 10
        assert int(p.digits(game)) == points
    assert p.m[0xff40] == 0x91 and not (p.m[0xff4d] & 128)
    assert not any(p.m[0xfe00:0xfea0]) and not (p.m[0xff26] & 15)
    assert not any(p.m[0xc000:0xcf00]) and not any(p.m[0xd000:0xdfff])
    p.bank(7)


def run():
    report = dict(sha256=sha256(ROM.read_bytes()).hexdigest(), games={}, chords={})
    with closing(Pad(ROM)) as p:
        p.step(443)
        for game in GAMES:
            earn(p, game)
        original = bytes(p.m[MENU["hArcadeBest"]:MENU["hArcadeBest"]+9])
        report["scores"] = [int(p.digits(g)) for g in GAMES]
        for game in GAMES:
            count = 0
            p.step(3, "down")
            p.step(40)  # allow the menu click to finish
            verify_menu(p, original, game.number)
            # Select wins on the very poll that would confirm. A held
            # button surviving the chord must not launch on release.
            chords = 0
            for button,lead,tail in product(("a","start"), (0,2), (0,3)):
                if lead:
                    p.step(lead,"select")
                p.step(1,button,"select")
                if tail:
                    p.step(tail,button)
                p.step(35)
                try:
                    verify_menu(p,original,game.number)
                except AssertionError as exc:
                    raise AssertionError((game.name, button, "chord", lead, tail)) from exc
                chords += 1
            report["chords"][game.name] = chords
            for button,delay,duration in product(("a","start"), range(-1,12), (1,3,6)):
                p.step(4,button)
                if delay < 0:
                    p.step(duration,button,"select")
                else:
                    p.step(1+delay)
                    assert p.menu("Game") == game.number
                    p.step(duration,"select")
                p.step(35)
                try:
                    verify_menu(p,original,game.number)
                except AssertionError as exc:
                    raise AssertionError((game.name, button, delay, duration)) from exc
                count += 1
            report["games"][game.name] = count
        report["frames"] = p.g.frame_count
        (OUT/"launch-inputs.json").write_text(json.dumps(p.record)+"\n")
    report["inputs_sha256"] = sha256((OUT/"launch-inputs.json").read_bytes()).hexdigest()
    (OUT/"launch.json").write_text(json.dumps(report, indent=2)+"\n")
    print(report)


if __name__ == "__main__":
    run()
