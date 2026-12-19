<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Regression check vs v0.5.28, four maps: today's build (a1af374a)", "games": 8, "W": 0, "L": 0, "w": 3, "l": 5, "inc20": 1.0, "verdict": "Not worse than the beta: 3 ahead / 5 behind, income at 20 min x1.00 (beta x0.54, 2 wins / 6 behind). Tangerine behind in both games of both builds."} -->
# Regression check vs v0.5.28, four maps: today's build (a1af374a)

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** He asked whether recent changes made the code worse. Today's committed build and the beta build on his lane (scripts 00:26, DLL 00:33, 12-19) each played 8 games vs v0.5.28 on the same four maps (Red Comet, Tangerine, Supreme Isthmus v1.8, Comet Catcher), Cortex, +0, 20 minutes, launched together.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 3, behind 5; income at 20 min x1.00 ours/theirs
- **Verdict:** Not worse than the beta: 3 ahead / 5 behind, income at 20 min x1.00 (beta x0.54, 2 wins / 6 behind). Tangerine behind in both games of both builds.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `a1af374a90+16eae5016402` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x10.89 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173035-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.87 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173205-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x1.39 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173335-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.27 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173505-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.50 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173635-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.68 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173805-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.61 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-173936-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.29 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-174106-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.62 | 2.86 | - | worse, within noise (80% of resamples) |
| t2->4th moho (min) | 5.90 | 4.92 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -30.84 | -32.83 | - | ok |
| adv plant frame x | - | 1.28 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.12 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.75 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | 25.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.51 | 3.15 | - | ok |
| no t2 by minute 20 | 0.25 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 2.19 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.88 | 3.38 | - | FAIL (worse than release, 95% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.51 | 0.28 | - | FAIL (worse than release, 99% of resamples) |
| outlying extractors with no turret | 0.61 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.04 | - | ok |
| mean metal banked, minutes 2 to 15 | 234.79 | 800.64 | - | ok |
| second advanced plant framed before the first stood | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.50 | 0.00 | ok |
| ground guns at home by minute 5 | 1.00 | 1.38 | - | ok |
| metal in ground guns at home by minute 5 | 90.00 | 211.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.62 | 0.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -601.88 | -258.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.12 | 5.12 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 57.50 | 138.75 | - | ok |
| extractors short of the opponent at minute 5 | 5.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.00 | - | worse, within noise (79% of resamples) |
| walkers called back before reaching their site by minute 15 | 15.38 | 56.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.62 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.87 | 2.28 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 4.00 | 5.00 | - | ok |
| nano turrets started beside two open nano frames | 0.12 | 2.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 7.34 | 3.34 | - | worse, within noise (85% of resamples) |
| basic plants framed by minute 6 | 1.50 | 1.12 | - | worse, within noise (64% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.51 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.38 | 0.62 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 60.00 | 213.75 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 195.00 | 224.70 | - | ok |
| economy metal with no gun reaching it | 0.40 | 0.19 | - | FAIL (worse than release, 97% of resamples) |
| gun metal guarding less than its cost | 0.51 | 0.60 | - | ok |
| raider repeat kills /10min | 6.31 | 9.86 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -11.19 | -9.17 | - | ok |
| their army / ours, 8-12 min | 0.41 | 0.79 | - | ok |
| lost per killed | 1.45 | 1.38 | - | ok |
| reclaimed / killed (neg) | -0.28 | -0.20 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.46 | - | ok |
| army joins fights late | 0.25 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 179.75 | 13.12 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.82 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.73 | - | worse, within noise (86% of resamples) |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.44 | 0.83 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.88 | 0.90 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.22 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.50 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.50 | 2.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.88 | 0.12 | 0.00 | worse, within noise (67% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.16 | 0.09 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.39 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 3.50 | 2.38 | - | worse, within noise (63% of resamples) |
| advanced constructor elections to repair or reclaim | 0.40 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.06 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.44 | 0.38 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -10.12 | -9.44 | - | ok |
| -army share in attack groups, min 10-20 | 0.18 | 0.18 | - | ok |
| -fighters guarding per bomber sortie | -0.12 | -0.25 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.25 | 7.62 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 96.41 | 127.45 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.12 | -9.12 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1070.00 | -1467.50 | - | worse, within noise (65% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.17 | -11.52 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.00 | 7.38 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.07 | 0.08 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.25 | 0.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.86 | 1.12 | - | worse, within noise (75% of resamples) |
| defence under half its target while buildings die | 0.24 | 0.28 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | 0.43 | 0.00 | ok |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.50 | 13.06 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.65 | 0.72 | - | ok |
| air kills worth less than the plane | 0.46 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.27 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| ground given up share | 0.17 | 0.16 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.64 | -1.07 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.78 | - | worse, within noise (80% of resamples) |
| army share (neg) | 0.38 | 0.35 | - | ok |
| share of the game stalled on energy | 0.58 | 0.47 | - | worse, within noise (81% of resamples) |
| share of the first 4 minutes stalled on energy | 0.31 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.51 | 0.33 | - | FAIL (worse than release, 96% of resamples) |
| -log income at 20 | -4.30 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.75 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.14 | 31.65 | - | ok |
| same costly building started again unpaid /10min | 0.38 | 0.56 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.55 | 1.20 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.19 | -2.57 | - | ok |
| largest unit type, share of army metal | 0.30 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 272.50 | 540.28 | 0.00 | ok, short of aim |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (19)** over 8 games (8 of our seats, 8 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
