# Dungeon Crossing

Light all three gold arches, in any order, on each of three screens. Mongo marks the gates you have reached. Try a clean run, then chase the session best.

- **D-pad** hops one cell per tap. A turn tapped during a hop is queued. Hold to repeat after a short delay. Boarding a raft stops the repeat so you can ride it. Tap again to leave.
- **A** retries immediately after a miss, advances from the results card or plays another round. **Start** pauses and resumes.
- **Yard** has four tracks and two safe banks. Watch the cart lights and line up with the arrows.
- **Canal** has opposing traffic and a moving raft. Board to the left of the gate you want, then hop up when it lines up.
- **Vault** opens with a three-track sprint. Use the bank to plan a transfer between opposite rafts. An edge marker, text and sound warn before the current sweeps you out.

A vertical hop escapes the old lane on takeoff and tests the new one at touchdown. Lateral track hops check contact throughout. The central eight pixels of Donut’s stance take cart hits. The two centre pixels must land on deck. The crown and tail are forgiving.

## Scoring

Each new row toward the gates earns 10. A close departure from a cart or a centred raft landing earns 20 more on a new row. Reaching a gate banks the crossing plus 100 and the remaining time bonus. The clock starts on the first hop and drops from 150 to zero by 10 per second. Take as long as needed. A clean stage pays another 100.

A miss costs the current crossing’s unbanked points and the clean-stage bonus. Completed gates and banked points survive. The session best updates when a gate lights. A new round shifts the opening phases. Reset or power-off clears the record.

## Build and replay

Use RGBDS 1.0.4, Aseprite CLI and Python with Pillow and PyBoy. From the repository root, run the following commands. As with the campaign, `RGBDS`, `ASEPRITE` and `PYTHON` may be supplied to make.

```sh
make crossing
python crossing/playtest.py --checks --images
```

The separate `build/dungeon-crossing.gbc` is a 32 KiB CGB-only, ROM-only cartridge. The matching map and RGBDS symbols are beside it. The target leaves the campaign build alone. The compiler reads the existing Donut, Mongo, main alphabet and rail fitting masters. The lane art, palette values, level data and hull tables are editable in [tiles.py](tiles.py). The shared joypad and impact sound come from the project’s [Valkir Dungeon sources](../CREDITS.md).

The playtest reads the lane clock to plan crossings. It uses joypad input for every move, exports `build/crossing-clear.json` as a list of frame counts and held-button sets, and replays that file from cold boot. It writes events to `build/crossing-frames.json` and optional native frames to `build/crossing-evidence/`. Pass `--rom path/to/copy.gbc` to check an identical review copy against this build.

## Feel passes and evidence

1. The first downward hop appeared to hang because the lift cancelled the movement. Shortened the vertical arc, moved input sampling later in the displayed frame, tightened repeat timing, stopped unwanted repeats on rafts and matched both sides of each cart to the same eight-pixel footprint.
2. Some Vault starts made a direct sprint awkward after a death. Timed the single and paired cars together, with an opposing train passing three times in two cart cycles. A model checked ten starting columns over all 1,024 first-round ticks at six rhythms, requiring two spare pixels. The largest interval between viable starts fell from 471 to 66 ticks. The edge cue now takes priority over score notices. A clean-stage award gives a reason to replay after a narrow clear.
3. Listening to the emulator recording revealed an almost inaudible hop click. Gave it a short rising pitch and softened the precision bell so the gate fanfare stands out.

The clean replay takes 3,513 PyBoy frames including card holds, scoring 1,150 after the Yard, 2,230 after the Canal and 3,390 at the finish. Six more runs exercise each gate order after a crash, a missed raft and carries off both edges. The checks cover A recovery, queued turns, holds, pause, repeated-hop scoring, same-session replay and best-score retention. The compiled hull checks cover 137,088 phase and position pairs.

In the clean run, every monitored map, attribute and OAM transfer matched its prepared data. No skipped logic ticks were observed. The busiest scanline used six of ten objects. The latest sampled end of logic was LY 120 before VBlank at 144. All traffic and boats are background tiles. The game uses short chip cues and has no music or persistent save. The test routes are scripted. Human reaction time, handheld readability, sound and hardware timing still need a physical playtest.
