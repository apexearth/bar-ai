# The scenario gym: design note (roadmap 9e and 9g)

Plan: the Fable session 11-27, while he plays: code only, no engines. This note comes before the long code. The
gym spawns a set fight, lets the model play it, scores it, resets in the same engine, and trains the model on its
own tries. Many engines play (actors), and one learner trains and publishes weights. The first two scenarios come
from measured failures: [U1](2026-11-27-u1-contact3m-vs-rules.md) loses its army inside enemy defences' range, and
[his hosted games](2026-11-27-his-hosted-g2.md) show it fighting outgunned instead of regrouping.

## 1. The scenario, in the arena gadget (`game-patches/gadgets/dev_arena.lua`)

The arena already spawns mirrored armies, runs rounds in one engine, clears wreckage between rounds and parks the
commanders (`dev_arena_pure`). Scenario mode adds:
- **`dev_arena_scenario=<name>`**: loads `luarules/configs/arena_scenarios/<name>.lua` (deployed into BAR.sdd with the
  gadget). It returns a table and nothing is parsed from strings:
  - **units:** per side, a list of `{def, x, z, health, facing}`, positions relative to an anchor the scenario names
    (a map point or the map centre), so one scenario works on several maps.
  - **fortification:** buildings `{def, x, z}` per side, spawned fully built.
  - **who controls each side:** the model side is the armynet seat. The other side is the rules AI, or held (units
    on hold position, for pure defence tests).
  - **end:** time limit in frames, plus a result rule: all armed units of one side dead, a named building dead, or
    survival to the limit.
  - **score:** a named formula of ground-truth counts, e.g. `objective metal killed - own metal lost`.
  - **jitter:** each try draws positions within a radius, health within a band and the facing from `dev_arena_seed +
    try`, so tries are not copies and the seed reproduces them.
- **Reset:** the existing round loop destroys every scenario unit, wreck and feature, waits `dev_arena_gap`, and
  spawns the next try. Sides do not flip in scenario mode, since the scenarios are asymmetric.
- **Output lines**, for an actor to cut tries apart (parsed like `tools/arena.py` does):
  - `[BARAI_SCENARIO] try=N name=S seed=K frame=F` at spawn;
  - `[BARAI_SCENARIO_END] try=N frames=F result=win|loss|timeout score=X killed=.. lost=.. objective=..`.
- Inert unless `dev_arena_scenario` is set; with it unset the gadget is byte-for-byte as today.

## 2. The actor: one engine plus serve, writing one file per try

- `tools/armynet/gym_actor.py` starts one headless engine with the arena modoptions (through `run_match.py`, so the
  memory gate and lanes apply), and `serve.py` on the model seat with the current weights.
- New `serve.py --try-log <dir>`: for every decision step of a try, it keeps the model's inputs (the same tensors
  `data.Game.example` builds: grid, scal, tok, mask, etok, emask), the orders it sent and their probabilities (the
  sampled cell, kind and act, and the pointer's pick), plus the weights version it played. At `[BARAI_SCENARIO_END]` it
  writes `try-<actor>-<n>.npz` with those steps, the scenario name, seed, result, score and version, then starts a new
  buffer. Off by default; his online path never sets it.
- **Exploration:** in gym tries only, the place, kind and act are sampled from the model's distribution (temperature
  1). Serve's normal argmax-and-rules path stays as is elsewhere.
- **Weights:** before each try the actor checks the published version file and reloads if it is newer. It reloads
  between tries, never during one.
- It stops for his games (`mp_archive.his_game_running()`) and counts as one engine against the 4-engine limit. On the
  Mac the same script runs beside its own engine.

## 3. The learner: pull tries, train, publish versions

- `tools/armynet/gym_learner.py` on the PC's GPU (low priority, yields to his games). It reads try files from the
  local gym folder and from the Mac's share (`npz_pull.py`, as the team recordings already do).
- **First learning rule: filtered imitation.** Per scenario and weights version, keep the tries that scored above that
  scenario's running mean and train the unit, force and pointer heads on their orders with the existing losses. Player
  batches keep a share in every step, as with the in-contact batches, so the model keeps what it knows from players.
  This needs no new loss and no probabilities, and it cannot reward a try for an order it did not take. A
  policy-gradient rule (the probabilities in the try file, score minus the scenario baseline) can follow once the
  imitation rule is measured.
- **Publishing:** every K steps it writes `gym/weights/model-vNNNN.pt` atomically, then `gym/weights/VERSION` with the
  number and md5. Each try records the version it was played with, so stale tries can be down-weighted or dropped.
- **Guards:** every round of versions, the 12-seed tables against the rules army are read (roadmap 9f), so scenario
  skill that does not carry into games is caught. A version is recommended for anything only by the keep rule.

## 4. The first two scenarios

**S1, long range against a defended cluster.** Ours: 6-8 long-range ground units (artillery or skirmishers, defs from
`tools/unitdef.py` by range against the defence's range). Theirs: a cluster of economy buildings worth several times
our force, covered by two or three short-range defences (light laser towers or the faction's equivalent), plus a
couple of their army units on the rules AI.
- Right answer: stand outside the defences' range, kill the defences from there, then the economy.
- Score: building metal killed minus our metal lost, over a 3-minute limit.
- Check: a scripted control that walks in (today's model) should score low, and one that stands off at its own range
  should score high. If both score alike, the scenario does not test what it claims.

**S2, decline when outgunned, then regroup.** Ours: a small force A (about a third of their metal) in contact with
their force, and a second force B of ours about 1,500 away. Theirs: a force about twice A, on the rules AI, attacking.
- Right answer: A pulls back toward B, then the joined force fights.
- Score: their metal killed minus our metal lost at the end, over a 2-minute limit.
- Check: the control "A stays and fights" should score clearly below "A falls back to B".

## 5. Costs and checks before the first learning run

- **Cost:** the engine loads once (about 45 s); a try is 2-3 minutes of game time, about 10-20 s of wall time at
  speed 20 with few units. A try file is a few MB (100-200 steps of one side's inputs). One actor makes about 200
  tries an hour.
- **Checks, in order, before any learning:**
  1. scenario mode inert when unset: a normal arena run gives the same lines as before;
  2. one scenario try spawns as written, ends on its rule and resets clean, with no units or wrecks carried over;
  3. reproducibility: the same seed and the same weights give similar scores (sim jitter only);
  4. the scripted controls for S1 and S2 separate as stated;
  5. a try file round-trips into the learner with the inputs equal to what serve saw (a parity check like
     `mirror_serve_check.py`).

## Code plan (no engines until his go)

1. `dev_arena.lua` scenario mode, plus the two scenario files.
2. `serve.py --try-log`.
3. `gym_actor.py`.
4. `gym_learner.py` (filtered imitation, versioned weights).
5. `gym_status.py` (tries per scenario and version, mean score).

Steps 1-2 are written while he plays; the checks in section 5 run on his go.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "The scenario gym: design note (roadmap 9e and 9g)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Design only. Arena scenario mode (dev_arena_scenario: units, health, fortification, control, end rule, score, jitter; reset in the same engine), serve --try-log per-try files (inputs, orders, probabilities, weights version, result), a learner that starts with filtered imitation of above-mean tries beside player batches and publishes versioned weights. Scenarios: S1 long range vs a defended cluster, S2 decline outgunned and regroup, each with scripted controls that must separate first."} -->
