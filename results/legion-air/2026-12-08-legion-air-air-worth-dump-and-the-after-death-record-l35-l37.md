<!-- meta {"date": "2026-12-08", "topic": "legion-air", "title": "Legion air: air-worth dump and the after-death record (L35-L37)", "games": 3, "W": 2, "L": 0, "w": 1, "l": 0, "inc20": 4.04, "verdict": "Gate 1 clean x3. legmos core 0: CircuitDef reads stockpile time in frames as seconds (dps 0.8 not ~24). After-death credit works: 4 of 16 Martyr deaths now carry 469-1239 late damage; 10 self-detonations still 0 (miss, or the hit unseen: open)"} -->
# Legion air: air-worth dump and the after-death record (L35-L37)

- **Date:** 2026-12-08
- **Topic:** legion-air
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** Gate 1 on the working tree with Fable's air-worth dump (old DLL), then the after-death record credit (attacker id, 120 frames, late=) on Legion 1v1 Comet Catcher vs BARb; Martyr deaths per type
- **Result:** 3 games: won 2, lost 0, timeouts ahead 1, behind 0; income at 20 min x4.04 ours/theirs
- **Verdict:** Gate 1 clean x3. legmos core 0: CircuitDef reads stockpile time in frames as seconds (dps 0.8 not ~24). After-death credit works: 4 of 16 Martyr deaths now carry 469-1239 late damage; 10 self-detonations still 0 (miss, or the hit unseen: open)
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexhist-lane-hist-standard = `ea68e61340+b213ca408ce5` (2 games); Apexhist-lane-hist-standard = `ea68e61340+f061cbafd319` (1 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Legion; **bonus:** [80, 0], [80, 80]; **time cap:** 12, 20, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 12 --seed 1 --sides Legion,Legion --handicap 80,0 --out matches/l35-legion-air-b`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | w | 12.0 | x4.10 | ?, ea68e61340+b213ca408ce5 | `matches/l35-legion-air-b` |
| 1 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 17.83 | - | ?, ea68e61340+b213ca408ce5 | `matches/l36-legion-late` |
| 2 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 21.88 | x3.98 | ?, ea68e61340+f061cbafd319 | `matches/l36-legion-late2` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.18 | 3.10 | - | ok |
| t2->4th moho (min) | 1.11 | 3.10 | 3.00 | ok |
| lab-job leaves/job | 0.23 | - | 0.00 | n/a |
| adv plant frame x | 4.54 | - | 1.50 | n/a |
| near-done /10k built | 0.39 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.49 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 1.33 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 3.92 | 1.08 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -4.62 | -5.04 | - | ok |
| their army / ours, 8-12 min | 0.13 | - | - | n/a |
| lost per killed | 3.35 | 0.76 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.59 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.18 | 0.75 | - | ok |
| army joins fights late | 0.39 | 0.26 | - | worse, within noise (75% of resamples) |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.33 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.84 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.02 | 0.00 | worse, within noise (62% of resamples) |
| costly building metal lost with the army away | 0.18 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.00 | 0.01 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -3190.00 | -1820.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.11 | -15.73 | - | worse, within noise (66% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.13 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 2.67 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 14.31 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.11 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.14 | -1.54 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.51 | 0.66 | - | worse, within noise (75% of resamples) |
| share of the game stalled on energy | 0.08 | 0.10 | - | ok |
| share of the game stalled on metal | 0.08 | 0.09 | - | ok |
| -log income at 20 | -5.43 | -4.05 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 15.58 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.62 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.67 | -1.04 | - | ok |
| largest unit type, share of army metal | 0.36 | 0.59 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (6)** over 3 games (3 of our seats, 3 release seats); 7 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Added: L38 game, stockpile time in seconds and legmos's power mod removed

`matches/l38-legion-stock`: hist DLL with the stockpile fix (`CircuitDef.cpp` divides stockpile time by
FRAMES_PER_SEC; reviewer: no correctness bug) and the after-death record, `behaviour_leg.json` without legmos's
`"power": 0.1`. Comet Catcher 1v1, Legion vs BARb Legion, +80 v +80, 25 min: time limit, gate 1 clean.

- Air-worth: legmos core 0.0000 -> 0.0479 (dps 0.8 -> 24.4, pmod 0.010 -> 1.000); legfig 0.0775, legkam 0.0467,
  legcib 0.0000 (a Juno mine-clearer, 1 damage per 10 s: correct, not a fault).
- Prodrank on the air plant (first and last): legmos p0.463 and p0.505 (was p0.000); legfig p1.755; legcib p0.001;
  legkam priced by the wing (57,437 then 19,840).
- Built: legfig 42, legmos 33, legkam 31, legcib 1 (was 0 legmos in his hosted games).
- Deaths / mean dealt / mean late: legkam 22 / 310 / 310 (10 with damage, 12 at 0); legfig 22 / 15.5 / 0;
  legmos 4 / 60.8 / 0.
- Contract: one-way aircraft share of army metal 0.03 (BARb 0.00); armed units priced with no power 0.
- Every def whose dps moved is logged once at init (`apex: stockpile-dps`): nukes armsilo 3.5 -> 104, corsilo and
  legsilo 2.8 -> 83; cortron 1.8 -> 53, legperdition 1.0 -> 30; armmercury and corscreamer air 1.8 -> 54;
  armseadragon 3.0 -> 89, cordesolator 2.4 -> 71 (surface); legrampart and leganavyantinukecarrier 0.6 -> 17;
  legmineb 0.02 -> 0.6 (now counts as an attacker); Evocom levels gain 50-430 on 111k (D-gun); jammers/junos ~0.
  No line for the antinukes (canattack=false, no dps computed) or the Pawn launcher (unchanged).

## Added: L39 game, the fix narrowed to weapons that fire on their own, legmos's threat mod removed

`matches/l39-legion-narrow`: as l38, with command-fire stockpiles kept on the old number and `behaviour_leg.json`
without legmos's `threat`. +80 v +80, 25 min: time limit, gate 1 clean.

- `apex: stockpile-dps` no longer lists the silos, cortron, legperdition, armseadragon, cordesolator, armthor or the
  junos. Still moved: legmos, armmercury, corscreamer, legrampart, leganavyantinukecarrier, legmineb, and the Evocom
  levels (their stockpile missile fires on its own; the D-gun is not stockpiled).
- legmos air-worth core 0.0479, surfT 2.03 (was 0.41 under the mod); prodrank p1.450 first, p0.586 last.
- Built: legmos 113, legfig 101, legkam 83, legcib 0.
- Deaths / mean dealt / mean late: legmos 85 / 179.6 / 14.4 (22 at 0); legkam 63 / 89.1 / 89.1 (52 at 0);
  legfig 82 / 4.1 / 0.1 (78 at 0).
- Contract: one-way aircraft share 0.06 (BARb 0.00, FAIL against it); armed units priced with no power 0.
- legmineb: built by neither side in any of the five games.

## Added: L43 game, one-way aircraft priced on metal destroyed per plane lost

`matches/l43-legion-oneway`: as l39 (same hist DLL, same seed and setup) with the one-way pricing in `air/state.as`
and `air/nnair.as` (`OneWayBlend`: the yield record per plane lost against the model's prior, the prior's weight
latched off after one planned wing; reviewed twice, the second read clean). +80 v +80, 25 min: time limit, gate 1
clean; BARb ahead on metal and kills at the cutoff.

- Our seat fell behind before any aircraft existed: income at minute 4 was 8 against l39's 20, at minute 16 47
  against 172. The pricing changed can act only once a Martyr has died (minute 18.7 here), so the gap is run-to-run
  difference, and whole-game numbers below do not compare with l39 as an effect of the change.
- One-way lines (`apex: air one-way`), minute 19.3 to 24.7: legkam dead 7 -> 9, yield per plane 39.9 -> 58.8 ->
  45.7 metal against a cost of 65, w=1.00 from the first line (plan 6-10), gain = the yield. Run-cell figure 0.0.
- `legkam:wing=` on the air plant: 15,480 at 18.3 min, then `wing0(worth)` on every line from 19.3 to the end.
  All 9 Martyrs were built at 18.3-19.8 min; none after.
- Built / dead / damage dealt (hp, dead + alive) per metal: legmos 37 / 5 / 1.21; legkam 9 / 9 / 4.08 (6 with
  damage, 1,708 of 2,386 late); legfig 20 / 10 / 0.01; legca 28 (constructors); legcib 3.
- Air share of army metal: whole game 0.19, by minute 20 0.11 (l39: 0.24 and 0.15). Ground army standing at minute
  20: 7,513 (l39 16,325).
- Two `air run scored def=legkam` lines: sent 7, 101 per bomber; sent 2, 98.
- Contract: one-way aircraft share of army metal 0.03 (BARb 0.00, FAIL against it); armed units priced with no
  power 0.
