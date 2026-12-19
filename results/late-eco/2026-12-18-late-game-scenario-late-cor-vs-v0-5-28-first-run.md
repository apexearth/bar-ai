<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Late-game scenario late_cor vs v0.5.28 (first run)", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 1.5, "verdict": "Ours: 75k advanced guns, gantry, 95k T3 army, nuke silo, LRPC, 3k anti-nuke; kept 28k of 38k spawned metal to their 14k. Gap: 8.8k bombers with 73 metal of fighters."} -->
# Late-game scenario late_cor vs v0.5.28 (first run)

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** His ask: fast-forward both sides to a built-up late game and check the AI plays it well. Both start from the same minute-25 Cortex base for 15 minutes.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x1.50 ours/theirs
- **Verdict:** Ours: 75k advanced guns, gantry, 95k T3 army, nuke silo, LRPC, 3k anti-nuke; kept 28k of 38k spawned metal to their 14k. Gap: 8.8k bombers with 73 metal of fighters.
- **Game build tested:** test-32279-1d0dc3b (1 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexunlock-lane-unlock-standard = `06a9e8e5e0+351e13afd03d` (1 games)
- **Maps:** Supreme Isthmus v1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 17 min
- **Runs:** matches/scenario-dev/20261218-225633-late_cor
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v1.8 --minutes 17 --speed 20 --sides Cortex,Cortex --out C:\Users\apexe\WebstormProjects\bar-ai\matches\scenario-dev\20261218-225633-late_cor --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\scenario-dev\_engine-0 --timeout 420 --modoption dev_scenario=late_cor --modoption dev_scenario_units=0:corlab:1:s0:-100:-350:48:ai|0:coralab:1:s0:-100:0:48:ai|0:coravp:1:s0:-100:380:48:ai|0:corap:1:s0:-450:380:48:ai|0:cornanotc:8:s0:-260:0:64:ai|0:corfus:3:s0:-600:-300:160:ai|0:corestor:1:s0:-450:0:48:ai|0:cormstor:1:s0:-450:120:48:ai|0:corrad:1:s0:250:0:48:ai|0:cormoho:10:s0:0:0:48:spots|0:corhllt:2:s0:450:0:300:ai|0:corack:2:s0:100:-150:48:ai|0:coracv:1:s0:100:150:48:ai|0:corck:2:s0:150:-150:48:ai|0:corcv:2:s0:150:150:48:ai|0:corcan:8:s0:300:0:48:ai|0:cormort:6:s0:250:-150:48:ai|0:correap:4:s0:250:150:56:ai|1:corlab:1:s1:100:350:48:ai|1:coralab:1:s1:100:0:48:ai|1:coravp:1:s1:100:-380:48:ai|1:corap:1:s1:450:-380:48:ai|1:cornanotc:8:s1:260:0:64:ai|1:corfus:3:s1:600:300:160:ai|1:corestor:1:s1:450:0:48:ai|1:cormstor:1:s1:450:-120:48:ai|1:corrad:1:s1:-250:0:48:ai|1:cormoho:10:s1:0:0:48:spots|1:corhllt:2:s1:-450:0:300:ai|1:corack:2:s1:-100:150:48:ai|1:coracv:1:s1:-100:-150:48:ai|1:corck:2:s1:-150:150:48:ai|1:corcv:2:s1:-150:-150:48:ai|1:corcan:8:s1:-300:0:48:ai|1:cormort:6:s1:-250:150:48:ai|1:correap:4:s1:-250:-150:56:ai --modoption dev_scenario_spawn=90 --modoption dev_scenario_len=900 --modoption dev_scenario_coms=keep --modoption dev_scenario_los=normal --modoption dev_maxgameminutes=15.0833 --modoption debugcommands=27240:quitforce`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 15.08 | x1.50 | 06a9e8e5e0+351e13afd03d, 3808f5663a+9d4856ba76ea | `matches/scenario-dev/20261218-225633-late_cor` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.60 | 5.27 | - | ok |
| t2->4th moho (min) | 6.40 | 7.11 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.67 | 0.00 | n/a |
| -income at T2 start | - | - | - | n/a |
| adv plant frame x | - | 6.78 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 4660.00 | 0.00 | n/a |
| oldest plant order min | 1.78 | 1.83 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 2.00 | 5.00 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.16 | 0.26 | - | ok |
| outlying extractors with no turret | 0.20 | 0.41 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.04 | 0.11 | - | ok |
| mean metal banked, minutes 2 to 15 | 19925.65 | 19948.46 | - | ok |
| second advanced plant framed before the first stood | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 6.00 | 7.00 | - | ok |
| metal in ground guns at home by minute 5 | 750.00 | 5280.00 | - | ok |
| radars and ground guns standing by minute 2 | 5.00 | 6.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -6735.00 | -4480.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 0.00 | 0.00 | 0.00 | ok |
| advanced solar and nano metal started by minute 5 | 2900.00 | 2670.00 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 1.00 | 0.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 8.00 | 3.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 40.00 | 126.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 13.00 | 20.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.14 | 3.16 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -28.00 | -31.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -36.00 | -46.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 28.00 | 28.00 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 1.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 13.06 | 11.15 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 0.00 | 0.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.00 | 0.54 | 0.00 | ok |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 3270.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.31 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 77.00 | 73.33 | - | ok |
| economy metal with no gun reaching it | 0.08 | 0.04 | - | ok |
| gun metal guarding less than its cost | 0.72 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 8.57 | 7.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -17.14 | -8.57 | - | ok |
| their army / ours, 8-12 min | 0.95 | 1.09 | - | ok |
| lost per killed | 1.30 | 1.96 | - | ok |
| reclaimed / killed (neg) | -0.14 | -0.21 | - | FAIL (worse than release, 100% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -1.00 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.11 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.56 | - | ok |
| army joins fights late | 0.19 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 220.00 | 1.43 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 3.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 1.00 | 0.87 | - | FAIL (worse than release, 100% of resamples) |
| building metal killed beside an idle escort | 0.02 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 2.86 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.83 | 0.90 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.41 | 0.44 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | 0.00 | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.17 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.00 | 2.00 | 0.00 | ok |
| plant frames started within 90 s of another | 0.00 | 1.00 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | 19020.00 | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.93 | 1.00 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 2.85 | 2.12 | - | ok |
| advanced constructor elections to repair or reclaim | 0.42 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.00 | 0.02 | 0.00 | ok |
| costly building metal lost with the army away | 0.00 | 0.03 | 0.00 | ok |
| army off the line | 0.02 | 0.01 | - | ok |
| army idle in our base while their army is in it | - | 0.33 | - | n/a |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.99 | 0.37 | - | ok |
| -scouts and radar planes built /10min | -2.14 | -1.43 | - | ok |
| -army share in attack groups, min 10-20 | 0.32 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | 0.00 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 39.00 | 36.00 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 45.22 | 54.18 | - | ok |
| basic extractors standing at minute 4 (neg) | -1.00 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | - | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | -0.05 | -0.05 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.00 | 13.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.03 | 0.09 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 4.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 3.00 | 3.00 | - | ok |
| defence under half its target while buildings die | 0.13 | 0.40 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.50 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 1.06 | 1.96 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.17 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | 0.83 | - | ok |
| air kills worth less than the plane | 0.27 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.44 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.46 | 0.64 | 0.00 | ok, short of aim |
| ground given up share | 0.27 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.30 | -1.63 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 1.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | 0.32 | - | n/a |
| army share (neg) | 0.18 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.42 | 0.37 | - | ok |
| share of the first 4 minutes stalled on energy | 0.25 | 0.31 | - | ok |
| share of the game stalled on metal | 0.00 | 0.00 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.17 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.73 | 70.48 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.00 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.00 | 0.80 | 0.00 | ok |
| their basic towers killed /10min (neg) | -0.71 | 0.00 | - | ok |
| largest unit type, share of army metal | 0.14 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 7410.71 | 6692.86 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (23)** over 1 games (1 of our seats, 1 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
