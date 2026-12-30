# Raiders inside our base are not fought

4v4 Comet, BARb hard, +50, 12 games of 24 minutes, minutes 4-20 (read off unit positions every 10 s): enemy ground
units stood within 1,100 of one of our seats' start 143 times for two samples or more, ours at theirs 40 times.
In the long ones a seat holds 2,500-6,000 metal of ground army and 150-600 of the team's is within 700 of the raid.

Worst: one seat, minute 11.8, 850 metal of light tanks and bots for 190 s with 170 of ours near and 4,956 held; they
took converters, nano turrets and solars at up to four every ten seconds and no fighter of ours died near them. The
seat's income went from 86 to 16 and it never came back. 10 of 76 seats lose over half their income by minute 20
this way or to a breakthrough, 3 of 76 of theirs.

Not the cause: lending between seats (600-3,000 metal lent in the same minutes), spill (none after minute 8), damage
per metal (equal when units had the same time to fight).

## Cause read, 12-30

A defence pool counts harm and depth in our base when it picks (`CDefendTask::StockFindTarget`); an attack group
does not (`CAttackTask::StockFindTarget`): it skips any enemy faster than itself and ranks the rest by walk and
kill time alone. In the worst case a pool of 26 had picked the raiders at minute 12.4, became an attack group at
12.7 and stood at the front until 14.7 while the base went; one unit was left in the home pool.

Fixed in the attack group's pick: the metal a group burns with our buildings in reach while the squad gets there, per
metal of the squad, brings that group nearer, and a fast enemy with a building in reach is no longer passed over.

| minutes 4-20 / at minute 20, a game | 19 games before | 8 games with it |
|---|---|---|
| seconds with 200+ metal of raiders in our bases | 220 (worst 1,010) | 106 (worst 250) |
| our metal within 700, per metal of raid | 1.24 | 2.06 |
| seats under 40 income and half their peak | 8 of 76 | 0 of 32 |
| army standing, us v them | 35.8k v 28.6k | 38.5k v 24.0k |

The two sets were not paired and games vary a lot; other maps and other opponents are not measured yet. Contract row:
raid seconds in our base. Still open: raids in theirs run 28-45 seconds a game, so we are raided more than we raid.

## Mac, 12-30 (935d8cbc with the fix, [416037f4 without], Comet 4v4, same seeds)

v beta 12.29 W1 L2 T9 [W3 L1 T8]; v 12.28 W1 L0 T11 [W3 L3 T6]; v BARb hard 8 draws [8 draws]. Raid seconds in our
bases, mean of four seats: v BARb 7.8 [24.7], v 12.29 7.1 [14.2], v 12.28 6.0 [6.2]; by seed as many rose as fell, two or
three large raids went away. Lost per killed v BARb, whole game: 2.15 [1.69], our mobile kills 79.5k [91.1k]. Raids are
shorter; no gain in results, and turning back may cost the front. Not on the beta lane.
