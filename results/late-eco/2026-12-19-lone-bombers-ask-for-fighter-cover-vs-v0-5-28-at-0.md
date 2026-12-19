<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Lone bombers ask for fighter cover vs v0.5.28 at +0", "games": 2, "W": 0, "L": 1, "w": 0, "l": 1, "inc20": 0.29, "verdict": "The call fires on every solo run (13 and 6), but these 1v1s held no fighters to send. Red Comet lost at 26; Tangerine to the time limit; the Isthmus game did not start (wrong map name). Needs team games against heavy air."} -->
# Lone bombers ask for fighter cover vs v0.5.28 at +0

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** His 8v8: bombers flew alone with fighters at home. A bomber released outside a wave now calls Air::Cover.
- **Result:** 2 games: won 0, lost 1, timeouts ahead 0, behind 1; income at 20 min x0.29 ours/theirs
- **Verdict:** The call fires on every solo run (13 and 6), but these 1v1s held no fighters to send. Red Comet lost at 26; Tangerine to the time limit; the Isthmus game did not start (wrong map name). Needs team games against heavy air.
- **Game build tested:** test-32279-1d0dc3b (2 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexunlock-lane-unlock-standard = `06a9e8e5e0+ec91fd729f80` (2 games)
- **Maps:** Red Comet Remake 1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 26.11 | x0.16 | 06a9e8e5e0+ec91fd729f80, 3808f5663a+9d4856ba76ea | `matches/20261219-064620-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 30.0 | x0.54 | 06a9e8e5e0+ec91fd729f80, 3808f5663a+9d4856ba76ea | `matches/20261219-064920-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.01 | 5.05 | - | ok |
| t2->4th moho (min) | 7.73 | 9.34 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.21 | 0.00 | n/a |
| -income at T2 start | -31.22 | -37.61 | - | worse, within noise (75% of resamples) |
| adv plant frame x | - | 1.47 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.21 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 1.00 | 1.00 | 0.00 | ok, short of aim |
| base lost /covered min | 248.75 | - | 0.00 | n/a |
| oldest plant order min | 3.87 | 3.47 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.50 | 2.75 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.00 | 4.00 | - | worse, within noise (74% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.50 | 0.00 | ok |
| extractors with no turret reaching them | 0.31 | 0.29 | - | ok |
| outlying extractors with no turret | 0.40 | 0.35 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 179.27 | 686.75 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| no anti-air standing when enemy air came | 0.50 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.50 | 1.00 | - | worse, within noise (76% of resamples) |
| metal in ground guns at home by minute 5 | 225.00 | 90.00 | - | worse, within noise (74% of resamples) |
| radars and ground guns standing by minute 2 | 1.00 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -430.00 | -210.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 0.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.00 | 5.00 | 0.00 | worse, within noise (80% of resamples) |
| advanced solar and nano metal started by minute 5 | 0.00 | 0.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 1.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 15.00 | 51.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 6.00 | 1.00 | - | worse, within noise (72% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.89 | 2.20 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.00 | 7.00 | - | ok |
| nano turrets started beside two open nano frames | 5.50 | 3.50 | - | worse, within noise (73% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 7.26 | 5.45 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 1.50 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.50 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 1.00 | 0.00 | - | worse, within noise (73% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 312.50 | 145.00 | - | worse, within noise (73% of resamples) |
| constructors owed an escort that hold one (neg) | -0.33 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | - | 153.00 | - | n/a |
| economy metal with no gun reaching it | 0.34 | 0.24 | - | ok |
| gun metal guarding less than its cost | 0.58 | 0.55 | - | ok |
| raider repeat kills /10min | 11.90 | 7.73 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.60 | -8.67 | - | ok |
| their army / ours, 8-12 min | 0.37 | 0.71 | - | ok |
| lost per killed | 2.85 | 0.96 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.25 | - | ok |
| bare-hands minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.40 | - | ok |
| army joins fights late | 0.18 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 368.44 | 16.04 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.40 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.78 | 0.85 | - | ok |
| building metal killed beside an idle escort | 0.10 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.76 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.58 | 0.36 | 0.00 | worse, within noise (76% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.68 | 0.00 | worse, within noise (73% of resamples) |
| tower frames started and never finished | 0.20 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.12 | 0.06 | 0.00 | worse, within noise (76% of resamples) |
| wind and solars standing past minute 25 beside fusion | 23.00 | 31.00 | 0.00 | ok, short of aim |
| fusions standing at the first advanced fusion | 1.00 | - | - | n/a |
| minutes with fighters owed and no air plant | 2.00 | 1.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.50 | 0.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.25 | - | worse, within noise (72% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.53 | 0.27 | 0.00 | worse, within noise (76% of resamples) |
| minutes until a lost extractor spot is retaken | 4.07 | 6.12 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.00 | - | n/a |
| buildings killed unanswered | 0.11 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.17 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.61 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.24 | - | worse, within noise (75% of resamples) |
| -scouts and radar planes built /10min | -1.17 | -11.43 | - | worse, within noise (74% of resamples) |
| -army share in attack groups, min 10-20 | 0.00 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.58 | -0.31 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.50 | 8.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 100.44 | 128.00 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -8.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2017.50 | -1470.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.96 | -10.01 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.50 | 12.50 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.12 | 0.08 | 0.00 | worse, within noise (74% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 1.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.00 | 1.50 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.36 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 2.26 | 0.00 | ok |
| wiped bomber runs | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.50 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.80 | 4.28 | 0.00 | worse, within noise (72% of resamples) |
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
| air metal lost, share of air trade | 0.66 | 0.60 | - | worse, within noise (74% of resamples) |
| air kills worth less than the plane | 0.65 | 0.65 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.21 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.12 | 0.33 | 0.00 | ok, short of aim |
| ground given up share | 0.31 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.12 | -1.54 | - | worse, within noise (77% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 28.00 | 25.78 | - | worse, within noise (74% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.76 | - | ok |
| army share (neg) | 0.46 | 0.35 | - | ok |
| share of the game stalled on energy | 0.64 | 0.57 | - | worse, within noise (78% of resamples) |
| share of the first 4 minutes stalled on energy | 0.43 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.57 | 0.40 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -3.55 | -4.78 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 6.80 | 6.39 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 50.34 | - | ok |
| same costly building started again unpaid /10min | 0.17 | 0.18 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.32 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 4.38 | 0.31 | 0.00 | worse, within noise (79% of resamples) |
| their basic towers killed /10min (neg) | -2.40 | -8.83 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 148.08 | 204.95 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 2 games (2 of our seats, 2 release seats); 38 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
