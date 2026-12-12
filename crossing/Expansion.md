# Dungeon Crossing • expansion checkpoint

The original campaign and three-board trial remain in their earlier revisions. [Boards](Boards.md) records the proposed routes. [Art](Art.md) records the initial audit. This note preserves the test that informed the nine-board build.

## Four boards

The first build used the existing three-stage route, new Hatchery art and a temporary fourth stage, Platform 83. That station belongs at number five in the longer set. The original Canal and Vault stayed in for comparison. The four-board checkpoint is `72b8908`. Its direct-boot ROM has SHA-256 `a4712b1b16db9e46f325efc44d5d35f3bbccf4b9625eee277e656e19af3aa47c`. The tests in the following commit also exercise this unchanged binary.

- The first rushed run hit a goblin on the lower pair. Waiting, then holding through two openings, banked 330 at the center. Shifted the scroll backing toward cool ink to separate the bronze rear pose from the lane. Painted egg nests and feed into the pen rails. The earlier, louder fence made the waiting space harder to read.
- On the station a hurried pair of taps hit the back of the first train. After an A retry, two sidesteps on the middle bank and a pause for the upper pair gave 290 at the left arch. A later run at the right gate exposed how easy it was to follow a gap into the next train while looking at the pair above. Increased the rear lamp and kept the link visible across the full handcar gap. The independent reviewer reached the middle arch after waiting through two pairs. The pulse at the incoming edge led the nose by 28 or 29 frames on the measured tape.
- Inputs here were chosen in steps against actual PyBoy frames by development agents. The repeated controller routes below are separate. Neither reproduces first-time physical play.

## Measurements

The refreshed controller route took 4,614 emulator frames, scored 4,550 and showed 11 visible objects at peak, six on one line. The earlier demonstration took 4,617 frames and scored 4,510. A varied-phase test exposed a stale lane read in the planner when walking to the left end of the Canal. Sampling after the sidestep corrected the test. The ROM did not change.

- Showed 221,544 matches between the compiled contact and visible art. Exercised 54 cold starts across all six orders and nine additional delay patterns. Each run used all four boards, tested the first-frame A latch on each of four results cards and returned to board one with the session record intact.
- Checked all 28 prefetch steps on the recorded run, the two prepared tile maps, OAM, digits and logic cadence every monitored frame. Latest sampled logic line was 129 of 144. The palette upload ended at LY 147. Map uploads ended at LY 146 in PyBoy, so the hardware estimate must add the actual DMA halt.
- At standard speed a 16-byte transfer consumes [eight machine cycles](https://github.com/gbdev/pandocs/blob/master/src/CGB_Registers.md#transfer-timings). Map and attributes use two 576-byte transfers. Add 2,304 dots for the 72 blocks to a conservative three-line envelope through LY 146. That makes 3,672 of the 4,560 dots in ten blanking lines. The OAM wait loop is already in the envelope. Results uploads are 64 blocks or a palette instead. These are budgets, not handheld traces.
- The input-only tests leave the counters intact. A separate boundary fixture sets the two counters to 99,990 or 9,999,990, then uses ordinary hops. The first reached 100,360, the second saturated, and both survived a miss and retry with the correct digits.

## Production decisions

Carry the metal girder and signal look into the two rail boards only. Keep movement and gate rules intact. Preserve the larger outer opening on Flooded Pens. Join the pair with visible dust where the former carts left a tempting slit. Alternate vivid creature and machine silhouettes with long flat mint boarding lips. Show both ends of a diving deck and leave time to step back to the preceding bank. Assess each transfer at native size with Donut standing on the signal.
