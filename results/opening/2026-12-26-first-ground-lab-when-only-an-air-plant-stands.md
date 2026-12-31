<!-- meta {"date": "2026-12-26", "topic": "opening", "title": "First ground lab when only an air plant stands", "games": 13, "W": 0, "L": 0, "w": 9, "l": 4, "inc20": 1.25, "verdict": "Ground lab ordered in 7 of 7 games (2.9-9.8 min) against 0 of 6 by minute 10 before; not stronger by minute 18; af4 games ran before the double-lab fix"} -->
# First ground lab when only an air plant stands

- **Date:** 2026-12-26
- **Topic:** opening
- **Purpose:** Price the first ground lab at the army it makes and what that army protects; opening ground labs held back, an air plant given at 1:30
- **Result:** 13 games: won 0, lost 0, timeouts ahead 9, behind 4; income at 20 min x1.25 ours/theirs
- **Verdict:** Ground lab ordered in 7 of 7 games (2.9-9.8 min) against 0 of 6 by minute 10 before; not stronger by minute 18; af4 games ran before the double-lab fix
- **Game build tested:** test-32305-b6ea122 (13 games) | **his lobby's build:** test-32368-452d1d6
- **Ours:** Apexglab-lane-glab-standard, Apexpr18-lane-pr18-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexglab-lane-glab-standard = `c1a94d9d95+4602e8b7800e` (3 games); Apexglab-lane-glab-standard = `c1a94d9d95+b946d77a84c7` (4 games); Apexpr18-lane-pr18-standard = `c1a94d9d95` (6 games); BARb-stable-hard = `?` (13 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 10, 18 min
- **Runs:** matches/af4-base-1/out, matches/af4-base-2/out, matches/af4-base-3/out, matches/af4-base-4/out, matches/af4-fix-1/out, matches/af4-fix-2/out, matches/af4-fix-3/out, matches/af4-fix-4/out, matches/af5-base-3/out, matches/af5-base-4/out, matches/af5-fix-1/out, matches/af5-fix-2/out, matches/af5-fix-4/out
- **Command (first game):** `run_match.py --a Apexpr18:lane-pr18:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 10 --speed 20 --seed 40 --sides Armada,Cortex --out C:\Users\apexe\WebstormProjects\bar-ai-groundlab\matches\af4-base-1\out --write-dir C:\Users\apexe\WebstormProjects\bar-ai-groundlab\matches\af4-base-1\wd --timeout 1500 --ai-option apex_first_lab=3 --modoption debugcommands=2100:cheat|2700:give 1 armap 0 @1500,100,5421|2760:cheat`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada/Cortex | 40 | 0 | w | 10.0 | x1.53 | ?, c1a94d9d95 | `matches/af4-base-1/out` |
| 1 | Comet Catcher Remake 1.8 | Armada/Cortex | 41 | 0 | w | 10.0 | x1.13 | ?, c1a94d9d95 | `matches/af4-base-2/out` |
| 2 | Comet Catcher Remake 1.8 | Armada/Cortex | 42 | 0 | w | 10.0 | x1.37 | ?, c1a94d9d95 | `matches/af4-base-3/out` |
| 3 | Comet Catcher Remake 1.8 | Armada/Cortex | 43 | 0 | w | 10.0 | x1.01 | ?, c1a94d9d95 | `matches/af4-base-4/out` |
| 4 | Comet Catcher Remake 1.8 | Armada/Cortex | 40 | 0 | w | 10.0 | x1.25 | ?, c1a94d9d95+b946d77a84c7 | `matches/af4-fix-1/out` |
| 5 | Comet Catcher Remake 1.8 | Armada/Cortex | 41 | 0 | l | 10.0 | x0.50 | ?, c1a94d9d95+b946d77a84c7 | `matches/af4-fix-2/out` |
| 6 | Comet Catcher Remake 1.8 | Armada/Cortex | 42 | 0 | l | 10.0 | x0.63 | ?, c1a94d9d95+b946d77a84c7 | `matches/af4-fix-3/out` |
| 7 | Comet Catcher Remake 1.8 | Armada/Cortex | 43 | 0 | w | 10.0 | x2.30 | ?, c1a94d9d95+b946d77a84c7 | `matches/af4-fix-4/out` |
| 8 | Comet Catcher Remake 1.8 | Armada/Cortex | 42 | 0 | w | 18.0 | x4.65 | ?, c1a94d9d95 | `matches/af5-base-3/out` |
| 9 | Comet Catcher Remake 1.8 | Armada/Cortex | 43 | 0 | l | 18.0 | x0.68 | ?, c1a94d9d95 | `matches/af5-base-4/out` |
| 10 | Comet Catcher Remake 1.8 | Armada/Cortex | 40 | 0 | w | 18.0 | x1.91 | ?, c1a94d9d95+4602e8b7800e | `matches/af5-fix-1/out` |
| 11 | Comet Catcher Remake 1.8 | Armada/Cortex | 41 | 0 | w | 18.0 | x2.55 | ?, c1a94d9d95+4602e8b7800e | `matches/af5-fix-2/out` |
| 12 | Comet Catcher Remake 1.8 | Armada/Cortex | 43 | 0 | l | 18.0 | x0.55 | ?, c1a94d9d95+4602e8b7800e | `matches/af5-fix-4/out` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 0.93 | 4.23 | - | ok |
| t2->4th moho (min) | 0.93 | 4.23 | 3.00 | ok |
| lab-job leaves/job | 0.20 | - | 0.00 | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.69 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 50.00 | - | 0.00 | n/a |
| oldest plant order min | 1.25 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.08 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 6.47 | 1.68 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.36 | -13.41 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 5.92 | - | - | n/a |
| lost per killed | 2.42 | 1.22 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.04 | -0.11 | - | FAIL (worse than release, 100% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.20 | 0.26 | - | ok |
| army joins fights late | 0.17 | 0.19 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.04 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.64 | - | - | n/a |
| buildings killed unanswered | 0.27 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| costly building metal lost with the army away | 0.36 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army off the line | 0.00 | 0.01 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -2512.50 | -1947.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -14.62 | -11.85 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.22 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.56 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 1.58 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.65 | - | - | n/a |
| air kills worth less than the plane | 0.90 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.02 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.21 | -1.20 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.90 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.48 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.28 | 0.54 | - | ok |
| share of the game stalled on metal | 0.23 | 0.48 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.58 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 16.53 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.32 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.84 | -4.09 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.36 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 1 games (13 of our seats, 13 release seats); 7 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
