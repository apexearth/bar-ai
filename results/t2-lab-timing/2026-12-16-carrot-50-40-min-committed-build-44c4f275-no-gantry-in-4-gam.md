<!-- meta {"date": "2026-12-16", "topic": "t2-lab-timing", "title": "Carrot +50 40 min, committed build (44c4f275): no gantry in 4 games", "games": 4, "W": 0, "L": 0, "w": 4, "l": 0, "inc20": 1.58, "verdict": "4 timeouts; no gantry in any game (22-24 minutes at 200+ m/s without one); metal spilled 21-36%; 4-8 fusions; income at 20 261 vs 168."} -->
# Carrot +50 40 min, committed build (44c4f275): no gantry in 4 games

- **Date:** 2026-12-16
- **Topic:** t2-lab-timing
- **Purpose:** Baseline for his 12-16 watch (Carrot, Legion, both +50: no gantry at minute 40, 800 m/s spilled). 3 Legion + 1 Armada.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 4, behind 0; income at 20 min x1.58 ours/theirs
- **Verdict:** 4 timeouts; no gantry in any game (22-24 minutes at 200+ m/s without one); metal spilled 21-36%; 4-8 fusions; income at 20 261 vs 168.
- **Game build tested:** test-32189-2da8472 (4 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexbeta-lane-beta-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexbeta-lane-beta-standard = `44c4f27531+16eae5016402` (4 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Legion; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexbeta:lane-beta:standard --b BARb:stable:hard --map Carrot Mountains v2.0 --minutes 40 --handicap 50 --speed 20 --sides Legion,Legion --write-dir matches/_engine-b0a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Legion | None | 0 | w | 40.0 | x0.96 | 44c4f27531+16eae5016402, ? | `matches/20261217-042347-Apexbeta-lane-beta-standard_vs_BARb-stable-hard` |
| 1 | Carrot Mountains v2.0 | Legion | None | 0 | w | 40.0 | x2.06 | 44c4f27531+16eae5016402, ? | `matches/20261217-042351-Apexbeta-lane-beta-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Legion | None | 0 | w | 40.0 | x1.97 | 44c4f27531+16eae5016402, ? | `matches/20261217-042355-Apexbeta-lane-beta-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | w | 40.0 | x1.62 | 44c4f27531+16eae5016402, ? | `matches/20261217-042400-Apexbeta-lane-beta-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 6.24 | 24.00 | - | ok |
| t2->4th moho (min) | 8.53 | 24.00 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | - | 0.00 | n/a |
| -income at T2 start | -53.36 | -42.30 | - | ok |
| adv plant frame x | 4.52 | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 381.13 | - | 0.00 | n/a |
| oldest plant order min | 2.08 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 3.50 | 2.75 | - | ok |
| mex lost to ticks by 10 min | 1.75 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| extractors with no turret reaching them | 0.85 | 0.79 | - | ok |
| outlying extractors with no turret | 0.87 | 0.79 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.29 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| mean metal banked, minutes 2 to 15 | 775.54 | - | - | n/a |
| second advanced plant framed before the first stood | 0.25 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.75 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 63.75 | 0.00 | - | worse, within noise (69% of resamples) |
| radars and ground guns standing by minute 2 | 0.25 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -62.50 | -567.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.00 | 0.25 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 108.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 10.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 4.75 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 2.89 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.51 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 1.00 | 0.00 | - | worse, within noise (66% of resamples) |
| constructors owed an escort that hold one (neg) | -0.32 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.25 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 99.06 | - | - | n/a |
| economy metal with no gun reaching it | 0.80 | 0.76 | - | ok |
| gun metal guarding less than its cost | 0.57 | 0.56 | - | ok |
| raider repeat kills /10min | 18.94 | 5.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.44 | -22.76 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.46 | - | - | n/a |
| lost per killed | 1.69 | 0.97 | - | worse, within noise (68% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.03 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.09 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.32 | 0.24 | - | FAIL (worse than release, 93% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 68.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 9.92 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.03 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| armed units priced with no power | 1.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.91 | - | - | n/a |
| building metal killed beside an idle escort | 0.06 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 7.44 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.97 | 0.91 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.16 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.65 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 5.34 | 7.61 | - | ok |
| advanced constructor elections to repair or reclaim | 0.30 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.30 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.47 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.00 | 36.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 75.32 | 78.94 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.25 | -5.00 | - | worse, within noise (66% of resamples) |
| army when the advanced lab starts (neg) | -3545.00 | -7410.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.42 | -12.78 | - | worse, within noise (66% of resamples) |
| own extractors reclaimed | 3.25 | - | 0.00 | n/a |
| frames left unfinished to decay | 13.50 | 3.75 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.02 | 0.02 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 23.00 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced plants standing before the first gantry | 2.50 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.17 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.07 | - | 0.00 | n/a |
| wiped bomber runs | 0.55 | - | 0.00 | n/a |
| runs turned back | 0.75 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 4.73 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.51 | - | - | n/a |
| air kills worth less than the plane | 0.44 | - | - | n/a |
| strike wing size at first contact (neg) | -4.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.32 | - | 0.00 | n/a |
| ground given up share | 0.24 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.76 | -2.33 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.25 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 40.00 | 38.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.81 | 0.54 | - | ok |
| army share (neg) | 0.60 | 0.54 | - | ok |
| share of the game stalled on energy | 0.15 | 0.30 | - | ok |
| share of the first 4 minutes stalled on energy | 0.16 | 0.10 | - | worse, within noise (55% of resamples) |
| share of the game stalled on metal | 0.05 | 0.00 | - | ok |
| -log income at 20 | -5.56 | -5.11 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 5.14 | 23.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 2.88 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.88 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.75 | -7.04 | - | worse, within noise (68% of resamples) |
| largest unit type, share of army metal | 0.12 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (24)** over 4 games (4 of our seats, 4 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
