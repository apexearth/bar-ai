# 8v8 vs BARb: the team's first T3 lab comes 8 minutes after BARb's (2026-10-31)

His 10-30 watch (Supreme Isthmus 8v8 vs BARb hard, +50 both): "70% more economy ... never as much army". Cause
was the two eco seats (t6, t7) earning a third of the team's income and fielding no army until their growth
ended near minute 27-28, while the six fighting seats carried the whole `ArmyFloor`. His 10-31: the eco rule was
meant for one seat; the second is now a half eco seat (20a22f26, `TUNE_ECO_SEAT2_SHARE` 0.33): over 3 seeds our
army at minute 40 led BARb's in 2 (v0.5.0: 0 of 3). Matches sup-*-771, sup2-*-772/773.

Open: the first T3 lab at 22-26 min against BARb's 14-18. The eco seats report gantry-why `eco-role` until
their growth ends (the second at 23.5-24 min), the front seats `afford` (the gantry's bill over 100 s of a
50-100 m/s seat's own income, `TUNE_GANTRY_AFFORD_S`, and a (own/150)^2 host scale). The team gantry
(teamgant.as, validation #91) loses the builder election on price. Waiting on his ruling: who hosts the
team's first gantry and who pays for it.

## T3 trade prior tried and reverted, 12-30

`TierTrade` starts every tier at an even trade, so T3 is priced as our T2 until theirs has fought. Measured over 27
Comet games: damage a minute per metal is the same at every tier, mean life is 377 s (T1), 872 s (T2), 2,735 s (T3).
A T3 prior of 2.2 made 10-16k of T3 a game on Isthmus against 2k, first gantry about two minutes sooner, and did not
help: army at minute 20 53k v 99k (4 games) against 49k v 75k (2 games) without, income lower; Comet 32k v 25k
(4 games, one lost) against 38k v 24k (8 games). Seats that hold no front do not gain from a dearer plant.
