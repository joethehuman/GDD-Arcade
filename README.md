# Goddamnit Donut • Arcade

A private Game Boy Color collection for Jessie. The three games share a launcher, a dedication and original project artwork.

| Game | Scope | Guide | Build |
| --- | --- | --- | --- |
| Magic Missile Mayhem | 18 rooms | [Rooms](magic/Rooms.md) | `make magic` |
| Royal Court Chaos | 9 waves | [Waves](survival/Waves.md) | `make survival` |
| Princess Puddle Jumper | 9 boards and 27 gates | [Boards](crossing/Boards.md) | `make crossing` |

**[Batch 4 · presentation review](docs/Batch-4.md)** builds on the integrated Batch 3 collection at `8d8a5ad`. All 36 stages, the automatic profile, illustrated maps, dedication and Grand Champion message carry forward. The [player guide](arcade/Menu-review.md) covers records, powers, board checkpoints and all 18 trophies.

The three games still share one 512 KiB cartridge. Batch 1–3 records load directly. New unread stars persist separately. [Earlier saves](arcade/Menu-review.md#older-cartridges) keep cumulative highs in their original category. See the [roadmap](docs/Roadmap.md) for test scope, outstanding hardware review and approved checkpoints.

## Build and verify

The verified toolchain is RGBDS 1.0.4, Aseprite 1.3.18.6-dev, Python 3.13.12, Pillow 12.3.0, NumPy 2.5.5 and PyBoy 2.7.0. Run from the source root. These settings use the existing tools on Joe's Mac from either the primary checkout or a linked worktree. Elsewhere, set `RGBDS` to the tools directory including its trailing slash, `ASEPRITE` to the executable and `PYTHON` to the interpreter.

```sh
main_checkout=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
export RGBDS="$main_checkout/build/toolchain/rgbds-1.0.4/"
export ASEPRITE="/Applications/Aseprite.app/Contents/MacOS/aseprite"
export PYTHON="$HOME/Library/Application Support/modretro-chromatic/toolchain/.local/pyboy-venv/bin/python"
make -j1 arcade magic survival crossing arcade-report arcade-inventory
make check-menus
"$PYTHON" crossing/visibility.py build/arcade/arcade.gbc
```

The collection is `build/arcade/arcade.gbc`. The report checks mapper, header, checksums, bank ownership, RAM and tile budgets. The inventory checks all 61 Aseprite masters. The controller checks exercise 36 stages, 27 gates, 18 trophies, scorecards, powers, replay, Restart Board and save recovery using disposable data. The visibility check compares the rendered lane strips with their contact tables.

### Reproduce from committed sources

**macOS export** requires a process that can register with the desktop session, even for Aseprite's `-b` batch mode. The Batch 2 crash reports show `SIGABRT` in `_RegisterApplication` during AppKit startup. If this happens in a restricted runner, run the same CLI build in a logged-in terminal or with permission for the local batch export. Both serial and parallel builds succeeded there. No pre-generated graphics are required.

Verify the current commit in a new directory after building it above. This avoids `make clean`, which would remove the primary checkout’s `build/toolchain` if run there. The archive includes only committed files.

```sh
(
  set -e
  out=$(mktemp -d "$PWD/build/repro.XXXXXX")
  git archive --format=tar HEAD | tar -xf - -C "$out"
  make -C "$out" -j1 arcade magic survival crossing arcade-report arcade-inventory
  for rom in build/arcade/arcade.gbc "build/magic/Magic Platformer.gbc" \
             build/survival/arcade-survival.gbc build/dungeon-crossing.gbc
  do
    cmp "$rom" "$out/$rom"
  done
  shasum -a 256 "$out/build/arcade/arcade.gbc"
)
```

[Technical guide](arcade/README.md) · [Art direction](arcade/Art%20direction.md) · [Editable assets](arcade/Masters.md) · [Credits](CREDITS.md) · [License](LICENSE)

The shared input and sound routines come from the original Valkir Dungeon project by Equipo Espajoda. Keep upstream credits intact.
