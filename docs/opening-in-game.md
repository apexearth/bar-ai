# The opening model in a game (step 5)

Chosen 12-20: **a native AI (C++ DLL) anyone can add in the lobby**, the network on the CPU through ONNX Runtime.
Built the same day; first games in `results/native/2026-12-20-first-games.md`. The other option was a test rig (a
Lua widget plus Python on the desktop GPU), only usable by us.

## How it plays
Each AI seat runs three plain parts around the network. None of them chooses anything.
1. **Reader** (`native/ai/reader.*`): fills the same tables the recorder writes, on the recorder's schedule, from
   what the engine's AI interface gives that side. Checked table by table against the recording of the same game.
   - its own and allied units with their queues
   - enemy units in sight, or on radar as dots with no type
   - rocks and wrecks, metal spots, map cells
   - economy, clock and its own recent orders
2. **Network** (`native/src/tokens.*`, `net.*`, `brain.*`): every 10 frames the orders drawn since the last step are
   sent first, so the next decision has them in its history; then, when the last decision is done, the tokens are
   built on the game thread (under 1 ms) and the decision is drawn on a worker thread. Is there an order
   now? Which unit, what kind, queue mode, state, what, where, facing, target, which other units join, each drawn
   from the model's chances. A remove names an item of the chosen unit's own queue (the game removes from no other).
   Test games set the AI option sync: the game waits for each decision, so a sped-up game sees every decision a
   real-time one would (without it, half of them were skipped at high speed).
   It gives the same decision as the Python model, checked case by case.
3. **Writer** (`native/ai/writer.*`): sends that order to the engine as drawn. An order the engine or the game
   refuses (a blocked build) is dropped and the next step draws again.

Ships as one folder: `SkirmishAI.dll`, `onnxruntime.dll` (1.21.0, loaded by full path), `model/encode.onnx` and
`model/heads.onnx`, and the lobby option files. Options: skill (default 55), seed, model folder, runtime library.

Limits:
- It knows only the first ~8 minutes; after that it is guessing in situations it never trained on.
- Orders it cannot give yet: area forms (0.4% of opening orders).
- An order to several units (5% of opening orders): the unit drawn first, then each other own unit joins by its own
  chance. Models from 12-21 on (results/opening/2026-12-21-group-orders.md); older ones give each order to one unit.
- When its play looks wrong, the fix is data, inputs or training, never a rule in these three parts.

## Cost, measured (12-20, machine busy with 4 recorder engines)
- A decision: 75-100 ms on one core on average in the first game minutes, up to 180 ms by minute 10 as the unit
  count grows. It runs beside the game, never in the game's frame.
- On the game thread: the reader 0.6-1.3 ms per frame, building the tokens 1.3-3.7 ms every 10 frames.

## Still to do
- Linux and Mac builds that give identical orders; a build per engine version.
- Decision time with many units (8v8): smaller inputs or a faster runtime setup, measured before chosen.
