"""Generate an editable master index from the same native files Aseprite opens.

make arcade-inventory
python arcade/inventory.py /path/to/aseprite --write-update
The second command refreshes the tracked index after an intentional art change.
"""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from urllib.parse import quote

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build/arcade"
INDEX = ROOT / "arcade/Masters.md"


def sources():
    shared = [Path(f"art/{stem}.aseprite") for stem in ("Dedication", "Title", "Dungeon-Tiles")]
    shared.extend([Path("arcade/Channel-Badges.aseprite"), Path("arcade/Princess-Donut.aseprite")])
    yield "Cartridge and shared cast", "Art%20direction.md", shared
    for name, folder in (("Magic Platformer", "magic"), ("Arcade Survival", "survival"),
                         ("Dungeon Crossing", "crossing")):
        masters = (ROOT / folder / "art").glob("*.aseprite")
        yield name, f"../{folder}/Art.md", sorted(p.relative_to(ROOT) for p in masters)


def extract(editor, source, tmp):
    with TemporaryDirectory(dir=tmp) as d:
        meta = Path(d) / "info.json"
        subprocess.run([editor, "-b", str(ROOT / source), "--list-layers", "--list-tags",
                        "--data", str(meta), "--format", "json-array"], timeout=45, check=True)
        data = json.loads(meta.read_text())
    frames = data["frames"]
    wh = frames[0]["sourceSize"]
    assert all(f["sourceSize"] == wh for f in frames), source
    return dict(path=str(source), sha256=sha256((ROOT / source).read_bytes()).hexdigest(),
                size=[wh["w"], wh["h"]], format=data["meta"]["format"],
                frames=len(frames), duration_ms=[f["duration"] for f in frames],
                tags=data["meta"]["frameTags"], layers=[layer["name"] for layer in data["meta"]["layers"]])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("editor")
    parser.add_argument("--write-update", action="store_true")
    opt = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    inventory, body = {}, []
    for group, art, masters in sources():
        rows = [extract(opt.editor, f, OUT) for f in masters]
        assert rows
        inventory[group] = rows
        body.extend(["", f"## {group}", "", f"[Art notes and sprite usage]({art}) · {len(rows)} masters",
                     "", "| Source | Pixels | Frames | Layers, back to front |", "| --- | ---: | ---: | --- |"])
        for item in rows:
            file = Path(item["path"])
            size = "×".join(map(str, item["size"]))
            layers = " / ".join(item["layers"]).replace("|", r"\|")
            body.append(f'| [{file.stem}](../{quote(str(file))}) | {size} | {item["frames"]} | {layers} |')
    total = sum(map(len, inventory.values()))
    doc = ["# Arcade artwork · editable masters", "",
           f"{total} native Aseprite sources. Frame counts refer to the timeline. A sheet can contain many poses within one frame. The game-specific inventories give the cell sizes, source rows, contacts and palette rules.",
           "",
           "The [shared atlas](../art/Dungeon-Tiles.aseprite) supplies the approved player art and lettering. "
           "[Shared colors](../art/royal_inks.py) map the indexed coat and crown to the display. "
           "Edit the [result numerals](scorecards.py), [menu](menu.py), [caption font](../art/interface.py) and effect grids in "
           "[Magic](../magic/art.py), [Survival](../survival/assets.py) and [Crossing](../crossing/tiles.py).",
           "",
           "Run `make arcade-inventory` to check the index and write per-file hashes, frame durations and tags to `build/arcade/masters.json`. After an intentional source change, refresh this page with [inventory.py](inventory.py)."]
    content = "\n".join(doc + body) + "\n"
    (OUT / "masters.json").write_text(json.dumps(inventory, indent=2, ensure_ascii=False) + "\n")
    if opt.write_update:
        INDEX.write_text(content)
    if INDEX.read_text() != content:
        (OUT / "Masters.md").write_text(content)
        raise SystemExit("Aseprite inventory changed. Compare build/arcade/Masters.md before updating.")
    print(f"{total} masters", {k:len(v) for k,v in inventory.items()})


if __name__ == "__main__":
    main()
