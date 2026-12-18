<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Generators priced at the energy they add past the spill; fighter-owed air plant; rising-lab lift: income down", "games": 24, "W": 7, "L": 10, "w": 2, "l": 5, "inc20": 0.67, "verdict": "Spill pricing reverted: before minute 15 generator starts 21.1 -> 17.7, geothermals 1.6 -> 0.7, income at 14 min 105 -> 84 m/s; median income ratio at 20 min 0.94/0.72/0.78 against the old arms' 1.21/2.38. A small early bank spills briefly and the spill read made solars and geos worthless. Fighters-owed-no-air-plant minutes 23 -> 6 (kept). Plant starts inside 90 s 1.25 -> 1.81 (the rising-lab lift alone did not stop them)"} -->
# Generators priced at the energy they add past the spill; fighter-owed air plant; rising-lab lift: income down

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Value a generator (plan power and reclaim trickle) at its output beyond the bank's smoothed excess, so a seat spilling energy stops buying wind and solars and retires them; plus the fighter-owed air plant gain, the rising better lab taking its share of the lift, and the measured nuke rate. Old code: eo+go, 16 games
- **Result:** 24 games: won 7, lost 10, timeouts ahead 2, behind 5; income at 20 min x0.67 ours/theirs
- **Verdict:** Spill pricing reverted: before minute 15 generator starts 21.1 -> 17.7, geothermals 1.6 -> 0.7, income at 14 min 105 -> 84 m/s; median income ratio at 20 min 0.94/0.72/0.78 against the old arms' 1.21/2.38. A small early bank spills briefly and the spill read made solars and geos worthless. Fighters-owed-no-air-plant minutes 23 -> 6 (kept). Plant starts inside 90 s 1.25 -> 1.81 (the rising-lab lift alone did not stop them)
- **Game build tested:** test-32279-1d0dc3b (24 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `42efa1a1cb+7f21502f5f05` (16 games); Apexunlock-lane-unlock-standard = `42efa1a1cb+7f21502f5f05` (8 games); BARb-stable-hard = `?` (24 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 40.0 | x1.03 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-071126-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 13.95 | - | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-071755-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 37.52 | x0.90 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-071942-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | W | 23.91 | x5.87 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-072529-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 36.05 | x0.37 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-072847-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 37.83 | x2.37 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-073348-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 20.64 | x0.07 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-074124-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 27.21 | x2.70 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-074308-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 35.21 | x0.47 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-071126-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 30.39 | x1.69 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-071514-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 28.25 | x0.27 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-072019-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 40.0 | x0.01 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-072304-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 20.93 | x0.24 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-072616-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 33.62 | x0.64 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-072813-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 40.0 | x1.22 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-073216-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Armada | None | 0 | W | 20.41 | x2.22 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-073850-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 27.11 | x0.25 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-074821-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 17 | Tangerine_Remake 1.0 | Armada | None | 0 | l | 40.0 | x0.91 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-075113-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 34.44 | x0.74 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-075730-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 19 | Carrot Mountains v2.0 | Armada | None | 0 | w | 40.0 | x1.77 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-080052-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 20 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 40.0 | x0.15 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-080644-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 21 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 31.34 | x1.47 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-081049-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 22 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 40.0 | x0.88 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-081447-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 23 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 22.61 | x1.82 | 42efa1a1cb+7f21502f5f05, ? | `matches/20261218-081948-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.89 | 22.26 | - | ok |
| t2->4th moho (min) | 5.57 | 22.26 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -47.68 | -44.61 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.24 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 15.81 | - | 0.00 | n/a |
| oldest plant order min | 2.60 | - | - | n/a |
| no t2 by minute 20 | 0.26 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.42 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.79 | 0.00 | - | worse, within noise (72% of resamples) |
| com lost on their half | 0.04 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 4.17 | 3.92 | - | ok |
| mex lost to ticks by 10 min | 1.92 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.60 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.68 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.16 | 0.04 | - | FAIL (worse than release, 96% of resamples) |
| mean metal banked, minutes 2 to 15 | 918.09 | - | - | n/a |
| second advanced plant framed before the first stood | 0.22 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.46 | 1.08 | - | ok |
| metal in ground guns at home by minute 5 | 40.21 | 95.21 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.33 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -93.33 | -546.67 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.25 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 5.87 | 0.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 3.92 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 249.17 | 520.00 | - | ok |
| extractors short of the opponent at minute 5 | 0.79 | 0.71 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.54 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 41.29 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.00 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.61 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -8.81 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -10.69 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 11.79 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 16.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.46 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.64 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 1.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.30 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.74 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 88.20 | - | - | n/a |
| economy metal with no gun reaching it | 0.37 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.44 | - | ok |
| raider repeat kills /10min | 20.12 | 4.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.31 | -19.49 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.80 | - | - | n/a |
| lost per killed | 2.47 | 0.83 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.17 | -0.04 | - | ok |
| bare-hands minutes | 1.25 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.32 | - | ok |
| army joins fights late | 0.23 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 65.64 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.93 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.79 | - | - | n/a |
| building metal killed beside an idle escort | 0.15 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 4.22 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.83 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.58 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 5.20 | 1.00 | 0.00 | worse, within noise (80% of resamples) |
| share of energy spilled after minute 10 | 0.23 | 0.12 | 0.00 | FAIL (worse than release, 96% of resamples) |
| wind and solars standing past minute 25 beside fusion | 68.18 | 24.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 9.46 | 3.47 | - | FAIL (worse than release, 99% of resamples) |
| minutes with fighters owed and no air plant | 4.67 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.04 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 1681.22 | 1915.00 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.04 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.98 | 5.52 | - | ok |
| advanced constructor elections to repair or reclaim | 0.31 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.22 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.06 | - | worse, within noise (57% of resamples) |
| minutes without a land lab | 0.15 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.70 | 12.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 107.06 | 126.67 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.71 | -5.79 | - | ok |
| army when the advanced lab starts (neg) | -2220.00 | -2745.00 | - | worse, within noise (69% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.44 | -9.20 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 11.58 | 5.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.11 | 0.05 | 0.00 | worse, within noise (86% of resamples) |
| minutes at 200+ metal income with no gantry | 6.33 | 1.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced plants standing before the first gantry | 1.95 | 1.00 | - | FAIL (worse than release, 99% of resamples) |
| defence under half its target while buildings die | 0.49 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.75 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| minutes without a converter | 1.16 | - | 0.00 | n/a |
| wiped bomber runs | 0.20 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 5.01 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 2.17 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.62 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | 0.70 | - | ok |
| air kills worth less than the plane | 0.51 | 0.89 | - | ok |
| strike wing size at first contact (neg) | -5.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.13 | 0.35 | 0.00 | ok, short of aim |
| ground given up share | 0.39 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.32 | -2.43 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 34.00 | 34.00 | - | ok |
| ground cleared then not built on | 1.04 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.40 | - | ok |
| army share (neg) | 0.52 | 0.41 | - | ok |
| share of the game stalled on energy | 0.30 | 0.33 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.04 | - | FAIL (worse than release, 91% of resamples) |
| share of the game stalled on metal | 0.18 | 0.09 | - | worse, within noise (87% of resamples) |
| -log income at 20 | -5.28 | -5.40 | - | ok |
| water-only weapons share against a fleet (neg) | 0.01 | 0.00 | - | ok |
| aircraft stop late | 0.33 | - | 0.00 | n/a |
| air idle late, longest min | 10.22 | 23.00 | - | ok |
| heaviest units standing idle, longest min | 0.76 | 0.45 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.10 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | 0.00 | -2.62 | - | FAIL (worse than release, 96% of resamples) |
| large sites open, seconds of income | 2.50 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.27 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 1.65 | 1.41 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.70 | -5.25 | - | worse, within noise (81% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1963.33 | 1718.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (40)** over 24 games (24 of our seats, 24 release seats); 38 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
