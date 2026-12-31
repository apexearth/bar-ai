# Traps

Every trap here has the same shape: the thing did not work, and nothing said so. One line each:
the mechanism, then the check. The S numbers are cited by CLAUDE.md, tools and code comments, so
they never change; the evidence behind each is in git (`git log -p docs/25-silent-failures.md`).

## Method

- **The path fires is not evidence.** Firing proves a change is wired up, not what it displaced: twelve individually firing changes took head-to-head 2-2 to 0-8 and metal 141k to 33k. Judge on `composition.py`, one change at a time.
- **Instrument first.** Prove the path carries the decision before changing it; if the instrument shows the decision did not move, say so.
- **A sampled log is not a census**; a metric that cannot tell the two states apart is no evidence; two seeds cannot resolve a change.
- **Absence is the least reliable finding**: not finding a file, unit or call proves the search failed.
- **A rule that can decline to act counts how often it was asked** (a denominator beside an action term), or `deadcheck.py` cannot see it never fired.
- **Capture what you compare against before mutating it** (a target cleared 82 lines above the test that read it).

## The S list

- **S1** A variant that is only a *version* of BARb loads stock BARb in every hosted game (lobby sends no version). Check: own shortName; `run_match.py --drop-ai-version` reproduces.
- **S2** (removed) `ApexActive()` once ran stock logic in a plain 1v1; it now always returns true.
- **S3** An AngelScript compile error disables the variant and the match still runs near-stock. Check: grep the infolog for `ERR` and `Fix compilation errors`, never anchored on a filename (warnings-as-errors print with no file); `review.py` gate 1.
- **S4** AngelScript has no forward declarations: `Foo();` at global scope is a property and a `Name conflict`. Just call it; only a global's initializer depends on order (`as_scope.py`).
- **S5** A unit asked to build what its own def does not list is a silent no-op. Check: `unitdef.py <unit> --builds`.
- **S6** `aiMilitaryMgr.quota.attack` caps units sent to attack, not units built.
- **S7** An engine callback can be silently dead (`Game_getTeamResource*` read -1). Check: log the raw return once before building on it; route round via a gadget rules param.
- **S8** Deploying the AI is not deploying the gadget: an unpublished `apex_*` modoption runs the compiled default with no error. Check: `deploy_ai.py gadgets`, then grep the name in the deployed `dev_tunables.lua`.
- **S9** `GetBuilderThreatAt` reads off-map memory (crash at frame 3) and is zero almost everywhere. Guard with `OnMap()`; never trigger on it.
- **S10** Never answer a unit question from a filename search: defs sit in arbitrary folders and buildability is the constructors' buildoptions. Use `unitdef.py`.
- **S11** "This unit does not exist" is a claim about one tree: `BAR.sdd` is pinned, `vendor/bar` tracks master. `unitdef.py` labels the source.
- **S12** A duplicate `RegisterObjectMethod` kills the AI at init; `result.json` shows `crashed` with empty stats. Check the infolog for `Failed in call to function 'RegisterObjectMethod'`.
- **S13** An order is not applied when issued, and the lag grows with sim speed: "read and top up" loops issue an order per tick. Keep a ledger of what was sent; read only to confirm (`async-sim-orders`).
- **S14** `AiMakeTask` is a re-election on every task update: a rule that enqueues before returning orphans all but the first. Return the existing task.
- **S15** A watch game's infolog reaches the match dir only at game end; mid-game reads can be days old. Check the mtime first.
- **S16** `result.json` `teams[].team` is the spec index, not the engine team. Anchor sides on the spec's allyteam; test any new tool on a side-swapped game.
- **S17** Aggregate over the right unit: a team-wide median hid that the one rusher techs at 6 min.
- **S18** A `str.replace` / edit anchor that does not match does nothing. Assert it exists; mind CR in `cpp/` and some root files (`normalize_eol.py`).
- **S19** The deployed script can change under a running sweep. Classify each game from its own log, not from the file you edited.
- **S20** A latch-once cache is a decision about when: triggering its fill from a new caller changed the spot list (metal 8,775 to 3,150). Read such a global only once its owner filled it; a status line fires on every path, including declining.
- **S21** `pathlib.read_text()/write_text()` on Windows transcode to cp1252 and CRLF. Use `Edit`, or `encoding="utf-8"` and `write_bytes`; a `git diff --stat` larger than your edit is the tell.
- **S22** A named-lane deploy once shipped a stale lane snapshot (fixed). Check: grep a new symbol in the deployed tree after every deploy.
- **S23** A named-lane deploy once shipped the active lane's half-linked DLL and the engine seated nothing (fixed; `not found!` is now a crash). Check: md5 of the deployed DLL against its build output.
- **S24** At full sim speed a tail of builder orders lands late or never, and the stuck watch kills those tasks. Eco runs go at a capped `--speed`; both arms of a battery suffer it equally.
- **S25** `.barai-lane` was one file per checkout, so sessions shared a lane (fixed: claims keyed by session id; a session with no claim is refused by writing tools).
- **S26** A deploy with no local build once shipped the stale checked-in DLL, which lacked bindings (S3). `deploy` now refuses without `--repo-dll`.
- **S27** The engine discards a build order on a blocked square before queueing it: no error, no idle event, the builder stands holding a live task. `apex: com-still ... q=0` is the instrument; never read idle % off a full-speed battery.
- **S28** `GetEnemyCostAt` returns a count of visible units, not metal. Use `GetEnemyStructCostAt` for metal; audit any reader that compares it with metal.
- **S29** An uncapped battery measures the CPU: we are sliced against the wall clock and BARb is not. Every batch passes `--speed`.
- **S30** `byUs` on an enemy death is "attacker alive and ours": a bomb whose plane died reads -1. Count deaths in the strike's cell and window, whoever is credited.
- **S31** A hitch the AI's clock cannot see: a long console line costs `gui_chat.lua` quadratic time. Nothing long goes through `Spring.Echo`; `hitch.py` reads the infolog's wall gaps.
- **S32** An emergency whose exit is a growing target is a standing rule (a "panic" hoist that never ends). Bound the emergency; measure its outcome, not its firing.
- **S33** A subclass override can skip the chokepoint while the chokepoint's own log says it fired. `grep -l "::Execute(" task/builder/*.cpp`; an instrument's pass bar must be tighter than the complaint.
- **S34** A full-speed headless game on hilly maps stalls both AIs' economies. Cap the speed and check `ecotimeline.py`: a bank pinned at 100% from minute 2 is a stalled run.
- **S35** A refusal memory keyed only by position bans the ground for every def. Key refusals by what was refused.
- **S36** The script's "this cell fits" and the DLL's commit asked different questions. A site proved by one predicate and committed by another is not proved; log the commit's reason (`cell-refused`).
- **S37** An election that hands back the task the hand was just taken off makes the peel a no-op. A task remembered per unit is the unit's only while `GetUnits()` says so.
- **S38** An order to a unit that holds a DLL task is a suggestion: turrets told to reclaim were re-tasked to repair the same thing. Count what the unit is doing seconds later.
- **S39** Deploy once overwrote the trained nets with the repo stub. A file another process owns in a deployed tree must be named in the copy, not only in the checksum.
- **S40** Training rows keyed by decision frames repeat on clocked decisions every game. A "seen" key must contain something unique to the game.
- **S41** A field saved every batch and never loaded (trust pairs). For every field a save writes, find the line that reads it back.
- **S42** A strength test weighing one seat against the whole enemy side (fixed three times). In a team game "ours" is the side; `check.py` fails a `StrRatio` caller that does not count allies unless marked `// seat-local: <why>`.
- **S43** A field appended to a logged line broke its parser silently. When you append to a log line, grep `tools/` for its parser and run it on a fresh game.
- **S44** A comment named a guard that no longer existed; a `fightTasks` set holds freed tasks. Grep a guard's name before trusting a comment; scan `updateTasks` for live tasks.
- **S57** A unit joined a squad already launched (attack, raid, bomber run) and walked out alone to it; fixed per path three times and the next path leaked. The join window is one gate, `IFighterTask::JoinOpen`: `tools/joinwin_check.py` (in `check.py`) flags a join path that skips it, and `apex: joinwin-stat late=` must read 0 under `TUNE_GATHER`.

## Engine and binding facts that bite

- **S45** A recruit task's `Finish()` wipes the factory's whole build queue, so a line is ours or CircuitAI's, never both.
- **S46** SHIFT multiplies a factory build order by 5 and CTRL by 20; use `CMD_INSERT`.
- **S47** `cast<IBuilderTask@>` does not compile; call `GetBuildType`/`GetBuildPos`/`buildDef` on the `IUnitTask@`.
- **S48** `CCircuitUnit::GetHealthPercent()` is a 0..1 fraction.
- **S49** `aiMilitaryMgr.Enqueue(TaskF::Common(ATTACK))` crashes the DLL; change the quota and let the manager form the task.
- **S50** `aiEnemyMgr.GetEnemyPos()` is ZeroVector while no enemy group is known; enemy group data is LOS-only.
- **S51** AngelScript and JSON load at AI init: there is no hot reload, a new match is needed.
- **S52** `FixedRNGSeed` does not make runs reproducible (the DLL is multithreaded); a fixed seed also lets a search overfit one game.
- **S53** A lane name with a leading underscore deploys cleanly and the engine never finds it (the scan skips `_` directories).
- **S54** A failed ninja leaves the old DLL in place and deploy still says `(local build)`; piping ninja through grep hides its exit code. Build with `tools/build_dll.py`.
- **S55** `behaviour.json` names do not say what they do: `quota.thr_mod` is a divisor (lower = braver), `quota.attack` is overwritten at runtime by the massing code and by the C++ promotion bar, and a `retreat` list's length changes its meaning. Check the parser before an A/B of a config value.
- **S56** A unit name that resolves can still be a no-op: a real def nothing we field can build (`armfmkr` from ground constructors) gets requests and no buildings. Reachability is a closure from our constructors and factories (`check_unit_refs.py --builders`).
- **S58** A game update can rename a unit's customParam and a catalog read of the old key goes silent: `sweepfire` became `sweepfire_firetime`, and legbastion fell from 620 to 52 dps with no error. Check `apex: sweepfire-unread` after a game sync.
- **S60** `CCircuitDef.IsAvailable(frame)` is not "the game allows it": it also enforces behaviour.json's `since` and `cooldown`, and `maxThisUnit` folds in its `limit` -- BARb rules the market ignores (converters banned to 300 s, storage capped at 1). Gate on them and you have switched BARb's timers back on (fa52ae95).
- **S59** `OnMap()` is the map's rectangle, not ground: on a space or island map a point in bounds can be void, and a move there stands the unit at the edge. A move target needs `ai.CanDefReachAt` from the unit's position (`ComWalks`). The harness's first seat on Project SD-129 is void too: that commander dies at frame 1.
- **S61** Two `run_match.py` launches on one lane at the same moment shared the engine folder's start script: both engines read whichever was written first, so an A/B measured one arm twice (10-24). Fixed 10-27: the folder is claimed atomically (`engine.lock`, exclusive create; a dead engine's lock is cleared), so launches no longer need staggering. Fixed again 10-30: an EMPTY lock (claimed, pid not yet written) was read as dead and unlinked, so two launches in one instant still shared the folder and got one byte-identical merged infolog; an empty lock is now held for 10 s. Check: two matches with the same `infolog.txt` md5 shared a folder. Still check each run's `apex: tunable-opt` line before reading it.
- **S62** Headless games load the user widgets in `data/LuaUI/Widgets`, and any `[BARAI_RESULT]` line one prints is read as the match result (10-24: `barai_replay_export.lua` removing itself at load printed `reason=replayend frame=0`, and an afternoon of matches read as no winner, "every game hits the cap"). `run_match` now takes the last real result; after deploying widgets, check one result.json has `gameover` or `timelimit` with a nonzero frame; `tools/rescore_results.py` re-reads old ones.
- **S63** A policy weights file (`apex_pw_file`) of the wrong length is not an error: policy.as plays `PN_BEST` instead and logs `apex: policy ON src=best n=<layout> given=<file>`. On 10-28 two training searches played the shipped net in every game (8,400 weights against 9,413) and their nets all "leaned the same". Check `src=file` in a game before reading anything about its network; randsearch now pauses itself on any other source.
- **S64** A pretty-printed match JSON spreads a field over lines, so `grep -c` on `winner_specs` read zero wins for a whole session. Count results with `tools/wins.py`, never grep.
- **S65** Under the stock army a script-made fighter task is judged stock once it holds a ground unit (`IFighterTask::IsStockTask`), so its `Abort`/`Done` are dropped and `CRaidTask` runs `StockUpdate`, ignoring `SetRaidGoal`: on 11-16 the raid answer's squads roamed as stock raids and never released their units, and an A/B plus a release gate measured that. Check `stockarmy-stat ... leak=N abort=N` after an answer ends, and that its task count drops; a script task meant to stay the script's needs its units scriptFree and an `IsStockTask` exemption.
- **S66** A lane plays the game-side script in BAR.sdd `LuaRules/Configs/Apex<lane>/lane-<lane>/`, which wins over the engine AI folder's `script/`; copying a release tree into the engine folder alone left 12-03's lane games on an 11-29 script all day. Check: `diff -rq ai/<tree>/game-side/script <BAR.sdd>/LuaRules/Configs/Apex<lane>/lane-<lane>/script` is empty, or a field only the new script logs appears.
- **S67** A new lane (`lane.py init`) builds its DLL from a fresh BARb source that lacks the repo's C++ (`cpp/`), and `sync_cpp.py apply` keeps the old timestamps, so `build_dll.py` says "already current" and the script fails on missing bindings (`No matching symbol`). Check: after `lane.py init`, run `sync_cpp.py apply`, touch the applied files, build, then smoke.
- **S68** The game script has no `min`/`max` (nor `out` as a name), and `as_scope.py` passes both; the lane then fails to compile and plays nothing (12-20: a 4v4 batch ran at income 6-12 for ten minutes). Check: the count of `: ERR ` and `Fix compilation` in the GAME folder's infolog (the run log's `out` line) is 0 after the first round; the engine folder's infolog is the last game's until the next one starts.
- **S69** The stats gadget's lost and killed metal (`mLostReal`, `mKillReal`; `spendsplit.py`, every "lost a/b" figure) counts an unfinished frame at its full price and counts our own reclaims, so a side that places and drops frames reads as losing far more than it did (12-28: 13.1k read, 6.7k of finished units, 638 metal in 42 frames). Check: sum `BARAI_DEATH` lines with `built=1` and an `atkteam` other than -1; `mFrameLost` is the metal actually in dead frames.
- **S70** A C++ source synced into a lane after a build, with its original edit time, is older than the object ninja already has, so it is never recompiled: an `/aireload` fix sat in the source and not in the shipped DLL. `sync_cpp.py apply` now stamps what it writes; after copying sources any other way, touch them before building.
