# Arcade interface guide

Use these roles for every screen in the three-game cartridge. Start from the closest existing screen. Reuse its lettering, alignments, controls and palette assignments. The shared loss screen is the original color reference.

## Choose a role

[art/interface.py](../art/interface.py) owns the source colors. Import a named value or palette row from there. These are the resulting cartridge words and the RGB values seen in PyBoy. Other displays may expand the five-bit channels differently.

| Source | RGB555 | PyBoy | Meaning |
| --- | --- | --- | --- |
| `UI_GOLD` | `$377F` | `#F8D868` | Enabled key face, heading, selected answer, new best, earned bonus, NEW |
| `UI_ICE` | `$77EF` | `#78F8E8` | Stage name, objective count, TOTAL and its value, progress, balance, EARNED |
| `UI_RED` | `$41DF` | `#F87080` | Loss, danger, failed save, restart question, last three seconds |
| `UI_CREAM` | `$67DF` | `#F8F0C8` | Ordinary type, action verb, score, stored best, unselected option |
| `UI_MUTED` | `$5E73` | `#9898B8` | Unavailable key, LOCKED, secondary caption |
| `UI_NIGHT` | `$1022` | `#100820` | Card and HUD ground, including gaps |
| `UI_RULE` | `$28E7` | `#383850` | Fine rules on cards |
| `UI_SELECTED` | `$2CA7` | `#382858` | Selected game backing |
| `UI_AMBER` | `$223A` | `#D08840` | Gold shadow and cursor edge |
| `UI_LILAC` | `$7E9B` | `#D8A0F8` | Court's Nova meter and label |

Keep color paired with a second cue. Use the pointer for focus, a star or check for achievement state, words for warnings and the hollow cooldown shape while recharging. Moving off RESUME leaves the B shortcut gold. Dim a disabled key, keep its verb legible. Keep examples in explanatory copy distinct from available controls.

Preserve deliberate shading in two-tone digits, the ghost, ornaments, key details, empty progress tracks and pressed states. Portraits, badges, trophies, scenery, map paths, actors and effects have their own palettes. Keep the dedication and ending inscription intact. A new shade needs a distinct purpose. Record that purpose here and define reusable colors in the source above.

## Use the existing grid

The visible screen is 160 × 144 pixels, or 20 × 18 cells of 8 × 8. Rows and columns below start at zero. Hardware map stride is 32 cells. The usual left and right text margins are one cell. Use the existing [5 × 7 lettering](lettering.py), its narrow variant for long captions and the 3 × 5 face for small legends. Use the current button shapes and keep the shorter key names inside the faces.

| Screen | Reference and anchors |
| --- | --- |
| [Picker](menu.py) | Show Puddle, Magic and Court at rows 2, 6 and 10 with their own badges and progress tracks. Puddle is the cold-boot selection. Row 14 holds totals, news or a warning. |
| [Stage map](routes.py) | Title over the illustrated path. Row 12 pairs the gold stage number on the left with the ice name aligned right. Row 14 holds scope, best, balance or warning. |
| [Court upgrades](scorecards.asm) | Row 1 pairs the heading with the spendable balance. Row 3 shows the next mark or save warning. Row 5 names the equipped power. Under the row 7 headings use rows 8, 10 and 12 for power, current level and next price. Pair an affordable ice price with the enabled A key. Leave the price blank at MAX. Row 14 previews the highlighted power. In the five-cell illustration at columns 1–5, show Mongo once for LV1 and three times for MAX, including the LV1 purchase preview. Use the same gold crest at all eight stops. The Controls illustration sits one row higher and shows the equipped level. |
| [Pause and loss](scorecards.asm) | Heading at row 1. Pause uses the current Magic room or the Court or Puddle stage name on row 4 and the normal score line on row 6. Keep the existing wide-score fallback. Preserve the pointer, B shortcut and portrait space. |
| [Magic room break](scorecards.asm) | Row 1 identifies the cleared room. Rows 4–10 show its name, score, bonus and recovery. Rows 12–13 identify the next room. Reserve the full result card for a finished stage. |
| [Clear](scorecards.asm) | Pair STAGE and TOTAL on row 4 with two-row digits below. Row 8 carries record status. Preserve the bonus and trophy space. On Stage 9, row 16 reads A Games, B Map, Start Replay or Upgrades. The first verified collection finish replaces Games with Ending. |
| [Trophies](trophies.py) | Use picker order for game-specific goals and skill rows. Keep the shelf grid, state line, detail art and inscriptions. Switching shelf or case must keep labels and icons in sync. On the earned Grand Champion card, Start Ending sits above the usual Browse or Next row. |
| [Grand Champion](ending.py) | Set the heading in nine-pixel gold capitals. Keep the stage count in ice and the full title portrait at (56, 32). Set the last line of the joke in gold. A Credits stays on row 16. |
| [Credits](ending.py) | Keep the two-line wordmark, ARCADE, the balcony scene, the mixed-case inscription in cream and THE END. Use a single A key at the lower right. |

Most pages put actions on row 16. Keep Start, Select, A and B in their existing order for each screen. Preserve the existing release guards. Both ending pages wait for neutral input before advancing. Follow the [player guide](Menu-review.md) for navigation.

### During play

Keep the same three heart tiles at the far left of row 0 in all games. Spend one whole heart per hit. Keep action labels and counts in fixed positions. Show impending danger on the playfield through motion, sound, lights and silhouettes.

| Game | Row 0 | Controls and meters |
| --- | --- | --- |
| Puddle | Hearts, gold stage number, ice gate fraction and score | Row 17 shows A Up, B Down and the clock. A rescue briefly shows who made it and the points earned. |
| Magic | Hearts, stage or combo, ice room fraction, clock and score | Row 17 has A Jump, B Trap and foes left. |
| Court | Hearts, gold wave fraction, cream objective and ice count. A gold crown marks a hunt. Boss name and health replace the wave during a duel. | Row 17 has Dash, Nova, the chain, Surge and six crystal sockets. The intermission shows awards and the next wave. |

## Apply colors in code

- **Launcher.** Use `Page` and `Canvas`. The shared `UI_MENU` row pairs `button()` at ink 2 with `text()` at ink 3. Each 8 × 8 cell has one palette. When composing a different row, reuse the same named values. Keep painted plates and dynamic labels separate.
- **Cards.** In [scorecards.asm](scorecards.asm), use `PAPER` for body, `HONEY` for gold, `ICE` for information and `BLUSH` for red. For example, `CENTER 10,BLUSH,"RESTART STAGE?"` leaves the choice below it free to use gold. Use `ActionText` for full-size keys and `ResultFooter` for packed strips. The latter uses `UI_ACTIONS` so gold keys and cream verbs can share a cell. Disabled strips use `PAPER`.
- **HUDs.** [Magic](../magic/art.py) and [Court](../survival/assets.py) reuse the common rows. The Magic ledge markers and storm share the gold and warning rows. [Puddle](../crossing/main.asm) restores the lane colors during the gate wall and prepares the control colors during the dock. Keep BG1–3 for the wall and BG0/3/4 for the dock. The footer uses BG6 for keys and text, BG5 for the gold timer and BG7 for warnings. During the footer, restore BG0 and BG4 for the next header. Only BG6 still needs changing at VBlank.

| Card roles in order | PAPER | HONEY | ICE | BLUSH | ACTIONS |
| --- | ---: | ---: | ---: | ---: | ---: |
| Magic BG slot | 0 | 1 | 3 | 2 | 7 |
| Court BG slot | 3 | 5 | 6 | 4 | 7 |
| Puddle BG slot | 3 | 5 | 6 | 4 | 0 |

On a loss, show the stage and where the attempt ended. A Retry restarts the whole stage. Use the same prompt at a boss. Keep the slot table in `CardFrame` in sync with the games. Magic and Court temporarily lend BG7 to the footer and restore lighting or Nova on return. Puddle borrows BG3–6 on cards and keeps the full next board in memory until play. Check the first frame after pause, retry and advance whenever a palette changes hands.

## Check a change

Run `make -j1 check-colors arcade-report` in the [project environment](../README.md#build-and-verify). [check_colors.py](check_colors.py) reads rendered pixels on disposable cartridges, including failed saves. For a new screen add a small region covering the relevant text or control and its backing. Compare the entire frame at native size, including any wrap, held-button or disabled state. For color-only work, compare against the same input and frame on the prior build. Check the actual handheld before final color approval.
