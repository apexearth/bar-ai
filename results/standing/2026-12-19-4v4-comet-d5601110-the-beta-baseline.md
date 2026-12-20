<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "4v4 Comet: d5601110 (the beta), baseline", "games": 6, "W": 0, "L": 0, "w": 0, "l": 6, "inc20": 0.37, "verdict": "Trips over a minute 248, 200, 216; income at 10 min 166 vs 154, 101 vs 185, 139 vs 145. The long trips sit in seats 1 and 3 in every game."} -->
# 4v4 Comet: d5601110 (the beta), baseline

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** The released beta in his 4v4 setting: 4v4 Comet Catcher vs BARb hard, both +50, 12 min, 3 games.
- **Result:** 6 games: won 0, lost 0, timeouts ahead 0, behind 6; income at 20 min x0.37 ours/theirs
- **Verdict:** Trips over a minute 248, 200, 216; income at 10 min 166 vs 154, 101 vs 185, 139 vs 145. The long trips sit in seats 1 and 3 in every game.
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `d560111015+ce5c797c134e` (2 games); Apexperf-lane-perf-standard = `d560111015` (2 games); Apexunlock-lane-unlock-standard = `d560111015+ce5c797c134e` (2 games); BARb-stable-hard = `?` (6 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 12 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.45 | ?, d560111015+ce5c797c134e | `matches/20261220-023451-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.45 | ?, d560111015+ce5c797c134e | `matches/20261220-023451-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.27 | ?, d560111015+ce5c797c134e | `matches/20261220-023451-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.27 | ?, d560111015+ce5c797c134e | `matches/20261220-023451-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.42 | ?, d560111015 | `matches/20261220-022229-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.42 | ?, d560111015 | `matches/20261220-022229-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.00 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 0.11 | 0.13 | 3.00 | ok |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -27.10 | -35.15 | - | FAIL (worse than release, 90% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.20 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.08 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.92 | 4.67 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.00 | 0.06 | - | worse, within noise (74% of resamples) |
| constructor trips over a minute, min 0-10 | 38.58 | - | - | n/a |
| mex lost to ticks by 10 min | 0.17 | 0.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.62 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.73 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 578.89 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.25 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 22.50 | 188.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.08 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -145.42 | -554.17 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 95.83 | 230.00 | - | ok |
| extractors short of the opponent at minute 5 | 3.08 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 42.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.08 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.67 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.08 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.69 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| basic plants framed by minute 6 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.92 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 146.25 | 70.00 | - | worse, within noise (65% of resamples) |
| constructors owed an escort that hold one (neg) | -0.61 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.55 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.41 | 0.39 | - | ok |
| raider repeat kills /10min | 3.07 | 1.42 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -2.82 | -9.83 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.36 | - | - | n/a |
| lost per killed | 3.59 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.71 | 0.43 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.24 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 24.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.49 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.24 | 0.25 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.08 | 0.50 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.08 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.02 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.50 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.00 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.22 | 0.27 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.44 | 0.12 | - | worse, within noise (88% of resamples) |
| advanced constructor elections to repair or reclaim | 0.00 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.30 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.24 | 0.05 | - | worse, within noise (75% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.17 | -0.42 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.03 | - | - | n/a |
| minutes without a land lab | 0.51 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.50 | 19.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 76.56 | 107.53 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.25 | -5.42 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -930.00 | -892.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.20 | -8.93 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.92 | 1.08 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.12 | 0.05 | 0.00 | worse, within noise (88% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.37 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.17 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.22 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 22.23 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.66 | 0.57 | - | worse, within noise (67% of resamples) |
| air kills worth less than the plane | 0.69 | 0.79 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.44 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.03 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.84 | -0.98 | - | worse, within noise (72% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.85 | - | FAIL (worse than release, 92% of resamples) |
| army share (neg) | 0.55 | 0.50 | - | ok |
| share of the game stalled on energy | 0.40 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.25 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.35 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.47 | 0.51 | - | worse, within noise (64% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.00 | 0.07 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.58 | -3.83 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.32 | 0.45 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 291.67 | 115.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 3 games (12 of our seats, 12 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
