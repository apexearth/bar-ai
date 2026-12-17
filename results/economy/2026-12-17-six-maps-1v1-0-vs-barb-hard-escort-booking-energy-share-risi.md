<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps 1v1 +0 vs BARb hard: escort booking, energy share, rising nuke risk", "games": 18, "W": 3, "L": 3, "w": 6, "l": 6, "inc20": 0.66, "verdict": "inert and reverted: 9 ahead / 9 behind as before; army metal at minute 8 4540 -> 4542, nothing raiding 5.7 -> 6.4, advanced solar and nano by minute 5 261 -> 266, no anti past 30 2.3 -> 3.3. Army output is bound by the lab, not the share; at minute 35 the anti tops the plan with 18k banked but advanced hands are taken by the big-energy and lab-assist paths"} -->
# Six maps 1v1 +0 vs BARb hard: escort booking, energy share, rising nuke risk

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** Three changes on f33dcc25 for his 12-17 asks: escort raiders booked to the constructors' spend while on duty (enough raiders to escort and raid); the ETA ladder feeds economy projects from energy net of the army share as it already does metal (advanced solar and nano a little later); the assumed enemy silo count keeps rising past minute 30 (anti-nuke). 1v1 +0, 3 games each on six maps.
- **Result:** 18 games: won 3, lost 3, timeouts ahead 6, behind 6; income at 20 min x0.66 ours/theirs
- **Verdict:** inert and reverted: 9 ahead / 9 behind as before; army metal at minute 8 4540 -> 4542, nothing raiding 5.7 -> 6.4, advanced solar and nano by minute 5 261 -> 266, no anti past 30 2.3 -> 3.3. Army output is bound by the lab, not the share; at minute 35 the anti tops the plan with 18k banked but advanced hands are taken by the big-energy and lab-assist paths
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `365111334a+de94de11bb26` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x0.43 | 365111334a+de94de11bb26, ? | `matches/20261217-164958-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x0.75 | 365111334a+de94de11bb26, ? | `matches/20261217-165153-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.30 | 365111334a+de94de11bb26, ? | `matches/20261217-165345-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.01 | 365111334a+de94de11bb26, ? | `matches/20261217-165535-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x0.94 | 365111334a+de94de11bb26, ? | `matches/20261217-165743-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.53 | 365111334a+de94de11bb26, ? | `matches/20261217-170002-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 35.0 | x1.59 | 365111334a+de94de11bb26, ? | `matches/20261217-170207-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | l | 35.0 | x0.14 | 365111334a+de94de11bb26, ? | `matches/20261217-170617-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | W | 21.1 | x2.51 | 365111334a+de94de11bb26, ? | `matches/20261217-170910-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Great Divide V1 | Cortex | None | 0 | L | 22.8 | x0.21 | 365111334a+de94de11bb26, ? | `matches/20261217-171123-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Great Divide V1 | Legion | None | 0 | w | 35.0 | x1.33 | 365111334a+de94de11bb26, ? | `matches/20261217-171306-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Great Divide V1 | Armada | None | 0 | L | 19.35 | - | 365111334a+de94de11bb26, ? | `matches/20261217-171557-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 28.25 | x4.72 | 365111334a+de94de11bb26, ? | `matches/20261217-171728-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 14.83 | - | 365111334a+de94de11bb26, ? | `matches/20261217-171933-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | l | 30.0 | x0.86 | 365111334a+de94de11bb26, ? | `matches/20261217-172050-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.54 | 365111334a+de94de11bb26, ? | `matches/20261217-172301-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | l | 30.0 | x0.29 | 365111334a+de94de11bb26, ? | `matches/20261217-172510-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | L | 27.36 | x0.32 | 365111334a+de94de11bb26, ? | `matches/20261217-172720-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.69 | 7.73 | - | ok |
| t2->4th moho (min) | 6.16 | 7.73 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -28.88 | -35.95 | - | worse, within noise (76% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 30.00 | - | 0.00 | n/a |
| oldest plant order min | 2.34 | - | - | n/a |
| no t2 by minute 20 | 0.44 | 0.31 | - | worse, within noise (56% of resamples) |
| frozen minutes | 0.56 | 0.11 | 0.00 | ok, short of aim |
| com minutes on their half | 0.69 | 0.00 | - | worse, within noise (77% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| commander about-turns, minutes 0-10 | 4.33 | 3.83 | - | ok |
| mex lost to ticks by 10 min | 1.11 | 0.06 | 0.00 | worse, within noise (88% of resamples) |
| extractors with no turret reaching them | 0.55 | 0.40 | - | worse, within noise (82% of resamples) |
| outlying extractors with no turret | 0.67 | 0.43 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.01 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 320.34 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.72 | 1.17 | - | ok |
| metal in ground guns at home by minute 5 | 62.22 | 101.67 | - | ok |
| radars and ground guns standing by minute 2 | 0.44 | 0.33 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -86.94 | -377.78 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 3.33 | 2.00 | 0.00 | worse, within noise (62% of resamples) |
| minutes 4-12 with nothing raiding | 6.39 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 266.39 | 166.39 | - | worse, within noise (72% of resamples) |
| extractors short of the opponent at minute 5 | 1.17 | 0.67 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.83 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| walkers called back before reaching their site by minute 15 | 61.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.78 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.33 | 0.00 | - | worse, within noise (72% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.70 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.30 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.17 | 0.00 | - | worse, within noise (86% of resamples) |
| nano turrets started beside two open nano frames | 2.39 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.18 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.06 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.41 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.06 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.46 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.47 | 0.12 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 142.83 | - | - | n/a |
| economy metal with no gun reaching it | 0.44 | 0.39 | - | ok |
| gun metal guarding less than its cost | 0.39 | 0.58 | - | ok |
| raider repeat kills /10min | 9.87 | 3.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.09 | -11.53 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.40 | - | - | n/a |
| lost per killed | 2.36 | 0.84 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.47 | -0.10 | - | ok |
| bare-hands minutes | 0.56 | 0.11 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.29 | - | FAIL (worse than release, 98% of resamples) |
| army joins fights late | 0.25 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 110.65 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.96 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.60 | - | - | n/a |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.76 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.74 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.24 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.06 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.18 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.51 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 5.18 | 3.70 | - | worse, within noise (74% of resamples) |
| advanced constructor elections to repair or reclaim | 0.65 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.14 | - | ok |
| minutes without a land lab | 0.08 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.56 | 17.94 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 79.49 | 85.22 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.11 | -5.61 | - | ok |
| army when the advanced lab starts (neg) | -1595.00 | -2667.50 | - | FAIL (worse than release, 90% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.07 | -14.54 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.11 | 2.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.11 | 0.00 | 0.00 | worse, within noise (43% of resamples) |
| advanced plants standing before the first gantry | 1.56 | 1.00 | - | worse, within noise (53% of resamples) |
| defence under half its target while buildings die | 0.33 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.45 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 17.98 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.74 | - | - | n/a |
| air kills worth less than the plane | 0.85 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.12 | - | 0.00 | n/a |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.89 | -1.48 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.06 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.81 | - | worse, within noise (79% of resamples) |
| army share (neg) | 0.61 | 0.40 | - | ok |
| share of the game stalled on energy | 0.39 | 0.31 | - | worse, within noise (72% of resamples) |
| share of the first 4 minutes stalled on energy | 0.19 | 0.12 | - | worse, within noise (72% of resamples) |
| share of the game stalled on metal | 0.32 | 0.20 | - | FAIL (worse than release, 92% of resamples) |
| -log income at 20 | -3.31 | -3.99 | - | worse, within noise (88% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 5.93 | 19.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.42 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.16 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.45 | -5.18 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 791.03 | 424.70 | 0.00 | worse, within noise (49% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 18 games (18 of our seats, 18 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
