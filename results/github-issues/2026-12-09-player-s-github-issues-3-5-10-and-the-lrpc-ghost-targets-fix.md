<!-- meta {"date": "2026-12-09", "topic": "github-issues", "title": "Player's GitHub issues #3, #5, #10 and the LRPC ghost targets: fixed scripts against the release, two seeds", "games": 2, "W": 0, "L": 0, "w": 1, "l": 1, "inc20": 1.43, "verdict": "LRPC minutes on a target losing nothing: 0.11 vs 9.18 (s1), 2.08 vs 3.00 (s2); metal our LRPCs killed: 22,758 vs 7,070 (s1), 1,820 vs 220 (s2). Nukes: s1 fix 3 volleys, all killed something (8,008 metal), release none; s2 fix none, release 2 volleys, one killed nothing. Commander far-withdrawals and heavy-bomber zeroings did not occur on either side; those two fixes are unmeasured here. Aircraft handed to a ground attack: 0 with the fix."} -->
# Player's GitHub issues #3, #5, #10 and the LRPC ghost targets: fixed scripts against the release, two seeds

- **Date:** 2026-12-09
- **Topic:** github-issues
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** The installed v0.5.25 with five changed script files (LRPC battery stops on targets it has hit enough without seeing them die; nuke value counts only mobile units currently seen; commander withdrawal uses the group's mobile reach; heavy bomber priced on what it adds to the wing) and the DLL that returns aircraft past the cap to the air layer, against the same release untouched (Apexbase:lane-base), same map and seed, air on the model. Control figures are in the verdict.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 1, behind 1; income at 20 min x1.43 ours/theirs
- **Verdict:** LRPC minutes on a target losing nothing: 0.11 vs 9.18 (s1), 2.08 vs 3.00 (s2); metal our LRPCs killed: 22,758 vs 7,070 (s1), 1,820 vs 220 (s2). Nukes: s1 fix 3 volleys, all killed something (8,008 metal), release none; s2 fix none, release 2 volleys, one killed nothing. Commander far-withdrawals and heavy-bomber zeroings did not occur on either side; those two fixes are unmeasured here. Aircraft handed to a ground attack: 0 with the fix.
- **Ours:** Apexfix-lane-fix
- **Opponents:** BARb-stable-hard
- **Code:** Apexfix-lane-fix = `ea68e61340+a478b89fdd21` (2 games); BARb-stable-hard = `?` (2 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexfix:lane-fix --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --minutes 45 --speed 20 --seed 1 --replay --ai-option armynet_air_rules=0 --out matches/fx-fix-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | 1 | 0 | w | 45.0 | x1.58 | ?, ea68e61340+a478b89fdd21 | `matches/fx-fix-s1` |
| 1 | Supreme Isthmus v2.1 | Armada/Cortex | 2 | 0 | l | 45.0 | x1.30 | ?, ea68e61340+a478b89fdd21 | `matches/fx-fix-s2` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.05 | 24.66 | - | ok |
| t2->4th moho (min) | 25.16 | 24.66 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.34 | - | 0.00 | n/a |
| adv plant frame x | 1.59 | - | 1.50 | n/a |
| near-done /10k built | 0.15 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| t2 cons given early | 1.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 2.86 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 0.86 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 36.92 | - | 0.00 | n/a |
| oldest plant order min | 4.04 | - | - | n/a |
| no t2 by minute 20 | 0.12 | 0.38 | - | ok |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.12 | 0.00 | ok |
| raider repeat kills /10min | 1.96 | 0.51 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -1.08 | -2.73 | - | ok |
| their army / ours, 8-12 min | 1.15 | - | - | n/a |
| lost per killed | 3.26 | 0.72 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.04 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.07 | 0.05 | 0.00 | worse, within noise (80% of resamples) |
| army lost outgunned | 0.80 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.30 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| adv air plant wanted, unbuilt min | 13.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.96 | - | - | n/a |
| buildings killed unanswered | 0.28 | 0.30 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.26 | 0.30 | 0.00 | ok, short of aim |
| army off the line | 0.01 | 0.09 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1147.50 | -3610.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.50 | -17.69 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.07 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.50 | 0.00 | ok |
| minutes without a converter | 0.74 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 2.56 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.90 | - | 0.00 | n/a |
| aircraft handed to a ground attack | 0.00 | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.00 | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.28 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.57 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.52 | 0.56 | - | worse, within noise (73% of resamples) |
| share of the game stalled on energy | 0.60 | 0.62 | - | ok |
| share of the game stalled on metal | 0.56 | 0.53 | - | ok |
| -log income at 20 | -3.99 | -3.68 | - | ok |
| water-only weapons share against a fleet (neg) | 0.01 | 0.02 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 26.14 | 29.00 | - | ok |
| heaviest units standing idle, longest min | 0.50 | 0.14 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.12 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | -0.33 | 0.00 | - | ok |
| large sites open, seconds of income | 69.46 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 2.02 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.53 | 0.46 | - | ok |
| their basic towers killed /10min (neg) | -0.45 | -1.93 | - | worse, within noise (78% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1664.20 | 847.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (11)** over 2 games (8 of our seats, 8 release seats); 12 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
