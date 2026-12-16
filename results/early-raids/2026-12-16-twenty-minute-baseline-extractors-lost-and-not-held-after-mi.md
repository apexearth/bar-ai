<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Twenty-minute baseline: extractors lost and not held after minute 10", "games": 20, "W": 0, "L": 0, "w": 4, "l": 16, "inc20": 0.44, "verdict": "Baseline, no change. Minute 20: extractors 9.1 vs 17.9, metal income 32 vs 69, defence metal 2,228 vs 7,959, army 13,894 vs 12,728, advanced solars 3.6 vs 10.3, conversion 1.8 vs 2.2 m/s. Minutes 10-20 we lose 19.8 extractors a game (30% with one of our towers standing within 500), BARb 14.2 (55%). Lost minutes 8-17: we rebuild 39% within 4 min and never 49%; BARb 51% and 37%. The gap is extractors lost to raids and not retaken, not conversion."} -->
# Twenty-minute baseline: extractors lost and not held after minute 10

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Read where the economy falls behind BARb hard after minute 10, on the code of the guard-tower ladder change (tenl), Red Comet, +0, Armada mirror, 20 minutes.
- **Result:** 20 games: won 0, lost 0, timeouts ahead 4, behind 16; income at 20 min x0.44 ours/theirs
- **Verdict:** Baseline, no change. Minute 20: extractors 9.1 vs 17.9, metal income 32 vs 69, defence metal 2,228 vs 7,959, army 13,894 vs 12,728, advanced solars 3.6 vs 10.3, conversion 1.8 vs 2.2 m/s. Minutes 10-20 we lose 19.8 extractors a game (30% with one of our towers standing within 500), BARb 14.2 (55%). Lost minutes 8-17: we rebuild 39% within 4 min and never 49%; BARb 51% and 37%. The gap is extractors lost to raids and not retaken, not conversion.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+316777f8524d` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+316777f8524d` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.08 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175244-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.35 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175245-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.48 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175436-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.44 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175437-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175629-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.21 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175631-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.01 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175822-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-175823-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.13 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180007-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.31 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180009-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.55 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180150-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.76 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180154-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.18 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180335-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.16 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180338-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.89 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180516-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.54 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180526-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.50 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180703-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.36 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180711-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.38 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180846-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.30 | ?, ec4a34cf6b+316777f8524d | `matches/20261216-180849-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.92 | 3.18 | - | ok |
| t2->4th moho (min) | 3.03 | 3.18 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -27.24 | -38.72 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.92 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 50.00 | - | 0.00 | n/a |
| oldest plant order min | 2.41 | - | - | n/a |
| no t2 by minute 20 | 0.35 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.17 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.55 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.18 | 0.08 | - | worse, within noise (49% of resamples) |
| outlying extractors with no turret | 0.33 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 187.95 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.90 | 3.15 | - | ok |
| metal in ground guns at home by minute 5 | 166.75 | 267.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.35 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -119.75 | -558.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.85 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractor trips dropped by minute 5 | 2.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 52.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.06 | 0.00 | - | worse, within noise (54% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.10 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.35 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.49 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.54 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.25 | 0.20 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 191.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.16 | 0.04 | - | worse, within noise (90% of resamples) |
| gun metal guarding less than its cost | 0.44 | 0.58 | - | ok |
| raider repeat kills /10min | 8.40 | 2.92 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.10 | -14.08 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.69 | - | - | n/a |
| lost per killed | 2.45 | 0.92 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.48 | -0.18 | - | ok |
| bare-hands minutes | 0.10 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.27 | - | FAIL (worse than release, 99% of resamples) |
| army joins fights late | 0.22 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 14.93 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.11 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.83 | - | - | n/a |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.60 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.42 | 0.03 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes until a lost extractor spot is retaken | 3.75 | 2.04 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.94 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.08 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.05 | 10.70 | - | worse, within noise (62% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 99.36 | 88.38 | - | worse, within noise (82% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.40 | -6.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2195.00 | -2800.00 | - | worse, within noise (87% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.05 | -12.77 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.90 | 1.75 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.12 | 0.04 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.19 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.33 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.50 | - | 0.00 | n/a |
| wiped bomber runs | 0.42 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.72 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air kills worth less than the plane | 0.75 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.05 | - | 0.00 | n/a |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.85 | -1.43 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.75 | - | ok |
| army share (neg) | 0.59 | 0.40 | - | ok |
| share of the game stalled on energy | 0.35 | 0.37 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.09 | - | ok |
| share of the game stalled on metal | 0.25 | 0.24 | - | ok |
| -log income at 20 | -3.38 | - | - | n/a |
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
| their basic towers killed /10min (neg) | -2.67 | -6.44 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 737.50 | 840.28 | 0.00 | ok, short of aim |
| games won or ahead | 0.35 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (25)** over 20 games (20 of our seats, 20 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
