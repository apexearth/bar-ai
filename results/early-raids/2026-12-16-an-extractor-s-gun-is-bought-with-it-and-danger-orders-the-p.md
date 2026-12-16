<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "An extractor's gun is bought with it, and danger orders the pair", "games": 20, "W": 0, "L": 0, "w": 7, "l": 13, "inc20": 0.63, "verdict": "Kept. Against twd (20 games): tower starts 3.6 -> 9.4 a game in minutes 0-10 and 3.6 -> 8.4 in 10-20; income at minute 20 34 -> 50.5 (BARb 66), minute 14 32 -> 38; extractors at 20 10.6 -> 12.2 (BARb 16.2); defence metal 2,772 -> 3,173 (BARb 8,484); metal lost per killed 2.55 -> 1.96 (BARb 0.72); extractors lost in minutes 0-10 6.5 -> 5.4, 10-20 20.2 -> 20.0. Not moved: the share of bare extractors with no tower within 60 s, 0.64 -> 0.66 (BARb 0.39); after its extractor a hand's next planner job is a tower beside it 7% of the time, and a third of tower and extractor projects fail when the hand walks out of enemy reach (the DLL builder guard) before framing. A first version charged the extractor-first rebuy a trip from home: every spot went gun-first, 3 extractors at minute 4, fixed before the batch."} -->
# An extractor's gun is bought with it, and danger orders the pair

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** His 12-16: an extractor should be followed straight away by its tower, and on dangerous ground the tower goes first. A pair-priced extractor's start already paid for its gun, so the gun is no longer held back as a new start while the pair is under way; the gun is offered with the pair; and the pair's order is priced: extractor first risks its rebuy over its expected life per second of the gun's build, gun first delays the stream.
- **Result:** 20 games: won 0, lost 0, timeouts ahead 7, behind 13; income at 20 min x0.63 ours/theirs
- **Verdict:** Kept. Against twd (20 games): tower starts 3.6 -> 9.4 a game in minutes 0-10 and 3.6 -> 8.4 in 10-20; income at minute 20 34 -> 50.5 (BARb 66), minute 14 32 -> 38; extractors at 20 10.6 -> 12.2 (BARb 16.2); defence metal 2,772 -> 3,173 (BARb 8,484); metal lost per killed 2.55 -> 1.96 (BARb 0.72); extractors lost in minutes 0-10 6.5 -> 5.4, 10-20 20.2 -> 20.0. Not moved: the share of bare extractors with no tower within 60 s, 0.64 -> 0.66 (BARb 0.39); after its extractor a hand's next planner job is a tower beside it 7% of the time, and a third of tower and extractor projects fail when the hand walks out of enemy reach (the DLL builder guard) before framing. A first version charged the extractor-first rebuy a trip from home: every spot went gun-first, 3 extractors at minute 4, fixed before the batch.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+53f8a1befd27` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+53f8a1befd27` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.75 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193113-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.74 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193115-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193323-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.02 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193332-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.25 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193526-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193540-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.50 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193731-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.22 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193747-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.25 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193933-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.60 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-193945-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.67 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194131-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.01 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194142-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.66 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194328-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.15 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194341-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.12 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194527-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.03 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194533-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x5.54 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194742-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.21 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-194751-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.38 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-195007-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.71 | ?, ec4a34cf6b+53f8a1befd27 | `matches/20261216-195012-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.90 | 4.50 | - | ok |
| t2->4th moho (min) | 3.20 | 4.50 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -29.54 | -32.40 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 36.67 | - | 0.00 | n/a |
| oldest plant order min | 2.09 | - | - | n/a |
| no t2 by minute 20 | 0.20 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.70 | 0.00 | - | worse, within noise (74% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.90 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.14 | 0.09 | - | ok |
| outlying extractors with no turret | 0.26 | 0.12 | 0.00 | worse, within noise (88% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 245.69 | - | - | n/a |
| second advanced plant framed before the first stood | 0.05 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 3.95 | 2.95 | - | ok |
| metal in ground guns at home by minute 5 | 356.75 | 250.75 | - | worse, within noise (86% of resamples) |
| radars and ground guns standing by minute 2 | 1.65 | 0.80 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -94.00 | -453.75 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.20 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 55.15 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.96 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.14 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.14 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.15 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.60 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.53 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.40 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.40 | 0.15 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 141.38 | - | - | n/a |
| economy metal with no gun reaching it | 0.08 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.48 | 0.53 | - | ok |
| raider repeat kills /10min | 8.68 | 3.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.85 | -13.22 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.61 | - | - | n/a |
| lost per killed | 1.96 | 0.72 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.36 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.33 | - | ok |
| army joins fights late | 0.23 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 92.35 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.44 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.80 | - | - | n/a |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.40 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.28 | 0.06 | 0.00 | worse, within noise (58% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.66 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.89 | 2.19 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.89 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.50 | 11.15 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 92.52 | 95.54 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.45 | -6.55 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1875.00 | -3065.00 | - | worse, within noise (88% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.47 | -11.71 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.50 | 1.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.11 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.10 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.06 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.73 | - | 0.00 | n/a |
| wiped bomber runs | 0.46 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.54 | - | - | n/a |
| air kills worth less than the plane | 0.78 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.02 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.41 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.74 | - | ok |
| army share (neg) | 0.57 | 0.38 | - | ok |
| share of the game stalled on energy | 0.35 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.19 | 0.09 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on metal | 0.24 | 0.30 | - | ok |
| -log income at 20 | -3.73 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.04 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.03 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.58 | -8.14 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 800.00 | 800.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.40 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (24)** over 20 games (20 of our seats, 20 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
