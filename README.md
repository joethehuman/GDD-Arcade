# Goddamnit Donut Arcade

I made three Game Boy Color games for Jessie. Rescue friends in *Princess Puddle Jumper*, trap mobs in *Magic Missile Mayhem* and defend the crown in *Royal Court Chaos*. One save keeps all 27 stages, 18 trophies and your Court upgrades together.

An unofficial fan collection inspired by Matt Dinniman’s *Dungeon Crawler Carl*.

## [Christmas 2026 edition · v1.0.1](https://github.com/joethehuman/GDD-Arcade/releases/tag/v1.0.1)

**[Download the game and manual](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/goddamnit-donut-arcade-v1.0.1.zip)** · [Read the illustrated manual](docs/Goddamnit-Donut-Arcade-Manual.pdf) (32 pages) · [Download PDF](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/Goddamnit-Donut-Arcade-Manual.pdf)

The game is free. Unzip the download and open `Play.html` in a browser, or open the `.gbc` file in a Game Boy Color emulator. You can also play on compatible hardware such as the ModRetro Chromatic.

[Offline player](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/goddamnit-donut-arcade-v1.0.1-offline.html) · [Cartridge ROM](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/goddamnit-donut-arcade-v1.0.1.gbc) · [Editable source](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/goddamnit-donut-arcade-v1.0.1-source.zip) · [Checksums](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/SHA256SUMS.txt) · [Licenses and credits](https://github.com/joethehuman/GDD-Arcade/releases/download/v1.0.1/LICENSES.txt)

Use Space to start the offline player. The arrows move, Z confirms, X goes back, Enter pauses and P acts as Select. The manual has a sprite guide and the story behind the three games.

The [original cartridge tag](https://github.com/joethehuman/GDD-Arcade/tree/v1.0.0) preserves the Christmas code. The v1.0.1 source adds the manual, license and updated build instructions. Both versions build the same ROM, byte for byte. [RC1](https://github.com/joethehuman/GDD-Arcade/releases/tag/v1.0-rc1) is an earlier test build.

[Build the Christmas cartridge](#reproduce-from-committed-sources) to get `build/arcade/arcade.gbc`. The collection is 524,288 bytes with MBC5 and 8 KiB of battery-backed RAM. Its SHA-256 is `8524999435911923d008bd1dc9027d69f1850b2fc9dd7cc34271b2d57abb8b31`.

[Handheld checklist and handoff](docs/Roadmap.md#final-handheld-acceptance) · [Court prices and saves](docs/Court-economy.md) · [Gameplay](docs/Gameplay.md) · [Packaging handoff](docs/007-integration.md#packaging-handoff) · [Controls, trophies and saves](arcade/Menu-review.md)

## Play

| Picker order | One stage | Guides |
| --- | --- | --- |
| Princess Puddle Jumper | Rescue Carl, Mongo and Donut through three different gates. | [Controls](crossing/README.md) · [9 stages, 27 gates](crossing/Boards.md) |
| Magic Missile Mayhem | Clear both rooms. Keep the first room’s score and regain one heart up to three. | [9 stages, 18 rooms](magic/README.md#nine-stages) |
| Royal Court Chaos | Clear every wave and any boss. Keep your permanent powers and earn a fresh Royal Favor on stages 4–9. | [Upgrades](survival/README.md) · [9 stages, 33 waves and 4 bosses](survival/Waves.md) · [Book 5 review](survival/Book5.md) |

Press **A** or **Start** at the dedication and title. Release between presses. Choose with the D-pad and play with **A**. **Start** pauses, **Start → Down → A** opens the stage map and **Select** returns to Games. On the title or picker, **Select** opens trophies.

Each attempt starts with **three hearts and zero stage points**. Pause preserves the attempt. A last-heart loss ends it. Press **A** to retry from 0/3 rescues, Room 1 or Wave 1, even after losing a boss fight. Retries are unlimited. Leaving, restarting or powering off also ends the attempt.

One automatic save keeps unlocks, best clears, trophies and Court purchases and equipment. A game’s total adds its best scores by stage. [Older Magic records](docs/Nine-stages.md#bringing-an-earlier-save-forward) retain credit for an unmatched room. Clear all 27 stages to earn Grand Champion and see the ending and credits. The nine skill trophies are optional. Press **Start** on the earned Grand Champion card to watch again.

## Build and verify

The production target is `make -j1 arcade`. The linked image is `build/arcade/arcade.gbc`. The three standalone targets provide practice builds and test symbols. Only the collection includes the launcher, automatic profile and ending.

The verified toolchain is RGBDS 1.0.4, Aseprite 1.3.18.6-dev, Python 3.13.12, Pillow 12.3.0, NumPy 2.5.5 and PyBoy 2.7.0. Set the following variables to the tools on your computer. The Python interpreter needs Pillow, NumPy and PyBoy. Keep the trailing slash on `RGBDS`. Run serial Aseprite batch exports in a logged-in desktop session.

```sh
export RGBDS="/path/to/rgbds-1.0.4/"
export ASEPRITE="/Applications/Aseprite.app/Contents/MacOS/aseprite"
export PYTHON="$HOME/Library/Application Support/modretro-chromatic/toolchain/.local/pyboy-venv/bin/python"
```

### Reproduce from committed sources

For the editable source ZIP, extract it into an empty directory. Set the tool paths above, then run `make -j1 arcade` in that directory. To compare the original tagged source from a Git clone, use the following commands.

From a clone containing the `v1.0.0` tag, build in a fresh directory and verify the Christmas cartridge checksum. The commands leave existing builds and saves alone.

```sh
(
  set -eu
  revision=$(git rev-parse --verify 'refs/tags/v1.0.0^{commit}')
  test "$revision" = "92999d9312dfea938d2644cb54d9c0a14c305760"
  printf 'Source %s\n' "$revision"
  mkdir -p build
  out=$(mktemp -d "$PWD/build/christmas.XXXXXX")
  git archive --format=tar -o "$out/source.tar" "$revision"
  tar -xf "$out/source.tar" -C "$out"
  unset PYTHONPATH
  cd "$out"
  make -j1 arcade magic survival crossing arcade-report arcade-inventory
  printf '%s  %s\n' 8524999435911923d008bd1dc9027d69f1850b2fc9dd7cc34271b2d57abb8b31 build/arcade/arcade.gbc | shasum -a 256 -c -
  printf 'Build directory %s\n' "$PWD"
)
```

The report checks header, mapper, bank assignments, memory and padding. The inventory checks the [editable masters](arcade/Masters.md). From the build directory printed above, choose the relevant checks for the work. Use disposable progress only.

| Check | Coverage |
| --- | --- |
| `make -j1 check-menus` | Selection, progression, scores, attempts, pause, replay, 18 trophies, previous saves, interrupted writes and cold boots |
| `make -j1 check-book5` | Mixed and cold launches of the last two stages, both Magic rooms, pauses, return to play, CPU speed and unchanged save |
| `"$PYTHON" crossing/check_palace.py` | [River Palace](crossing/River%20Palace.md), four layouts, six gate orders, the Naiad, resets, records and ending |
| `"$PYTHON" magic/check_finale.py` | [Magic Stages 8 and 9](magic/Book5.md), room lettering, both play styles, gallery animation, retry and trophy |
| `make -j1 check-court` | Wave objectives, cast timing, powers, Royal Favors, boss losses and retries |
| `make -j1 check-ending` | Each possible last game, credits, replay, button release and save failure |
| `make -j1 check-colors` | Shared colors and full-frame checks of every Mongo shop and Controls animation phase |
| `"$PYTHON" crossing/check_rides.py` | Moving and sinking platforms, warnings, gate orders and fresh attempts |

[Technical guide](arcade/README.md) · [Interface](arcade/Interface.md) · [Art direction](arcade/Art%20direction.md) · [Editable masters](arcade/Masters.md) · [Cast guide](docs/Sprite-glossary.md) · [History](docs/Roadmap.md#integration-history) · [Valkir Dungeon credits](third_party/valkir-dungeon/CREDITS.md) · [MIT license](third_party/valkir-dungeon/LICENSE)

The shared input and sound routines come from the original Valkir Dungeon project by Equipo Espajoda. Keep upstream credits intact.

## Making your own version

The game is source-available. My original contributions, including code, artwork, music and the manual, are available under [Elastic License 2.0](LICENSE) to the extent I control those rights. You can change or remove the personal dedications in your own version. Keep required notices intact and mark your changes.

See [permissions and credits](NOTICE.md) for the original artists, software licenses and limits on third-party material. No franchise rights or official endorsement are included.
