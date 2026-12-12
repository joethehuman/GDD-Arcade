"""Run the independent game routes through the map UI, then power cycle."""
from pathlib import Path
import json
import tempfile
from pyboy import PyBoy
from check_routes import magic, crossing, FAST_CAST

ROM = Path("build/arcade/arcade.gbc")
OUT = ROM.parent / "selector"
OUT.mkdir(exist_ok=True)


def boot():
    global p, m
    p = PyBoy(str(cart), window="null", sound_emulated=True, log_level="ERROR")
    p.set_emulation_speed(0)
    m = p.memory
    step(300)


def step(n):
    p.tick(n, True, True)


def press(button, wait=24):
    p.button_press(button)
    step(4)
    p.button_release(button)
    step(wait)


def shot(name):
    p.screen.image.save(OUT / (name + ".png"))


def slots():
    return [m[0xff90 + i*16] for i in range(3)]


def exercise():
    boot()
    shot("title")
    press("a", 35)
    assert slots() == [0, 0, 0]
    routes = [magic({2,5,7,10,11,13,16,17}),
              (json.loads(Path("survival/fast-cast.json").read_text()), FAST_CAST),
              crossing()]
    for i, (commands, expected) in enumerate(routes):
        if i:
            press("down")
        press("a")
        press("right")
        assert m[0xffc1] == 1, "locked stage selectable"
        p.button_press("a")
        step(6)
        p.button_release("a")
        held = set()
        for j, (length, keys) in enumerate(commands):
            for key in held - set(keys):
                p.button_release(key)
            for key in set(keys) - held:
                p.button_press(key)
            held = set(keys)
            step(length if j else length-64)
            stage = slots()[i]
            if (i, stage) in ((0, 13), (1, 4), (2, 4), (1, 2)) and (i, stage) not in snapshots:
                snapshot((i, stage))
            if i == 2 and m[0xc0af] == 1 and "gate" not in snapshots:
                snapshot("gate")
        assert slots()[i] == 255
        press("select", 36)
        addr = 0x9800 + (5 + i*3)*32 + 12
        assert int(bytes(m[addr:addr+7])) == expected[-1]
    press("select")
    assert m[0xffc5] == 36 and m[0xffd0] == 9
    shot("all")
    p.stop()
    boot()
    press("b")
    assert slots() == [255]*3
    press("b")
    press("a")
    assert slots() == [255]*3
    p.stop()

    # Compose one mid-campaign save from three unmodified channel records.
    data = snapshots[0,13][:64]+snapshots[1,4][64:128]+snapshots[2,4][128:]
    ram.write_bytes(data)
    boot()
    press("a")
    assert slots() == [13,4,4]
    shot("picker")
    press("select")
    shot("awards")
    press("b", 36)
    press("a")
    shot("map")
    press("left")
    press("a",90)
    assert m[0xc172] == 11 and m[0xffc0] == 1
    press("select",40)
    p.stop()
    assert ram.read_bytes() == data, "replay changed SRAM"
    boot()
    press("a")
    for i, (addr, length) in enumerate(((0xc176,3),(0xd310,10),(0xc0ab,3))):
        if i:
            press("down")
        press("a")
        slot = 0xff94 + 16*i
        entry = m[slot:slot+length]
        press("a",75)
        assert m[addr:addr+length] == entry
        press("select",40)
    p.stop()
    ram.write_bytes(snapshots[1,2])
    boot()
    press("a")
    press("down")
    press("a")
    press("a",75)
    assert m[0xd302] == 2
    press("a",55)
    assert m[0xd310] == 1
    p.stop()
    ram.write_bytes(snapshots["gate"])
    boot()
    press("a")
    press("up")
    press("a")
    bits = m[0xffb7]
    press("a",75)
    assert m[0xc0af] == 1 and m[0xc0ae] == bits
    p.stop()
    # Simulate an incomplete write on the latest of two alternate copies.
    broken = bytearray(data)
    newest = 32 if broken[32] == 13 else 0
    broken[newest+18] = 0
    ram.write_bytes(broken)
    boot()
    press("a")
    assert slots() == [12,4,4]
    p.stop()


def snapshot(key):
    # Enable the SRAM read window between input chunks, then close it.
    m[0] = 10
    snapshots[key] = bytes(m[0xa000:0xc000])
    m[0] = 0


with tempfile.TemporaryDirectory() as tmp:
    cart = Path(tmp) / "menus.gbc"
    cart.write_bytes(ROM.read_bytes())
    ram = Path(str(cart) + ".ram")
    snapshots = {}
    exercise()
    print("36 stages / 9 awards / reboot / replay isolation / pending upgrade / gate / recovery passed")
