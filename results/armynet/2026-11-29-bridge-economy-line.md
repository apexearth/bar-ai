# The bridge's economy line (roadmap 11), first build and one real game

Plan: the Fable session 11-29 (roadmap item 11, the army knows the economy). The bridge now writes our own team's
economy with every state file. serve parses and logs it and feeds nothing to the model yet.

## What changed

- **C++** (`cpp/src/circuit/ArmyNetBridge.inc`, `CircuitAI.h`), `ArmyNetWriteEconomy`, recomputed once a second and
  written with every state:
  - `B frame metalIncome metalPull metalStored metalStorage energyIncome energyPull energyStored armySpend`. Income and
    pull are means of the last 10 one-second samples (the economy manager's own income average covers only 5 s).
    armySpend is the metal put into our armed mobile units over those 10 s, per second: finished ones at cost, ones
    building at cost x progress.
  - `L def x z cost built kind`, one per large build in flight (built = its progress) or ordered and not started
    (built 0, from the builder tasks with no target yet). Large = costing more than 30 s of our metal income. kind:
    `lab` (a factory), `gantry` (a factory costing 8x our cheapest factory type or more; C++ has no tier), `energy` (it
    makes energy), `other`.
  - Our own team only: our units and our builder tasks.
  - Cost: the bridge's per-minute `apex: armynet` line now ends `eco=<us per computation>/<computations>`.
- **serve** (`tools/armynet/serve_guards.py`): `read_state` keeps the latest B and L lines. Every 10 s the serve log
  prints `frame N economy: B ... | large builds: ...`. The return shape is unchanged; `serve.py` is untouched
  (ffee2848).
- **Build:** lane blitz2, built from `cpp/` (SetNetMove and GetDpsVs present in the DLL). Deployed `lane-blitz2`
  (scripts `ea68e613+edits`, digest 35b7748088d1: the deploy synced the scripts from `ai/Unstable`, which carries
  another session's uncommitted `want_tech.as` edit, irrelevant to this line). Smoke OK. his_game_running was False
  before the build and the deploy, and a guard was ready to kill the build container had his game started.

## One real game

`matches/mvr-econ-smoke-s1`: Battle Blitz, Comet Catcher, seed 1. The model (G2 flags, `serve_guards.py`) is on t1;
the rules army is on t0. Serve log `runtime/armynet/mvr-econ-smoke-s1.log`, 128 economy lines. As they appear:

```
frame 1500 economy: B 1490 24.2 19.6 313 1300 525.7 334.8 1530 17.3 | large builds: none
frame 38700 economy: B 38690 127.4 98.9 2396 2400 2862.8 1112.8 4753 60.4 | large builds: none
```

Metal income through the game (frame, metal/s): 1040 23, 3890 88, 6890 171, 12890 220, 18890 248, 27890 272,
36890 142.

- **Cost:** `eco=14-17us` per computation early, 46 us by minute 20, once a second, against a frame budget of
  milliseconds.
- **No L line in the whole game.** From minute 4 the 30-s rule asks for 5,000-8,000 metal, and the seat's largest
  builds were fusion reactors at 2,000 metal (about 10 s of income then). In Blitz the rule never fires; the
  multiple is open (to Fable).

## L without a size rule (Fable 11-29), one normal game

Changed: no threshold in the DLL. Every factory ordered or in flight gets an L line, plus the 6 costliest other
builds ordered or in flight (kept by insertion, not by sorting the list). What counts as large against income (B
line) is the reader's to decide, so a change needs no rebuild. Rebuilt on blitz2 (06:09; SetNetMove and GetDpsVs
present; his_game_running False; build guard), smoke OK.

Game: `matches/econ-normal-s1`, Comet Catcher, normal settings (no Blitz tweaks), seed 1, 15 min. The model (G2,
`serve_guards.py`) is on t1; serve log `runtime/armynet/econ-normal-s1.log`, 85 economy lines. Cost: `eco=33us`
per computation (885 computations), once a second.

Minutes 4-8, an air plant (`armap`, 650 metal, kind lab) from ordered to building:

```
13190: armap 5664 504 650 0.00 lab; armhlt 4357 1968 440 0.00 other; armadvsol 7264 928 350 0.83 energy; ...
14390: armap 5664 504 650 0.75 lab; armhlt 6112 1696 440 0.19 other; armhlt 7536 1472 440 0.21 other; ...
```

The T2 lab (`armalab`, 2,600) came later in this game, ordered by minute 10.5 and finished at frame 24892 (minute
13.8):

```
18890: armalab 6424 1480 2600 0.00 lab   (ordered, the task's site)
20690: armalab 6296 1576 2600 0.05 lab   (started; where it was placed)
21890: ... 0.22   22490: 0.34   23090: 0.47   23690: 0.57   24290: 0.76
24890: armalab 6296 1576 2600 1.00 lab
25490: (gone: finished)
```

Notes:
- An ordered build's position is the builder task's site. Once started it is where it was placed (here 150 elmos
  apart).
- The other-builds slots also take mobile units in production (e.g. `armwar` 270, kind other).
- A finished build drops off the line.

## What a public replay can give, so training data can carry the same fields

- **Income and pull/spend:** a demo's team statistics come every 16 s (metal and energy produced, used, excess, sent,
  received). Income is produced over the period. Spend is used over the period, which is what was spent, not the
  pull. Pull (what was tried) is not in the stats.
- **Stored:** produced - used - excess - sent + received, cumulated. Storage size is not in the stats; it would have
  to come from the storage buildings standing.
- **Army spend:** the recorder already samples every unit with its build progress, so the same armed-mobile cost x
  progress sum can be differenced.
- **Large builds in flight:** the same unit samples (being built, progress). Ordered and not started: from the build
  orders in the demo's command stream (`replay_orders` reads them), with the order's position.
- **Training data will lack storage size and pull.**
  - Storage size: could be rebuilt from the storage buildings standing (and the commander's own), not built yet.
  - Pull: the unit samples give actual spend: each nanoframe's progress change x cost per second. That equals pull
    except while stalled. Pull itself could be approximated: for each builder or factory on a build (its command and
    target position in the samples; the nanoframe nearest that point), its build speed x the target's cost / build
    time, summed. Not built (Fable: note only).
