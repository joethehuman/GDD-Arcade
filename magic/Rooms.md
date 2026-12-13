# Magic Platformer · The eighteen rooms

The eighteen built rooms use [a shared set of records](stages.py) for every visible ledge, landing and patrol. The first three keep the reviewed ledges from `f295db6`. The [art inventory](Art.md) covers the source masters. The [verification report](Verification.md) compares full score chains, deliberate solo catches and alternate routes.

## What makes another run interesting

Watching a group bunch up is half the fun. The decision comes when one more carefully timed trap could join two rows just before the first one breaks. The payoff should be immediate enough to try the other line from a standing start.

Fukio Mitsuji describes varying stress and the relief of a burst across a whole game in [his BEEP! interview](https://shmuplations.com/bubblebobble/). That is why a crowded room leads into a compact setup puzzle. [Code the Classics, pp. 50–54](https://magazines-static.raspberrypi.org/books/full_pdfs/000/000/034/original/Code_the_Classics-book.pdf#page=52) describes how Bubble Bobble combines platform placement, drifting traps and limited capture duration. Its [advanced jump techniques](https://strategywiki.org/wiki/Bubble_Bobble/Gameplay) let a familiar button acquire a second use. Here **stationary** seals let the player choose a launch point and trust it. A short rebound puts Donut back on the same lane. A held rebound climbs. We can make height choice valuable while still providing ordinary steps to every required target. Keep the bonus timer gentle. A nervous player deserves time to try a route before being punished for standing still.

The rhythm is six sets of three. Teach alignment, then timing, then luring, then reuse those skills on wider and stranger routes. A first-time player can afford to take every target alone. High Keep introduces seven targets, but its middle ram walks away from the landing first. Feed Run immediately offers a short, spectacular payoff.

## Rules shared by all rooms

- **Start and finish.** First movement, A or B wakes the room. Three hearts at entry. Clear every enemy, with no combination or time requirement. A hit breaks the scoring chain, gives 70 simulation steps of protection and costs one heart. At zero hearts, A retries. In the collection every room starts at zero points, each card shows the local chain, and only a surviving clear can improve the permanent room best. A on the final card opens the map. The standalone build restores cumulative entry points, keeps a session best, reports the run chain at ALL CLEAR and starts another run with A. Select leaves the collection game. Start pauses during play.
- **Motion.** Left and Right accelerate to 1.875 px per step. A tap rises 18–23 px, a nine-step press 33 px, a held jump up to 39 px. A held rebound begins 14 px above the target’s feet and climbs another 34 px. Hold Down in descent to reach 4 px per step. The next shelf catches Donut. Release and press Down again to drop through just that shelf. A new cast or jump can queue for seven steps. The ledge grace counter starts at five. A simulation step is one active frame at about 59.73 Hz, excluding hit stops and pause.
- **Contact.** Paws can overhang a shelf by 3 px at either end. A live enemy hits if the centers are at most 7 px apart and Donut’s paws are between 5 px above and 9 px below its feet. Rising from at least 12 px below lets her jump up through a guarded shelf. Cast, dodge or land clear on the way back. A hit adds a four-frame stop, seven steps of recoil and 70 steps of protection. The three hearts reset every room.
- **Trap and release.** B casts forward 5 px per step up to 75 px, with 6 px horizontal and 7 px vertical tolerance. The next shot is available after 15 steps and passes existing seals. Each lasts 180 steps. Purple in the last 47 steps signals imminent escape. Sides and upward passes are safe. Descend within 10 px of the center to burst. A star marks a linked neighbor. Both preview and propagation require |Δx| ≤ 48, |Δy| ≤ 32 and |Δx| + |Δy| ≤ 60, measured at feet. A linked neighbor lights a six-step fuse and can propagate again. A burst pauses normal motion for three frames and grants at least twelve protected steps for the rebound.
- **Scoring.** The first burst pays 100, then 200, 400, 800, 1,600, 3,200 and 6,400 as long as the next pop arrives before the 120-step meter empties. A physical link and a timely second pounce both advance that meter. A room cleared from just one landing pays a separate 500 on the results card. The 40-second clock loses one count per 60 steps. Add 10 per count left, up to 400. A miss cannot farm score because a retry restores the checkpoint. Every room uses these rules. The room figures give all isolated kills through one uninterrupted chain, before time and the optional one-pounce bonus. For capacity planning, the 101 enemies allow a conservative upper bound of 128,000 if every room paid both bonuses in full.
- **Map coordinates.** The floor always spans x0–159 at y128 and catches a fall through any gap. Start figures are the horizontal center of Donut’s paws. Each `y[x–end]` gives an extra one-way ledge, including the first x and excluding the end x. Positions and feet are in screen pixels. Highest collision plane is y40. All heights on the conservative climbing line are at most 32 px apart. The split in room 17 refers to the lower fighting decks, with a catch floor beneath.
- **Actor notation.** Read `G70<@128[8–76]` as a goblin starting at x70 facing left at y128. Its center patrols x8 through x76, both ends inclusive. A `/n` gives the initial phase in steps, otherwise zero. A bat’s y sets its perch. A Jikininki’s arrow gives its lower landing, with the same horizontal limits on both tiers. Order is also the update order. A newly lit neighbor later in the list takes its first fuse tick that step.

| Actor | Pattern and read | Counterplay |
| --- | --- | --- |
| G · scavenger | Patrol at 6/16 px per step. Swing the sack on alternate steps of the walk cycle. | Use as a reliable anchor or let it approach until one shot can connect two groups. |
| R · horned ram | Walk at 10/16 for phases 0–79 of 128. Paw at the floor through 80–101, then rush at 27/16 for up to 26 steps. Turning at a post ends the rush. | The bright eyes, planted feet and direction signal the charge. Wait for it to close a gap or catch it from above. Feed Run uses a sentry that reacts to Donut’s approach. |
| B · bat | Move at 11/16 on its own patrol. Stay low for the first half of each 64-step cycle, then rise and fall 16 px. The apex spans phases 44–51. Backstage caps the rise at 8 px. | Seal at the bottom for an easy jump, at the apex for a shortcut to a higher ledge. |
| J · Jikininki | Creep at 5/16 along a gold-marked balcony. Trigger within 22 px horizontally when Donut’s feet are at least 12 px lower and at most 8 px below the landing. Lock x, crouch for 22 steps, fall 3 px per step, recover for 36 steps and patrol the landing. | Step away from the crouch, turn and cast. The landing is harmless for 28 crumpled and eight amber steps. A second option is to intercept it high. It drops only once. |

## 01–03 · Court, furnace and keep

### 01 · Moon Court

Lavender moonlight, recessed columns, broad pink stone floor. **Entry 21.** Shelves `96[0–48,96–160] 64[32–128]`.
**4G · 400–1,500.** `G70<@128[8–76] G112<@128/32[92–152] G130<@96/6[102–150] G72>@64/16[43–117]`.

The first two casts keep the same landing prompt until a more urgent cue or the first pounce. Stand in the open lane and cast twice, then tap A and drift onto the pair. Take the right shelf to learn the difference between a tap and a climb. For the longer chain, freeze both low targets and start the climb before popping them. The broad central gap leaves room for a mistimed hop.

### 02 · Furnace

Copper vents and dark wall girders. **Entry 24.** Shelves `96[0–56,104–160] 72[32–128] 40[0–64,104–160]`.
**3G 2R · 500–3,100.** `R105<@128/102[8–152] G116>@96/22[110–152] G50>@72/6[38–73] R113<@72/29[89–122] G27>@40/16[7–57]`.

A floor rush is already underway at a generous distance. Catch it from the entry. The scavenger on the right starts near the inner edge and walks away. Turn back from that catch and cast left through the two middle patrols. Use the 24 px step into the middle, or climb left first and drop onto the first charger. The second ram shares the middle lane with a slower target. Learn to hold fire through a seal.

### 03 · High Keep

Deep turquoise skyline with hanging chains. **Entry 20.** Shelves `104[88–152] 96[0–56] 72[80–120] 64[40–80] 40[0–40,112–160]`.
**2G 3R 2B · 700–12,700.** `G67<@128/5[8–74] R135<@128/82[90–151] B27>@96[7–48] R96>@104[92–148] G58<@64/40[46–74] B105>@72/35[90–114] R124>@40/33[118–153]`.

The lower bat begins on its perch while the high bat is already 6 px above its own. The middle ram walks outward for 80 steps and signals for another 22 before rushing. A defensive run removes the floor pair first and approaches the center from below. For all seven, keep the early bursts alive by casting mid-drop through the staggered center. The upper ram and the lower bat are the two natural endpoints.

## 04–06 · Hatchery

### 04 · Feed Run

Green-blue feed bins, warm brass troughs and a single long return catwalk. **Entry 16.** Shelf `96[16–144]`.
**3G 1R · 400–1,500.** `G42<@128[30–43] G67>@128/16[59–69] G90<@128/32[85–93] R145<@128[109–145]`.

A low horizontal pen breaks up the previous climb. The three patrols cover x30–43, 59–69 and 85–93. The ram waits at x145, outside link range. Approach within 48 px horizontally and 9 px vertically, then use its 22-step warning to decide whether to attack or escape. It rushes left at 27/16 px per step until x109 and walks home at 10/16. It can be lured again. A premature shot leaves it isolated. A tall jump reaches the catwalk and Down commits to the detonation. A cautious player can short-hop each seal under the catwalk or take the high escape while the ram passes. The [trial](Feed%20Run.md) records four controller routes and the timing survey.

### 05 · Open Cages

Copper cage backs and two evenly lit pens. **Entry 80.** Shelves `96[0–56,104–160] 72[56–104] 48[16–56,104–144]`.
**2G 2B 1R · 500–3,100.** `G36>@128[9–62] R130<@128/36[94–152] B40>@96/12[8–46] B120<@96/44[114–152] G75>@72/8[62–98]`.

Work one pen at a time or use the middle scavenger as the hinge. A high bat catch can join the two sides through the middle step. A low catch can link to the floor directly. Pick the height before firing.

### 06 · Hatchery

Straw-colored ledge rims, hatching shells, raised grate. **Entry 18.** Shelves `104[80–160] 96[0–48] 72[24–104] 48[96–152]`.
**3G 2R 1B · 600–6,300.** `G56<@128[8–70] R125<@128/38[86–152] G113>@104/16[86–152] B21>@96/13[7–42] R75<@72/66[58–98] G132<@48/8[103–146]`.

Use the left lift while the center ram paws, then sweep down the right. For safety, clear the low pair first and approach each shelf from the opposite direction. The expert route adds a catch during a chain. Refresh the first seal on the way down, pounce on it and cast toward the right shelf as Donut rises. The newly trapped scavenger catches the pulse from below and carries it to the upper ram.

## 07–09 · Over City

### 07 · Bell Tower

A bronze bell over a narrow marked balcony, open sky behind the lower deck. **Entry 16.** Shelves `96[40–120] 64[72–144]`.
**3G 1J · 400–1,500.** `G52<@128[8–52] G128>@128/8[108–152] J78<@96→128[68–92] G99>@64/16[78–138]`.

Remove a floor sentry, step under the balcony and retreat while the pale silhouette curls. Cast after it lands. A second approach takes the upper target first and seals the dropper before it moves. One new risk, two clear exits.

### 08 · Sky Market

Two striped awnings and hanging lanterns. **Entry 80.** Shelves `96[0–64,96–160] 72[48–112] 48[0–48,112–160]`.
**2G 2J 1B · 500–3,100.** `G25>@128[8–27] G132<@128/8[132–152] J57<@96→128[48–57] J107<@96→128[103–116] B76>@72/23[54–106]`.

The center starts clear of both drop zones. Feint left, then cut right early enough to lock the two droppers within link range. A safe route isolates the two falling enemies. A bold route pulls both to the floor to line up four targets. The bat overhead rewards choosing the correct flank for the last rebound.

### 09 · Rooftops

Maroon roof ridges and a thin gold skyline. **Entry 16.** Shelves `96[0–64,96–160] 72[48–112] 40[64–96]`.
**2G 2R 2J · 600–6,300.** `R98<@128/22[8–152] G39>@96/6[8–39] R134<@96/55[124–152] J58>@72→96[55–60] J104<@72→96[100–108] G76>@40/18[69–91]`.

Choose the approach before crossing the ridge. Here and in the other rooms, two unsuccessful short hops with one live enemy at least 24 px overhead can bring up a two-second climb tip. It clears on a higher landing and appears at most once per attempt. The falling enemies land at the inner ends of the two roofs, changing which side is safe. Cast under a crouching dropper, carry the rebound above the ridge or clear each roof from the edge.

## 10–12 · Iron Tangle

### 10 · Platform 83

Enamel platform signs and shaded window bays. **Entry 16.** Shelves `104[0–32,128–160] 80[16–144] 56[0–40,120–160]`.
**4G 1R · 500–3,100.** `R122<@128/30[8–152] G37>@80[23–40] G65<@80/12[56–68] G95>@80/24[84–98] G127<@80/36[114–137]`.

Decide which end stair to take while the ram closes. Walk through the first two seals before casting across the platform. Hop onto an end step and double back above the line. Leave the floor target as a safety catch or open with it to protect the return.

### 11 · Transfer

Two lit signal housings around a narrow dark shaft. **Entry 78.** Shelves `96[8–64,96–152] 72[96–136] 64[24–64] 40[56–104]`.
**1G 2R 2B · 500–3,100.** `R28>@128/15[8–70] R133<@128/67[90–152] B36>@96/18[15–57] B125<@72/50[101–131] G80<@40/7[62–98]`.

The low right step is clear of bats. Climb it for a quiet approach, or rebound from the left and fire across the gap. Trapping the right bat near its inner post can link it to the walker above. Drop through the steps to the last ram. A full running jump also clears the gap. The two floor rushes arrive at different times. The x78 start lies just beyond both patrols and lets a player stop for a second look.

### 12 · Iron Tangle

Crossed girders and a warm switching lantern between steel beams. **Entry 16.** Shelves `104[0–72] 96[88–160] 72[32–128] 40[16–80]`.
**2G 2R 2B 1J · 700–12,700.** `G53<@128[9–72] R132<@128/39[88–152] B30>@104/4[8–64] B126<@96/36[126–152] R93<@72/76[89–110] G43>@72/16[38–50] J66<@40→72[66–73]`.

Lead the high dropper down between the two middle patrols. An early catch isolates it at the top and frees the long shelf for a safe return. The left perch sits 8 px lower so a jump reaches the middle shelf and four wide seals can coexist without losing Donut. Freeze the left bat halfway up at y96 to connect the middle cluster to the floor. The final pounce on the fallen Jikininki can send the whole room up.

## 13–15 · Sand castle

### 13 · Sand Castle

Wind-carved sandstone and a broad pyramid. **Entry 16.** Shelves `104[16–144] 80[40–120] 56[64–96]`.
**3G 2B · 500–3,100.** `G61<@128[8–72] G122<@128/18[88–152] B35>@104/12[22–62] B133<@104/44[98–138] G83<@56/5[69–91]`.

Approach from the outside to use each quiet step. For a faster climb, line up a low bat catch with the center, hold A on the rebound and bypass the intervening shelf. Delay the second bat until the descent.

### 14 · Watchtower

Twin red watch posts with inward brass steps. **Entry 80.** Shelves `104[48–120] 80[8–72,120–160] 48[8–56,104–152]`.
**2R 2B 2J · 600–6,300.** `R32>@128/37[8–72] R130<@128/3[88–152] B57<@80/14[48–68] B135>@80/46[130–153] J31>@48→80[15–32] J112<@48→104[107–114]`.

The left dropper stays up on the bat’s deck. The right one can fall through the gap onto the middle step. Catch it there between the low ram and the bat to send a burst up the tower. For safety, approach each tower separately, catch the bat low and step away from the drop before firing.

### 15 · Hump Town

A crescent moon and domes over a sunken center. **Entry 16.** Shelves `104[48–112] 96[0–40,120–160] 72[16–64,96–144] 48[56–104]`.
**2G 3R 2B · 700–12,700.** `R49>@128/2[8–52] R85<@128/45[68–98] R132<@128/88[114–152] G81>@104/18[54–106] B41<@72/8[22–44] B117>@72/40[116–138] G76>@48/12[60–100]`.

Save an outside shelf as an exit. A patient route freezes the three charges in succession. Watch the scavenger before jumping. Backing away from the bowl gives Donut room to turn, catch it and descend through the middle onto the low cluster. Launch from the rightmost ram toward the waiting bat. The top scavenger can keep the score meter alive on the return.

## 16–18 · Broadcast finale

### 16 · Trophy Hall

Gold plinths and a cool wine-colored gallery. **Entry 16.** Shelves `104[0–88] 80[64–160] 56[0–96] 40[88–152]`.
**2G 2J 2B · 600–6,300.** `G72<@128/6[70–86] B116<@128/23[102–152] J50>@104→128[20–54] B132<@80/55[104–152] J76<@56→80[68–88] G115<@40/9[94–146]`.

A descending zigzag leads each dropper toward an existing anchor. Remove them separately to simplify the climb. A high score needs a look at both bats before committing to the downward line.

### 17 · Backstage

Dark curtains behind split footlights and a high bridge. **Entry 80.** Shelves `104[0–64,96–160] 72[16–64,96–144] 48[40–120]`.
**2G 2R 2J 1B · 700–12,700.** `G34>@128[8–70] R131<@128/27[90–152] R43>@104/70[43–59] G129<@104/15[129–154] J27>@72→104[20–27] J113<@72→104[100–113] B93>@48/37[47–113]`.

Choose a flank before leaving the center. The bridge bat flies right at the start. Climb promptly to seal it with the high right dropper, or let the dropper fall to build a lower detonation. The player can return to the catch floor and start the other side calmly, or use the high bat and rapid turns to keep the rising chord alive. At y40 the frozen bat still allows a landing at y26, two pixels below Donut’s ceiling.

### 18 · Best in Show

A gold crown of ledges over a reprise of the opening pair. **Entry 21.** Shelves `104[0–56] 96[104–160] 72[16–64,96–144] 48[48–112]`.
**2G 2R 2B 1J · 700–12,700.** `G66<@128/5[8–78] R118<@128/68[94–152] B36>@104/7[8–50] B132>@96/39[132–152] R48>@72/32[22–58] J108<@72→96[107–116] G80>@48/19[54–106]`.

Two tested routes open with the familiar floor pair, one target at a time. On the left ascent, climb the bat and ram, turn on the crown, catch the Jikininki high and finish on the right bat. On the right ascent, lure the Jikininki down, take the bat, cross the crown and descend the left flank. Each route earned 119,950 across the campaign on seven separate final landings. For the extra 500, keep the dropper high, form a ladder of seals on both sides and burst all seven with one pounce. A quicker clock added another 20 for 120,470.

The two opposite approaches and their actual pop order are in [pressure.py](pressure.py). The [full collection of Magic routes](check.py) includes a slower finale where every previous meter expires before the next catch pays out.
