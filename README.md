# Goddamnit Donut • Arcade

A private Game Boy Color collection for Jessie. The three games share a launcher, a dedication and original project artwork.

| Game | Scope | Guide | Build |
| --- | --- | --- | --- |
| Magic Missile Mayhem | 18 rooms | [Rooms](magic/Rooms.md) | `make magic` |
| Royal Court Chaos | 9 waves | [Waves](survival/Waves.md) | `make survival` |
| Princess Puddle Jumper | 9 boards and 27 gates | [Boards](crossing/Boards.md) | `make crossing` |

**main** reproduces the original 36-stage collection. The original on-screen working names and session records remain in that release. **feature/menus-and-saves** holds the [launcher, maps, trophy room and automatic saves](arcade/Menu-review.md). Check [Roadmap](docs/Roadmap.md) before editing.

## Build and verify

Use RGBDS 1.0.4, Aseprite CLI and Python with Pillow 12.3+, NumPy and PyBoy 2.7. Set RGBDS to the bin directory with a trailing slash, ASEPRITE to the editor executable and PYTHON to the interpreter. On Joe's Mac the local review copy includes RGBDS under build/toolchain. Keep the tools outside build before running make clean.

```sh
export RGBDS="$PWD/build/toolchain/rgbds-1.0.4/"
export ASEPRITE="/Applications/Aseprite.app/Contents/MacOS/aseprite"
export PYTHON="$HOME/Library/Application Support/modretro-chromatic/toolchain/.local/pyboy-venv/bin/python"
make arcade arcade-report
make check-menus
```

Default output is `build/arcade/arcade.gbc`. [Technical guide](arcade/README.md) · [Art direction](arcade/Art%20direction.md) · [Editable assets](arcade/Masters.md) · [Credits](CREDITS.md) · [License](LICENSE)

The shared input and sound routines come from the original Valkir Dungeon project by Equipo Espajoda. Keep upstream credits intact.
