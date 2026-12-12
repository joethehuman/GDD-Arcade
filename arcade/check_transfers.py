"""Check one-frame Select near every stage, card and boss transition.

Run after make check-arcade. A continuous cold run checks replay after each
ending in C, B, A order. The exit probes use in-memory copies of that same
emulator at a given frame, on a second machine. The continuous run never
loads a snapshot. No RAM or ROM patches. Test inputs use physical buttons.
"""
from contextlib import closing
from hashlib import sha256
from io import BytesIO
import json
from check import Pad, ROM, OUT, MENU, GAMES, VARS
from check_launch import verify_menu


def test_exit(pad, branch, game):
    checkpoint = BytesIO()
    pad.g.save_state(checkpoint)
    checkpoint.seek(0)
    branch.g.load_state(checkpoint)
    branch.held = pad.held.copy()
    branch.record.clear()
    # Tap Select from this frame with all other buttons released, including
    # the A press that may have just purchased an upgrade or a fresh start.
    branch.step(1, "select")
    branch.step(24)
    if branch.menu("Game"):
        return "missed", None
    offset = MENU["hArcadeBest"]
    before = bytearray(pad.m[offset:offset+9])
    best = VARS[game][game.best]
    pos = (game.number - 1) * 3
    before[pos:pos+3] = bytes(pad.m[best:best+3])
    got = bytes(branch.m[offset:offset+9])
    try:
        verify_menu(branch, got, game.number)
        assert not branch.g.sound.ndarray[:800].any()
    except AssertionError:
        return "restore", got.hex()
    if got != bytes(before):
        # An award which already started on this very tick may still finish.
        # Confirm independently against the uninterrupted trace.
        return "check_award", got.hex()
    return "ok", None


def play(pad, branch, game, reference):
    events = reference["states"]
    checks = set()
    for e in events[1:]:
        checks.update(range(e["frame"]-2, e["frame"]+7))
    fields = VARS[game]
    errors, changed = [], []
    pad.choose(game)
    trace = json.loads((OUT/(game.name+"-inputs.json")).read_text())
    frame = game.shorten
    for i, (n, keys) in enumerate(trace):
        for _ in range(n if i else n-game.shorten):
            frame += 1
            if frame in checks:
                state, data = test_exit(pad, branch, game)
                best = pad.packed(fields[game.best])
            pad.step(1, *keys)
            if frame not in checks or state == "ok":
                continue
            if state == "check_award":
                offset = MENU["hArcadeBest"]
                old = bytearray(pad.m[offset:offset+9])
                slot = (game.number - 1) * 3
                new = pad.packed(fields[game.best])
                old[slot:slot+3] = new.to_bytes(3, "little")
                if old.hex() == data and new > best:
                    changed.append(frame)
                    continue
            errors.append([frame,state,data])
    assert max(checks) <= frame
    assert pad.m[fields[game.mode]] == game.end
    best = pad.packed(fields[game.best])
    assert int(format(best,"x"))*10 == reference["score"]
    pad.step(5)
    pad.step(1,"a")
    # Check after the scene has settled but before auto-fire in wave one
    # can earn its first 30 points without movement.
    pad.step(15)
    assert pad.m[fields[game.stage]] == game.initial
    assert pad.m[fields[game.mode]] == (game.play if game.number == 2 else 0)
    assert pad.packed(fields[game.score]) == 0 and pad.packed(fields[game.best]) == best
    pad.leave(game)
    assert int(pad.digits(game)) == reference["score"]
    print(game.name, "probes",len(checks), "awards",len(changed), "issues", len(errors),errors[:6],flush=True)
    return dict(taps=sorted(checks), same_tick_awards=changed, issues=errors, fresh_start=True)


def main():
    report = json.loads((OUT/"checks.json").read_text())
    assert report["sha256"] == sha256(ROM.read_bytes()).hexdigest()
    result = dict(sha256=report["sha256"], games={})
    with closing(Pad(ROM)) as pad, closing(Pad(ROM)) as branch:
        pad.step(455)
        for game in reversed(GAMES):
            result["games"][game.name] = play(pad,branch,game,report[game.name])
        result["frames"] = pad.g.frame_count
        result["final_records"] = [int(pad.digits(g)) for g in GAMES]
        assert result["final_records"] == [report[g.name]["score"] for g in GAMES]
        data = (json.dumps(pad.record)+"\n").encode()
        (OUT/"replay-inputs.json").write_bytes(data)
        result["inputs_sha256"] = sha256(data).hexdigest()
    (OUT/"transfers.json").write_text(json.dumps(result,indent=2)+"\n")
    assert all(not data["issues"] for data in result["games"].values())


if __name__ == "__main__":
    main()
