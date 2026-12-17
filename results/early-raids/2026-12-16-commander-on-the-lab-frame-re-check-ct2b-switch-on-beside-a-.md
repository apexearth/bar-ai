<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Commander on the lab frame, re-check (ct2b, switch on) beside a baseline (base, switch off), vs BARb hard, Red Comet +0", "games": 22, "W": 0, "L": 2, "w": 2, "l": 18, "inc20": 0.47, "verdict": "Not resolved by 10-game batches. Switch on x0.37 (ct2 earlier x0.79), off x0.76; commander deaths 1 each (minute 19). With the switch half the games still had no T2 combat unit by 20 (T2 metal 472 vs 849 off): the lab starts too late for the commander to matter. Same code reads x0.37-x0.79 across batches, so 10-game income ratios cannot rank changes of this size."} -->
# Commander on the lab frame, re-check (ct2b, switch on) beside a baseline (base, switch off), vs BARb hard, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Same deployed code on two lanes, apex_com_t2frame 1 vs 0, to separate the switch from the batch-to-batch spread.
- **Result:** 22 games: won 0, lost 2, timeouts ahead 2, behind 18; income at 20 min x0.47 ours/theirs
- **Verdict:** Not resolved by 10-game batches. Switch on x0.37 (ct2 earlier x0.79), off x0.76; commander deaths 1 each (minute 19). With the switch half the games still had no T2 combat unit by 20 (T2 metal 472 vs 849 off): the lab starts too late for the commander to matter. Same code reads x0.37-x0.79 across batches, so 10-game income ratios cannot rank changes of this size.
- **Game build tested:** test-32189-2da8472 (22 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7573e8fcc0+07692622121a` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+dd3b14d43634` (2 games); Apexunlock-lane-unlock-standard = `7573e8fcc0+07692622121a` (10 games); BARb-stable-hard = `?` (22 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20, 22 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 22 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.69 | - | ?, ec4a34cf6b+dd3b14d43634 | `matches/20261216-050448-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 22.0 | x0.32 | ?, ec4a34cf6b+dd3b14d43634 | `matches/20261216-050623-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.39 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021046-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.17 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021046-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.25 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021229-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.64 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021230-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.13 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021411-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021413-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.71 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021555-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.36 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021556-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.79 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021737-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.50 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021738-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.91 | - | 7573e8fcc0+07692622121a, ? | `matches/20261217-021919-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | 7573e8fcc0+07692622121a, ? | `matches/20261217-021920-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.06 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022058-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.90 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022102-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.70 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022239-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.91 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022245-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.36 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022425-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x3.11 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022427-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 20 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.87 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022608-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 21 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.52 | 7573e8fcc0+07692622121a, ? | `matches/20261217-022611-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.25 | 4.05 | - | ok |
| t2->4th moho (min) | 4.96 | 4.05 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -27.24 | -37.08 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 8.33 | - | 0.00 | n/a |
| oldest plant order min | 2.14 | - | - | n/a |
| no t2 by minute 20 | 0.45 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.18 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.05 | 0.00 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.86 | 4.55 | - | worse, within noise (82% of resamples) |
| mex lost to ticks by 10 min | 2.50 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.15 | 0.07 | - | ok |
| outlying extractors with no turret | 0.33 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 148.69 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 3.27 | 3.05 | - | ok |
| metal in ground guns at home by minute 5 | 292.50 | 258.86 | - | ok |
| radars and ground guns standing by minute 2 | 1.50 | 0.55 | 0.00 | FAIL (worse than release, 99% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -61.59 | -479.09 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.59 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.14 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 56.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.05 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.97 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.27 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.73 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.97 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.05 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.41 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.09 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.32 | 0.14 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 242.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.47 | 0.58 | - | ok |
| raider repeat kills /10min | 10.03 | 2.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.51 | -13.83 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.83 | - | - | n/a |
| lost per killed | 2.20 | 0.82 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.41 | -0.12 | - | ok |
| bare-hands minutes | 0.09 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.31 | - | worse, within noise (68% of resamples) |
| army joins fights late | 0.20 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 91.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.53 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.23 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.44 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.43 | 0.08 | 0.00 | worse, within noise (89% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.63 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.09 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.16 | 0.31 | - | worse, within noise (86% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.12 | 2.22 | - | FAIL (worse than release, 98% of resamples) |
| advanced constructor elections to repair or reclaim | 0.84 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.08 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| minutes without a land lab | 0.03 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.00 | 12.36 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 97.41 | 96.81 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.86 | -6.45 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1670.00 | -2905.00 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.74 | -12.16 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.14 | 1.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.09 | 0.03 | 0.00 | worse, within noise (79% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.08 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.36 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.39 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 13.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.03 | - | 0.00 | n/a |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.83 | -1.47 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.70 | - | ok |
| army share (neg) | 0.58 | 0.38 | - | ok |
| share of the game stalled on energy | 0.38 | 0.35 | - | ok |
| share of the first 4 minutes stalled on energy | 0.23 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.28 | 0.26 | - | ok |
| -log income at 20 | -3.57 | -4.32 | - | FAIL (worse than release, 100% of resamples) |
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
| their basic towers killed /10min (neg) | -2.49 | -8.02 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 716.25 | 727.78 | 0.00 | ok, short of aim |
| games won or ahead | 0.14 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 22 games (22 of our seats, 22 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
