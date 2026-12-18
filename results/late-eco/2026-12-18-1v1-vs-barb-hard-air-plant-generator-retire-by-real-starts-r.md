<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "1v1 vs BARb hard: air plant + generator retire by real starts + reach in the hand pairing", "games": 8, "W": 2, "L": 4, "w": 2, "l": 0, "inc20": 0.48, "verdict": "W2 L4 T2; income ratio median 1.79 / 1.16; small generators late 86 vs old 82 (retire fix inert: 38-44 free, 0 priced past minute 25); Isthmus Armada still 50 m/s at minute 20 (ship failures halved, income not moved)"} -->
# 1v1 vs BARb hard: air plant + generator retire by real starts + reach in the hand pairing

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Stack: fighter plant by unanswered air (one-pass AA math), PnBuysDef by starts in the rebuy window, PnPick skips sites the hand cannot stand within build range of
- **Result:** 8 games: won 2, lost 4, timeouts ahead 2, behind 0; income at 20 min x0.48 ours/theirs
- **Verdict:** W2 L4 T2; income ratio median 1.79 / 1.16; small generators late 86 vs old 82 (retire fix inert: 38-44 free, 0 priced past minute 25); Isthmus Armada still 50 m/s at minute 20 (ship failures halved, income not moved)
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `9ddeadd3ed+74a5d96431b4` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 28.8 | x0.19 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-165103-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Armada | None | 0 | W | 39.1 | x2.07 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-165339-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 31.29 | x0.36 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-170154-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | W | 22.47 | x2.70 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-170532-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 33.98 | x0.25 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-165303-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 40.0 | x1.30 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-165643-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 21.78 | x0.02 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-170306-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 40.0 | x1.18 | 9ddeadd3ed+74a5d96431b4, ? | `matches/20261218-170518-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.08 | 19.67 | - | ok |
| t2->4th moho (min) | 7.08 | 19.67 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -49.06 | -38.64 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 2.27 | - | 0.00 | n/a |
| oldest plant order min | 3.37 | - | - | n/a |
| no t2 by minute 20 | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.12 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 4.00 | 3.88 | - | ok |
| mex lost to ticks by 10 min | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.64 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.72 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.16 | 0.04 | - | FAIL (worse than release, 98% of resamples) |
| mean metal banked, minutes 2 to 15 | 898.71 | - | - | n/a |
| second advanced plant framed before the first stood | 0.43 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.62 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 54.38 | 110.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.50 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -52.50 | -487.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 1.60 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| minutes 4-12 with nothing raiding | 3.88 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 306.25 | 417.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.62 | 0.25 | 0.00 | worse, within noise (68% of resamples) |
| extractor trips dropped by minute 5 | 0.25 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 43.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.12 | 0.00 | - | worse, within noise (66% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.67 | 0.00 | - | worse, within noise (71% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -3.50 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.67 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 11.12 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| nano turrets started beside two open nano frames | 10.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.83 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.88 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| constructors owed an escort that hold one (neg) | -0.28 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.62 | 0.62 | 0.00 | worse, within noise (71% of resamples) |
| seconds a fusion takes to build | 99.34 | - | - | n/a |
| economy metal with no gun reaching it | 0.37 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.51 | 0.43 | - | ok |
| raider repeat kills /10min | 17.97 | 5.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.19 | -16.58 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.66 | - | - | n/a |
| lost per killed | 2.47 | 0.75 | - | worse, within noise (88% of resamples) |
| reclaimed / killed (neg) | -0.27 | -0.06 | - | ok |
| bare-hands minutes | 0.75 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.32 | - | worse, within noise (62% of resamples) |
| army joins fights late | 0.23 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 41.72 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 12.27 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.76 | - | - | n/a |
| building metal killed beside an idle escort | 0.14 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 3.60 | 0.69 | 0.00 | FAIL (worse than release, 92% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.58 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.92 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.30 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 2.25 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | 2.00 | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.25 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 86.04 | 24.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 14.67 | 3.80 | - | FAIL (worse than release, 95% of resamples) |
| minutes with fighters owed and no air plant | 6.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 395.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.61 | 5.32 | - | ok |
| advanced constructor elections to repair or reclaim | 0.50 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.20 | 0.14 | - | worse, within noise (59% of resamples) |
| minutes without a land lab | 1.51 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.38 | 15.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 110.42 | 118.65 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.62 | -6.00 | - | FAIL (worse than release, 91% of resamples) |
| army when the advanced lab starts (neg) | -1810.00 | -4107.50 | - | FAIL (worse than release, 93% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.31 | -9.24 | - | worse, within noise (44% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 11.12 | 3.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.11 | 0.03 | 0.00 | FAIL (worse than release, 92% of resamples) |
| minutes at 200+ metal income with no gantry | 3.00 | 1.25 | 0.00 | worse, within noise (69% of resamples) |
| advanced plants standing before the first gantry | 2.00 | 1.38 | - | worse, within noise (60% of resamples) |
| defence under half its target while buildings die | 0.45 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.40 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.17 | - | 0.00 | n/a |
| army stuck /10min/1k army | 3.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | 0.46 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.73 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.50 | 0.89 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| ground given up share | 0.36 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.31 | -2.21 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 31.00 | 31.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.53 | - | ok |
| army share (neg) | 0.48 | 0.44 | - | ok |
| share of the game stalled on energy | 0.25 | 0.29 | - | ok |
| share of the first 4 minutes stalled on energy | 0.14 | 0.06 | - | worse, within noise (58% of resamples) |
| share of the game stalled on metal | 0.16 | 0.11 | - | ok |
| -log income at 20 | -4.85 | -5.40 | - | worse, within noise (59% of resamples) |
| water-only weapons share against a fleet (neg) | 0.04 | 0.02 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 10.55 | - | - | n/a |
| heaviest units standing idle, longest min | 2.33 | 0.52 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.42 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 2.26 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.48 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.55 | 0.45 | - | ok |
| enemy buildings on our half, min 5-20 | 1.72 | 1.61 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.76 | -4.15 | - | worse, within noise (63% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1070.00 | 2023.92 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (35)** over 8 games (8 of our seats, 8 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
