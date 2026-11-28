# Outside the enemy's defence range: which building, and where the units stand (offline)

Plan: the Fable session 11-27, item (1) behind U4. Question: when the rules army attacks a building in contact, is
the building it picks outside every enemy defence it knows of, and do its units stand outside defence range? And do
the models do the same on the same states?
`tools/armynet/contact_bar.py --per-game 100000 --device cuda` (`runtime/armynet/bar_defence.sh`), on the 15 held-out
rules games of the contact bar. Each side's view: an enemy defence counts only if that side's memory holds it, and
only if it has a ground weapon; its range is the weapon's. **Reader: memory fix on** (`BARAI_ABSENT=1`).
No games, so there is no loss-turn table.

## Results

The building metric covers attacks on a building with 2+ buildings in reach and at least one defence known. Rules
attacks: 470. A model is counted on the attacks where it also sends an attack on a building.

| | attacked building outside every known defence | of attacks | in-contact order places outside every known defence |
|---|---|---|---|
| rules army (the label) | **.262** | 470 | **.780** |
| contact3m (pointer) | .172 | 303 | .767 |
| contact4m (pointer) | .215 | 340 | .764 |
| C (no pointer) | .242 | 95 | .747 |
| base rate: candidates in reach outside | .454 | 470 | |

Same states for every row:
- attacks where at least one candidate in reach was outside: .561;
- in-contact rules units standing outside every known defence: .792, over 61,462 orders.

## Read

1. **The rules army does not pick the uncovered building.** It attacks one outside every known defence .262 of the
   time. Half the candidates in reach (.454) are outside, so it picks covered buildings more often than a blind pick
   would. That fits a fight logic that clears the defence first.
2. **Its units do stand outside:** .79 of in-contact units, and .78 of its order places. Fable's read holds on this
   first cut: the difference is where the army stands, not which building it picks.
3. **The models place their units almost as the rules army does, offline:**
   - contact3m .767, contact4m .764, C .747, against .780.
   - The one clear gap is the pointer's pick: contact3m picks an uncovered building .172 against .262. The two are
     not paired; the rough standard error is ~.03, so the gap is about 3 standard errors, and the games cluster.
4. **In games the model stands under defences far more:**
   - U1 spends .93 of its cluster time inside a defence's range (G2 .93, G1 .47, U1 page, fix on).
   - Offline, the model's places from the rules army's own states nearly match the rules army's.
   - The in-game gap therefore comes from states the rules army never reaches: which cluster the force layer sends
     the army to, and walking in. Per-order placement does not explain it.
   - G1's release (the AI's own fight logic at the cluster) halves that time, which points the same way.
5. **What this means for item (2), contact5m:**
   - A defence-coverage plane plus a per-candidate pointer feature would address the pick gap (.17 vs .26).
   - The pick gap is not where the losses come from. The in-game under-defence time is set by where the force heads
     send clusters.
   - contact3m's recipe freezes the trunk and the force heads, so a new input plane would reach only the unit heads
     and the pointer.
   - contact5m should let the first layer (for the new plane) and the force heads learn. Its bar should add the
     share of force targets inside known defence range, beside the pointer share.

## The three-way split (rerun 11-28 after his game, same games, fix on)

Each attacked building falls into one of three kinds:
- the defence itself (an armed building);
- a building inside a known defence's range;
- uncovered.

| | the defence itself | covered by a known defence | uncovered | attacks |
|---|---|---|---|---|
| all candidates in reach (blind) | .261 | .386 | .353 | 8,125 |
| **rules army** | **.357** | .381 | .262 | 470 |
| contact3m (pointer) | **.482** | .353 | .165 | 303 |
| contact4m (pointer) | .394 | .391 | .215 | 340 |
| C (no pointer) | .168 | **.600** | .232 | 95 |

- **Read 1 holds.** The rules army's covered picks lean to the defences themselves: .357 against a blind .261.
  It clears the guns. It goes after the economy they cover no more often than chance.
- **contact3m does this more than the rules army** (.48). Its lower uncovered share (.17) is the other side of that,
  not a fault.
- **C is the one that picks badly:** .60 of its attacks go to buildings under a gun while the gun stands.
- So the pointer already learned "kill the defence first". What remains is where the force stands and how it arrives
  (see the [force-target bar](2026-11-28-force-target-defence-bar.md) and the
  [stays page](2026-11-28-stays-in-defence-range.md)).

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "Outside the enemy's defence range: which building, and where the units stand (offline)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No games. The rules army's attacked building is outside every known defence .262 (candidates .454): it does not pick the uncovered building. Its in-contact units stand outside .79 (order places .78), and the models' places are close offline (contact3m .767, contact4m .764, C .747). contact3m's pointer picks uncovered .172. In games U1 stands under defences .93 of cluster time (G1 .47), so the gap is in which cluster the force layer sends the army to, not per-order placement. contact5m should let the force heads see the coverage plane. Three-way split (11-28): the rules army takes the defence itself .357 (blind .261), contact3m .482, C hits covered economy .60. Reader: memory fix on."} -->
