<!-- meta {"date": "2026-12-02", "topic": "unit-counters", "title": "Counter mix on, Battle Blitz, against v0.5.23 (first read)", "games": 8, "W": 4, "L": 4, "w": 0, "l": 0, "inc20": 0.91, "verdict": "4-4 over 8 games, too few to count. The system runs and ranks, but moves the production draw by 10% on average, and production does not follow it: whichever enemy unit led the seen army (12 different ones), the unit ordered most was armwar, 19 to 91 of them. Its own top rank was usually armpw. Next: why one unit dominates the draw, and why the factor moves it so little."} -->
# Counter mix on, Battle Blitz, against v0.5.23 (first read)

- **Date:** 2026-12-02
- **Topic:** unit-counters
- **Purpose:** First games with the counter system (TUNE_COUNTER_MIX) on, with the low threat setting, in Battle Blitz on Comet Catcher: read what it saw, how it ranked our units and what was built.
- **Result:** 8 games: won 4, lost 4, timeouts ahead 0, behind 0; income at 20 min x0.91 ours/theirs
- **Verdict:** 4-4 over 8 games, too few to count. The system runs and ranks, but moves the production draw by 10% on average, and production does not follow it: whichever enemy unit led the seen army (12 different ones), the unit ordered most was armwar, 19 to 91 of them. Its own top rank was usually armpw. Next: why one unit dominates the draw, and why the factor moves it so little.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-130426-cm-blitz-arm, tournaments\20261202-130942-cm-blitz-cor
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --minutes 40 --seed 51605644 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-130426-cm-blitz-arm\matches\t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-43080 --per-side 1 --replay --boxes lr --handicap 50 --sides Armada,Armada --modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5 --modoption multiplier_energyproduction=0.8 --modoption tweakdefs=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakdefs.b64 --modoption tweakunits=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits.b64 --modoption tweakunits1=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits1.b64 --modoption tweakunits2=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits2.b64 --modoption tweakunits3=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits3.b64 --modoption tweakunits4=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits4.b64 --modoption tweakunits5=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits5.b64 --modoption tweakunits6=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits6.b64 --modoption tweakunits7=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits7.b64 --modoption tweakunits8=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits8.b64 --modoption tweakunits9=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits9.b64 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 51605644 | 0 | W | 21.1 | x69.94 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130426-cm-blitz-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Armada | 51605644 | 1 | W | 10.59 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130426-cm-blitz-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Armada | 51605645 | 0 | L | 20.23 | x0.01 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130426-cm-blitz-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Armada | 51605645 | 1 | L | 9.75 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130426-cm-blitz-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 360522629 | 0 | L | 6.54 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130942-cm-blitz-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 360522629 | 1 | L | 17.8 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130942-cm-blitz-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 360522630 | 0 | W | 12.18 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130942-cm-blitz-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 360522630 | 1 | W | 10.36 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-130942-cm-blitz-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.23 | 7.79 | - | ok |
| t2->4th moho (min) | 4.23 | 7.79 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.00 | 0.00 | ok |
| adv plant frame x | - | 1.73 | 1.50 | n/a |
| near-done /10k built | 0.58 | 0.74 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.60 | 2.17 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.75 | 0.75 | 0.00 | ok, short of aim |
| com minutes on their half | 1.12 | 1.62 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 29.73 | 25.91 | 0.00 | worse, within noise (85% of resamples) |
| their mex killed /10min (neg) | -37.06 | -40.16 | - | worse, within noise (58% of resamples) |
| their army / ours, 8-12 min | 0.96 | 1.27 | - | ok |
| lost per killed | 0.88 | 1.54 | - | ok |
| reclaimed / killed (neg) | -0.01 | -0.01 | - | ok |
| bare-hands minutes | 0.75 | 1.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -25.50 | -27.50 | - | worse, within noise (52% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.27 | - | ok |
| army joins fights late | 0.34 | 0.32 | - | ok |
| buildings killed with the commander away | 0.67 | 0.65 | - | ok |
| buildings killed unanswered | 0.34 | 0.20 | 0.00 | worse, within noise (73% of resamples) |
| costly building metal lost with the army away | 0.35 | 0.19 | 0.00 | FAIL (worse than release, 95% of resamples) |
| army off the line | 0.35 | 0.51 | - | ok |
| minutes without a land lab | 0.00 | 0.49 | 0.00 | ok |
| army when the advanced lab starts (neg) | -4990.00 | -4995.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -5.36 | -5.53 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.66 | 0.63 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.20 | 0.34 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | - | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.90 | 7.20 | 0.00 | worse, within noise (82% of resamples) |
| ground given up share | 0.19 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.69 | -1.35 | - | ok |
| army share (neg) | 0.57 | 0.55 | - | ok |
| share of the game stalled on energy | 0.16 | 0.32 | - | ok |
| share of the game stalled on metal | 0.13 | 0.30 | - | ok |
| -log income at 20 | -3.92 | -4.01 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 7.51 | 11.44 | - | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | 0.00 | 0.00 | - | ok |
| standout share of army (neg) | 0.22 | 0.10 | - | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (1)** over 4 games (8 of our seats, 8 release seats); 12 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
