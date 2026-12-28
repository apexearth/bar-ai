# Plan: learning from its own games (12-23, a proposal; nothing of it runs)

## Why
At players' moments the model picks well; in its own games it drifts into places players never stood in (energy empty with a full
metal bank, nano turrets far from any lab, a commander walking on into guns) and has no example of the way out. More
hours on the same recordings did not mend this (results/opening/2026-12-22-bug-hunt.md, the "changes over" score).

## What it learns from
The result only: who won. Not a list of good behaviour we wrote: that would be us deciding how it plays (CLAUDE.md).
Winning comes late, so a second reader (the "won" part, trained already) guesses the chance to win at every moment. A
decision after which that chance rose more than expected becomes likelier, one after which it fell rarer. This reader
sees only what the side sees.

## What keeps it playing like a player
- Every step trains on players' games too, at least half of it.
- A pull back to the player-trained model: a choice may drift only so far from what players' games taught.
- First, small steps on what to build, which order and where; not the timing of orders (act), so it cannot learn to spam.

## Opponents
Itself, its last three versions, and BARb easy and medium, in turn; a version that only beats its mirror is no gain.
Isidis and Comet Catcher first, 15 to 25 minutes; then 2v2 and 4v4, since team games are the goal.

## How
1. The AI writes its own tables at the end of a game (the View dump, there already) with each decision's inputs and the
   chance it had. No second playthrough to record it.
2. A batch of games by one version, then an update, then the next batch. The version's number is in every file.
3. The PC has room for about 2 games beside training. A 15-minute game takes about 8 minutes, so about 15 games an hour;
   the Mac (6 at a time) about 45 more, over the LAN.
4. Before the first update: does the win guess know anything? On held-out own games it must beat "whoever has more metal".
   If not, stop there: everything rests on it.

## How we know
After each batch of about 200 games, 20 games against the version it started from, sides swapped, and 10 each against
BARb easy and medium. Kept only if it wins more there and first_five, grids and the unit mix stay as near to players.
First verdict after about 600 games. If the score against BARb has not moved by then, the approach is wrong as built.

## Risks
- A trick that beats itself and nothing else: hence the mixed opponents and the pull back.
- 600 games are few for a model this size: hence only a few parts, small steps.
- The GPU is shared: updates take minutes a batch, so training on players' games pauses for them.

## Before it starts
Stay on players' games until isidis18 has been judged: grids and the new inputs change what it starts from.
