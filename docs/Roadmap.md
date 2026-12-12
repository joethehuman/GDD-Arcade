# Arcade handoff

## Working on the collection

GitHub `main` already contains the [opening, illustrated maps, trophy room and automatic profile](../arcade/Menu-review.md). The approved portrait build is `90b5613`. The earlier menu branch is historical. Fetch and branch from current `origin/main` in this checkout for a new task. Continue a pending review on its named branch. Preserve existing edits, the approved ROM and its checksum. Joe decides acceptance, merging, publishing and cartridge writes.

The three game guides describe the implemented rooms, waves and boards. Internal names `magic`, `survival` and `crossing` keep direct builds and their input recordings stable. No other project is needed. Use [the local build instructions](../README.md#build-and-verify) and disposable test saves. A brief blank during a cold game load and persistence on actual hardware still need handheld review.

## Batch 1 review

Continue scoring and replay work on `codex/arcade-stage-records` until Joe accepts it. [The player and save guide](../arcade/Menu-review.md) covers record totals, earned powers, board checkpoints, migration and all 18 trophies. Use `make check-menus` for the integrated rules. Standalone scores describe their own test recordings. Keep the later gameplay investigation and artwork pass separate.

## Checkpoints

- `v0.1-prototypes` preserves the three-stage prototypes from f295db6.
- `v0.2-collection` preserves the original 36-stage build from b4eecd5, SHA-256 `44d475ad2ab35db3ba6bacdf52b2e6f63043b67484a183585d464f891daa47a6`.
- `1e4888f` preserves the first selector and saves from c3b12f1. These earlier source IDs refer to the pre-split history.
- `90b5613` includes the refined selector, nine progression trophies, illustrated maps, two-copy checkpoint saves and title portrait. The review ROM in `ROMs/Review` has SHA-256 `ef82fbd4e6fe90b9ec403d5679fde5c022776133c294842bce49996c6b486b39`. Local tag `checkpoint/pre-batch1-90b5613` marks this source.
