"""Check the music on cold, uninterrupted controller runs through dock timeouts."""

import hashlib

from dive_test import at_board
from playtest import BUILD, DEAD, PAUSE, PLAY, ROM, STAGES


def pair(d, name):
    ptr = d.names["w" + name]
    return int.from_bytes(bytes(d.p.memory[ptr:ptr + 2]), "little")


def check_track(stage):
    d = at_board(stage)
    try:
        base = pair(d, "Tune")
        # The loop is in bank 3. Read the actual event delays from the ROM.
        offset = base + 2 * 0x4000
        score = d.data
        delays = []
        while score[offset]:
            delays.append(score[offset])
            period = int.from_bytes(score[offset + 1:offset + 3], "little")
            assert 1000 <= period < 2048
            offset += 3
        assert len(delays) > 24 and sum(delays) > 1100
        assert sum(delays) == 24 * d["HalfBar"]
        response = pair(d, "Response") + 2 * 0x4000
        key = d.names["wHopNotes"]
        assert bytes(d.p.memory[key:key + 7]) == score[response - 7:response]
        notes = [int.from_bytes(score[a:a + 2], "little") for a in range(response, response + 48, 2)]
        assert 0 in notes and all(p == 0 or 1000 <= p < 2048 for p in notes)
        cue = d["Beat"]
        # Observe a whole cycle, including the transition back to bar one.
        d.tick(cue)
        first = pair(d, "Cursor")
        peak = mixed_peak = recovery = 0
        silent = active = answered = 0
        phase = d["ReplyPos"], d["ReplyBeat"]
        for _ in range(sum(delays)):
            # The dock clock runs before the first hop. A full phrase
            # spans one or two timeouts. Count only active music ticks.
            if d["Mode"] == DEAD:
                assert not d["Seconds"] and d["Hearts"]
                recovery = 60
                held = d["Beat"], pair(d, "Cursor"), d["ReplyPos"], d["ReplyBeat"]
                for _ in range(16):
                    assert d["Mode"] == DEAD and (d.p.memory[0xff26] & 4) == 0
                    assert held == (d["Beat"], pair(d, "Cursor"), d["ReplyPos"], d["ReplyBeat"])
                    d.tick(1)
            assert d["Mode"] == PLAY and d["Row"] == 7 and d["Bonus"] == 15
            assert d.word("Score") <= d.word("Best")
            assert base < pair(d, "Cursor") <= base + 3 * len(delays)
            assert d["Beat"] > 0
            if d.p.memory[0xff26] & 4:
                active += 1
            if d.p.memory[0xff26] & 2:
                answered += 1
            pcm = d.p.sound.ndarray
            # The final ticks add noise (envelope 7) and the timeout
            # adds a descending pulse (envelope 9) during recovery.
            level = int(abs(pcm).max())
            if recovery or d["Seconds"] <= 3:
                mixed_peak = max(mixed_peak, level)
                recovery = max(0, recovery - 1)
            else:
                peak = max(peak, level)
            silent += int(not pcm.any())
            d.tick(1)
        assert pair(d, "Cursor") == first and d.p.memory[0xff26] & 4
        assert 0 < mixed_peak <= 12 + 9
        assert 1 <= peak <= 12 and 0 < active < sum(delays) // 2 and silent > sum(delays) // 2
        assert phase == (d["ReplyPos"], d["ReplyBeat"])
        assert 0 < answered < active
        frozen = d["Beat"], pair(d, "Cursor")
        d.tick(1, "start")
        assert d["Mode"] == PAUSE and d.p.memory[0xff26] & 4 == 0
        d.tick(24)
        assert frozen == (d["Beat"], pair(d, "Cursor"))
        assert phase == (d["ReplyPos"], d["ReplyBeat"])
        assert not d.p.sound.ndarray.any()
        d.tick(1, "start")
        d.tick(120)
        assert d["Mode"] == PLAY and pair(d, "Cursor") != frozen[1]
        # Stay in the first traffic lane until impact. The miss may ring
        # out but the wave channel must release immediately.
        d.tick(2, "up")
        for _ in range(200):
            d.tick(1)
            if d["Mode"] == DEAD:
                break
        assert d["Mode"] == DEAD and d.p.memory[0xff26] & 4 == 0
        # A spare heart brings the music back automatically. Wait for
        # the final timeout before checking silence and manual retry.
        for _ in range(2 * (18 * 60 + 17)):
            if not d["Hearts"]:
                break
            d.tick(1)
        assert d["Mode"] == DEAD and not d["Hearts"]
        d.tick(120)
        assert not d.p.sound.ndarray.any()
        d.tick(1, "a")
        d.tick(d["Beat"])
        assert d["Mode"] == PLAY and d.p.memory[0xff26] & 4
        print(stage, len(delays), "events,", sum(delays), "active ticks/loop,",
              active, "lead,", answered, "response,", silent, "silent buffers,",
              "music / mixed peaks", peak, mixed_peak, "latest", d.line)
    finally:
        d.stop()


if __name__ == "__main__":
    assert (BUILD / "crossing-clear.json").exists(), "run crossing/playtest.py on this ROM first"
    print(hashlib.sha256(ROM.read_bytes()).hexdigest())
    for number in range(1, len(STAGES) + 1):
        check_track(number)
