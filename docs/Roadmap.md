# Arcade handoff

**Christmas 2026 edition.** [v1.0.0](https://github.com/joethehuman/GDD-Arcade/tree/v1.0.0) identifies the cartridge source. The December 21 integration and handheld checklist are retained below as development records. Use `main` for subsequent work.

| Item | Where to look |
| --- | --- |
| Cartridge | `build/arcade/arcade.gbc` after a build |
| Build identity | `v1.0.0` at `92999d9312dfea938d2644cb54d9c0a14c305760` and the checksum below |
| Source and rebuild | [Build the Christmas edition](../README.md#reproduce-from-committed-sources) · [Cartridge and banks](../arcade/README.md#cartridge-and-banks) |
| Game and packaging | [007 review](007-integration.md) · [Print handoff](007-integration.md#packaging-handoff) · [Permanent upgrades](Court-economy.md) · [Gameplay reference](Gameplay.md) · [All 18 trophies](../arcade/Menu-review.md#all-18-trophies) · [Cast guide](Sprite-glossary.md) |

The acceptance image is 524,288 bytes. Its SHA-256 is `8524999435911923d008bd1dc9027d69f1850b2fc9dd7cc34271b2d57abb8b31`. The Keeper’s profile has a corrected visor and shield rim. Gameplay is unchanged from `cf1df04`. Use the tagged commit above to reproduce this image.

## Final handheld acceptance

Joe makes the final call on gameplay, any cartridge operation, tagging and release. The v1.0.0 source tag is separate from the earlier RC1 download. Keep the gift private unless Joe approves publication. Use disposable progress for testing and protect the player’s save. Record the build hash, device, firmware and any failed step.

- [ ] **Boot and buttons.** Check the dedication, title, Puddle → Magic → Court order, maps and both trophy shelves. Hold A through a transition and try Select during launch. Check the full HUD, pause, resume, map return and a replay.
- [ ] **Puddle.** On Platform 83, miss with 2/3 rescues. With hearts left, check the starting dock, full clock and retained rescues. Lose the last heart and retry at 0/3. Try Restart Stage and a striped deck on stages 7–9. Check the warning notes and a B retreat. Look for the pair of Young Octo-Sharks in The Akula and the full Naiad wake in River Palace.
- [ ] **Magic.** Carry points and up to one restored heart into Room 2. Lose in Best in Show. Retry at [The Masquerade](../magic/Book5.md) with 40 seconds and an empty chain. Look for the mask in Trophy Hall and both costumes cheering in Best in Show. Check the gold line across both spectator boxes. Try holding A through the break and retry.
- [ ] **Upgrades.** Check the point balance and next score, LV1 versus MAX, the three matching crests and the small type. Buy a level and switch at zero points. Check Controls at both Mongo levels.
- [ ] **Court.** Compare Pen Break and Championship with Fast Cast MAX and another power. Note hearts at the start and end of Last Call, the first playable boss frame and the first rush. Lose against the Champion and retry from Wave 1. Judge the return trip and choose a fresh Royal Favor after Wave 2. Confirm the purchased level and equipment stay put.
- [ ] **Court · [Hunting Grounds](../survival/Book5.md).** From Stage 8, advance to Stage 9 and try Mongo and Dash Blast. Check the trio in corners and during Nova. Watch for the crouch, both landing marks and the fan near the bottom edge, first muted and then with sound. Try losing to VRAH and replaying from Jungle Patrol.
- [ ] **Finish and sound.** Check the Stage 9 actions, Grand Champion, credits inscription and replay from the trophy card. Listen to the speaker across play, pause, a loss, a clear and both ending pages.
- [ ] **Cold boot.** After a verified save, note stage bests, unlocks, unread stars, Court purchases and equipment. Power cycle with disposable progress. Verify those records survive and unfinished play starts fresh.

## Full-stage retries

Every attempt starts with three hearts, zero stage points and fresh temporary resources. Pause keeps live play. Leaving, restarting, replaying or losing the last heart starts the next attempt at the dock, Room 1 or Wave 1. Only a completed stage can improve the record or add a skill trophy. See [the save rules](../arcade/Menu-review.md#one-automatic-save) and [earlier Magic saves](Nine-stages.md#bringing-an-earlier-save-forward).

## Integration history

### December 21 · 007

The [integration review](007-integration.md) covers the approved `dfeca2e` and `faa7ff8` changes from `362081d`, current screenshots and the late-stage checks. The earlier Book 5 review and print tables below describe the December 20 cartridge. Use [today’s upgrade prices and marks](Court-economy.md) for the next proof.

### December 20 · Book 5

All three approved commits have the same parent, `a27eae373e2f810b17b591cf8d6a01040ed54d9a`. It was the tip of main when integration started. The three merges retain the source histories. The generated inventory now lists 80 masters, including every earlier one.

| Revision | Work |
| --- | --- |
| `49d4851` | Championship at 8, Hunting Grounds at 9, Quill, VRAH, 33 ordinary waves and four bosses |
| `a42dbfa` | Trophy Hall, The Masquerade and the two costumed spectators in Best in Show |
| `e472622` | River Palace, the palace landmark and the swimming Naiad |
| `6e9ba96` | Combined cartridge, illustrated routes, pause and result text, reports and stage index |

The [integration review](Book5-review.md) records the checks, limitations and open balance questions. Follow the [packaging handoff](Book5-packaging.md) for Review 10. The previous cartridge is reproducible from `a27eae3`. Rolling back source does not restore battery data.

### December 19 · Whole-stage attempts

At that integration the previous main was `d71324608376922a10955a9278555badd68bdead`. It remains in Git history and is pinned locally as `refs/rollback/arcade-pre-integration-d713246`. To inspect it without changing main, use `git show d713246`. The matching image remains in `ROMs/Review/goddamnit-donut-arcade-nine-stages_2026-12-18_d713246.gbc`. A source rollback does not restore battery data.

| Revision | Work present on main |
| --- | --- |
| `d713246` | Shared colors, menus, three hearts, automatic records, Court progression and 18 Magic rooms paired into nine stages |
| `30dc69b` · RC2 | Court targeting and balance, Puddle and Magic scenery, Grand Champion and credits |
| `a071e2d` · RC2.5 | Court cast timing and rank display, Puddle rides, sinking warnings, two-row HUD and rescue scoring checks |
| `fa06e61` | Puddle-first picker and trophies, original dock recovery, revised banks and stable save IDs |
| `cec4612` | Full-stage retries across all three games, with earlier Magic room credit preserved |

The December 19 candidate included all 27 local branch tips and both GitHub branch tips at the time of the audit. The 16 commits since the previous main include the five existing merges. Their trees matched clean merges of their recorded parents. No historical branch needed another merge.

**Emulator verification.** The clean collection matched the reviewed bytes. PyBoy covered all 27 stages, 18 rooms, 27 rescues, 34 waves, three bosses, all 18 trophies, all three final-game routes and credits replay. Checks covered paired and older saves, failed and interrupted writes, power cycles, purchases, input release and shared colors. Native captures and audio were inspected. See the local evidence in `Review/Main verification - cec4612/`. Physical results remain open above.

**Packaging at that revision.** Review 06 predated full-stage retries. Its 16 registered screens matched the December 19 image pixel for pixel.

[Shared interface](../arcade/Interface.md) · [Stage balance](Three-hearts.md) · [Puddle rides](../crossing/Boards.md) · [Magic scenery](../magic/Art.md) · [Court progression](../survival/Waves.md) · [Grand Champion](../arcade/Menu-review.md#grand-champion)

## Earlier development notes

The following records refer to their original builds. Their old instructions, stage counts and physical checklists apply only to those revisions.

### Challenge review

**December 17, 2026 · Challenge build.** The [challenge review](Challenge-review.md) follows Joe’s notes on `62c83fd`. It preserves the three games, familiar maps, per-game totals, permanent unlocks, unlimited retries and original art. Read the [current player guide](../arcade/Menu-review.md) for the new controls and stage-only Puddle saves.

### Earlier local playtest after the cartridge trial

**December 15, 2026 · Private review.** The [work ledger](Playtest-plan.md) follows the eleven findings from the cartridge trial. The [cast directory](Sprite-glossary.md) maps play cues and subjects to their inspiration, including the separate arcade inventions. The gameplay and art revision is `d9e31ae`. Compare [low hops and group pops](../magic/Verification.md), [steering and the bosses](../survival/Playtest.md) and [crossing windows and rescues](../crossing/Review.md).

### Historical release candidate

**December 13, 2026 · [v1.0-rc1](https://github.com/joethehuman/GDD-Arcade/releases/tag/v1.0-rc1)** remains frozen at the December 13 build. Joe approved [Batch 4](Batch-4.md) at `2e8bd24` on top of `8d8a5ad`. The last change to game bytes was `9101469`. No gameplay, art, sound or save-format changes were needed for RC1.

- **Complete.** Clean regeneration of all 61 masters, four matching builds, full controller progression, record updates, power editing, concurrent crossings, unread trophy recovery and compatibility checks passed. The release ROM matches the approved 512 KiB image.
- **RC1 only.** The [original hardware checklist](Hardware-checklist.md) documents the December 13 build.

[Release notes and ROM hash](Release-v1.0-rc1.md) · [Current build](../README.md#reproduce-from-committed-sources) · [Current profile and replay rules](../arcade/Menu-review.md)

### Batch 3 integration

**Batch 3 complete · December 13, 2026.** Both approved branches started at the Batch 2 checkpoint `daaa261`. The first merge `3f39573` brought in the interface. The second merge `506b74a` added the game art and audio. The checks at `571a636` account for Puddle’s extra working memory and verify the shared tile boundary. The Batch 3 cartridge bytes matched `506b74a`.

| Approved revision | What carries forward |
| --- | --- |
| [3A · Interface](Batch-3A.md) · `1ff8004` | Stage bests, total gains, replay and resume labels, pause and result cards, rank previews and a separate notice for every new trophy. |
| [3B · In-game art and sound](Batch-3B.md) · `5850f44` | All 36 stages, expanded character sheets, animated effects, musical arrangements and sound cues. |

[Build and reproduce](../README.md#build-and-verify) · [Bank and RAM ownership](../arcade/README.md#cartridge-and-banks) · [Player guide](../arcade/Menu-review.md) · [Editable artwork](../arcade/Masters.md)

### Batch 3 verification

The 512 KiB CGB collection has SHA-256 `062831399663a91759afabd6166c370bab0c28f11cb30746f353eb5c531b17fc`. Aseprite regenerated the graphics from source. The 61 masters passed inventory. All three direct cartridges match their approved 3B hashes. The seven switchable interface banks match 3A and all 17 game asset banks match 3B. The fixed bank differs from 3A only at the Court entry address and the global checksum.

- **Progress.** PyBoy and Binjgb finished 18 rooms, nine waves and nine boards, rescued all 27 gates and earned all 18 trophies. Totals after the scripted replays were 120,470, 87,990 and 10,300. Both emulators agreed on all six save slots after reboot.
- **Presentation.** Each pause, clear and trophy inscription matched 3A. The 36 recorded gameplay intervals matched all 27,334 frames of 3B. A separate trace matched the order and values of 36,063 game audio register writes. Some writes crossed adjacent emulator frame boundaries, so the raw sound samples differ.
- **Persistence.** The profile format stays at `$d2`. Checks covered import from `90b5613`, Batch 1 and 2 records, allocation and cancellation of ranks, concurrent unfinished boards, record improvement, failed verification and interrupted record and restart writes. In Batch 3, powering off cleared unread markers. Batch 4 added independent persistence for these stars. Earned trophies persist in both versions.
- **Limits.** The monitored route had no active gameplay stalls. Peak objects per frame and per line were 34/10, 40/10 and 11/7. Court fills the second unsigned pattern bank exactly. The [resource and pause checks](../arcade/README.md#quiet-screens) guard the adjacent card pages.

### Batch 4 handheld review

Batch 4 keeps the LCD active during launches and returns. The new crown was stable in PyBoy and Binjgb. On a Chromatic, check an immediate Select, transitions into Court at double speed, the crowded finales, the diving platforms, the speaker mix and a power cycle with disposable progress. Physical testing and cartridge authorization remain separate.

### Batch 2 gameplay history

| Game | Approved source | What changed |
| --- | --- | --- |
| [Royal Court Chaos](../survival/Waves.md) | `49b48b8` · 2A | Per-wave rank editor, clearer threats, late crystal routes, shorter late Surge, boss openings and a declining finish bonus. |
| [Magic Missile Mayhem](../magic/Rooms.md) | `b222840` · 2B | Longer opening guidance, a contextual high-jump hint and revised enemy timing and routes in selected rooms. |
| [Princess Puddle Jumper](../crossing/Boards.md) | `0a486ee` · 2C, includes 2B | Restart Board with a confirmation step, clearer ride edges, paired traffic and sinking warnings. |

### Batch 2 verification

The two approved branches descend from `0eae431`. Their combined gameplay tree is `27f5ead`. The 512 KiB collection has SHA-256 `57ae1725a8d44d5e1d6c331a8e44315aca70ba65d0f9edb9e62ed351febe6da5`. Every changed byte came from the corresponding approved game build except the recalculated global checksum. The shared menu, profile code and format stayed unchanged.

- PyBoy and Binjgb cleared 18 rooms, nine waves and 27 gates across nine boards. Both earned all 18 trophies and agreed on all six save slots after a cold boot. The integrated replay finished with totals of 120,470, 87,990 and 10,300.
- Batch 1 records, pending ranks and simultaneous unfinished boards carried over. The `90b5613` import kept the older highs separate. `make check-menus` covers progression, rank editing, score retention, restart cancellation and recovery from incomplete writes.
- Batch 2 still showed a brief blank during a cold game load. Batch 4 replaced it with the crown. Physical controls, speaker balance and cartridge persistence still need a handheld check.

### Checkpoints

- `daaa261` preserves the integrated Batch 2 baseline. The approved 3A and 3B heads remain in the history of `506b74a`.
- `v0.1-prototypes` preserves the three-stage prototypes from f295db6.
- `v0.2-collection` preserves the original 36-stage build from b4eecd5, SHA-256 `44d475ad2ab35db3ba6bacdf52b2e6f63043b67484a183585d464f891daa47a6`.
- `1e4888f` preserves the first selector and saves from c3b12f1. These earlier source IDs refer to the pre-split history.
- `90b5613` includes the refined selector, nine progression trophies, illustrated maps, two-copy checkpoint saves and title portrait. The review ROM in `ROMs/Review` has SHA-256 `ef82fbd4e6fe90b9ec403d5679fde5c022776133c294842bce49996c6b486b39`. Local tag `checkpoint/pre-batch1-90b5613` marks this source.
- `0eae431` is Batch 1. It added individual stage records, all 18 trophies and earlier profile import. Its review ROM has SHA-256 `454b307ffa104f0cf4709bbb338758e887990c7f5afd72115db9a5a9cbdeec13`.
