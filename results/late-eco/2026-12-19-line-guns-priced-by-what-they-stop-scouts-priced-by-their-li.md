<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Line guns priced by what they stop; scouts priced by their life", "games": 3, "W": 0, "L": 0, "w": 2, "l": 1, "inc20": 1.66, "verdict": "ls vs v0.5.28 at +0 (Red Comet, Isthmus, Tangerine): Red Comet won on the board (21 extractors and 17k army to their 0 at minute 25; lost in hk and hc), Isthmus 56 vs 45 extractors, Tangerine 21 vs 29. Advanced gun share 0.11 (0.00 before; release 0.31). Scouts 3.3/10min (0.8 before; release 23): still short, the watch price sits under army bids. Contract FAIL count 11 (22 before). 3 games."} -->
# Line guns priced by what they stop; scouts priced by their life

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** His 8v8 (12-19): no heavy defences in 35 minutes with ~40 fusions, and too few scouts to see their armies. Contract checks first: advanced share of gun metal after T2 (ours 0 vs v0.5.28 0.26-0.47), scouts and radar planes per 10 min (ours 0.8-4 vs 15-19). Front-line slots credited every gun with the slot's whole leak, so the cheapest light tower won every slot; now each slot offers the gun closing the most of their army's wave (their army at our share, in light-tower kill) per cost, at the market's TeamObsShare for a basic tower an affordable advanced gun outclasses. Scouts: any enemy fighter zeroed every scout (ScoutsDie) and ground scouts were never watchers; now priced by the type's measured life, ground scouts included (watch and early-ball sweep).
- **Result:** 3 games: won 0, lost 0, timeouts ahead 2, behind 1; income at 20 min x1.66 ours/theirs
- **Verdict:** ls vs v0.5.28 at +0 (Red Comet, Isthmus, Tangerine): Red Comet won on the board (21 extractors and 17k army to their 0 at minute 25; lost in hk and hc), Isthmus 56 vs 45 extractors, Tangerine 21 vs 29. Advanced gun share 0.11 (0.00 before; release 0.31). Scouts 3.3/10min (0.8 before; release 23): still short, the watch price sits under army bids. Contract FAIL count 11 (22 before). 3 games.
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexunlock-lane-unlock-standard = `d0987419a1+4b89a072e70f` (3 games)
- **Maps:** Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x5.28 | 3808f5663a+9d4856ba76ea, d0987419a1+4b89a072e70f | `matches/20261219-061558-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 25.0 | x1.08 | 3808f5663a+9d4856ba76ea, d0987419a1+4b89a072e70f | `matches/20261219-061728-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 25.0 | x0.81 | 3808f5663a+9d4856ba76ea, d0987419a1+4b89a072e70f | `matches/20261219-061858-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.60 | 2.52 | - | worse, within noise (74% of resamples) |
| t2->4th moho (min) | 7.54 | 6.40 | 3.00 | worse, within noise (70% of resamples) |
| lab-job leaves/job | - | 0.56 | 0.00 | n/a |
| -income at T2 start | -53.50 | -33.98 | - | ok |
| adv plant frame x | - | 1.25 | 1.50 | n/a |
| near-done /10k built | 0.05 | 0.24 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 220.75 | - | 0.00 | n/a |
| oldest plant order min | 3.86 | 2.20 | - | worse, within noise (69% of resamples) |
| no t2 by minute 20 | 0.00 | 0.33 | - | ok |
| frozen minutes | 0.00 | 0.67 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.67 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.00 | 4.00 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.46 | 0.37 | - | ok |
| outlying extractors with no turret | 0.58 | 0.50 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.06 | - | ok |
| mean metal banked, minutes 2 to 15 | 266.76 | 495.17 | - | ok |
| second advanced plant framed before the first stood | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.33 | 0.00 | ok |
| ground guns at home by minute 5 | 1.33 | 0.67 | - | ok |
| metal in ground guns at home by minute 5 | 120.00 | 95.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.67 | 0.67 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -560.00 | -115.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.00 | 6.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 76.67 | 246.67 | - | ok |
| extractors short of the opponent at minute 5 | 4.33 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 0.67 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 4.33 | 52.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.33 | 0.33 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.89 | 2.01 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -5.50 | - | worse, within noise (68% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -6.50 | - | worse, within noise (72% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 12.33 | 7.33 | - | worse, within noise (87% of resamples) |
| nano turrets started beside two open nano frames | 6.00 | 7.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 9.89 | 2.96 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.33 | 1.00 | - | worse, within noise (70% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.33 | 0.24 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 1.00 | 1.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 265.00 | 290.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.41 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.67 | 0.67 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 230.67 | 235.50 | - | ok |
| economy metal with no gun reaching it | 0.43 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.63 | 0.75 | - | ok |
| raider repeat kills /10min | 5.42 | 13.06 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -11.53 | -4.72 | - | ok |
| their army / ours, 8-12 min | 0.59 | 0.56 | - | ok |
| lost per killed | 1.17 | 3.09 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.21 | - | ok |
| bare-hands minutes | 0.00 | 0.67 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (72% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.09 | 0.05 | 0.00 | worse, within noise (86% of resamples) |
| army lost outgunned | 0.31 | 0.42 | - | ok |
| army joins fights late | 0.20 | 0.17 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 391.11 | 27.36 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.97 | 7.93 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.70 | - | ok |
| building metal killed beside an idle escort | 0.12 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.56 | 0.14 | 0.00 | worse, within noise (60% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.83 | 1.81 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.94 | 0.79 | 0.00 | worse, within noise (81% of resamples) |
| tower frames started and never finished | 0.11 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.00 | 1.33 | 0.00 | ok |
| plant frames started within 90 s of another | 1.67 | 0.33 | 0.00 | FAIL (worse than release, 96% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.05 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.82 | 0.68 | 0.00 | worse, within noise (73% of resamples) |
| minutes until a lost extractor spot is retaken | 5.52 | 5.48 | - | ok |
| advanced constructor elections to repair or reclaim | 0.95 | - | - | n/a |
| buildings killed unanswered | 0.03 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.53 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.11 | 0.31 | - | worse, within noise (63% of resamples) |
| -scouts and radar planes built /10min | -3.33 | -23.33 | - | FAIL (worse than release, 95% of resamples) |
| minutes without a land lab | 0.00 | 2.16 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.00 | 7.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.14 | 139.29 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.67 | -8.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1500.00 | -2232.50 | - | worse, within noise (44% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.34 | -9.35 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.00 | 11.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.03 | 0.13 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 2.00 | 1.50 | - | ok |
| defence under half its target while buildings die | 0.08 | 0.39 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 1.10 | 0.00 | ok |
| wiped bomber runs | 0.62 | 0.25 | 0.00 | worse, within noise (89% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.85 | 7.14 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.74 | 0.62 | - | worse, within noise (76% of resamples) |
| air kills worth less than the plane | 0.83 | 0.73 | - | worse, within noise (75% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.26 | 0.47 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.20 | 0.19 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.20 | 0.00 | worse, within noise (61% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.76 | -0.97 | - | worse, within noise (74% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.65 | - | ok |
| army share (neg) | 0.31 | 0.26 | - | ok |
| share of the game stalled on energy | 0.63 | 0.60 | - | ok |
| share of the first 4 minutes stalled on energy | 0.31 | 0.11 | - | worse, within noise (87% of resamples) |
| share of the game stalled on metal | 0.59 | 0.49 | - | worse, within noise (60% of resamples) |
| -log income at 20 | -4.35 | -4.42 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.67 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.03 | 29.04 | - | ok |
| same costly building started again unpaid /10min | 0.42 | 1.25 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.37 | 0.63 | - | FAIL (worse than release, 96% of resamples) |
| enemy buildings on our half, min 5-20 | 1.08 | 1.79 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.17 | -1.39 | - | ok |
| largest unit type, share of army metal | 0.37 | 0.40 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 35.83 | 254.17 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 3 games (3 of our seats, 3 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
