<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Line worth by reach and body (LineWorth in LineCpm) + commander on the lab frame, vs BARb hard, Red Comet +0", "games": 10, "W": 0, "L": 2, "w": 0, "l": 8, "inc20": 0.23, "verdict": "Worse: lab started at minute 5.4-9.0 (was 10-14), extractors at 20 8.0 vs 23.4, income x0.26, 2 lost. T2 combat metal by 20 1,162 (BARb 3,476): the early lab took the economy and gave little army. The lift prices the whole army flow at T2 quality from the moment the lab stands."} -->
# Line worth by reach and body (LineWorth in LineCpm) + commander on the lab frame, vs BARb hard, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** LineCpm values a plant's line by the stats fit of metal killed per metal lost (reach past the field's ground line over 4.3 s of its speed, health per body ^0.2) instead of catalog power per metal; with apex_com_t2frame=1.
- **Result:** 10 games: won 0, lost 2, timeouts ahead 0, behind 8; income at 20 min x0.23 ours/theirs
- **Verdict:** Worse: lab started at minute 5.4-9.0 (was 10-14), extractors at 20 8.0 vs 23.4, income x0.26, 2 lost. T2 combat metal by 20 1,162 (BARb 3,476): the early lab took the economy and gave little army. The lift prices the whole army flow at T2 quality from the moment the lab stands.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `7573e8fcc0+4ae6121b8e6a` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada --ai-option apex_com_t2frame=1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.29 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-022503-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.12 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-022644-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.33 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-022821-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.20 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-022957-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.30 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-023135-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.27 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-023315-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.09 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-023455-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | L | 9.25 | - | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-023633-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.54 | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-023731-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | L | 15.47 | - | 7573e8fcc0+4ae6121b8e6a, ? | `matches/20261217-023909-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 6.07 | 4.08 | - | worse, within noise (78% of resamples) |
| t2->4th moho (min) | 10.06 | 4.08 | 3.00 | FAIL (worse than release, 100% of resamples) |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -15.77 | -36.42 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 4.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| base lost /covered min | 3.57 | - | 0.00 | n/a |
| oldest plant order min | 4.10 | - | - | n/a |
| no t2 by minute 20 | 0.12 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.45 | 0.00 | - | ok |
| com lost on their half | 0.10 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander lost anywhere | 0.20 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| commander about-turns, minutes 0-10 | 4.20 | 4.20 | - | ok |
| mex lost to ticks by 10 min | 3.10 | 0.20 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractors with no turret reaching them | 0.17 | 0.09 | - | ok |
| outlying extractors with no turret | 0.44 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 124.47 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.20 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.90 | 3.20 | - | FAIL (worse than release, 91% of resamples) |
| metal in ground guns at home by minute 5 | 416.50 | 272.00 | - | FAIL (worse than release, 98% of resamples) |
| radars and ground guns standing by minute 2 | 1.20 | 0.90 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -115.50 | -239.00 | - | worse, within noise (82% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.40 | 0.30 | 0.00 | FAIL (worse than release, 93% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.00 | - | FAIL (worse than release, 93% of resamples) |
| walkers called back before reaching their site by minute 15 | 28.60 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.18 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.10 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.30 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.30 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.58 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.50 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.12 | 0.62 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 233.80 | - | - | n/a |
| economy metal with no gun reaching it | 0.23 | 0.03 | - | FAIL (worse than release, 96% of resamples) |
| gun metal guarding less than its cost | 0.40 | 0.61 | - | ok |
| raider repeat kills /10min | 5.39 | 1.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.41 | -8.70 | - | worse, within noise (88% of resamples) |
| their army / ours, 8-12 min | 0.75 | - | - | n/a |
| lost per killed | 2.91 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.36 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.47 | 0.29 | - | worse, within noise (78% of resamples) |
| army joins fights late | 0.19 | 0.18 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 46.45 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.67 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.79 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.40 | 0.06 | 0.00 | worse, within noise (72% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.15 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.74 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.11 | 0.00 | worse, within noise (64% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.50 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.09 | 0.71 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.67 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.03 | 0.00 | worse, within noise (52% of resamples) |
| costly building metal lost with the army away | 0.12 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.00 | 11.40 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.21 | 113.58 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.30 | -6.40 | - | FAIL (worse than release, 98% of resamples) |
| army when the advanced lab starts (neg) | -660.00 | -3015.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.59 | -11.37 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.70 | 1.10 | 0.00 | FAIL (worse than release, 92% of resamples) |
| share of started buildings dropped | 0.10 | 0.04 | 0.00 | worse, within noise (81% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.12 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.24 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.20 | - | 0.00 | n/a |
| wiped bomber runs | 0.17 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.73 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.56 | - | - | n/a |
| air kills worth less than the plane | 0.88 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.03 | - | 0.00 | n/a |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.01 | -1.54 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.69 | - | ok |
| army share (neg) | 0.55 | 0.37 | - | ok |
| share of the game stalled on energy | 0.56 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.20 | 0.09 | - | FAIL (worse than release, 92% of resamples) |
| share of the game stalled on metal | 0.52 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -3.16 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.00 | -6.24 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.38 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 757.50 | 391.67 | 0.00 | worse, within noise (60% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (32)** over 10 games (10 of our seats, 10 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
