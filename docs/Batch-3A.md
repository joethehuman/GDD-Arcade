# Batch 3A · Interface and records

Approved at `1ff8004` from `daaa261`. The notes below describe the 3A interface. See [Batch 3 verification](Roadmap.md#batch-3-verification) for the integrated cartridge and current checks.

## Player experience

The [player guide](../arcade/Menu-review.md) covers the controls, ranks, checkpoints, scoring and all 18 unlock rules. Keep the dedication, portrait and final inscription. The picker shows the three game totals. Each map opens on the next available stop or the final stop. It labels replays, earned power choices and resumable boards. Long rows support held navigation.

On each pause or clear, line up **SCORE** for this attempt, **BEST** for this stage and **TOTAL** for this game. Award only the improvement. A lower clear can earn a trophy. Results name each new trophy in turn and accept input immediately. Stars and the Next action keep every unread case accessible across game changes in the same session.

## Ownership for integration

| Area | Responsibility |
| --- | --- |
| 3A | All of `arcade/`, interface dependencies in the Makefile, banks 0, 7, 13–14 and 28–31. [Transfer and memory budget](../arcade/README.md#quiet-screens). |
| 3B | Gameplay art and masters, animation, effects, music, sound and gameplay bank content. |
| Shared files | 3A hooks into Magic presentation and card dispatch, Court presentation, instructions, pause and power text, and Puddle result and pause presentation and upload. The Puddle restart probe reads the new warning tile row. Keep 3B changes in the adjoining game functions. |

Use the game-specific HUD ramps for the signed card page. In cream, gold, cool and accent order these are Magic 0/1/3/2, Court 3/5/6/4 and Puddle 0/1/2/1. Court still calls `drawDock` on result entry. Its live pause keeps the current pose. Puddle temporarily matches the background of palettes 1 and 2 to the first HUD ink while the card is visible.

## Review checks

Build all four targets and use the [project checks](../README.md#build-and-verify). Compare the exact review copy with the linked image. The menu route checks the actual tiles of all three scores and the gain, capped totals, the two final awards, a four-award clear, individual reads and hold behavior. Restart checks include a failed write and six interruptions. Keep test profiles disposable. Neither emulator proves physical input feel, speaker balance or battery retention.
