# Dungeon Crossing • nine boards, 27 rescues

One screen holds ten columns at x8, 24, 40, 56, 72, 88, 104, 120, 136 and 152. Width is 160 pixels and height is 144. The top two tile rows carry score and instructions. Gold gates sit at y16. Donut starts under column 5, center x72 at y128. The six lane centers from the start toward the exits sit at y120, 104, 88, 72, 56 and 40. A fresh direction commits one 16-pixel hop in eight video frames. Keep the last deliberate turn buffered while airborne. A held direction repeats after 16 frames and then every ten. Holding stops on a ride. A new tap can leave immediately.

## What carries over from the classics

The important reversal in [the original arcade crossing](https://www.technologyuk.net/computing/computer-gaming/gaming-landmarks-1960-1985/frogger.shtml) comes at the median. An approaching object used to mean wait. On the river the player needs to catch it. The direction of the last ride also changes which exit is difficult. The [Parker Brothers instructions](https://www.hasbro.com/common/instruct/Frogger%28Colecovision%29.PDF#page=3) show another useful escalation on the console version. A temporary platform warns, disappears and reappears. It adds a decision even when all speeds stay constant.

The [Crossy Road developers](https://www.thumbsticks.com/crossy-road-how-hipster-whale-reinvented-free-to-play/) describe the loss of control with forward-only input and fatigue from repeated gestures. Give a player the choice between holding through a clear stretch and tapping out a precise sequence. Let an ordinary mistake cost just the current climb. A pale, two-pixel tip beneath an upcoming ride marks the current line of travel. Keep the time award optional, so a patient first clear remains viable.

## Shared rules

- Land from above or below and the destination is tested on touchdown. A vertical departure vacates immediately. Horizontal motion through traffic tests every frame. A threat fills columns 1 through width minus 2 of its cel. It catches any overlap with x−4 through x+3 at the paws. A ride supports x−1 and x on its bright lip. A landing center must be at local x3 through width minus 3, except on the crate. Its painted corner lugs widen the lip by one pixel at each end, so the 40-pixel crate takes centers x2 through x38. On water a sideways hop inherits the deck's motion. Step onto a safe bank and the landing centers on the nearest column.
- A rider remains on screen at center x4 through 156. Ride off either side and the climb ends. The outgoing side warns visually and audibly. A gate accepts a center within eight pixels. Aiming at stone or an occupied gate gives a correction prompt. Hop to all three gold gates in any order to clear. Mongo marks each rescue. A retries or advances at a clear. At the last result it opens the collection map or starts another standalone run. Start pauses. Select leaves the combined game.
- Award 10 per new highest row including the gate, 20 more for a close departure or a centered ride at a new row, 100 per rescue, 150 dwindling by 10 every 60 frames after the first hop, and another 100 on a third rescue without a miss. A safe takeoff within five pixels of a hazard or a landing within five pixels of deck center qualifies. One precision award per new row at most. No credit for going down and redoing it. A board pays at least 510 points. Four moving rows give an upper bound of 1,300, five give 1,360. That bounds all nine at 11,940. These caps allow the full clock on every rescue and may exceed an achievable score. A miss loses provisional points and the clean bonus. Already claimed gates, confirmed points and the best survive. The collection saves each gate but updates the board best only after all three. The standalone session best updates at each rescue.
- Start freezes the current crossing, including in mid-hop. The pause menu opens on Resume. Restart Board shows gates and points lost, including provisional points. Press Down again from Cancel, release and tap A. B cancels, Start resumes and Select exits. On confirmation, clear only this board’s four checkpoint bytes through the usual mirrored save. Keep the paused crossing if verification fails. On success, begin again at the original lane phases, including the current round offset in solo play. The earlier best and earned skills survive.
- Scores use three little-endian packed decimal bytes, each unit worth 10. Live score includes pending progress. Best excludes it. Seven digits accommodate 9,999,990 without carry into the next field. Saturate at that value. The former four-digit Crossing HUD would fail above 9,990 even with a healthy binary accumulator.

## Reading the layouts

Each entry gives **name, width / pitch, signed speed, starting phase**. Read from the bottom up in play, left to right here. Width and pitch are pixels. Positive moves right and negative moves left. Divide speed by 16 for pixels per frame. The phase is the source pixel under screen x0. A body starts at that position in the repeating texture when its phase equals zero. For a starting phase P and speed S the source under x after t active ticks is `(x + P - floor(t × S / 16)) mod pitch`. A replay adds 11 to a five-bit run offset before applying it to P. The first round starts at zero. Each new round uses the same offset across all nine boards, cycling after 32 rounds. An A retry leaves all moving lanes where the miss stopped them. Safe banks span the full display. Pauses, misses and rescue jingles stop lane motion.

| Board | Gate centers in pixels | Lanes from spawn to gates |
| --- | --- | --- |
| 1 · Mongo's Hatchery | 24, 72, 136 | Goblin 24/96 +7 82 · Goblin 24/96 −8 32 · Bank · Boar 24/88 +8 12 · Bank · Goblin 24/96 −9 70 |
| 2 · Freight Landing | 40, 88, 136 | Dozer 32/88 +12 66 · Bank · Porter 24/72 +12 3 · Dozer 32/80 −14 51 · Bank · Crates 40/80 +9 20 |
| 3 · Flooded Pens | 24, 88, 136 | Boar 24/96 −15 22 · Dozer 32/64 +15 45 · Boar pair 56/96 −15 6 · Bank · Crates 40/72 +10 27 · Plank 32/64 −11 49 |
| 4 · Over City | 24, 88, 120 | Courier 24/80 +11 24 · Coach 32/88 −12 70 · Bank · Courier pair 56/96 +11 56 · Bank · Gondola 48/88 −10 20 |
| 5 · Platform 83 | 24, 72, 136 | Handcar 24/80 −13 20 · Train 32/88 +15 66 · Bank · Train 32/96 −16 25 · Handcar pair 56/96 +11 58 · Bank |
| 6 · Iron Tangle | 40, 88, 136 | Train 32/88 +11 48 · Handcar pair 56/96 −16 4 · Bank · Express 40/96 +16 32 · Train 32/72 −16 52 · Handcar 24/96 +16 44 |
| 7 · Gnome Fortress | 24, 72, 120 | Crab 24/80 +12 62 · Bank · Pontoon 40/80 −9 35 · Bank · Crates 40/80 +11 4 · Pontoon 40/72 −11 29 |
| 8 · The Akula | 40, 72, 136 | Fin pair 56/96 −10 88 · Submarine 32/80 +16 22 · Bank · Pontoon 40/80 +11 8 · Plank 32/64 −12 41 · Cargo 40/80 +10 26 |
| 9 · Royal Regatta | 24, 88, 136 | Crab pair 56/96 +16 44 · Submarine 32/88 −11 9 · Bank · Cargo 40/80 −12 56 · Pontoon 40/72 +11 22 · Plank 32/72 −13 38 |

## The nine routes

### 1 · Mongo's Hatchery

Split eggs, warm straw and timber corners frame the pens. Three goblin lanes and a single boar keep the same short contact width despite their different gaits. The two opposite opening lanes teach waiting and a short held burst. Successive full-width banks make it safe to look up, choose a gate and change plans.

For the middle gate, time a straight run at x72. For the left, start one column over at 56, shift to 40 on the first bank and line up at 24 on the second. For the right, start at 104 and use the last bank for the final sidestep. Leaving just behind the sack earns the same precision as slipping in front of the snout.

### 2 · Freight Landing

Crane braces and plank ends surround the loading channel. The first Murder Dozer leads with a plow and has a long trailing tread. Let both clear. Set the next column on the first bank, then watch a porter and the opposing Dozer as a pair. The second bank introduces a moving destination. The crate lid and its lower rail end together. Follow the two-pixel sight on the approach. A splash leaves the crown low and the missed line visible.

A launch near x8 followed by a short ride reaches 40. The same approach from 56 or 104 reaches 88 or 136. Getting there early lets you wait for the middle of the lid for a precision award. Holding Up is useful past the porter. It stops on the crate so there is time to look for the arch. On the first rescue the bank says **RIDE MINT DECKS** and the ride says **TAP UP AT GOLD**. These cues take priority over a score flash. Warnings for edge travel or a missed gate still come first.

### 3 · Flooded Pens

Broken pen slats sit over dark water. Two boars joined by a striped harness over a plume of dust leave one clear opening of 40 pixels per 96. Each was moved four pixels toward its partner. Their shared center, movement clocks and the opposing 40-to-32 transfer are unchanged. From x72 the first round gives ten uninterrupted held-Up openings of 12–16 ticks per 1,024-tick cycle.

Watch the herd gap before launching past the first boar. Use the bank to line up a crate carrying you right, then let the shorter plank bring you left. For the left arch, get onto the plank near center and ride past the middle. For 136, carry a little farther right on the crate and step off the plank promptly. Aim between those two launches for 88. A centered pair of transfers adds 40.

### 4 · Over City

A slate roofline, lit windows and shop awnings make a quieter reset after the pens. The courier wheels move under a narrow body. A broader coach crosses the other way. Two linked cyclists pass between safe strips. The 48-pixel gondola gives the widest boarding window in the game.

Watch both street lanes from x40, 72 or 104. Change columns on the bank instead of following a poor gap. The gondola heads left. Board at 136 for the quick route to 120, 120 for 88 or 72 for 24. Missing one opening can turn into a successful longer ride to another gate. Deciding which gate to take can save a crossing.

### 5 · Platform 83

The steel platform, red route plate, sleepers and open trusses introduce rail traffic. A lamp at the arriving end of each train lane flashes through the final 28 or 29 ticks before the cab enters. It goes out when the first solid pixel arrives. The slower handcar pair has a lit link and one shared body.

Take two short bursts separated by a long, safe platform. Move left early to reach 24. Watch both approaching tails and wait at 72 for the center. For 136, start at 104, shift to 120 for the second burst, then finish the alignment in safety. An extra sidestep on the final platform costs time but cannot cost a gate.

### 6 · Iron Tangle

The amber express stripe and green service decks distinguish this junction from 83. The opening train and a quick opposing handcar pair move at different speeds. Three final lanes follow a single safe bank. This time the crossing ends directly in the gate.

At 40, get left early. For 88, hold your position in the middle until a useful opening travels across all three lanes. For 136, stop after two lanes and align right on the bank before committing. Check the handcar above both trains first. A vertical departure clears the express immediately. A well-timed departure can earn a close-call bonus even on the last jump into the gate.

### 7 · Gnome Fortress

The harbor beneath the Floating Gnome Fortress uses a pale skyline, dark moorings and open water. A single crab guards the first bank. The first pontoon lane sits between two safe banks so the player can watch one deck lower its ends and disappear. The HUD says **BUBBLES = DIP** on the lower observation bank. The next one prompts **RIDE MINT DECKS**. The upper pair stays up.

Take the next solid deck if the first is already bubbling, or cut across early in the warning. After the upper bank, let a crate carry you to the right and catch a westbound pontoon. Ride it past center to reach 24. A quick transfer near x136 serves the right gate at 120. An intermediate ride leaves a choice of 72 or 24. An early tap is safe if the feet just reach the lip. Waiting for the exact middle is the scoring risk.

### 8 · The Akula

Riveted hull plates and portholes surround the last dry bulkhead. The fin pair and submarine are both lethal. The fins share a jagged crest and the submarine has short diagonal stripes. **DODGE FINS/SUB** gives way to **RIDE MINT DECKS** on the bank. The last three rides have no break between them. All stay afloat. Their directions make a right, left, right weave.

Set up the first pontoon for the short westbound plank. A long ride on the plank lets the cargo catch you to the left of 40. From near 56 take a short final ride for 72. To reach 136, leave the plank sooner and use the full last ride. Watch the incoming cargo while still on the first pontoon. The two-pixel tip shows your line, so a quick correction on a safe deck can salvage a mistimed approach.

### 9 · Royal Regatta

A night harbor, crown motifs and the broadcast cup frame the final crossing. A paired crab rush collides visually with the line of the opposing submarine. Wait for a route through both. The final transfers reverse the previous board and one of the middle pontoons now dips.

Take the westbound container, wait for the bubbles to pass if needed, cross back east and board the plank as it moves left. Finish at 136 with an early exit, 88 with a shorter crossing through the center, or 24 by committing to a longer ride back. The choice between a solid alternative and a late, precise departure matters more than raw speed. The third gate triggers the seven-note flourish and the **27 GATES LIT!** card. A starts a fresh run with a shifted opening and the previous best.

## Warning and transfer windows

Only one of each three physical pontoons in the designated lane dives. Its x coordinate tracks the left end of that particular deck, including when it is off-screen. The other two stay solid. A pair of lowered end caps and bubbles flank the rider, with a stronger second pose. Nearby, **DECK WILL DIP!** and a pair of descending drops reinforce the signal. The late warning becomes **DIP IMMINENT!** on approach or **DIP! HOP OFF!** for a rider. These take precedence over points feedback. The sound yields to a jump. If a warning is already visible when Donut boards, only the remaining time applies.

| Venue | Lane counted up from spawn | Early x | Late x | Warning during a whole pass | Submerged x | Underwater |
| --- | --- | --- | --- | --- | --- | --- |
| Gnome Fortress | 3 | 103…92 | 91…81 | 40–41 ticks | 80…54 | 48 ticks |
| Royal Regatta | 5 | 28…40 | 41…53 | 37–38 ticks | 54…80 | 39–40 ticks |

The collision switches on the same tick that the deck disappears. A vertical tap on the last visible tick still works. Waiting until the water replaces the deck causes a **SUNK!** miss. The outgoing edge warning takes priority at x136 or beyond on an eastbound ride and x24 or below on a westbound ride. Only loss of footing or passage outside the riding bounds costs the crossing.

## How long a player has to wait

These are maximum delays to *launch* an available route, in active ticks. The dry figures list successive traffic groups. They allow a single optional sidestep beforehand. The ride figures include travel along the last bank from any starting column. Each ride requires at least 12 ticks aboard. The model avoids the entire diving deck even while it is solid. It leaves two additional pixels of clearance and targets the last gate within five pixels. The [timing model](timing.py) checks all phase offsets in each group. A player still has to recognize the route, read the timing and make the inputs.

| Board | Dry approach | First extra ride to a bank | Last ride to left, middle, right | Upper bound in points |
| --- | --- | --- | --- | ---: |
| Hatchery | 99, 47, 44 | — | — | 1,300 |
| Freight | 47, 66 | — | 155, 91, 55 | 1,300 |
| Pens | 102 | — | 48, 48, 48 | 1,360 |
| City | 73, 85 | — | 52, 100, 149 | 1,300 |
| Platform | 62, 134 | — | — | 1,300 |
| Tangle | 99, 71 | — | — | 1,360 |
| Fortress | 36 | 98 | 48, 48, 48 | 1,300 |
| Akula | 131 | — | 48, 48, 48 | 1,360 |
| Regatta | 100 | — | 72, 72, 84 | 1,360 |

For the Iron Tangle finish, choose the desired gate column before the last sprint. The worst straight launch there is 107 ticks. A sidestep into another column can help when several arches are still open. The [review](Review.md) explains which guarantees come from a model and which checks used real controller input.
