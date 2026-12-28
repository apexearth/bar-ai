# Lanes: handover to the planner AI (12-28)

**Where.** Not in the learned AI. It is C++ in a trial copy of the shipped AI's own source (v0.5.30's `cpp/src` + the trial), never committed.
- Tree: `G:/bar-ai-archive/squad-trial/a529/BARb/src/circuit`. Build: `squad-trial/build.sh` (docker).
- **Patch against tag v0.5.30's `cpp/src/circuit`: `G:/bar-ai-archive/squad-trial/lanes-port/lanes-on-v0.5.30.patch`** (2,010 lines, 15 files, line endings ignored; about 1,100 of them are the new `SquadNet.inc`). It also holds older trial parts not needed for lanes: `squad_hold`, `squad_fwd`, `squad_net` 1-3, `SidePointerStep`.
- Script: one new function, `AiUnitGivenAway` in `main.as` (`squad-trial/given_away.as`), called through `InitScript.cpp`.
- Built and playable: ApexLanes/v0.5.30-lanes1 in the game folder. v0.5.30's release was withdrawn for its economy; nothing in the lanes needs it.

**What is computed** (`SquadNet.inc` unless said)
| Part | Function | Every | What |
|---|---|---|---|
| Base | `UpdateLaneBase` | 6 s | The 1,500 square with most metal in finished unarmed buildings; moves only for 25% more. Published `lnbx/lnbz`, and `SetBasePos`. Before the first building: `homex/homez` |
| Who has a lane | `HasLane` | 2 s | Not the economy seat (`ecoseat`), nor a seat whose air (units and plants) is worth over twice its ground (`lnair`; back when ground is worth more). A human team mate has none: the bots share the whole front |
| Front and lanes | `SquadLaneUpdate`, `LaneMid`, `LaneEdges` | 5 s | way = mean of the bases to the map's middle; front = the line through the middle across it, in equal parts, one a seat in the order of the bases across; a lane runs from the base to the middle of its part, then straight on. Edges half way to the neighbour + 250, never under 900 to a side (so they overlap), outer lanes to the map edge |
| End of lanes | `IsLaneFree`, `IsLaneOpen(p, from)` | - | Past half the depth from the front to where their bases would be, a squad already there may go at anything there |
| Own lane first | `IsOwnLane`, `SquadLaneFactor`, `IsLanePath` | per question | Targets, script moves, presses and paths outside the lane are refused |
| Leash | `ISquadTask::LaneLeash` (StockFight.inl) | 3 s | A main-army squad found outside goes home (`LaneStand`) |
| Retreat | `IsLaneRetreat`, `LaneRetreatPath` (RetreatTask.cpp) | per retreat | A damaged unit falls back down its own lane |
| Lending | `SquadLendUpdate` | 2 s; a seat gives at most every 5 s | below |
| Push | `UpdateLanePush`, `IsLaneStanding` | 4 s | below |

- Bound to lanes: ATTACK squads, and DEFEND pools that do not become raids (`IFighterTask::IsLaneBound`). Raids, scouts, aircraft and the commander are not.
- **Lending.** Each seat publishes `lnhave` (own ground army, metal; no raiders, scouts, commander, builders, units on a raid) and `lnfoe` (known enemy ground army on our side of the map in its lane; an enemy in n overlapping lanes counts 1/n). Need = 1.25 x foe - have. The neediest lane is helped, nearest seats first, only the shortfall; a giver keeps 1.25 x its own foe and at least half an average seat's army; nobody gives if all of it would still be under 0.8 of the foe. Not lent: units with an enemy within 900, or that cannot walk there. Quiet for 10 s: units go back to the lender until the two are even. A seat without a lane hands its whole ground army to the weakest lane. Transfer is `CCircuitAI::GiveUnits`.
- **Push.** The lane's waiting pools and attack squads go as one squad when they hold 1,000 metal, 1.5 x what is against them (known in the lane, or an even share of all their known army, whichever is more; towers to 1,500 past the front count) and neither lane beside it is short. They stand again under 0.9 x. While a lane stands, its pools do not leave in small parties. These numbers are guesses.

**What it was tested on** (`tools/lane_drill.py`: four seats, groups sent down one lane then another; 24 rounds a version, same set-ups; details in results/opening/2026-12-22-bug-hunt.md, 12-27)
| Version | Share of killing | Killing against off | Buildings lost |
|---|---|---|---|
| off (0.5.29) | 57% | | 855 |
| leash | 54% | -252 +- 229 | 664 |
| + own-lane retreat, moving base | 56% | -141 +- 221 | 604 |
| + push, nothing known = go | 60% | +278 +- 224 | 403 |
| + push, unseen ground = one seat's army | 57% | -29 +- 186 | 458 |
| push fixed (below), unseen ground = empty | 57% | -56 +- 219 | 391 |
| push fixed, unseen ground = half a seat's army | 58% | +118 +- 214 | 388 |

- What holds: main army outside its lane about 1% (13% before the leash); three or more seats in one lane 17% of the time against 53%; 3.8-3.9 of 4 lanes guarded against 3.0; buildings lost about halved.
- **Not shown: any gain in killing or in winning.** The one good push figure did not repeat.
- Whole games: one 4v4 on All That Glitters against 0.5.29 (build15, before push, retreat and moving base): no winner in 40 minutes, killed 49%, built 52%. Three 14-minute 4v4s of the final build only checked that it runs. One 8v8 (build18) stopped at 23.7 minutes without a result.
- All drills and that 4v4 had a fault: a lent unit was booked as a battle loss (trade ratio, danger map, ledgers), and a returned unit's later death was missed. Fixed in the final build (`isGiving`, `destroyed.erase` in `UnitGiven`, `AiUnitGivenAway`), which has **not** been through the drill. The rows are for the version named, not for the final build.

**Open or known wrong**
- Not played against people yet, which is what it is meant for (they flank).
- Push margins, 1.25, 25%, 900 and the end of lanes are guesses, not tuned.
- The front always goes through the map's middle, and their bases are assumed to mirror ours; what is scouted does not move it. Two ally teams and a map with a barrier in the middle are not thought through; lanes ignore terrain.
- Building does not know lanes: `Builder::gHomePos` and `Base::gAnchor` stay where they were; open ground is not weighed in choosing a base.
- No sharing of metal or energy between seats. No single air seat a team: each seat decides for itself.
- Beyond the end of lanes squads may just hit the nearest thing; lanes curving behind the enemy is the alternative, not built.

**What it depends on, for a port**
- Needs no learned army control. One thing comes from a small network (0.56 M weights, `pointer.onnx`, through `learned/SkirmishAI.dll`): **how far forward in its lane the army waits** (`SquadNetGather` -> `SquadLineGather`), and a lean on targets (`SquadNetWhere`). Without it the army waits at BARb's `FillFrontPos` spot and `LaneStand` falls back to the base: give those a depth of your own. One game with the network missing ran to the end.
- `CCircuitAI::PublishTeamValue/ReadTeamValue`: seats read each other, so all seats must be in one process. `ecoseat` and `homex/homez` come from the script.
- The lane checks sit in the **stock** fight code (`apex_stock_army` 1): `StockFight.inl`, `DefendTask.cpp`, `FighterTask.cpp`. If your army runs other code, geometry, base, lending and `UpdateLanePush`'s sums copy over; the checks on targets, paths, moves and the leash must be put into your order path. Every way of moving a squad has to ask: the largest leak was the script's `SetScriptMove` (comfight.as), then squads without a target, then paths round through other lanes.
- Settings are AI options (`squad_lane` 200, `squad_lend` 1, `squad_push` 1, `squad_gather` 3, `squad_net` 4). **If `squad_net` is not named, everything is on** (made for hosted games): change that in `SquadNetInit` before it goes into a shared build.
- Loans are off when the lobby disables unit sharing, and refused gifts are taken back.

**Cost: not measured.** The frame test was cut short on 12-27. By reading: geometry is arithmetic on a list of at most 16; lending and push walk own units and known enemies every 2 and 4 s. No seat has an offset, so all seats of a team do that in the same frame: spread them before a big game. Lending also reads every building's build options each time; that can be cached.
