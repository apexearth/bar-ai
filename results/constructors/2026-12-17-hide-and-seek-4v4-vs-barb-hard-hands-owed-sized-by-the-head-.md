<!-- meta {"date": "2026-12-17", "topic": "constructors", "title": "Hide and Seek 4v4 vs BARb hard: hands owed sized by the head of the plan", "games": 4, "W": 0, "L": 0, "w": 2, "l": 2, "inc20": 1.14, "verdict": "no change in team games: extractors held at minute 8 22 vs 26, team extractors at 12 min 28.5 vs 29, income at 12 min 85 vs 84 (4 games each, noise)"} -->
# Hide and Seek 4v4 vs BARb hard: hands owed sized by the head of the plan

- **Date:** 2026-12-17
- **Topic:** constructors
- **Purpose:** Does sizing hands by the head of the plan speed the team's extractor claim (his 12-16 online games: 3-8 extractors at minute 8)? Same scripts as the six-map 1v1 batches, old DLL; compared with hsA-n (4 games before it).
- **Result:** 4 games: won 0, lost 0, timeouts ahead 2, behind 2; income at 20 min x1.14 ours/theirs
- **Verdict:** no change in team games: extractors held at minute 8 22 vs 26, team extractors at 12 min 28.5 vs 29, income at 12 min 85 vs 84 (4 games each, noise)
- **Game build tested:** test-32189-2da8472 (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `e82b1d5846+a6adb9bf38ee` (4 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Hide and Seek 2.2.3
- **Sides:** Legion/Cortex; **bonus:** 0; **time cap:** 14 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Hide and Seek 2.2.3 --minutes 14 --handicap 0 --speed 20 --sides Armada,Armada --per-side 4 --sides Legion,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.86 | ?, e82b1d5846+a6adb9bf38ee | `matches/20261217-120257-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.27 | ?, e82b1d5846+a6adb9bf38ee | `matches/20261217-120535-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x2.10 | ?, e82b1d5846+a6adb9bf38ee | `matches/20261217-120811-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.73 | ?, e82b1d5846+a6adb9bf38ee | `matches/20261217-121047-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 0.38 | 0.02 | - | ok |
| t2->4th moho (min) | 0.38 | 0.02 | 3.00 | ok |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -18.23 | -17.63 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 11.00 | - | 0.00 | n/a |
| oldest plant order min | 1.81 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.28 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.12 | 4.81 | - | ok |
| mex lost to ticks by 10 min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 1.00 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 1.00 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 149.33 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 1.94 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 174.38 | - | ok |
| radars and ground guns standing by minute 2 | 0.06 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -63.75 | -325.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.38 | 1.75 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 7.19 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 37.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.19 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.11 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.06 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.70 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.50 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 1.00 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | - | 0.56 | - | n/a |
| raider repeat kills /10min | 2.07 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.12 | -5.52 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.48 | - | - | n/a |
| lost per killed | 1.23 | 1.91 | - | ok |
| reclaimed / killed (neg) | -0.12 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.58 | 0.67 | - | ok |
| army joins fights late | 0.21 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 56.34 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.02 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.69 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.31 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | 0.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | - | 0.19 | 0.00 | n/a |
| half-built frames left with nobody building | 0.25 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.02 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | 0.13 | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.81 | 0.92 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 2.20 | 1.66 | - | ok |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.30 | 0.26 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.27 | 0.30 | 0.00 | ok, short of aim |
| army off the line | 0.30 | 0.39 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.50 | 9.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 66.98 | 109.08 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -4.25 | - | ok |
| army when the advanced lab starts (neg) | -1230.00 | -225.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.82 | -10.26 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.62 | 1.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.06 | 0.00 | worse, within noise (84% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.32 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.50 | 0.12 | 0.00 | ok, short of aim |
| minutes without a converter | 0.05 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 30.84 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | - | 1.00 | - | n/a |
| air kills worth less than the plane | - | 1.00 | - | n/a |
| strike wing size at first contact (neg) | - | -1.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.00 | 0.00 | n/a |
| ground given up share | 0.05 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.25 | -1.12 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.83 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.78 | 0.75 | - | ok |
| share of the game stalled on energy | 0.32 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.14 | 0.07 | - | worse, within noise (58% of resamples) |
| share of the game stalled on metal | 0.32 | 0.39 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.19 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.52 | 0.46 | - | ok |
| their basic towers killed /10min (neg) | -0.97 | -2.50 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.49 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 4 games (16 of our seats, 16 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
