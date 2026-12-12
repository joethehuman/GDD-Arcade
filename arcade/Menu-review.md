# Collection menu review

Private branch arcade/menus based on b4eecd5. Only the combined cartridge uses the checkpoint hooks. The original adventure, the three direct cartridges and the previous collection checkout are separate.

## Controls

A or Start skips the dedication to the illustrated title. The title waits indefinitely. A plays and B opens Achievements. Choose a game with the D-pad. Select opens the same gallery from the picker. B returns to the title. Every game opens its own map with its next checkpoint selected. The crown is the cursor. Mint check marks are cleared stages. The diamond marks the next stage when browsing earlier stages. Choose A to play, continue or replay. B goes back. Select in a game always returns to the picker. The last row stays selected until reset.

## Progress

One shared profile. Each game's 16-byte payload has two alternating copies in the first 192 bytes of bank 0 of 8 KiB MBC5 battery RAM. The payload contains a checkpoint number (0 empty, 255 finished), best score, game fields, phase and generation. A two-byte rolling checksum and a final commit byte protect the prior copy. The payload does not contain executable addresses. The menu rebuilds the nine milestones from the three clear counts.

Room clears preserve the score and run chain. Wave checkpoints preserve score, XP, chain record and powers, including a pending upgrade. Crossing checkpoints preserve banked gates, points and misses. Active jumps, combat and unbanked points restart at the checkpoint. Best scores persist on checkpoints and Select. Replays start with a practice score and use a standard earned loadout in the arena. A replay ends after one stage and never changes persistent progress or records. Completed games remain open for single-stage replays. No erase, additional profiles or fresh full campaign reset in this review.

Use a separate save file for this cartridge. The original review cartridge used no external RAM. Verify battery-backed SRAM support and persistence on the intended physical cartridge before release.

## Verification

Build with make arcade and run make arcade-report and make check-menus. The latter uses a temporary ROM, all three full controller routes and real PyBoy power cycles. It probes locked levels, scores, all nine achievements, restored checkpoint data, replay isolation, a pending upgrade, a rescued gate and a torn write. The earlier check-arcade tools assume immediate launches, the old auto-advancing title, session-only scores and pixel-identical result cards. They remain historical baseline checks, not acceptance tests for this interface.

The review build used the existing PNG exports in the original worktree for unchanged Aseprite masters because the batch editor would not start here. The normal build still exports the masters with Aseprite.
