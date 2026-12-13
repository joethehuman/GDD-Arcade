# Batch 3B · In-game art and sound

Baseline `daaa261` includes Court `49b48b8` and Magic and Puddle `0a486ee`. The clean collection matches the approved SHA-256 `57ae1725a8d44d5e1d6c331a8e44315aca70ba65d0f9edb9e62ed351febe6da5`.

## Parallel ownership

| 3B | 3A |
| --- | --- |
| Gameplay art, tile packers, motion, effects, in-game music and cues in the three game directories. Their existing bank sets and game art build dependencies. | Launcher, maps, results, navigation, notices, trophies and interface dependencies. All of `arcade/`, banks 0, 7, 13–14 and 28–31, upper scratch RAM starting at $d700 and the signed tile area at $9000–$97ff. |

The shared files have separate functions. Leave Magic’s Present and FormatCard, Court’s makeCard, present and waveCard, and Puddle’s Results, Upload and pause text to 3A. Preserve the HUD color slots, approved masters, controller rules, scores, saves and all collision data. Use independent builds and disposable in-memory profiles.

## First pass through the collection

- **Magic** · Rooftops and Bell Tower make a distinctive place out of a few connected shapes. Keep those silhouettes and give flatter rooms a second plane of light. The little rivets and floor marks can become speckles. The link star is almost the same weight as a passing reflection. A frozen face and a shot crossing the ice need more separation. A seven-pop chain currently repeats a two-pose burst.
- **Court** · The Loading Dock shutters communicate from the edge without blocking the center. The other floors lack a similar sense of place. The lilac bolts, Nova inlay and crystals can all collapse into tiny points. The last two waves need more distinct danger, warning and reward shapes. The first bright instant of Nova can obscure the crown. Keep the boss and threats ahead of decoration.
- **Puddle** · The paired boars and rail cabs have convincing mass. The last three waterways share much of their surface, several decks look hollow and the helper tip can disappear against mint. The diving caps, approach lamps and lit gates must survive any repaint. Flooded Pens uses 242 and 254 patterns across two banks. Recover room first.
- **Sound** · The same-input capture shows repeated high seal pings, several near-continuous runs of very bright pop notes and a single bass voice competing with repeated auto-fire. Puddle has much more rest space. Keep room for warnings and use the pitches of the score to inform the cues.

The baseline controller run clears 18 rooms, 9 waves and 27 gates. Its peak object counts are 34, 40 and 11. Peak per line is 10, 10 and 7. The totals are 120,470, 87,990 and 10,300 after the extra replay. Keep the same timing and gameplay state under the same inputs.
