# Against BARb hard the planner build loses its ground by minute 12, then the game by minute 25-38

4v4 Comet, Cortex both, +50, planner on. brj32 = brain c10f5366, four 50-minute games: all lost (24.9-37.7 min).
His late-game points (gantry units, heavy guns, old generators) cannot be judged until this holds.

The same contract table for v0.5.28 against BARb (six 25-minute games), brj32 cut at 25 minutes | v0.5.28:

| check | brj32 | v0.5.28 | brj33 |
|---|---|---|---|
| their gun-minutes on our ground by 20 | 97.5 | 5.7 | 62.5 |
| enemy buildings on our half, minutes 5-20 | 3.1 | 0.4 | 2.2 |
| their basic towers killed per 10 min | 0.9 | 3.7 | 1.7 |
| lost per killed | 10.4 | 2.2 | 6.4 |
| commander lost, share of seats | 0.56 | 0.08 | 0.25 |
| share of gun metal started in the middle, minutes 10-20 | 0.02 | 0.24 | - |
| started buildings dropped | 0.23 | 0.08 | - |

- One game: BARb built 68 guns in the middle band and 35 on our side of it; we built 6 in the middle, 47 at
  home. After minute 4 the planner started no gun beyond a third of the way out.
- brj33 (merged): a tower post on our side is answered at what its guns stop (`apex_def_trade`), not its metal. A
  post of 290 had drawn 140 of bots and stood to minute 14.
- Still open, one game of brj33 that collapsed: in minutes 4-12 we lost 18.7k to their 7.4k, most of it in our own
  bases to vehicles (43 extractors, 22 solars, two advanced lab frames, 19 resurrection bots). By minute 8 the four
  seats had started 32k: 20% solars, 11% constructors, 10% nano turrets, 8% an advanced lab, 7% resurrection bots,
  6% towers, about 16% army.

## 12-27: constructors and resurrection bots fed to the enemy (his online games)

Contract lines added (4e539ac9). 4 games each against BARb hard, ours (BARb):

| | brj33 | brj36 | v0.5.28 |
|---|---|---|---|
| constructors and resurrection bots lost by 20, share of those made | 0.58 (0.38) | 0.58 (0.21) | 0.47 (0.30) |
| resurrection bots lost by 20, share of those made | 0.77 (0.84) | 0.77 (0.60) | 0.67 (0.95) |
| resurrection bots, share of plant metal by 20 | 0.16 (0.02) | 0.11 (0.04) | 0.14 (0.03) |

- A bot lives 135-167 s and reclaims 113-154 metal for its 130 (two logs, 218 bots); none of the 218 logged a
  repair. brj36 (merged) prices it at that and charges the medic half the bot; a third fewer are made.
- The share that dies did not move: the fault left is where they are sent. The bot's life is read off a
  180-second window of deaths, so a lull reads as 900 s again and the next batch is bought.
- Constructors (two logs): of 21 and 35 lost by minute 20, 12 and 9 were on extractor or tower jobs in the middle
  band or beyond, the rest at home under raids. Not changed yet.
