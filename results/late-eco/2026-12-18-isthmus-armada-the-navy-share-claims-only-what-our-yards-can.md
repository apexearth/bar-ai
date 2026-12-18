<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Isthmus Armada: the navy share claims only what our yards can float", "games": 6, "W": 0, "L": 1, "w": 0, "l": 5, "inc20": 0.19, "verdict": "No gain: 0 of 6 ahead at minute 20 (old code 0 of 5, reach stack 3 of 7), one dead at 6.7 with no land lab ever built; the ground target rose (aT 2247-3286 vs 620) but did not hold extractors. Reverted. The 6.7 loss: the commander's first lab site priced as pulled by one raider in reach, which neither builder pull applies to him"} -->
# Isthmus Armada: the navy share claims only what our yards can float

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Ground labs' army target was cut 75% for a navy with no shipyard (NavyShare in a 1v1 on Supreme Isthmus); the claim was limited to ships owned plus yard rate x fill window
- **Result:** 6 games: won 0, lost 1, timeouts ahead 0, behind 5; income at 20 min x0.19 ours/theirs
- **Verdict:** No gain: 0 of 6 ahead at minute 20 (old code 0 of 5, reach stack 3 of 7), one dead at 6.7 with no land lab ever built; the ground target rose (aT 2247-3286 vs 620) but did not hold extractors. Reverted. The 6.7 loss: the commander's first lab site priced as pulled by one raider in reach, which neither builder pull applies to him
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `9ddeadd3ed+2edf07c03bbb` (6 games); BARb-stable-hard = `?` (6 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.07 | 9ddeadd3ed+2edf07c03bbb, ? | `matches/20261218-180111-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.47 | 9ddeadd3ed+2edf07c03bbb, ? | `matches/20261218-180541-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.14 | 9ddeadd3ed+2edf07c03bbb, ? | `matches/20261218-180829-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.53 | 9ddeadd3ed+2edf07c03bbb, ? | `matches/20261218-181251-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.10 | 9ddeadd3ed+2edf07c03bbb, ? | `matches/20261218-182340-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 6.72 | - | 9ddeadd3ed+2edf07c03bbb, ? | `matches/20261218-182556-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.71 | 13.26 | - | ok |
| t2->4th moho (min) | 5.48 | 13.26 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -51.33 | -52.98 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 463.50 | - | 0.00 | n/a |
| oldest plant order min | 2.51 | - | - | n/a |
| no t2 by minute 20 | 0.40 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| commander about-turns, minutes 0-10 | 4.50 | 3.67 | - | ok |
| mex lost to ticks by 10 min | 2.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.69 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.08 | - | worse, within noise (78% of resamples) |
| mean metal banked, minutes 2 to 15 | 567.47 | - | - | n/a |
| second advanced plant framed before the first stood | 0.33 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.67 | 0.67 | - | ok |
| metal in ground guns at home by minute 5 | 56.67 | 56.67 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 0.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -8.33 | -435.83 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.33 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 96.67 | 538.33 | - | ok |
| extractors short of the opponent at minute 5 | 1.67 | 0.67 | 0.00 | worse, within noise (56% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 36.67 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.17 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.36 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -3.33 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -4.33 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 4.67 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| nano turrets started beside two open nano frames | 1.50 | 0.00 | - | worse, within noise (68% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 2.39 | 0.00 | - | worse, within noise (89% of resamples) |
| basic plants framed by minute 6 | 1.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.94 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.12 | - | - | n/a |
| fusions short of the opponent at minute 20 | 3.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 110.33 | - | - | n/a |
| economy metal with no gun reaching it | 0.40 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.68 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 10.90 | 0.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.11 | -8.40 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.63 | - | - | n/a |
| lost per killed | 4.34 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.36 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.16 | - | FAIL (worse than release, 94% of resamples) |
| army joins fights late | 0.27 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 57.71 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.70 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.49 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.07 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.80 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.28 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.19 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | 5.00 | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.12 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.50 | 4.58 | - | ok |
| advanced constructor elections to repair or reclaim | 0.11 | - | - | n/a |
| buildings killed unanswered | 0.17 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.38 | 0.00 | ok, short of aim |
| army off the line | 0.23 | 0.06 | - | FAIL (worse than release, 98% of resamples) |
| minutes without a land lab | 5.09 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 6.50 | 10.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 152.55 | 127.38 | - | FAIL (worse than release, 94% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.00 | -5.00 | - | worse, within noise (67% of resamples) |
| army when the advanced lab starts (neg) | -3905.00 | -3050.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.43 | -8.97 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 8.67 | 1.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.67 | 3.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.33 | 1.40 | - | FAIL (worse than release, 93% of resamples) |
| defence under half its target while buildings die | 0.47 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.67 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| minutes without a converter | 0.60 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 6.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.44 | - | - | n/a |
| air kills worth less than the plane | 0.33 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.14 | - | 0.00 | n/a |
| ground given up share | 0.56 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.26 | -2.33 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.48 | - | ok |
| army share (neg) | 0.55 | 0.37 | - | ok |
| share of the game stalled on energy | 0.29 | 0.16 | - | worse, within noise (84% of resamples) |
| share of the first 4 minutes stalled on energy | 0.20 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.24 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -3.58 | -5.88 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.01 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.39 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.75 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.21 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.52 | - | worse, within noise (55% of resamples) |
| enemy buildings on our half, min 5-20 | 8.62 | 2.02 | 0.00 | FAIL (worse than release, 92% of resamples) |
| their basic towers killed /10min (neg) | -1.58 | -3.75 | - | FAIL (worse than release, 92% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1677.08 | 339.58 | 0.00 | FAIL (worse than release, 97% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (34)** over 6 games (6 of our seats, 6 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
