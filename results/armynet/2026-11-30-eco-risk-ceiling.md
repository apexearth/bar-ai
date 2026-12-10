<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "Economy over time against risk: the E0 ceiling rerun with temporal features and risk targets", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "The economy over time adds to the snapshot on every risk target, beyond fold spread: our army metal lost over the next 120 s R2 +0.049 (sd 0.004), contact share +0.023, attack launched in 60/120 s logloss -0.006/-0.005 (sd under 0.001), forward move +0.007; the same with a costly build in progress. The history inputs already carry it (income, pull, stored, army spend, energy at every window). A has no army history, so part of the gain may be any history; the history probe separates the two."} -->
# Economy over time against risk (E0 ceiling, rerun)

**Read this first:** feature set A has no army history (army and map now only). So C's gain over B may be partly
any history, not the economy as such. The history probe (`tools/armynet/history_probe.py`: the model's inputs now,
against now plus the history block) separates the two.

- **Date:** 2026-11-30. Fable's ask after his point that the economy inputs were a snapshot and the first ceiling (E0)
  asked where orders go, not whether the army is risked. Script `tools/armynet/eco_ceiling2.py`; output
  `runtime/armynet/e0c-risk.txt`; cache `runtime/armynet/e0c-states.npz`.
- **No games:** a gradient-boosting ceiling on recordings. 749,996 states from 1,582 sidecar games: player seats, every
  30 s from minute 3. 5 folds split by game. Reader memory is not involved (ground truth for army and map).
- **Feature sets:**
  - A: army and map, ground truth.
  - B: A plus the economy snapshot (10-s means; costliest build in progress).
  - C: B plus the economy over time:
    - income, pull and expense at 30/60/180/300 s and their changes;
    - stored share and army spend rate at the same spans;
    - spend share now against its 3-minute mean;
    - the costliest build's age and its cost over 3 minutes of income;
    - seconds since our last higher-tier factory finished.
- **Targets:** an attack launched in 60 / 120 s; army share in contact over 120 s; our army metal lost over 120 s
  (over our army now); the army centre's move on the axis in 120 s.

R2, or logloss for the attacks (lower is better, so a negative C - B is a gain):

| target | scope | A | B | C | C - B (fold sd) |
|---|---|---|---|---|---|
| attack in 60 s (rate 0.279) | all | 0.5311 | 0.5142 | 0.5083 | -0.0059 (0.0004) |
| attack in 120 s (0.360) | all | 0.5930 | 0.5756 | 0.5705 | -0.0051 (0.0001) |
| contact over 120 s | all | 0.2922 | 0.3089 | 0.3317 | +0.0228 (0.0021) |
| army lost over 120 s | all | 0.2568 | 0.3735 | 0.4229 | +0.0494 (0.0037) |
| forward move in 120 s | all | 0.2848 | 0.3120 | 0.3194 | +0.0074 (0.0016) |
| attack in 60 s (0.177) | costly build in progress (13.8%) | 0.4445 | 0.4282 | 0.4214 | -0.0068 (0.0013) |
| attack in 120 s (0.235) | costly build | 0.5313 | 0.5106 | 0.5037 | -0.0069 (0.0017) |
| contact over 120 s | costly build | 0.2749 | 0.2850 | 0.3070 | +0.0220 (0.0103) |
| army lost over 120 s | costly build | 0.2906 | 0.4362 | 0.4802 | +0.0440 (0.0049) |
| forward move in 120 s | costly build | 0.1858 | 0.2216 | 0.2235 | +0.0019 (0.0060) |

## Reading

- C gains over B on every risk target, beyond the fold spread. The largest gain is the army metal lost in the next
  120 s: R2 +0.049 overall and +0.044 with a costly build in progress. The forward move gains least, and within its
  spread when a costly build is in progress.
- **Caveat:** A has no history of the army. Part of C's gain may be any history, not the economy as such: army spend
  over time follows the fighting. The history probe (`tools/armynet/history_probe.py`: now, against now plus the
  history block) separates battle history from it.
- **Where it goes:** the history inputs (todo/armynet-objectives.md, 'History inputs') already carry the economy over
  time as five of their series quantities (income, pull, stored share, army spend, energy) at every window from 5 s
  to 600 s. That covers most of C.
- **What the bridge would still have to send for the rest:**
  - metal expense: not on the B line. One field, at the next DLL build.
  - the costliest build's age and cost: serve can track these from the L lines it already gets, with no DLL change.
  - an attack-commitment output: a head trained on history.py's attack episodes (launch in 60 / 120 s), a training
    label only. The bridge sends nothing new for it. What play would do with it (a serve rule, or a model input to
    the order heads) is a separate design question.
