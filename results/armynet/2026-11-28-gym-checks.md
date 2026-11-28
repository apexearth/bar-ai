# Scenario gym: checks 1-5 before any model plays it

Plan: the [gym design page](2026-11-27-scenario-gym-design.md), checks 1-5, run after his game (the Fable session's go,
11-28). The scripted plays only: ally 0 follows a fixed plan from the scenario file (`dev_arena_control0`), no model,
no serve. Lane rel521, redeployed from ai/Unstable (smoke ok), Red Comet, +0, Armada both sides, speed 20, seed 1,
`runtime/armynet/gym_controls.sh` (`tools/armynet/gym_actor.py --control`). Runs under `matches/gym-*`. No model and
no reader here, so no memory setting and no loss-turn table.

## Results

| check | result |
|---|---|
| 1. Inert when unset | **pass by construction:** the gadget is enabled only with `dev_arena=1` (`enabled = modOptions.dev_arena == "1"`). Normal games after the deploy (both lanes' smoke tests) ran clean. |
| 2. A try spawns and resets clean | **pass:** every try spawned its full roster (s1 7 vs 15, s2 16 vs 12) and ended with `clean=1` (no outside unit dealt a killing blow). No scenario Lua errors (the weapondefs and shader lines are stock). |
| 3. Reproducible | **spawn pass:** the same units, metal and positions every try from the seed. Outcomes vary from try to try (the engine and the AI are multithreaded), so a play is judged over many tries, never one. |
| 4. Controls separate | **s1 pass, s2 pass (modest):** see below. Both needed changes to the scenario, also below. |
| 5. Try-file parity | **pass, offline:** `tools/armynet/trylog_check.py` passes. Fake decision steps go through `trylog.TryLog`, back through `gym_learner.try_batch`, and `train.losses` gives finite losses. Labels sit only on units the unit heads decided. |

### Check 4

**s1, long range against a defended cluster.** Six Shellshockers against two Sentries, a Beamer and an economy
cluster; score = objective metal killed minus metal lost, 4 tries each.

| play | scores | result |
|---|---|---|
| standoff (attack the towers in turn, then the economy) | 910, 1200, 1200, 950 | 2 wins (all objective dead), 0 lost |
| walkin (fight to the cluster's middle) | 310, 0, 0, 0 | kills the towers, stops short of the economy, 0 lost |

**s2, decline when outgunned and regroup.** Two forces of eight Maces, 1,500 apart, against twelve Maces scripted to
fight through A toward B; score = killed minus lost, 3 minutes, 12 tries each.

| play | mean | range | their Maces left at the end (of 12) |
|---|---|---|---|
| regroup (A falls back to B, then both fight) | **325** | -130 to 780 | 1-10 |
| stay (A fights where it stands, B walks up) | 65 | -650 to 390 | 5-9 |

The gap is about two standard errors. Many fights are unfinished at 3 minutes, so the full concentration effect is
not reached.

### What had to change to get there

- **s1: the artillery could not see.**
  - A Shellshocker sees 364 and a Sentry reaches 430. An attack on an unseen target walks the unit in until it sees,
    so in the first runs both plays walked in and killed nothing (objective 0/1200 in all 8 tries).
  - Fix: a Radar Tower for ally 0 behind the artillery (radar 2,100).
  - The model will meet the same limit: serve attacks only enemies in sight, so it needs the radar too.
- **s2 took three tries.**
  1. The joined force was only level in metal. The two plays did not separate, and their order swapped between runs.
  2. The enemy on the rules AI often did not engage: 4 of 14 tries had almost no damage either way. Its two
     Centurions, riot units, decided every fight against Maces: we dealt half their damage at twice their metal.
     The fix was a new scenario field, `side.fight = {x, z}`: that side is taken from its AI and fights toward the
     point, the same every try. The enemy became twelve Maces.
  3. With A at four Maces, A was too small a part of the force for its fate to matter: 301 against 316.
  - The final design is concentration: 8 + 8 against 12.
- The try-end line now also prints the damage each side dealt (`dealt0`, `dealt1`). That showed whether our side
  fired at all.

## Next

1. **The model tries:** `serve.py --try-log` (staged as `runtime/armynet/gym/serve-try-log.patch`, inert without the
   flag) goes in when play_online's serve is not running. Then contact3m, and later contact5m, play s1 and s2 as actors
   and the learner runs.
2. **The bar a learned play must clear:**
   - s1: standoff's scores (mean 1,065 over 4 tries) against walkin's (78);
   - s2: regroup's 325 against stay's 65.

<!-- meta {"topic": "armynet", "date": "2026-11-28", "title": "Scenario gym: checks 1-5 before any model plays it", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Scripted plays only (no model), lane rel521. Inert when unset (gadget enabled only with dev_arena=1), spawn and reset clean, spawn reproducible from the seed (outcomes vary, judge over many tries), try-file parity offline. Controls separate: s1 standoff 910-1200 vs walkin 0-310 after adding a radar (the Shellshocker sees 364 < Sentry 430); s2 regroup mean 325 vs stay 65 over 12 tries after a scripted enemy (side.fight) and a concentration design (8+8 vs 12). Model tries wait for serve.py --try-log."} -->
