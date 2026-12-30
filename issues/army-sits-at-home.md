# Over half the army never leaves home on Isthmus

BARb hard, +50, 12-30. Ground combat metal made at home in minutes 8-16 that never got three tenths of the way to their
starts: Isthmus 8v8 54% (6 games), Comet 4v4 12% (8 games), BARb 0% on both. On Isthmus we made 251k of it in that
window to their 105k. Our army metal in the first fifth of the way is about half of the army at minutes 12-18, theirs a
fifth; in the worst game 29.0k of 31.6k at minute 15.

It is not standing there: 70-85% of that metal is under a minute old or moving, about three quarters has never been
forward and has no enemy within 900. By type, never forward on Isthmus: mobile anti-air 84% (41.6k), Sumo 76%, Termite
79%, Crasher 69%, Halberd-class 38%.

Cause (`apex: wait-post`): a pool with no target goes to its seat's post on the line only if its own power beats all the
fire that reaches the post, else to the base. Refused 64% of the time on Isthmus (median pool 17.7 against 91.6), 28% on
Comet. Anti-air and support follow the pools, so they stay too. The choice had two places, the post or home, and nothing
between. Under test: the first ground back from the post that the pool can stand in.

Also at home and not covered by that: constructor escorts (20% of army metal at home on Isthmus).

Check: `contract.py`, "army units that never leave home".

## Two changes, 12-30: decisions moved, the outcome did not

1. The waiting point is the first ground back from the post that the pool can stand in: refused 64% -> 6%.
2. `behaviour.json`: `support` removed from Sumo, Mortar, Crasher, Samson and the Cortex anti-air hovercraft, as in stock.

Never forward, per Isthmus game: neither change 35, 17, 76, 86, 27, 58%; first only 15, 69%; both 10, 11, 41, 74%. The
spread between games of one build is the size of the claimed effect. The commit that made the changes says 47% -> 11%;
that was the first two games only and did not hold on the next two. Army at minute 20 with both, 4 Isthmus games: 56k v
78k, against 49k v 75k (2 games) without; 4 Comet games 38k v 21k against 36k v 22k (8 games). No gain shown yet.

The bad games are bad for every kind of unit at once (line units 80-86% never forward), so the label is not what
separates them.

Tried and reverted, 12-30: a waiting pool counted every group of the team within 900 as standing with it. 4 Isthmus games:
never forward 53, 21, 17, 26%, army at minute 20 62k v 87k (56k v 78k before), mobile lost 60k (54k). 4 Comet games: 33k v
31k (42k v 24k before, same seeds), one collapse. As with the raid groups on 11-01, help that is near is not help that comes.
