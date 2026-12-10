# The advanced air plant is wanted for most of a game and never built

**Since:** 2026-12-07 (his hosted v0.5.24 game, 00:3x). The fix is Fable's (lane price); this page holds the reads.

## What is wrong

Seats that fly air keep striking with T1 bombers well past minute 25; T2 bombers would survive enemy AA far better.
The air layer asks for the advanced air plant and the plant market proposes it, but the ground-first gate drops it
before it is priced whenever our army is short of its fill or home is in danger (diag games 3 and 4 below). The
"outpriced" reading in the next section was wrong: the v 0.3 runner-up values were other plants.

## His game (v0.5.24 as hosted), seat t13, Armada, minutes 7-29

`apex-t13.log` in the v0.5.24 write folder.

- Air heartbeat: `plants=1,0 cons=1 want=armaap` from 7.1 min to 23.2; `cons=0 want=-` from 25.7. 35/49 bombers at 29.
  Strikes at 18.8 and 20.9 priced the wing at a loss (`nnair legacy:wing at its worth net=-4050`, `-4800`).
- Air constructors: 42 different armca ids made elections between minutes 4.4 and 25.5 (306 decide lines), so the
  heartbeat's `cons=` is not the seat's air-constructor count.
- **Proposed**: `plantdup armaap kin=0 handKin=1..3 unlocks=1 lineNeed=14..266 dupGain=26..55` at 6.0, 7.1, 7.6, 8.7,
  11.4, 12.5, 14.9, 16.6, 17.1, 21.1 min. The plant route builds the want with a positive gain.
- **Outpriced**: the plant category reached the runner-up slot twice in 306 elections, at v=0.31 and v=0.32
  (`... -> metal/mex:armmex v=4.17 ... over produce/plant v=0.31`; `... -> buildpower/nano:armnanotc v=28.99 ...
  over produce/plant v=0.32`). It never won, and no `produce/tech:...aap` appears. Winners by count: 101 mex,
  58 nano, 40 reclaim, 38 assist, 32 advanced solar, 16 assist on a fusion, 12 radar.
- How the elections went: 183 draw, 82 field, 15 nanofloor, the rest role-led (buildpower, metal, reclaim, sense).
- **Metal was overflowing**: bank 7,945/8,025 at 17 min, 8,778/9,000 at 21, 10,395/10,500 at 29 (income 295-504,
  pull 228-511). The plant stayed at v~0.3 through all of it.
- No `plant-skip` lines: the skip notes for the advanced air plant were not in the hosted build.

So in the hosted release it is **proposed and outpriced**, by more than ten times, while metal spilled.

A second obstacle (Fable's read of the same log): plant starts are serialised. `plant-skip - why=inflight` runs almost
unbroken from 12.9 to 32 min: one plant of any tier was in flight and the wealth waiver did not lift it. Most of those
lines read `over=0` while the bank sat at 8-10k, so the overflow reading the waiver uses was zero with the bank full.
In that window the seat ordered a copy of the advanced bot lab or advanced vehicle plant about 25 times (from armck and
armcv, v 14-128) and never the advanced air plant. The air plant therefore faces its own low price from an air
constructor (~0.3) and a single start slot held by copies of other plants.

The row printed on `adv-plant defer ... plant-any` is stale (it names a missile tower, a nano, a Bertha):
`AnyPlantInFlight` did not set `gAdvInFlightRow`. A log bug, fixed in the working tree 12-07 (not yet run).

The hosted log cannot show why the price is 0.3: a gain of 26-55 over the plant's cost should come out near 20. For the
diag game Fable extended the `advcopy` line to print for any advanced air plant, copy or not: v, gain, m, t, by, copy,
mob, lat, pull, alg (the ours/theirs ground army multiplier), breach, site.

## Diag game 1: did not reach the case

`matches/airdiag-comet4-s1` (2026-12-07), from `runtime/armynet/arms/air_diag.sh`. It ran the working tree as it stood,
including Fable's uncommitted market work that he did not host, on lane hist with the working-tree C++ build. Settings:
25-minute 4v4 Comet, +50 both sides, rules army both sides, the skip notes and `apex_techcand_diag` on.

- Gate 1 passed: the script compiled, with no exceptions, script errors or crashes, so the `advcopy` extension compiles.
- The advanced air plant was never a candidate. No `advcopy` line names it (the 20 there are the advanced bot lab and
  vehicle plant), no `plant-skip` line names it, and `adv_air_plant_wanted_unbuilt` is 0 on all eight seats.
- Why: the air lead on each team (the only seat that prints the air heartbeat) never had an air constructor. Its
  heartbeat read `want=armap` (basic plant) from 9 to 15 min and `plants=1,0 cons=0 want=-` once the basic plant stood
  at ~18 min. Only two armca were made in the whole game (t4 and t5; three elections, all extractors), against 42 in his
  game. Bombers came to t1 by sharing (28 at 20 min).
- The economy was far smaller: income 35-170 at 20 min against his 295-504. t1 banked 6,671/7,600, so overflow alone
  does not bring the case; air constructors and a reason to want T2 air do.

An AI-only 4v4 at +50 does not reach his game's state in 25 minutes.

## Diag game 2: won before the case

`matches/airdiag2-comet2-s1`: same tree, ours at +100 against BARb hard at +0, 2v2 Comet. We won by gameover at 15.7 min.
The air lead's heartbeat read `want=armap`, then `plants=1,0 cons=0 want=-`, with no air constructor. Wanted-unbuilt
was 0.

The one test game that reached the case, `onsmoke-comet4-s1` (v0.5.24 with the army model, against v0.5.23 with the
rules army, 4v4 +50, 27.75 min), had only 5 of 37 heartbeats at `plants=1,0 cons=1 want=armaap`. In AI-only games the
air lead seldom gets an air constructor at all. His game had dozens, so the price question needs a game at his scale.

## Where the air constructors come from (12-07, Fable L20)

- The air plant's own ranking prices an air constructor far below its fighters and bombers, in his game and in the
  test games alike (his t13 at 3.0 min: 369 against 154,694 for a fighter).
- His t13's 44 air constructors all came from the constructor floor, which orders constructors ahead of that ranking.
- The floor yields to the army when our army is short of the enemy's and we out-earn them. In his game the humans
  out-earned our seats, so the floor never yielded and kept ordering air constructors.
- Against a bonused opponent our seats out-earn it while it outguns them, so the floor yields every time. That is why
  `airrepro-hh-s1` (BARb hard at +80) built no air constructor and never reached the case.

## Check

`tools/contract.py` `adv_air_plant_wanted_unbuilt`: the longest run, in minutes, of the air heartbeat wanting the
advanced air plant with none standing. On earlier test games: 5.5 min (onsmoke-comet4-s1 t1), 2.2 and 1.0
(nrwatch-gh-omega2-s1).

## Diag game 3 (12-07, Fable L19): v0.5.24 as shipped, the case reached

The slot `Apexl19:lane-l19` is his installed v0.5.24 folder with one log line added (`advcopy`, at the valuation in
`ProposePlant`). Heartbreak Hill with his lobby's modoptions, 5 v 5, seats armynet=barb with a:3/a:4 served, BARb hard
+80, 30 min. `matches/airrepro-hh-v0524`, gate 1 clean, won at 27.9 min.

- Air plants on every seat (first t0 at 3.3 min). Air constructors: t0 18 (15 from the constructor floor), t3 8, t4 1.
  Here the floor rarely yielded (outEarn=0 on every seat).
- t0's air constructors did 54 reclaims, 40 advanced solars, 28 extractors and 27 nanos.
- The advanced air plant was never ordered on any seat, and `advcopy` printed 0 lines in 28 minutes on 5 seats.
- The advanced air plant reached `plantdup`: on t0, dupGain 16.1 and then 1.9 with con 52.9 / 71.0. It never reached the
  valuation. The only exits between the two are `ecoquiet` (ground plants only) and the ground-first gate
  (`EvOpeningCaution() < 1`, `air/every.as`: our army over the rest of its fill, or home's share of the danger). So the
  ground-first gate dropped it every time.
- Its skip note logs only for commander askers, so for air constructors it is silent.

## Diag game 4 (12-07, Fable L22): v0.5.24 against a weaker opponent builds it

The same slot and lobby as game 3, BARb hard at +0 against our +80: `matches/airrepro-hh-v0524-b0`, gate 1 clean, won at
17.8 min.

- The minute-6 check passed on t0: an air plant by 3.5 min, the constructor floor firing at it, and air constructors
  standing. The floor yielded to the foe only 0-4 times on any seat.
- The advanced air plant was ordered on t0 at 8.7 min (v=11.0 over a nano at 4.0) and on t3 at 11.5 min (v=8.7).
  `advcopy` printed 5 lines (gain 66-247, con 25-79, dup 43-164).
- So when our army holds its fill and home is safe, the ground-first gate opens and the plant wins its draw.

## Diag game 5 (12-07, Fable L28): working tree with the gate opened for the upgrade

`matches/airrepro-hh-wt-l28`, game 3's setup on the working tree, where a seat that owns an air plant kept the
advanced one as a candidate whatever the gate read. Gate 1 clean, time limit at 30 min with no winner (game 3 won at
27.9). Readout: `runtime/armynet/arms/air_l28.out`.

- t0 ordered the advanced air plant at 6.5 min (v 2.47, gate reading 0.30), placed at 10.3. t3 priced it four times at
  6.3-9.1 min (v 2.0-5.2, gate 0.34-0.50) and had one in flight by 11.5; no decide line names it, so what ordered it
  is not known. The engine's metal excess read 0 at every one of those lines.
- Army value at 10 / 20 min against game 3: t0 5,385 / 10,701 against 9,102 / 14,896; all five seats at 20 min 69.4k
  against 81.4k. One game, and the trees differ in more than this gate, but the seat that took the plant earliest
  lost the most army.
- So opening the gate outright buys the plant at minute 6 out of the army. Narrowed 12-07 (working tree, not run):
  the upgrade stays a candidate only once the metal on hand pays for the plant, which is his game's case and not this
  one's. His ruling of 12-07: upgrade the air line eventually, not early; when the army is near its target and things
  look safe, or when the seat is wealthy enough that the plant is a small cost. The gate's army term already opens at
  half the target (own over the rest of the fill reaches 1 there), so the danger term is what holds it shut in a hard
  game; the banked-metal clause is the wealthy case.
- Not reproduced in any test game: a seat with air constructors, an army short of its fill and a full bank.

His t13, the ground-first gate's army term (own army over the rest of its fill, from the prodrank lines' target and
army; a proxy, since the gate reads `ArmyTargetFull`): 0.05 at 1.9 min, 0.14 at 5.0, 0.62 at 8.1, 1 from 10.2 to 15.5,
0.56-0.65 at 16.7-17.8, then 0.9-1. The gate's other term, home's share of the danger (`1 / DangerRatio`), is not logged
in v0.5.24. With 13 players attacking, it is the likely closer after minute 10. Logging both terms, and the skip for
every asker rather than the commander only, would settle it.
