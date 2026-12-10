<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Zone-model air on cm5 (live2, link .5): two seats' air on the zone model, two on the rules, Isthmus seed 3", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 1.22, "verdict": "Runs clean on every seat: comove links found in every decision, no model errors. The model's air seats killed 10,815 enemy metal with aircraft (stage 1 on 192: 3,491) for about the same bombers lost (24,750 vs 24,000). Rules seat t2 again did most of the air killing (34,078). One game."} -->
# Zone-model air on cm5 (live2, link .5): two seats' air on the zone model, two on the rules, Isthmus seed 3

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** Fable M36: the trial model cm5 after parity passed (inputs exact; max logit diff .015/.051 on f32 inputs, 2e-5 rounded to f16). Repeat of stage 1 (same map, seed, seat split: t0 and t1 air on the zone model by chat command, t2 and t3 on the rules) with cm5 decoded by comove links at .5. Not on the f16-rounded helper (built after this game started). Game build 32189, stage 1 was 32018, so the seed is not a strict repeat.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x1.22 ours/theirs
- **Verdict:** Runs clean on every seat: comove links found in every decision, no model errors. The model's air seats killed 10,815 enemy metal with aircraft (stage 1 on 192: 3,491) for about the same bombers lost (24,750 vs 24,000). Rules seat t2 again did most of the air killing (34,078). One game.
- **Game build tested:** test-32189-2da8472 (1 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexzair-lane-zair
- **Opponents:** BARb-stable-hard
- **Code:** Apexzair-lane-zair = `ea68e61340+a478b89fdd21` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexzair:lane-zair --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --minutes 45 --speed 20 --seed 3 --replay --out matches/zcm5-s3`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | 3 | 0 | w | 45.0 | x1.22 | ?, ea68e61340+a478b89fdd21 | `matches/zcm5-s3` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.05 | 27.81 | - | ok |
| t2->4th moho (min) | 11.54 | 27.81 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.35 | - | 0.00 | n/a |
| adv plant frame x | 1.14 | - | 1.50 | n/a |
| near-done /10k built | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 1.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 7.73 | - | 0.00 | n/a |
| oldest plant order min | 6.14 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.50 | 0.00 | ok |
| com minutes on their half | 3.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 1.65 | 1.25 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -2.27 | -2.95 | - | ok |
| their army / ours, 8-12 min | 0.50 | - | - | n/a |
| lost per killed | 1.89 | 1.34 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.04 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.89 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.27 | 0.28 | - | ok |
| adv air plant wanted, unbuilt min | 1.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.92 | - | - | n/a |
| buildings killed unanswered | 0.19 | 0.33 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.25 | 0.36 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1345.00 | -4485.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.67 | -13.99 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.03 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.50 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.46 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 3.18 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 1.22 | - | 0.00 | n/a |
| aircraft handed to a ground attack | 0.00 | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| nuke volleys that killed nothing | 1.00 | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.19 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.40 | -1.54 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.48 | 0.51 | - | ok |
| share of the game stalled on energy | 0.46 | 0.60 | - | ok |
| share of the game stalled on metal | 0.40 | 0.50 | - | ok |
| -log income at 20 | -3.93 | -3.65 | - | ok |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 15.20 | 29.00 | - | ok |
| heaviest units standing idle, longest min | 1.06 | 0.17 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | 0.00 | 0.00 | - | ok |
| large sites open, seconds of income | 63.46 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 1.02 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.53 | 0.45 | - | ok |
| their basic towers killed /10min (neg) | -1.08 | -1.42 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2075.00 | 1055.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (15)** over 1 games (4 of our seats, 4 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Air by seat, against stage 1 (192)

Aircraft metal lost by class (B bomber, G gunship, F fighter) and enemy metal killed by our aircraft, from the infolog's
death lines (`scratchpad air_by_seat.py`). t0 and t1 fly air on the zone model, t2 and t3 on the rules.

| seat | air on | game | lost B | lost G | lost F | killed by B | by G | by F | of it eco | army |
|---|---|---|---|---|---|---|---|---|---|---|
| t0 | model | 192 | 10,500 | 135 | 876 | 1,746 | 0 | 0 | 180 | 1,566 |
| t0 | model | cm5 | 15,900 | 0 | 876 | 3,995 | 0 | 0 | 265 | 3,730 |
| t1 | model | 192 | 13,500 | 1,620 | 2,190 | 1,035 | 710 | 0 | 395 | 1,350 |
| t1 | model | cm5 | 8,850 | 1,215 | 2,628 | 5,560 | 1,260 | 0 | 3,440 | 3,380 |
| t2 | rules | 192 | 30,300 | 1,890 | 2,920 | 23,218 | 730 | 58 | 15,983 | 8,023 |
| t2 | rules | cm5 | 32,100 | 1,080 | 5,840 | 32,063 | 2,015 | 0 | 28,935 | 5,143 |
| t3 | rules | 192 | 8,400 | 3,375 | 4,380 | 2,848 | 3,106 | 348 | 5,273 | 1,029 |
| t3 | rules | cm5 | 13,800 | 1,890 | 4,234 | 5,797 | 1,818 | 290 | 5,865 | 2,040 |

The model's air seats still trade worse than rules seat t2: t0 lost 15,900 of bombers for 3,995 killed.
