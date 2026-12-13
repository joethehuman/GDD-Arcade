# Goddamnit Donut • Arcade

A private Game Boy Color collection for Jessie. The three games share a launcher, a dedication and original project artwork.

| Game | Scope | Guide | Build |
| --- | --- | --- | --- |
| Magic Missile Mayhem | 18 rooms | [Rooms](magic/Rooms.md) | `make magic` |
| Royal Court Chaos | 9 waves | [Waves](survival/Waves.md) | `make survival` |
| Princess Puddle Jumper | 9 boards and 27 gates | [Boards](crossing/Boards.md) | `make crossing` |

**Batch 2 is integrated.** The three games share [illustrated maps, 18 trophies and an automatic profile](arcade/Menu-review.md). Replay any unlocked stage. Each game total counts the best completed score for each stage once. Batch 1 records carry forward, and [older saves](arcade/Menu-review.md#older-cartridges) keep their previous cumulative high separately. See the [handoff and checkpoints](docs/Roadmap.md) before editing.

## Build and verify

The verified toolchain is RGBDS 1.0.4, Aseprite 1.3.18.6-dev, Python 3.13.12, Pillow 12.3.0, NumPy 2.5.5 and PyBoy 2.7.0. Run from the source root. These settings use the existing tools on Joe's Mac from either the primary checkout or a linked worktree. Elsewhere, set `RGBDS` to the tools directory including its trailing slash, `ASEPRITE` to the executable and `PYTHON` to the interpreter.

```sh
main_checkout=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
export RGBDS="$main_checkout/build/toolchain/rgbds-1.0.4/"
export ASEPRITE="/Applications/Aseprite.app/Contents/MacOS/aseprite"
export PYTHON="$HOME/Library/Application Support/modretro-chromatic/toolchain/.local/pyboy-venv/bin/python"
make -j1 arcade arcade-report
make check-menus
```

The collection is `build/arcade/arcade.gbc`. The report checks mapper, header, checksums, bank ownership and tile budgets. The menu checks also build the direct ROMs and exercise all 36 stages, 27 gates, 18 trophies, replay, power allocation, Restart Board and save recovery using disposable profiles. Run `make arcade-inventory` to check all 61 editable masters.

### Reproduce from committed sources

**macOS export** requires a process that can register with the desktop session, even for Aseprite's `-b` batch mode. The Batch 2 crash reports show `SIGABRT` in `_RegisterApplication` during AppKit startup. If this happens in a restricted runner, run the same CLI build in a logged-in terminal or with permission for the local batch export. Both serial and parallel builds succeeded there. No pre-generated graphics are required.

Verify the current commit in a new directory after building it above. This avoids `make clean`, which would remove the primary checkout’s `build/toolchain` if run there. The archive includes only committed files.

```sh
(
  set -e
  out=$(mktemp -d "$PWD/build/repro.XXXXXX")
  git archive --format=tar HEAD | tar -xf - -C "$out"
  make -C "$out" -j1 arcade magic survival crossing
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
