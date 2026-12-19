<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Normal maps: the committed f87fe74b build, eight more games", "games": 8, "W": 1, "L": 0, "w": 1, "l": 6, "inc20": 0.36, "verdict": "Behind: minute 20 mean ~158 over the 11 timeouts (control 195); Isthmus as Cortex 29 (advanced solar at 3.4 min, 6 extractors at minute 8)"} -->
# Normal maps: the committed f87fe74b build, eight more games

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** 1v1 vs BARb hard +50, 20 min, Tangerine, Comet, Carrot, Isthmus, both sides. Confirmation of f87fe74b beyond its first four
- **Result:** 8 games: won 1, lost 0, timeouts ahead 1, behind 6; income at 20 min x0.36 ours/theirs
- **Verdict:** Behind: minute 20 mean ~158 over the 11 timeouts (control 195); Isthmus as Cortex 29 (advanced solar at 3.4 min, 6 extractors at minute 8)
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `f87fe74b62+16eae5016402` (4 games); Apexunlock-lane-unlock-standard = `49705811eb+06476c602b48` (4 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada/Cortex, Cortex/Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 20 --handicap 50 --speed 20 --sides Cortex,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.73 | ?, f87fe74b62+16eae5016402 | `matches/20261218-233746-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.29 | ?, f87fe74b62+16eae5016402 | `matches/20261218-233934-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.46 | ?, f87fe74b62+16eae5016402 | `matches/20261218-234112-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Cortex/Armada | None | 0 | l | 20.0 | x0.02 | ?, f87fe74b62+16eae5016402 | `matches/20261218-234301-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Armada/Cortex | None | 0 | l | 20.0 | x0.46 | 49705811eb+06476c602b48, ? | `matches/20261218-233846-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada/Cortex | None | 0 | l | 20.0 | x0.83 | 49705811eb+06476c602b48, ? | `matches/20261218-234036-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Armada/Cortex | None | 0 | W | 12.64 | - | 49705811eb+06476c602b48, ? | `matches/20261218-234221-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Armada/Cortex | None | 0 | l | 20.0 | x0.33 | 49705811eb+06476c602b48, ? | `matches/20261218-234335-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.73 | 7.47 | - | ok |
| t2->4th moho (min) | 4.31 | 7.47 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -46.77 | -47.73 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.86 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 3130.00 | - | 0.00 | n/a |
| oldest plant order min | 2.08 | - | - | n/a |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.62 | 3.88 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 1.88 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractors with no turret reaching them | 0.68 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.80 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.01 | - | worse, within noise (57% of resamples) |
| mean metal banked, minutes 2 to 15 | 691.47 | - | - | n/a |
| second advanced plant framed before the first stood | 0.25 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.38 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 32.50 | 108.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -31.25 | -431.88 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.75 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 308.75 | 521.25 | - | ok |
| extractors short of the opponent at minute 5 | 2.00 | 0.25 | 0.00 | worse, within noise (85% of resamples) |
| extractor trips dropped by minute 5 | 0.25 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 23.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.38 | 0.00 | - | worse, within noise (88% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.17 | 0.00 | - | worse, within noise (66% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 3.38 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| nano turrets started beside two open nano frames | 3.50 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.92 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.59 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 31.88 | 66.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.39 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 143.30 | - | - | n/a |
| economy metal with no gun reaching it | 0.45 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.55 | - | ok |
| raider repeat kills /10min | 12.90 | 2.60 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.56 | -15.45 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.82 | - | - | n/a |
| lost per killed | 2.71 | 0.89 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.34 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.35 | - | worse, within noise (57% of resamples) |
| army joins fights late | 0.20 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 107.69 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.67 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.64 | - | - | n/a |
| building metal killed beside an idle escort | 0.29 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.12 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.44 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.93 | 0.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.31 | 0.15 | 0.00 | worse, within noise (87% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.10 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.12 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.07 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.93 | 1.75 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.67 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.32 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.03 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.04 | - | ok |
| minutes without a land lab | 0.13 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.62 | 14.38 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 100.30 | 130.75 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.75 | -5.50 | - | FAIL (worse than release, 97% of resamples) |
| army when the advanced lab starts (neg) | -2617.50 | -4017.50 | - | worse, within noise (86% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.63 | -9.09 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.12 | 2.50 | 0.00 | FAIL (worse than release, 93% of resamples) |
| share of started buildings dropped | 0.08 | 0.03 | 0.00 | worse, within noise (77% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.50 | 1.12 | - | ok |
| defence under half its target while buildings die | 0.49 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.54 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 13.66 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.57 | - | - | n/a |
| air kills worth less than the plane | 0.57 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.13 | - | 0.00 | n/a |
| ground given up share | 0.37 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.10 | -1.89 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.62 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.55 | - | ok |
| army share (neg) | 0.46 | 0.33 | - | ok |
| share of the game stalled on energy | 0.41 | 0.30 | - | worse, within noise (73% of resamples) |
| share of the first 4 minutes stalled on energy | 0.24 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.34 | 0.18 | - | worse, within noise (88% of resamples) |
| -log income at 20 | -4.85 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.06 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.92 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.56 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.52 | - | worse, within noise (60% of resamples) |
| enemy buildings on our half, min 5-20 | 1.09 | 0.27 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.94 | -3.68 | - | FAIL (worse than release, 90% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.28 | - | worse, within noise (58% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 355.67 | 894.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 8 games (8 of our seats, 8 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
