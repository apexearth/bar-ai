<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs BARb hard at +0: ground defence back under the share pull (reverted)", "games": 18, "W": 3, "L": 4, "w": 6, "l": 5, "inc20": 0.9, "verdict": "reverted: 9/18 ahead vs 12/18 for a283f17d, income at 20 x0.90 vs x1.39; extractors at minute 8 down on all six maps (Carrot 16.3 -> 10.7); defence share only 0.12 -> 0.15"} -->
# Six maps vs BARb hard at +0: ground defence back under the share pull (reverted)

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** Ground defence put back under the planner's share pull (PnLossPriced true for anti-air only); defence held 0.12 of spend against a 0.21 share.
- **Result:** 18 games: won 3, lost 4, timeouts ahead 6, behind 5; income at 20 min x0.90 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `a283f17dd1+1d25248966e5` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 23.86 | x4.07 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-210234-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Great Divide V1 | Cortex | None | 0 | L | 16.33 | - | ?, a283f17dd1+1d25248966e5 | `matches/20261217-212456-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Great Divide V1 | Legion | None | 0 | l | 35.0 | x0.57 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-212615-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Great Divide V1 | Armada | None | 0 | L | 24.93 | x0.41 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-212856-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 30.0 | x0.61 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-213045-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 13.47 | - | ?, a283f17dd1+1d25248966e5 | `matches/20261217-213255-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | L | 15.79 | - | ?, a283f17dd1+1d25248966e5 | `matches/20261217-213408-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | L | 24.39 | x0.21 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-213522-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | w | 30.0 | x0.88 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-213707-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | l | 30.0 | x0.32 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-213918-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x0.82 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-210429-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.52 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-210619-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.04 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-210813-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.40 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-211025-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x1.32 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-211240-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 24.4 | x3.20 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-211449-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.33 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-211721-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | w | 35.0 | x0.83 | ?, a283f17dd1+1d25248966e5 | `matches/20261217-212056-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.69 | 9.75 | - | ok |
| t2->4th moho (min) | 4.83 | 9.75 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -29.45 | -34.17 | - | worse, within noise (68% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 32.36 | - | 0.00 | n/a |
| oldest plant order min | 2.13 | - | - | n/a |
| no t2 by minute 20 | 0.60 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.78 | 0.00 | - | worse, within noise (82% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| commander about-turns, minutes 0-10 | 5.72 | 3.94 | - | worse, within noise (87% of resamples) |
| mex lost to ticks by 10 min | 1.72 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.55 | 0.41 | - | worse, within noise (80% of resamples) |
| outlying extractors with no turret | 0.68 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 264.64 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 2.06 | 1.33 | - | ok |
| metal in ground guns at home by minute 5 | 211.67 | 116.94 | - | worse, within noise (85% of resamples) |
| radars and ground guns standing by minute 2 | 1.39 | 0.44 | 0.00 | worse, within noise (89% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -94.72 | -467.78 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 4.00 | 2.00 | 0.00 | worse, within noise (73% of resamples) |
| minutes 4-12 with nothing raiding | 6.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 153.33 | 102.50 | - | worse, within noise (54% of resamples) |
| extractors short of the opponent at minute 5 | 1.83 | 0.33 | 0.00 | worse, within noise (82% of resamples) |
| extractor trips dropped by minute 5 | 1.67 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| walkers called back before reaching their site by minute 15 | 21.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.97 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.56 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.89 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.33 | 0.00 | - | worse, within noise (85% of resamples) |
| nano turrets started beside two open nano frames | 0.72 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.87 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.19 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.39 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.40 | 0.13 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 178.80 | - | - | n/a |
| economy metal with no gun reaching it | 0.42 | 0.37 | - | ok |
| gun metal guarding less than its cost | 0.35 | 0.54 | - | ok |
| raider repeat kills /10min | 10.44 | 3.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.83 | -12.47 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.66 | - | - | n/a |
| lost per killed | 2.06 | 0.93 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.37 | -0.11 | - | ok |
| bare-hands minutes | 0.56 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.31 | - | worse, within noise (78% of resamples) |
| army joins fights late | 0.26 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 218.51 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.73 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.67 | - | - | n/a |
| building metal killed beside an idle escort | 0.23 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.14 | 0.22 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.60 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.18 | 0.07 | 0.00 | worse, within noise (56% of resamples) |
| half-built frames left with nobody building | 0.33 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.10 | 0.04 | 0.00 | worse, within noise (44% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.18 | - | worse, within noise (53% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.57 | 3.07 | - | worse, within noise (72% of resamples) |
| advanced constructor elections to repair or reclaim | 0.62 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.14 | - | ok |
| minutes without a land lab | 0.04 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.39 | 18.39 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 81.23 | 85.04 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.11 | -5.61 | - | FAIL (worse than release, 96% of resamples) |
| army when the advanced lab starts (neg) | -1430.00 | -3060.00 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -14.42 | -14.22 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.17 | 1.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.10 | 0.04 | 0.00 | FAIL (worse than release, 90% of resamples) |
| minutes at 200+ metal income with no gantry | 0.78 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.57 | 1.00 | - | worse, within noise (56% of resamples) |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.53 | - | 0.00 | n/a |
| wiped bomber runs | 0.31 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 18.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.60 | - | - | n/a |
| air kills worth less than the plane | 0.71 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.04 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.82 | -1.56 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.73 | - | ok |
| army share (neg) | 0.62 | 0.39 | - | ok |
| share of the game stalled on energy | 0.32 | 0.36 | - | ok |
| share of the first 4 minutes stalled on energy | 0.23 | 0.11 | - | FAIL (worse than release, 92% of resamples) |
| share of the game stalled on metal | 0.23 | 0.26 | - | ok |
| -log income at 20 | -3.95 | -3.98 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 13.58 | 19.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.33 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.42 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.15 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 99% of resamples) |
| enemy buildings on our half, min 5-20 | 2.07 | 1.10 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.22 | -5.89 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 461.52 | 516.96 | 0.00 | ok, short of aim |
| games won or ahead | 0.28 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 18 games (18 of our seats, 18 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
