<!-- meta {"date": "2026-12-19", "topic": "perf", "title": "Greenest Fields 8v8 vs BARb hard +100, 60 min, seed 1: planner slice overrun paid back from the next slice", "games": 2, "W": 2, "L": 0, "w": 0, "l": 0, "inc20": 6.79, "verdict": "Reverted: planner total 75.7 s vs 73.8 s (-2.5%), worst minute 0.972 vs 0.893 ms per AI per frame (game-to-game noise); the planner averages ~0.22 ms a frame here, under its slice. Both FAIL the 16-AI budget, 2.1-2.3x. Largest per call: bld.decide 1.4 ms, dec.plan 1.2-1.3 ms."} -->
# Greenest Fields 8v8 vs BARb hard +100, 60 min, seed 1: planner slice overrun paid back from the next slice

- **Date:** 2026-12-19
- **Topic:** perf
- **Purpose:** Perf agent's fix 1: carry each planner slice's overrun into the next (debt), so the planner keeps its 3,000 us per 10 frames. Before (lane perf, HEAD a1af374a) and after (lane unlock) launched together on an otherwise idle machine, same DLL.
- **Result:** 2 games: won 2, lost 0, timeouts ahead 0, behind 0; income at 20 min x6.79 ours/theirs
- **Verdict:** Reverted: planner total 75.7 s vs 73.8 s (-2.5%), worst minute 0.972 vs 0.893 ms per AI per frame (game-to-game noise); the planner averages ~0.22 ms a frame here, under its slice. Both FAIL the 16-AI budget, 2.1-2.3x. Largest per call: bld.decide 1.4 ms, dec.plan 1.2-1.3 ms.
- **Game build tested:** test-32279-1d0dc3b (2 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexperf-lane-perf-standard = `a1af374a90+16eae5016402` (1 games); Apexunlock-lane-unlock-standard = `a1af374a90+fba676b662a5` (1 games); BARb-stable-hard = `?` (2 games)
- **Maps:** Greenest Fields 1.3.1
- **Sides:** Cortex; **bonus:** 100; **time cap:** 60 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Greenest Fields --per-side 8 --sides Cortex,Cortex --boxes lr --box-size 0.1 --handicap 100 --minutes 60 --seed 1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Greenest Fields 1.3.1 | Cortex | 1 | 0 | W | 24.05 | x8.60 | ?, a1af374a90+16eae5016402 | `matches/20261219-162750-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Greenest Fields 1.3.1 | Cortex | 1 | 0 | W | 27.91 | x5.37 | ?, a1af374a90+fba676b662a5 | `matches/20261219-162750-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 12.84 | 10.03 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 12.84 | 10.03 | 3.00 | FAIL (worse than release, 100% of resamples) |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -24.73 | -22.42 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.12 | 0.00 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 5.07 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 3.10 | - | - | n/a |
| no t2 by minute 20 | 0.06 | 0.50 | - | ok |
| frozen minutes | 0.00 | 2.25 | 0.00 | ok |
| com minutes on their half | 0.12 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.06 | 2.81 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | - | - | - | n/a |
| outlying extractors with no turret | - | - | 0.00 | n/a |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 85.71 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.12 | 0.06 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | 0.00 | 0.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.62 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 628.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 0.00 | 0.00 | 0.00 | ok |
| extractor trips dropped by minute 5 | 0.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.94 | 0.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 4.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.29 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.64 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 18.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.77 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.11 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.80 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.25 | 6.69 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 117.99 | - | - | n/a |
| economy metal with no gun reaching it | 0.92 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.80 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 0.30 | 1.83 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | 0.00 | 0.00 | - | ok |
| their army / ours, 8-12 min | 0.19 | - | - | n/a |
| lost per killed | 1.10 | 4.63 | - | ok |
| reclaimed / killed (neg) | -0.14 | -0.33 | - | FAIL (worse than release, 100% of resamples) |
| bare-hands minutes | 0.00 | 2.75 | 0.00 | ok |
| mex done by 3 min (neg) | -0.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.56 | 0.76 | - | ok |
| army joins fights late | 0.21 | 0.17 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 0.78 | 0.00 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.64 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.10 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.81 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | - | - | 0.00 | n/a |
| tower frames started and never finished | 0.81 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 2.75 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.02 | 0.15 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 49.75 | 34.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.69 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.55 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | - | - | - | n/a |
| advanced constructor elections to repair or reclaim | 0.61 | - | - | n/a |
| buildings killed unanswered | 0.04 | 0.08 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.11 | - | ok |
| army idle in our base while their army is in it | 0.67 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.30 | - | - | n/a |
| -scouts and radar planes built /10min | -4.82 | -0.68 | - | ok |
| -army share in attack groups, min 10-20 | 0.17 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.24 | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 21.50 | 8.45 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 83.33 | 80.77 | - | worse, within noise (72% of resamples) |
| basic extractors standing at minute 4 (neg) | 0.00 | 0.00 | - | ok |
| army when the advanced lab starts (neg) | -1605.00 | -327.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.34 | -13.22 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 8.38 | 3.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.14 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 2.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced plants standing before the first gantry | 1.80 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.07 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 5.25 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.39 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 5.52 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.49 | 0.81 | - | ok |
| air kills worth less than the plane | 0.71 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -5.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.39 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.14 | 0.19 | 0.00 | ok, short of aim |
| ground given up share | 0.05 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.63 | -1.14 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 25.00 | 25.00 | - | ok |
| ground cleared then not built on | 0.31 | 0.00 | 0.00 | worse, within noise (77% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.60 | - | ok |
| army share (neg) | 0.58 | 0.49 | - | ok |
| share of the game stalled on energy | 0.33 | 0.29 | - | ok |
| share of the first 4 minutes stalled on energy | 0.16 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.29 | 0.22 | - | worse, within noise (77% of resamples) |
| -log income at 20 | -4.45 | -2.77 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.54 | 11.00 | - | ok |
| heaviest units standing idle, longest min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 3.10 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.64 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | - | - | - | n/a |
| enemy buildings on our half, min 5-20 | 0.00 | 0.02 | 0.00 | ok |
| their basic towers killed /10min (neg) | -1.58 | -0.57 | - | ok |
| largest unit type, share of army metal | 0.39 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 361.14 | 810.58 | 0.00 | ok, short of aim |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (29)** over 2 games (16 of our seats, 16 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
