"""Account for the actual linked CGB cartridge. Run make arcade-report."""
from collections import defaultdict
from hashlib import sha256
from pathlib import Path
import json
import re

BASE = Path("build/arcade")
CAP = 4 * 1024 * 1024
PAGE = 16384
ROM = BASE / "arcade.gbc"
DATA = ROM.read_bytes()


def sections():
    match = re.compile(r'SECTION: \$[\da-f]+-\$[\da-f]+ \(\$([\da-f]+) bytes\) \["(.+)"\]')
    by_region = defaultdict(dict)
    for line in ROM.with_suffix(".map").read_text().splitlines():
        heading = re.match(r'^(ROM0|ROMX|WRAM0|WRAMX|HRAM) bank #(\d+):', line)
        if heading:
            area, bank = heading.groups()
            region = int(bank) if area.startswith("ROM") else area
        entry = match.search(line)
        if entry:
            size, name = entry.groups()
            assert name not in by_region[region]
            by_region[region][name] = int(size, 16)
    return by_region


def symbols():
    found = defaultdict(list)
    for line in ROM.with_suffix(".sym").read_text().splitlines():
        if line and not line.startswith(";"):
            address, name = line.split()
            found[name].append(int(address.split(":")[1], 16))
    return {name: values[0] for name, values in found.items() if len(values) == 1}


def ram(address, layout):
    # Names come from the actual link. Lengths without a named end reflect
    # the game declarations, e.g. 160-byte OAM, 18*32 map and 8 lane slots.
    regions = []
    for first, limit in layout:
        lo = address[first] if isinstance(first, str) else first
        end = lo + limit if isinstance(limit, int) else address[limit]
        assert 0xc000 <= lo < end <= 0xcf00
        assert not regions or regions[-1][1] <= lo
        regions.append((lo, end))
    used = sum(end-lo for lo, end in regions)
    span = regions[-1][1]-0xc000
    return dict(wram0_data=used, wram0_span=span, wram0_alignment=span-used)


def measure():
    assert len(DATA) == (32768 << DATA[0x148]) <= CAP
    assert DATA[0x143] == 0xc0 and DATA[0x147] == 0x19 and DATA[0x149] == 0
    assert DATA[0x14d] == (-25-sum(DATA[0x134:0x14d])) % 256
    assert int.from_bytes(DATA[0x14e:0x150], "big") == (sum(DATA[:0x14e])+sum(DATA[0x150:])) % 65536
    areas, addr = sections(), symbols()
    banks = {}
    for n in range(len(DATA)//PAGE):
        used = sum(areas[n].values())
        banks[n] = dict(sections=areas[n], linked=used, free=PAGE-used)
    fixed = banks[0]["linked"]
    linked = sum(b["linked"] for b in banks.values())
    owners = dict(menu=(0, 7), magic=(1, 4), survival=(2, 5), crossing=(3, 6))
    assert set(banks) == {n for pair in owners.values() for n in pair}, "assign new banks to owners"
    modules = {name: dict(rom=sum(banks[n]["linked"] for n in numbers)) for name, numbers in owners.items()}
    assert sum(item["rom"] for item in modules.values()) == linked
    # Magic and Crossing both have a private wOAM at the base of WRAM0.
    modules["magic"].update(ram(addr, [(0xc000, 160), ("wActors", "wAttemptEnd")]))
    modules["survival"].update(ram(addr, [
        ("shadow", 160), ("enemies", "boss"), ("boss", 8), ("traffic", 160), ("lines", 160),
        ("drops", 128), ("edits", 192), ("floorMap", 576), ("floorColors", 576), ("cardMap", 576)]))
    modules["crossing"].update(ram(addr, [
        (0xc000, "wAliveEnd"), ("wGates", "wLanes"), ("wLanes", 64), ("wMap", "wAttrs"), ("wAttrs", 576)]))
    modules["survival"]["wramx1_data"] = areas["WRAMX"]["Card colors"] + areas["WRAMX"]["Runtime"]
    assert max(m.get("wram0_span", 0) for m in modules.values()) == areas["WRAM0"]["Game work"]
    map_bytes = addr["MenuAttributes"] - addr["MenuMap"]
    assert map_bytes == 18 * 32
    for name, patterns, maps in (
        ("menu", (addr["MenuMap"]-addr["MenuTiles"], 0), 1),
        ("magic", (addr["Background.end"]-addr["Background"], addr["Objects.end"]-addr["Objects"]), 2),
        ("survival", (addr["tilesEnd"]-addr["tiles"], addr["actorsEnd"]-addr["actors"]), 2),
        ("crossing", (addr["CoversEnd"]-addr["Covers"], addr["SceneryEnd"]-addr["Scenery"]), 1),
    ):
        assert all(n % 16 == 0 and n <= 4096 for n in patterns)
        modules[name].update(tiles=[n//16 for n in patterns], vram=[n+maps*map_bytes for n in patterns])
    memory = {}
    for group, cap in (("WRAM0", 4096), ("WRAMX", 4096), ("HRAM", 127)):
        used = sum(areas[group].values())
        memory[group] = dict(sections=areas[group], linked=used, free=cap-used)
    memory["other_wram_banks"] = 6 * 4096
    return dict(sha256=sha256(DATA).hexdigest(), rom_size=len(DATA), linked=linked, fixed=fixed,
                switchable=linked-fixed, padding=len(DATA)-linked, cartridge_reserve=CAP-len(DATA),
                modules=modules, banks=banks, memory=memory)


if __name__ == "__main__":
    report = measure()
    (BASE / "resources.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
