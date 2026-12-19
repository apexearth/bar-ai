<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Diagnostic: commander never helps the plant (not for release)", "games": 8, "W": 0, "L": 1, "w": 2, "l": 5, "inc20": 0.57, "verdict": "Diagnostic, not kept: 2 ahead / 1 lost / 5 behind, x0.57; income at 10 min 26 vs 43. Freed from the plant the commander started 7-19 jobs in minutes 4-10 (was 1-7), but they were 22 reclaims, 20 extractors, 18 light towers, 14 converters and 7 solars against v0.5.28's 35 extractors and 28 solars. More commander work did not close the gap; what he is offered (converters and reclaim in an energy stall, few solars) is the next cause."} -->
# Diagnostic: commander never helps the plant (not for release)

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** Sizes what the commander's own expansion is worth: PnAssistLab returns nothing for him; everything else is today's code. vs v0.5.28, four maps, +0, 20 min.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 2, behind 5; income at 20 min x0.57 ours/theirs
- **Verdict:** Diagnostic, not kept: 2 ahead / 1 lost / 5 behind, x0.57; income at 10 min 26 vs 43. Freed from the plant the commander started 7-19 jobs in minutes 4-10 (was 1-7), but they were 22 reclaims, 20 extractors, 18 light towers, 14 converters and 7 solars against v0.5.28's 35 extractors and 28 solars. More commander work did not close the gap; what he is offered (converters and reclaim in an energy stall, few solars) is the next cause.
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 17.98 | - | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-204939-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.48 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205109-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.37 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205240-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.31 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205410-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.22 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205540-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.73 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205710-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.28 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205841-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.90 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-210011-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.07 | 2.25 | - | worse, within noise (86% of resamples) |
| t2->4th moho (min) | 5.41 | 4.18 | 3.00 | worse, within noise (51% of resamples) |
| lab-job leaves/job | - | 0.21 | 0.00 | n/a |
| -income at T2 start | -33.57 | -34.13 | - | ok |
| adv plant frame x | - | 1.81 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.07 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | 80.75 | 33.33 | 0.00 | ok, short of aim |
| oldest plant order min | 2.33 | 2.52 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.56 | 1.75 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander about-turns, minutes 0-10 | 5.38 | 3.75 | - | worse, within noise (80% of resamples) |
| mex lost to ticks by 10 min | 0.75 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| extractors with no turret reaching them | 0.46 | 0.31 | - | worse, within noise (80% of resamples) |
| outlying extractors with no turret | 0.63 | 0.37 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 232.74 | 506.60 | - | ok |
| second advanced plant framed before the first stood | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| no anti-air standing when enemy air came | 0.33 | 0.75 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.62 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 146.25 | 201.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.88 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -398.12 | -369.38 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.62 | 4.75 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 103.75 | 138.75 | - | ok |
| extractors short of the opponent at minute 5 | 5.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 21.25 | 53.38 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 0.62 | - | worse, within noise (47% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.86 | 2.11 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.25 | 7.50 | - | ok |
| nano turrets started beside two open nano frames | 0.88 | 3.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.31 | 2.80 | - | worse, within noise (90% of resamples) |
| basic plants framed by minute 6 | 1.38 | 1.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.36 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.50 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 203.12 | 392.50 | - | ok |
| constructors owed an escort that hold one (neg) | -0.37 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.43 | 0.14 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 143.50 | 132.06 | - | ok |
| economy metal with no gun reaching it | 0.27 | 0.17 | - | worse, within noise (45% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.65 | - | ok |
| raider repeat kills /10min | 9.44 | 8.29 | 0.00 | worse, within noise (72% of resamples) |
| their mex killed /10min (neg) | -10.16 | -11.96 | - | ok |
| their army / ours, 8-12 min | 0.52 | 0.82 | - | ok |
| lost per killed | 1.32 | 1.48 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.31 | - | worse, within noise (26% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | worse, within noise (90% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.66 | - | ok |
| army joins fights late | 0.24 | 0.19 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 129.39 | 15.69 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.76 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.73 | - | worse, within noise (77% of resamples) |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.33 | 0.56 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.75 | 0.83 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.70 | 0.00 | FAIL (worse than release, 94% of resamples) |
| tower frames started and never finished | 0.23 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.00 | 1.25 | 0.00 | ok |
| plant frames started within 90 s of another | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.22 | - | worse, within noise (61% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.48 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.53 | 2.23 | - | FAIL (worse than release, 97% of resamples) |
| advanced constructor elections to repair or reclaim | - | 0.21 | - | n/a |
| buildings killed unanswered | 0.10 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.33 | 0.38 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.20 | - | worse, within noise (87% of resamples) |
| -scouts and radar planes built /10min | -2.12 | -6.94 | - | worse, within noise (84% of resamples) |
| -army share in attack groups, min 10-20 | 0.11 | 0.18 | - | worse, within noise (79% of resamples) |
| -fighters guarding per bomber sortie | -0.38 | -0.25 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.12 | 7.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 103.11 | 112.18 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.88 | -10.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1315.00 | -1047.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.06 | -9.88 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.38 | 4.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.15 | 0.04 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.83 | 1.00 | - | worse, within noise (68% of resamples) |
| defence under half its target while buildings die | 0.38 | 0.30 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.30 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| wiped bomber runs | 0.11 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 14.23 | 9.50 | 0.00 | worse, within noise (74% of resamples) |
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
| air metal lost, share of air trade | 0.68 | 0.65 | - | ok |
| air kills worth less than the plane | 0.93 | 0.67 | - | worse, within noise (72% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | worse, within noise (80% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.49 | 0.25 | 0.00 | FAIL (worse than release, 91% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| ground given up share | 0.25 | 0.15 | 0.00 | worse, within noise (85% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.46 | -1.18 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.65 | 0.67 | - | ok |
| army share (neg) | 0.39 | 0.27 | - | ok |
| share of the game stalled on energy | 0.53 | 0.47 | - | worse, within noise (52% of resamples) |
| share of the first 4 minutes stalled on energy | 0.19 | 0.06 | - | worse, within noise (90% of resamples) |
| share of the game stalled on metal | 0.48 | 0.40 | - | worse, within noise (61% of resamples) |
| -log income at 20 | -4.37 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.70 | 47.25 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 1.32 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.36 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.99 | 0.72 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.33 | -3.02 | - | ok |
| largest unit type, share of army metal | 0.47 | 0.34 | - | worse, within noise (86% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 209.38 | 467.36 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
