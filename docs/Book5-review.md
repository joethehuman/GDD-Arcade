# Book 5 · Integrated play review

**December 20, 2026 · Private Chromatic review for Joe.** The cartridge carries all three approved games. Gameplay and balance are unchanged from the individual reviews. Physical acceptance is open.

[Current ROM and rebuild](../README.md#reproduce-from-committed-sources) · [Handheld checklist](Roadmap.md#final-handheld-acceptance) · [Rules and stage index](Gameplay.md) · [Packaging handoff](Book5-packaging.md)

## Cartridge checks

The three branches each had one commit after `a27eae3`. The combined cartridge at `6e9ba96` has SHA-256 `bd5e0a9cb6ca09505c4845fe9f3e954a3e43302160a49ef19eabe0cf966e49f8`. Use the main commit in `ROMs/Current Main/Build.md` to identify the delivered source. That record links the private recordings, input logs, test results and native screens.

| Area | Evidence on the combined ROM |
| --- | --- |
| Source | Each game's collection object and standalone ROM matched its approved branch byte for byte. All 72 previous Aseprite masters survived unchanged. The [inventory](../arcade/Masters.md) adds eight. |
| Maps and results | 486 full frames across all 27 stops matched their respective branch with current and cleared progress. Five complete routes covered River Palace and both final stages of Magic and Court. All 15,466 recorded 160 × 144 frames, corresponding raw stereo and resulting save images matched the branch cartridges in PyBoy. |
| Switching | [Eight mixed launches](../arcade/check_book5.py) exercised all six directions between games, the Court speed change and the return from the hunter sheet to Championship. All 544 sampled play, pause, second-room and return frames matched fresh launches. |
| Progress | Buttons earned all 27 clears and 18 trophies. A disposable full save earned on the previous main kept every profile, best, star, purchase and equipped power through all three launches. Earlier Magic credit, interrupted writes, failed verification and reboot were checked separately. |
| Attempts | Last-heart losses after two rescues, in Room 2 and at all four bosses reset the whole stage. Leaving and restarting also restored three hearts and zero points with permanent progress intact. Pause preserved the run. All four River Palace starts passed all six gate orders. |
| Ending | Each game worked as the last of 27, including verified saves, the Grand Champion card, credits, replay and held-button release. |
| Second emulator | Binjgb launched and exited all 13 practice starts and reproduced all five final saves. To select the same River Palace layout, one idle frame moved from after launch to before A. The starting layout depends on the divider. All in-play buttons were identical. |

The [bank report](../arcade/README.md#cartridge-and-banks) leaves 1,870 fixed bytes and 14 bytes of HRAM. Bank 29 has 146 bytes free. River Palace has one spare unsigned tile per VRAM bank. Court fills the second bank. Magic and Court both reach the ten-object scanline limit. The late Court sample logged 149,018 active updates with no detected frame gaps and peaks of 39 objects and logic line 114. The two Magic routes through each of the last four rooms peaked at 36 objects and line 116. A Binjgb Palace clear peaked at 13 objects, nine per line and logic line 67. Keep the existing budgets and collision checks. Hardware margins still need a physical check.

## Royal Court Chaos

**Championship is the clearest difficulty spike.** The late swarm can use up the margin for the duel. The fight itself was at least as important. The sample found room to dodge every recorded late-wave hit, though a narrow exit can be hard to see on the move.

| Stage | Reached Wave 5 | Hearts entering Wave 5, 1 / 2 / 3 | Reached boss | Boss hearts, 1 / 2 / 3 | Cleared | Fast Cast / Mongo / Dash Blast clears |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 7 · Pen Break | 10/12 | 0 / 3 / 7 | No boss | — | 8/12 | 4 / 2 / 2 |
| 8 · Championship | 11/12 | 6 / 0 / 5 | 8/12 | 0 / 4 / 4 | 4/12 | 3 / 1 / 0 |
| 9 · Hunting Grounds | 9/12 | 4 / 2 / 3 | 7/12 | 0 / 1 / 6 | 6/12 | 3 / 2 / 1 |

### Where hearts went

- **Pen Break.** Loose Animals dealt 26 hits and two losses right away. Ringleaders dealt 11 hits, six from runners. The break after Wave 4 restored six hearts across the ten survivors. Lockdown averaged 6.5 enemies and peaked at 13. Knights caused all 18 hits and both deaths there. The four pincers and three flights make very different demands on the same escape lanes.
- **Championship.** One loss in The Night Shift. Royal Guard dealt 14 hits in 11 runs, seven from Knights and five from runners. Three runs reached Feeding Frenzy on one heart. Its 36 enemies dealt six more hits with just one pickup offered. Six runs started Last Call on one. All six found a heart in the first two seconds. Three died before the bell. None starting on three died in that wave.
- **Last Call.** Five enemies on average, 13 at peak. Twelve of 15 hits and all three deaths came from Knights. The second sprint at 14 seconds calls a runner and a pincer amid regular entries. In 10/11 runs nine enemies arrived in the 60 ticks spanning 24 ticks before the cue and 36 from the cue onward. Deaths came at 13, 13 and 9 seconds remaining. One of the two at 13 had seven enemies within about 32 pixels. The other had just one that close. The burst deserves attention without assuming that all hits were caused by crowding.
- **Hunting Grounds.** Hunting Season dealt 17 hits and two losses. Hunter Killer dealt nine hits. Ambush averaged 6.35 enemies, peaked at 14 and dealt 11 hits, seven from Quill. One run ended there. The Last Hunt dealt seven hits including four from Quill and ended two runs. Quill’s committed leap near the wall produced the narrowest escape in the sample.

### Recovery and the first rush

[Pen Break](../survival/Waves.md#stage-routes) heals after Waves 2 and 4. The final two stages heal after Waves 2 and 5. A fresh pickup opportunity opens in Waves 1, 3 and 5 and again in each of these duels. A chance can carry forward. It still needs a drop and a collection.

Four of eight Championship survivors finished Wave 5 on **one**. The bell immediately brought each to **two**. No surviving run began either boss on one. The HUD agreed with the live heart count. The previous main had the same pre-boss heal. Its Championship was Stage 9 and had a longer lead-in. We cannot reconstruct an earlier handheld death from these tests.

The Champion's first hit landed a median 3.3 seconds into play. The fastest return to one heart was 1.72 seconds, followed by a pickup and defeat at 5.14 seconds. All eight Champion runs collected a boss heart. Four still lost. Of 23 hits, nine came during rushes, six while the star was lit and eight in approach or brace. Twenty occurred within 16 pixels of a movement boundary. Attacking a crashed Champion can still cost a heart. VRAH’s open shell is safe.

### Does knowing the signals explain Stage 9?

The lead-in to VRAH was shorter, a median **70.0 s** against **84.1 s** for the Champion, including breaks and the Favor choice. Fewer runs reached VRAH, but six of seven arrived full. The winning duels lasted a median 16.8 s against 12.4 s. VRAH gives 30 ticks from lock to the first landing and 25 on the return, then a safe 66-tick opening. The Champion signals early but normally fixes aim just 6, 6 and 4 ticks before each rush, earlier at close range. Its 54-tick opening pays triple and still requires spacing.

Replaying the same paths to the boss with a simple circle-and-attack response gave **1/8** wins against the Champion and **4/7** against VRAH. Responding to stripes, marks and thorns gave **4/8** and **6/7**. Both variants recognized the star. Knowledge helped on both fights. Even when ignoring the special tells, this controller found VRAH more forgiving. There is no convincing evidence here that Stage 9 is easier than Stage 7 overall. The [original controller](../survival/Book5.md#timing-and-pressure) had 5/9, 4/9 and 8/9 clears. Only the Stage 8 dip repeated.

**Powers.** Across all three stages Fast Cast cleared 10/12, Mongo 5/12 and Dash Blast 3/12. Fast Cast was the most forgiving. Mongo and Dash Blast can win, but the sample does not support calling them equally easy. In a separate paired check, backing off during the Champion's star and casting from a short distance won 5/8. It turned both Dash Blast failures into clears, gained one Fast Cast win and cost one Fast Cast and one Mongo win. Timing and approach matter. Both Dash Blast entries had started with three hearts and originally lost with only 13 and 12 boss HP remaining.

### What to try after the handheld pass

1. **Play this build unchanged.** Compare the same power through Stages 7–9. Note the end of Royal Guard, start and end of Last Call, boss preview, first rush and first star. If the preview or first playable frame actually shows one heart, capture the transition for a recovery check.
2. **If the 14–13 second squeeze repeats, test one narrow change.** Space the two flanking arrivals attached to the second Last Call sprint farther from the runner, by about half a second for a first comparison. Keep the 22-second clock, roster, 9-second pincer and duel. Check that the later crystal lane still reads cleanly. Compare losses in that window and hearts at the bell.
3. **Keep the scheduled recovery for now.** The heal reliably gets survivors into the fight. Moving the last pickup earlier buys little for the six one-heart starts that collected it almost immediately. If two- or three-heart attempts consistently end before a first star, examine the first charge’s commitment time at the wall separately. Avoid changing both variables at once.
4. **Hold Stage 9 and the upgrade values.** Compare an experienced Dash Blast approach with Fast Cast before changing either. A faster, more readable last duel can reward practice. Revisit only if human runs repeatedly skip the second leap or one power stays uncompetitive after learning the signals.

### How to read the numbers

Thirty-six full attempts, four per stage per MAX power. Two routes prioritized pickups with Crystal Magnet, two circled with Quick Dash. Controls sampled rendered sprite and background tile IDs on a six-pixel position grid. They considered up to three nearby ordinary enemies within about 54 pixels, the visible gauges, loot, crowns and attack signals. Decisions came every 10 or 13 frames with ±2 frames of variation, another four or six frames of held input within that interval, occasional hesitation and wrong turns. The controller had no hidden timers, enemy table, future spawns or boss HP. It recognized overlapping sprites and collected 95 of 97 heart offers. Real players may miss more. An independent observer read game state for measurement. The 15 paired cue comparisons and eight spacing checks reuse the wave paths and are excluded from the 36.

All 8,438 observed enemy entries respected 48 pixels of separation on at least one axis. For each of 68 Wave 4–5 hits, including eight deaths, a diagnostic replay restored the same state 12 and 24 frames earlier. It reproduced the original hit before trying each of eight headings through 18 frames past contact. At 12 frames, about 0.20 s, every hit had a direction that took no new damage without a fresh button press. Sixty-five had at least three. Existing dash momentum or protection could carry through. In the tightest Championship death, both actions were recharging. Down, down-left or left worked. A wall-side Quill hit left only up. These short replays cannot measure how often someone will spot the exit or survive the next group. Human clear rates remain unknown.
