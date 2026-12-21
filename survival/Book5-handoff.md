# Royal Court Chaos · Book 5 handoff

## Booklet and box

The package itself stays in the separate packaging project. These are review notes for the next combined edition. The list below covers Court only. The [reference notes](Book5.md#book-5-references) separate Book 5 details from material invented for this game.

- Keep **Royal Court Chaos** and the nine stage slots. Change “34 waves and three bosses” to **33 waves and four bosses** in the pitch, contents, counts, map captions, quick reference, boss guide and any back panel. The collection still has 27 stages and 18 trophies. Keep Grand Champion and its ending a surprise.
- Keep Stages 1–7. The first two duels are Murder Dozer in Stage 3 and The Keeper in Stage 6. Move the armored **THE CHAMPION** and its existing illustration to **8 · CHAMPIONSHIP**. **9 · HUNTING GROUNDS** ends at **VRAH**. Last Call is now the name of Wave 8.5. Retire the old six-wave Last Call and five-wave Championship lists, including Opening Act, The Swarm, Stampede, Heavy Hitters, Breakout and Final Round. Some titles recur in earlier stages. Keep those earlier appearances.
- Use a cup and checks at stop 8, a leafy stone arch at 9. Replace the old Court route even on pages showing earlier stops. The last arena has carved stone, hanging leaves, scratches and a mask. The dagger in the Hunter Killer introduction is a Book 5 nod. Gold crowns still mark the only required targets in Hunt.
- No button changes. Move in eight directions, auto-cast at the nearest foe, dash with **A** and fire Nova with **B**. **Start** pauses play or opens Upgrades from maps and results. **Select** returns to Games. **A** after loss begins Wave 1 in the same stage. A clear on 8 advances with A. On 9, A returns to Games or opens the first earned ending. B returns to the map.
- Every attempt starts with three hearts, zero stage points and empty temporary meters. The final two stages each heal one missing heart after Waves 2 and 5. Choose a fresh Royal Favor after Wave 2. Either boss may yield a heart. No boss checkpoint. Save best clears, purchases, equipped power and earned trophies.
- Boss prizes start at **4,500 / 4,500 / 6,500 / 9,500** in order. Lose 500 per expired star down to 1,000. VRAH only starts charging at the third expiration. Kill, crystal, crown, wave and stage awards stay as in the [points guide](../arcade/Menu-review.md#court-points). The [15 upgrade milestones](../docs/Court-economy.md#milestones) run from 2,000 to 112,000. Dash Blast costs 1 then 2, Mongo 2 then 3 and Fast Cast 3 then 4.
- Dozer Dodger stays on Stage 3. Bite Club requires Mongo to hurt any boss and Donut to win that same attempt. Either late boss counts on a lower-scoring replay. Velvet Rope still accepts healing to three hearts in Stage 3 or later. Crowd Control still requires five defeats in one blast and a clear. Long Live the Queen requires nine unique Court clears.

| Order | Stage 8 · Championship | Objective | Stage 9 · Hunting Grounds | Objective |
| --- | --- | --- | --- | --- |
| 1 | ROLL CALL | Survive 14 s | JUNGLE PATROL | Defeat 24 |
| 2 | THE NIGHT SHIFT | Defeat 32 | HUNTING SEASON | Survive 13 s |
| 3 | ROYAL GUARD | Hunt 4 | HUNTER KILLER | Hunt 3 |
| 4 | FEEDING FRENZY | Defeat 36 | AMBUSH | Survive 12 s |
| 5 | LAST CALL | Survive 22 s | THE LAST HUNT | Survive 16 s |
| Duel | THE CHAMPION | 88 HP | VRAH | 160 HP |

### Cast and tips

| Sprite | Recognition and copy |
| --- | --- |
| Returning cast | Keep the Goblin, Brindled Vespa, Tuskling Knight and Jikininki, the crowned Knight and runner, Mongo, his two Clockwork Triplicate copies and all three prior bosses. Keep the Champion’s crown, grille and plates. |
| Quill · [master](art/Quill.aseprite) | Original feathered dinosaur. Three hits. Turn as its orange crest folds. It springs toward the point it chose at the crouch. |
| VRAH · [master](art/Scythe.aseprite) | Original green mantis design. Step out as the corner marks thicken. Red hooks mean a second jump. Move sideways when three blades spread. The star gives double damage. |
| Arena · [master](art/Hunting-Grounds.aseprite) | Stone arch, overgrown steps, fang gate, ferns, arrow and claw marks. The mask is in [the floor art](inlays.py). The landing corners, dagger and thorns share Quill’s sheet. |

**Suggested short copy**

The Champion leads the second rush. Change course and attack the gold star for triple damage. In the Hunting Grounds, watch the floor. Once the corners close, get out. Red hooks mean VRAH will jump twice. Stay close enough to strike when the shell opens.

### Images for layout

Use these 160 × 144 PNGs under `Screens/` in the Court review folder. Preserve the whole HUD and scale by whole numbers without smoothing. New poses are transparent, native-size strips in `Art/`. Use the review images for design. Recapture for print if the integrated art, scores, map or interface changes.

| Placement | Files |
| --- | --- |
| Route and count | `08-map.png`, `09-map.png` |
| Championship | `08-intro-5-last-call.png`, `08-last-call.png`, `08-champion.png`, `08-third-rush.png`, `08-opening.png` |
| Jungle, new runner, dagger | `09-intro-1-jungle-patrol.png`, `09-quill.png`, `09-intro-3-hunter-killer.png`, `09-ambush.png` |
| Boss lesson | `09-track.png`, `09-second-signal.png`, `09-second-lock.png`, `09-star.png`, `09-thorns.png` |
| Menus | Both `08-` and `09-` versions of `paused.png`, `loss.png`, `retry.png` and `clear.png` |
| Sprite key | `Art/Quill-poses.png`, `Art/Hunter-poses.png`, `Art/hunter-double.png`, plus the original [Pit Champions](art/Pit-Champions.aseprite) master |

## Integration

These are the original branch instructions and measurements. The [integrated cartridge](../arcade/README.md#cartridge-and-banks) now includes all three changes. Use the [combined packaging handoff](../docs/Book5-packaging.md) for print.

Base is `a27eae373e2f810b17b591cf8d6a01040ed54d9a`. The review branch is `codex/book5-court`. All gameplay, music, art and direct-build changes are in `survival/`. No edits to Magic, Puddle, common palettes, save layout or the ending engine.

| Shared path | Court changes to retain |
| --- | --- |
| `arcade/routes.py` | Second name tuple, last Court stop’s leaf arch, Court torch exclusions, second introductory count. Keep other games’ map edits. |
| `arcade/scorecards.asm` | Court branch of LossCard, CourtClear names and reward thresholds, CourtPause boss and live bonus labels. Keep the shared result row for upgrades and the trophy ribbon. |
| `arcade/resources.py` | Check both 16-byte Court call slots, DMA alignment and size. |
| `arcade/check_court.py`, `arcade/court-inputs.json` | Court route, score, rendering, pause, return and save regressions. Only inputs 8 and 9 were replaced. The two added Mongo replays start after map launch. |
| `arcade/check_menus.py`, `arcade/check_ending.py` | Court loss labels, best totals, blast record, replay sum and final opening tick. Keep changes for the other games in their respective branches. |
| `arcade/Masters.md` | Regenerate once after combining the artwork. This branch alone adds three masters for 75 total. |
| `README.md`, `arcade/README.md`, `arcade/Menu-review.md` | Counts, controls, bank and score bounds. Replace the branch size figures with those of the integrated ROM. |
| `docs/Gameplay.md`, `docs/Sprite-glossary.md`, `docs/Three-hearts.md`, `docs/Roadmap.md` | Merge the two Court cells of the shared itinerary, reference scope, cast, tips, recovery and handheld checklist. Keep the earlier release record dated. |

The Book 5 build left 2,045 bytes free in bank 2. The [007 integration](../docs/007-integration.md) leaves 1,809. Bank 5 has 3,034 free and bank 12 has 3,044. The hunter runs from bank 12 via WRAM at `$d250`, next to the bank 5 stub at `$d240`. Both return to bank 2. Encounter state spans 157 bytes from `$dc00`. Stage 9 adds one VBlank to install 112 patterns into bank 0. Re-entering an earlier arena restores the normal sheet. The fixed bank has 1,619 bytes free after the vector reserve. The review ROM remains 512 KiB MBC5 with 8 KiB battery RAM.

After integration, rebuild all three direct targets and the collection. Regenerate `arcade-inventory` and `arcade-report`, run `check-court` and `check-colors`, then check the changed menu paths, credits and 27th-stage route on the exact combined image. Recheck Court with the old eight- and nine-clear profiles. Review the Stage 9 overlay, both boss losses and silence-to-speaker warning clarity on hardware before acceptance.
