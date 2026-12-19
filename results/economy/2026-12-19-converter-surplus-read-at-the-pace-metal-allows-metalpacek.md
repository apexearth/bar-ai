<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Converter surplus read at the pace metal allows (MetalPaceK)", "games": 8, "W": 0, "L": 0, "w": 1, "l": 7, "inc20": 0.54, "verdict": "Rejected, reverted (baseline over 16 games: 6 ahead / 10 behind, income at 10 min 32 vs 42): 1 ahead / 7 behind, x0.54; income at 10 min 26 vs 45. Converters started by minute 6 fell 24 -> 6 over 8 games (0-2 a game)."} -->
# Converter surplus read at the pace metal allows (MetalPaceK)

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** Converters were started during the opening energy stall: their surplus test scaled the pull by the energy pace, so generators under way read as surplus. Now the pull a converter must leave is scaled by the metal pace alone. vs v0.5.28, four maps, +0, 20 min.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 1, behind 7; income at 20 min x0.54 ours/theirs
- **Verdict:** Rejected, reverted (baseline over 16 games: 6 ahead / 10 behind, income at 10 min 32 vs 42): 1 ahead / 7 behind, x0.54; income at 10 min 26 vs 45. Converters started by minute 6 fell 24 -> 6 over 8 games (0-2 a game).
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexperf-lane-perf-standard = `7bf49adf6d+97a7996238cd` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.25 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-203502-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.67 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-203633-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x1.54 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-203803-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.73 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-203933-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.14 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-204103-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.78 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-204234-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.65 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-204404-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.55 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-204534-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.45 | 3.21 | - | ok |
| t2->4th moho (min) | 5.35 | 5.35 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -35.85 | -30.03 | - | ok |
| adv plant frame x | - | 1.91 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.29 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.86 | 0.25 | 0.00 | ok, short of aim |
| base lost /covered min | 30.00 | 25.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.53 | 3.01 | - | ok |
| no t2 by minute 20 | 0.12 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 2.62 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.50 | 3.75 | - | worse, within noise (78% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.41 | 0.28 | - | worse, within noise (84% of resamples) |
| outlying extractors with no turret | 0.59 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 222.47 | 577.02 | - | ok |
| second advanced plant framed before the first stood | 0.25 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.25 | 0.00 | ok |
| ground guns at home by minute 5 | 1.62 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 159.38 | 238.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 0.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -519.38 | -288.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.50 | 3.25 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 28.75 | 185.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.88 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 16.25 | 65.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 0.88 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.96 | 3.14 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -0.67 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -0.67 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.38 | 5.38 | - | ok |
| nano turrets started beside two open nano frames | 0.25 | 4.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.01 | 4.37 | - | worse, within noise (66% of resamples) |
| basic plants framed by minute 6 | 1.25 | 1.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.43 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.12 | 0.25 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 56.88 | 144.38 | - | ok |
| constructors owed an escort that hold one (neg) | -0.46 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.25 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 17.50 | 179.00 | - | ok |
| economy metal with no gun reaching it | 0.33 | 0.15 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.54 | 0.63 | - | ok |
| raider repeat kills /10min | 7.25 | 8.89 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -10.94 | -8.82 | - | ok |
| their army / ours, 8-12 min | 0.58 | 0.59 | - | ok |
| lost per killed | 1.47 | 1.59 | - | ok |
| reclaimed / killed (neg) | -0.29 | -0.24 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.50 | - | ok |
| army joins fights late | 0.28 | 0.18 | - | worse, within noise (83% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 127.75 | 14.79 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.49 | 5.33 | 0.00 | worse, within noise (60% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.84 | - | ok |
| building metal killed beside an idle escort | 0.29 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.31 | 0.49 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.56 | 1.46 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.71 | 0.00 | worse, within noise (66% of resamples) |
| tower frames started and never finished | 0.16 | 0.18 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.08 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.20 | 2.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.88 | 0.25 | 0.00 | worse, within noise (58% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.30 | - | FAIL (worse than release, 93% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.44 | 2.83 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.01 | - | n/a |
| buildings killed unanswered | 0.07 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.29 | 0.40 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.17 | - | worse, within noise (82% of resamples) |
| -scouts and radar planes built /10min | -5.19 | -9.93 | - | worse, within noise (90% of resamples) |
| -army share in attack groups, min 10-20 | 0.12 | 0.15 | - | ok |
| -fighters guarding per bomber sortie | -0.23 | -0.86 | - | worse, within noise (86% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.75 | 7.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.38 | 126.36 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.38 | -8.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1402.50 | -1540.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.72 | -9.22 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.50 | 5.88 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.05 | 0.06 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.50 | 1.38 | - | ok |
| defence under half its target while buildings die | 0.28 | 0.22 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.03 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 15.86 | 13.00 | 0.00 | worse, within noise (70% of resamples) |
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
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | 0.57 | - | worse, within noise (73% of resamples) |
| air kills worth less than the plane | 0.71 | 0.57 | - | worse, within noise (69% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.36 | 0.03 | 0.00 | FAIL (worse than release, 92% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.12 | 0.00 | ok, short of aim |
| ground given up share | 0.20 | 0.19 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.63 | -1.00 | - | FAIL (worse than release, 93% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.70 | - | ok |
| army share (neg) | 0.41 | 0.32 | - | ok |
| share of the game stalled on energy | 0.60 | 0.51 | - | worse, within noise (72% of resamples) |
| share of the first 4 minutes stalled on energy | 0.35 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.56 | 0.41 | - | FAIL (worse than release, 92% of resamples) |
| -log income at 20 | -4.00 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.02 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.15 | 41.07 | - | ok |
| same costly building started again unpaid /10min | 0.25 | 0.56 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.36 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.96 | 0.38 | 0.00 | worse, within noise (70% of resamples) |
| their basic towers killed /10min (neg) | -2.56 | -2.64 | - | ok |
| largest unit type, share of army metal | 0.34 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 315.75 | 400.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
