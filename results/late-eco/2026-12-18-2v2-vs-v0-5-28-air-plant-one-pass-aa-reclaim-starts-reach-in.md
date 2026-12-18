<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "2v2 vs v0.5.28: air plant (one-pass AA) + reclaim starts + reach in pairing", "games": 6, "W": 0, "L": 3, "w": 0, "l": 3, "inc20": 0.5, "verdict": "Income ratio at 20 min median 0.57 (controls 0.45, 0.86); 0 won, 3 timeouts; fighters owed with no air plant 7.0 min (control 9.2); Isthmus ships still failed 254 jobs and restarted the land air plant 10 times (no executor-refusal test on this lane)"} -->
# 2v2 vs v0.5.28: air plant (one-pass AA) + reclaim starts + reach in pairing

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Lane unlock stack in the six 2v2s
- **Result:** 6 games: won 0, lost 3, timeouts ahead 0, behind 3; income at 20 min x0.50 ours/theirs
- **Verdict:** Income ratio at 20 min median 0.57 (controls 0.45, 0.86); 0 won, 3 timeouts; fighters owed with no air plant 7.0 min (control 9.2); Isthmus ships still failed 254 jobs and restarted the land air plant 10 times (no executor-refusal test on this lane)
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexunlock-lane-unlock-standard = `9ddeadd3ed+74a5d96431b4` (6 games)
- **Maps:** All That Glitters v2.2.3, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v2.1 --minutes 35 --handicap 50 --speed 20 --sides Armada,Armada --per-side 2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 29.36 | x0.17 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+74a5d96431b4 | `matches/20261218-165536-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | All That Glitters v2.2.3 | Cortex | None | 0 | L | 28.55 | x0.38 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+74a5d96431b4 | `matches/20261218-170518-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 33.48 | x0.55 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+74a5d96431b4 | `matches/20261218-171408-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | All That Glitters v2.2.3 | Armada | None | 0 | l | 35.0 | x0.72 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+74a5d96431b4 | `matches/20261218-172340-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 35.0 | x0.84 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+74a5d96431b4 | `matches/20261218-173134-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | l | 35.0 | x0.71 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+74a5d96431b4 | `matches/20261218-174102-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.18 | 2.70 | - | ok |
| t2->4th moho (min) | 6.02 | 5.63 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.93 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -47.84 | -54.49 | - | worse, within noise (51% of resamples) |
| adv plant frame x | - | 2.27 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.35 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.58 | 0.00 | ok |
| lone t2 con minutes | 0.36 | 0.17 | 0.00 | ok, short of aim |
| base lost /covered min | 719.50 | 3.85 | 0.00 | worse, within noise (55% of resamples) |
| oldest plant order min | 3.06 | 3.76 | - | ok |
| no t2 by minute 20 | 0.08 | 0.00 | - | ok |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.29 | 0.58 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.58 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.17 | 3.67 | - | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 0.33 | 0.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.41 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.48 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 589.80 | 1086.04 | - | ok |
| second advanced plant framed before the first stood | 0.36 | 0.50 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.67 | 3.17 | - | ok |
| metal in ground guns at home by minute 5 | 57.92 | 372.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.17 | 0.83 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -327.50 | -405.83 | - | worse, within noise (66% of resamples) |
| anti-nukes short of their volley for a minute | 0.78 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes past 30 with no anti-nuke | 2.75 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| minutes 4-12 with nothing raiding | 5.17 | 3.25 | 0.00 | worse, within noise (89% of resamples) |
| advanced solar and nano metal started by minute 5 | 332.50 | 370.00 | - | ok |
| extractors short of the opponent at minute 5 | 5.58 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.42 | 0.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 52.08 | 85.42 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.50 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.35 | 4.44 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -6.86 | -5.42 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -8.00 | -6.42 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 14.58 | 11.75 | - | worse, within noise (69% of resamples) |
| nano turrets started beside two open nano frames | 17.17 | 70.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.20 | 5.76 | - | ok |
| basic plants framed by minute 6 | 1.17 | 1.08 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.55 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.25 | 2.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.29 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.42 | 0.33 | 0.00 | worse, within noise (88% of resamples) |
| seconds a fusion takes to build | 106.68 | 122.81 | - | ok |
| economy metal with no gun reaching it | 0.29 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.51 | 0.47 | - | ok |
| raider repeat kills /10min | 14.14 | 6.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.94 | -17.95 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.45 | 0.50 | - | ok |
| lost per killed | 3.82 | 0.71 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.13 | - | ok |
| bare-hands minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 90% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.49 | - | ok |
| army joins fights late | 0.29 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 21.37 | 13.03 | - | worse, within noise (79% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.73 | 4.37 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.86 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.11 | 0.74 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.36 | 0.92 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.71 | 0.00 | worse, within noise (64% of resamples) |
| tower frames started and never finished | 0.22 | 0.15 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.83 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.14 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 58.10 | 48.88 | 0.00 | worse, within noise (90% of resamples) |
| fusions standing at the first advanced fusion | 5.62 | 4.78 | - | ok |
| minutes with fighters owed and no air plant | 7.00 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 2.08 | 2.83 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 4599.50 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.05 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.86 | 6.24 | - | ok |
| advanced constructor elections to repair or reclaim | 0.49 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.15 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.92 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.90 | 14.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.41 | 90.66 | - | worse, within noise (78% of resamples) |
| basic extractors standing at minute 4 (neg) | -5.42 | -9.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2460.00 | -2355.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.07 | -8.82 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.25 | 17.33 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.06 | 0.00 | worse, within noise (69% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 5.83 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.18 | 2.83 | - | ok |
| defence under half its target while buildings die | 0.50 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.17 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 1.99 | 0.00 | 0.00 | worse, within noise (83% of resamples) |
| wiped bomber runs | 0.49 | 0.28 | 0.00 | worse, within noise (68% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 2.37 | 2.36 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.50 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.04 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.85 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.72 | 0.51 | - | FAIL (worse than release, 92% of resamples) |
| strike wing size at first contact (neg) | -2.50 | -7.00 | - | FAIL (worse than release, 95% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.31 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.35 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.31 | 0.24 | 0.00 | worse, within noise (68% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.49 | -1.18 | - | ok |
| advanced lab copies before the gantry | 0.17 | 1.42 | 0.00 | ok, short of aim |
| first gantry order minute | 33.00 | 26.16 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 1.42 | 1.00 | 0.00 | worse, within noise (66% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.59 | - | ok |
| army share (neg) | 0.49 | 0.43 | - | ok |
| share of the game stalled on energy | 0.44 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.09 | 0.18 | - | ok |
| share of the game stalled on metal | 0.15 | 0.23 | - | ok |
| -log income at 20 | -4.84 | -5.37 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | 0.02 | 0.01 | - | ok |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 10.18 | 7.81 | - | worse, within noise (64% of resamples) |
| heaviest units standing idle, longest min | 0.61 | 2.30 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.56 | 1.91 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.00 | 0.75 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -1.00 | - | n/a |
| large sites open, seconds of income | 3.85 | 55.83 | - | ok |
| same costly building started again unpaid /10min | 0.70 | 2.70 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 97% of resamples) |
| enemy buildings on our half, min 5-20 | 1.32 | 1.14 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.43 | -7.34 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2990.15 | 2534.77 | 0.00 | worse, within noise (60% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 6 games (12 of our seats, 12 release seats); 55 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
