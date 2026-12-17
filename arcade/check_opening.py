"""Listen for the pickup and 16-bar loop on the linked collection.
Exercise the menu handoff and return using only disposable memory.
"""
from hashlib import sha256
from io import BytesIO
from pyboy import PyBoy
from check_profiles import ROM, SYM


def opening(image, skip=None):
    p = PyBoy(BytesIO(image), window="null", log_level="ERROR", sound_emulated=True)
    p.set_emulation_speed(0)
    try:
        beats, active, cues = [], [], []
        m = p.memory
        previous = 0
        for f in range(1, 2080 if not skip else 300):
            if f == 92 and skip:
                p.button_press(skip)
            if f == 160 and skip:
                p.button_release(skip)
            p.tick(1, True, True)
            if f < 80:
                continue
            assert len(p.screen.image.getcolors()) > 1
            at = m[SYM["hMusicStep"]] + 256 * m[SYM["hMusicStep"]+1]
            if at != previous and at > SYM["TitleMusic"]:
                beats.append((f, at))
            previous = at
            if p.sound.ndarray.any():
                (active if beats else cues).append(f)
        assert cues and active and not m[SYM["hArcadeReady"]]
        assert beats[0][0] < 110 if skip else beats[0][0] > 200
        if not skip:
            assert [a for _, a in beats[:129]] == [
                SYM["TitleMusic"] + 4 * (i % 128 + 1) for i in range(129)]
            assert beats[128][0] - beats[0][0] == 1792
            assert max(b-a for a, b in zip(active, active[1:])) < 45
        # A held skip cannot double as Play. Press again and let the
        # confirmation die out. The picker should be silent until input.
        p.button("a", 4)
        p.tick(62, True, True)
        assert m[SYM["hArcadeReady"]] and not (m[0xff26] & 15)
        p.button("b", 2)
        p.tick(20, True, True)
        assert not m[SYM["hArcadeReady"]] and p.sound.ndarray.any()
        return len(beats)
    finally:
        p.stop(save=False)


if __name__ == "__main__":
    image = ROM.read_bytes()
    print(sha256(image).hexdigest(), [opening(image, k) for k in (None, "a", "start")])
