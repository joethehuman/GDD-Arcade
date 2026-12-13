# Batch 4 · Final presentation

Private review for Joe. The starting point is integrated main `8d8a5ad`. The last cartridge change is `9101469`. The [player guide](../arcade/Menu-review.md) describes controls and persistence. The [technical guide](../arcade/README.md) covers the memory layout. Follow the [build instructions](../README.md#build-and-verify) to reproduce all four cartridges.

| Cartridge | SHA-256 |
| --- | --- |
| 512 KiB collection | `42c77e23cd68fe1760bad8ad743edfb5bb69452cf2f4277616fcdd4ac21e8612` |
| Magic direct | `d620e9cf063788a25a8a6e0a370e294eea0e2eadd970b8039596d69e59c96b99` |
| Court direct | `3e46d00da9837faf4818b818d87fd4160256bca1e73962d56a0cac2ae6bb440c` |
| Puddle direct | `3914c178abf862610f8ddff8841fad13c3df0eb8f5b6441dd30152f165980447` |

## What to look for

- On the selected row, empty segments stay plum. Each mint segment is one clear. The crown covers game loads and returns while the LCD stays on. A held button still needs a release.
- [Results](../arcade/scorecards.asm) put the attempt in large numerals. Replay Moon Court from 740 to 1,870. The card credits 1,130 to the original 4,190, giving 5,320. A second 740 shows the 1,870 stage best and leaves the total untouched. The sum rule remains on the picker and clear cards when the ribbon is free.
- Keep an eye on Donut in Sand Castle, during a dash through Nova and on a moving crate. The [indexed source](../art/Dungeon-Tiles.aseprite) and pose geometry are unchanged. Shared ink, gold in every Court state, quieter seal rims and a separate Surge bolt palette provide the contrast. Magic teaches in the opening rooms, then favors counts and immediate cues. The [waterfronts](../crossing/Art.md) distinguish the crescent skyline, station clock, gear train and fish. The lower amber Express retains its old footprint.
- The [trophies](../arcade/trophies.py) retain all 18 names and conditions. The dedication, portrait and Grand Champion inscription stay intact. Look for Jessie's part in Spellbound and Donut's objection to delivering the tuna. The [optional unread markers](../arcade/Menu-review.md#unread-trophies) survive a cold boot. The current save format, slot offsets and CRCs stay put.
- Listen for lower picker and confirmation notes in the opening key. A first trophy read gets the answering chord. Grand Champion gets the full opening signature. Leaving a card always takes priority. A new best adds a low note to Magic or Court. Puddle leaves its resolving bell alone and uses the other pulse for the lower answer. The last gate already has both voices.
- The six Magic timbres, twelve Court arrangements and nine Puddle melodies are preserved. Court's last win has a longer cadence. The [Puddle plucks](../crossing/music.asm) get a three-frame attack and longer tails on sustained notes. Hops, flashes and nearby warnings still duck the lead. The reply still yields its pulse channel to movement and bubbles.

## Evidence

The integrated controller check in `make check-menus` covers the six record slots, 36 stages, 27 gates, all 18 trophies, pending ranks, power reallocation, retries, held inputs, multiple crossings, restart, migration, corruption and interrupted writes. Its resource checks use the actual linked images. A separate forced write failure produced **NOT SAVED**. A capped score credited only the displayed gain, including +0 and +10. Eight prior profile snapshots loaded without writes or surprise notifications.

The review used the same 43,142-frame controller sequence for the starting ROM and candidate. PyBoy and Binjgb agreed on all 8,192 bytes with the same empty starting RAM. A cold reload kept 17 unread trophies after the personal card was opened. The six completed score records match the starting ROM. Totals include the replay route.

| Game | Stages | Total | Most visible objects / line | Highest sampled gameplay LY |
| --- | ---: | ---: | ---: | ---: |
| Magic Missile Mayhem | 18 | 120,470 | 34 / 10 | 77 |
| Royal Court Chaos | 9 | 87,990 | 40 / 10 | 119 |
| Princess Puddle Jumper | 9 | 10,300 | 11 / 7 | 137 |

The 27,334 matched gameplay frames have identical object tables after restoring the old Surge bolt palette index for comparison. This covers positions, tile IDs, priority, flips, ordering and every other attribute. No consecutive active update skipped a logic tick. Puddle reached LY 128 at a gate. The collection [visibility check](../crossing/visibility.py) verified 320 moving phases and 50,232 paw positions. All 104 ride phases matched the old pixels. The only moving lane art change was the Express. The direct Puddle sound check went through all nine loop boundaries, pause, resume, loss and retry using the existing clear tape.

For 42 individual one-frame Select timings during startup, all three games returned to the picker with the profile intact. Both emulators displayed stable crown frames. Fresh launches used six, five and seven crown frames respectively. On one later Court replay the first active state appeared one host frame later than on main. The matched gameplay windows and resulting records agree.

The review movies use the native 262144/4389 frames per second and sound captured with the same emulator ticks. The game films join stages in map order. The interface tour uses chapter cuts and disposable progress from controller play. It includes power cycles with a banked gate and three unread prizes. The gallery pairs native 160 × 144 captures and includes a separate inspection of linked character tiles. For music comparison, Puddle's two quiet-bank samples on boards 1 and 6 rose approximately 3 dB in the emulator. Export used one fixed gain across all games.

## Remaining review

This is an emulator-verified candidate for private review. Check fast reversals, the crown handoff into double speed, a crowded dash near a boss tell, late diving decks and the final bell on the Chromatic. The physical screen, speaker, buttons and battery-backed save retention have not been tested here. Use a disposable save if Joe authorizes a cartridge test. Joe decides acceptance and release.
