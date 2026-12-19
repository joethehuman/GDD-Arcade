# Arcade handoff

## Full-stage retries

This review continues Dock Return at `fa06e61`. In each game a retry goes through the [fresh stage rules](Gameplay.md). Keep all three rescues, both rooms or every wave and boss together. A pause keeps live progress. A map return, replay, retry, restart or cold boot always starts the stage over. Only a clear posts a score and skills. Save IDs, equipment and earlier records stay intact.

On the Chromatic, spend a last heart at 2/3 on Platform 83, in Best in Show and against the Champion. Check the new stage opening, the effect of a held A and whether the change from the defeat card is clear. Compare a full Championship attempt with Fast Cast and another favorite power. Check the effort of reaching the boss again before considering balance changes.

## Dock return · Handheld review

Starting from RC2.5 at `a071e2d`, the picker and trophy shelves put Puddle first. Save IDs, records and unlock rules stay in place. Each Puddle rescue now needs a full crossing. See the [updated lanes and timing checks](../crossing/Boards.md) for stages 4–6 and the [gameplay reference](Gameplay.md) for the booklet changes.

## RC2.5 · Handheld review

RC2 at `30dc69b` remains the rollback point. RC2.5 combines the [Court cadence and map ranks](../survival/README.md) from `f768c3e` with the [Puddle rides and HUD](../crossing/README.md) from `ad6dc0c`. The ending test adds the three rescue awards to account for different paths and launch timings. See the [gameplay reference](Gameplay.md) for the current rules. On hardware, check Fast Cast MAX around the Champion fight, the warning cues on stages 7–9 and the status and control rows across pauses and retries.

## RC2 · Handheld review

The three approved changes to [Mongo](../survival/Waves.md#field-and-scoring), [Grand Champion](../arcade/Menu-review.md#grand-champion) and the [Puddle](../crossing/Art.md) and [Magic](../magic/Art.md) scenery are integrated locally. Use the [gameplay reference](Gameplay.md) for packaging after handheld approval. The RC1 checklist and earlier playtests below describe their own builds.

## Collection ending

[Grand Champion](../arcade/Menu-review.md#grand-champion) offers a two-screen finale on the first verified 27th clear. Start on the earned card replays it. Run `make -j1 check-ending check-colors arcade-report` for the focused checks. Handheld review still needs the three final footers, both page turns, the speaker balance and the small credits inscription.

## Nine stages per game

[Magic’s paired stages](Nine-stages.md) keep all 18 rooms on a nine-stop map. The collection now has 27 stages. Check the break, the return to Room 1 after losing in Room 2 and the last two stages on the handheld. The [save tests](../arcade/check_profiles.py) cover every previous room count, including half-finished pairs. Only Magic changes its record format.

## Shared interface

The [interface guide](../arcade/Interface.md) and [shared palette](../art/interface.py) apply to the launcher and all three games. Keep the existing layouts. Run `make -j1 check-colors` for a focused check of active, disabled, selected, saved and failed states.

## Three hearts

The [balance pass](Three-hearts.md) keeps 18 Magic rooms and nine stages in each of Court and Puddle. It updates damage, recovery, the HUD and pacing. Review the pacing by hand, especially Iron Tangle against Royal Regatta, the last two Magic rooms, and Championship from Royal Guard through the boss.

## Court waves

**December 18, 2026 · Private review on `codex/court-waves`.** The [encounters](../survival/Waves.md) turn nine short stops into 17 timed waves, 11 finite crowds, six crown hunts and three boss fights. The [player guide](../arcade/Menu-review.md#royal-court-chaos) distinguishes the six temporary choices from permanent purchases. Older stage bests and purchases carry over. Only a complete stage can replace a saved score.

Run `make -j1 check-court` for a cold collection playthrough, a second run comparing each award with the live score, a Wave 1 restart after losing to each boss and a Mongo replay. The [controller recording](../arcade/court-inputs.json) takes about 11 minutes from boot through the Championship. Check by hand whether the first change of objective reads clearly, how the recovery beats feel in Pen Break and Last Call, and how the last boss feels with each power. Cartridge work and release approval remain separate.

## Menu update

**December 18, 2026.** The [player guide](../arcade/Menu-review.md) covers the shared pause route, per-game map memory, Court upgrades, replays and trophies. B steps back through menus and opens the map from a result. During play, Start → Down → A returns to the current map stop. Select switches games. Court awards six points from the sum of stage bests. All nine stages share purchases and one equipped power. Check the feel of Pen Break and Last Call with one active power on the handheld.

Use `make check-menus` for the [controller routes](../arcade/check_menus.py), [save checks](../arcade/check_profiles.py) and [Puddle restart checks](../crossing/check_restart.py). Handheld play and cartridge persistence remain separate checks. The release candidate is unchanged.

## Challenge review

**December 17, 2026 · Local work on `codex/arcade-playtest`.** The [challenge review](Challenge-review.md) follows Joe’s notes on `62c83fd`. It preserves the three games, familiar maps, per-game totals, permanent unlocks, unlimited retries and original art. Read the [current player guide](../arcade/Menu-review.md) for the new controls and stage-only Puddle saves. The remaining review is on the handheld. Joe decides gameplay acceptance, any cartridge work and publication.

## Earlier local playtest after the cartridge trial

**December 15, 2026 · Private review on `codex/arcade-playtest`.** The [work ledger](Playtest-plan.md) follows the eleven findings from the cartridge trial. The [cast directory](Sprite-glossary.md) maps play cues and subjects to their inspiration, including the separate arcade inventions. The gameplay and art revision is `d9e31ae`. Compare [low hops and group pops](../magic/Verification.md), [steering and the bosses](../survival/Playtest.md) and [crossing windows and rescues](../crossing/Review.md).

Joe will review the art and play locally. Keep the RC1 tag, release files, physical game and personal save as they are. Any later integration or cartridge work is a separate decision.

## Release candidate

**December 13, 2026 · [v1.0-rc1](https://github.com/joethehuman/GDD-Arcade/releases/tag/v1.0-rc1)** is frozen for physical cartridge testing. Joe approved [Batch 4](Batch-4.md) at `2e8bd24` on top of `8d8a5ad`. The last change to game bytes was `9101469`. No gameplay, art, sound or save-format changes were needed for RC1.

- **Complete.** Clean regeneration of all 61 masters, four matching builds, full controller progression, record updates, power editing, concurrent crossings, unread trophy recovery and compatibility checks passed. The release ROM matches the approved 512 KiB image.
- **Next.** Use the [hardware checklist](Hardware-checklist.md) with disposable progress and explicit authorization for any cartridge write. Record real screen, control, speaker and battery results against this tag.
- **Release decision.** Joe decides final acceptance after the hardware pass. Keep this tag and its assets fixed. Give a confirmed blocker a new candidate and repeat the affected checks.

[Release notes and ROM hash](Release-v1.0-rc1.md) · [Rebuild](../README.md#reproduce-from-committed-sources) · [Profile and replay rules](../arcade/Menu-review.md)

## Integrated starting point

**Batch 3 complete · December 13, 2026.** Both approved branches started at the Batch 2 checkpoint `daaa261`. The first merge `3f39573` brought in the interface. The second merge `506b74a` added the game art and audio. The checks at `571a636` account for Puddle’s extra working memory and verify the shared tile boundary. The cartridge bytes are unchanged since `506b74a`.

| Approved revision | What carries forward |
| --- | --- |
| [3A · Interface](Batch-3A.md) · `1ff8004` | Stage bests, total gains, replay and resume labels, pause and result cards, rank previews and a separate notice for every new trophy. |
| [3B · In-game art and sound](Batch-3B.md) · `5850f44` | All 36 stages, expanded character sheets, animated effects, musical arrangements and sound cues. |

[Build and reproduce](../README.md#build-and-verify) · [Bank and RAM ownership](../arcade/README.md#cartridge-and-banks) · [Player guide](../arcade/Menu-review.md) · [Editable artwork](../arcade/Masters.md)

Fetch current `origin/main` for new work. Give concurrent tasks separate branches, worktrees, builds and review folders. Keep approved source checkpoints and review ROMs intact. Joe decides acceptance, merging, publishing and cartridge writes. Use disposable profiles for tests.

## Batch 3 verification

The 512 KiB CGB collection has SHA-256 `062831399663a91759afabd6166c370bab0c28f11cb30746f353eb5c531b17fc`. Aseprite regenerated the graphics from source. The 61 masters passed inventory. All three direct cartridges match their approved 3B hashes. The seven switchable interface banks match 3A and all 17 game asset banks match 3B. The fixed bank differs from 3A only at the Court entry address and the global checksum.

- **Progress.** PyBoy and Binjgb finished 18 rooms, nine waves and nine boards, rescued all 27 gates and earned all 18 trophies. Totals after the scripted replays were 120,470, 87,990 and 10,300. Both emulators agreed on all six save slots after reboot.
- **Presentation.** Each pause, clear and trophy inscription matched 3A. The 36 recorded gameplay intervals matched all 27,334 frames of 3B. A separate trace matched the order and values of 36,063 game audio register writes. Some writes crossed adjacent emulator frame boundaries, so the raw sound samples differ.
- **Persistence.** The profile format stays at `$d2`. Checks covered import from `90b5613`, Batch 1 and 2 records, allocation and cancellation of ranks, concurrent unfinished boards, record improvement, failed verification and interrupted record and restart writes. In Batch 3, powering off cleared unread markers. Batch 4 added independent persistence for these stars. Earned trophies persist in both versions.
- **Limits.** The monitored route had no active gameplay stalls. Peak objects per frame and per line were 34/10, 40/10 and 11/7. Court fills the second unsigned pattern bank exactly. The [resource and pause checks](../arcade/README.md#quiet-screens) guard the adjacent card pages.

## Handheld review

Batch 4 keeps the LCD active during launches and returns. The new crown was stable in PyBoy and Binjgb. On a Chromatic, check an immediate Select, transitions into Court at double speed, the crowded finales, the diving platforms, the speaker mix and a power cycle with disposable progress. Physical testing and cartridge authorization remain separate.

## Batch 2 gameplay history

| Game | Approved source | What changed |
| --- | --- | --- |
| [Royal Court Chaos](../survival/Waves.md) | `49b48b8` · 2A | Per-wave rank editor, clearer threats, late crystal routes, shorter late Surge, boss openings and a declining finish bonus. |
| [Magic Missile Mayhem](../magic/Rooms.md) | `b222840` · 2B | Longer opening guidance, a contextual high-jump hint and revised enemy timing and routes in selected rooms. |
| [Princess Puddle Jumper](../crossing/Boards.md) | `0a486ee` · 2C, includes 2B | Restart Board with a confirmation step, clearer ride edges, paired traffic and sinking warnings. |

## Batch 2 verification

The two approved branches descend from `0eae431`. Their combined gameplay tree is `27f5ead`. The 512 KiB collection has SHA-256 `57ae1725a8d44d5e1d6c331a8e44315aca70ba65d0f9edb9e62ed351febe6da5`. Every changed byte came from the corresponding approved game build except the recalculated global checksum. The shared menu, profile code and format stayed unchanged.

- PyBoy and Binjgb cleared 18 rooms, nine waves and 27 gates across nine boards. Both earned all 18 trophies and agreed on all six save slots after a cold boot. The integrated replay finished with totals of 120,470, 87,990 and 10,300.
- Batch 1 records, pending ranks and simultaneous unfinished boards carried over. The `90b5613` import kept the older highs separate. `make check-menus` covers progression, rank editing, score retention, restart cancellation and recovery from incomplete writes.
- Batch 2 still showed a brief blank during a cold game load. Batch 4 replaced it with the crown. Physical controls, speaker balance and cartridge persistence still need a handheld check.

## Checkpoints

- `daaa261` preserves the integrated Batch 2 baseline. The approved 3A and 3B heads remain in the history of `506b74a`.
- `v0.1-prototypes` preserves the three-stage prototypes from f295db6.
- `v0.2-collection` preserves the original 36-stage build from b4eecd5, SHA-256 `44d475ad2ab35db3ba6bacdf52b2e6f63043b67484a183585d464f891daa47a6`.
- `1e4888f` preserves the first selector and saves from c3b12f1. These earlier source IDs refer to the pre-split history.
- `90b5613` includes the refined selector, nine progression trophies, illustrated maps, two-copy checkpoint saves and title portrait. The review ROM in `ROMs/Review` has SHA-256 `ef82fbd4e6fe90b9ec403d5679fde5c022776133c294842bce49996c6b486b39`. Local tag `checkpoint/pre-batch1-90b5613` marks this source.
- `0eae431` is Batch 1. It added individual stage records, all 18 trophies and earlier profile import. Its review ROM has SHA-256 `454b307ffa104f0cf4709bbb338758e887990c7f5afd72115db9a5a9cbdeec13`.
