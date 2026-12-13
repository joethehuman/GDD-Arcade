# Goddamnit Donut Arcade · v1.0-rc1

December 13, 2026 · Private candidate for Jessie · Pending physical testing

[Private GitHub release](https://github.com/joethehuman/GDD-Arcade/releases/tag/v1.0-rc1) · [Build and verify](../README.md#build-and-verify) · [Hardware checklist](Hardware-checklist.md) · [Playing and saving](../arcade/Menu-review.md)

## Identity

| Item | Value |
| --- | --- |
| Release source | Git tag `v1.0-rc1` |
| Approved game source | `2e8bd245ac6106eeac7675ac8972e12a60d106b9` |
| Integrated base | `8d8a5ad` |
| ROM SHA-256 | `42c77e23cd68fe1760bad8ad743edfb5bb69452cf2f4277616fcdd4ac21e8612` |
| Cartridge | `DONUT ARCADE` · color only · MBC5 + RAM + battery · 512 KiB ROM · 8 KiB SRAM |

RC1 preserves the approved [Batch 4](Batch-4.md) game byte for byte. The collection includes the dedication, three illustrated maps, 18 rooms, nine waves, nine boards, 27 gates, 18 trophies and the original personal ending. The release includes a standalone offline HTML player with sound, lossless 160 × 144 screenshots and a hardware checklist. Keep the gift and its materials private.

## Release checks

- A fresh archive regenerated 61 editable masters. The four resulting ROMs matched the tested outputs. Only the combined cartridge is distributed for play.
- PyBoy and Binjgb reproduced the controller route from empty RAM through all three games, replays, all trophies and completion. Both ended with identical 8,192-byte saves. After opening Grand Champion, 17 other stars survived a cold boot. Totals including replays were 120,470 for Magic, 87,990 for Court and 10,300 for Puddle.
- The 43,142-frame replay matched the approved run, including 64 native captures and the picture, audio and object hashes over 27,334 gameplay frames. No LCD-off sample appeared after boot. The [Batch 4 measurements](Batch-4.md) cover the filmed interface, sound loops, input release and timing.
- The controller checks exercised pending and edited ranks, two saved boards, restart cancellation, failed and interrupted writes, older records, CRC recovery and individual trophy reads. All save tests used disposable data. A fresh record earned in the Batch 1 ROM loaded at 740, improved to 1,870 and credited 1,130. Batch 2 and 3 test profiles loaded without a write.
- The loader retains the `$d2` profile format and all six existing record slots. Unread markers occupy 54 separate bytes. An interruption during a marker update may lose or retain a star. Earned trophies, scores and checkpoints are independent. Older cumulative scores stay separate.

## Resource and hardware review

The ROM uses 282,772 linked bytes. The fixed bank has 4,669 bytes free after the vector reserve. WRAM0 has 192 bytes free, WRAM bank 1 has 1,113 and HRAM has 26. The battery bank has 7,114 unallocated bytes. Header, mapper, checksums, bank ownership and unused ROM fill passed.

| Game | Peak objects per frame / line | Unsigned tiles in banks 0 / 1 |
| --- | ---: | ---: |
| Magic Missile Mayhem | 34 / 10 | 178 / 207 |
| Royal Court Chaos | 40 / 10 | 253 / 256 |
| Princess Puddle Jumper | 11 / 7 | 240 / 247 |

Court reaches both sprite limits and fills the second unsigned tile bank. One Court replay began one emulator frame later than on the Batch 3 base. No skipped active update was observed. The crossing check covered 320 moving phases and 50,232 paw positions. Physical controls, screen, speaker, transition timing and battery retention remain to be verified on a Chromatic.
