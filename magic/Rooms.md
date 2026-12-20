# Magic Missile Mayhem · Nine stages, eighteen rooms

The eighteen built rooms use [a shared set of records](stages.py) for every visible ledge, landing and patrol. The first three keep the reviewed ledges from `f295db6`. The [art inventory](Art.md) covers the source masters. The [verification report](Verification.md) compares full score chains, deliberate solo catches and alternate routes.

## What makes another run interesting

Watching a group bunch up is half the fun. The decision comes when one more carefully timed trap could join two rows just before the first one breaks. The payoff should be immediate enough to try the other line from a standing start.

Fukio Mitsuji describes varying stress and the relief of a burst across a whole game in [his BEEP! interview](https://shmuplations.com/bubblebobble/). That is why a crowded room leads into a compact setup puzzle. [Code the Classics, pp. 50–54](https://magazines-static.raspberrypi.org/books/full_pdfs/000/000/034/original/Code_the_Classics-book.pdf#page=52) describes how Bubble Bobble combines platform placement, drifting traps and limited capture duration. Its [advanced jump techniques](https://strategywiki.org/wiki/Bubble_Bobble/Gameplay) let a familiar button acquire a second use. [Arcade strategy notes](https://raine.1emulation.com/zzapraine/issue2/bublbobl.html) describe taking advantage of bubbles that rise and collect. Our seals give Donut a moment to land, then draw toward center inside a bounded current. That preserves a quick hop, a deliberate held rebound and ordinary stairs to every required target. Every enemy can be taken alone.

The [nine map stops](README.md#nine-stages) pair consecutive rooms. The numbers below index the 18 room layouts and their six art and music sets. High Keep brings seven targets early. Its middle knight walks away from the landing first. Feed Run cuts back to four and invites a patient player to turn the knight into the fourth link.

## Rules shared by all rooms

- **Start and finish.** First movement, A or B wakes each room. A stage starts with three hearts. Clear every enemy in both rooms, with no combination or time requirement. A hit breaks the scoring chain, gives 70 simulation steps of protection and costs one heart. Enter Room 2 with the first room’s score and one heart restored, up to three. At zero hearts, A restarts the entire stage at Room 1 with three hearts and zero stage points. Release the button and press again to move. A completed pair can improve the stage best. On the final card A returns to Games or opens the [ending](../arcade/Menu-review.md#grand-champion) on the first verified 27th clear. Start replays Stage 9 and B opens its map. The standalone build keeps a cumulative score, reports the run chain at ALL CLEAR and starts another run with A. Select leaves the collection game. Start pauses during play.
- **Motion.** Left and Right accelerate to 1.875 px per step. A tap rises 19–23 px in the first eight steps, a nine-step press 27 px, a twelve-step press 33 px, a held jump up to 39 px. A rebound starts 14 px above the orb’s feet. Release for a 3 px kick or hold for up to another 34 px. An orb already high in the air may put Donut directly onto the shelf above. Hold Down in descent to reach 4 px per step. The next shelf catches Donut. Release and press Down again to drop through just that shelf. A new cast or jump can queue for seven steps. The ledge grace counter starts at five. A simulation step is one active frame at about 59.73 Hz, excluding hit stops and pause.
- **Contact.** Paws can overhang a shelf by 3 px at either end. A live enemy hits if the centers are at most 7 px apart and Donut’s paws are between 5 px above and 9 px below its feet. Rising from at least 12 px below lets her jump up through a guarded shelf. Cast, dodge or land clear on the way back. A hit adds a four-frame stop, seven steps of recoil and 70 steps of protection. The three hearts reset at the start of each stage.
- **Trap and release.** B casts forward 5 px per step up to 75 px, with 6 px horizontal and 7 px vertical tolerance. The next shot is available after 15 steps and passes existing seals. A seal lasts 144 to 224 active steps. It holds for the first 40, rises at one pixel per eight steps while 136 or more remain, then one per four until the warning, and drifts toward x80 inside the patrol. Its lift stops at its room limit or 16 px above the catch, whichever comes first. Committed divers keep their horizontal mark. Purple in the last 47 steps signals imminent escape. The last 16 allow it to sink back to its catch height. Sides and upward passes are safe. Descend within 10 px of the center to burst. Stars mark the biggest linked group, breaking ties by spawn order. Other pairs still pop together. Seals wait while the fuse travels and a fresh cast may join it. Both preview and propagation require |Δx| ≤ 52, |Δy| ≤ 34 and |Δx| + |Δy| ≤ 64, measured at feet. A linked neighbor lights a six-step fuse and can propagate again. A burst pauses normal motion for three frames and grants at least twelve protected steps for the rebound.
- **Scoring.** The first burst pays 100, then 200, 400, 800, 1,600, 3,200 and 6,400 as long as the next pop arrives before the 120-step meter empties. A physical link and a timely second pounce both advance that meter. A room cleared from just one landing pays a separate 500 on the results card. The 40-second clock loses one count per 60 steps. Add 10 per count left, up to 400. A retry drops the points from both rooms of the failed attempt. Every room uses these rules. The room figures give all isolated kills through one uninterrupted chain, before time and the optional one-pounce bonus. For capacity planning, the 102 enemies allow a conservative upper bound of 131,200 if every room paid both bonuses in full.
- **Map coordinates.** The floor always spans x0–159 at y128 and catches a fall through any gap. Start figures are the horizontal center of Donut’s paws. Each `y[x–end]` gives an extra one-way ledge, including the first x and excluding the end x. Positions and feet are in screen pixels. Highest collision plane is y40. All heights on the conservative climbing line are at most 32 px apart. The split in room 17 refers to the lower fighting decks, with a catch floor beneath.
- **Actor notation.** Read `G70<@128[8–76]` as a goblin starting at x70 facing left at y128. Its center patrols x8 through x76, both ends inclusive. A `/n` gives the initial phase in steps, otherwise zero. A Vespa’s y sets its perch. A plus gives the travel limit measured upwards from the starting tier. A Jikininki’s arrow gives its lower landing, with the same horizontal limits on both tiers. Order is also the update order. A newly lit neighbor later in the list takes its first fuse tick that step.

| Actor | Pattern and read | Counterplay |
| --- | --- | --- |
| G · scavenger | Patrol at 6/16 px per step. Swing the sack on alternate steps of the walk cycle. | Use as a reliable anchor or let it approach until one shot can connect two groups. |
| K · Tuskling Knight | Walk at 10/16 for phases 0–79 of 128. Raise the goblet through 80–101, then rush at 27/16 for up to 26 steps. Turning at a post ends the rush. | The bright eyes, planted feet and direction signal the charge. Wait for it to close a gap or catch it from above. Feed Run uses a sentry that reacts to Donut’s approach. |
| V · Brindled Vespa | Move at 11/16 on its own patrol. Stay low for the first half of each 64-step cycle, then rise and fall 16 px. The apex spans phases 44–51. The Masquerade caps the rise at 8 px. | Seal at the bottom for an easy jump, at the apex for a shortcut to a higher ledge. |
| J · Jikininki | Creep at 5/16 along a gold-marked balcony. Trigger within 22 px horizontally when Donut’s feet are at least 12 px lower and at most 8 px below the landing. Lock x, crouch for 22 steps, fall 3 px per step, recover for 36 steps and patrol the landing. | Step away from the crouch, turn and cast. The landing is harmless for 28 crumpled and eight amber steps. A second option is to intercept it high. It drops only once. |

## Stage pressure

[The timing table](storm.asm) adds the movement increment to the patrol and rush speeds above. Waiting actors still wait. Each row reads from left to right in room order. Times count active steps. The first four stages introduce basic movement and control of the seals.

| Room | Extra speed in sixteenths of a pixel | Seal life | Quiet | Gold line |
| --- | --- | --- | --- | --- |
| 1–3 | 0 / 1 / 0 | 208 / 224 / 216 | — | — |
| 4–6 | 2 / 1 / 2 | 208 / 216 / 208 | — | — |
| 7–9 | 2 / 3 / 4 | 196 / 200 / 192 | 210 / 184 / 168 | 60 / 58 / 56 |
| 10–12 | 4 / 5 / 5 | 184 / 188 / 180 | 154 / 140 / 126 | 53 / 50 / 48 |
| 13–15 | 6 / 6 / 7 | 180 / 172 / 164 | 118 / 110 / 102 | 46 / 49 / 43 |
| 16–18 | 8 / 9 / 10 | 164 / 176 / 144 | 91 / 78 / 66 | 41 / 39 / 36 |

At the end of each quiet interval a falling whistle and a gold line fix the target to the center of Donut's current tile. A red bolt follows for 12 steps. Its center must be less than 8 px from Donut's center to deal damage. Hit protection, a live fuse or a cleared room prevents damage. Move sideways. Changing height alone leaves you exposed. When the bonus timer reaches zero, each new quiet interval is halved and rounded down. The gold warning and the strike keep their usual duration. Pause freezes this sequence.

## 01–03 · Court, furnace and keep

### 01 · Moon Court

Lavender moonlight, recessed columns, broad pink stone floor. **Entry 21.** Shelves `96[0–48,96–160] 64[32–128]`.
**4G · 400–1,500.** `G70<@128[8–76]+14 G112<@128/32[92–152]+14 G130<@96/6[102–150]+14 G62>@64/16[43–117]+14`.

The bottom pair can be taken at once. Hold B, then drift onto them with a short hop. Climb the right shelf and catch the high goblin coming back. For a sweep, start up the left side while the low pair gathers. The upper patrol now begins close enough to intercept from that ascent.

### 02 · Furnace

Copper vents and dark wall girders. **Entry 24.** Shelves `96[0–56,104–160] 72[32–128] 40[0–64,104–160]`.
**2K 3G · 500–3,100.** `K105<@128/102[8–152]+14 G116>@96/22[110–152]+6 G50>@72/6[38–73]+14 K113<@72/29[89–122]+14 G27>@40/16[7–57]+0`.

Intercept the knight coming down the floor. The right scavenger walks away from the inner edge. Turn back and fire through the two middle patrols. Use the 24 px step into the middle or climb left first and drop onto the first knight.

### 03 · High Keep

Deep turquoise skyline with hanging chains. **Entry 20.** Shelves `104[88–152] 96[0–56] 72[80–120] 64[40–80] 40[0–40,112–160]`.
**2G 3K 2V · 700–12,700.** `G67<@128/5[8–74]+14 K135<@128/82[90–151]+6 V27>@96[7–48]+16 K96>@104[92–148]+14 G58<@64/40[46–74]+14 V105>@72/35[90–114]+16 K124>@40/33[118–153]+0`.

One Vespa begins on the low left perch. Its partner is already airborne. The middle knight walks outward before it charges. The floor pair makes a safe opening. Catching the staggered center at the right height joins both high endpoints.

## 04–06 · Hatchery

### 04 · Feed Run

Green-blue feed bins, warm brass troughs and a single long return catwalk. **Entry 16.** Shelves `96[16–144]`.
**3G 1K · 400–1,500.** `G35<@128[20–35]+14 G62>@128/16[51–65]+14 G90<@128/32[81–94]+14 K152<@128[110–152]+14`.

This pen has one long catwalk. The sentry at x152 watches for Donut within 48 px horizontally and 9 px vertically. After 22 steps of warning it rushes left at 27/16 px per step, stops at x110 and walks home at 10/16. An early shot may strand it beyond link range. Wait, escape over it, or short-hop through one seal at a time. The [trial](Feed%20Run.md) compares all three.

### 05 · Open Cages

Copper cage backs and two evenly lit pens. **Entry 80.** Shelves `96[0–56,104–160] 72[56–104] 48[16–56,104–144]`.
**2G 1K 2V · 500–3,100.** `G36>@128[9–62]+14 K130<@128/36[94–152]+14 V40>@96/12[8–46]+16 V120<@96/44[114–152]+16 G75>@72/8[62–98]+8`.

Work one pen at a time. A high Vespa catch can join both sides through the middle scavenger. A low catch can link straight to the floor. Watch the stars change as separate pairs gather.

### 06 · Hatchery

Straw-colored ledge rims, hatching shells, raised grate. **Entry 18.** Shelves `104[80–160] 96[0–48] 72[24–104] 48[96–152]`.
**2G 3K 1V · 600–6,300.** `G56<@128[8–70]+6 K125<@128/38[86–152]+6 G113>@104/16[86–152]+14 V34<@96/33[7–42]+16 K75<@72/66[58–98]+8 K132<@48/46[103–146]+8`.

Check the approaching Vespa before you climb on the left. The knight at the top can rush too. Sweep down the right side. A cautious route removes the floor pair first. A faster line uses the right shelf catch to carry the burst from below toward the upper knight.

## 07–09 · Over City

### 07 · Bell Tower

A bronze bell over a narrow marked balcony, open sky behind the lower deck. **Entry 16.** Shelves `96[40–120] 64[72–144]`.
**3G 1J · 400–1,500.** `G52<@128[8–56]+14 G116<@128/8[104–152]+14 J82<@96→128[72–88]+14 G106<@64/16[78–138]+14`.

Step beneath the marked ledge and retreat as the Jikininki crouches. Catch the landing or seal it up high before it drops. The revised upper walk and the drifting low pair give several ways to join the middle.

### 08 · Sky Market

Two striped awnings and hanging lanterns. **Entry 80.** Shelves `96[0–64,96–160] 72[48–112] 48[0–48,112–160]`.
**2G 2J 1V · 500–3,100.** `G25>@128[8–27]+14 G132<@128/8[132–152]+14 J57<@96→128[43–60]+6 J107<@96→128[99–116]+6 V76>@72/23[54–106]+16`.

The center starts between two drop zones. Feint, then turn. The Jikininki can join both floor goblins. A careful player can isolate them instead. The Vespa overhead rewards choosing the right side for the last rebound.

### 09 · Rooftops

Maroon roof ridges and a thin gold skyline. **Entry 16.** Shelves `96[0–72,88–160] 72[40–120] 40[64–96]`.
**2K 2G 2J · 600–6,300.** `K98<@128/22[8–152]+14 G36>@96/6[8–36]+6 K134<@96/55[124–152]+6 J58>@72→96[52–68]+14 J104<@72→96[92–108]+14 G76>@40/18[69–91]+0`.

The two Jikininki land on opposite inner edges. Catch them from outside or approach a crouching one from below. A rebound can cross the ridge. If the final target stays out of reach, a second low miss can bring up a brief climb cue.

## 10–12 · Iron Tangle

### 10 · Platform 83

Enamel platform signs and shaded window bays. **Entry 16.** Shelves `104[0–32,128–160] 80[16–144] 56[0–40,120–160]`.
**1K 4G · 500–3,100.** `K122<@128/30[8–152]+16 G37>@80[19–38]+6 G65<@80/12[54–72]+6 G95>@80/24[88–106]+6 G127<@80/36[122–140]+6`.

Walk through the first two seals before casting down the packed platform. Hop on an end step and double back for the burst. The floor knight can now rise into range of that group if caught early. It needs the full 16 px of lift with the overhead row still low.

### 11 · Transfer

Two lit signal housings around a narrow dark shaft. **Entry 78.** Shelves `96[8–64,96–152] 72[96–136] 64[24–64] 40[56–104]`.
**2K 2V 2G · 600–6,300.** `K28>@128/15[8–70]+14 K133<@128/67[90–152]+14 V36>@96/18[15–57]+16 V125<@72/50[101–131]+16 G80<@40/7[62–98]+0 G55<@64/29[28–60]+6`.

Take the quiet bottom right step or go up from the left. The new goblin on the upper left connects the Vespa to the high guard. The two floor rushes arrive at different times. Start at x78 to watch them or freeze one on each side before climbing.

### 12 · Iron Tangle

Crossed girders and a warm switching lantern between steel beams. **Entry 16.** Shelves `104[0–72] 96[88–160] 72[32–128] 40[16–80]`.
**2G 2K 2V 1J · 700–12,700.** `G53>@128[9–72]+6 K132<@128/39[88–152]+14 V30<@104/37[8–64]+16 V126<@96/36[126–152]+16 K93<@72/76[89–110]+14 G43>@72/16[35–46]+14 J66<@40→72[62–73]+0`.

Lead the high dropper down to complete the middle shelf. Catch it high for a clearer return path. The nearer Vespa begins airborne so the first jump offers a choice. Link a shelf catch to the floor as the low seals come up.

## 13–15 · Sand castle

### 13 · Sand Castle

Wind-carved sandstone and a broad pyramid. **Entry 16.** Shelves `104[16–144] 80[40–120] 56[64–96]`.
**3G 2V · 500–3,100.** `G61<@128[8–72]+5 G122<@128/18[88–152]+5 V35>@104/12[22–62]+16 V133<@104/44[98–138]+16 G83<@56/5[69–91]+14`.

Short hops work under the 24 px steps. A long rebound from a Vespa can skip a step. Use the outside ledges for a quiet approach, then turn back from the top.

### 14 · Watchtower

Twin red watch posts with inward brass steps. **Entry 80.** Shelves `104[48–120] 80[8–72,120–160] 48[8–56,104–152]`.
**2K 2V 2J · 600–6,300.** `K32<@128/37[8–72]+6 K130<@128/3[88–152]+6 V57<@80/14[48–68]+16 V135>@80/46[130–153]+16 J31>@48→80[15–32]+8 J112<@48→104[107–114]+8`.

The left knight walks away first. The left Jikininki lands on the Vespa’s deck. The right one comes down onto the middle step. Catch it between the low knight and the Vespa. They can bridge the tower. A safer alternative clears each flank separately.

### 15 · Hump Town

A crescent moon and domes over a sunken center. **Entry 16.** Shelves `104[48–112] 96[0–40,120–160] 72[16–64,96–144] 48[56–104]`.
**3K 2G 2V · 700–12,700.** `K49>@128/2[8–52]+6 K85<@128/45[68–98]+6 K132<@128/88[114–152]+6 G81>@104/18[54–106]+14 V41<@72/8[22–44]+16 V117>@72/40[116–138]+16 G76>@48/12[60–100]+8`.

Leave an outside shelf for the exit. A patient route catches all three charges. Look for the middle scavenger before jumping up through the bowl. A final catch can join a running fuse.

## 16–18 · The show circuit

### 16 · Trophy Hall

Four ribbons and a small gold mask join the cup in the wine-colored gallery. **Entry 16.** Shelves `104[0–88] 80[64–160] 56[0–96] 40[88–152]`.
**2G 2V 2J · 600–6,300.** `G72<@128/6[70–86]+14 V116<@128/23[102–152]+16 J50>@104→128[20–54]+6 V132<@80/55[104–152]+16 J76<@56→80[68–88]+0 G115<@40/9[94–146]+0`.

The alternating ledges feed each Jikininki toward another target. Taking the two separately makes the ascent safer. Check both Vespas before starting the downward line.

### 17 · The Masquerade

Twin chandeliers frame a gilded mask. The glass window shows the gap between the lower decks. **Entry 80.** Shelves `104[0–64,96–160] 72[16–64,96–144] 48[40–120]`.
**2G 2K 2J 1V · 700–12,700.** `G34>@128[8–70]+6 K131<@128/27[90–152]+6 K48>@104/70[48–60]+14 G129<@104/15[129–154]+14 J27>@72→104[19–32]+8 J113<@72→104[100–113]+8 V93>@48/37[47–113]+8`.

Take one side before committing to the high bridge. Its Vespa opens to the right. Catch it high beside the Jikininki or let the dropper fall for a lower burst. A y40 catch still allows a landing at y26, two pixels below Donut’s ceiling.

### 18 · Best in Show

Gold ledges form a crown around a paw rosette. Two costumed guests watch from the boxes above the cups. Only the enemies on the field count toward the clear. **Entry 21.** Shelves `104[0–56] 96[104–160] 72[16–64,96–144] 48[48–112]`.
**1G 3K 2V 1J · 700–12,700.** `G66<@128/5[8–78]+6 K118<@128/68[94–152]+14 V24>@104/7[8–50]+16 V132>@96/39[132–152]+16 K32<@72/57[22–58]+6 J108<@72→96[107–116]+6 K80>@48/19[54–106]+8`.

Both [alternate routes](pressure.py) start with a floor goblin. Climb left and catch the Jikininki high or turn right and catch it on the way back from its landing. Each takes seven separate landings without losing the meter. The [one-pounce route](check.py) can add the seventh catch during the burst. The last knight guards the golden top step.
