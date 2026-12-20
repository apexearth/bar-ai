<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "4v4 Comet: bare extractor life read from the seen risk too (rejected)", "games": 4, "W": 0, "L": 0, "w": 0, "l": 4, "inc20": 0.29, "verdict": "Rejected: trips over a minute 380 and 283 (four seats), income at 10 min 77 vs 201 and 121 vs 178; reverted."} -->
# 4v4 Comet: bare extractor life read from the seen risk too (rejected)

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** His 4v4 watch: constructors walk all over the map. PnBareKeep's hazard as the larger of the forward-line hazard and StreamRisk at the spot. 4v4 Comet Catcher vs BARb hard, both +50, 12 min, 2 games.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 0, behind 4; income at 20 min x0.29 ours/theirs
- **Verdict:** Rejected: trips over a minute 380 and 283 (four seats), income at 10 min 77 vs 201 and 121 vs 178; reverted.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexperf-lane-perf-standard = `d560111015+ce5c797c134e` (2 games); Apexplant-lane-plant-standard = `d560111015+ce5c797c134e` (2 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 12 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.28 | ?, d560111015+ce5c797c134e | `matches/20261220-023452-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.28 | ?, d560111015+ce5c797c134e | `matches/20261220-023452-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.31 | ?, d560111015+ce5c797c134e | `matches/20261220-023451-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.31 | ?, d560111015+ce5c797c134e | `matches/20261220-023451-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | 1.21 | - | n/a |
| t2->4th moho (min) | - | 1.21 | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -28.16 | -37.43 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | 0.00 | 0.00 | n/a |
| lone t2 con minutes | - | 0.00 | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 0.93 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 9.38 | 4.25 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.04 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| constructor trips over a minute, min 0-10 | 51.75 | - | - | n/a |
| mex lost to ticks by 10 min | 0.25 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.46 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.71 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 515.05 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.50 | 2.12 | - | ok |
| metal in ground guns at home by minute 5 | 58.12 | 191.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.25 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -124.38 | -530.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 115.00 | 322.50 | - | ok |
| extractors short of the opponent at minute 5 | 4.12 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.00 | - | worse, within noise (80% of resamples) |
| walkers called back before reaching their site by minute 15 | 62.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.82 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.64 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.89 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 75.00 | 18.12 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.34 | 0.15 | - | worse, within noise (73% of resamples) |
| gun metal guarding less than its cost | 0.35 | 0.41 | - | ok |
| raider repeat kills /10min | 2.85 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.29 | -10.00 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.07 | - | - | n/a |
| lost per killed | 3.63 | 0.43 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | -0.09 | - | n/a |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.63 | 0.55 | - | worse, within noise (75% of resamples) |
| army joins fights late | 0.21 | 0.18 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 43.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.52 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.10 | 0.38 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.80 | 0.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.29 | 0.14 | 0.00 | worse, within noise (73% of resamples) |
| half-built frames left with nobody building | 0.12 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.75 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.38 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.29 | - | worse, within noise (76% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.75 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.66 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.45 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.16 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | 0.00 | -0.38 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | 0.00 | - | - | n/a |
| minutes without a land lab | 0.64 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.12 | 14.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.09 | 104.74 | - | ok |
| basic extractors standing at minute 4 (neg) | -2.38 | -5.75 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -810.00 | -1150.00 | - | worse, within noise (74% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.24 | -8.17 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.25 | 0.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.16 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.44 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.50 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.97 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 40.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.50 | 0.78 | - | ok |
| air kills worth less than the plane | 0.60 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.50 | 0.27 | 0.00 | worse, within noise (74% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | 0.04 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.57 | -1.13 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.57 | 0.73 | - | worse, within noise (73% of resamples) |
| army share (neg) | 0.58 | 0.49 | - | ok |
| share of the game stalled on energy | 0.35 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.27 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.41 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.40 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.48 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| their basic towers killed /10min (neg) | -0.25 | -3.75 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.39 | 0.52 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 162.50 | 445.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (32)** over 2 games (8 of our seats, 8 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
