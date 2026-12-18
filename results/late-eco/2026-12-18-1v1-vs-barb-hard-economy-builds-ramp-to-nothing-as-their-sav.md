<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "1v1 vs BARb hard: economy builds ramp to nothing as their saving falls below their own build seconds", "games": 8, "W": 3, "L": 1, "w": 2, "l": 2, "inc20": 1.19, "verdict": "Kept: W3 L1 T4, income at minute 8 37 (lq 32, share version 21), at 14 105 (95, 70); wind and solars past minute 25 50 (lv 68, lq 80), fusions at the first advanced fusion 8.7 (12.3)"} -->
# 1v1 vs BARb hard: economy builds ramp to nothing as their saving falls below their own build seconds

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Extractor, generator, upgrade, geo and nano rows keep the ETA ratio while the build saves the plan at least its own build seconds, falling to zero as the saving does; with air, reclaim-by-starts, reach and the commander pull fix
- **Result:** 8 games: won 3, lost 1, timeouts ahead 2, behind 2; income at 20 min x1.19 ours/theirs
- **Verdict:** Kept: W3 L1 T4, income at minute 8 37 (lq 32, share version 21), at 14 105 (95, 70); wind and solars past minute 25 50 (lv 68, lq 80), fusions at the first advanced fusion 8.7 (12.3)
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `9ddeadd3ed+54e9cf33b90a` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | l | 40.0 | x0.35 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-181048-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 40.0 | x1.24 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-181601-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | W | 32.82 | x2.62 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-182021-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 37.79 | x0.38 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-182409-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 40.0 | x1.17 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-182801-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 40.0 | x1.33 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-183242-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 29.9 | x5.00 | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-183726-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | W | 17.84 | - | 9ddeadd3ed+54e9cf33b90a, ? | `matches/20261218-184132-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.79 | 26.24 | - | ok |
| t2->4th moho (min) | 7.62 | 26.24 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | - | 0.00 | n/a |
| -income at T2 start | -33.09 | -51.81 | - | FAIL (worse than release, 94% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 225.00 | - | 0.00 | n/a |
| oldest plant order min | 3.70 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.14 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.19 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander about-turns, minutes 0-10 | 5.75 | 3.88 | - | worse, within noise (78% of resamples) |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.48 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.56 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.10 | 0.03 | - | worse, within noise (61% of resamples) |
| mean metal banked, minutes 2 to 15 | 1122.50 | - | - | n/a |
| second advanced plant framed before the first stood | 0.62 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.25 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.00 | 0.88 | - | ok |
| metal in ground guns at home by minute 5 | 85.62 | 76.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.38 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -96.25 | -303.75 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.00 | 1.33 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 4.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 230.00 | 553.75 | - | ok |
| extractors short of the opponent at minute 5 | 1.38 | 1.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 41.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.38 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.15 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -4.75 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -5.38 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 14.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 12.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 7.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.48 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 2.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.32 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.43 | 1.57 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 128.25 | - | - | n/a |
| economy metal with no gun reaching it | 0.32 | 0.08 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.57 | 0.43 | - | worse, within noise (77% of resamples) |
| raider repeat kills /10min | 17.15 | 5.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.33 | -17.62 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.72 | - | - | n/a |
| lost per killed | 1.53 | 1.04 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.30 | - | worse, within noise (78% of resamples) |
| army joins fights late | 0.27 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 146.02 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.39 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.92 | - | - | n/a |
| building metal killed beside an idle escort | 0.15 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.95 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.07 | 0.04 | 0.00 | worse, within noise (87% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.06 | 0.00 | FAIL (worse than release, 98% of resamples) |
| half-built frames left with nobody building | 3.88 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | 2.67 | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.13 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 49.96 | 24.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 8.67 | 3.50 | - | FAIL (worse than release, 100% of resamples) |
| minutes with fighters owed and no air plant | 1.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 4.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 4928.00 | 2655.00 | 0.00 | worse, within noise (69% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.05 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.82 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.23 | 4.71 | - | worse, within noise (77% of resamples) |
| advanced constructor elections to repair or reclaim | 0.43 | - | - | n/a |
| buildings killed unanswered | 0.14 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.00 | 12.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.24 | 125.95 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -5.88 | - | ok |
| army when the advanced lab starts (neg) | -1250.00 | -3622.50 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.13 | -9.18 | - | worse, within noise (87% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 17.75 | 10.62 | 0.00 | worse, within noise (88% of resamples) |
| share of started buildings dropped | 0.12 | 0.09 | 0.00 | worse, within noise (51% of resamples) |
| minutes at 200+ metal income with no gantry | 3.50 | 0.75 | 0.00 | worse, within noise (86% of resamples) |
| advanced plants standing before the first gantry | 2.62 | 1.12 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.38 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.41 | - | 0.00 | n/a |
| runs turned back | 0.12 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.12 | - | 0.00 | n/a |
| army stuck /10min/1k army | 1.81 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.50 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.10 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.03 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.73 | 0.77 | - | ok |
| air kills worth less than the plane | 0.54 | 0.90 | - | ok |
| strike wing size at first contact (neg) | -3.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.06 | 0.37 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.32 | 0.00 | ok, short of aim |
| ground given up share | 0.39 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.55 | -1.90 | - | worse, within noise (86% of resamples) |
| advanced lab copies before the gantry | 0.38 | 0.00 | 0.00 | worse, within noise (55% of resamples) |
| first gantry order minute | 38.00 | 37.00 | - | ok |
| ground cleared then not built on | 0.62 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.45 | - | ok |
| army share (neg) | 0.51 | 0.42 | - | ok |
| share of the game stalled on energy | 0.30 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.04 | - | worse, within noise (64% of resamples) |
| share of the game stalled on metal | 0.12 | 0.09 | - | ok |
| -log income at 20 | -5.45 | -5.09 | - | ok |
| water-only weapons share against a fleet (neg) | 0.03 | 0.02 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 9.60 | 20.00 | - | ok |
| heaviest units standing idle, longest min | 1.44 | 0.19 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.11 | 0.67 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | -1.00 | -2.00 | - | FAIL (worse than release, 100% of resamples) |
| large sites open, seconds of income | 3.54 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.16 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 0.84 | 1.47 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -5.90 | -4.62 | - | ok |
| largest unit type, share of army metal | 0.20 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4937.40 | 2554.24 | 0.00 | FAIL (worse than release, 92% of resamples) |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (29)** over 8 games (8 of our seats, 8 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
