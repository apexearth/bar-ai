<!-- meta {"date": "2026-12-09", "topic": "github-issues", "title": "Issue #8: Legion 2v2, v0.5.26 candidate vs v0.5.23, Comet Catcher", "games": 1, "W": 1, "L": 0, "w": 0, "l": 0, "inc20": 1.6, "verdict": "Loaded clean (no script or config errors). The candidate wiped v0.5.23 out. Its T3s fought: in v0.5.23's leak lines, buildings killed by legeheatraymech 82, legeshotgunmech 16, legehovertank 7. A heat-ray mech fighting in the enemy base fits a mobile super being sent to attack; no log line states a unit's role, so the role census is shown indirectly only. One game."} -->
# Issue #8: Legion 2v2, v0.5.26 candidate vs v0.5.23, Comet Catcher

- **Date:** 2026-12-09
- **Topic:** github-issues
- **Purpose:** Issue #8 (Legion T3 behaviour entries, 4417cebe): does the Legion config load clean, and do the T3s field and fight. Legion both sides, 2v2, 50 min, speed 4, armynet=barb both, build 32189.
- **Result:** 1 games: won 1, lost 0, timeouts ahead 0, behind 0; income at 20 min x1.60 ours/theirs
- **Verdict:** Loaded clean (no script or config errors). The candidate wiped v0.5.23 out. Its T3s fought: in v0.5.23's leak lines, buildings killed by legeheatraymech 82, legeshotgunmech 16, legehovertank 7. A heat-ray mech fighting in the enemy base fits a mobile super being sent to attack; no log line states a unit's role, so the role census is shown indirectly only. One game.
- **Game build tested:** test-32189-2da8472 (1 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (1 games); Apexhist-lane-hist = `0dd69b613e+4fb099b8b834` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Legion; **bonus:** 0; **time cap:** 50 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --per-side 2 --minutes 50 --speed 4 --seed 81 --sides Legion,Legion --ai-option armynet=barb --ai-option-b armynet=barb --out matches/leg526-s81`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Legion | 81 | 0 | W | 43.95 | x1.60 | 0dd69b613e+4fb099b8b834, d3bfae73d3+48ed861f3b3c | `matches/leg526-s81` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.07 | 3.71 | - | ok |
| t2->4th moho (min) | 9.84 | 8.84 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.56 | 0.67 | 0.00 | ok, short of aim |
| adv plant frame x | 1.36 | 1.90 | 1.50 | ok |
| near-done /10k built | 0.49 | 0.53 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.50 | 0.00 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.00 | 1.00 | 0.00 | ok, short of aim |
| base lost /covered min | 169.17 | 263.33 | 0.00 | ok, short of aim |
| oldest plant order min | 5.05 | 5.84 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 3.93 | 11.79 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -12.50 | -10.60 | - | ok |
| their army / ours, 8-12 min | 0.49 | 0.54 | - | ok |
| lost per killed | 1.08 | 2.17 | - | ok |
| reclaimed / killed (neg) | -0.20 | -0.16 | - | ok |
| bare-hands minutes | 0.00 | 1.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.08 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.32 | 0.36 | - | ok |
| army joins fights late | 0.30 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 17.14 | 30.00 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.00 | 3.80 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.05 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.50 | 1.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.95 | 0.86 | - | ok |
| buildings killed unanswered | 0.16 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 1.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1480.00 | -1200.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.63 | -7.84 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.03 | 0.34 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.25 | 0.79 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.50 | 0.00 | ok |
| army stuck /10min/1k army | 1.56 | 2.77 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 1.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.50 | 0.00 | ok |
| nuke volleys that killed nothing | 0.67 | 0.67 | - | ok |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.24 | 0.41 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.97 | -1.60 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.49 | 0.45 | - | ok |
| share of the game stalled on energy | 0.43 | 0.55 | - | ok |
| share of the game stalled on metal | 0.25 | 0.43 | - | ok |
| -log income at 20 | -4.60 | -4.11 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.50 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.50 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.50 | 3.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | 0.00 | - | - | n/a |
| large sites open, seconds of income | 79.35 | 69.97 | - | ok |
| same costly building started again unpaid /10min | 1.43 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -13.93 | -4.52 | - | ok |
| largest unit type, share of army metal | 0.19 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (4)** over 1 games (2 of our seats, 2 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
