# contact3m: the in-contact fine-tune with the enemy embedding learning, trunk and force heads frozen (offline)

Plan: the Fable session 11-27, the middle run between [contact1](2026-11-27-contact1-offline.md) (everything
learns) and [contact2](2026-11-27-contact2-offline.md) (unit heads + pointer only). No games. Trained on the Mac
(Workhorse, CPU, as contact2).
- **contact3m**: contact2's recipe with the enemy embedding learning too: `--learn-only
  act.,kind.,query.,offset.,t_query.,etok.,at_enemy.,cross_e.,e_none --rest-lr 0`. That trains 23 tensors (616,553
  weights) and freezes 129: the map and unit trunk, and the force and value heads. (`e_none` has no dot: it is a bare
  parameter, so `e_none.` matched nothing.) `runtime/armynet/contact3m/model.pt`, md5 e35df6e2.
- Bar: `contact_bar.py --pointer --per-game 100000` on the same 15 held-out games; player play by train.py's
  evaluation (1,331 / 141).
- The Fable session's rule for U1: contact3m plays it if its weakest-building pick is about .14 or better and force
  place stays at C's level; otherwise contact1 plus the no-contact control.

## The offline bar (485 attacks on a building with 2+ in reach, 42,011 in-contact orders)

| | most metal | weakest | nearest | pull-out: the order's place | pull-out: probability on away places | pointer loss at 3,000 |
|---|---|---|---|---|---|---|
| rules army | .126 | .227 | .344 | .429 | | |
| C | .012 | .010 | .062 | .234 | .484 | |
| contact1 (everything) | .087 | .171 | .291 | .205 | .454 | .258 |
| contact2 (unit heads + pointer) | .070 | .037 | .118 | .161 | .471 | .540 |
| **contact3m (+ enemy embedding)** | **.074** | **.181** | **.252** | .154 | .461 | .335 |

## Held-out player play

| | act log-loss | retreat recall | force place error |
|---|---|---|---|
| C | .317 | .359 | 384 |
| contact1 | .343 | .297 | 404 |
| contact2 | .335 | .285 | 384 |
| **contact3m** | .333 | **.331** | **384** |

## Read

1. **The enemy embedding was what the pointer needed.** With it learning, picking the weakest building is back to
   contact1's level (.181 vs .171), and the pointer loss is most of the way back (.335 vs .258). The map and unit
   trunk can stay frozen.
2. **It costs player play the least of the three:** force place at C's level by construction, and retreat recall
   .331, closest to C's .359. Act log-loss .333 is as contact2's.
3. **The rule is met (.181 >= .14, force place 384), so U1 runs contact3m** (set mvr-u3, `runtime/armynet/queue_u3.sh`,
   two lanes, seeds 1-6 and 7-12). contact1's U1 games had reached seeds 1, 2, 3 and 7 when it was stopped; they are
   kept and built as a reference (seed 1 won at 28.6 min; bridge cost 683/145 ms a game minute vs G2's 466/101).
   contact3m plays with the same flags and size, so the same cost is expected; it will be checked on its seed 1.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "contact3m: the in-contact fine-tune with the enemy embedding learning, trunk and force heads frozen (offline)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No games. With the enemy embedding learning (trunk, force heads frozen) the pointer picks the weakest building .181 (contact1 .171, contact2 .037, rules .227), most metal .074; force place 384 = C, retreat recall .331 (C .359, contact1 .297). Meets the U1 rule: U1 now runs contact3m (mvr-u3)."} -->
