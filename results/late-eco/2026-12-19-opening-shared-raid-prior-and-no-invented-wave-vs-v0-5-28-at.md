<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Opening: shared raid prior and no invented wave vs v0.5.28 at +0", "games": 8, "W": 0, "L": 0, "w": 1, "l": 7, "inc20": 0.73, "verdict": "Better from minute 8 on (Red Comet 4/9/12 -> 5/11/13, Tangerine 3/7/17 -> 7/11/18) but still a third behind v0.5.28. Our army metal at minute 5 is 650-715 to their 150-465: the next lead."} -->
# Opening: shared raid prior and no invented wave vs v0.5.28 at +0

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** 3-5 extractors at minute 5 to v0.5.28's 9-11. bs: the bare-extractor death prior divided over our bare extractors. bw: plus the front line priced against their real army only.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 1, behind 7; income at 20 min x0.73 ours/theirs
- **Verdict:** Better from minute 8 on (Red Comet 4/9/12 -> 5/11/13, Tangerine 3/7/17 -> 7/11/18) but still a third behind v0.5.28. Our army metal at minute 5 is 650-715 to their 150-465: the next lead.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `fd28f86187+50c479e22c6a` (4 games); Apexunlock-lane-unlock-standard = `fd28f86187+b382709f6cf0` (4 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 15 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.92 | 3808f5663a+9d4856ba76ea, fd28f86187+50c479e22c6a | `matches/20261219-081921-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 15.0 | x0.89 | 3808f5663a+9d4856ba76ea, fd28f86187+50c479e22c6a | `matches/20261219-082051-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 15.0 | x1.35 | 3808f5663a+9d4856ba76ea, fd28f86187+50c479e22c6a | `matches/20261219-082222-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.65 | 3808f5663a+9d4856ba76ea, fd28f86187+50c479e22c6a | `matches/20261219-082352-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.53 | 3808f5663a+9d4856ba76ea, fd28f86187+b382709f6cf0 | `matches/20261219-082626-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 15.0 | x0.73 | 3808f5663a+9d4856ba76ea, fd28f86187+b382709f6cf0 | `matches/20261219-082756-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 15.0 | x0.53 | 3808f5663a+9d4856ba76ea, fd28f86187+b382709f6cf0 | `matches/20261219-082927-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.56 | 3808f5663a+9d4856ba76ea, fd28f86187+b382709f6cf0 | `matches/20261219-083057-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.80 | 2.35 | - | ok |
| t2->4th moho (min) | 1.80 | 3.08 | 3.00 | ok |
| lab-job leaves/job | - | 0.12 | 0.00 | n/a |
| -income at T2 start | -28.39 | -32.43 | - | worse, within noise (62% of resamples) |
| adv plant frame x | - | 1.72 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.14 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.29 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.98 | 2.50 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.88 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.62 | 3.75 | - | FAIL (worse than release, 96% of resamples) |
| mex lost to ticks by 10 min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.56 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.69 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 197.06 | 523.76 | - | ok |
| second advanced plant framed before the first stood | 0.12 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 1.38 | 1.38 | - | ok |
| metal in ground guns at home by minute 5 | 123.75 | 211.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -393.12 | -328.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 4.12 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 0.00 | 92.50 | - | ok |
| extractors short of the opponent at minute 5 | 5.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.00 | - | worse, within noise (88% of resamples) |
| walkers called back before reaching their site by minute 15 | 19.38 | 60.88 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.88 | 0.75 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.34 | 2.50 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.50 | - | ok |
| nano turrets started beside two open nano frames | 0.25 | 1.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.66 | 4.87 | - | worse, within noise (60% of resamples) |
| basic plants framed by minute 6 | 1.12 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.49 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.12 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 250.62 | - | ok |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 87.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.39 | 0.20 | - | FAIL (worse than release, 97% of resamples) |
| gun metal guarding less than its cost | 0.54 | 0.67 | - | ok |
| raider repeat kills /10min | 5.54 | 5.09 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.21 | -8.57 | - | ok |
| their army / ours, 8-12 min | 0.58 | 0.52 | - | ok |
| lost per killed | 1.59 | 1.64 | - | ok |
| reclaimed / killed (neg) | -0.13 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.39 | - | ok |
| army joins fights late | 0.21 | 0.18 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 137.32 | 10.71 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.76 | - | ok |
| building metal killed beside an idle escort | 0.23 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.36 | 0.09 | 0.00 | worse, within noise (50% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.27 | 0.27 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.08 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.00 | 0.00 | 0.00 | ok |
| plant frames started within 90 s of another | 0.88 | 0.25 | 0.00 | worse, within noise (60% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.09 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.06 | 1.74 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.00 | - | n/a |
| buildings killed unanswered | 0.06 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.32 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.09 | - | ok |
| army idle in our base while their army is in it | 0.44 | 0.35 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -0.89 | -3.48 | - | worse, within noise (89% of resamples) |
| -army share in attack groups, min 10-20 | 0.10 | 0.16 | - | worse, within noise (54% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | 0.00 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.50 | 8.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 105.22 | 119.02 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.12 | -9.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -770.00 | -1050.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.80 | -8.78 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.12 | 2.75 | 0.00 | worse, within noise (64% of resamples) |
| share of started buildings dropped | 0.14 | 0.05 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.29 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.49 | 0.28 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.82 | 7.59 | 0.00 | worse, within noise (72% of resamples) |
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
| air metal lost, share of air trade | 0.67 | 0.38 | - | worse, within noise (80% of resamples) |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | 0.19 | 0.15 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.50 | -0.86 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.58 | 0.63 | - | worse, within noise (55% of resamples) |
| army share (neg) | 0.42 | 0.34 | - | ok |
| share of the game stalled on energy | 0.47 | 0.36 | - | FAIL (worse than release, 94% of resamples) |
| share of the first 4 minutes stalled on energy | 0.28 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.43 | 0.31 | - | FAIL (worse than release, 90% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.75 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.46 | 24.20 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.18 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.50 | 0.33 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.16 | -2.05 | - | worse, within noise (73% of resamples) |
| largest unit type, share of army metal | 0.51 | 0.36 | - | FAIL (worse than release, 97% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 39.29 | 407.14 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 8 games (8 of our seats, 8 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
