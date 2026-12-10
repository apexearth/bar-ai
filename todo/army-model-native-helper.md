# Army model helper in C++ (his decision, 12-02)

The army model players run is a native program, not Python: it reads the state the DLL writes, builds the model's
inputs, runs the model with ONNX Runtime's C API, and writes orders. `tools/armynet/serve.py` stays the reference: the
native helper must give byte-identical orders to it on the 600 captured states (`runtime/armynet/kd/states-blitz2-t1`,
`tools/armynet/serve_replay.py`), with G2 and with a student, at a fixed seed, before any game. Target: a whole
decision with S2 at 20 ms or under on 1 thread, 1 seat and 8 seats at once. Shipped as one exe + the model files + the
ONNX Runtime library, started by the DLL (ArmyNetLaunch, armynet-launch.txt) as today.

## v0.5.24: the model on by default (his decision, 12-02)

The release ships the native helper with the CPU student on for every seat. Release blockers:

- **Model sizes (his answer 12-02 via Fable):** the player chooses, default small. Lobby `armynet` = small | medium |
  large | external | off -> S2 30k, S1 30k, G2, his own server, rules army. One helper; `models.txt` beside the
  model folders lists `<size> <folder> <md5>`, the first line the default (`tools/armynet/model_manifest.py` writes
  and checks it). The helper refuses an unlisted size or files that differ from their md5, and the seat plays the
  rules army. All three in one package: 71.4 MB (S2 7.4, S1 17.1, G2 33.4, ORT 13.0, exe 0.4). Built and smoked
  (`runtime/armynet/package-sizes`). Each size's lobby line states its cost from the 8-seat timing, not before. A
  size ships only if games show it is worth choosing: medium only if S1 30k beats S2 30k against G2 (the kd30
  pages), else Fable proposes dropping it.
  Lobby wording (his, 12-02): `1.6M` (default) | `4M` | `8M` | `BARb` | `Own model server` (last) -> S2 30k
  (1.58M weights counted), S1 30k (3.96M), G2 (8.02M), the rules army (key `barb`), external. The manifest line is
  `<weights> <model> <folder> <md5>`; small/medium/large are gone.
- **8 seats:** a hosted 8v8 runs one helper per seat. Time S2, S1 and G2 each. Measure the whole decision with 8 helpers at once on 1 thread
  each, and the game's frame cost with 8 served seats (the state write and orders read on the sim thread).
- **Clean exit (Fable approved 12-02):** no orphan helper on a player's machine. Four ways out, each tested, then a
  process list showing no helper left:
  - the DLL puts each helper in a Windows job object that kills its processes when closed, so the engine dying
    (game over, quit or crash) takes every helper with it;
  - the DLL ends its helper at game end (AI release);
  - the helper exits when its parent engine (`--parent <pid>`) is gone, or when the state file has not changed for
    120 s after having changed. A pause longer than that ends the helper, and the DLL starts a new one when the
    seat's lock is free (at most 3 a game);
  - a helper crash releases the lock, and the DLL relaunches as above.
- **A late external serve:** the first lock holder keeps the seat for that game. A serve started after the
  helper fails to take the lock. It exits with a plain line naming the seat and the option value that would have
  given it the seat (`external`).
- **State 12-02 evening:** helper side built and tested (`tools/armynet/helper_exits.py`): second server exits 4,
  a killed holder frees the seat, Python serve and helper exclude each other in both orders, parent gone ends it in
  0.2 s, a still state file ends it at 119 s, no `armynet.exe` left. `serve.py` takes the same lock
  (`tools/armynet/seatlock.py`) and `--find` skips held seats. DLL side written in the armynet lane, not built:
  the mode option (`armynet` = model | external | off, old 0/1 still read), the job object, `--parent`, the end at
  game release, relaunch at most 3 times while the seat is free, stand-aside when the lock is held at start.
  A serve started with `--find` cannot hold the lock before the bot launches its helper (it needs the bot's folder
  first), so for his own G2 serve the seat must be set to `external`; the stand-aside covers a serve given `--dir`.
  Still to test after the build: the job kill (engine killed mid-game) and game end, in a real game.
- **Lobby text (plain, one line each):** "Army: trained model (default)", "Army: my own model server on this PC",
  "Army: the bot's own army".
- **Package:** the helper runs whatever model folder the launch file names. Two packages are prepared: student only,
  and student plus G2 with G2 selectable. Whether G2 ships is his call.
- **One writer per seat:** the server holds an exclusive lock in its bot folder (`armynet-t<N>/serve.lock`) for its
  whole life, released by the OS on exit or crash. A second server for that seat refuses to start. Today nothing
  stops two: the DLL's launched helper and a serve started with `--find` can both answer one folder.
- **Who serves a seat:** one lobby option, `armynet`, replaces the on/off box:
  - `model` (default): the DLL launches the packaged helper with the shipped student;
  - `external`: the DLL launches nothing and waits for a serve he runs (G2 in Python, GPU or CPU);
  - `off`: the rules army.
  In `model` mode the DLL also stands aside when an external serve already holds the seat's lock at game start. In
  every mode, a seat with no orders for 20 s plays the rules army (`ArmyNetHold` hands every unit back). Today one
  Python serve answers one seat: the bot folder whose state changed last.
- **G2 as a selectable model:** the helper runs G2's ONNX unchanged (parity proven on G2). A second option value or
  a model choice picks it. It adds 33 MB to the package (student S2 7.4 MB, the exe 0.4 MB, ONNX Runtime 13 MB).
  G2 at 1 thread: about 80 ms for the graphs plus 4 ms native, with four games running.
- **Lobby cost lines:** from one-seat timing at 1 thread, three decisions a second: 1.6M (13.5 + 5 ms) about 6% of
  a core, 4M (24.3 + 5) about 9%, 8M (80 + 5) about 25%. Replace with the 8-seat numbers once measured.
- **Relaunches:** each is logged `apex: armynet t=N helper relaunch K of 3 (the last one ended)`; a results page
  counts them.
- **Release order 12-02 (release 12-03):** `runtime/armynet/release_queue.sh` (log `release-queue.out`) waits out
  his games before every step: 8-seat timing (`tools/armynet/seat_timing.py`), DLL build + copy to lanes armynet/gym3,
  E-line proof games, real-game helper tests (`tools/armynet/helper_game_tests.py`), frame cost of an 8-seat 4v4 per
  size (`tools/armynet/anet_cost.py`), then strength: S2/S1 30k vs G2, S2 vs rules army, G2 live vs old.
  Package: `tools/armynet/package_native.py` (no unit table; models + `models.txt`; Linux helper in `armynet/linux/`),
  checked by `tools/armynet/package_check.py` (PATH = System32 only). Rate set parked after seed 6 (12 of 16).
- **Linux, built 12-02:** `cpp/armynet/platform.h` (seat lock CreateFile/flock, parent watch OpenProcess/kill+
  PR_SET_PDEATHSIG, own md5 equal to Python's), `cpp/armynet/build_linux.sh` in the engine's Linux image (glibc 2.27,
  static C++ runtime), `cpp/armynet/linux_parity.sh` for the 600 states. The DLL's non-Windows launch now passes
  `--parent` and `--size`, keeps the pid for relaunch and the stop at game end, tests the lock with flock, and runs
  `armynet/linux/armynet` when the launch file names `armynet.exe`. The release ships no Linux bot library today.
- **Linux parity 12-02** (`cpp/armynet/linux_parity.sh`, outputs in `runtime/armynet/native-linux/`): orders files
  0 of 600 differ for G2 and S2 10k. Arrays are not bit-equal as on Windows: `in:grid` 1,093 of 76M elements (264
  states) by at most 9.5e-7 (a C library function, glibc against the MSVC runtime), the model outputs by at most
  6.7e-6 (ONNX Runtime's Linux kernels), and the carried `past` by up to 2.4e-4. Native part 2.1 ms median, G2
  graphs 66 ms, S2 12 ms (in Docker, 1 thread). To make the inputs bit-equal: replace the C library call that
  feeds `in:grid` with our own, as npmath does for expf.
- **Install folder 12-02:** a release puts `armynet-launch.txt` and `armynet/` beside `SkirmishAI.dll`
  (engine/<ver>/AI/Skirmish/Apex/<ver>/). The DLL looked only in the writable folder (data/AI/Skirmish/Apex/<ver>/),
  so a player's bot never launched a helper; fixed (DLL fe4aaf08: writable folder first as an override, then the
  install folder from GetConfigDir, then data/AI/Skirmish/Apex/; a missing file logs a line). Proven in a game by
  `tools/armynet/install_path_test.sh` (lane hist). `helper_game_tests.py` still places the file in the writable
  folder: move it to the install folder before it is used as release evidence again.
- **Seat timing 12-02** (`runtime/armynet/seat-timing.out`, state landing to orders landing, 1 thread, no engine):
  1.6M 29.7 ms median (1 seat) / 27.6 (8 seats); 4M 35.2 / 41.9; 8M 81.4 / 106.0. One 4M decision took 1,640 ms
  with 8 seats; no model step over 59 ms in any helper log, so the stall was in the file exchange. His game client
  was closed for the 1.6M and 4M rows and running for the 8M rows (upper bounds); every timing and frame-cost page
  states which. Open: 8M 8 seats and `tools/armynet/frame_cost.sh` (BARb arm + three sizes) with his client closed.
- **Linux branch (before 12-02):** the helper was Windows-only (lock, parent watch, md5). Linux needs the same orphan
  guarantee: `prctl(PR_SET_PDEATHSIG, SIGKILL)` in the child after `posix_spawn` (or the helper polling its parent
  pid every 250 ms, as `--parent` does on Windows), `flock` for the seat lock, and an md5 that does not depend on
  BCrypt. The DLL's non-Windows launch has no relaunch or stop at game end yet.

## Progress

Code in `cpp/armynet/` (`build.cmd`: MSVC Build Tools, ONNX Runtime 1.21.0 from its NuGet package in
`vendor/ort-1.21.0`). The test: `tools/armynet/serve_replay.py --dump <dir>` runs serve.py through `serve_dump.py`,
which records per decision Game.live's arguments, every model call's inputs and outputs, and every random draw;
`runtime/armynet/native/parity.exe` replays the same states and compares.

- Layers 1 and 2 (12-02): the history store, absence marks, the units array, all six model inputs and the main
  graph's outputs are bit-identical on all 600 states with S2 10k. Native part (state parse, history, inputs)
  3.3 ms a decision (median 3.2, 95th 5.1); the main graph 17.5 ms, the same as Python's under the same load.
- Unit stats come from the live game only (his 12-02 ruling: a lobby's tweaks change them per game). The bot writes
  C/E/W lines into `armynet_static.txt` at game start (`ArmyNetWriteDefs`: raw engine fields after tweaks, category
  names read per bit because `GetCategoryFlag` creates an unknown name). serve (`tools/armynet/livedefs.py`) and the
  helper (`livedefs.cpp`) derive the same features from them; both refuse to start without them, and the seat plays
  the rules army. The economy flag is a stats rule (static with income), not a name match; air armor is the index
  most flying types carry. The catalog cannot gain types after load, so start-of-game lines cover every type.
  `unit_table.py` remains only as a parity fixture; `livedefs_fixture.py` turns a recorded static file into E lines.
- Layer 3 (12-02): `server.cpp` ports serve's G2 path (forces with flyers split by type, the member draw, click,
  direction-first place, point / line / range arc, offset, cluster-fight, force-idle, rally, attack targets, the
  orders file, `tasks.Tracker` with CPython's set order for its tie-break). On the 600 states with S2 10k and serve's
  own draws replayed from the dump, all 600 orders files are byte-identical (1,483 lines), the past orders and task
  starts fed back are identical, and every draw is consumed in serve's order. Native part 3.0 ms (95th 4.3), the
  three graphs 16.0 ms (95th 19.5), 1 thread, with four games running.
- Layer 3 again with stats from E lines (12-02, the fixture from the Blitz dump): S2 and G2 both byte-identical on
  every array and all 600 orders files. G2 native part 5.2 ms median (95th 8.9) with four games running.
- `armynet.exe` (`helper.cpp`): serve's loop and CLI for the G2 flags (refuses any other flag), its own seeded
  generator (xoshiro256**, polar normals). `tools/armynet/native_replay.py` plays captured states to it through its
  files; `native_dist.py` compares run sets. Over seeds 1-16 each (G2, 1 thread) nothing differs beyond seed noise:
  orders a run 933 vs serve 940 (p 0.88), the 8x8 target map p 0.46.
- Next: the live proof (a stock and a Blitz game with the new bot and `dev_defs_dump=1`: E lines vs the dump field
  by field, `livedefs.py --defs --modules`), G2 live E lines vs G2 on the old file (8 Blitz with Legion, 8 stock),
  1 and 8 seats, packaging behind `armynet-launch.txt`, a new frozen serve. Hosted install only on his word.

## What serve does in play, with G2's flags, that changes orders

G2 plays with `--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent`, BARAI_ABSENT=1,
no eco or history inputs, `--keep` (scouts the AI keeps for itself), `--seed`. `serve_guards.py` without `--breach` /
`--fight-guards` plays as serve.py, so serve.py is the port's reference. Line counts are serve.py / data.py today.

| part | what it does | Python lines | C++ estimate |
|---|---|---|---|
| static and state files | D/T/S/H lines once; F/U/X/B/L/K lines every state; the 60-s stale exit, a new game's frame going back | ~60 | ~250 (shared with ArmyNetBridge's writer) |
| history store | samples kept RECENT_S (20 s); older folded per side into the memory store (`fold_history`, `history_rows`, `absent_of`) | ~60 | ~250 |
| absence (`--absent`) | buildings this side has since seen gone (`absence_marks`, `_absent_now`), per building over own units' sight | ~90 | ~250 |
| unit table | per def: class, metal, hp, speed, range, ground/air weapon, sight, radar, eco, move, income; the stats vector from the defs JSON (`ARMYNET_DEFS`, `unit_stats`) | ~60 + stats module | ~300 |
| input building (`Game.live` + `example`) | the 31-channel 64x64 map (own/enemy metal by class, reach (`_reach`), fire layers, memory of seen enemies with age, heights, spots, own tasks), scalars, unit tokens (task features, fight features), enemy tokens, `base_axis`, `collate` | ~700 | ~1,500 |
| model | main, forces and offset graphs; threads 1, spinning off | (netrun) ~60 | ~200 |
| per-unit decision | act probability per unit scaled by the gap since the last answer (`1-(1-p)^gap`), one draw per unit | ~60 | ~100 |
| forces (`--forces --learned`) | units grouped into forces; per force the click, kind, place (cells softmax), offset, spread, shape, member heads; `fbias` -0.19 on the click logit; `learned_force_order` | ~250 | ~500 |
| arcs (`--arc`) | range arcs around what the line faces (`arc_slots`, `face_dir`) | ~60 | ~150 |
| rally (`--rally`) | a forming point and the line laid round it (`LINE_GAP` scatter, normal draws) | ~80 | ~150 |
| cluster-fight, force-idle | fight orders snapped to enemy clusters (`cluster_cells`, `cluster_near`); idle forces given an order | ~80 | ~150 |
| tasks | `tasks.Tracker`: task ids, groups, starts, splits and merges, fed back into the inputs | ~190 | ~300 |
| orders file | O/units/E, written whole then renamed; `--keep` units never ordered | ~40 | ~80 |
| random numbers | numpy `default_rng(seed)`: `random`, `integers`, `normal`, `choice(p=)` | numpy | ~200 (PCG64 + numpy's exact float and ziggurat-normal methods) |

Off in G2's play, not ported: `--rounds` (reveal rounds), `--layer`, `--pointer`, `--hybrid*`, `--explore*`,
`--judge`, `--gather`, `--commit`, `--wake`, `--split-defs`, `--force-threat/-fire/-seen`, `--unit-contact`,
`--kind-mode`/`--place` other than the defaults, eco and history inputs, every log-only computation.

Total about 4,000 lines of C++ plus the parity harness.

## The helper's own part: under 5 ms?

With S2's model at 13-17 ms a decision on 1 thread, the rest must stay under about 5 ms to land at 20. Python spends
about 25 ms on it today (600 captured states, about 90 own units, G2): input building 11.7 ms, the main loop about
10 ms, softmax 3.9 ms, the state read 2.5 ms. Native estimates, per decision:

| piece | why it is cheap or not in C++ | estimate |
|---|---|---|
| state parse | ~1,000 text lines, one pass | 0.3-0.5 ms |
| history and memory | append, fold old samples, last sample per enemy: linear | 0.2 ms |
| absence memory | per remembered building, own units within sight: with own units sorted by x (as now), about 0.2-0.5 ms; a per-cell index makes it linear | 0.5 ms |
| reach | a disk per unit on the 64x64 map; a few hundred units x a few dozen cells | 0.2-0.4 ms |
| the rest of the map, tokens, scalars | fills of 31x64x64 floats and ~1,000 rows | 0.5 ms |
| softmax | 5 x up to 4,096 cells per unit, float64 as numpy does | 0.2-0.5 ms |
| forces, arcs, rally, clustering, tracker | tens of forces, hundreds of cells | 0.5-1 ms |
| orders file | write, rename | 0.1 ms |

So about 2.5-4 ms: under 5 looks reachable. These are estimates; the 600-state harness measures it.

The hard pieces are hard for identity, not speed:
- **Absence memory:** frame sets, `np.unique` / `searchsorted` semantics, keys by position.
- **Reach and the other splats:** float accumulation order into the cells.
- **Clustering:** `cluster_cells`, `cluster_targets` and the tracker, whose tie-breaks follow numpy's sort and unique order.
- **The random draws.**

## What makes byte-identical hard

- **numpy's random streams.** PCG64 and numpy's exact methods for `random()` (53-bit), `integers` (Lemire), `normal`
  (ziggurat with numpy's tables) and `choice(p=)` (cumsum + uniform) must be reproduced draw for draw, in the same
  order.
- **Float order.** numpy sums with pairwise summation, promotes float32 to float64 in places (softmax, sigmoid in
  float64), and `np.unique` / `argsort(kind="stable")` define tie order. The port must mirror each. The plan is to
  check layer by layer: the input tensors first (equal to the bit), then the model outputs, then the orders.

## Where each piece lives

Fable's default (12-02): input building and order logic in the DLL; only the model in a separate native helper, one per
seat or one for all our seats. The model stays out of the game's process either way. The question is the 2-4 ms of
inputs and order logic.

Against putting them in the DLL:
- **It moves work onto the game's sim thread, which is what costs his frame rate.** Every served seat writes its state
  on the same frame (`frame % 10 == 0`). With 8 seats, about 2.5 ms each lands as about 20 ms on one frame in ten: a
  hitch at 30 sim frames a second, unless seats are spread over frames. In the helper it runs on other cores, as the
  Python does today.
- **What it saves is small.** The state file's parse and write are about 0.5 ms each way, off the game thread.
- **The exchange grows.** The order logic needs the model's outputs: per unit a softmax over 4,096 cells, plus the
  force heads. That is about 1.6 MB a decision at 100 units, against about 60 KB of state text.
- **Crash risk.** A crash in input or order code takes the host's game down with it; in a helper it costs one seat's
  model and the AI's rules take over.
- **Parity.** The 600-state identity test needs that code to run outside the engine, so it would be an engine-free
  library either way.

Recommendation: the helper does inputs, model and orders, and the DLL stays as now (writes state, reads orders). The
inputs and order logic are written as an engine-free C++ library (the state format's parser shared with
ArmyNetBridge), so it could move into the DLL later if a profile ever says so.

On one helper per seat or one for all seats: start per seat, as ArmyNetLaunch does today, and measure 8 seats. One
helper for all seats could batch the 8 states into one model run and share one ONNX Runtime (less memory). Choose it if
the 8-seat measure asks for it.

C++ rather than Rust: the state format, the build chain (mingw in Docker) and the DLL are C++; ONNX Runtime's C API
links from mingw. No reason found for Rust.
