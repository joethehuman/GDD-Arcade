# Princess Puddle Jumper · nine stages, 27 rescues

One screen holds ten columns at x8, 24, 40, 56, 72, 88, 104, 120, 136 and 152. Width is 160 pixels and height is 144. The top row shows three hearts, stage, gates and score. The bottom row carries buttons and clock, or the current rescue and award. Gold gates start at y8. Donut starts under column 5, center x72 at y120. The six lane centers from the start toward the exits sit at y112, 96, 80, 64, 48 and 32. A or Up goes forward. B or Down goes backward. A fresh direction commits one 16-pixel hop in eight video frames. Keep the last deliberate turn buffered while airborne. A held direction repeats after 16 frames and then every ten. Holding stops on a ride. A new tap can leave immediately.

## What carries over from the classics

The important reversal in [the original arcade crossing](https://www.technologyuk.net/computing/computer-gaming/gaming-landmarks-1960-1985/frogger.shtml) comes at the median. An approaching object used to mean wait. On the river the player needs to catch it. The direction of the last ride also changes which exit is difficult. The [Parker Brothers instructions](https://www.hasbro.com/common/instruct/Frogger%28Colecovision%29.PDF#page=3) show another useful escalation on the console version. A temporary platform warns, disappears and reappears. It adds a decision even when all speeds stay constant.

The [Crossy Road developers](https://www.thumbsticks.com/crossy-road-how-hipster-whale-reinvented-free-to-play/) describe the loss of control with forward-only input and fatigue from repeated gestures. Give a player the choice between holding through a clear stretch and tapping out a precise sequence. Let an ordinary mistake cost just the current climb. A pale, two-pixel tip beneath an upcoming ride marks the current line of travel. The deadline begins at spawn. The speed bonus begins at the first hop.

## Shared rules

- Land from above or below and the destination is tested on touchdown. A vertical departure vacates immediately. Horizontal motion through traffic tests every frame. A threat fills columns 1 through width minus 2 of its cel. It catches any overlap with x−4 through x+3 at the paws. A ride supports x−1 and x on its bright lip. A landing center must be at local x3 through width minus 3, except on the crate. Its painted corner lugs widen the lip by one pixel at each end, so the 40-pixel crate takes centers x2 through x38. On water a sideways hop inherits the deck's motion. Step onto a safe bank and the landing centers on the nearest column.
- A rider remains on screen at center x4 through 156. Ride off either side and lose a heart. The outgoing side warns visually and audibly. A gate accepts a center within eight pixels. Aiming at stone or an occupied gate blocks the hop. Hop to all three gold gates in any order to clear. Donut leads Carl, then Mongo, then herself. The first occupied gate shows the heart boxers, the second a pink Mongo and the third a gold tiara. The HUD shows the number safe and names each rescue at the gate. The momentary award includes the time bonus. A advances at a clear and retries at the last collection result. B opens the map. At the last standalone result A starts another run. Start pauses. Select leaves the combined game.
- Award 10 per new highest row including the gate, 20 more for a close departure or a centered ride at a new row, 100 per rescue, 150 dwindling by 10 every 60 frames after the first hop, and another 100 on a third rescue without a miss. A safe takeoff within five pixels of a hazard or a landing within five pixels of deck center qualifies. One precision award per new row at most. No credit for going down and redoing it. A board pays at least 510 points. Four moving rows give an upper bound of 1,300, five give 1,360. That bounds all nine at 11,940. These caps allow the full clock on every rescue and may exceed an achievable score. A miss costs the clean bonus. Recovery restores provisional points, center landings and furthest row at the last stationary takeoff. A timeout or final miss loses the unbanked climb. Claimed gates, their points and the best survive. The collection saves the record and skills together only after all three. The standalone session best updates at each rescue.
- Start freezes the current crossing, including in mid-hop. The pause menu opens on Resume. Restart Stage shows gates and points lost, including provisional points. Press Down again from Cancel, release and tap A. B cancels, Start resumes and Select exits. Restart, Select and power-off abandon the current attempt. The original lane phases return on restart. The earlier best, permanent unlocks and earned trophies survive.
- Each crossing gets 60 ticks per second. The final three seconds have audible ticks. The launch must occur before zero. Finish any hop already in progress before counting a timeout. With a heart left, impacts freeze play for 16 ticks before returning to the last safe takeoff. The countdown resumes with at least two seconds. The speed award stays on its own clock. A timeout starts a fresh crossing at the dock. The last heart brings up the loss card. A refills all three hearts and retries the current rescue.
- Scores use three little-endian packed decimal bytes, each unit worth 10. Live score includes pending progress. Best excludes it. Seven digits accommodate 9,999,990 without carry into the next field. Saturate at that value. The former four-digit Crossing HUD would fail above 9,990 even with a healthy binary accumulator.

## Reading the layouts

Each entry gives **name, width / pitch, signed speed, starting phase**. Read from the bottom up in play, left to right here. Width and pitch are pixels. Positive moves right and negative moves left. Divide speed by 16 for pixels per frame. The phase is the source pixel under screen x0. A body starts at that position in the repeating texture when its phase equals zero. For a starting phase P and speed S the source under x after t active ticks is `(x + P - floor(t × S / 16)) mod pitch`. A new standalone run after a clear adds 11 to a five-bit run offset before applying it to P. The first round starts at zero. Each new round uses the same offset across all nine boards, cycling after 32 rounds. An A retry leaves all moving lanes where the miss stopped them. Safe banks span the full display. Pauses, misses and rescue jingles stop lane motion.

| Stage | Seconds | Gate centers in pixels | Lanes from spawn to gates |
| --- | ---: | --- | --- |
| 1 · Mongo's Hatchery | 18 | 24, 72, 136 | Goblin 24/96 +7 82 · Goblin 24/96 −8 32 · Bank · Tuskling 24/88 +8 12 · Bank · Grub 24/96 −9 70 |
| 2 · Freight Landing | 17 | 40, 88, 136 | Dozer 32/88 +12 66 · Bank · Engineer 24/80 +10 3 · Chopper 32/72 −15 51 · Bank · Crates 40/80 +9 20 |
| 3 · Flooded Pens | 16 | 24, 88, 136 | Tuskling 24/96 −16 22 · Vespa 24/80 +16 46 · Tuskling pair 56/96 −16 6 · Bank · Crates 40/72 +10 27 · Plank 32/64 −11 49 |
| 4 · Over City | 15 | 24, 88, 120 | Lemur 24/72 +15 24 · Wagon 32/64 −15 52 · Bank · Giraffe 56/80 +14 56 · Bank · Canopy 48/96 −13 20 |
| 5 · Platform 83 | 14 | 24, 72, 136 | Jikininki 24/56 −16 20 · Red Line 32/72 +16 66 · Bank · Monorail 32/72 −16 25 · Drek 56/96 +14 58 · Bank |
| 6 · Iron Tangle | 13 | 40, 88, 136 | Red Line 32/72 +16 48 · Drek 56/96 −15 4 · Bank · Nightmare Express 40/96 +16 32 · Monorail 32/72 −16 43 · Jikininki 24/96 +16 44 |
| 7 · Gnome Fortress | 12 | 24, 72, 120 | Biplane 24/48 +15 31 · Bank · Pontoon 40/80 −9 35 · Bank · Crates 40/88 +13 4 · Pontoon 40/96 −14 29 |
| 8 · The Akula | 11 | 40, 72, 136 | Octo-Shark pair 56/88 −15 74 · Big Boy Blue 32/72 +16 22 · Bank · Pontoon 40/88 +13 8 · Plank 32/80 −15 41 · Cargo 40/88 +14 26 |
| 9 · Royal Regatta | 11 | 24, 88, 136 | Fish pair 56/88 +16 44 · Skiff 32/64 −16 9 · Octo-Shark 24/88 +16 56 · Bank · Pontoon 40/72 +15 22 · Plank 32/88 −16 46 |

## The nine routes

### 1 · Mongo's Hatchery

Goblin scavengers dash in opposite directions. Beyond them, a Tuskling Knight gallops past the first bank and a Brindle Grub wriggles across the last stretch. All have the same short contact width. The two opposite opening lanes teach waiting and a short held burst. Successive full-width banks make it safe to look up, choose a gate and change plans.

For the middle gate, time a straight run at x72. For the left, start one column over at 56, shift to 40 on the first bank and line up at 24 on the second. For the right, start at 104 and use the last bank for the final sidestep. Leaving just behind the sack earns the same precision as slipping in front of the snout.

### 2 · Freight Landing

Hooks and striped decking surround the loading channel. The first Murder Dozer leads with a bright spinning wheel and has a long trailing tread. Let both clear. Set the next column on the first bank, then watch a Goblin Engineer and the opposing Copper Chopper as a pair. The second bank introduces a moving destination. The crate lid and its lower rail end together. Follow the two-pixel sight on the approach. A splash leaves the crown low and the missed line visible.

A launch near x8 followed by a short ride reaches 40. The same approach from 56 or 104 reaches 88 or 136. Getting there early lets you wait for the middle of the lid for a precision award. Holding Up is useful past the engineer. It stops on the crate so there is time to look for the arch. On the first rescue the bank says **RIDE MINT TOPS** and the ride says **TAP A AT GOLD**. These cues take priority over a score flash. Warnings for edge travel or a missed gate still come first.

### 3 · Flooded Pens

The first three rows use one pixel per tick. A Tuskling Knight runs left, a Brindled Vespa flies right, and two Knights run left with a dust cloud between them. The pair leaves a single 40-pixel opening on each 96-pixel repeat. From x72 a held Up has five launch windows per 480 ticks. The widths are 23, 7, 11, 27 and 33 ticks in first-round order. Three leave room to be six frames early or late. The two quick cuts can earn a closer approach.

Look beyond the single runner. Watch the opening behind the pair and check the wings moving the other way. Use the bank to line up a crate carrying you right, then let the shorter plank bring you left. For the left arch, get onto the plank near center and ride past the middle. For 136, carry a little farther right on the crate and step off the plank promptly. Aim between those two launches for 88. A centered pair of transfers adds 40.

### 4 · Over City

Two narrower streets and a fast final canopy force a timing change. A skull-masked lemur darts past a broad circus wagon crossing the other way. A galloping giraffe with three riders fills one long space between resting strips. The 48-pixel canopy gives the widest boarding window in the game.

Watch both street lanes from x40, 72 or 104. Change columns on the bank instead of following a poor gap. The canopy heads left. Board at 136 for the quick route to 120, 120 for 88 or 72 for 24. Missing one opening can turn into a successful longer ride to another gate. Deciding which gate to take can save a crossing.

### 5 · Platform 83

A janitor in a dark cap precedes the red train. Across the bank a pale monorail cuts in front of a pack of Drek. At the arriving end of each train lane a lamp flashes for 28 or 29 ticks before the cab enters. It goes out when the first solid pixel arrives. Both cars of the monorail form one moving hazard.

Take two short bursts separated by a long, safe platform. Move left early to reach 24. Watch both approaching tails and wait at 72 for the center. For 136, start at 104, shift to 120 for the second burst, then finish the alignment in safety. An extra sidestep on the final platform costs time but cannot cost a gate.

### 6 · Iron Tangle

An amber-lit black engine and green service decks distinguish this junction from 83. The opening train and a quick opposing Drek pack pass one another with different spacing. Three final lanes follow a single safe bank. This time the crossing ends directly in the gate.

At 40, get left early. For 88, hold your position in the middle until a useful opening travels across all three lanes. For 136, stop after two lanes and align right on the bank before committing. Check the long arms above both trains first. A vertical departure clears the express immediately. A well-timed departure can earn a close-call bonus even on the last jump into the gate.

### 7 · Gnome Fortress

The harbor beneath the Floating Gnome Fortress has an airship, watchtowers and open water. A biplane guards the first bank. The diving pontoon sits between two safe banks. Lowering ends and bubbles warn before the deck goes under.

Take the next solid deck if the first is already bubbling, or cut across early in the warning. After the upper bank, let a crate carry you to the right and catch a westbound pontoon. Ride it past center to reach 24. A quick transfer near x136 serves the right gate at 120. An intermediate ride leaves a choice of 72 or 24. An early tap is safe if the feet just reach the lip. Waiting for the exact middle is the scoring risk.

### 8 · The Akula

Riveted hull plates and portholes surround the last dry bulkhead. Young Octo-Sharks share a single trail of spray. Big Boy Blue pulses in the opposite direction. Contact with either costs a heart. The Akula herself is visible on the bank. The last three rides have no break between them. All stay afloat. Their directions make a right, left, right weave.

Set up the first pontoon for the short westbound plank. A long ride on the plank lets the cargo catch you to the left of 40. From near 56 take a short final ride for 72. To reach 136, leave the plank sooner and use the full last ride. Watch the incoming cargo while still on the first pontoon. The two-pixel tip shows your line, so a quick correction on a safe deck can salvage a mistimed approach.

### 9 · Royal Regatta

The last stage combines three lanes of traffic with two moving decks. A pair of gold fish races under an opposing flying skiff. An Octo-Shark crosses just above them. All three lanes must line up before Donut can reach the safe bank. The clock matches The Akula so there is time to wait for the far arch.

The pontoon heads east and the plank heads west. One of every three pontoons dives. The last bank gives a chance to set up either transfer. The third rescue triggers the seven-note flourish and the **27 GATES LIT** card. A returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion) on the first verified 27th clear. Start replays the stage and B opens its map. The standalone game starts the next run with a shifted opening and the previous best.

## Warning and transfer windows

Only one of each three physical pontoons in the designated lane dives. Its x coordinate tracks the left end of that particular deck, including when it is off-screen. The other two stay solid. A pair of lowered end caps and bubbles flank the rider, with a stronger second pose. The end caps, bubbles and warning sound leave the controls and clock in place. The sound yields to a jump. If a warning is already visible when Donut boards, only the remaining time applies.

| Venue | Lane counted up from spawn | Early x | Late x | Warning during a whole pass | Submerged x | Underwater |
| --- | --- | --- | --- | --- | --- | --- |
| Gnome Fortress | 3 | 103…92 | 91…81 | 40–41 ticks | 80…54 | 48 ticks |
| Royal Regatta | 5 | 18…35 | 36…53 | 38–39 ticks | 54…98 | 48 ticks |

The collision switches on the same tick that the deck disappears. A vertical tap on the last visible tick still works. Waiting until the water replaces the deck costs one heart. The outgoing edge warning takes priority at x136 or beyond on an eastbound ride and x24 or below on a westbound ride. The clock continues to run on a deck.

## How long a player has to wait

These are maximum delays to *launch* an available route, in active ticks. The dry figures list successive traffic groups. They allow a single optional sidestep beforehand. The ride figures include travel along the last bank from any starting column. Each ride requires at least 12 ticks aboard. The model avoids the entire diving deck even while it is solid. It leaves two additional pixels of clearance and targets the last gate within five pixels. The [timing model](timing.py) checks all phase offsets in each group. A player still has to recognize the route, read the timing and make the inputs.

| Stage | Dry approach | First extra ride to a bank | Last ride to left, middle, right | Upper bound in points |
| --- | --- | --- | --- | ---: |
| Hatchery | 99, 47, 44 | — | — | 1,300 |
| Freight | 47, 67 | — | 152, 87, 51 | 1,300 |
| Pens | 67 | — | 45, 45, 45 | 1,360 |
| City | 59, 69 | — | 55, 103, 147 | 1,300 |
| Platform | 55, 114 | — | — | 1,300 |
| Tangle | 110, 72 | — | — | 1,360 |
| Fortress | 32 | 98 | 60, 60, 60 | 1,300 |
| Akula | 109 | — | 56, 56, 56 | 1,360 |
| Regatta | 104 | — | 91, 91, 157 | 1,360 |

For the Iron Tangle finish, choose the desired gate column before the last sprint. The worst wait for a straight launch there is 107 ticks. A sidestep into another column can help when several arches are still open. The [review](Review.md) explains which guarantees come from a model and which checks used real controller input.
