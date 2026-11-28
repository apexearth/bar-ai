# contact2: contact1 with the trunk and force heads frozen (offline)

Plan: the Fable session 11-27. The question is whether contact1's cost on player play comes from the shared trunk. If
only the unit heads and the pointer learn from the rules army's in-contact orders, does the target choice still move?
No games. Trained on the Mac (Workhorse, on the CPU: the Mac's GPU backend refuses the frozen attention layer), while
his game ran on the PC.
- **contact2**: init C (enemy1-absent, md5 2c0819b4), `BARAI_ABSENT=1`, 3,000 steps OneCycle, batch 32, `--mirror
  --late --rounds`, in-contact batches at a 0.3 share (76 train games, 15 held out), as contact1, plus `train.py
  --learn-only act.,kind.,query.,offset.,t_query. --rest-lr 0`. That trains 12 tensors (183,145 weights) and freezes
  the other 140: the trunk, the enemy embedding, and the force and value heads.
  `runtime/armynet/contact2/model.pt`, md5 746c82a2.
- The data went to the Mac over a second read-only share, `npz_share.py --port 8766 --root own-games=...`. The new
  `--root` option lets a game be a sub-path. Parity with C on the Mac: identical outputs.
- Bar: `contact_bar.py --pointer --per-game 100000` on the same 15 held-out games as contact1, with the same
  moments.

## The offline bar (15 held-out rules games: 485 attacks on a building with 2+ in reach, 42,011 in-contact orders)

| | most metal | weakest | nearest | pull-out: the order's place | pull-out: probability on away places |
|---|---|---|---|---|---|
| rules army (its labels) | .126 | .227 | .344 | .429 | |
| C (serve's rule: the visible enemy nearest the place) | .012 | .010 | .062 | .234 | .484 |
| contact1 (everything learns) | .087 | .171 | .291 | .205 | .454 |
| **contact2 (unit heads + pointer only)** | **.070** | **.037** | **.118** | .161 | .471 |

The pointer's own loss on in-contact batches at step 3,000: contact2 .540, contact1 .258. C's row run on the Mac
matches the PC's exactly, so the two machines' rows compare.

## Held-out player play (train.py's evaluation; contact2 and C on the Mac, contact1 on the PC)

| | act log-loss | retreat recall | force place error | member acc | result acc |
|---|---|---|---|---|---|
| C | .317 | .359 | 384 | .844 | .680 |
| contact1 | .343 | .297 | 404 | .846 | .681 |
| contact2 | .335 | .285 | 384 | .844 | .680 |

## Read

1. **The target choice needs the trunk.** With the enemy embedding frozen, the pointer learns half as well (loss .54
   vs .26), and picking the weakest building falls from .171 to .037. C's embedding does not carry a building's
   current health in a form a new head can read. Picking the most valuable building mostly survives (.070 vs .087),
   since the cost shows in the unit type.
2. **Freezing protects the force heads, not the retreat.** The force place error and the member and result scores
   are unchanged (frozen). The retreat recall drop (.36 to .29) is as large as contact1's, so it comes from the unit
   act head learning the rules army's in-contact habit, not from trunk drift. The act log-loss cost is about the
   same (.335 vs .343).
3. **Verdict:** contact2 does not hold the bar, and contact1 stays the U1 model. A middle run would let the enemy
   embedding (`etok`, `at_enemy`, `cross_e`) learn, or the trunk at x0.1, with the force heads still frozen. That is
   not run: it is the Fable session's call.

## Retreat recall: whose labels, and how often the rules army retreats (`tools/armynet/retreat_share.py`)

train.py's retreat recall is scored on **player labels**: of the held-out player orders that send a unit 0.1+ of the
axis back while enemy weapons reach its cell, the share where the model's place goes back too. The same measure on
the rules sides of the 15 held-out own games (400 moments a game, rules orders only; a new `only=` filter in
`evaluate`) answers the second half. contact2's rows were run after his pause, on the PC's GPU; its player row
matches the Mac's .285.

| | retreat share of the labels in that state | recall on player labels | recall on rules labels |
|---|---|---|---|
| players (141 games, 354 retreats) | .095 | | |
| rules army (15 games, 1,050 retreats) | .100 | | |
| C | | .359 | .120 |
| contact1 | | .297 | .126 |
| control (fine-tune, no in-contact) | | .291 (above) | .154 |
| contact2 | | .285 | .113 |
| contact3m | | .331 | .110 |
| ctrl-own (the control with C's own-games share back, step 3,000) | | .353 | .123 |

The rules army retreats in that state as often as players (.100 vs .095), so the fall on player labels is not a lesson
to retreat less. It is not learned from the rules army either: contact1's recall on the rules army's own retreats
barely moves (.120 to .126), and the control, which never saw a rules order, falls as far on player labels. contact2,
with only the unit heads learning, falls just as far (.285) and moves away from the rules army's retreats (.113). The
fall comes from the fine-tune recipe itself. **The part is the missing own-games share.** C was trained with its own games (own-fix1) at a 0.25 share,
and contact1's recipe and its control left them out. ctrl-own on the Mac is the control with that share put back:
same code and frozen game set as C, 3,000 steps, no in-contact batches. Scored on that set (135 held out, where C
reads .394 / .2898 / 322):

| ctrl-own | retreat recall | act log-loss | force place |
|---|---|---|---|
| step 1,000 | .394 | .2939 | 404 |
| step 2,000 | .380 | .3314 | 346 |
| step 3,000 | .433 | .2882 | 330 |
| C | .394 | .2898 | 322 |

With the share, retreat recall holds and ends above C, and the act log-loss ends level. The control without it fell
.068 below C on the PC's set. The two sets read C differently (.394 vs .359), so each comparison stays within one
set. On the PC's set too, ctrl-own holds (.353 vs C .359; table above). The lower-rate controls (PC, `runtime/armynet/recipe_r.sh`) are still running as a second check. The model's retreats match the players' way more often than the rules army's
(.36 vs .12), so the two armies retreat about equally often but in different moments. Whether that costs anything
in games is for the game tables.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "contact2: contact1 with the trunk and force heads frozen (offline)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No games. Frozen trunk: the pointer picks the weakest building .037 (contact1 .171, rules .227) and the most metal .070 (contact1 .087); pointer loss .54 vs .26. Force heads unchanged by construction, but retreat recall still drops to .285 (C .359), so that cost is the unit act head's. Bar not held; contact1 stays the U1 model."} -->
