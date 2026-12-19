# Slow opening: AA and radar before the third mex

Reported 11-25: the opening is slow. AA and radar go up before the third mex, the lab comes first, and the
extractors a short walk away are not taken at once. His lobby has assist drones (3, flying) and the
commander build turret on (`assistdronesenabled`, `assistdronescount=3`, `commanderbuildersenabled`), so build power is
high and the 1,000 starting energy is gone in seconds. Our test games use neither option.

## Two v0.5.21 games of his, 20 seats (scratchpad opening.py over the apex-t*.log files)
- Mex orders by 3 min: 2-9, median 6.
- AA ordered at 47 s - 2 min in 17 of 20 seats, every one by the AA panic, on "seen 1 metal of enemy air". That
  is the enemy's assist drones: 1 metal each, unarmed. The panic fires on any seen air > 0.
- Radar ordered at 55 s - 2 min in 19 of 20 seats, by the plain draw.
- The stall hoist ran 4-14 times in the first 3 min per seat, mostly over a mex worth 10-50x more.
- Energy is the opening's limit: a mex costs 500 E, a radar 630, an AA tower 900, the lab 950. One radar and one AA
  tower cost the energy of three mexes.

## Done
- MEASURED, kept (results/opening/2026-11-25-aa-armed-only-drone-lobby.md: no panic, first AA 9-11 min instead of 1-2, income level): `Military::UpdateAirThreat` counts armed enemy aircraft only (flyer, mobile, not a builder, power > 1), read per
  unit from the enemy registry. It replaces the role subtraction (builders+scouts at 10%, capped), which also
  took their ground builders off the air count. SOFT_AIR_WEIGHT/SOFT_AIR_CAP deleted.
- Contract checks: "mex done by 3 min (neg)" and "AA panics on unarmed air".

## Next
- Test at his lobby settings (drones + build turret, Red Comet 1v1, +50): mexes by 3 min, first AA, income at 5/8/10,
  per side, before/after.
- Then the radar's energy price in the opening: does the draw charge 630 E at what energy is worth while it is the
  limit? The earlier "early radar hurts" tests had no drones, so drones do not explain them; the same energy cost could.

## The first 3 min, step by step (Mac, 8 drone-lobby games, the same in all 8)
1. The recorded opening order puts the lab first (over a mex at v=80); a drone takes mex 1 at 5 s.
2. The lab and mex 1 empty the 1,000 start bank by 20 s; energy stalls from 20 s to 60 s (90 s once).
3. The stall hoist then sends the commander to 3-4 solars between 12 s and 48 s, each over a mex valued 5-20x more
   (e.g. a solar at v=36 over a mex at v=470); the drones add 1-2 more. 43 such picks in 8 games.
4. Mex 2 is ordered at 21-27 s but, built in the stall, finishes at 54-121 s (96-121 s in 6 of 8).
5. The stall answer overshoots: the bank sits full and capped from about 75 s to 140 s in 7 of 8.
6. In that window the commander builds radar (70-93 s in 6 of 8). Radar's energy is not the problem (the bank stayed
   full); its time is: the commander's own first mex order comes at 99-168 s.
7. From about 105 s the cover-push hoist puts light towers over mexes (one at v=13 over a mex at v=1504).
Mex 3 finished at 64-148 s. The radar hypothesis is out; the three forced picks (opening order, stall hoist, cover
push) are what cost the extractors. Next: a test with each switched off by itself (henry-outbox/open-arm-*.patch),
drone and normal lobbies; each rule came from an earlier ruling of his, so the numbers go to him before any change.

## Measured 11-25
- Each forced pick off alone: results/opening/2026-11-25-opening-forced-picks-off.md.
- The opening counts the hands the lobby sends (lobby drones + build turret, re-decided if more arrive): KEPT,
  results/opening/2026-11-25-opening-counts-lobby-hands.md. Drone lobby income at 12: 73 -> 111, lab at 47 s; normal
  lobby unchanged.
- 8-seed confirmation: income at 12 in the drone lobby 67 -> 137, no losses. The stall hoist stays (off: no more income, worse trade). Open: the cover push.

## Measured 12-18 (planner opening, c367a495, vs BARb hard and v0.5.28 at +50)
- Comet Catcher: 0 of 6 ahead at minute 20 against v0.5.28's 6 of 6. At minutes 1-2 the metal bank sat near 1,000
  while energy was 20-50 of 1,100; extractor frames stalled and the commander left them for solars.
- Cause found: the ETA walk read the energy bank as bank/lookahead beside every step, never drawn down, so three
  extractors and a lab each drew the same bank. The walk now carries the bank and spends it once (probe page
  2026-12-18 opening-probe). First generator moved 1.6 -> 0.3-0.5 min in two of three Comet games; Full Metal Plate
  unchanged.
- Full Metal Plate vs v0.5.28: 0 of 8; income at 10 30-100 against 160-570. Energy is not the limit at 1.5 there
  (bank full); the lab came at 1.7 after a tower and four extractors (v0.5.28: at once), the line made army at 2.5
  and 3.1 (army short 1.0 at zero army), the first constructor walked to a tower in the middle (x 9,464 from x 600),
  and constructors guarded the lab credited with spilled metal nobody had the energy to spend (guard now charged).
- The lab's plant-halves gain swings 2.0 -> 9.5 -> 2.2 over minutes 0-0.8 (its production half 1.6 / 6.9 / 0.65);
  when the first lab starts depends on which reading the commander meets.
- The minute-0.1 tower: the planner hands out before its first round has priced any economy row (open mex=0,
  etaMin unset), so the tower is the only priced option; dropped at 0.3, costs ~10 s.

## Measured 12-18, later (Full Metal Plate vs v0.5.28, 5-minute games)
- Fixed: field extractors cancelled by the DLL's converter energy test (4957f006); the stay-or-leave test charged a
  frame for its own bank (174ddd3d): Armada and Legion labs now at 0.36-0.37 min, v0.5.28's at 0.34.
- Cortex still leaves the lab for a wind on worth: staying 13 s against leaving 172 s, the lab's worth 0.39 against
  the wind's 0.69 (the plan reads the lab as delaying the economy target, 525 s against 205).
- Minute 5: metal ~32 vs ~44, energy 160-265 vs 270-500. Same units made (10 constructors to 11, similar army) but half
  the buildings (18 for 1,526 metal against 37 for 3,166 in one game): ten constructors were handed about ten jobs in
  five minutes. Three of them were on the middle tower line by minute 3 (one walked 5,000 elmos to it; two stood by
  far towers), two built converters on short energy, one an advanced lab at 3.3 min, while 30-45 extractor
  projects stood open.
- Later the same day: the early advanced lab is mostly gone (5 of 6 games -> 2 of 6, both near minute 4.5). Generator
  batches raised minute-5 energy from 58% to 70% of v0.5.28. What still trails is constructors: v0.5.28's FIRST lab
  makes 10-13 by minute 5 because its commander assists it (798 metal into units by minute 5; ours 59; 29% of its
  constructors' build came from the commander). The planner has no assist-a-lab job, and the old election's lab
  escort (decide.as `comescort`) no longer runs since the planner hands out the commander's work.

## 12-19: Full Metal Plate at 10 and 20 minutes (c9b4f809)

- **Cortex makes no lab in about half its games** (gc-2 gh-2 gk-2 gl-2 gm-2 sa-2 sb-2 ia-2; built in gi-2 gj-2 gn-2
  go-2 gp-2 ib-2). Every time: the commander starts the lab first (0.1 min, sv 0.14 because the lab's constructor
  half reads 0 before the plan lists any work), leaves it at 18% for a wind (`pn-leave stay=0.47 alt=0.66`), the
  frame decays in 30 s (`pn-end left`), and the re-offered lab's hand score for him falls (0.68 -> 0.29 over minutes
  1.2-2.3) while each field extractor holds ~0.77. In the games that recover he restarts it by 1.2-1.5 min. Tried:
  pricing the open hands' idle seconds as plan seconds instead of at the start's own delay slope (ia/ib) -- the
  decisive comparison did not move, reverted. Not yet known which term sinks the lab after minute 1.2.
- **The commander walls himself in** with flush field extractors (`pen-shut lanes=16 shut=16`, sb-2 at 4.3 min,
  gh-2 at 4.7): he then stands still; in sb-2 for the last 15 minutes with the bank full.
- **Scaling, Armada and Legion, 20 min** (sa/sb): even to minute 8, then v0.5.28 pulls ahead on builders -- minute
  20 constructors 55-185 vs 90-194, nanos 19-48 vs 23-101, metal 424-681 vs 534-876 (one Armada game ours). We spend
  well under income late (Armada sb-1 at 20 min: 148 of 424 m/s). Ten-minute games (ia/ib): constructors 14-69 vs
  60-104, extractors 51-61 vs 90-104, about equal army. The constructor count is sized on the work the plan lists
  (PnConsNeed); unspent income is not in it.

## Measured 12-19 (a1af374a vs v0.5.28, four maps, +0, 8 games: results/standing 12-19 regression check)
- Behind in every game by minute 6: extractors 9-11 vs 11-32 (median 20); energy at 2 min 49-97 vs 105-156 e/s;
  metal at 10 min 34 vs 42 (6 of 8 behind). Constructor counts equal (5-8 vs 5-11 ordered by minute 6).
- The commander starts the plant before any generator (v0.5.28: two solars first); `lineE=92` on 41 income at
  1.0 min, the bank empty by 1.5, builds in minutes 2-4 run 3-5x their planned time.
- Crediting generators with the unstarted plant's score (PnFeedDeps): REJECTED, results/economy 12-19. Energy at
  2 min rose to 70-117 but metal at 10 fell (31 vs 47) and extractors at 6 did not rise; x0.36 at 20 min.
- Where builder time goes, minutes 1.5-6 (8 games): 100 extractor jobs started, 45 dropped on the way (mean 1,927
  from the hand, 654 s held), 55 finished (median 1,292 away, 63 s held each for a 6 s build). Drops are the C++
  evade (`why=envelope`, 31) and script removals (23); hands are not idle and not dying. Our builders start 2-8
  extractors in that window against v0.5.28's 9-16 extractor elections; the rest go to winds, solars, converters
  and towers. Next: why the planner's extractor rows lose to those at minutes 2-5 (read the pn-eco-trace ladder
  for a hand choosing a wind over an open spot 1,300 away).
- Claim rungs charged the walk per claim per hand (walk x k / wide, was walk / workers): REJECTED, results/economy
  12-19, x0.52, metal at 10 min 27 vs 42. Dearer claims on the whole ladder pushed the plan away from extractors.
  Both price fixes moved the opening and lost; the gap may be in how hands are matched to spots (one election per
  con to the nearest open spot in v0.5.28 against the planner's batch assignment), not in a single price.
