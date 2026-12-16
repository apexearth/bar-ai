<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "A generator repays its own energy bill when the planner asks whether it can start", "games": 20, "W": 0, "L": 2, "w": 3, "l": 15, "inc20": 0.45, "verdict": "Kept. Advanced solars at minute 20 2.3 -> 5.0 (BARb 10.1); basic share of solar starts min 8-20 0.82 -> 0.70 (BARb 0.10); energy at 14 528 -> 584, at 20 836 -> 827; metal at 20 45 -> 37 (inside the 37-50 batch spread). Energy still behind BARb at every minute."} -->
# A generator repays its own energy bill when the planner asks whether it can start

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** His 12-16: too many basic solars, too few advanced ones. The planner's start rule read a generator's energy bill as unfed while energy was short, so only the basic solar (no energy) ever started; now a generator's own output over the horizon counts against its bill. Stats-only, no unit names. +0 vs BARb hard, Red Comet, 20 min; baseline stz.
- **Result:** 20 games: won 0, lost 2, timeouts ahead 3, behind 15; income at 20 min x0.45 ours/theirs
- **Verdict:** Kept. Advanced solars at minute 20 2.3 -> 5.0 (BARb 10.1); basic share of solar starts min 8-20 0.82 -> 0.70 (BARb 0.10); energy at 14 528 -> 584, at 20 836 -> 827; metal at 20 45 -> 37 (inside the 37-50 batch spread). Energy still behind BARb at every minute.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+f8d0f0ad5d5a` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+f8d0f0ad5d5a` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.52 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222102-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.96 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222102-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.29 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222237-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.20 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222237-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.67 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222415-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.21 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222419-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.26 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222551-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.00 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222553-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.53 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222726-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.41 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222727-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | L | 18.42 | - | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222903-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.45 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-222905-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.08 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223033-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | L | 11.0 | - | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223041-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.51 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223140-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.17 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223204-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223315-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.44 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223340-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223450-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.61 | ?, ec4a34cf6b+f8d0f0ad5d5a | `matches/20261216-223517-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.77 | 4.44 | - | ok |
| t2->4th moho (min) | 4.39 | 4.44 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -29.72 | -36.42 | - | FAIL (worse than release, 96% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.60 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.09 | - | - | n/a |
| no t2 by minute 20 | 0.44 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.75 | 0.00 | - | worse, within noise (83% of resamples) |
| com lost on their half | 0.05 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.10 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.14 | 0.09 | - | ok |
| outlying extractors with no turret | 0.27 | 0.11 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 189.47 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 3.80 | 2.90 | - | ok |
| metal in ground guns at home by minute 5 | 333.50 | 246.50 | - | worse, within noise (85% of resamples) |
| radars and ground guns standing by minute 2 | 1.35 | 0.55 | 0.00 | worse, within noise (89% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -65.00 | -416.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.85 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| walkers called back before reaching their site by minute 15 | 43.45 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.05 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.08 | 0.00 | - | worse, within noise (57% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.25 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.05 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.38 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.51 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.47 | 0.21 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 133.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.06 | 0.04 | - | ok |
| gun metal guarding less than its cost | 0.43 | 0.54 | - | ok |
| raider repeat kills /10min | 9.16 | 2.72 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.49 | -12.07 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.70 | - | - | n/a |
| lost per killed | 1.94 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.41 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.30 | - | worse, within noise (50% of resamples) |
| army joins fights late | 0.20 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 70.51 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.07 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.80 | - | - | n/a |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.50 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.28 | 0.11 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.61 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.14 | 0.00 | ok, short of aim |
| basic share of solar-type generator starts, minutes 8-20 | 0.70 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.72 | 2.10 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.79 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.18 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.40 | 11.45 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.90 | 103.55 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.20 | -7.05 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2510.00 | -2685.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.01 | -11.87 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.20 | 1.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.08 | 0.02 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.05 | - | ok |
| defence under half its target while buildings die | 0.32 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.11 | - | 0.00 | n/a |
| wiped bomber runs | 0.58 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 14.24 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air kills worth less than the plane | 0.47 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.06 | - | 0.00 | n/a |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.90 | -1.40 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.71 | - | ok |
| army share (neg) | 0.60 | 0.38 | - | ok |
| share of the game stalled on energy | 0.40 | 0.36 | - | ok |
| share of the first 4 minutes stalled on energy | 0.25 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.30 | 0.27 | - | ok |
| -log income at 20 | -3.58 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.06 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.07 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.90 | -7.36 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 672.50 | 766.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.20 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 20 games (20 of our seats, 20 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
