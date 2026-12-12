"""Artificial numeric boundary probes, separate from all legitimate clears.

Prime score and best only. Real pickups, gates, attacks and menu transitions
must perform the award, comparison, display, store and restore.
"""
from contextlib import closing
from hashlib import sha256
import json
from check import ROM, OUT, GAMES, MENU, VARS, Pad, tape


def packed(points):
    assert 0 <= points <= 9_999_990 and points % 10 == 0
    return bytes.fromhex(f"{points // 10:06}")[::-1]


def number(p, addr):
    return int(bytes(p.m[addr:addr + 3])[::-1].hex()) * 10


def assert_menu(p, records):
    for game, best in zip(GAMES, records):
        assert p.digits(game) == f"{best:07}".encode(), (game.name, best, p.digits(game))
        assert number(p, MENU["hArcadeBest"] + (game.number - 1)*3) == best


def probe(seed):
    records = [0, 0, 0]
    with closing(Pad(ROM)) as p:
        p.step(455)
        assert_menu(p, records)
        for game in GAMES:
            p.choose(game)
            symbols = VARS[game]
            start = seed[game.number - 1]
            armed = False
            done = False
            for i, (frames, keys) in enumerate(tape(game)):
                for _ in range(frames - (0 if i else game.shorten)):
                    p.step(1, *keys)
                    if not armed:
                        if not i or p.m[symbols[game.mode]] != game.play:
                            continue
                        assert not number(p, symbols[game.score])
                        for field in (game.score, game.best):
                            p.m[symbols[field]:symbols[field] + 3] = list(packed(start))
                        armed = True
                    elif number(p, symbols[game.best]) > start:
                        done = True
                        break
                if done:
                    break
            assert armed and done, game.name
            p.step(4)
            total = number(p, symbols[game.best])
            assert total == number(p, symbols[game.score])
            assert total >= 100_000 and total > start
            records[game.number-1] = total
            p.leave(game)
            assert_menu(p, records)
        p.g.screen.image.save(OUT / f"numeric-{seed[0]}.png")
        for game in reversed(GAMES):
            p.choose(game)
            p.step(36)
            sym = VARS[game]
            assert number(p, sym[game.best]) == records[game.number - 1]
            assert number(p, sym[game.score]) == 0
            p.leave(game)
            assert_menu(p, records)
    return records


if __name__ == "__main__":
    runs = []
    for initial in ([99_990] * 3, [1_234_560, 5_678_900, 9_999_980]):
        runs.append(dict(seeded=initial, earned_and_restored=probe(initial)))
    result = dict(sha256=sha256(ROM.read_bytes()).hexdigest(), fixture="Prime only current and best scores", runs=runs)
    print(result)
    (OUT / "record-probes.json").write_text(json.dumps(result, indent=2) + "\n")
