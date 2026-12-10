<!-- meta {"date": "2026-12-05", "topic": "armynet", "title": "Battle Blitz 4v4 (Baryon Tar Lake): the s1-30k model army against v0.5.23's rules army", "games": 8, "W": 0, "L": 7, "w": 0, "l": 1, "inc20": 0.48, "verdict": "Lost 7 of 8, the eighth time-capped behind; income at 20 minutes 0.48 of theirs. Per-game turns are in the loss-turn table (single crossings of 2-minute samples, read with care)."} -->
# Battle Blitz 4v4 (Baryon Tar Lake): the s1-30k model army against v0.5.23's rules army

- **Date:** 2026-12-05
- **Topic:** armynet
- **Purpose:** Fable 12-05: held-out own play (s1r523), the model side lane hist (4M s1-30k with its stand head, BARAI_ABSENT=1) against v0.5.23's rules army, +50 both, speed 4, both seatings. The npz (ALL_TEAMS) are in runtime/armynet/own-games-heldout/s1-vs-r523 and in the frozen eval list. Battle Blitz on Baryon Tar Lake, 4 per side, 4 seeds.
- **Result:** 8 games: won 0, lost 7, timeouts ahead 0, behind 1; income at 20 min x0.48 ours/theirs
- **Verdict:** Lost 7 of 8, the eighth time-capped behind; income at 20 minutes 0.48 of theirs. Per-game turns are in the loss-turn table (single crossings of 2-minute samples, read with care).
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); Apexhist-lane-hist = `ea68e61340+31b6b3804dd9` (8 games)
- **Maps:** Baryon Tar Lake v1.1
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 55 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apex:v0.5.23 --per-side 4 --map Baryon Tar Lake v1.1 --minutes 55 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=4M --ai-option-b armynet=barb --replay --mem-game-gb 12 --write-dir matches/_engine-s1r523-blitz4-s1 --out matches/s1r523-blitz4-s1 --modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5 --modoption multiplier_energyproduction=0.8 --modoption tweakdefs=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakdefs.b64 --modoption tweakunits=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits.b64 --modoption tweakunits1=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits1.b64 --modoption tweakunits2=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits2.b64 --modoption tweakunits3=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits3.b64 --modoption tweakunits4=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits4.b64 --modoption tweakunits5=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits5.b64 --modoption tweakunits6=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits6.b64 --modoption tweakunits7=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits7.b64 --modoption tweakunits8=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits8.b64 --modoption tweakunits9=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits9.b64`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Baryon Tar Lake v1.1 | Armada | 1 | 0 | L | 25.23 | x0.25 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s1` |
| 1 | Baryon Tar Lake v1.1 | Armada | 2 | 0 | L | 24.32 | x0.15 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s2` |
| 2 | Baryon Tar Lake v1.1 | Armada | 3 | 0 | L | 46.59 | x0.77 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s3` |
| 3 | Baryon Tar Lake v1.1 | Armada | 4 | 0 | L | 24.81 | x0.53 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s4` |
| 4 | Baryon Tar Lake v1.1 | Armada | 1 | 1 | L | 31.59 | x0.85 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s1swap` |
| 5 | Baryon Tar Lake v1.1 | Armada | 2 | 1 | l | 55.0 | x0.53 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s2swap` |
| 6 | Baryon Tar Lake v1.1 | Armada | 3 | 1 | L | 45.77 | x0.69 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s3swap` |
| 7 | Baryon Tar Lake v1.1 | Armada | 4 | 1 | L | 34.48 | x0.65 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/s1r523-blitz4-s4swap` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 23.11 | 17.05 | - | FAIL (worse than release, 98% of resamples) |
| t2->4th moho (min) | 23.11 | 17.05 | 3.00 | FAIL (worse than release, 95% of resamples) |
| lab-job leaves/job | 0.00 | 0.00 | 0.00 | ok |
| adv plant frame x | 1.48 | 1.87 | 1.50 | ok |
| near-done /10k built | 0.20 | 0.22 | 0.00 | ok, short of aim |
| t2 cons given early | 1.34 | 0.56 | 0.00 | FAIL (worse than release, 97% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 3.90 | 3.59 | - | ok |
| no t2 by minute 20 | 0.31 | 0.25 | - | ok |
| frozen minutes | 5.69 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| com minutes on their half | 0.62 | 1.53 | - | ok |
| com lost on their half | 0.09 | 0.03 | 0.00 | worse, within noise (54% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| raider repeat kills /10min | 12.47 | 3.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.93 | -12.51 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.63 | 0.29 | - | worse, within noise (89% of resamples) |
| lost per killed | 5.11 | 0.43 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.04 | -0.01 | - | ok |
| bare-hands minutes | 4.62 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| mex done by 3 min (neg) | -12.50 | -11.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.17 | 0.08 | 0.00 | FAIL (worse than release, 96% of resamples) |
| army lost outgunned | 0.76 | 0.40 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.25 | 0.19 | - | worse, within noise (73% of resamples) |
| buildings killed with the commander away | 0.70 | 0.84 | - | ok |
| buildings killed unanswered | 0.21 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.09 | - | ok |
| minutes without a land lab | 2.32 | 0.24 | 0.00 | worse, within noise (78% of resamples) |
| army when the advanced lab starts (neg) | -2900.00 | -2457.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.30 | -7.79 | - | worse, within noise (73% of resamples) |
| own extractors reclaimed | 0.16 | 0.28 | 0.00 | ok, short of aim |
| defence under half its target while buildings die | 0.39 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | - | 0.00 | 0.00 | n/a |
| army stuck /10min/1k army | 5.76 | 9.40 | 0.00 | ok, short of aim |
| ground given up share | 0.28 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.01 | -1.50 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.63 | 0.44 | - | ok |
| share of the game stalled on energy | 0.41 | 0.53 | - | ok |
| share of the game stalled on metal | 0.41 | 0.53 | - | ok |
| -log income at 20 | -4.76 | -5.29 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | 1.00 | 0.00 | n/a |
| air idle late, longest min | - | 33.00 | - | n/a |
| heaviest units standing idle, longest min | 3.17 | 4.44 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.81 | 0.78 | - | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 22.91 | 30.74 | - | ok |
| same costly building started again unpaid /10min | 0.03 | 1.55 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| their basic towers killed /10min (neg) | 0.00 | 0.00 | - | ok |
| largest unit type, share of army metal | 0.43 | 0.49 | - | ok |
| standout share of army (neg) | 0.42 | 0.23 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (14)** over 8 games (32 of our seats, 32 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## When each loss turned (model side, `tools/armynet/loss_turn.py`, 2-minute stats, each side summed over its teams; each cell: the minute, then ours/theirs at that minute)

| seed | game | result | min | army behind for good from min | income behind from | buildings killed behind from (each: ours/theirs at that minute) |
|---|---|---|---|---|---|---|
| 1 | `s1r523-blitz4-s1` | L | 25 | 12 (12535/18310) | 2 (154/214) never ahead | 6 (3054/4580) |
| 1 | `s1r523-blitz4-s1swap` | L | 32 | 26 (22000/37925) | 20 (497/587) | 24 (74770/75420) |
| 2 | `s1r523-blitz4-s2` | L | 24 | 2 (3445/3800) never ahead | 2 (123/149) never ahead | 2 (0/50) never ahead |
| 2 | `s1r523-blitz4-s2swap` | cap | 55 | 16 (28065/41520) | 10 (390/434) | 4 (550/850) |
| 3 | `s1r523-blitz4-s3` | L | 47 | 18 (14830/20985) | 6 (231/284) | 8 (4528/5180) |
| 3 | `s1r523-blitz4-s3swap` | L | 46 | 14 (21680/28435) | 18 (594/745) | 16 (11810/13200) |
| 4 | `s1r523-blitz4-s4` | L | 25 | 20 (22065/28985) | 14 (529/549) | 8 (4747/6009) |
| 4 | `s1r523-blitz4-s4swap` | L | 34 | 24 (24090/36980) | 18 (462/536) | 6 (4385/5930) |
