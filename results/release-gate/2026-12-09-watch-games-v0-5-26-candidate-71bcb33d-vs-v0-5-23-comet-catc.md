<!-- meta {"date": "2026-12-09", "topic": "release-gate", "title": "Watch games: v0.5.26 candidate (71bcb33d) vs v0.5.23, Comet Catcher 1v1, Armada mirror, +50 both, 10x", "games": 2, "W": 1, "L": 1, "w": 0, "l": 0, "inc20": 0.97, "verdict": "1-1. Game 1 lost at 19.6 min: Pawns raided our constructors, solars and extractors at home from minute 4 (2.3k lost by minute 8), Thunders and kamikaze planes took 1.9k more at 8-12; we held 4-9 extractors against 26 and income 8 against 91 at minute 10. Missile towers ordered from minute 6; fighters wanted from minute 8 with no air plant. Game 2 won at about 30 min: even to minute 12, ahead on extractors from 14, army from 16, income from 24; its army wiped at 26-30."} -->
# Watch games: v0.5.26 candidate (71bcb33d) vs v0.5.23, Comet Catcher 1v1, Armada mirror, +50 both, 10x

- **Date:** 2026-12-09
- **Topic:** release-gate
- **Purpose:** His watch games of the final candidate (rules only, every issue fix plus the nuke and gift fixes) against v0.5.23.
- **Result:** 2 games: won 1, lost 1, timeouts ahead 0, behind 0; income at 20 min x0.97 ours/theirs
- **Verdict:** 1-1. Game 1 lost at 19.6 min: Pawns raided our constructors, solars and extractors at home from minute 4 (2.3k lost by minute 8), Thunders and kamikaze planes took 1.9k more at 8-12; we held 4-9 extractors against 26 and income 8 against 91 at minute 10. Missile towers ordered from minute 6; fighters wanted from minute 8 with no air plant. Game 2 won at about 30 min: even to minute 12, ahead on extractors from 14, army from 16, income from 24; its army wiped at 26-30.
- **Game build tested:** test-32189-2da8472 (2 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (2 games); Apexhist-lane-hist = `3d857a0a60+bf4b9db9efe6` (2 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 60 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --per-side 1 --minutes 60 --watch --speed 10 --handicap 50 --sides Armada,Armada --ai-option armynet=barb --ai-option apex_verbose=1 --ai-option-b armynet=barb --seed 526 --out matches/watch-526-vs-523`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 526 | 0 | L | 19.62 | - | 3d857a0a60+bf4b9db9efe6, d3bfae73d3+48ed861f3b3c | `matches/watch-526-vs-523` |
| 1 | Comet Catcher Remake 1.8 | Armada | 527 | 0 | W | 28.46 | x0.97 | 3d857a0a60+bf4b9db9efe6, d3bfae73d3+48ed861f3b3c | `matches/watch-526-vs-523-b` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.95 | 3.34 | - | ok |
| t2->4th moho (min) | 3.58 | 5.25 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.64 | 0.36 | 0.00 | worse, within noise (75% of resamples) |
| adv plant frame x | 2.38 | 2.38 | 1.50 | ok, short of aim |
| near-done /10k built | 0.73 | 1.31 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 2.00 | 1.50 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 376.67 | 12.50 | 0.00 | ok, short of aim |
| oldest plant order min | 1.34 | 1.71 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.75 | 0.25 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.00 | 1.50 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 12.24 | 12.52 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -11.79 | -14.98 | - | worse, within noise (72% of resamples) |
| their army / ours, 8-12 min | 0.49 | 0.43 | - | ok |
| lost per killed | 2.54 | 2.98 | - | ok |
| reclaimed / killed (neg) | -0.37 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -7.50 | -5.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.31 | - | worse, within noise (76% of resamples) |
| army joins fights late | 0.28 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 16.07 | 8.08 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 5.10 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.92 | - | ok |
| buildings killed unanswered | 0.06 | 0.29 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.01 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2297.50 | -950.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.52 | -6.21 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.46 | 0.30 | 0.00 | worse, within noise (76% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.22 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.67 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.72 | 5.96 | 0.00 | worse, within noise (75% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | 0.82 | - | ok |
| air kills worth less than the plane | 0.62 | 0.71 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.11 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.38 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.29 | 0.35 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.68 | -1.72 | - | ok |
| army share (neg) | 0.46 | 0.47 | - | ok |
| share of the game stalled on energy | 0.40 | 0.33 | - | worse, within noise (80% of resamples) |
| share of the game stalled on metal | 0.02 | 0.20 | - | ok |
| -log income at 20 | -5.41 | -5.44 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 5.09 | 2.49 | - | FAIL (worse than release, 100% of resamples) |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.50 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 2.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 25.84 | 29.34 | - | ok |
| same costly building started again unpaid /10min | 0.28 | 2.78 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -7.14 | -9.07 | - | worse, within noise (74% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1833.21 | 1890.60 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (4)** over 2 games (2 of our seats, 2 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
