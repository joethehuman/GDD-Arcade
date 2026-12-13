# Batch 3B · In-game art and sound

Approved at `5850f44`. The captures and measurements below describe the 3B review build. See [Batch 3 verification](Roadmap.md#batch-3-verification) for the integrated cartridge.

Baseline `daaa261` includes Court `49b48b8` and Magic and Puddle `0a486ee`. The clean Batch 2 build matches the approved SHA-256 `57ae1725a8d44d5e1d6c331a8e44315aca70ba65d0f9edb9e62ed351febe6da5`.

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

## What changed

**Magic Missile Mayhem** · A second plane behind each of the 18 rooms, stronger ledge profiles and one responsive lamp ink separate the route from the scenery. The 24 enemy poses, 16 glass cells and six sets of trim were redrawn. Donut plants her foot to cast. Her bolt reads across the glass. Linked seals have a star, expiring seals go violet and bursts expand in four steps. The fourth pop onward earns a crown. A grounded big clear ends in a bow and a raised paw, within the old timer.

**Royal Court Chaos** · Floors carry nine dim emblems. Crystals keep their cuts over either half of each emblem. Newcomers open from a brace or folded wings in the same live object slot. A diamond leaves a glint, Surge lifts two from the tiara and Nova opens in segments around the player. A shield stays readable through both rushes. Watch for the Keeper’s exposed rear and star, then the breakup into actual parts at the end of a duel. Darts, warnings and the collision centers keep their original timing.

**Princess Puddle Jumper** · All 31 indexed sheets were revised. Long mint rails mark support. A dark-edged paw tip and marks at both ends make the two-pixel test easier to read. The irregular warm traffic now has clearer feet, tread, dust, spokes or foam. Arch lights, hopping paws, drips, lamps and diving caps follow the existing motion. Flipped scenery stamps and repeated slats saved enough tile space for the nine waterfronts and four additional local effects.

**Sound** · Listen for six timbres across the waltzes, separate pitches for simultaneous pops and a lower answer on the large chains. Court pairs 12 response phrases with the existing bass, leaves a gap around urgent warnings, and gives the shield, crash, opening and shatter different sounds. The Puddle accompaniment comes in four ticks after the pluck. It yields its voice to hops and nearby bubbles. Gate chords turn on the second rescue and resolve on the third. No samples, external music or additional channels.

## Review findings and corrections

The second pass picked out the orange furnace behind a possible landing and the diadem behind the final jump. The furnace is darker and the diadem now uses amethyst. The last large chain had room for a short salute before its card. Court’s repeated dash masked quieter notes and the first Puddle accompaniment landed directly on the lead, so the dash lost one step of volume and the strings now enter separately. A larger Magic sheet delayed the ready prompt by one frame. General DMA of the final 79 patterns during LCD-off startup restored the original timing. Seventeen single-frame Select trials around the launch returned to the picker. A held A through the map still requires release.

## Evidence on the collection ROM

Review SHA-256 is `52f3c0ec15bffb90929efa6812557dd52905ee1f098f53fd06dffa02098d8308`. The image is 524,288 bytes. No player data or hardware was used.

| Game | Matching active updates | Peak objects per frame / line | Latest observed logic line | Unsigned pattern span in banks 0 / 1 | Free bytes in home bank |
| --- | ---: | ---: | ---: | ---: | ---: |
| Magic | 5,463 | 34 / 10 | 77 | 178 / 207 | 3,616 |
| Court | 13,634 | 40 / 10 | 118 | 253 / 256 | 2,050 |
| Puddle | 10,794 | 11 / 7 | 137 | 240 / 247 | 7,102 |

The 43,142-frame controller recording starts at cold boot with disposable SRAM. In a separate observation pass at the input routine, all 29,891 sampled active updates matched the baseline in frame number, game tick and selected gameplay bytes. These include positions, actor states, cooldowns, points and lane data. All 18 Magic room data files matched. No active Court shot went missing in 25,787 observations, including 3,811 in wave 8 and 2,302 in wave 9. PyBoy and Binjgb earned the same 36 clears, 18 trophies and six matching save records including checksums and markers. The latter also reloaded them cold. The score totals include the scripted replays.

- Magic’s two 18-room direct routes verified every pattern against VRAM after every room, the single-pop and chain totals, jumps, pause, death and retry.
- Court’s direct object checks observed two routes over 24,630 updates. The rematch corner, Dock and retry checks also covered eight complete second locks and 18 retries during development.
- Puddle’s direct run checked 515,304 contact positions, the 72 transfer pages, all nine music loops and the escape and loss paths on both diving boards. Those loss trials reached eight objects per scanline. [The cartridge check](../crossing/visibility.py) read 320 moving phases and 50,232 paw positions from the collection. All five contact pages and the gate and lane records on each board matched the prior ROM.
- Inspect the compiled images and audio on a real Chromatic before a cartridge decision. A CGB can draw at most 40 objects and ten on one line. Optional dust, sparks, glints and inner arcs can yield. The outermost unsigned Court pattern ends at $8fff. The tightest Puddle board is now Royal Regatta with nine slots free in the second bank. Flooded Pens has 37 and 25 free. The reported scanlines are emulator observations. Hardware timing remains unverified.

## Handoff to integration

Both approved branches started at `daaa261`. The integration at `506b74a` retained the changes from each branch in all five shared files.

| File | Keep from 3B | Keep from 3A |
| --- | --- | --- |
| Makefile | Game art and music dependencies | Arcade dependencies |
| magic/display.asm | Boot pattern copy before InitGraphics, gameplay draw after DrawCat | End of InitGraphics, Present, FormatCard and the early card dispatch in Draw |
| survival/display.asm | Hero accent lighting and shutter upload | Quiet cards, result, pause and rank presentation |
| crossing/main.asm | Animation and sound variables, Spawn | Upload and pause or card restoration |
| crossing/render.asm | Moving actors, warning marks, landings and gates | Results dispatch |

Recheck object transfers, signed tile boundaries, Dock clear, the three pauses, record banners, Select release and saves after further changes to either side of these interfaces. Keep the temporary Magic transfer within its empty room buffer and the Court stub at $d240. Its code returns to the game bank before any profile call. Retain the upper interface scratch space and the card palette roles.
