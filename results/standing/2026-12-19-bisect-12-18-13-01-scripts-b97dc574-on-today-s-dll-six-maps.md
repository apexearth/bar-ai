<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Bisect: 12-18 13:01 scripts (b97dc574) on today's DLL, six maps", "games": 12, "W": 1, "L": 3, "w": 2, "l": 5, "inc20": 0.21, "verdict": "Second drop: 3 of 12 ahead, 3 lost, x0.21. Between 189e1083 and here: 05113c76 (metal maps only, none of these six) and b97dc574, constructors staked at their share of the economy over the 900 s horizon -- an early constructor read ~3,900 metal against an extractor's ~1,400. Fixed by staking it until a plant replaces it."} -->
# Bisect: 12-18 13:01 scripts (b97dc574) on today's DLL, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Second drop between c367a495 and f87fe74b: after the metal-map flush extractors and constructors staked at their share of the economy. 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 1, lost 3, timeouts ahead 2, behind 5; income at 20 min x0.21 ours/theirs
- **Verdict:** Second drop: 3 of 12 ahead, 3 lost, x0.21. Between 189e1083 and here: 05113c76 (metal maps only, none of these six) and b97dc574, constructors staked at their share of the economy over the 900 s horizon -- an early constructor read ~3,900 metal against an extractor's ~1,400. Fixed by staking it until a plant replaces it.
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexperf-lane-perf-standard = `c32a4afbd9` (12 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.33 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225409-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | l | 25.0 | x1.48 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225539-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x1.36 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225810-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.17 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-225940-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 20.91 | x0.02 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230111-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.59 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230242-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 21.0 | x0.08 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230412-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | - | 0.0 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230544-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | L | 20.09 | x0.01 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-230815-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.31 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-231045-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | W | 14.87 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-231216-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x0.63 | 3808f5663a+9d4856ba76ea, c32a4afbd9 | `matches/20261219-231346-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 6.86 | 3.34 | - | FAIL (worse than release, 98% of resamples) |
| t2->4th moho (min) | 7.58 | 5.93 | 3.00 | worse, within noise (69% of resamples) |
| lab-job leaves/job | 0.00 | 0.25 | 0.00 | ok |
| -income at T2 start | -15.77 | -31.31 | - | FAIL (worse than release, 91% of resamples) |
| adv plant frame x | - | 2.04 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.24 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.36 | 0.00 | ok |
| lone t2 con minutes | 1.50 | 0.36 | 0.00 | worse, within noise (55% of resamples) |
| base lost /covered min | 10.00 | 42.78 | 0.00 | ok, short of aim |
| oldest plant order min | 2.66 | 3.12 | - | ok |
| no t2 by minute 20 | 0.30 | 0.00 | - | worse, within noise (90% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.36 | 2.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.27 | 0.09 | 0.00 | worse, within noise (80% of resamples) |
| commander about-turns, minutes 0-10 | 5.09 | 3.64 | - | worse, within noise (82% of resamples) |
| -commander forward share, min 4-10 | 0.08 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.49 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 452.00 | 575.66 | - | ok |
| second advanced plant framed before the first stood | 0.09 | 0.00 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.30 | 0.17 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.36 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 42.27 | 245.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.55 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -337.27 | -408.18 | - | worse, within noise (54% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.91 | 4.64 | 0.00 | worse, within noise (60% of resamples) |
| advanced solar and nano metal started by minute 5 | 54.55 | 210.00 | - | ok |
| extractors short of the opponent at minute 5 | 2.73 | 0.09 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 1.27 | 0.09 | - | worse, within noise (60% of resamples) |
| walkers called back before reaching their site by minute 15 | 25.64 | 46.36 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.45 | 1.64 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.51 | 3.28 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -2.00 | - | worse, within noise (76% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.40 | -3.50 | - | FAIL (worse than release, 99% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.55 | 4.36 | - | ok |
| nano turrets started beside two open nano frames | 2.00 | 4.91 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.04 | 3.89 | - | FAIL (worse than release, 94% of resamples) |
| basic plants framed by minute 6 | 1.73 | 1.18 | - | worse, within noise (82% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.21 | 0.07 | 0.00 | worse, within noise (63% of resamples) |
| plants of ours sent for reclaim | 0.09 | 0.18 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 43.64 | 207.27 | - | ok |
| constructors owed an escort that hold one (neg) | -0.53 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.70 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| seconds a fusion takes to build | 240.90 | 190.24 | - | worse, within noise (59% of resamples) |
| economy metal with no gun reaching it | 0.34 | 0.17 | - | worse, within noise (88% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.55 | - | ok |
| raider repeat kills /10min | 9.81 | 5.09 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -5.04 | -11.02 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 1.02 | 0.76 | - | worse, within noise (48% of resamples) |
| lost per killed | 2.43 | 1.01 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.32 | - | ok |
| bare-hands minutes | 0.18 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | FAIL (worse than release, 95% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.32 | - | worse, within noise (80% of resamples) |
| army joins fights late | 0.24 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 3.53 | 15.24 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.23 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.63 | 0.73 | - | ok |
| building metal killed beside an idle escort | 0.32 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.69 | 0.62 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.60 | 0.92 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.68 | 0.00 | FAIL (worse than release, 99% of resamples) |
| tower frames started and never finished | 0.30 | 0.19 | 0.00 | worse, within noise (50% of resamples) |
| half-built frames left with nobody building | 0.73 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.89 | 1.80 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.82 | 0.45 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.28 | - | FAIL (worse than release, 95% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.57 | 2.30 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.59 | 0.02 | - | FAIL (worse than release, 97% of resamples) |
| buildings killed unanswered | 0.11 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.12 | 0.42 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.06 | 0.08 | - | ok |
| -scouts and radar planes built /10min | -0.61 | -2.17 | - | worse, within noise (68% of resamples) |
| -army share in attack groups, min 10-20 | 0.12 | 0.25 | - | FAIL (worse than release, 99% of resamples) |
| -fighters guarding per bomber sortie | -0.05 | -0.13 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.09 | 7.73 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 68.22 | 69.49 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.18 | -6.82 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -280.00 | -700.00 | - | worse, within noise (66% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.07 | -10.62 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.64 | 7.45 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.21 | 0.09 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes at 200+ metal income with no gantry | 0.18 | 1.27 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.45 | 1.09 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.02 | 1.06 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.42 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.10 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 20.88 | 12.74 | 0.00 | FAIL (worse than release, 93% of resamples) |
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
| air metal lost, share of air trade | 0.54 | 0.57 | - | ok |
| air kills worth less than the plane | 0.71 | 0.61 | - | worse, within noise (78% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.75 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.11 | 0.00 | worse, within noise (80% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.31 | 0.11 | 0.00 | worse, within noise (82% of resamples) |
| ground given up share | 0.19 | 0.15 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.20 | -1.21 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.20 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.09 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.65 | - | ok |
| army share (neg) | 0.48 | 0.38 | - | ok |
| share of the game stalled on energy | 0.47 | 0.50 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.16 | - | worse, within noise (56% of resamples) |
| share of the game stalled on metal | 0.35 | 0.42 | - | ok |
| -log income at 20 | -2.88 | -4.37 | - | FAIL (worse than release, 97% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.64 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.37 | 47.98 | - | ok |
| same costly building started again unpaid /10min | 0.08 | 0.86 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 3.94 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -1.94 | -3.18 | - | worse, within noise (77% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 725.00 | 583.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.18 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 11 games (11 of our seats, 11 release seats); 40 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
