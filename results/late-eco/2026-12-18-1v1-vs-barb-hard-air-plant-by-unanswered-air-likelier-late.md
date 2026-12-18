<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "1v1 vs BARb hard: air plant by unanswered air, likelier late", "games": 8, "W": 3, "L": 2, "w": 1, "l": 2, "inc20": 0.9, "verdict": "W3 L2 T3 (old W8 L6 T10); income ratio median 0.98 (old arms 1.21, 2.38, 1.89); Supreme Isthmus Armada seat at 48 m/s at minute 20, as in the old arms (construction ships sent to land sites)"} -->
# 1v1 vs BARb hard: air plant by unanswered air, likelier late

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Same change in long 1v1s on four maps, against the 24 old-code games (eo, go, ho)
- **Result:** 8 games: won 3, lost 2, timeouts ahead 1, behind 2; income at 20 min x0.90 ours/theirs
- **Verdict:** W3 L2 T3 (old W8 L6 T10); income ratio median 0.98 (old arms 1.21, 2.38, 1.89); Supreme Isthmus Armada seat at 48 m/s at minute 20, as in the old arms (construction ships sent to land sites)
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `9ddeadd3ed+5d2cf2a72f08` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 27.88 | x0.12 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-155517-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Armada | None | 0 | W | 28.38 | x3.08 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-155846-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 40.0 | x0.71 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-160257-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | W | 36.43 | x1.78 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-160840-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 36.04 | x0.81 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-161441-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 31.61 | x3.96 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-162054-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 40.0 | x1.16 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-162637-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 40.0 | x0.24 | 9ddeadd3ed+5d2cf2a72f08, ? | `matches/20261218-163250-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.43 | 24.43 | - | ok |
| t2->4th moho (min) | 4.51 | 24.43 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -59.22 | -53.81 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 33.91 | - | 0.00 | n/a |
| oldest plant order min | 2.97 | - | - | n/a |
| no t2 by minute 20 | 0.12 | 0.00 | - | worse, within noise (64% of resamples) |
| frozen minutes | 2.25 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| com minutes on their half | 0.12 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| commander about-turns, minutes 0-10 | 4.12 | 4.62 | - | ok |
| mex lost to ticks by 10 min | 1.25 | 0.00 | 0.00 | worse, within noise (81% of resamples) |
| extractors with no turret reaching them | 0.58 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.61 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.04 | - | worse, within noise (73% of resamples) |
| mean metal banked, minutes 2 to 15 | 881.53 | - | - | n/a |
| second advanced plant framed before the first stood | 0.29 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.00 | 0.25 | 0.00 | ok |
| ground guns at home by minute 5 | 0.38 | 1.12 | - | ok |
| metal in ground guns at home by minute 5 | 33.12 | 97.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.38 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -91.88 | -260.62 | - | FAIL (worse than release, 91% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 6.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 3.25 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 277.50 | 585.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.12 | 0.88 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.62 | 0.00 | - | worse, within noise (66% of resamples) |
| walkers called back before reaching their site by minute 15 | 24.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.50 | 0.00 | - | worse, within noise (74% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.81 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -12.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -13.71 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 15.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 27.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.53 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.41 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 3.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.26 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.38 | 1.38 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 80.26 | - | - | n/a |
| economy metal with no gun reaching it | 0.40 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.44 | 0.44 | - | ok |
| raider repeat kills /10min | 14.86 | 5.93 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -6.68 | -14.44 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 1.07 | - | - | n/a |
| lost per killed | 1.47 | 0.97 | - | worse, within noise (69% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.04 | - | ok |
| bare-hands minutes | 4.50 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.37 | - | ok |
| army joins fights late | 0.30 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 68.79 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.77 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 6.99 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.39 | 0.04 | 0.00 | worse, within noise (73% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.06 | 0.00 | FAIL (worse than release, 96% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | 2.00 | 0.00 | worse, within noise (62% of resamples) |
| share of energy spilled after minute 10 | 0.29 | 0.13 | 0.00 | FAIL (worse than release, 91% of resamples) |
| wind and solars standing past minute 25 beside fusion | 79.90 | 23.56 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 12.40 | 3.67 | - | FAIL (worse than release, 99% of resamples) |
| minutes with fighters owed and no air plant | 13.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.62 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| building metal killed by long-range guns with no shield standing | 1415.00 | 2410.00 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 7.41 | 4.70 | - | worse, within noise (84% of resamples) |
| advanced constructor elections to repair or reclaim | 0.25 | - | - | n/a |
| buildings killed unanswered | 0.06 | 0.27 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.14 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.86 | 10.75 | - | worse, within noise (60% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 112.30 | 158.58 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -5.75 | - | ok |
| army when the advanced lab starts (neg) | -3100.00 | -4540.00 | - | worse, within noise (80% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.31 | -9.83 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 12.38 | 4.75 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.05 | 0.06 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 6.25 | 1.50 | 0.00 | worse, within noise (86% of resamples) |
| advanced plants standing before the first gantry | 2.57 | 1.38 | - | worse, within noise (88% of resamples) |
| defence under half its target while buildings die | 0.28 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 1.50 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.38 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 2.54 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.83 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 1.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.65 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.40 | 0.62 | - | ok |
| strike wing size at first contact (neg) | -4.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.12 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| ground given up share | 0.41 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.40 | -2.52 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 36.00 | 36.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.20 | - | ok |
| army share (neg) | 0.54 | 0.39 | - | ok |
| share of the game stalled on energy | 0.31 | 0.34 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.02 | - | worse, within noise (82% of resamples) |
| share of the game stalled on metal | 0.18 | 0.05 | - | FAIL (worse than release, 92% of resamples) |
| -log income at 20 | -5.44 | -5.40 | - | ok |
| water-only weapons share against a fleet (neg) | 0.01 | 0.05 | - | worse, within noise (61% of resamples) |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 18.64 | 21.00 | - | ok |
| heaviest units standing idle, longest min | 1.46 | 0.71 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.67 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 2.50 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.77 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 1.98 | 1.45 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.48 | -3.76 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3351.54 | 3936.90 | 0.00 | ok, short of aim |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (28)** over 8 games (8 of our seats, 8 release seats); 36 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
