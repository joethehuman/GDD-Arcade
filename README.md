# Goddamnit Donut Arcade

A private Game Boy Color collection for Jessie. The three games share a launcher, a dedication and original project artwork.

| Game | Scope | Guide | Build |
| --- | --- | --- | --- |
| Princess Puddle Jumper | 9 stages and 27 gates | [Stages](crossing/Boards.md) | `make crossing` |
| Magic Missile Mayhem | 9 stages and 18 rooms | [Stage pairs](magic/README.md#nine-stages) | `make magic` |
| Royal Court Chaos | 9 stages, 34 waves and 3 bosses | [Stages](survival/Waves.md) | `make survival` |

**Handheld review · Full-stage retries.** Finish all three rescues, both rooms or every wave and boss in one attempt. Losing the last heart ends the attempt. Press A to start that stage again with three hearts and zero points. Retries are unlimited. The picker starts on Puddle, followed by Magic and Court. See the [gameplay reference](docs/Gameplay.md) for the integrated rules and the [player guide](arcade/Menu-review.md) for all 18 trophies. The earlier RC1 download and its hardware checklist describe the December 13 cartridge.

The [arcade interface guide](arcade/Interface.md) covers shared colors, typography, layout and controls. Run `make -j1 check-colors` to check the collection’s rendered menu and HUD colors.

**Grand Champion.** The first clear that completes all 27 stages offers [the ending](arcade/Menu-review.md#grand-champion). Press Start on the earned Grand Champion card to watch again. Already completed saves work immediately.

**Nine stages per game.** Magic pairs its 18 rooms in order. The first room carries its score into the second and restores one heart, up to three. Finishing both rooms posts a single stage score. See [retries and older saves](docs/Nine-stages.md).

**Three hearts.** Every stage starts with three whole hearts. The HUD keeps the controls and live counts in place. In Puddle every missed crossing starts over at the bottom dock with a full clock. Completed rescues and their points stay with you for the attempt. Court can drop a heart while you are hurt. Magic gives nearby seals a little more room to connect. See the [player guide](arcade/Menu-review.md) for retries and the [balance notes](docs/Three-hearts.md) for the stage changes and checks.

**Court waves · December 18, 2026.** Royal Court Chaos has [34 waves and three bosses](survival/Waves.md) across the nine map stops. Follow the clock, target or crown. Between waves, collect crystals and watch for heart recovery. From Loading Dock onward, choose one free Royal Favor per stage. After a boss loss, A returns to Wave 1. Earn the favor again after Wave 2. The [player guide](arcade/Menu-review.md#royal-court-chaos) covers powers and scoring.

**Court upgrades · December 18, 2026.** Press **Start → Down → A** during play for the current stage on its map. **Select** goes to games. **B** steps back in menus and opens the map from a result. Press **Start** on a Court map or result to spend points earned from your total best score. Equip one power for all stages, then press **B** to return. The [player guide](arcade/Menu-review.md) covers scores, upgrades and trophies.

Everyone shares one automatic save. Each game adds up its best scores by stage. The first visit to each map starts at the latest open stage. Each map then remembers its own cursor until power-off.

**Challenge review · December 17, 2026.** Local gameplay commit `c74e2eb` builds the 512 KiB collection with SHA-256 `796c8eff19a50ef3a419265a362c5fecd7d596cffdb86d7bdf057512f11a3020`. The [player guide](arcade/Menu-review.md) covers the new stage rules, retries and permanent unlocks. See the [review notes](docs/Challenge-review.md) for difficulty comparisons and the remaining handheld checks. The private keyboard player and booklet live in `Review/Challenge Review/` in the outer project. The [earlier playtest](docs/Playtest-plan.md) and [sprite glossary](docs/Sprite-glossary.md) remain available.

**[v1.0-rc1 · Private release candidate](https://github.com/joethehuman/GDD-Arcade/releases/tag/v1.0-rc1)** is the approved Batch 4 collection from `2e8bd24`. The tag remains frozen for physical testing on the ModRetro Chromatic. The three games share one 512 KiB color-only ROM with MBC5 and 8 KiB of battery-backed RAM.

[Release notes](docs/Release-v1.0-rc1.md) · [Hardware checklist](docs/Hardware-checklist.md) · [Player guide](arcade/Menu-review.md) · [Roadmap and build history](docs/Roadmap.md)

## Play the earlier candidate

Download the `.gbc` and matching `.sha256` from the private release. Keep their filenames and run `shasum -a 256 -c goddamnit-donut-arcade-v1.0-rc1_*.sha256` in the download folder. For offline play, download and open the self-contained HTML preview. Use the arrow keys, **Z** for A, **X** for B, **Enter** for Start and **P** for Select. Use **Power cycle** to hear the opening from the beginning. The preview has separate, local test data.

RC1 has 36 stages, B for trophies at the title and flags for unfinished boards. From RC2 onward, use Select for trophies at the title or picker. Puddle saves on the third gate. The 27th verified stage clear offers the ending.

## Build and verify

Tested with RGBDS 1.0.4, Aseprite 1.3.18.6-dev, Python 3.13.12, Pillow 12.3.0, NumPy 2.5.5 and PyBoy 2.7.0. Run from the source root. Set `RGBDS` to the tools directory with its trailing slash, `ASEPRITE` to the executable and `PYTHON` to the interpreter. On Joe’s Mac the following setup works from the primary checkout and linked worktrees.

```sh
main_checkout=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
export RGBDS="$main_checkout/build/toolchain/rgbds-1.0.4/"
export ASEPRITE="/Applications/Aseprite.app/Contents/MacOS/aseprite"
export PYTHON="$HOME/Library/Application Support/modretro-chromatic/toolchain/.local/pyboy-venv/bin/python"
```

Build serially. On macOS Aseprite batch export needs a logged-in desktop session. Parallel exports can stall. The collection is `build/arcade/arcade.gbc`. Direct builds are development tools. Only the collection contains the launcher and automatic profile.

```sh
make -j1 arcade magic survival crossing arcade-report arcade-inventory
make -j1 check-menus check-court check-ending check-colors
"$PYTHON" crossing/timing.py
"$PYTHON" crossing/check_party.py
"$PYTHON" crossing/check_rides.py
"$PYTHON" crossing/visibility.py build/arcade/arcade.gbc
```

The report checks header, mapper, checksums, bank ownership and memory budgets. The inventory verifies all 72 editable masters in this revision. The controller route uses disposable data to exercise opening, records, 27 stages, 18 rooms, 27 gates, 18 trophies, powers, restarts, fresh saves and recovery. The visibility check compares rendered moving edges against their contact tables.

### Reproduce from committed sources

Use the archive procedure below with this review commit. The 512 KiB collection SHA-256 is `5b8345a8d99be5a2f6f83380c080d25dfe0bbb0efe86668659766da660f39369`. Check retries with `make -j1 check-menus check-court` and `"$PYTHON" crossing/check_rides.py`. See the [handheld checks](docs/Roadmap.md#full-stage-retries).

For Dock Return at `fa06e61`, the collection SHA-256 is `872f3adcbe2f23997917ea36c747032ecee3ebea0dfb3a846b2075a83cbb85c2`. To compare existing Puddle art and collisions, run `"$PYTHON" crossing/visibility.py build/arcade/arcade.gbc path/to/RC2.5.gbc --rc25`.

For RC2.5 at `a071e2d`, use the archive procedure below with the candidate commit and compare the collection against SHA-256 `b6a490412a5ab1a7a225b2c77db3620b4639d877d7caa81a63675d4af4c5d86d`. The [Puddle checks](crossing/README.md#build-and-test) cover the revised starts, temporary decks and HUD.

The integrated RC2 collection has SHA-256 `3789e41490e5eb22c1c6ff78221b4553d5aa1f6b20d17d1765fe53ee430514f0`. For an independent build use the archive procedure below with the RC2 commit in place of the RC1 tag and compare against this digest. Start with an empty build directory. If Aseprite aborts in macOS application registration, verify the logged-in desktop session and retry the serial build in a fresh extraction.

The Grand Champion review builds a 512 KiB collection with SHA-256 `c9a2f23b8df45c3dea3a4ddbe243130e6f1d3f62fec00623bf509e32c232a12b`. Run `make -j1 check-ending check-colors arcade-report` for the final results, ending, replay and interface checks.

For the Court waves review, the 512 KiB collection has SHA-256 `c0a51cf616f55df82da443f8979753cdec80fbd39f01d96de198be8c20019b14`. Run `make -j1 check-court` for the focused campaign, scoring and retry checks. The preceding shared loss screen at `4b67691` has SHA-256 `67d44ea6bb3778099e8a9d24462cb1c44847f5b4f99eaedc324ea9e1d9739e56`. The earlier upgrade review has SHA-256 `6332b70c624c8e82e968aae6be5daa3eda7bd850db86f24a404b7d9597802d7a`. The preceding menu update at `15a8398` has SHA-256 `cfc899d4210b0e2fd74f7015a2780c8ce7ff58d1dd2f9fc74a10c0053d7b330f`. For the December 17 review, use `c74e2eb` and its playtest hash above. For the original 61-master release, with its tag available locally, the following commands export only the committed source into an empty directory and check the resulting ROM against the approved SHA-256. This preserves existing builds and the toolchain under `build/`. If using GitHub’s source archive, run the build above from an empty extraction and check the same digest.

```sh
(
  set -eu
  mkdir -p build
  out=$(mktemp -d "$PWD/build/rc1.XXXXXX")
  git rev-parse 'v1.0-rc1^{commit}'
  git archive --format=tar -o "$out/source.tar" v1.0-rc1
  tar -xf "$out/source.tar" -C "$out"
  unset PYTHONPATH
  make -C "$out" -j1 arcade magic survival crossing arcade-report arcade-inventory
  cd "$out"
  printf '%s  %s\n' 42c77e23cd68fe1760bad8ad743edfb5bb69452cf2f4277616fcdd4ac21e8612 build/arcade/arcade.gbc | shasum -a 256 -c -
)
```

[Technical guide](arcade/README.md) · [Art direction](arcade/Art%20direction.md) · [Editable assets](arcade/Masters.md) · [Credits](CREDITS.md) · [License](LICENSE)

The shared input and sound routines come from the original Valkir Dungeon project by Equipo Espajoda. Keep upstream credits intact.
