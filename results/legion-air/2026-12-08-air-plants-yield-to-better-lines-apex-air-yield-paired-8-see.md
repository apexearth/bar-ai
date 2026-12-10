<!-- meta {"date": "2026-12-08", "topic": "legion-air", "title": "Air plants yield to better lines (apex_air_yield), paired 8 seeds", "games": 16, "W": 14, "L": 1, "w": 1, "l": 0, "inc20": 6.38, "verdict": "arm 1 8-0, arm 0 6-1 plus a time-limit game we led; air share of army metal 0.09 -> 0.04; one batch, not a measure of strength"} -->
# Air plants yield to better lines (apex_air_yield), paired 8 seeds

- **Date:** 2026-12-08
- **Topic:** legion-air
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** L46-L48: with apex_air_yield=1 an air plant goes through the better-lines-spend-first cut like a lab, every plant compared on FacBestPPC over units that hit the ground; arm 0 is the old rule. Comet Catcher 1v1, Legion vs BARb Legion, +80 v +80, 25 min, seeds 1-8 per arm, hist DLL
- **Result:** 16 games: won 14, lost 1, timeouts ahead 1, behind 0; income at 20 min x6.38 ours/theirs
- **Verdict:** arm 1 8-0, arm 0 6-1 plus a time-limit game we led; air share of army metal 0.09 -> 0.04; one batch, not a measure of strength
- **Ours:** Apexhist-lane-hist-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexhist-lane-hist-standard = `ea68e61340+3db9abe68ed1` (16 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Legion; **bonus:** [80, 80]; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --seed 1 --sides Legion,Legion --handicap 80,80 --modoption apex_air_yield=0 --out C:\Users\apexe\WebstormProjects\bar-ai\matches\l48-yield0-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 19.78 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s1` |
| 1 | Comet Catcher Remake 1.8 | Legion | 2 | 0 | w | 25.0 | x1.79 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s2` |
| 2 | Comet Catcher Remake 1.8 | Legion | 3 | 0 | L | 17.93 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s3` |
| 3 | Comet Catcher Remake 1.8 | Legion | 4 | 0 | W | 19.71 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s4` |
| 4 | Comet Catcher Remake 1.8 | Legion | 5 | 0 | W | 16.85 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s5` |
| 5 | Comet Catcher Remake 1.8 | Legion | 6 | 0 | W | 21.44 | x12.10 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s6` |
| 6 | Comet Catcher Remake 1.8 | Legion | 7 | 0 | W | 16.85 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s7` |
| 7 | Comet Catcher Remake 1.8 | Legion | 8 | 0 | W | 22.82 | x14.96 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield0-s8` |
| 8 | Comet Catcher Remake 1.8 | Legion | 1 | 0 | W | 23.32 | x22.46 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s1` |
| 9 | Comet Catcher Remake 1.8 | Legion | 2 | 0 | W | 17.3 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s2` |
| 10 | Comet Catcher Remake 1.8 | Legion | 3 | 0 | W | 21.65 | x4.02 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s3` |
| 11 | Comet Catcher Remake 1.8 | Legion | 4 | 0 | W | 19.34 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s4` |
| 12 | Comet Catcher Remake 1.8 | Legion | 5 | 0 | W | 18.73 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s5` |
| 13 | Comet Catcher Remake 1.8 | Legion | 6 | 0 | W | 23.08 | x4.03 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s6` |
| 14 | Comet Catcher Remake 1.8 | Legion | 7 | 0 | W | 23.89 | x3.65 | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s7` |
| 15 | Comet Catcher Remake 1.8 | Legion | 8 | 0 | W | 19.54 | - | ?, ea68e61340+3db9abe68ed1 | `matches/l48-yield1-s8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.52 | 5.73 | - | ok |
| t2->4th moho (min) | 4.18 | 5.73 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.42 | - | 0.00 | n/a |
| adv plant frame x | 2.21 | - | 1.50 | n/a |
| near-done /10k built | 0.53 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.60 | 0.00 | 0.00 | worse, within noise (59% of resamples) |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 33.67 | - | 0.00 | n/a |
| oldest plant order min | 1.98 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.29 | - | ok |
| frozen minutes | 0.00 | 0.38 | 0.00 | ok |
| com minutes on their half | 0.59 | 0.00 | - | worse, within noise (62% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 0.25 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 2.34 | 3.08 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -4.96 | -6.85 | - | ok |
| their army / ours, 8-12 min | 0.09 | - | - | n/a |
| lost per killed | 1.04 | 1.72 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.12 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.17 | 0.54 | - | ok |
| army joins fights late | 0.35 | 0.26 | - | worse, within noise (85% of resamples) |
| adv air plant wanted, unbuilt min | 1.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.02 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.88 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.07 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.28 | 0.03 | 0.00 | FAIL (worse than release, 98% of resamples) |
| army off the line | 0.01 | 0.01 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -3190.00 | -1860.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.58 | -13.53 | - | FAIL (worse than release, 90% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.09 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.75 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.34 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.58 | -1.42 | - | ok |
| army share (neg) | 0.47 | 0.59 | - | FAIL (worse than release, 95% of resamples) |
| share of the game stalled on energy | 0.15 | 0.06 | - | FAIL (worse than release, 91% of resamples) |
| share of the game stalled on metal | 0.12 | 0.04 | - | worse, within noise (84% of resamples) |
| -log income at 20 | -5.64 | -3.80 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 22.13 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.61 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.11 | -0.65 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.42 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.94 | 0.50 | - | ok |

Contract: **FAIL (7)** over 16 games (16 of our seats, 16 release seats); 11 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## By arm (team 0 = our seat; arm 0 = old rule, arm 1 = apex_air_yield=1)

The contract table above pools both arms against BARb's seats; it does not compare the arms. The tunable reached the
games: `kind=air` yield readings appear in 6 of 8 arm-1 games and cannot be reached with the tunable off.

| | arm 0 | arm 1 |
|---|---|---|
| results by seat | 6 W, 1 L (seed 3), 1 time limit leading (seed 2) | 8 W |
| air share of army metal built, whole game (mean of games) | 0.092 | 0.041 |
| same, by minute 20 | 0.061 | 0.027 |
| standing air share at minute 10 / 20 | 0.00 / 0.09 (3 games reach 20) | 0.00 / 0.01 (4 games reach 20) |
| ground army standing at minute 10 | 2,578 | 2,619 |
| ground army standing at minute 20 (games still running) | 20,453 (3) | 23,138 (4) |
| air standing at minute 20 (same games) | 2,075 | 321 |
| games that built aircraft; first aircraft minute (mean) | 5 of 8; 16.3 | 7 of 8; 18.0 |
| built: legfig / legkam / legmos | 140 / 127 / 186 | 95 / 98 / 34 |
| sea share | 0 (no water on Comet Catcher) | 0 |
| contract: one-way aircraft share | 0.02 (BARb 0.00, worse within noise) | 0.01 (ok, short of aim) |
| contract: armed units priced with no power | 0.12 | 0.00 |

Paired by seed, whole-game air share fell in 5 seeds (by 0.01-0.14) and rose by 0.02 in the 3 where arm 0 built no
aircraft at all. First aircraft where both arms flew: s1 15.5 -> 20.5, s2 17.8 -> 14.6, s4 15.3 -> 15.2,
s6 15.8 -> 16.3. Most games end before minute 20 (wins at 16.9-23.9 min), so the minute-20 rows are over 3 and 4
games.

Loss turn (`tools/armynet/loss_turn.py`): the one loss, arm 0 seed 3, never fell behind for good on standing army,
income or buildings killed: the commander was killed at 17.7 min by a `legkark` while we were ahead (army 8,400 vs
5,990, income 100 vs 48 at minute 16). Every other game: no measure behind for good, except buildings killed in two
wins (arm 1 s5 from minute 6, arm 0 s7 from minute 14).

`apex: fac-ppc` (best unit and its value / best ground-hitting unit and its value), first reading per plant:
- legap: legfig 0.04-0.12 / legmos 0.005-0.04.
- leglab: legkark 0.64-0.96 (both). legvp: legrail 0.62-0.92 / leghelios or legamphtank 0.60-0.86.
- legalab: legadvaabot (an AA bot) 2.2-3.8 / leginc 1.8-3.2. Under the old rule the AA bot already sets the T2 bot
  lab's value.
- legaap (one game, arm 0 seed 6): legphoenix 8.69 on both. On the ground ruler the T2 air plant reads above every
  ground lab, so under arm 1 ground labs would leave it their gap where one stands. No arm-1 game built one.

Reviewer notes on the arm: under it a T3 ground gantry also cuts an air plant (`gantryOver`, one rule for all
plants); `betterCap` still counts a better plant's capacity at its best unit overall (`FacMetalRate`), fighters
included.

**Not repeated (L49):** the rerun on the final arm, same seeds
(`2026-12-08-air-plants-yield-to-better-lines-apex-air-yield-l49-rerun-on.md`), had air share 0.095 -> 0.123.
