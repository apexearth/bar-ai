<!-- meta {"date": "2026-11-29", "topic": "armynet", "title": "eco1 (G2 reading the economy) vs plain G2, Blitz, both seatings", "games": 16, "W": 9, "L": 7, "w": 0, "l": 0, "verdict": "9.0 of 16 vs the mirror 8.0 on the same seats: level (three seeds differ, net +1). The economy link works, its effect is negligible (lab probe 0.6 elmos; poor/rich 0.0019 axis vs the players 0.022); eco2 (eco layers only, 10x rate) never passed 0.004."} -->
# eco1 (G2 reading the economy) vs plain G2, Blitz, both seatings

- **Date:** 2026-11-29
- **Purpose:** the first model with the economy as inputs. The point was to find a broken link today, before the full-set model, at the Fable session's order: train on the ~300 games with an economy recording, then run the identity check, the lab probe and 16 games against plain G2.
- **Reader memory setting:** fix ON, `BARAI_ABSENT=1`, on both seats.
- **Candidate:** `runtime/armynet/eco1/model-010000.pt` (md5 0c642834). Trained from G2 (`enemy1-absent/model-010000.pt`, 2c0819b4) with `BARAI_ECO=1 BARAI_ABSENT=1 train.py --steps 10000 --batch 32 --eco-share 0.5 --workers 6`. The 13 economy scalars and the 2 build layers enter through zero-initialised layers, so the starting point is G2 bit for bit (`eco_check`, `eco_probe` exactly zero on all 465 states).
- **Opponent:** G2 served the same way. Under `BARAI_ECO=1`, G2's economy weights are zero, so it plays as G2.
- **Serve:** `serve_guards.py` (6486142c) with G2's flags (`--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent`) and no guard flags. data.py 97dfda82, model.py 3ead5963.
- **Games:** Battle Blitz (the lobby's tweaks), Comet Catcher Remake 1.8, 1v1, both +50, Armada, speed 4, seeds 21-28. Lane blitz2, whose DLL sends the B line. The first seating has the candidate on t1 for odd seeds; the second (`SWAP=1`) has the other seats. Runner `runtime/armynet/eco1_judge.sh`, sets `eco1-vs-g2` and `eco1swap-vs-g2`.

## Result

**Candidate 9.0 of 16. The mirror (G2 vs G2, Mac `blitz-g2-vs-g2`, the same seeds) scores 8.0 on the same seats. Level: seating 1 differs from the mirror on one seed (s25 W vs cap, +0.5), seating 2 on two (s21 W vs L, +1; s25 L vs cap, −0.5); every other seed has the mirror's result.**

| seed | seating 1: cand seat | result | mirror same seat | seating 2: cand seat | result | mirror same seat |
|---|---|---|---|---|---|---|
| 21 | t1 | W | W | t0 | W | L |
| 22 | t0 | W | W | t1 | L | L |
| 23 | t1 | L | L | t0 | W | W |
| 24 | t0 | W | W | t1 | L | L |
| 25 | t1 | W | cap | t0 | L | cap |
| 26 | t0 | W | W | t1 | L | L |
| 27 | t1 | L | L | t0 | W | W |
| 28 | t0 | L | L | t1 | W | W |
| sum | | 5.0 | 4.5 | | 4.0 | 3.5 |

The mirror's second seating is the other seat of its seating-1 games (one model on both seats). Caps score 0.5.

## When each loss turned (`loss_turn.py`, candidate side)

| set | seed | result | min | army behind for good from | income behind from | buildings killed behind from |
|---|---|---|---|---|---|---|
| eco1-vs-g2 | 23 | L | 26 | 4 | 16 | 22 |
| eco1-vs-g2 | 27 | L | 12 | - | 8 | 10 |
| eco1-vs-g2 | 28 | L | 25 | 16 | 20 | 12 |
| eco1swap-vs-g2 | 22 | L | 10 | 4 | 4 | 4 (never ahead) |
| eco1swap-vs-g2 | 24 | L | 27 | 22 | 12 | 12 |
| eco1swap-vs-g2 | 25 | L | 15 | 6 | 14 | 8 |
| eco1swap-vs-g2 | 26 | L | 12 | 10 | 8 | 2 (never ahead) |

## Probes (held-out games with an economy recording)

- **Lab probe** (`eco_probe.py`, 995 states with a factory under construction; that side's factory rows dropped vs kept, economy inputs only):
  - axis of the expected place −0.0001 (about 0.6 elmos toward home), 757 of 995 toward home;
  - distance to the factory −0.6 elmos;
  - act probability −0.0001; kind mix 0.
  - G2 is exactly zero on the same probe.
- **Poor/rich probe** (`eco_probe2.py`, 1,600 states, only the B fields replaced):
  - stall → float: axis +0.0019 (about 10 elmos), 1,290 of 1,600 forward;
  - income halved → doubled: +0.0008.
  - G2 is exactly zero.

## Reading

The link works: the inputs reach the model, and it moves the same way every time. The effect is negligible, though, and the games are level with the mirror.

The players' data says what there was to learn (`eco_players.py`, `eco_equal_army.py`, `lab_exposure.py`; outputs in `runtime/armynet/`):

- Players do not pull home while a first advanced lab builds.
- At equal army size and game minute, players short of metal keep their army about 0.022 of the axis further home than players floating metal (about 120 elmos). This holds for winners and losers alike.

eco1 has about a tenth of that.

A follow-up run, eco2, trained only the economy layers at 10x the rate on economy-recorded games, with G2 frozen. It never exceeded 0.0039 on the poor/rich probe over 10 checkpoints and ended at 0.0000. Held-out prediction did not change (act logloss 0.3329 → 0.3328, place error 288 → 288). Imitation finds no economy-to-placement relation that improves prediction, so the behaviour has to come from outcomes or a direct target.

## Watch games (his, live, same model and wiring, normal stats)

- `matches/watch-eco1-s543`, Carrot Mountains: eco1's army (t0, our economy) beat our rules army by gameover at minute 35.
- `matches/watch-eco1-s929`, Carrot Mountains: capped at 40, eco1's side behind (built 529k vs 729k).
