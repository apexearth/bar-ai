# The army-model bridge writes each seat's state separately, and teammates' enemy rows disagree

**Since:** 2026-12-07 (lag sweep, `results/armynet/2026-12-07-lag-sweep-what-a-served-seat-costs-by-arm-30-minutes.md`).
Approved to design and build (Fable L14) once the serve's first measured step is in. The serve's step 1 is in: five
exact fixes, 768/768 identical, -21% CPU.

## Cost

Arm A' (stub8: 8 served seats answered empty, no model) against base:
- Worst per-AI frame: 1.118 ms against 0.486.
- The C++ part: ~1.3 ms a frame early and ~3.3 ms late, for 8 seats, on the sim thread.

`ArmyNetWriteState` (`cpp/src/circuit/ArmyNetBridge.inc`) runs every 10 frames for every served seat. Each write:
- walks every ally-team unit, with 6-7 engine calls each, plus `GetCurrentCommands` for the seat's own mobiles;
- walks every enemy.

The file itself costs the serve about 7 ms each time it opens a freshly written state, on this PC with antivirus
real-time scanning on (0.2 ms to read the same file again). One shared file per team pays it once per team. A
non-file channel avoids it.

On a 4-seat team the same ally-team and enemy rows are written four times. The stub arms held their armies, so their
late row counts (1,230 a seat at 28 min) overstate the late cost. An unheld stub8 rerun sizes it before the gain is
claimed.

## Design (Fable L14)

- One writer per ally team.
- Buildings written on change.
- Per-seat lines only for the seat's own units' tasks (cmd, tx, tz) and the seat's B/L/K lines.
- Rows for units the model never orders capped, if parity allows.

Then: DLL build, desync netmatch, reviewer, his word. The serve's gate after the change: with one shared file per ally
team, the shared view must give byte-identical answers to separate serves reading that same file.

### What is shared and what is per seat (from `ArmyNetWriteState`)

- **Shared by the ally team.** The U row of every ally-team unit except its command fields: position, velocity, health,
  build progress, and the sight bits (the shift is the ally team's, the same for every seat). Every enemy U row.
  Buildings on the 10-s step.
- **Per seat.**
  - Its own mobiles' command (c, tx, tz). Only the owning seat's unit wrapper reads the queue (bridge-seat-commands).
  - X hits on its own units. They come from that seat's damage events and health map.
  - The B economy line and the L builds.
  - K losses/kills and the seen dead.
  - The frame and end lines.

### Enemy rows read as training read them

The writer reads each in-sight enemy's position, velocity and health from the engine at write time (`e->GetUnit()`
calls), not from `CEnemyUnit`. The recorder did this (`Spring.GetUnitPosition` every 10 frames). The read then no longer
depends on which seat writes first or on the staggered team update.

**Radar-only enemies: settled from the code.**
- The recorder sets `specfullview 1` (`tools/replay_orders_widget.lua:112`), so every training row holds the unit's
  true position, velocity, health and type, radar-only units included. Only the sight bits say what the side saw.
- Live, the AI callback (`CAICallback::GetUnitPos`, `AICallback.cpp:621`) gives a radar-only unit's error position
  (`GetErrorPos`). The error is 96 elmos at base (`defBaseRadarErrorSize`) and doubles per step of the side's radar
  error, as jamming raises it. The bridge writes health 1 and the type only if the unit was once seen.
- The no-hidden-information ruling allows only the live read. The writer therefore reads radar-only rows at write time
  through the callback: the error position a player sees, current rather than a 10-frame-old `CEnemyUnit` copy.
- The gap between training and live for these rows (position up to ~96+ elmos, health, type) is closed on the training
  side: the replay rows of radar-only units get the engine's error and lose health and unseen type, as live has them.
  That is a training-data item for the next model, written into (o), not part of this build.
- Today radar-only units enter the inputs as the count channel 9 (`data.py:2003`); an error of up to 96 elmos moves a
  unit one cell at most (cells 128 x 96 on an 8192 x 6144 map).

### Phases

1. **One read per team, files unchanged.**
   - The first seat to write in a frame builds the team's row strings once: ally rows with c = -1 and the enemy rows,
     cached by frame.
   - Every seat writes its file from that cache. It swaps in its own mobiles' rows with their commands, in the same row
     order, then adds its own X/B/L/K/E lines.
   - The engine calls are made once per team instead of once per seat. The serve and the native helper are unchanged.
   - Gates:
     - `mate_diff.py`: zero differing rows between teammates apart from own commands.
     - The seat check stays ok.
     - The desync netmatch.
     - An unheld stub8 rerun for `anet.write`.
2. **The pipe.**
   - The serve or the helper owns `\\.\pipe\barai-armynet-<pid>-<allyteam>`.
   - The writer sends the shared block once per team and each seat's block as its own message.
   - A writer thread per team does the blocking I/O, so the sim thread only swaps a buffer. A reader thread fills each
     seat's latest answer. `ArmyNetWaitOrders` waits on a condition variable with its timeout instead of polling the
     file.
   - With no pipe connected, the bridge writes files as in phase 1, so the shipped 4M helper and old serves keep working.
   - Gates:
     - The same answers through the pipe as through files on a replayed capture.
     - `anet.read` and `anet.write` before and after.
     - The desync netmatch.
3. **The shared view and the batched forward in the serve.**
   - One process per ally team reads the shared block once. It builds the shared inputs once and the per-seat parts per
     seat, then runs the seats' forwards in one batch.
   - Gate: byte-identical answers against separate serves reading the same shared stream (CPU).

Buildings stay on the 10-s step (the recorder's cadence) until a parity read shows writing them on change moves no
answer. Capping the rows of units the model never orders waits for the same kind of read.

## The channel: off freshly written files (Fable L18)

Each served seat, every 10 frames, on the sim thread: `ArmyNetWriteState` writes `armynet_state.txt` (truncate and
write, no rename), and `ArmyNetReadOrders` reads `armynet_orders.txt` whole (`anet.write` / `anet.read` in the perf
jobs line). The serve reads each fresh state file whole.

Measured on this PC (antivirus real-time scanning on; `runtime/armynet/arms/l9/chan_cost.py`, medians):

| | fresh file | named pipe, same bytes |
|---|---|---|
| state, ~95 KB: write + rename | 0.75 ms | 0.05 ms round trip |
| state: first read (serve) | 5.3 ms (0.2 when read again) | |
| orders, ~0.5 KB: write + rename (serve) | 0.58 ms | 0.03 ms round trip |
| orders: first read (engine) | 0.56 ms | |

stub8, 28-29 min, one seat: `anet.write` 337-372 ms over 180 calls (~2 ms each, rows and file), `anet.read` 120 ms over
180 (0.67 ms each, nearly all the scan of a fresh small file). For 8 seats, the file part on the sim thread is about
(0.75 + 0.6) x 8 / 10 = ~1.1 ms a frame, a third or more of the bridge's late cost. On the serve's side it is ~5-7 ms a
decision.

Against an exclusion he could set for the armynet folders: the exclusion removes the scans (the reads would fall to
~0.2 ms) but keeps the filesystem calls. It needs an administrator on each PC, so it helps his hosted games and no
player of a release. A pipe removes both everywhere and needs no setting:
- The serve (or the native helper) owns one pipe per ally team, `\\.\pipe\barai-armynet-<game>-<allyteam>`. The team's
  single writer connects and sends each state as one length-prefixed message. Orders come back on the same pipe, one
  message per seat.
- Non-blocking on the engine side: a write that cannot complete is dropped, and the next state replaces it. A read
  takes whatever answer has arrived and never waits (the wait mode keeps its timeout).
- The files stay as the fallback and the capture format: `state_capture.py` and `serve_replay` read files, so the pipe
  server can mirror each message to a file only when capture is on.
- Linux: a Unix socket at the same name under the write dir; same messages.
- Desync: host-only, like the files; nothing synced changes.

Agreed (Fable L22): the pipe goes in the same build as the one-writer change, with files as fallback and capture
format. No exclusion is asked of him.

## Specification for review (12-07, before any C++)

### The writer

- **Where.** The team block lives on `CAllyTeam` (one object per ally team, shared by our seats in the process):
  `std::string armyNetRows`, `int armyNetRowsFrame`, and the per-unit row offsets of the team's mobiles
  (`std::unordered_map<Id, std::pair<size_t, size_t>>`), so a seat can swap its own rows in.
- **When.** In `ArmyNetUpdate`, at `frame % 10 == 0`, the first served seat to run that frame (engine AIs update one
  after another on the sim thread) finds `armyNetRowsFrame != frame` and builds the block. The others reuse it. Every
  value in the block is read at write time from the engine, so the block does not depend on which seat builds it or on
  the staggered `CAllyTeam::Update`.
- **The block.** Every ally-team unit as today, with c, tx, tz = -1. Every enemy from the builder's `GetEnemyInfos()` as
  below. Buildings only on the 10-s step, as today. Row order as today: friendly-units map order, then the enemy-infos
  map order.
- **Per seat.** The seat walks its own mobiles (`GetTeamUnits`, its own wrappers, so `GetCurrentCommands` reads the real
  queue) and replaces those units' rows with c, tx, tz filled, at the same offsets. It then appends its X, B, L, K and E
  lines as today. The file each seat writes has the same format and row order as today; only the enemy values change.
- **Served seats only.** A seat that no server answers keeps today's 10-s write and does not build the block.

### Reading enemy rows at write time

- **In sight** (`e->IsInLOS()`): `Unit* u = e->GetUnit()`; then `u->GetPos()`, `u->GetVel()`, and `u->GetHealth()`
  over the def's maximum. These are the callback's reads of a visible unit: what a player sees and what the recorder
  read.
- **Radar only:** `u->GetPos()` (the callback's error position) and `u->GetVel()`. Health stays 1 and the type stays as
  known, as today.
- **Neither:** skipped, as today. A zero position from the callback (the unit left sight between the info update and
  the read) falls back to `e->GetPos()`, counted in the minute log line.
- Team and sight bits as today. The extra engine calls are 3-4 per enemy, made once per team instead of once per seat.

### The channel

- **Name.** `\\.\pipe\barai-armynet-<h>-<allyteam>`, where h = 8 hex characters of a hash of the bridge root folder (the
  write dir's Apex/ or the version folder, the one `armyNetDir` sits under). The serve computes the same name from its
  `--dir`.
- **Messages.** A 4-byte little-endian length, then the bytes of one state as the file holds it today (F ... E). One
  message per seat per write. The shared rows go once per team only once the serve reads the shared form (phase 3);
  until then each seat's message is its full state, as its file is. Answers: one message per seat, today's orders text
  (O ... E), led by a `T <team>` line so one pipe serves the team.
- **Threads.**
  - A writer thread per ally team owns the pipe handle. The sim thread only moves a finished string into a slot (mutex
    and swap), one slot per seat; a newer state replaces an unsent one.
  - A reader thread parses answers into each seat's latest-answer slot. `ArmyNetReadOrders` takes the slot (mutex and
    swap) instead of reading the file. `ArmyNetWaitOrders` waits on a condition variable with the same timeout.
  - Neither thread calls the engine or the callback; all engine reads stay on the sim thread.
- **Connect.** At the first served write and every 10 s while unconnected: `CreateFile` on the name, non-blocking. On
  failure, or on any broken pipe, the seat writes and reads files exactly as today. The shipped 4M helper and old serves
  never open a pipe, so they keep working.
- **Capture.** The serve writes each received state to `armynet_state.txt` only when started with `--capture` (or
  `state_capture.py` asks for it), so captures and `serve_replay` keep their format.
- **Linux.** `AF_UNIX` at `<write dir>/armynet-<h>-<allyteam>.sock`, the same messages.

### Parity plan

1. **Before.** One Comet Catcher 4v4 at a fixed seed, all 8 seats served by the stub, `state_capture.py` on every seat:
   today's states.
2. **After the build, files forced (no pipe).**
   - `mate_diff.py`: zero differing enemy rows between teammates. Own command rows are equal to the owning seat's;
     `seat_check` ok every minute.
   - Against the before set at the same frames: ally rows identical apart from where units moved (the game diverges;
     compare the first 60 s, before it does). Enemy in-sight rows within the 10-frame staleness (the gap measured
     today: median 3 elmos).
   - The recorder on that game's replay (`replay_orders.py`) against the bridge's in-sight enemy rows at the same frames:
     equal position to the elmo for in-sight units. This is the check that live now reads what training read.
3. **Pipe against files.** The same capture replayed through both channels (a test harness feeds the DLL's writer path
   or the serve's reader): the serve receives byte-identical state text, and its answers are byte-identical.
4. **Effect size.** The model's argmax place on the late set with the old (stale) enemy rows against the new: the share
   of forces whose place changes, the same parity read as for any input change.

### Desync plan

- **What changes.** New engine calls are reads only: `Unit::GetPos/GetVel/GetHealth` through the AI callback, which
  goes through `GetInLosAndRadarUnit` and mutates nothing. Pipe I/O is host-local, as the files are. No synced Lua, no
  pathing, no RNG.
- **Check.** `tools/run_netmatch.py` 4v4 12 min with all 8 seats served by the stub, the pipe connected. Pass: the peer
  simulated to the end (the tool says INVALID otherwise), the AngelScript error count is 0, and there are 0
  `Sync error for` lines. The same run again with the pipe absent (the files fallback). The
  `grep -rn -- '->InitPath(\|->GetApproximateLength('` check over `cpp/src` stays at the stock call only.

### Then

DLL build on lane hist (no game of his running), the parity and desync runs above, Fable's reviewer, his word. The
watched 8-seat FPS game before and after the change follows.

## Finding: teammates do not write the same enemy rows today

Measured on the gpu8 capture (`G:/bar-ai-archive/lagsweep/gpu8`) with `runtime/armynet/arms/l9/mate_diff.py` and
`mate_gap.py`:
- Teammates' files hold the same units. Own-unit cmd/tx/tz and the B/L/K/E lines differ by design.
- Seat t4, the first seat of its ally team, differs from all three teammates on enemy rows. Among those rows, 24% differ
  in position: 31% of in-sight rows and 21% of radar-only rows. Gaps: median 3 elmos, 90th percentile 11, max 70. Some
  rows also differ in velocity and health.
- t5, t6 and t7 agree with each other on every enemy row, and so do all pairs on the other team.

**Cause (from the code).**
- The ally team's shared enemy data (`CEnemyUnit` position, velocity, health) is refreshed only by the team's first AI,
  in `CAllyTeam::Update`. `CEnemyManager::UpdateEnemyDatas` staggers it: `THREAT_UPDATE_RATE` is 10 frames, one of
  which draws the threat map, so a ninth of the enemies is refreshed on each of the other nine frames.
- In `CCircuitAI::Update`, `ArmyNetUpdate(frame)` (line 1096) runs before `allyTeam->Update(this)` (line 1108).
- So on a write frame the first seat writes before that frame's slice is refreshed, and its teammates, updated after it
  in the same frame, write after. For that slice, the first seat's rows are the older read: one refresh (10 frames)
  behind its teammates'.
- On a team whose write frame (frame % 10 == 0) is its threat-draw frame, no slice is refreshed then, so its seats
  agree. That fits the other team.

**Which read the model was trained on.** The replay recorder (`tools/replay_orders_widget.lua`) samples every 10 frames
with `Spring.GetUnitPosition` / `GetUnitVelocity`: the engine's current position for in-sight and radar units alike.
Live, every seat reads the cached `CEnemyUnit` data, which is up to 10 frames old, and the first seat reads one slice
older still. Neither live read matches training. The single writer should write after the team update. Better, it should
read the enemies' current positions as the recorder does, so live matches training rather than whichever seat is
fresher.

## Check

`mate_diff.py <seat> <seat>` on a capture taken after the change: zero differing enemy rows between teammates.

## Phase 1 built and measured (12-07, lane hist, not deployed anywhere else)

The diff: `runtime/armynet/arms/l9/bridge-phase1.diff` (`ArmyNetBridge.inc`, `CircuitAI.h`, `AllyTeam.h`). The pipe is
not in it yet. As specified above, plus `BARAI_ARMYNET_PARITY=1`, which also writes every 60th frame's state twice
(live enemy rows and the enemy cache's) under `armynet-t<n>/parity/` for the parity read. Off by default.

Two games, Comet Catcher 4v4 at seed 1, all 8 seats stub-served and captured, replays kept:
`bridge-before-cc4` (today's DLL) and `bridge-after-cc4` (phase 1). Both pass gate 1, and no seat_check FAIL.

| | before | after |
|---|---|---|
| in-sight enemy rows vs the recorder on the replay | median 4 elmos, q99 53, max 694 | median 0, q99 9, max 10 |
| radar-only rows vs the recorder | median 51, q99 85, type differs 23% | median 50, q99 83, type differs 32% |
| teammates t0/t1, rows only one lists | 6 / 29 | 0 / 0 |
| teammates, fields differing | own command fields only | own command fields only (also t4/t6) |
| `anet.write`, 8 seats, minutes 10-15 | 1.44 ms a call | 0.86 ms a call (parity files included) |

- The radar rows stay as a player sees them, as the ruling requires. Their gap is the training-data item in (o).
- The recorder lists 1,064 in-sight units the bridge does not (2%; before, 616). These are units the seats' enemy lists
  had not yet registered.
- `zeroPos` (the callback gave no position) was 0 all game.

Parity read (`parity_read.py`, `parity_standing.py`, `parity_aa.py`). The after game's 8 seats were served twice through
the online serve and model with argmax places (no `--sample-place`), once on the live enemy rows and once on the enemy
cache's, every 60th frame (3,608 decisions).
- Noise floor: the live set served twice gives 451 of 451 answers byte-identical, so every difference below comes from
  the enemy rows.
- Per decision, over orders sent: 50.7% of decisions differ in some order. Of the orders sent, 0.9% change command or
  target unit and 13.6% move the place by more than 64 elmos. 79% are sent in one run only; the serve sends a unit an
  order only when it changes, so that share mostly reflects timing.
- Standing orders (each unit's last order, over 91,815 unit-decisions): command or target unit differs on 7.3%, and the
  place differs by more than 64 elmos on 75.8% (56.2% by more than 256). The two runs drift apart through the serve's
  memory, so this is the accumulated effect over a game, not the effect of one decision.

**The 2% the recorder lists and the seats do not (Fable L28 (1), `unreg.py`).** It is neither a timing gap nor a class
gap. Every one of the 1,064 rows (608 of 616 before the change) comes after that unit's death by the recorder's K line,
within 90 frames. The recorder samples `Spring.GetAllUnits`, which keeps a unit through its death animation, while the
AI drops it at its death event. By type they are armpw 836, armck 128, armrectr 44 and a few others, all finished
mobiles. The 8 rows before the change that were alive were nanoframes. So the training data holds dead units as live
enemies for up to 3 s. That is a recorder item for (o), not a bridge bug.

**Where the moved orders sit (Fable L28 (2), `parity_split.py`).** These are orders sent in both runs with the same
command; 2,054 moved by more than 64 elmos and 942 did not. The question is whether an enemy row changed (live against
cached) near the unit or either target:

| within | moved | not moved |
|---|---|---|
| 400 elmos | 19.6% | 17.4% |
| 800 elmos | 53.1% | 38.3% |
| 1500 elmos | 94.5% | 81.7% |

Most moved orders have no changed row within 400 elmos. The move comes through the model's whole view and its memory
(the runs drift apart over the game), not from the row beside the unit. Phase 1 is therefore a model-sized change to
play, not a no-op. The after rows are the ones that match the training recorder: in-sight median 0 elmos against 4,
and max 10 against 694.

**Reviewer findings (Fable L29), all fixed in the same diff:**
1. seat_check's moving test read velocity stored x30 against the per-frame threshold, so the after game's 0 FAIL was
   not like for like. The velocity is now stored raw. The rerun is below.
2. Only served seats build the team block. A seat no server answers (it writes at the 10-s building step) builds a
   private copy and never the team's. The team block therefore always walks the first served seat's enemy list,
   mobiles and buildings alike. Its own seat keeps the order of a per-seat `std::map` enemy list, which is why it was
   kept over the ally team's shared manager (an `unordered_map`).
3. The snprintf length is clamped to the buffer, with n<0 handled.
4. Row strings are reused across writes and each row is one snprintf. head is reserved. The health maps are
   `unordered_map`. Own command rows append prefix and fields with no substr.
5. zeroPos counts per game minute and is logged as `zeroPosLastMin`.

**How the files differ from the old writer's, beyond position:**
- The blip-team memory (`foeTeam`) moved to the ally team, so a blip's last-seen team can come from a teammate. The
  cached parity rows are therefore not exactly what the old per-seat writer would have written.
- For a seat that is not the builder, live and cached rows differ in membership as well as position: the live rows
  walk the builder's enemy list and the cached rows the seat's own.
- The per-seat pass filters the block by team instead of walking `GetTeamUnits`. A unit of ours that the ally team
  does not list has no row.

**Rerun on the fixed build (`bridge-after2-cc4`, parity off, same seed):** gate 1 clean.
- seat_check: 128 lines, 0 FAIL, 61 lines with a held unit moving (before game: 128, 0 FAIL, 50). The first after
  game's 0 FAIL was not like for like (finding 1) and is superseded by this one.
- `anet.write`, 8 seats, minutes 10-15: 0.76 ms a call, against 1.44 before (-47%). This replaces the 0.86 figure,
  which included the parity files.
- In-sight rows against the recorder: median 0, q99 8, max 11 elmos. Radar rows: median 50 elmos.
- Teammates t0/t1 and t4/t6: 0 rows one-sided; only their own command fields differ.
- `zeroPosLastMin`: 0 in every minute.

## Phase 2: the channel (built 12-07, lane hist)

- The serve, started with `--pipe`, opens `\.\pipe\barai-armynet-<pid>-<seat dir>` (a Unix socket off Windows) and
  names it in `armynet_pipe.txt`; the bridge deletes a stale name at start. A seat tries to connect every 10 s while
  unconnected. Messages use multiprocessing's framing: one pipe message each on Windows, a 4-byte length elsewhere.
- One I/O thread per seat moves bytes only and never calls the engine. A newer state replaces an unsent one; the
  newest answer is taken. Wait mode waits on a condition for an answer at or after the state's frame.
- A failure ends the seat's I/O thread; the seat notices at its next write tick (10 frames when served, else 300),
  keeps any answer that had arrived, drops the handle, writes files again and retries the name every 10 s. The serve
  clears only the connection that failed and reads the file again; it still exits (code 3) when the file then stays
  still for 60 s, as at a game's end. The file is written as well only with `BARAI_ARMYNET_PIPECHECK=1` (bot) or
  `--capture` (serve).
- For 2 s after connecting, a seat reads the orders file as well, so the answer in flight at the switch still lands.
- The serve puts the name back if the bot's start deleted it (a serve started before the game) and logs
  `channel: pipe|files` once a minute.
- Files stay the default: nothing launches the serve with `--pipe` except `runtime/armynet/arms/l9/p2_pipe.py`. The
  bot's own launch (ArmyNetLaunch, his online games) is unchanged.

Checks:
- The serve's file path is unchanged: t6-late replayed through the serve with and without the edits, 768 of 768
  answers byte-identical.
- The class alone (a test exe against multiprocessing's Listener, echo): 33 messages of 7 B to 1 MB, both directions,
  sizes either side of the 64 KB read buffer, all equal.
- Byte check (`p2-pipe-check`, Comet 4v4 seed 1, model on t0-t3 by pipe, stub on t4-t7 by files, the bot writing
  both): 2,634 channel states per seat, each equal to the file of its frame, 0 differ; gate 1 clean; 0 wait timeouts;
  the channel opened once per seat at frame 600 and closed only at game end.
- Pipe against files, one game each, check off (`p2-pipe`, `p2-files`):

| | pipe | files |
|---|---|---|
| `anet.write`, 8 seats (4 on the channel), minutes 10-15, a call | 0.57 ms | 0.71 ms |
| answer latency t0-t3, minutes 10-14, mean | 0.08 s | 0.10 s |
| answer latency, max | 0.19 s | 0.31 s |
| wait timeouts | 0 | 0 |

Open: the Unix-socket branch is written but not compiled (no Linux build here); a seat on the channel writes no
`armynet_state.txt`, so a tool that reads that file needs the serve's `--capture`.

## Line order after fix (4) (Fable L31)

The maps fix (4) made unordered (`armyNetHp`, `hpNow`, the block's `hp` and `mobile`, `mine`) are filled and probed by
key, never walked to write a line. Every line is written by walking an ordered container: the block's row vector
(ally rows from the team's `std::map` of friendly units, enemy rows from the seat's ordered enemy list), `armyNetHitBy`
(`std::map`) for X lines, `armyNetSeenDead` (a vector) for the K line. Walking `block.mobile` only fills `mine` (by
row) and sums counts.

Measured on the same-seed pair `bridge-after-cc4` (pre-fix) and `bridge-after2-cc4` (fixed), `p1_order.py`, 8 seats,
~2,640 frames each: no frame holds the same lines in another order; on the 46-49 frames a seat where both builds list
the same units, the unit order is identical in every one; in every state of both builds the U ids run in two
ascending runs (ally, then enemy) and X lines ascend by unit id. The games part from frame 60 on values (the first
difference is the B line's income, 0.5 against 0.3), not on order.

## Open, pre-existing (not phase 1's)

- The team's friendly unit list is refreshed up to 15 frames late, so a unit that died since can still get a row.
- `foeTeam` is never erased, so a reused unit id can carry an earlier unit's team until it is next seen.

### Review fixes (Fable L32) and the phase 2 gate

All seven review findings held against the code and are fixed (Linux shutdown before the join and the serve stopped
before the channel; the serve clears only the failed connection; the name republished and the live channel logged;
no answer lost at connect or break; the dead flag set under the lock; the name checked and opened at identification
level; thread, event, CLOEXEC, MSG_NOSIGNAL and malformed-head guards).

| test | result |
|---|---|
| the class alone, Windows (mingw) and Linux (g++-13, `-Wall -Wextra` clean): echo 7 B - 1 MB, 33 messages | all equal, both |
| a serve that never reads (6 s), 40 x 1 MB sent: `Close()` | returns in 0 ms, both |
| a serve that answers once and exits: `Wait` | returns at once, alive false, the first answer kept, both |
| the serve's file path after the fixes (t6-late replay against the saved baseline answers) | 768 of 768 identical |
| `p2-faults`: t0's serve killed at frame 7,227, restarted 20 s later under a new pid | seat back to files at 7,240, on the new pid's channel at 8,700, served from 8,990; 0 timeouts |
| `p2-faults`: t1's serve started before the engine on the last game's static | name deleted by the bot's start, republished, seat on the channel from frame 300 all game |

Gate 1 clean. Further gate tests named by the reviewer were cut off in transit; asked for again.

### Phase 2 gate (Fable L32): before anything hosted, run only when no game of his is on

| | test | pass when |
|---|---|---|
| a | kill the serve mid-game, restart under a new pid | the seat falls back to files, reconnects (opens=2), the army goes back to the AI no later than 20 s after the last orders |
| b | suspend the serve 60 s, then end the game | the engine exits promptly |
| c | remove an AI and resign a seat mid-game, the channel connected | no crash; the I/O thread joined |
| d | run_netmatch 4v4 with the channel connected | no sync errors |
| e | all 8 seats on the channel | anet.write and latency reported |
| f | a 2,000-unit state through the real bridge | carried whole, no timeouts |

Runner: `runtime/armynet/arms/l9/p2_gate.py <b|c|d|e8|e8files|f>`, (a) by `p2_faults.py`; (c) and (f) use
`game-patches/gadgets/dev_pipegate.lua` (KillTeam and spawn at a frame), inert unless its modoptions are set.

Results (12-07, the L32 build; no game of his on):

| | result | evidence |
|---|---|---|
| a | PASS | `p2-faults` t0: `channel closed: back to files` f=7240 (kill at 7227); `no orders for 20 s: 1 units back to the AI` f=7837, 20.3 s after the last orders; new pid's channel open f=8700, `opens=2`, lastOrders=8990 at f=9000, timeouts=0 |
| b | PASS | `p2-gate-b`: t0's serve suspended at f=7227 to the end; the engine exited 11.0 s after the cap against 13.5 s in `p2-gate-c` and `-f` with none suspended; gate 1 clean |
| c | PASS | `p2-gate-c`: `[BARAI_PIPEGATE] killteam frame=5400 team=2`, AI removed f=5405; `aikill 3` at f=7200, AI removed f=7207; both serves `channel lost ([WinError 232] The pipe is being closed)` (the bot closes the handle after the I/O thread's join); the game ran to f=14400; gate 1 clean |
| d | PASS | `p2-gate-d` (run_netmatch 4v4, 12 min, t0-t3 on the channel): host and peer to frame 21600, `sync errors: none`; 0 AngelScript errors; t0-t3 `channel=pipe opens=1 timeouts=0` |
| e | PASS | `p2-gate-e8` against `-e8files`, 8 model seats, minutes 10+: anet.write 0.33 against 0.75 ms a call; latency mean 0.096 against 0.122 s, max 0.18 against 0.36 s; all 8 `channel=pipe opens=1`, 0 timeouts; engine exit 27.1 against 29.1 s |
| f | PASS | `p2-gate-f`: `spawn ... team=0 def=armflea asked=1000 made=1000` and team=1 the same; largest channel state 135,460 bytes, 2,122 U rows, the 50 largest all whole (`F`..`E`); t0/t1 `channel=pipe opens=1 timeouts=0`. The model takes 0.8-0.9 s a decision at that size (its cost, not the channel's) |
