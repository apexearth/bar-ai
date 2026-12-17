<!-- meta {"date": "2026-12-17", "topic": "army", "title": "Hide and Seek 4v4 vs BARb hard: threat read per seat (enemy nearest our own home), not pooled across the team", "games": 4, "W": 0, "L": 0, "w": 1, "l": 3, "inc20": 0.88, "verdict": "inert: mult above 1 in 2-6 of ~100 readings a game; lost metal 17.4k vs 13.4k mean and income at 12 min 76 vs 84, both inside 4-game noise; BARb does not rush one seat, so this test cannot show the case it was built for"} -->
# Hide and Seek 4v4 vs BARb hard: threat read per seat (enemy nearest our own home), not pooled across the team

- **Date:** 2026-12-17
- **Topic:** army
- **Purpose:** His 12-16 online game: t7 lost its commander to 39 units at minute 9 while the team-pooled threat ratio read 0.99. Each seat now counts only enemy units nearer its own home than any teammate's. Inert in 1v1. Compared with hsA-n (same scripts without it, 4 games).
- **Result:** 4 games: won 0, lost 0, timeouts ahead 1, behind 3; income at 20 min x0.88 ours/theirs
- **Verdict:** inert: mult above 1 in 2-6 of ~100 readings a game; lost metal 17.4k vs 13.4k mean and income at 12 min 76 vs 84, both inside 4-game noise; BARb does not rush one seat, so this test cannot show the case it was built for
- **Game build tested:** test-32189-2da8472 (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `e82b1d5846+a3f48260aaf7` (4 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Hide and Seek 2.2.3
- **Sides:** Legion/Cortex; **bonus:** 0; **time cap:** 14 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Hide and Seek 2.2.3 --minutes 14 --handicap 0 --speed 20 --sides Armada,Armada --per-side 4 --sides Legion,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | w | 14.0 | x1.61 | ?, e82b1d5846+a3f48260aaf7 | `matches/20261217-101016-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.65 | ?, e82b1d5846+a3f48260aaf7 | `matches/20261217-101321-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.98 | ?, e82b1d5846+a3f48260aaf7 | `matches/20261217-101623-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Hide and Seek 2.2.3 | Legion/Cortex | None | 0 | l | 14.0 | x0.58 | ?, e82b1d5846+a3f48260aaf7 | `matches/20261217-101933-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 0.48 | - | - | n/a |
| t2->4th moho (min) | 0.48 | - | 3.00 | n/a |
| lab-job leaves/job | 0.25 | - | 0.00 | n/a |
| -income at T2 start | -21.04 | -12.88 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | - | 0.00 | n/a |
| lone t2 con minutes | 0.00 | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.61 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.62 | 0.12 | 0.00 | ok, short of aim |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.62 | 4.12 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 0.31 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 1.00 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 1.00 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 219.21 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 2.12 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 191.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -66.88 | -321.88 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.94 | 1.12 | 0.00 | worse, within noise (85% of resamples) |
| extractor trips dropped by minute 5 | 7.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 35.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.10 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.12 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.11 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| basic plants framed by minute 6 | 1.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.76 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.06 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.53 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 1.00 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | - | 0.52 | - | n/a |
| raider repeat kills /10min | 2.22 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.66 | -5.05 | - | worse, within noise (66% of resamples) |
| their army / ours, 8-12 min | 0.61 | - | - | n/a |
| lost per killed | 1.90 | 0.95 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.11 | - | ok |
| bare-hands minutes | 0.50 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.11 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.60 | - | ok |
| army joins fights late | 0.20 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 57.64 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.66 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.41 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.10 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | - | 0.18 | 0.00 | n/a |
| half-built frames left with nobody building | 0.31 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | 0.06 | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.80 | 0.78 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 2.59 | 1.49 | - | worse, within noise (58% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.27 | 0.48 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.24 | 0.46 | 0.00 | ok, short of aim |
| army off the line | 0.25 | 0.33 | - | ok |
| minutes without a land lab | 0.10 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.12 | 9.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 75.71 | 121.38 | - | ok |
| basic extractors standing at minute 4 (neg) | -2.88 | -4.31 | - | FAIL (worse than release, 94% of resamples) |
| army when the advanced lab starts (neg) | -1330.00 | -300.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.68 | -11.40 | - | FAIL (worse than release, 91% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.31 | 1.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.14 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.33 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.88 | 0.12 | 0.00 | worse, within noise (66% of resamples) |
| minutes without a converter | 0.15 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 38.68 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| log peak cons per income | -0.58 | -1.14 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.06 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.77 | - | worse, within noise (63% of resamples) |
| army share (neg) | 0.72 | 0.74 | - | ok |
| share of the game stalled on energy | 0.29 | 0.40 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.09 | - | ok |
| share of the game stalled on metal | 0.29 | 0.36 | - | ok |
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
| large sites open, seconds of income | 3.89 | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.47 | - | ok |
| their basic towers killed /10min (neg) | -0.82 | -1.98 | - | FAIL (worse than release, 93% of resamples) |
| largest unit type, share of army metal | 0.29 | 0.48 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (20)** over 4 games (16 of our seats, 16 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
