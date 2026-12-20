# Princess Puddle Jumper · nine stages, 27 rescues

One screen holds ten columns at x8, 24, 40, 56, 72, 88, 104, 120, 136 and 152. Width is 160 pixels and height is 144. The top row shows three hearts, stage, gates and score. The bottom row carries buttons and clock, or the current rescue and award. Gold gates start at y8. Donut starts under column 5, center x72 at y120. The six lane centers from the start toward the exits sit at y112, 96, 80, 64, 48 and 32. A or Up goes forward. B or Down goes backward. A fresh direction commits one 16-pixel hop in eight video frames. Keep the last deliberate turn buffered while airborne. A held direction repeats after 16 frames and then every ten. Holding stops on a ride. A new tap can leave immediately.

## What carries over from the classics

The important reversal in [the original arcade crossing](https://www.technologyuk.net/computing/computer-gaming/gaming-landmarks-1960-1985/frogger.shtml) comes at the median. An approaching object used to mean wait. On the river the player needs to catch it. The direction of the last ride also changes which exit is difficult. The [Parker Brothers instructions](https://www.hasbro.com/common/instruct/Frogger%28Colecovision%29.PDF#page=3) show another useful escalation on the console version. A temporary platform warns, disappears and reappears. It adds a decision even when all speeds stay constant.

The [Crossy Road developers](https://www.thumbsticks.com/crossy-road-how-hipster-whale-reinvented-free-to-play/) describe the loss of control with forward-only input and fatigue from repeated gestures. Give a player the choice between holding through a clear stretch and tapping out a precise sequence. Let an ordinary mistake cost just the current climb. A pale, two-pixel tip beneath an upcoming ride marks the current line of travel. The deadline begins at spawn. The speed bonus begins at the first hop.

## Shared rules

- Land from above or below and the destination is tested on touchdown. A vertical departure vacates immediately. Horizontal motion through traffic tests every frame. A threat fills columns 1 through width minus 2 of its cel. It catches any overlap with x−4 through x+3 at the paws. A ride supports x−1 and x on its bright lip. A landing center must be at local x3 through width minus 3, except on the crate. Its painted corner lugs widen the lip by one pixel at each end, so the 40-pixel crate takes centers x2 through x38 and the shorter crate takes x2 through x26. On water a sideways hop inherits the deck's motion. Step onto a safe bank and the landing centers on the nearest column.
- A rider remains on screen at center x4 through 156. Ride off either side and lose a heart. The outgoing side warns visually and audibly. A gate accepts a center within eight pixels. Aiming at stone or an occupied gate blocks the hop. Hop to all three gold gates in any order to clear. Donut leads Carl, then Mongo, then herself. The first occupied gate shows the heart boxers, the second a pink Mongo and the third a gold tiara. The header counts rescues. The footer briefly names each rescue and includes the time bonus in the award. In the collection, A advances through stage 8. After 9 it returns to Games or offers the ending. Start replays a clear and B opens the map. At the last standalone result A starts another run. During play Start pauses and Select leaves the combined game.
- Award 10 per new highest row including the gate, 20 more for a close departure or a centered ride at a new row, 100 per rescue, 150 dwindling by 10 every 60 frames after the first hop, and another 100 on a third rescue without a miss. A safe takeoff within five pixels of a hazard or a landing within five pixels of deck center qualifies. One precision award per new row at most. No credit for going down and redoing it. A board pays at least 510 points. The per-stage upper bounds are 1,300 for four moving lanes, 1,360 for five and 1,420 for six. Three stages have four, five have five and one has six, for a total ceiling of 12,120. These caps assume the full speed award on every rescue and may exceed an achievable score. Every miss forfeits the clean bonus and clears the failed trip’s provisional score, centered landings and furthest row. Claimed gates and their points survive only while hearts remain. The stage best stays safe. The collection saves the record and skills together only after all three. The standalone session best updates at each rescue.
- Start freezes the current crossing, including in mid-hop. The pause menu opens on Resume. Restart Stage shows gates and points lost, including provisional points. Press Down again from Cancel, release and tap A. B cancels, Start resumes and Select exits. Restart, Select and power-off abandon the current attempt. Restart restores the traffic phases and selects the next arrangement on boards with grouped rides. The earlier best, permanent unlocks and earned trophies survive.
- Each crossing gets 60 ticks per second. The final three seconds have audible ticks. The launch must occur before zero. Finish any hop already in progress before counting a timeout. Every miss starts the next crossing at x72 on the original dock, with the full countdown and speed award. With a heart left, this happens automatically after the 16-tick impact. The last heart brings up the loss card. A begins a new attempt with three hearts, 0/3, zero stage points, fresh bonuses and no skill progress. Restore all three gate graphics. Traffic keeps its phase and grouped rides rotate to the next layout.
- Scores use three little-endian packed decimal bytes, each unit worth 10. Live score includes pending progress. Best excludes it. Seven digits accommodate 9,999,990 without carry into the next field. Saturate at that value. The former four-digit Crossing HUD would fail above 9,990 even with a healthy binary accumulator.

## Reading the layouts

Each entry gives **name, width / pitch, signed speed, starting phase** for the first arrangement. A plus between widths indicates multiple deck sizes. Read from the bottom up in play, left to right here. Width and pitch are pixels. Positive moves right and negative moves left. Divide speed by 16 for pixels per frame. The phase is the source pixel under screen x0. A deck whose left edge is at source position D appears wherever the source under x equals D. For a starting phase P and speed S the source under x after t active ticks is `(x + P - floor(t × S / 16)) mod pitch`. On the direct cartridge, completing a run adds 11 to a five-bit offset shared by traffic and Freight Landing. The offset cycles after 32 rounds. In both builds the grouped rides use four authored starts per stage. Launch timing supplies the initial choice. Each new grouped stage, deliberate stage restart or A retry after losing all three hearts advances the sequence by one. This changes starting phases, one row’s spacing and, where applicable, which pontoons are marked. On a last-heart retry the traffic stays where it stopped.

Each stage has six lanes, at most two intermediate banks and an active last lane. Banks span the full display. They give room to wait and change columns while the clock runs. Only a completed rescue secures points. Pauses, impacts and rescue jingles freeze the lanes. The arrangement stays put through ordinary recovery, a timeout with hearts left and all three rescues. A deck keeps the same speed, direction and markings for the entire crossing.

| Stage | Seconds | Gate centers in pixels | Lanes from spawn to gates |
| --- | ---: | --- | --- |
| 1 · Mongo's Hatchery | 18 | 24, 72, 136 | Goblin 24/96 +7 82 · Goblin 24/96 −8 32 · Bank · Tuskling 24/88 +8 12 · Bank · Grub 24/96 −9 70 |
| 2 · Freight Landing | 17 | 40, 88, 136 | Dozer 32/88 +12 66 · Bank · Engineer 24/80 +10 3 · Chopper 32/72 −15 51 · Bank · Crates 40/80 +9 20 |
| 3 · Flooded Pens | 16 | 24, 88, 136 | Tuskling 24/96 −16 22 · Vespa 24/80 +16 46 · Tuskling pair 56/96 −16 6 · Bank · Crates 40/256 +7 27 · Plank 32/256 −14 49 |
| 4 · Over City | 15 | 24, 88, 120 | Lemur 24/72 +15 24 · Wagon 32/64 −15 52 · Lemur 24/72 +4 8 · Giraffe 56/80 +14 56 · Bank · Canopy 48+32/256 −16 20 |
| 5 · Platform 83 | 14 | 24, 72, 136 | Jikininki 24/56 −16 20 · Red Line 32/72 +16 66 · Bank · Monorail 32/72 −16 25 · Drek 56/96 +14 58 · Monorail 32/72 −16 10 |
| 6 · Iron Tangle | 13 | 40, 88, 136 | Red Line 32/72 +16 48 · Drek 56/96 −15 4 · Jikininki 24/96 +3 10 · Nightmare Express 40/96 +16 32 · Monorail 32/72 −16 43 · Jikininki 24/96 +16 44 |
| 7 · Gnome Fortress | 12 | 24, 72, 120 | Biplane 24/48 +15 31 · Bank · Pontoon 40/256 −7 35 · Bank · Crates 40+28/256 +16 4 · Pontoon 40/256 −10 29 |
| 8 · The Akula | 11 | 40, 72, 136 | Octo-Shark pair 56/88 −15 74 · Big Boy Blue 32/72 +16 22 · Bank · Pontoon 40/256 +7 8 · Plank 32+24/256 −18 41 · Cargo 40/256 +12 31 |
| 9 · River Palace | 11 | 24, 88, 136 | Fish pair 56/88 +16 44 · Skiff 32/64 −16 9 · Naiad 24/88 +16 56 · Jungle bank · Pontoon 40/256 +10 22 · Plank 32+24/256 −20 104 |

## Reading a group

[GROUPS and STARTS](tiles.py) are the exact geometry and phase tables. Row 1 is nearest the gates. Every grouped row has three decks on a 256-pixel loop. Each list below gives the open water or air **after** each deck, counting from source x0. Starts 1 and 3 use the first list, 2 and 4 the second where present. Width and gap are measured from cel edges. Use the mint lip to judge contact.

| Stage | Row | Ride | Gaps in pixels | Alternate |
| --- | ---: | --- | --- | --- |
| 3 | 2 | Crates | 40, 48, 48 | |
| 3 | 1 | Timber | 24, 64, 72 | 64, 32, 64 |
| 4 | 1 | Canopies | 16, 72, 40 | 72, 16, 40 |
| 7 | 4 | Pontoons | 40, 24, 72 | |
| 7 | 2 | Crates | 16, 68, 64 | 76, 24, 48 |
| 7 | 1 | Pontoons | 32, 64, 40 | |
| 8 | 3 | Pontoons | 32, 64, 40 | |
| 8 | 2 | Timber | 24, 72, 72 | 80, 24, 64 |
| 8 | 1 | Cargo | 24, 64, 48 | |
| 9 | 2 | Pontoons | 24, 56, 56 | |
| 9 | 1 | Timber | 16, 80, 80 | 80, 24, 72 |

## The nine routes

### 1 · Mongo's Hatchery

Goblin scavengers dash in opposite directions. Beyond them, a Tuskling Knight gallops past the first bank and a Brindle Grub wriggles across the last stretch. All have the same short contact width. The two opposite opening lanes teach waiting and a short held burst. Successive full-width banks make it safe to look up, choose a gate and change plans.

For the middle gate, time a straight run at x72. For the left, start one column over at 56, shift to 40 on the first bank and line up at 24 on the second. For the right, start at 104 and use the last bank for the final sidestep. Leaving just behind the sack earns the same precision as slipping in front of the snout.

### 2 · Freight Landing

Hooks and striped decking surround the loading channel. The first Murder Dozer leads with a bright spinning wheel and has a long trailing tread. Let both clear. Set the next column on the first bank, then watch a Goblin Engineer and the opposing Copper Chopper as a pair. The second bank introduces a moving destination. The crate lid and its lower rail end together. Follow the two-pixel sight on the approach. A splash leaves the crown low and the missed line visible.

A launch near x8 followed by a short ride reaches 40. The same approach from 56 or 104 reaches 88 or 136. Getting there early lets you wait for the middle of the lid for a precision award. Holding Up is useful past the engineer. It stops on the crate so there is time to look for the arch. On the first rescue the bank says **RIDE MINT TOPS** and the ride says **TAP A AT GOLD**. These cues take priority over a score flash. Warnings for edge travel or a missed gate still come first.

### 3 · Flooded Pens

The first three rows use one pixel per tick. A Tuskling Knight runs left, a Brindled Vespa flies right, and two Knights run left with a dust cloud between them. The pair leaves a single 40-pixel opening on each 96-pixel repeat. From x72 a held Up has five launch windows per 480 ticks. The widths are 23, 7, 11, 27 and 33 ticks in first-round order. Three leave room to be six frames early or late. The two quick cuts can earn a closer approach.

Look beyond the single runner. Watch the opening behind the pair and check the wings moving the other way. Watch the planks before boarding. A plank moves left twice as fast as a crate moves right. A close pair buys a second chance, followed by a longer gap. For the left arch, get onto the plank near center and ride past the middle. For 136, carry a little farther right on the crate and step off the plank promptly. Aim between those two launches for 88. A centered pair of transfers adds 40.

### 4 · Over City

A fast lemur and a circus wagon cross in opposite directions. A second, slower lemur follows above them. Look for space behind its tail so you can watch the giraffe and its three riders. Clear the giraffe to reach the only bank.

Line up on the bank for the leftbound canopy. Board near 136 for a short ride to 120, 120 for 88 or 72 for 24. The full canopy spans 48 pixels, the shorter one 32. The pair can pass just 16 pixels apart, then leave a long stretch of open air. Consider a different gate if the one you want will cost too much time.

### 5 · Platform 83

A dark-capped janitor and the Red Line guard the station platform. Line up with an open gate on that platform, at x24, 72 or 136. Two staggered monorails run left with a Drek pack moving right between them. Check the top train before committing. Hop straight from its lane through the gate.

The incoming lamp flashes for 28 ticks before a cab enters and goes out at the first solid pixel. Both cars of each monorail form a single hazard.

### 6 · Iron Tangle

All six lanes move. Get near the target column on the dock. Watch the Red Line and the opposing Drek pack for a path into the gap behind the slow Jikininki. Each janitor is 24 pixels wide. The 72 pixels between them give you time to look ahead, but the next one is closing in.

Release Up after the third hop. If necessary, move a column in the gap. Watch the Nightmare Express, the monorail and the fast janitor for an opening all the way into the gate. A vertical departure clears the express immediately. A close departure can still score on the last jump.

### 7 · Gnome Fortress

The harbor beneath the Floating Gnome Fortress has an airship, watchtowers and open water. A biplane guards the first bank. One striped pontoon out of three sits between two safe banks. Either vertical hop reaches safety.

Use this first channel to learn the stripes and warning. After the upper bank, let a crate carry you to the right and catch a slower westbound pontoon. A short crate near a long one can give you a second way onto the run. Ride it past center to reach 24. A quick transfer near x136 serves the right gate at 120. An intermediate ride leaves a choice of 72 or 24. An early tap is safe if the feet just reach the lip. Waiting for the exact middle is the scoring risk.

### 8 · The Akula

Riveted hull plates and portholes surround the last dry bulkhead. Young Octo-Sharks share a single trail of spray. Big Boy Blue pulses in the opposite direction. Contact with either costs a heart. The Akula herself is visible on the bank. The final three rides have no bank between them. A slow pontoon carries Donut right. The timber races left at more than twice that speed. Cargo heads right again. One of the three pontoons has stripes.

Watch for a plank and the ship beyond it before boarding. If the first transfer is late, B returns from the pontoon to the bank. A long ride on the plank lets the cargo catch you to the left of 40. From near 56 take a short final ride for 72. To reach 136, leave the plank sooner and use the full last ride. Watch the incoming cargo while still on the first pontoon. The two-pixel tip shows your line, so a quick correction on a safe deck can salvage a mistimed approach.

### 9 · River Palace

The sea gives way to a jungle river. Let both gold fish and the spray between them pass, watch the flying gnome skiff coming the other way, then clear the horned Naiad. The whole swimmer, including its short wake, is dangerous. It moves steadily right and stays on the surface. You can plan all three gaps from the dock.

Rest anywhere on the green bank. The three pale chevrons line up with the palace gates. The track in the leaves is scenery. Look for the chipped round window beside the left arch. Only the gold arrows accept a rescue.

The pontoon heads east and the plank heads west. Two of the three pontoons have stripes. The third is dependable. Wait on the bank when the timing looks wrong. Let the pontoon carry you well east for 136, then leave the fast westbound plank promptly. A third ride would displace a traffic lane or the only safe retreat. The third rescue triggers the seven-note flourish and the **27 GATES LIT** card. A returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion) on the first verified 27th clear. Start replays the stage and B opens its map. The standalone game starts the next run with a shifted opening and the previous best.

## Warning and transfer windows

Striped red and white collars identify the temporary pontoons **before** boarding. Both feet on the mint line start the clock. It keeps running during a sideways hop and freezes on pause. Bubbles, dipping tips and a low note give way to exclamation marks, moving bands and a lower note. A player may launch forward or back on the last visible tick. Without a vertical departure the deck disappears and Donut loses one heart. On a critical departure it sinks behind her for 20 active ticks. An earlier departure releases it immediately.

| Stage | Marked decks | Calm ticks | Bubbles | Critical | Sink after touchdown |
| --- | ---: | ---: | ---: | ---: | ---: |
| Gnome Fortress | 1 of 3 | 96 | 26 | 22 | 144 ticks, about 2.41 s |
| The Akula | 1 of 3 | 84 | 26 | 22 | 132 ticks, about 2.21 s |
| River Palace | 2 of 3 | 72 | 26 | 22 | 120 ticks, about 2.01 s |

All temporary decks run immediately above a safe bank. B always offers a retreat while afloat, even when no forward transfer is open. The screen edge and crossing deadline still apply. Watch for the edge signal at x136 going right or x24 going left. No dependable deck starts a sink timer.

## Checking the clocks

[The timing model](timing.py) reads the linked pitch, contact tables, phases and signed speeds. It tests each ride group from all ten bank columns and each gate as the sole target. It allows 12 ticks per column and 15 ticks to look. Short traffic runs require two pixels of clearance and five consecutive starting ticks with the same rhythm. A final traffic run includes time to line up on the preceding bank.

On the longer streets in Over City and Iron Tangle, two holds can each start up to three ticks early or late. The model allows 36 ticks at the dock plus walking time, a look in the slow gap and an optional sidestep there in Iron Tangle. It checks every tick of the wait against the approaching hazard. The table adds worst cases for successive groups, across all 32 standalone offsets. These are conservative bounds for a player who recognizes openings.

- **Patient** requires two extra pixels of clearance, 18 or more ticks on each ride and a finish within five pixels of the gate center. The launch timing can be precise.
- **Flexible** uses the visible lip and actual gate width. It requires seven consecutive acceptable press times for boarding, transferring and reaching the gate. The next decision can adapt to the last press. It allows at least 12 ticks aboard.
- Both models limit rides to 96 ticks or less. Even the fastest countdown reaches critical only after 98 ticks. Neither model needs a lateral hop on water.

| Stage | Patient ticks | Flexible ticks | Available ticks |
| --- | ---: | ---: | ---: |
| Mongo’s Hatchery | 485 | 485 | 1,080 |
| Freight Landing | 470 | 474 | 1,020 |
| Flooded Pens | 538 | 547 | 960 |
| Over City | 567 | 578 | 900 |
| Platform 83 | 530 | 530 | 840 |
| Iron Tangle | 759 | 759 | 780 |
| Gnome Fortress | 513 | 535 | 720 |
| The Akula | 591 | 619 | 660 |
| River Palace | 536 | 550 | 660 |

Iron Tangle has the closest bound across standalone runs. At the collection’s fixed traffic offset its left, middle and right gates take at most 655, 619 and 636 ticks by this method. The Akula has the closest bound among the rides. River Palace gives more time overall, but the last jump into the right gate rewards early positioning. [Controller tests](check_party.py) play six orders on every start. [Retry tests](check_rides.py) lose the last heart with each gate left open in turn, then check all three rescues on the next layout.
