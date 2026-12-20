<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "4v4 Comet vs BARb hard +50: v0.5.28 against the beta", "games": 10, "W": 0, "L": 0, "w": 4, "l": 6, "inc20": 0.81, "verdict": "v0.5.28 out-builds BARb: income ours/theirs at 12 min 1.94, 1.18, 1.67. The beta (d5601110): 0.43, 0.48 here and 0.47, 0.47, 0.28 earlier. The planner builds lose his setting badly."} -->
# 4v4 Comet vs BARb hard +50: v0.5.28 against the beta

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** His setting. Is the last release stronger here than every build since 12-17? 4v4 Comet Catcher vs BARb hard, both +50, 12 min.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 4, behind 6; income at 20 min x0.81 ours/theirs
- **Verdict:** v0.5.28 out-builds BARb: income ours/theirs at 12 min 1.94, 1.18, 1.67. The beta (d5601110): 0.43, 0.48 here and 0.47, 0.47, 0.28 earlier. The planner builds lose his setting badly.
- **Game build tested:** test-32279-1d0dc3b (10 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apex-v0.5.28-standard, Apexperf-lane-perf-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexperf-lane-perf-standard = `cd5ef4478f` (4 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 12 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 12.0 | x1.75 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-024002-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 12.0 | x1.75 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-024002-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.98 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-024007-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.98 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-024007-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 12.0 | x1.21 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-024012-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 12.0 | x1.21 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-024012-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.39 | ?, cd5ef4478f | `matches/20261220-024201-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.39 | ?, cd5ef4478f | `matches/20261220-024201-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.43 | ?, cd5ef4478f | `matches/20261220-024206-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.43 | ?, cd5ef4478f | `matches/20261220-024206-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | 1.42 | - | n/a |
| t2->4th moho (min) | - | 1.42 | 3.00 | n/a |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -22.99 | -30.54 | - | worse, within noise (55% of resamples) |
| adv plant frame x | - | 0.97 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.08 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | 0.00 | 0.00 | n/a |
| lone t2 con minutes | - | 0.29 | 0.00 | n/a |
| base lost /covered min | - | 12.50 | 0.00 | n/a |
| oldest plant order min | 1.18 | 1.16 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.19 | 0.45 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 8.62 | 6.00 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.05 | 0.07 | - | FAIL (worse than release, 98% of resamples) |
| constructor trips over a minute, min 0-10 | 34.62 | - | - | n/a |
| mex lost to ticks by 10 min | 0.62 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| extractors with no turret reaching them | 0.68 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.82 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 475.56 | 347.93 | - | worse, within noise (89% of resamples) |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.88 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.00 | 3.03 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 333.44 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.91 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -100.00 | -480.31 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.00 | 5.17 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 86.25 | 348.75 | - | ok |
| extractors short of the opponent at minute 5 | 3.75 | 1.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.25 | 0.53 | - | ok |
| walkers called back before reaching their site by minute 15 | 42.62 | 22.06 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.38 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.56 | 0.31 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.19 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 0.19 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 7.76 | 0.71 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.88 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.94 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 254.38 | 37.50 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.56 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.60 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.28 | 0.40 | - | ok |
| raider repeat kills /10min | 4.00 | 1.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.58 | -8.53 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.01 | 1.33 | - | ok |
| lost per killed | 3.79 | 0.99 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.10 | -0.12 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.60 | 0.63 | - | ok |
| army joins fights late | 0.21 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 33.98 | 6.07 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.61 | 0.73 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.25 | 0.43 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.12 | 0.19 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.95 | 0.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.00 | 0.00 | 0.00 | ok |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.33 | 0.33 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.13 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.85 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.62 | 0.72 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.06 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.37 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.26 | 0.19 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | 0.00 | -0.59 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.03 | - | ok |
| -fighters guarding per bomber sortie | -0.67 | -0.25 | - | ok |
| minutes without a land lab | 0.20 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 8.88 | 11.65 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 73.17 | 91.46 | - | ok |
| basic extractors standing at minute 4 (neg) | -2.75 | -4.78 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -835.00 | -280.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.12 | -8.47 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 2.75 | 1.91 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.41 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.50 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.07 | 0.24 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | 0.58 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 30.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.69 | 0.84 | - | ok |
| air kills worth less than the plane | 0.38 | 0.96 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.04 | 0.27 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.09 | 0.00 | ok |
| ground given up share | 0.02 | 0.01 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.77 | -1.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.75 | - | worse, within noise (68% of resamples) |
| army share (neg) | 0.57 | 0.49 | - | ok |
| share of the game stalled on energy | 0.30 | 0.31 | - | ok |
| share of the first 4 minutes stalled on energy | 0.17 | 0.12 | - | worse, within noise (64% of resamples) |
| share of the game stalled on metal | 0.28 | 0.21 | - | worse, within noise (72% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.09 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.06 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.42 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | 1.40 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.77 | 0.27 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.88 | -2.53 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.37 | 0.40 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 45.83 | 55.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 5 games (8 of our seats, 32 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
