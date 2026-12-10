<!-- meta {"date": "2026-12-02", "topic": "armynet", "title": "Army model anyone can run: CPU cost of G2, what exists, the budget, and the route (scoping)", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Delivery path exists since 11-24 (ONNX export, DLL launches a packaged server per bot, no Python/PyTorch). G2 on CPU: 8.0M parameters, 66 ms of its 75 ms step is the map grid; 8 seats at once 108-126 ms a step each (~2.6 cores at 3 answers/s); 11-24 measured +12-15% game time for 8 CPU seats. int8 buys nothing. Needs ~4-5x: a student with a lighter map path (c 96->32, d 256->128) is ~7x on the grid. Strength loss not yet measurable: no student exists; plan below."} -->
# Army model anyone can run: CPU cost of G2, what exists, the budget, and the route (scoping)

- **Date:** 2026-12-02
- **Purpose:** scope a version of the army model that runs for anyone who installs the AI. It must run on CPU only, with no separate install or launch; our DLL may start a helper process. Fable 12-02 asked for this ahead of the territory-weighting proposal.
- **Model measured:** G2, runtime/armynet/enemy1-absent/model-010000.pt (2c0819b4), BARAI_ABSENT=1, loaded as serve loads it. Two parameters (t_query) are new since G2 and start at zero, as in serve.
- **Machine:** AMD Ryzen 7 5800X3D, 8 cores / 16 threads. During every timing below, 4 headless engines were running (2 replay recorders, 2 rules-AI gate games), so these are loaded-machine numbers.
- **Code:** tools/armynet/cpu_bench.py (new; timing, parity, N processes at once); tools/armynet/export_onnx.py (new `--minute`: the default minute-18 example had a single unit and baked a unit count of 1 into the graph). Output files: runtime/armynet/g2-onnx/{export.out,bench-1.out,bench-8.out,quant.out}.

## 1. What already exists (built and measured 11-24, results/armynet/log-2026-11.md)

| Part | State |
|---|---|
| ONNX export (`export_onnx.py`) | main graph with symbolic unit counts, force heads, offset head. G2 today matches PyTorch to 1e-5 (main, forces, offset) at 15 and 30 units. |
| Runtime without PyTorch (`netrun.py`) | serve.py runs either backend behind one numpy interface; no torch import on the ONNX path; ORT thread spinning off. |
| Package (`package_serve.py`) | PyInstaller folder, numpy + onnxruntime, no Python install. 116 MB with the model on 11-24; the build in matches/_pyinstaller/dist is 78 MB without it. |
| DLL launch (`ArmyNetLaunch`, ArmyNetBridge.inc) | each bot with the army option starts its own server from armynet-launch.txt, with its own folder and log. Tested 11-24: 2v2 at 4x, both bots launched, 180/180 decisions from the package. Servers exit 60 s after the game stops. Never shipped: online play still runs play_online.py on the GPU for one seat. |
| Cost beside a game (11-24) | 8v8 at 1x, all 8 seats on CPU servers: ~0.11 s a decision, game 12-15% slower in wall time (ms/frame mid-game 48-70 against 40-50). |
| Open since 11-24 | unit-stats tables are per game version (the bridge should write them); the lighter map path was proposed and never trained. |

So the plumbing for no install and no separate launch exists. What is missing is a model cheap enough on CPU.

## 2. G2 as served, on CPU

Size: 8,016,065 parameters. The checkpoint is 30.6 MB; ONNX is 33 MB (main 31 MB with its weights, forces 1.6 MB, offset 0.4 MB). Architecture: map grid of 31 channels at 64x64, conv widths c = 96 (64x64), 2c (32x32) and d = 256 (16x16), with a skip path back up to 64x64; d = 256 tokens; 4 attention layers.

**One decision step** (main graph + force heads + offset, as serve calls them; inputs built from a real state, then resized to n of our units and k enemies), ms, median (p90 within 5%):

| runtime, threads | n30 k150 | n100 k400 | n200 k1000 |
|---|---|---|---|
| PyTorch, 1 | 88.7 | 99.1 | 126.8 |
| PyTorch, 4 | 36.2 | 44.0 | 52.4 |
| ONNX, 1 | 75.5 | 87.7 | 117.6 |
| ONNX, 4 | 30.6 | 38.1 | 47.0 |

Sizes come from his hosted games (replays of 15 recent ones): an AI seat fields a median of ~30 combat units (p90 ~100, max ~200). The human side fields ~150-400 (max ~1,360).

**8 seats on one machine** (8 ONNX processes at once, 1 thread each, every step back to back):

| size | ms per step, the 8 processes |
|---|---|
| n30 k150 | 105-111 (p90 113-125) |
| n100 k400 | 123-128 (p90 132-138) |

**Where the time goes.** The main graph with 2 units and 2 enemies takes 66 ms of 72 ms (n30 k150): the map grid is ~90% of a step, and units barely matter. By count of multiply-adds, the grid is ~3.2 G per step: the 64x64 level 46%, 32x32 41%, 16x16 13%. ORT's 11-24 profile agreed (convolutions 65%; the two full-resolution convs 36%). Serve's Python input building adds ~11 ms a decision (11-24 cProfile).

**Memory per process.** Peak working set is 485-492 MB (ONNX) and 512 MB (PyTorch). These are upper bounds: the bench builds its inputs through data.py, which imports torch. The packaged server, without torch, was not measured.

**int8.** Dynamic int8 quantisation is not a route. This ONNX Runtime has no int8 convolution kernel (ConvInteger), so only the matrix multiplies quantise. That leaves the grid in fp32 and the step unchanged (70.5 against 72.5 ms). It also moves the chosen target cell in 35% of states (cell argmax agreement 0.647 over 5 states).

## 3. Decision rate and the CPU budget per seat

The bot writes its state every 10 frames while served, and serve answers each new state. That is 3 decisions a second per seat at 1x; a slower server answers the newest state and skips the rest.

At G2's cost under load (~110 ms), each seat uses ~0.33 of a core, so 8 seats use ~2.6 cores. On 11-24 that showed as the game running 12-15% slower.

His hosted 8-seat games keep their pace if the eight servers together stay near one core of this machine. That is about 0.12 core a seat, or ≤ 40 ms a decision at 3 a second, Python input building included. Typical players' CPUs (4-6 cores, slower per core) need more margin, so the target I propose is **≤ 20 ms a decision here on 1 thread**: 4-5x cheaper than G2. Halving the decision rate (1.5 a second) would give another 2x, but only if it costs no strength; that is measurable, see 5.

## 4. How much smaller or faster a student must be

The lever is the map path, not the attention or the units.

| student (grid c / token d / layers) | grid multiply-adds | against G2 | estimated step here, 1 thread |
|---|---|---|---|
| G2: 96 / 256 / 4 | 3.19 G | 1x | 75 ms |
| S1: 48 / 256 / 4 | 1.19 G | 2.7x | ~35 ms |
| S2: 32 / 128 / 3 | 0.45 G | 7x | ~15-20 ms (with ~5 ms of token work and the Python input building) |

S2 meets the 20-ms target with room for the input building. Its weights would be ~2-3 MB, which also brings memory per server down well below G2's. A further option is a cheaper upsampling path back to 64x64 (the cell and offset heads need full resolution; the encoder does not).

## 5. Play strength of a smaller student: not measured yet, and how to measure it

No student exists, and the PC does not train (Fable's standing rule), so the strength loss cannot be stated today. Proposed, all judged head-to-head against G2 with G2's standard settings:

1. **Cost of being late, no training needed.** G2 on CPU ONNX, 1 thread (answers ~100 ms later), against G2 on the GPU. Red Comet, both seatings, 16 games. If this alone loses games, the budget must also cap latency, not only CPU.
2. **Cost of a slower rate, no training needed.** G2 answering every second state (1.5 a second) against G2 at 3 a second, same 16 games. This needs a thin wrapper beside serve (serve.py stays as it is). If it is free, the per-seat budget doubles.
3. **Students (Mac).** S1 and S2, the same inputs, distilled on G2's outputs (place, kind, act, force heads; soft targets over the set, plus the players' labels at a small weight), G2's gentle recipe otherwise. Each judged against G2 over 32 games on Red Comet, both seatings, read against the H0 vs H0s2 floor. Then 8v8 Ditched, all 8 of our seats on the student against all 8 on G2, territory share and wins (the territory instrument, tools/armynet/territory.py).

Tests 1 and 2 need 2 engines for about 3 h each. They would take my 2 engines from the team-game recording; say if they should go first.

## 6. Recommended route

1. **Delivery: the helper process, as built.** The DLL starts the packaged ONNX Runtime server per seat. Putting ONNX Runtime inside the DLL would save the file exchange, but inference cannot run on the sim thread, and serve's Python input building (~11 ms a decision) would have to be ported to C++ first. That port is worth doing later, but it is not the first step. Ship order: export the chosen model, package it, write armynet-launch.txt in the Apex folder, and turn the option on by default only after the head-to-head below.
2. **Model: a distilled student with a lighter map path (S2 first, S1 as the fallback)**, trained on the Mac on G2's outputs. Quantised G2 is out: there are no int8 convolutions here, and it moves G2's target cell.
3. **Gate:** the student keeps G2's strength head-to-head (32 games, inside the floor), and 8 student seats cost ≤ 3% of game time in an 8v8 at 1x (the 11-24 pair method, against the control without servers).
4. Run 1 and 2 of section 5 first, since they need no training and set how hard the student must squeeze.
