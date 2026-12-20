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
    match = re.compile(r'SECTION: \$([\da-f]+)(?:-\$[\da-f]+)? \(\$([\da-f]+) bytes?\) \["(.+)"\]')
    by_region = defaultdict(dict)
    unlinked = bytearray(DATA)
    for line in ROM.with_suffix(".map").read_text().splitlines():
        heading = re.match(r'^(ROM0|ROMX|WRAM0|WRAMX|HRAM) bank #(\d+):', line)
        if heading:
            area, bank = heading.groups()
            if area == "WRAMX":
                assert int(bank) == 1, "add ownership and clearing for extra working banks"
            region = int(bank) if area.startswith("ROM") else area
        entry = match.search(line)
        if entry:
            address, size, name = entry.groups()
            assert name not in by_region[region]
            size = int(size, 16)
            by_region[region][name] = size
            if isinstance(region, int):
                start = region * PAGE + int(address, 16) % PAGE
                assert start + size <= (region + 1) * PAGE <= len(DATA)
                unlinked[start:start+size] = b"\xff" * size
    assert unlinked.count(255) == len(DATA), "unexpected data outside linker sections"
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
    assert DATA[0x143] == 0xc0 and DATA[0x147] == 0x1b and DATA[0x149] == 2
    assert DATA[0x14d] == (-25-sum(DATA[0x134:0x14d])) % 256
    assert int.from_bytes(DATA[0x14e:0x150], "big") == (sum(DATA[:0x14e])+sum(DATA[0x150:])) % 65536
    areas, addr = sections(), symbols()
    banks = {}
    for n in range(len(DATA)//PAGE):
        used = sum(areas[n].values())
        banks[n] = dict(sections=areas[n], linked=used, free=PAGE-used)
    fixed = banks[0]["linked"]
    linked = sum(b["linked"] for b in banks.values())
    owners = dict(menu=(0, 7, 13, 14, 15, 28, 29, 30, 31), magic=(1, 4, *range(8, 12)),
                  survival=(2, 5, 12), crossing=(3, 6, *range(16, 28)))
    modules = {}
    for name, numbers in owners.items():
        used = [n for n in numbers if n in banks and banks[n]["linked"]]
        modules[name] = dict(rom=sum(banks[n]["linked"] for n in used), banks=used)
        for n in used:
            assert "owner" not in banks[n]
            banks[n]["owner"] = name
    assert all("owner" in b or not b["linked"] for b in banks.values()), "assign new banks to owners"
    assert sum(item["rom"] for item in modules.values()) == linked
    # Magic and Crossing both have a private wOAM at the base of WRAM0.
    modules["magic"].update(ram(addr, [(0xc000, 160), ("wActors", "wAttemptEnd"),
                                       ("wRows", "wRowsEnd"), ("wRoomBuffer", "wRoomBufferEnd")]))
    modules["survival"].update(ram(addr, [
        ("shadow", 160), ("enemies", "boss"), ("boss", 8), ("traffic", 160), ("lines", 160),
        ("drops", 128), ("edits", 192), ("floorMap", 576), ("floorColors", 576), ("cardMap", 576)]))
    # Include the last gate, precision and clean-run counters.
    modules["crossing"].update(ram(addr, [
        (0xc000, "wClean"), ("wClean", 1),
        ("wGates", "wLanes"), ("wLanes", 64), ("wMap", "wAttrs"), ("wAttrs", 576),
        ("wContacts", "wColors"), ("wColors", 40), ("wOtherContacts", "wContactsEnd")]))
    modules["survival"]["wramx1_data"] = sum(
        areas["WRAMX"][key] for key in ("Card colors", "Runtime", "Court encounters"))
    assert max(m.get("wram0_span", 0) for m in modules.values()) == areas["WRAM0"]["Game work"]
    map_bytes = addr["MenuAttrs"] - addr["MenuMap"]
    assert map_bytes == 18 * 32
    # Tile patterns are overwritten as scenes change. Report peak live slots,
    # not a sum over mutually exclusive scenes. Count the full transferred map
    # rows, including the horizontal padding outside the visible 20 columns.
    pages = ("Dedication", "Title", "Menu", "Spires", "Court", "Regatta", "Gallery", "Prize",
             "Champion", "Credits")
    openings = {key: (addr[key+"End"]-addr[key+"Tiles"])//16 for key in pages}
    modules["menu"]["scene_tiles"] = openings
    # Each Magic room packs two map planes, background colors and local
    # patterns. The transfer buffer is reused for the latter in 1 KiB pieces.
    common_magic = addr["Background.end"] - addr["Background"]
    prefix_bytes = addr["wRoomBufferEnd"] - addr["wRoomBuffer"]
    assert prefix_bytes == 2 * map_bytes + 64 and common_magic == 2048
    # Boot GDMA sources must be aligned. The Court call stub stays
    # immediately above the attribute plane, also during a launch.
    assert all(addr[label] % 16 == 0 for label in
               ("CrownMap", "CrownAttrs", "Background", "Objects", "tiles", "actors", "Covers"))
    assert addr["courtArt"] == addr["cardColors"] + map_bytes == 0xd240
    assert 0 < addr["courtStubEnd"] - addr["courtStub"] <= 16
    assert addr["courtHunt"] == addr["courtArt"] + 16
    assert 0 < addr["huntStubEnd"] - addr["huntStub"] <= 16
    assert addr["courtHunt"] + 16 <= addr["allVars"]
    assert addr["grounds"] % 16 == 0 and addr["loadGrounds"]-addr["grounds"] == 112*16
    rooms = {}
    for n in range(20):
        key = f"Map{n}"
        if key not in addr:
            break
        length = addr[key+".end"] - addr[key] - prefix_bytes
        assert length % 16 == 0 and 0 < length <= 2048
        assert length == Path(f"build/magic/stage{n}.2bpp").stat().st_size
        rooms[n+1] = (common_magic + length) // 16
    assert rooms
    modules["magic"]["room_bg_slots"] = rooms
    boards = {}
    common = (addr["CoversEnd"] - addr["Covers"]) // 16
    # Crossing keeps IDs 0..95 for common tiles and streams the board
    # into 96..255. Exclude the unused common gap from free local slots.
    base = 96
    for n in range(1, 13):
        prefix = f"Board{n}"
        if prefix+"Patterns" not in addr:
            break
        cells = [(addr[prefix+s+"End"] - addr[prefix+s])//16 for s in ("Patterns", "Scenery")]
        assert 0 <= cells[0] <= 256 - base and 0 <= cells[1] <= 256
        boards[n] = dict(common=common, extra=cells[0], scenery=cells[1],
                         live_slots=[common+cells[0], cells[1]],
                         tile_span=[base+cells[0], cells[1]])
    assert boards and common <= base
    modules["crossing"]["boards"] = boards
    modules["crossing"]["transfer_capacity"] = [256-base, 256]
    crossing = tuple(max(b["tile_span"][i] for b in boards.values())*16 for i in (0, 1))
    survival_bg = addr["tilesEnd"]-addr["tiles"]
    if "DockFrames" in addr:
        # The dock updates the door patterns in place starting at $8800.
        assert survival_bg >= 2048 + 10*16
    # Results live above the unsigned tiles on the two signed BG
    # pages. The last fourteen tiles in bank 1 stream trophy names.
    card_letters = areas[13]["Card lettering"]
    card_strips = addr["CardStripsEnd"] - addr["CardStrips"]
    assert card_letters == 128*16 and card_strips == 114*16
    alternate = addr["MagicTypeEnd"] - addr["MagicType"]
    assert addr["CardVariants"] % 16 == 0 and addr["CardStrips"] - addr["CardVariants"] == 3*12*16
    assert alternate % 16 == 0 and 36 + alternate//16 + 12 <= 96
    assert addr["ResultWordsEnd"] - addr["ResultWords"] == 18*14*16
    assert addr["sCard"] == 0xd700 and addr["sCardInk"] == addr["sCard"]+map_bytes
    assert addr["sCard"]+areas["WRAMX"]["Result display"] <= 0xdc00
    for name, patterns, maps in (
        ("menu", (max(openings.values())*16,)*2, 2),
        ("magic", (max(rooms.values())*16, addr["Objects.end"]-addr["Objects"]), 2),
        ("survival", (survival_bg, addr["actorsEnd"]-addr["actors"]), 2),
        ("crossing", crossing, 2),
    ):
        assert all(n % 16 == 0 and n <= 4096 for n in patterns)
        modules[name]["card_tiles"] = [128, 114+14]
        signed = 128*16  # resident from cold boot, including menu pages
        span = [n + signed + maps*map_bytes for n in patterns]
        assert max(span) <= 8192
        modules[name].update(tiles=[n//16 for n in patterns], vram=span,
                             remaining_slots=[(4096-n)//16 for n in patterns])
    memory = {}
    for group, cap in (("WRAM0", 4096), ("WRAMX", 4096), ("HRAM", 127)):
        used = sum(areas[group].values())
        memory[group] = dict(sections=areas[group], linked=used, free=cap-used)
    assert [addr[k] for k in ("sMagic", "sArena", "sRiver")] == [0xd400, 0xd500, 0xd600]
    assert addr["endVars"] <= addr["sMagic"] and areas["WRAMX"]["Player records"] == 768
    memory["other_wram_banks"] = 6 * 4096
    # Bank 0 only. The first 256 bytes are unused.
    memory["battery_ram"] = dict(capacity=8192, reserved=256, slots=6, slot_bytes=128,
                                 payload_bytes=80, crc_and_marker=3,
                                 unread_stars=18*3, unallocated=8192-1024-18*3)
    return dict(sha256=sha256(DATA).hexdigest(), rom_size=len(DATA), linked=linked, fixed=fixed,
                fixed_free_after_vector_reserve=PAGE-fixed-256,
                free_on_4MiB=CAP-linked, unlinked_bytes_verified_ff=True,
                switchable=linked-fixed, padding=len(DATA)-linked, cartridge_reserve=CAP-len(DATA),
                modules=modules, banks=banks, memory=memory)


if __name__ == "__main__":
    report = measure()
    (BASE / "resources.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
