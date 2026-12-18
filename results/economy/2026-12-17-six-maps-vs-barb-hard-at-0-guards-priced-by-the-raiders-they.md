<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs BARb hard at +0: guards priced by the raiders they kill (reverted)", "games": 18, "W": 3, "L": 4, "w": 7, "l": 4, "inc20": 1.19, "verdict": "reverted: inert -- tower metal by minute 10 871 -> 691; 10/18 ahead vs 13/18 for 62afce94"} -->
# Six maps vs BARb hard at +0: guards priced by the raiders they kill (reverted)

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** An extractor guard's gain also counts the raiders it kills: the raid rate at the slot times the raid wave times the share of the wave this gun adds to the guns there.
- **Result:** 18 games: won 3, lost 4, timeouts ahead 7, behind 4; income at 20 min x1.19 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `a9eb5fc167+f5ef02d124bf` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.73 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-012626-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Great Divide V1 | Cortex | None | 0 | L | 35.0 | x0.74 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-014846-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Great Divide V1 | Legion | None | 0 | l | 35.0 | x0.83 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-015118-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Great Divide V1 | Armada | None | 0 | L | 17.1 | - | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-015358-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 30.0 | x0.43 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-015523-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | w | 30.0 | x1.36 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-015737-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | l | 30.0 | x0.69 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-020004-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | L | 28.62 | x0.27 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-020220-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | L | 22.26 | x0.26 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-020422-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x1.56 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-020603-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x3.56 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-012824-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.76 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-013022-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | W | 12.8 | - | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-013218-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x3.40 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-013325-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x2.45 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-013539-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 35.0 | x2.35 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-013750-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | W | 32.67 | x1.61 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-014223-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 24.81 | x3.78 | ?, a9eb5fc167+f5ef02d124bf | `matches/20261218-014611-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.52 | 10.04 | - | ok |
| t2->4th moho (min) | 6.48 | 10.04 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -23.17 | -32.19 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.35 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 3.12 | - | - | n/a |
| no t2 by minute 20 | 0.06 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.81 | 0.00 | - | worse, within noise (75% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| commander lost anywhere | 0.22 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| commander about-turns, minutes 0-10 | 5.67 | 2.78 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 1.33 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| extractors with no turret reaching them | 0.58 | 0.40 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.67 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 352.41 | - | - | n/a |
| second advanced plant framed before the first stood | 0.11 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.44 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 38.33 | 130.83 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 0.56 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -91.67 | -502.78 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 5.33 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 258.06 | 153.89 | - | worse, within noise (78% of resamples) |
| extractors short of the opponent at minute 5 | 1.33 | 0.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.33 | 0.00 | - | worse, within noise (72% of resamples) |
| walkers called back before reaching their site by minute 15 | 22.89 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.50 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.39 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -5.10 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -6.10 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 5.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 3.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.38 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.22 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.41 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.31 | 0.44 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 222.81 | - | - | n/a |
| economy metal with no gun reaching it | 0.55 | 0.38 | - | FAIL (worse than release, 91% of resamples) |
| gun metal guarding less than its cost | 0.42 | 0.53 | - | ok |
| raider repeat kills /10min | 9.93 | 4.70 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.69 | -11.72 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.01 | - | - | n/a |
| lost per killed | 1.61 | 1.00 | - | worse, within noise (82% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.09 | - | ok |
| bare-hands minutes | 0.11 | 0.11 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.31 | - | ok |
| army joins fights late | 0.23 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 101.29 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.42 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.71 | - | - | n/a |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.91 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.17 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.28 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.44 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.08 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.16 | 0.22 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.75 | 0.48 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.04 | 3.71 | - | worse, within noise (66% of resamples) |
| advanced constructor elections to repair or reclaim | 0.71 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.13 | - | ok |
| minutes without a land lab | 0.28 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.83 | 14.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 79.75 | 99.45 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -5.83 | - | worse, within noise (72% of resamples) |
| army when the advanced lab starts (neg) | -1305.00 | -2300.00 | - | worse, within noise (85% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.89 | -13.00 | - | FAIL (worse than release, 98% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.39 | 3.39 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.11 | 0.05 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes at 200+ metal income with no gantry | 1.78 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| advanced plants standing before the first gantry | 1.82 | 1.06 | - | worse, within noise (87% of resamples) |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.11 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.52 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.16 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.66 | - | - | n/a |
| air kills worth less than the plane | 0.71 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.13 | - | 0.00 | n/a |
| ground given up share | 0.23 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.19 | -1.57 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.11 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.68 | - | ok |
| army share (neg) | 0.51 | 0.36 | - | ok |
| share of the game stalled on energy | 0.39 | 0.40 | - | ok |
| share of the first 4 minutes stalled on energy | 0.12 | 0.08 | - | ok |
| share of the game stalled on metal | 0.32 | 0.30 | - | ok |
| -log income at 20 | -3.95 | -3.86 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 8.60 | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.71 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.51 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.19 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.51 | 0.49 | - | ok |
| enemy buildings on our half, min 5-20 | 1.99 | 1.85 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.16 | -4.14 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 588.24 | 763.02 | 0.00 | ok, short of aim |
| games won or ahead | 0.61 | 0.50 | - | ok |

Contract: **FAIL (29)** over 18 games (18 of our seats, 18 release seats); 32 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
