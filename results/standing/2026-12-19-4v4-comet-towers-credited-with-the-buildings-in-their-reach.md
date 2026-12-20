<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "4v4 Comet: towers credited with the buildings in their reach", "games": 4, "W": 0, "L": 0, "w": 0, "l": 4, "inc20": 0.6, "verdict": "Better than the beta, short of v0.5.28: income ours/theirs at 12 min 0.60, 0.79, 0.41, 1.06 (beta 0.28-0.48, v0.5.28 1.18-1.94). Towers by minute 5 still 1-4 to v0.5.28's 20-24; by minute 8 12-19 to its 34-36."} -->
# 4v4 Comet: towers credited with the buildings in their reach

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** His setting. A planner tower kept only the extractor stream; BARb's raids killed labs, plants, solars and nanos. Guard gain adds our non-extractor metal in the gun's reach times the bare raid rate (with the per-extractor prior). 4v4 Comet Catcher vs BARb hard, both +50, 12 min, 4 games.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 0, behind 4; income at 20 min x0.60 ours/theirs
- **Verdict:** Better than the beta, short of v0.5.28: income ours/theirs at 12 min 0.60, 0.79, 0.41, 1.06 (beta 0.28-0.48, v0.5.28 1.18-1.94). Towers by minute 5 still 1-4 to v0.5.28's 20-24; by minute 8 12-19 to its 34-36.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `cd5ef4478f+de0026ab2e0a` (1 games); Apexperf-lane-perf-standard = `cd5ef4478f+de0026ab2e0a` (1 games); Apexplant-lane-plant-standard = `cd5ef4478f+de0026ab2e0a` (1 games); Apexunlock-lane-unlock-standard = `cd5ef4478f+de0026ab2e0a` (1 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 12 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.54 | ?, cd5ef4478f+de0026ab2e0a | `matches/20261220-031633-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.71 | ?, cd5ef4478f+de0026ab2e0a | `matches/20261220-031641-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.38 | ?, cd5ef4478f+de0026ab2e0a | `matches/20261220-031649-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.91 | ?, cd5ef4478f+de0026ab2e0a | `matches/20261220-031657-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 0.75 | 0.44 | - | ok |
| t2->4th moho (min) | 0.75 | 0.44 | 3.00 | ok |
| lab-job leaves/job | 1.00 | - | 0.00 | n/a |
| -income at T2 start | -23.66 | -28.82 | - | FAIL (worse than release, 95% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.07 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.28 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.06 | 4.56 | - | FAIL (worse than release, 96% of resamples) |
| -commander forward share, min 4-10 | 0.00 | 0.03 | - | ok |
| constructor trips over a minute, min 0-10 | 43.94 | - | - | n/a |
| mex lost to ticks by 10 min | 0.56 | 0.00 | 0.00 | worse, within noise (57% of resamples) |
| extractors with no turret reaching them | 0.52 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.61 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 494.06 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.94 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.44 | 2.06 | - | ok |
| metal in ground guns at home by minute 5 | 39.38 | 185.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.19 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -153.12 | -581.25 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.12 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 190.00 | 186.88 | - | ok |
| extractors short of the opponent at minute 5 | 3.12 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.25 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| walkers called back before reaching their site by minute 15 | 44.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.19 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.73 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.25 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.54 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.81 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 180.00 | 23.75 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.54 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.50 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.37 | 0.38 | - | ok |
| raider repeat kills /10min | 4.15 | 0.94 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.31 | -9.62 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.11 | - | - | n/a |
| lost per killed | 2.71 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.34 | -0.04 | - | ok |
| bare-hands minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.69 | 0.47 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.23 | 0.17 | - | worse, within noise (70% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 67.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.61 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.11 | 0.31 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.19 | 0.38 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.81 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.06 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.02 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.14 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.56 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.17 | 0.14 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.75 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.49 | 0.79 | - | ok |
| advanced constructor elections to repair or reclaim | 0.30 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.37 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.37 | 0.00 | ok, short of aim |
| army off the line | 0.33 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.30 | 0.33 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | 0.00 | -1.12 | - | worse, within noise (79% of resamples) |
| -army share in attack groups, min 10-20 | 0.03 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.13 | - | - | n/a |
| minutes without a land lab | 0.44 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.62 | 16.82 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.54 | 110.59 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.12 | -5.38 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -845.00 | -685.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.68 | -8.49 | - | worse, within noise (55% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.25 | 2.00 | 0.00 | worse, within noise (66% of resamples) |
| share of started buildings dropped | 0.12 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.34 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.62 | 0.12 | 0.00 | ok, short of aim |
| minutes without a converter | 0.36 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 31.12 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.70 | 0.80 | - | ok |
| air kills worth less than the plane | 0.68 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.30 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.13 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| ground given up share | 0.02 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.71 | -1.10 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.83 | - | FAIL (worse than release, 95% of resamples) |
| army share (neg) | 0.53 | 0.47 | - | ok |
| share of the game stalled on energy | 0.33 | 0.19 | - | FAIL (worse than release, 96% of resamples) |
| share of the first 4 minutes stalled on energy | 0.16 | 0.06 | - | FAIL (worse than release, 96% of resamples) |
| share of the game stalled on metal | 0.28 | 0.11 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.51 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 96% of resamples) |
| enemy buildings on our half, min 5-20 | 1.16 | 0.20 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.68 | -2.94 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.38 | 0.48 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 125.00 | 295.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (32)** over 4 games (16 of our seats, 16 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
