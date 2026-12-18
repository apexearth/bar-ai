<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Full Metal Plate: field extractors no longer cancelled by the converter energy test", "games": 6, "W": 0, "L": 0, "w": 1, "l": 5, "inc20": 0.83, "verdict": "Instant extractor cancels 0 in 6 games (were 2-43). Minute-5 income ours/theirs 16.8/36.5 42.0/38.2 21.5/45.2 26.2/39.8 29.7/45.4 24.3/45.8; over the 12 bank-need games mean ~29 vs ~44 (before ~22). Still short: our labs make 4-8 constructors to v0.5.28's 10-14"} -->
# Full Metal Plate: field extractors no longer cancelled by the converter energy test

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** The DLL's converter task cancelled any unframed converter-type build while stored energy sat under 55%; metal-field extractors are queued as that type for their site, so the commander's second extractor was cancelled 34 times in one game. Fix exempts extractors. 5-minute games vs v0.5.28 at +50, Armada/Cortex/Legion; also runs the planner's bank-aware constructor need (uncommitted) and the repo-current DLL (lanes had run a 12-16 build two C++ commits behind)
- **Result:** 6 games: won 0, lost 0, timeouts ahead 1, behind 5; income at 20 min x0.83 ours/theirs
- **Verdict:** Instant extractor cancels 0 in 6 games (were 2-43). Minute-5 income ours/theirs 16.8/36.5 42.0/38.2 21.5/45.2 26.2/39.8 29.7/45.4 24.3/45.8; over the 12 bank-need games mean ~29 vs ~44 (before ~22). Still short: our labs make 4-8 constructors to v0.5.28's 10-14
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `b97dc57475+bf1d0d377ce1` (6 games)
- **Maps:** Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 5 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 5 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | l | 5.0 | x0.60 | 3808f5663a+9d4856ba76ea, b97dc57475+bf1d0d377ce1 | `matches/20261218-210521-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | w | 5.0 | x1.90 | 3808f5663a+9d4856ba76ea, b97dc57475+bf1d0d377ce1 | `matches/20261218-210606-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | l | 5.0 | x0.65 | 3808f5663a+9d4856ba76ea, b97dc57475+bf1d0d377ce1 | `matches/20261218-210651-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | l | 5.0 | x0.98 | 3808f5663a+9d4856ba76ea, b97dc57475+bf1d0d377ce1 | `matches/20261218-210739-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 5.0 | x0.61 | 3808f5663a+9d4856ba76ea, b97dc57475+bf1d0d377ce1 | `matches/20261218-210824-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | l | 5.0 | x0.76 | 3808f5663a+9d4856ba76ea, b97dc57475+bf1d0d377ce1 | `matches/20261218-210909-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | - | 0.00 | 0.00 | n/a |
| -income at T2 start | -17.23 | - | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | - | - | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 0.76 | 0.52 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 1.67 | 1.83 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 1.00 | 1.00 | - | ok |
| outlying extractors with no turret | - | - | 0.00 | n/a |
| metal spilled from a full bank | 0.12 | 0.10 | - | ok |
| mean metal banked, minutes 2 to 15 | 1152.22 | 1399.67 | - | ok |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.00 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | 0.00 | 0.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.67 | 8.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 191.67 | 908.33 | - | ok |
| extractors short of the opponent at minute 5 | 5.00 | 1.33 | 0.00 | worse, within noise (86% of resamples) |
| extractor trips dropped by minute 5 | 0.00 | 10.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.00 | 0.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 3.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.00 | 0.25 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 1.33 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 10.20 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| basic plants framed by minute 6 | 3.00 | 2.83 | - | ok |
| minutes with no radar standing (share of 3-25) | 1.00 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.51 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 1.00 | 1.00 | - | ok |
| gun metal guarding less than its cost | - | - | - | n/a |
| raider repeat kills /10min | - | - | 0.00 | n/a |
| their mex killed /10min (neg) | - | - | - | n/a |
| their army / ours, 8-12 min | - | - | - | n/a |
| lost per killed | 1.06 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -7.00 | -10.50 | - | FAIL (worse than release, 92% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | - | - | 0.00 | n/a |
| army lost outgunned | - | - | - | n/a |
| army joins fights late | - | - | - | n/a |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | - | - | - | n/a |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | - | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.00 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | 1.00 | 0.00 | ok, short of aim |
| tower frames started and never finished | - | - | 0.00 | n/a |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.17 | 0.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | - | - | 0.00 | n/a |
| minutes until a lost extractor spot is retaken | - | - | - | n/a |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | - | - | 0.00 | n/a |
| costly building metal lost with the army away | - | - | 0.00 | n/a |
| army off the line | 0.16 | 0.14 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.83 | 4.83 | - | FAIL (worse than release, 97% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | - | - | - | n/a |
| basic extractors standing at minute 4 (neg) | -12.50 | -16.17 | - | worse, within noise (89% of resamples) |
| army when the advanced lab starts (neg) | -520.00 | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | -3.76 | - | - | n/a |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 1.50 | 0.80 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.35 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | - | - | n/a |
| defence under half its target while buildings die | - | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | -0.28 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | - | - | 0.00 | n/a |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -2.18 | -1.74 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.79 | 0.82 | - | ok |
| share of the game stalled on energy | - | - | - | n/a |
| share of the first 4 minutes stalled on energy | 0.08 | 0.05 | - | ok |
| share of the game stalled on metal | - | - | - | n/a |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | - | - | 0.00 | n/a |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | 0.00 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.57 | - | worse, within noise (90% of resamples) |
| enemy buildings on our half, min 5-20 | - | - | 0.00 | n/a |
| their basic towers killed /10min (neg) | - | - | - | n/a |
| largest unit type, share of army metal | - | - | - | n/a |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | - | - | 0.00 | n/a |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (7)** over 6 games (6 of our seats, 6 release seats); 7 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
