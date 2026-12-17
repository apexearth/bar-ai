<!-- meta {"date": "2026-12-17", "topic": "constructors", "title": "Hide and Seek 4v4 vs BARb hard: old sightings dropped from the reach test (DLL) vs the old DLL", "games": 8, "W": 0, "L": 0, "w": 5, "l": 3, "inc20": 1.1, "verdict": "No difference. Refusals for reach 485-2850 per game with the change, 1022-2049 without; extractors held at minute 8 (our 4 seats) mean 21 vs 26, income at 12 min 88 vs 84. Against BARb the reach refusals come from raiders really in sight; the change is parked, not shipped, until it can be read against human opponents."} -->
# Hide and Seek 4v4 vs BARb hard: old sightings dropped from the reach test (DLL) vs the old DLL

- **Date:** 2026-12-17
- **Topic:** constructors
- **Purpose:** His online team game on Hide and Seek: constructors refused open extractor spots as in enemy reach (452 refusals in one seat). The reach test held a mover at its last sighting until we saw that tile again (up to 15 min). The DLL change drops a mover out of sight once its reach covers under half the ground it could have moved over. Same scripts both lanes; only the DLL differs.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 5, behind 3; income at 20 min x1.10 ours/theirs
- **Verdict:** No difference. Refusals for reach 485-2850 per game with the change, 1022-2049 without; extractors held at minute 8 (our 4 seats) mean 21 vs 26, income at 12 min 88 vs 84. Against BARb the reach refusals come from raiders really in sight; the change is parked, not shipped, until it can be read against human opponents.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `e82b1d5846+fba5ec66904a` (4 games); Apexunlock-lane-unlock-standard = `e82b1d5846+fba5ec66904a` (4 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Hide and Seek 2.2.3
- **Sides:** Legion/Cortex; **bonus:** 0; **time cap:** 14 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Hide and Seek 2.2.3 --minutes 14 --handicap 0 --speed 20 --sides Armada,Armada --per-side 4 --sides Legion,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.54 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-095334-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.23 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-095630-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.28 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-095935-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.02 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-100234-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.97 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-095354-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.83 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-095643-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.62 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-095957-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.74 | ?, e82b1d5846+fba5ec66904a | `matches/20261217-100256-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.18 | - | - | n/a |
| t2->4th moho (min) | 1.44 | - | 3.00 | n/a |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -14.56 | -18.43 | - | worse, within noise (48% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | - | 0.00 | n/a |
| lone t2 con minutes | 0.00 | - | 0.00 | n/a |
| base lost /covered min | 10.00 | - | 0.00 | n/a |
| oldest plant order min | 1.44 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.06 | 0.19 | 0.00 | ok, short of aim |
| com minutes on their half | 0.47 | 0.00 | - | ok |
| com lost on their half | 0.03 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.03 | 0.00 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.72 | 4.12 | - | ok |
| mex lost to ticks by 10 min | 0.16 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 1.00 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 1.00 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 164.45 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 2.16 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 200.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.16 | 0.44 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -79.69 | -302.19 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.50 | 1.66 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 7.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 32.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.19 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.03 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.06 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.03 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.69 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.57 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 1.00 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | - | 0.58 | - | n/a |
| raider repeat kills /10min | 2.51 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.14 | -5.57 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 0.53 | - | - | n/a |
| lost per killed | 1.79 | 1.23 | - | worse, within noise (90% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.19 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.51 | 0.58 | - | ok |
| army joins fights late | 0.21 | 0.18 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 55.85 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.02 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.03 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.18 | 0.05 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.03 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | 0.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | - | 0.15 | 0.00 | n/a |
| half-built frames left with nobody building | 0.06 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.03 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | 0.01 | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.81 | 0.82 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 1.97 | 1.69 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.34 | 0.23 | 0.00 | worse, within noise (58% of resamples) |
| costly building metal lost with the army away | 0.31 | 0.18 | 0.00 | worse, within noise (75% of resamples) |
| army off the line | 0.25 | 0.32 | - | ok |
| minutes without a land lab | 0.11 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.19 | 11.47 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 66.47 | 102.52 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.03 | -4.12 | - | ok |
| army when the advanced lab starts (neg) | -1040.00 | -1352.50 | - | worse, within noise (68% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.56 | -10.84 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.50 | 1.12 | 0.00 | worse, within noise (89% of resamples) |
| share of started buildings dropped | 0.09 | 0.05 | 0.00 | worse, within noise (72% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.28 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.29 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 34.04 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| ground given up share | 0.06 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.44 | -1.13 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.82 | - | worse, within noise (89% of resamples) |
| army share (neg) | 0.77 | 0.74 | - | ok |
| share of the game stalled on energy | 0.26 | 0.47 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.11 | - | ok |
| share of the game stalled on metal | 0.26 | 0.44 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.03 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.54 | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.53 | 0.46 | - | ok |
| their basic towers killed /10min (neg) | -0.96 | -2.53 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.49 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (17)** over 8 games (32 of our seats, 32 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
