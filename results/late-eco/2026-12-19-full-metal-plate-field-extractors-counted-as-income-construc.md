<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Full Metal Plate: field extractors counted as income; constructors at the crew a job holds", "games": 15, "W": 0, "L": 1, "w": 7, "l": 7, "inc20": 0.85, "verdict": "fi: energy 7,600-8,200 at minute 16 (was 3,900-7,100, theirs 3,700-7,400); income model reads true. fl: constructor need tracks have (127/122, 82/74) instead of 2-5x short; army at minute 20 0.83 of theirs (fi 0.70, ng 0.70). Nanos still 11-27 to their 38-64: next. cv inert across games (0-10 converters either way) but correct. na/nb reverted."} -->
# Full Metal Plate: field extractors counted as income; constructors at the crew a job holds

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** We spent half our metal income while v0.5.28 spent 80%. cv = converter worth only the metal that does not spill; fi = field extractors in SustainedMInc (the model read 16-30 m/s of 330-850); fl = fi + PnConsNeed's longest job at its crew, not one hand. na/nb = several nanos asked at once (reverted, inert: energy-cut).
- **Result:** 15 games: won 0, lost 1, timeouts ahead 7, behind 7; income at 20 min x0.85 ours/theirs
- **Verdict:** fi: energy 7,600-8,200 at minute 16 (was 3,900-7,100, theirs 3,700-7,400); income model reads true. fl: constructor need tracks have (127/122, 82/74) instead of 2-5x short; army at minute 20 0.83 of theirs (fi 0.70, ng 0.70). Nanos still 11-27 to their 38-64: next. cv inert across games (0-10 converters either way) but correct. na/nb reverted.
- **Game build tested:** test-32279-1d0dc3b (15 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (15 games); Apexplant-lane-plant-standard = `65c713bba6+a41321e151f6` (3 games); Apexplant-lane-plant-standard = `65c713bba6+da33e2939dcc` (3 games); Apexplant-lane-plant-standard = `65c713bba6+f0d00af72c64` (3 games); Apexunlock-lane-unlock-standard = `65c713bba6+807192e090de` (3 games); Apexunlock-lane-unlock-standard = `65c713bba6+da33e2939dcc` (3 games)
- **Maps:** Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 15, 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x2.05 | 3808f5663a+9d4856ba76ea, 65c713bba6+f0d00af72c64 | `matches/20261219-021801-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.64 | 3808f5663a+9d4856ba76ea, 65c713bba6+f0d00af72c64 | `matches/20261219-021846-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.11 | 3808f5663a+9d4856ba76ea, 65c713bba6+f0d00af72c64 | `matches/20261219-021931-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.05 | 3808f5663a+9d4856ba76ea, 65c713bba6+a41321e151f6 | `matches/20261219-023133-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Full Metal Plate 1.7 | Cortex | None | 0 | w | 20.0 | x1.24 | 3808f5663a+9d4856ba76ea, 65c713bba6+a41321e151f6 | `matches/20261219-023218-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.77 | 3808f5663a+9d4856ba76ea, 65c713bba6+a41321e151f6 | `matches/20261219-023604-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Full Metal Plate 1.7 | Armada | None | 0 | l | 20.0 | x0.67 | 3808f5663a+9d4856ba76ea, 65c713bba6+807192e090de | `matches/20261219-023203-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.69 | 3808f5663a+9d4856ba76ea, 65c713bba6+807192e090de | `matches/20261219-023549-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Full Metal Plate 1.7 | Legion | None | 0 | L | 19.52 | - | 3808f5663a+9d4856ba76ea, 65c713bba6+807192e090de | `matches/20261219-023634-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Full Metal Plate 1.7 | Armada | None | 0 | w | 15.0 | x1.18 | 3808f5663a+9d4856ba76ea, 65c713bba6+da33e2939dcc | `matches/20261219-020251-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Full Metal Plate 1.7 | Cortex | None | 0 | w | 15.0 | x1.59 | 3808f5663a+9d4856ba76ea, 65c713bba6+da33e2939dcc | `matches/20261219-020336-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Full Metal Plate 1.7 | Legion | None | 0 | l | 15.0 | x0.59 | 3808f5663a+9d4856ba76ea, 65c713bba6+da33e2939dcc | `matches/20261219-020621-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Full Metal Plate 1.7 | Armada | None | 0 | w | 15.0 | x1.83 | 3808f5663a+9d4856ba76ea, 65c713bba6+da33e2939dcc | `matches/20261219-020331-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 13 | Full Metal Plate 1.7 | Cortex | None | 0 | w | 15.0 | x1.09 | 3808f5663a+9d4856ba76ea, 65c713bba6+da33e2939dcc | `matches/20261219-020516-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 14 | Full Metal Plate 1.7 | Legion | None | 0 | l | 15.0 | x0.70 | 3808f5663a+9d4856ba76ea, 65c713bba6+da33e2939dcc | `matches/20261219-020701-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.00 | 3.06 | - | worse, within noise (68% of resamples) |
| t2->4th moho (min) | 6.85 | 3.96 | 3.00 | worse, within noise (88% of resamples) |
| lab-job leaves/job | - | 0.63 | 0.00 | n/a |
| -income at T2 start | -75.04 | -219.30 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 6.28 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.35 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.67 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.27 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 2.09 | 1.68 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.07 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander about-turns, minutes 0-10 | 6.53 | 6.27 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.83 | 0.73 | - | ok |
| outlying extractors with no turret | 1.00 | 0.72 | 0.00 | worse, within noise (81% of resamples) |
| metal spilled from a full bank | 0.24 | 0.17 | - | worse, within noise (73% of resamples) |
| mean metal banked, minutes 2 to 15 | 3531.95 | 3859.25 | - | ok |
| second advanced plant framed before the first stood | 0.93 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.25 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.07 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -80.00 | -151.33 | - | worse, within noise (56% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 1.93 | 3.87 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 398.67 | 720.67 | - | ok |
| extractors short of the opponent at minute 5 | 7.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.07 | 10.73 | - | ok |
| walkers called back before reaching their site by minute 15 | 3.13 | 6.07 | - | ok |
| radar and construction turrets placed before the fourth generator | 6.67 | 8.47 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.87 | 9.98 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -0.07 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.13 | -0.13 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.20 | 0.20 | - | ok |
| nano turrets started beside two open nano frames | 8.93 | 44.60 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 11.85 | 15.99 | - | ok |
| basic plants framed by minute 6 | 4.53 | 4.07 | - | worse, within noise (80% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.31 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.53 | 2.53 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 73.67 | 19.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.11 | 2.56 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 114.47 | 95.61 | - | ok |
| economy metal with no gun reaching it | 0.84 | 0.71 | - | worse, within noise (64% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.20 | - | worse, within noise (86% of resamples) |
| raider repeat kills /10min | 2.17 | 1.07 | 0.00 | worse, within noise (64% of resamples) |
| their mex killed /10min (neg) | -0.30 | -5.81 | - | worse, within noise (78% of resamples) |
| their army / ours, 8-12 min | 0.29 | 0.11 | - | ok |
| lost per killed | 1.85 | 1.11 | - | worse, within noise (81% of resamples) |
| reclaimed / killed (neg) | -0.04 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -12.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.23 | - | FAIL (worse than release, 92% of resamples) |
| army joins fights late | 0.33 | 0.39 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 59.50 | 6.49 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.50 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.33 | 0.07 | 0.00 | worse, within noise (62% of resamples) |
| buildings killed with the commander away | 0.87 | 0.85 | - | ok |
| building metal killed beside an idle escort | 0.10 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.17 | 1.47 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.16 | 0.94 | 0.00 | worse, within noise (48% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.99 | 0.95 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.58 | 0.25 | 0.00 | FAIL (worse than release, 96% of resamples) |
| half-built frames left with nobody building | 8.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | 4.00 | 0.00 | ok, short of aim |
| share of energy spilled after minute 10 | 0.08 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | 2.00 | - | - | n/a |
| minutes with fighters owed and no air plant | 0.00 | 0.33 | 0.00 | ok |
| plant frames started within 90 s of another | 12.67 | 17.20 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.85 | 0.74 | 0.00 | worse, within noise (57% of resamples) |
| minutes until a lost extractor spot is retaken | 2.07 | 4.07 | - | ok |
| advanced constructor elections to repair or reclaim | 0.16 | 0.01 | - | worse, within noise (82% of resamples) |
| buildings killed unanswered | 0.12 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| costly building metal lost with the army away | 0.08 | 0.01 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.19 | - | ok |
| army idle in our base while their army is in it | 0.45 | 0.52 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 25.40 | 41.27 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 118.25 | 139.25 | - | ok |
| basic extractors standing at minute 4 (neg) | -9.53 | -16.93 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -4060.00 | -12245.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.47 | -9.96 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 23.73 | 10.80 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.21 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 8.27 | 8.13 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.93 | 3.87 | - | ok |
| defence under half its target while buildings die | 0.04 | 0.03 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.04 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.67 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.27 | 6.02 | 0.00 | ok, short of aim |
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
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.66 | 0.84 | - | ok |
| air kills worth less than the plane | 1.00 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.75 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.06 | 0.52 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.97 | 0.00 | ok, short of aim |
| ground given up share | 0.35 | 0.38 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.55 | -1.51 | - | ok |
| advanced lab copies before the gantry | 0.00 | 2.56 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.60 | 0.93 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.86 | - | worse, within noise (84% of resamples) |
| army share (neg) | 0.68 | 0.70 | - | ok |
| share of the game stalled on energy | 0.22 | 0.09 | - | FAIL (worse than release, 98% of resamples) |
| share of the first 4 minutes stalled on energy | 0.06 | 0.05 | - | ok |
| share of the game stalled on metal | 0.04 | 0.03 | - | ok |
| -log income at 20 | -6.29 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.50 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 1.83 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.07 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.40 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 10.75 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.04 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.00 | 0.06 | 0.00 | ok |
| their basic towers killed /10min (neg) | -0.10 | -0.83 | - | worse, within noise (69% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 7882.14 | 6292.86 | 0.00 | worse, within noise (69% of resamples) |
| games won or ahead | 0.27 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 15 games (15 of our seats, 15 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
