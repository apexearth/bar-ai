<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "1v1 vs BARb hard: economy builds scored by their share of the best saving", "games": 8, "W": 2, "L": 2, "w": 1, "l": 3, "inc20": 0.8, "verdict": "Late fixed, early hurt: small generators past minute 25 86 -> 43, energy spilled after minute 10 25% -> 6%, fusions at the first advanced fusion 14.7 -> 3.3; but income at minute 8 32 -> 21 and at minute 14 95 -> 70 (energy starts before minute 15 20 -> 15); W2 L2 T4. Replaced by a ramp on the build's own seconds"} -->
# 1v1 vs BARb hard: economy builds scored by their share of the best saving

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Extractor, generator, upgrade, geo and nano rows score rowM x (base - eta)/(base - etaMin); plants and tech keep the ratio; with air, reclaim-by-starts and reach
- **Result:** 8 games: won 2, lost 2, timeouts ahead 1, behind 3; income at 20 min x0.80 ours/theirs
- **Verdict:** Late fixed, early hurt: small generators past minute 25 86 -> 43, energy spilled after minute 10 25% -> 6%, fusions at the first advanced fusion 14.7 -> 3.3; but income at minute 8 32 -> 21 and at minute 14 95 -> 70 (energy starts before minute 15 20 -> 15); W2 L2 T4. Replaced by a ramp on the build's own seconds
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `9ddeadd3ed+b8118e841b1f` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | W | 39.74 | x0.67 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-173207-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 30.23 | x0.85 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-173639-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | w | 40.0 | x1.47 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-173910-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 40.0 | x0.51 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-174409-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 28.75 | x2.33 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-174853-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 40.0 | x0.52 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-175141-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 40.0 | x0.74 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-175528-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 37.66 | x0.44 | 9ddeadd3ed+b8118e841b1f, ? | `matches/20261218-180129-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.48 | 25.89 | - | ok |
| t2->4th moho (min) | 6.99 | 25.89 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -40.35 | -39.38 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.75 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 170.00 | - | 0.00 | n/a |
| oldest plant order min | 2.89 | - | - | n/a |
| no t2 by minute 20 | 0.25 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.88 | 0.00 | - | worse, within noise (83% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| commander about-turns, minutes 0-10 | 5.50 | 3.25 | - | FAIL (worse than release, 91% of resamples) |
| mex lost to ticks by 10 min | 1.50 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractors with no turret reaching them | 0.56 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.65 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 865.91 | - | - | n/a |
| second advanced plant framed before the first stood | 0.88 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.75 | 1.12 | - | ok |
| metal in ground guns at home by minute 5 | 65.62 | 98.12 | - | ok |
| radars and ground guns standing by minute 2 | 0.12 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -75.00 | -335.00 | - | FAIL (worse than release, 98% of resamples) |
| anti-nukes short of their volley for a minute | 0.50 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 5.14 | 1.43 | 0.00 | worse, within noise (84% of resamples) |
| minutes 4-12 with nothing raiding | 4.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 178.75 | 402.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.75 | 0.12 | 0.00 | worse, within noise (78% of resamples) |
| extractor trips dropped by minute 5 | 0.25 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 30.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.38 | 0.00 | - | worse, within noise (63% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.30 | 0.00 | - | worse, within noise (85% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.12 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.12 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 9.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 4.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 6.78 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.44 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 1.62 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.29 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 133.83 | - | - | n/a |
| economy metal with no gun reaching it | 0.28 | 0.06 | - | FAIL (worse than release, 98% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.41 | - | ok |
| raider repeat kills /10min | 22.84 | 4.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.34 | -19.81 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.97 | - | - | n/a |
| lost per killed | 2.75 | 0.62 | - | FAIL (worse than release, 93% of resamples) |
| reclaimed / killed (neg) | -0.27 | -0.06 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.47 | 0.17 | - | FAIL (worse than release, 99% of resamples) |
| army joins fights late | 0.25 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 180.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.73 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.90 | - | - | n/a |
| building metal killed beside an idle escort | 0.10 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.56 | 0.03 | 0.00 | FAIL (worse than release, 99% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.37 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.28 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 2.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.00 | 4.67 | 0.00 | worse, within noise (58% of resamples) |
| share of energy spilled after minute 10 | 0.06 | 0.11 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 43.15 | 28.39 | 0.00 | FAIL (worse than release, 94% of resamples) |
| fusions standing at the first advanced fusion | 3.33 | 4.29 | - | ok |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 7.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 1525.00 | 675.00 | 0.00 | worse, within noise (59% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.11 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.22 | 6.11 | - | ok |
| advanced constructor elections to repair or reclaim | 0.42 | - | - | n/a |
| buildings killed unanswered | 0.16 | 0.30 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.14 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.38 | 11.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.67 | 131.03 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -5.62 | - | worse, within noise (89% of resamples) |
| army when the advanced lab starts (neg) | -1112.50 | -3935.00 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.10 | -9.51 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 16.00 | 7.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.04 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 5.25 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| advanced plants standing before the first gantry | 2.75 | 1.25 | - | FAIL (worse than release, 92% of resamples) |
| defence under half its target while buildings die | 0.33 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.75 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| minutes without a converter | 3.66 | - | 0.00 | n/a |
| wiped bomber runs | 0.39 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 3.45 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | 0.33 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.52 | 1.00 | - | ok |
| air kills worth less than the plane | 0.41 | - | - | n/a |
| strike wing size at first contact (neg) | -4.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 1.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.26 | 1.00 | 0.00 | ok, short of aim |
| ground given up share | 0.38 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.29 | -2.39 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 39.00 | 38.00 | - | ok |
| ground cleared then not built on | 0.38 | 0.00 | 0.00 | worse, within noise (58% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.49 | - | ok |
| army share (neg) | 0.47 | 0.46 | - | ok |
| share of the game stalled on energy | 0.32 | 0.36 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.02 | - | FAIL (worse than release, 96% of resamples) |
| share of the game stalled on metal | 0.23 | 0.11 | - | worse, within noise (88% of resamples) |
| -log income at 20 | -4.89 | -5.14 | - | worse, within noise (66% of resamples) |
| water-only weapons share against a fleet (neg) | 0.05 | 0.07 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 12.42 | - | - | n/a |
| heaviest units standing idle, longest min | 0.80 | 0.36 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 2.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | -0.67 | - | n/a |
| large sites open, seconds of income | 4.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.08 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.55 | - | FAIL (worse than release, 99% of resamples) |
| enemy buildings on our half, min 5-20 | 1.95 | 0.78 | 0.00 | worse, within noise (59% of resamples) |
| their basic towers killed /10min (neg) | -3.88 | -5.31 | - | worse, within noise (66% of resamples) |
| largest unit type, share of army metal | 0.18 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2144.38 | 1519.08 | 0.00 | worse, within noise (42% of resamples) |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (36)** over 8 games (8 of our seats, 8 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
