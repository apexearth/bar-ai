<!-- meta {"date": "2026-12-05", "topic": "armynet", "title": "Battle Blitz 1v1: the s1-30k model army against v0.5.23's rules army, with the stand head's choices and the loss turns", "games": 16, "W": 0, "L": 16, "w": 0, "l": 0, "inc20": null, "verdict": "The model lost all 16, in both seatings, by game over at 11-20 min. Incomes were level to minute 4 (at minute 2 the model was more than 10% behind in 2 of 16); the gap opened between minutes 4 and 6 with the army's (minute 6: behind in 14 of 16, median 0.69 of the rules seat's income). The first version of this page read a minute-2 income turn from shortfalls of a few m/s. The stand head left a force as it stood in 98.6% of its free readings and 94.4% in contact, but it did the same on Comet Catcher 1v1 (98.7% and 96.5%), where 6 of 16 games reached the cap, so the none share alone does not explain Blitz. Whether 98.6% is too high needs the player rate at serve cadence, not yet measured"} -->
# Battle Blitz 1v1: the s1-30k model army against v0.5.23's rules army, with the stand head's choices and the loss turns

- **Date:** 2026-12-05
- **Topic:** armynet
- **Purpose:** Fable 12-05: held-out own play (s1r523), Battle Blitz on Comet Catcher 1v1, 8 seeds in both seatings, +50 both, speed 4. The model seat is lane-hist (4M s1-30k with its stand head); the other seat is v0.5.23's rules army. These games are in neither training arm's list; they are the unseen own play the arms are judged on (outcome_eval --own-unseen). Here: the result, when each loss turned, and what the stand head chose
- **Result:** 16 games: won 0, lost 16, timeouts ahead 0, behind 0
- **Verdict:** The model lost all 16, in both seatings, by game over at 11-20 min. Incomes were level to minute 4 (at minute 2 the model was more than 10% behind in 2 of 16); the gap opened between minutes 4 and 6 with the army's (minute 6: behind in 14 of 16, median 0.69 of the rules seat's income). The first version of this page read a minute-2 income turn from shortfalls of a few m/s. The stand head left a force as it stood in 98.6% of its free readings and 94.4% in contact, but it did the same on Comet Catcher 1v1 (98.7% and 96.5%), where 6 of 16 games reached the cap, so the none share alone does not explain Blitz. Whether 98.6% is too high needs the player rate at serve cadence, not yet measured
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (16 games); Apexhist-lane-hist = `ea68e61340+31b6b3804dd9` (16 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=4M --ai-option-b armynet=barb --replay --mem-game-gb 7 --write-dir matches/_engine-s1r523-blitz1-s1 --out matches/s1r523-blitz1-s1 --modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5 --modoption multiplier_energyproduction=0.8 --modoption tweakdefs=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakdefs.b64 --modoption tweakunits=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits.b64 --modoption tweakunits1=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits1.b64 --modoption tweakunits2=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits2.b64 --modoption tweakunits3=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits3.b64 --modoption tweakunits4=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits4.b64 --modoption tweakunits5=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits5.b64 --modoption tweakunits6=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits6.b64 --modoption tweakunits7=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits7.b64 --modoption tweakunits8=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits8.b64 --modoption tweakunits9=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits9.b64`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 15.92 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 15.46 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s1swap` |
| 2 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | L | 11.8 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s2` |
| 3 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | L | 12.91 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s2swap` |
| 4 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 16.11 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s3` |
| 5 | Comet Catcher Remake 1.8 | Armada | 3 | 1 | L | 15.2 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s3swap` |
| 6 | Comet Catcher Remake 1.8 | Armada | 4 | 0 | L | 12.96 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s4` |
| 7 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | L | 13.58 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s4swap` |
| 8 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | L | 15.74 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s5` |
| 9 | Comet Catcher Remake 1.8 | Armada | 5 | 1 | L | 18.42 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s5swap` |
| 10 | Comet Catcher Remake 1.8 | Armada | 6 | 0 | L | 13.03 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s6` |
| 11 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | L | 19.83 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s6swap` |
| 12 | Comet Catcher Remake 1.8 | Armada | 7 | 0 | L | 17.07 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s7` |
| 13 | Comet Catcher Remake 1.8 | Armada | 7 | 1 | L | 11.93 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s7swap` |
| 14 | Comet Catcher Remake 1.8 | Armada | 8 | 0 | L | 11.18 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s8` |
| 15 | Comet Catcher Remake 1.8 | Armada | 8 | 1 | L | 13.64 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz1-s8swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.38 | 5.17 | - | ok |
| t2->4th moho (min) | 4.38 | 5.17 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.00 | 0.00 | ok |
| adv plant frame x | 2.22 | 2.48 | 1.50 | ok, short of aim |
| near-done /10k built | 0.27 | 1.05 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.36 | 2.33 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.72 | 0.56 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 46.97 | 12.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -28.03 | -54.58 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.33 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 5.27 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.02 | -0.01 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -23.00 | -24.00 | - | worse, within noise (62% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.08 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.51 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.33 | 0.24 | - | FAIL (worse than release, 92% of resamples) |
| buildings killed with the commander away | 0.64 | 0.96 | - | ok |
| buildings killed unanswered | 0.17 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.33 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.07 | - | ok |
| minutes without a land lab | 0.19 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -3645.00 | -6015.00 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -4.97 | -5.88 | - | worse, within noise (54% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.76 | 0.48 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | - | 0.00 | 0.00 | n/a |
| army stuck /10min/1k army | 7.59 | 12.98 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.18 | 0.00 | worse, within noise (49% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.13 | -1.07 | - | ok |
| army share (neg) | 0.58 | 0.58 | - | ok |
| share of the game stalled on energy | 0.43 | 0.51 | - | ok |
| share of the game stalled on metal | 0.42 | 0.47 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.83 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 18.43 | 14.48 | - | ok |
| same costly building started again unpaid /10min | 0.03 | 1.68 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | 0.00 | 0.00 | - | ok |
| largest unit type, share of army metal | 0.34 | 0.57 | - | ok |
| standout share of army (neg) | 0.23 | 0.10 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (10)** over 16 games (16 of our seats, 16 release seats); 12 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## When each loss turned (model side, `tools/armynet/loss_turn.py`, 2-minute stats; each cell: the minute, then ours/theirs at that minute)

| seed | game | result | min | army behind for good from min | income behind from | buildings killed behind from (each: ours/theirs at that minute) |
|---|---|---|---|---|---|---|
| 1 | `s1r523-blitz1-s1` | L | 16 | 12 (3090/6165) | 4 (104/171) | 2 (0/50) never ahead |
| 1 | `s1r523-blitz1-s1swap` | L | 15 | 12 (6220/7595) | 2 (42/47) never ahead | 6 (1040/1280) |
| 2 | `s1r523-blitz1-s2` | L | 12 | 4 (2070/2950) | 2 (42/42) never ahead | 4 (200/540) |
| 2 | `s1r523-blitz1-s2swap` | L | 13 | 12 (2745/3440) | 4 (122/129) | 8 (2250/5690) |
| 3 | `s1r523-blitz1-s3` | L | 16 | 16 (0/10395) | 2 (52/54) never ahead | 6 (450/2830) |
| 3 | `s1r523-blitz1-s3swap` | L | 15 | - | 4 (97/185) | 8 (2980/3020) |
| 4 | `s1r523-blitz1-s4` | L | 13 | - | 6 (142/238) | 6 (1130/1810) |
| 4 | `s1r523-blitz1-s4swap` | L | 14 | 12 (6600/9700) | 4 (128/150) | 4 (50/600) never ahead |
| 5 | `s1r523-blitz1-s5` | L | 16 | 2 (840/1245) never ahead | 4 (170/221) | 2 (0/50) never ahead |
| 5 | `s1r523-blitz1-s5swap` | L | 18 | - | 8 (172/189) | 16 (15850/16257) |
| 6 | `s1r523-blitz1-s6` | L | 13 | - | 2 (46/50) never ahead | 4 (350/590) |
| 6 | `s1r523-blitz1-s6swap` | L | 20 | 16 (3160/7955) | 14 (247/289) | 12 (4000/7230) |
| 7 | `s1r523-blitz1-s7` | L | 17 | 2 (1350/1540) never ahead | 2 (46/54) never ahead | 4 (250/740) |
| 7 | `s1r523-blitz1-s7swap` | L | 12 | - | 4 (208/210) | 6 (1170/1470) |
| 8 | `s1r523-blitz1-s8` | L | 11 | 10 (4000/7845) | 6 (122/176) | 2 (0/100) never ahead |
| 8 | `s1r523-blitz1-s8swap` | L | 14 | 4 (2780/3100) | 6 (144/192) | 4 (50/350) never ahead |

Corrected 12-05 (the first version of this page): "behind for good" counts any shortfall, so a minute-2 turn here is often 42 against 47 m/s. At minute 2 the model was more than 10% behind in only 2 of 16 games (within 10% in 7, ahead by more in 7); at minute 4 it was ahead in 5 and within 10% in 4 more. The real gap opens between minutes 4 and 6 (minute 6: model behind in 14 of 16, median 0.69 of the rules seat's income), together with the army. The first version also printed this table without the seating, rows sorted by length; it now names each game.

## The stand head's choices (model seat's serve.log, last cumulative line; force readings, about 3 a second)

none = the force is left as it stands; keep = keep its order; adjust = a new point near its standing order; new = the trunk's cells as they are. Order lines are the lines serve wrote to the orders file.

| game | model seat | result | minutes | free none/keep/adjust/new | none share | contact none/keep/adjust/new | none share in contact | decisions | order lines |
|---|---|---|---|---|---|---|---|---|---|
| `s1r523-blitz1-s1` | t0 | L | 15.9 | 25596/83/87/146 | 98.8% | 2949/88/53/8 | 95.2% | 2684 | 513 |
| `s1r523-blitz1-s1swap` | t1 | L | 15.5 | 25819/101/161/171 | 98.4% | 4023/125/180/19 | 92.5% | 2684 | 1567 |
| `s1r523-blitz1-s2` | t0 | L | 11.8 | 18192/36/27/114 | 99.0% | 1623/34/30/4 | 96.0% | 1963 | 476 |
| `s1r523-blitz1-s2swap` | t1 | L | 12.9 | 20072/67/171/160 | 98.1% | 2734/63/116/15 | 93.4% | 2142 | 1153 |
| `s1r523-blitz1-s3` | t0 | L | 16.1 | 21522/86/97/119 | 98.6% | 3727/101/159/21 | 93.0% | 2863 | 1142 |
| `s1r523-blitz1-s3swap` | t1 | L | 15.2 | 46974/97/211/290 | 98.7% | 3583/70/127/22 | 94.2% | 2683 | 1565 |
| `s1r523-blitz1-s4` | t0 | L | 13.0 | 22988/61/89/249 | 98.3% | 1373/26/40/2 | 95.3% | 2142 | 654 |
| `s1r523-blitz1-s4swap` | t1 | L | 13.6 | 19141/61/65/118 | 98.7% | 2785/74/71/4 | 94.9% | 2322 | 854 |
| `s1r523-blitz1-s5` | t0 | L | 15.7 | 12924/54/53/68 | 98.7% | 1472/42/44/3 | 94.3% | 2683 | 430 |
| `s1r523-blitz1-s5swap` | t1 | L | 18.4 | 43315/116/255/261 | 98.6% | 5772/107/189/52 | 94.3% | 3223 | 2509 |
| `s1r523-blitz1-s6` | t0 | L | 13.0 | 25624/69/88/117 | 98.9% | 2557/48/45/1 | 96.5% | 2143 | 595 |
| `s1r523-blitz1-s6swap` | t1 | L | 19.8 | 67287/143/227/410 | 98.9% | 8116/133/189/32 | 95.8% | 3399 | 2568 |
| `s1r523-blitz1-s7` | t0 | L | 17.1 | 33080/121/174/204 | 98.5% | 2560/57/67/5 | 95.2% | 2860 | 1192 |
| `s1r523-blitz1-s7swap` | t1 | L | 11.9 | 10651/61/90/100 | 97.7% | 1607/56/58/2 | 93.3% | 1963 | 464 |
| `s1r523-blitz1-s8` | t0 | L | 11.2 | 15730/38/55/78 | 98.9% | 1648/25/66/15 | 94.0% | 1961 | 535 |
| `s1r523-blitz1-s8swap` | t1 | L | 13.6 | 19943/79/117/254 | 97.8% | 2902/82/123/23 | 92.7% | 2322 | 1355 |
| **all** | | 0 W, 16 L, 0 timeout | | 428858/1273/1967/2859 | 98.6% | 49431/1131/1557/228 | 94.4% | 40037 | 17572 |

For comparison, Comet Catcher 1v1 (s1r523-comet1, same model, same opponent, 16 games: 10 lost, 6 at the cap): none 98.7% of free readings, 96.5% in contact. The none share is the same on both maps.

From the one Blitz game recorded so far (s1, frozen builder), the model seat gave 62 order rows a minute against the rules army's 5,156. In the one Comet game recorded (s1) the two were 424 and 522.
