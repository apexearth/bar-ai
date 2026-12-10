<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Same-seed repeats after the resync to test-32189: the untouched v0.5.25 against BARb hard, seeds 1 and 2", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.84, "verdict": "No break from the build. Seed 1 came out far worse (our army at 42 min 22,180 vs 72,620, BARb income 903 vs 538, two seats overrun), seed 2 better (our army 90,695 vs 43,955, buildings killed 31,346 vs 30,888): one each way, which is the game's own spread. Checked for silent breaks: nothing of ours keys units by def id or names a removed unit; the helper reads def names and stats live and maps names through def_kinds.json; BARb's config changes are sea-only; the zone layer orders the same (orders per group-minute 3.19 vs 3.32 in the first 15 min, idle 24% both). v0.5.24 not run: its condition was seed 2 also far down."} -->
# Same-seed repeats after the resync to test-32189: the untouched v0.5.25 against BARb hard, seeds 1 and 2

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** The game build changed under the AI (test-32018 to test-32189: 95 units with stat changes, 24 removed ha* plants and constructors, BARb's sea config renames). Before reading anything new on 32189, repeat two known games exactly: Apexbase (v0.5.25 untouched) vs BARb hard, Supreme Isthmus 4v4, 45 min, air on the model; the 32018 originals are matches/fx-base-s1 and fx-base-s2.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.84 ours/theirs
- **Verdict:** No break from the build. Seed 1 came out far worse (our army at 42 min 22,180 vs 72,620, BARb income 903 vs 538, two seats overrun), seed 2 better (our army 90,695 vs 43,955, buildings killed 31,346 vs 30,888): one each way, which is the game's own spread. Checked for silent breaks: nothing of ours keys units by def id or names a removed unit; the helper reads def names and stats live and maps names through def_kinds.json; BARb's config changes are sea-only; the zone layer orders the same (orders per group-minute 3.19 vs 3.32 in the first 15 min, idle 24% both). v0.5.24 not run: its condition was seed 2 also far down.
- **Game build tested:** test-32189-2da8472 (2 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexbase-lane-base
- **Opponents:** BARb-stable-hard
- **Code:** Apexbase-lane-base = `ea68e61340+a478b89fdd21` (2 games); BARb-stable-hard = `?` (2 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexbase:lane-base --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --minutes 45 --speed 20 --seed 1 --replay --ai-option armynet_air_rules=0 --out matches/fx-base-s1-g32189`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | 1 | 0 | l | 45.0 | x0.58 | ?, ea68e61340+a478b89fdd21 | `matches/fx-base-s1-g32189` |
| 1 | Supreme Isthmus v2.1 | Armada/Cortex | 2 | 0 | l | 45.0 | x1.23 | ?, ea68e61340+a478b89fdd21 | `matches/fx-base-s2-g32189` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.53 | 29.54 | - | ok |
| t2->4th moho (min) | 10.80 | 29.54 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.49 | - | 0.00 | n/a |
| adv plant frame x | 1.21 | - | 1.50 | n/a |
| near-done /10k built | 0.24 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 1.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.75 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| lone t2 con minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 112.08 | - | 0.00 | n/a |
| oldest plant order min | 4.74 | - | - | n/a |
| no t2 by minute 20 | 0.25 | 0.12 | - | worse, within noise (75% of resamples) |
| frozen minutes | 1.75 | 0.25 | 0.00 | worse, within noise (76% of resamples) |
| com minutes on their half | 0.69 | 0.00 | - | worse, within noise (73% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (75% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.12 | 0.00 | ok |
| raider repeat kills /10min | 5.20 | 0.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.19 | -3.61 | - | ok |
| their army / ours, 8-12 min | 0.74 | - | - | n/a |
| lost per killed | 5.12 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.08 | 0.00 | ok, short of aim |
| army lost outgunned | 0.73 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.30 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| adv air plant wanted, unbuilt min | 10.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.85 | - | - | n/a |
| buildings killed unanswered | 0.27 | 0.35 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.22 | 0.35 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.13 | - | ok |
| minutes without a land lab | 0.09 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1247.50 | -2770.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.81 | -12.59 | - | ok |
| own extractors reclaimed | 3.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.08 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 3.08 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 4.38 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.43 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.45 | -1.95 | - | worse, within noise (75% of resamples) |
| army share (neg) | 0.46 | 0.51 | - | worse, within noise (78% of resamples) |
| share of the game stalled on energy | 0.55 | 0.52 | - | ok |
| share of the game stalled on metal | 0.50 | 0.42 | - | worse, within noise (78% of resamples) |
| -log income at 20 | -4.00 | -3.96 | - | ok |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 26.67 | 29.00 | - | ok |
| heaviest units standing idle, longest min | 0.56 | 0.23 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 3.50 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | -0.33 | 0.00 | - | ok |
| large sites open, seconds of income | 69.41 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 1.90 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.47 | - | ok |
| their basic towers killed /10min (neg) | -0.54 | -3.35 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3021.59 | 694.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (12)** over 2 games (8 of our seats, 8 release seats); 14 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
