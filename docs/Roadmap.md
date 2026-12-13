# Arcade handoff

## Current baseline

Batch 1 and the three approved Batch 2 gameplay changes are integrated on `main`. Fetch current `origin/main` for new work. For concurrent tasks, give each thread its own branch, worktree, `build/` and review output. Existing review branches and ROMs are historical checkpoints. No Batch 3 work is included here.

| Game | Approved source | What changed |
| --- | --- | --- |
| [Royal Court Chaos](../survival/Waves.md) | `49b48b8` · 2A | Per-wave rank editor, clearer threats, late crystal routes, shorter late Surge, boss openings and a declining finish bonus. |
| [Magic Missile Mayhem](../magic/Rooms.md) | `b222840` · 2B | Longer opening guidance, a contextual high-jump hint and revised enemy timing and routes in selected rooms. |
| [Princess Puddle Jumper](../crossing/Boards.md) | `0a486ee` · 2C, includes 2B | Restart Board with a confirmation step, clearer ride edges, paired traffic and sinking warnings. |

[Build and reproduce](../README.md#build-and-verify) · [Bank and RAM ownership](../arcade/README.md#cartridge-and-banks) · [Controls, records and saves](../arcade/Menu-review.md) · [Editable artwork](../arcade/Masters.md)

The collection assembles `magic`, `survival` and `crossing` with `COLLECTION` enabled. Each direct cartridge uses the same game sources and keeps session scoring. Compare permanent records with the collection. Test only with disposable saves. Keep the approved ROMs and their checksums intact. Joe decides acceptance, merging, publishing and cartridge writes.

## Batch 2 verification

The two approved branches descend from `0eae431`. Their combined gameplay tree is `27f5ead`. The 512 KiB collection has SHA-256 `57ae1725a8d44d5e1d6c331a8e44315aca70ba65d0f9edb9e62ed351febe6da5`. Every changed byte came from the corresponding approved game build except the recalculated global checksum. The shared menu, profile code and format stayed unchanged.

- PyBoy and Binjgb cleared 18 rooms, nine waves and 27 gates across nine boards. Both earned all 18 trophies and agreed on all six save slots after a cold boot. The integrated replay finished with totals of 120,470, 87,990 and 10,300.
- Batch 1 records, pending ranks and simultaneous unfinished boards carried over. The `90b5613` import kept the older highs separate. `make check-menus` covers progression, rank editing, score retention, restart cancellation and recovery from incomplete writes.
- The existing brief blank during a cold game load remains. Physical controls, speaker balance and cartridge persistence still need a handheld check.

## Checkpoints

- `v0.1-prototypes` preserves the three-stage prototypes from f295db6.
- `v0.2-collection` preserves the original 36-stage build from b4eecd5, SHA-256 `44d475ad2ab35db3ba6bacdf52b2e6f63043b67484a183585d464f891daa47a6`.
- `1e4888f` preserves the first selector and saves from c3b12f1. These earlier source IDs refer to the pre-split history.
- `90b5613` includes the refined selector, nine progression trophies, illustrated maps, two-copy checkpoint saves and title portrait. The review ROM in `ROMs/Review` has SHA-256 `ef82fbd4e6fe90b9ec403d5679fde5c022776133c294842bce49996c6b486b39`. Local tag `checkpoint/pre-batch1-90b5613` marks this source.
- `0eae431` is Batch 1. It added individual stage records, all 18 trophies and earlier profile import. Its review ROM has SHA-256 `454b307ffa104f0cf4709bbb338758e887990c7f5afd72115db9a5a9cbdeec13`.
