# GDD Arcade

This is the three-game Chromatic collection Joe made for Jessie. Open this repository root as the Codex project. Read README.md and docs/Roadmap.md, then the relevant game guide. The adventure, story plans and legacy worktrees are maintained separately. Never use them as the starting point for arcade work.

## Development

- Check git status and the current branch first. The authoritative collection is on `main`. Read the [handoff and physical checks](docs/Roadmap.md#final-handheld-acceptance) before release work. Older review branches, ROMs and RC1 are historical. Fetch and branch from current origin/main here for new work. Continue an active review on its own branch. Preserve existing edits.
- Use one primary checkout. Add temporary worktrees only when simultaneous work requires them. Retire only your own clean, merged worktrees after acceptance. Keep generated files under build or Review.
- Keep each direct game buildable and preserve the credits, original editable masters and cartridge limits. Keep the three approved names. Prioritize responsive controls, readable silhouettes, fair deaths and replayability. Check the full 160 × 144 screen during play and on result screens.
- Treat each stage as one attempt. A fresh attempt starts with three hearts, zero stage points and fresh temporary resources. Pause preserves play. Test a last-heart loss after two rescues, in Room 2 and at a boss. A must restart at 0/3, Room 1 or Wave 1 while keeping permanent progress. See [the gameplay reference](docs/Gameplay.md).
- For any menu, HUD or palette change, read [the arcade interface guide](arcade/Interface.md). Reuse the named roles in art/interface.py and run make check-colors.
- For menu work leave the games' controls, levels and scoring alone. Keep Select as the escape to the picker, protect saves and test input release. Never use a player's save for tests.
- Build and test the exact ROM using the instructions for your branch. Inspect actual emulator frames and audio. Distinguish emulator checks from hardware testing. Save review ROMs with source revision and checksum in ROMs/Review. On Joe’s Mac, the original Christmas cartridge and its build record live in `ROMs/Current Main/`. Verify the record against the tagged source and file before use.
- Keep personal saves, device data and unreleased working files out of Git. Joe decides gameplay acceptance, merges, publishing and cartridge writes. Never erase a save or flash a cartridge without his explicit request.
