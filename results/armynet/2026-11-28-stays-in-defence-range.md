# Stays inside known defence range: how long, how each ended, what was traded (G2, U1, G1 games)

Plan: the Fable session 11-28. In games the model spends .93 of its cluster time under defences, G1 .47; the
[force-target bar](2026-11-28-force-target-defence-bar.md) explains only a small part of that. The question here is
whether the rest comes from commitment: once the army is inside a defended cluster, how long it stays, and whether
those stays pay.
**Reader: memory fix on** (`BARAI_ABSENT=1`), `objectives_army.py --mvr-log ... --side model|rules` (new "stays"
lines; `runtime/armynet/stays.sh`, outputs `runtime/armynet/stays-<set>-<side>.txt`). The games are the existing
12-seed sets mvr-g2 (G2), mvr-u3 (U1, contact3m) and mvr-g1 (G1), each read for the model side and for the rules army
it played. No new games, so there is no loss-turn table (the U1 and G pages carry it).

## What a stay is

- One armed unit of ours, at a live enemy cluster (a building in its reach), standing inside the range of an enemy
  defence its side knows of.
- It lasts until the unit leaves (left), dies (died), or what it stood against is gone:
  - the buildings that were in its reach all died (cluster destroyed);
  - every known defence that covered it died (defence destroyed).
- Stays still running when the game ends are "open".
- Metal traded: enemy building metal that died in its reach during the stay, shared equally among our units then in
  reach; and its own metal if it died.
- Samples come every 10 s, so durations are in steps of 10 s. "10 s" means seen in range once or twice.
- Shares below are of stay metal (each stay weighted by the unit's metal).

## Results

| | stays | stay metal | killed in stays | lost in stays | lost per killed | stay metal in long stays (30 s+) |
|---|---|---|---|---|---|---|
| **G2 model** | 742 | 250,733 | 89,165 | 118,384 | **1.33** | .284 |
| rules army in the G2 games | 674 | 193,855 | 98,649 | 89,644 | 0.91 | .175 |
| **U1 (contact3m)** | 580 | 191,982 | 96,398 | 93,866 | **0.97** | .233 |
| rules army in the U1 games | 1,116 | 504,444 | 190,307 | 157,291 | 0.83 | .240 |
| **G1** | 408 | 249,890 | 177,461 | 55,792 | **0.31** | .314 |
| rules army in the G1 games | 791 | 201,871 | 123,464 | 94,646 | 0.77 | .240 |

Short stays (under 30 s; .69-.83 of stay metal). Shares of short-stay metal by how each ended:

| | cluster destroyed | defence destroyed | left | died | **died having killed less than its own metal** | died: killed per stay metal |
|---|---|---|---|---|---|---|
| G2 model | .067 | .174 | .195 | .551 | **.493** | 0.38 |
| rules (G2 games) | .058 | .214 | .233 | .486 | .414 | 0.62 |
| U1 (contact3m) | .038 | .126 | .232 | .542 | **.487** | 0.45 |
| rules (U1 games) | .106 | .313 | .257 | .272 | .211 | 0.69 |
| G1 | .102 | .251 | .140 | .271 | **.236** | 0.93 |

Long stays (30 s or more). Shares of long-stay metal:

| | **killed the cluster or its defence** | **died for little** (killed less than its own metal) | died, traded at least even | left | open at game end |
|---|---|---|---|---|---|
| G2 model | .243 | .233 | .041 | .076 | **.407** (median 200 s, killed per stay metal 0.36) |
| rules (G2 games) | .148 | .294 | .056 | **.476** | .026 |
| U1 (contact3m) | **.536** | .211 | .102 | .150 | 0 |
| rules (U1 games) | .175 | .406 | .030 | .361 | .027 |
| G1 | **.786** | .067 | .051 | .052 | .044 |

## Read

1. **Long stays are not where the model loses.**
   - U1's long stays end with the cluster or its defence destroyed .54 of the time (G1 .79), against the rules army's
     .15-.18.
   - The model dies for little in a long stay no more often than the rules army: G2 .23 and U1 .21, against .29 and
     .41.
   - The rules army leaves long stays far more (.36-.48 against .08-.15).
   - A long stay by the model is mostly the good kind Fable named: it kills the cluster.
2. **G2 has one bad long stay: units parked in range until the game ends.** These are .41 of its long-stay metal, a
   median 200 s, killing 0.36 of their metal. U1 has none, and the rules army and G1 almost none. This is G2-specific
   and fits a force that stops being clicked (its idle forces) while standing inside a defence's range.
3. **The model's losses are in short stays:** units entering range and dying within one or two samples having
   killed less than themselves.
   - That is .49 of G2's and U1's short-stay metal, against .41 and .21 for the rules army in the same games, and .24
     for G1.
   - When they die, they have killed 0.38-0.45 of their metal (G1 0.93).
   - Short stays are 70-80% of all stay metal. This is where G2's lost per killed of 1.33 (U1 0.97, G1 0.31) comes
     from.
4. **So the in-game gap is mostly how the model fights in its first seconds inside range, not how long it stays.**
   - G1's release hands those seconds to the AI's own fight logic. It halves the short deaths for little (.24 vs
     .49) and trades two and a half times better when its units do die there.
   - That points at the unit layer at a defended cluster: what each unit does on arrival (which target, stopping at
     range or walking in, pulling back when hurt). The force head's choice of cluster and the dwell matter less.
5. **For contact5m:** its force-head change can cut covered clicks by up to a fifth (the force-target bar). The
   defence-coverage input also reaches the unit heads and the pointer, which own the first seconds in range. So its
   page should add this measure: short-stay deaths for little. It needs new games, so it waits for Fable's go.
   Offline, the contact bars stand in for it.

## How the short stays that die for little arrive (Fable's split, same data)

At each stay's entry and at the next sample (10 s on): our armed metal inside the range of the known defences
covering the unit (the unit itself included), against those defences' own metal. Split into ground and air, since
the losses include many bombers. Reader and games as above.

**Ground and air apart.** Short stays "dying for little" are a share of that part's short-stay metal.

| | ground: share of stay metal | ground: lost per killed in stays | ground: short stays dying for little | air: share of stay metal | air: short stays dying for little |
|---|---|---|---|---|---|
| G2 model | .741 | 1.05 | .337 | .259 | .776 |
| rules (G2 games) | .698 | 0.95 | .297 | .302 | .631 |
| U1 (contact3m) | .731 | 1.14 | **.406** | .269 | .678 |
| rules (U1 games) | .793 | 1.08 | **.123** | .207 | .482 |
| G1 | .877 | 0.21 | .129 | .123 | .755 |

**Ground short stays dying for little, at entry.**

| | median ours / defences' metal at entry | at +10 s | entered outweighed (under 1x) | entered alone |
|---|---|---|---|---|
| G2 model | 1.48 | 1.45 | .157 | .006 |
| rules (G2 games) | 1.23 | 0.81 | .277 | .028 |
| U1 (contact3m) | 1.38 | 1.33 | .204 | .032 |
| rules (U1 games) | 1.25 | 1.13 | .187 | .071 |
| G1 | 1.66 | 1.69 | .254 | 0 |

Ground short stays that did not die for little entered at a median of 2.9-4.0x.

**Ground short stays by mass at entry.** Each cell is: share of entries in that band / of those, died for little.

| | under 1x | 1-2x | 2-4x | 4x or more |
|---|---|---|---|---|
| G2 model | .085 / .62 | .282 / .50 | .265 / .28 | .369 / .19 |
| rules (G2 games) | .148 / .56 | .209 / .40 | .248 / .27 | .395 / .16 |
| U1 (contact3m) | .143 / .58 | .240 / .61 | .226 / .37 | .391 / **.24** |
| rules (U1 games) | .073 / .32 | .227 / .25 | .187 / .20 | .513 / **.01** |
| G1 | .054 / .61 | .068 / .37 | .116 / .19 | **.762** / .06 |

**Which units.** The model's ground losses are the main line, not fast raiders:
- G2: Fido .21, Platypus .13, Sharpshooter .09, Termite .08, Can .07, Fatboy .07, Sumo .06.
- U1: Fatboy .27, Sharpshooter .16, Fido .14, Sumo .11, Termite .08.

Raiders do not appear in the top ten. The air losses are bombers (Shadow, Thunder; G2 also Phoenix, Liche) dying in
covered ground: .68-.78 of the model's air short-stay metal, against .48-.63 for the rules army. That is a separate
fault, about anti-air and where bombers fly. These ranges are ground-weapon defences only.

### Read

1. **Not a trickle.** The model's dying ground units almost never enter alone (.006-.03). They enter with a median
   1.4-1.5x the defences' metal around them, as much as the rules army's dying units (1.2x) or more. 16-20% enter
   outweighed, against 19-28% for the rules army.
2. **Both faults are present, and they show up against different arms.**
   - **Entering in weight is what G1 adds over G2:** G1 enters at 4x or more .76 of the time, against .37 for G2. The
     plain model enters about as massed as the rules army (.37-.39 against .40-.51 at 4x or more). The release that
     makes G1 trade 0.21 does its work before entry as well as after.
   - **Fighting on arrival is contact3m's fault:** at the same mass, U1 dies for little about twice as often as the
     rules army in every band (4x or more: .24 against .01; 1-2x: .61 against .25), and more often than G2 above 1x.
     The in-contact fine-tune made the first seconds in range worse at equal mass, not better.
3. **For contact5m:** the coverage input can only help (b), the unit heads' choice of where to stand and what to
   shoot. Its bar now has Fable's line: unit orders entering known defence range with less of our armed metal there
   than the defences' own (every unit sent in at the same moment counted). Fault (a) is a force-layer matter: gather
   to several times the covering defences' metal, then enter, as G1's release does. A coverage input will not fix it
   alone.

## Unit heads active, and where the dying units stood (Fable's second split, same data)

Ground short stays that die for little:
- **Unit heads active at entry:** serve's `--unit-contact` rule, a visible enemy army unit within 600.
- **Where the unit stood:** at its last sample in the stay, its own weapon range against the nearest covering gun's
  distance and range.
- **"Outranging the gun":** own range above the gun's by more than 50.
- **"Point blank":** within half its own range of the gun.

| | unit heads active at entry (share of dying-for-little metal) | not active | outranging the gun and standing inside its range: active / not | point blank: active / not | median own range / distance to the gun / gun range: active; not active |
|---|---|---|---|---|---|
| **U1 (contact3m)** | .414 | **.586** | .016 / .096 | .010 / .053 | 215 / 387 / 975; 650 / 574 / 1312 |
| rules (U1 games) | .568 | .432 | 0 / .088 | .028 / .017 | 215 / 412 / 1220; 475 / 472 / 1220 |
| G2 model | .515 | .485 | 0 / .030 | .005 / .030 | 275 / 391 / 620; 275 / 411 / 1220 |
| rules (G2 games) | .411 | .589 | 0 / .099 | 0 / .002 | 275 / 372 / 1220; 380 / 517 / 1220 |
| G1 | .530 | .470 | .029 / .066 | .029 / .074 | 475 / 475 / 1220; 650 / 528 / 1220 |

- **Most of U1's dying-for-little metal had the unit heads off (.59).** No enemy army was in sight within 600, so
  those units stood under the guns on their force's order. This is the contact-rule gap Fable named: with only
  buildings near, the unit heads never act.
- **Standing inside a gun's range while out-ranging it is rare** (.02-.10). Closing to point blank is rarer still
  (.01-.05).
- **The guns out-range our dying units:** median gun range 975-1,312 against their own 215-650. In most of these
  deaths, no position outside the gun's range would also have been inside the unit's own. A unit can only use its
  range against a gun when it has the longer one.
- So of Fable's two candidates, the stays data points to the contact-rule gap, not to where the unit heads stand.

## Presumed starts and remembered extractors as targets in games (same games)

Share of armed metal-time whose standing order aims within 1,500 of a presumed enemy start not yet seen (ground-truth
start positions, counted only while no enemy building is known near them), or within 300 of a remembered enemy
extractor. Of all metal-time, and of the time with an order somewhere.

| | presumed start, unseen: all / ordered | remembered extractor: all / ordered |
|---|---|---|
| **U1 (contact3m)** | .007 / .014 | .026 / .050 |
| rules (U1 games) | .001 / .003 | .027 / .048 |
| G2 model | .000 / .001 | .055 / .085 |
| rules (G2 games) | .010 / .017 | .035 / .060 |
| G1 | .005 / .008 | .057 / .098 |

- **Both still act as targets in games.** contact3m aims at remembered extractors as often as the rules army does
  (.050 vs .048 of ordered time), and G2 and G1 more often (.085-.098).
- **Presumed starts are rare targets for every arm** (under .02). On Red Comet 1v1 the enemy base is seen early, so
  little time passes with a start still unseen.
- These games do not show whether the model would advance on a base it has never seen. That needs an unscouted test:
  a larger map, or the gym's s1 without `side.seen`.

<!-- meta {"topic": "armynet", "date": "2026-11-28", "title": "Stays inside known defence range: how long, how each ended, what was traded (G2, U1, G1 games)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No new games (G2, U1, G1 sets re-read, model and rules sides). Long stays mostly kill the cluster (U1 .54, G1 .79 vs rules .15-.18); the model dies for little in them no more than the rules army (.21-.23 vs .29-.41). G2 parks units in range until the game ends (.41 of long-stay metal, 200 s). The losses are short stays: units dying within 10-20 s of entering range having killed less than themselves, .49 of G2's and U1's short-stay metal vs .21-.41 rules, .24 G1. Stay lost per killed G2 1.33, U1 0.97, G1 0.31. The gap is the first seconds in range, not the dwell. Reader: memory fix on."} -->
