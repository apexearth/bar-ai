# Central build brain

His 12-09 evening, after seven watch games of v0.5.26 candidates. This is the plan of record for how building is
decided. It replaces per-constructor elections, and every build-choice fix goes through it. Memory:
`central-build-brain`.

## What he wants

1. **One question for the base: what do I want to build?** Metal, build power and space are limited. The base picks
   what it wants from everything it can build, the way a player does. No builder asks what it alone can make.
2. **Builders are hands.** Once the brain has chosen, it finds who is free:
   - only a builder that can start a thing starts it;
   - anyone can help finish it.

   A T2 constructor starts the gantry, T1 constructors finish it, and the T2 constructor goes on to the next thing
   only it can start. Owning 100 T1 constructors never means building what a T1 can build.
3. **Genuine pricing, one scale.** These all come from the price, never from a rule:
   - the first gantry being very valuable;
   - extra gantries adding only throughput;
   - the anti-nuke possibly coming first;
   - the cannon and the nuke silo coming after the first gantry.

   No switches, no first/extra branches, no queues, no caps, no refusals that stand in for a cost.
4. **T3 is far stronger than our numbers say.** One Juggernaut or Behemoth walks through defences and through T2
   armies. In a rich game the gantry should come early. Against BARb, a Juggernaut can arrive at our base before we
   have a gantry, and that is a loss. We price T3 too low.
5. **Space is a resource.** The base finds a gantry's ground as readily as a T2 lab's. Ground that is cleared and
   then not built on is a loss twice over.
6. **Spam keeps coming.** The T1 labs keep fielding army, not just constructors and rez bots. The constructor count
   follows the build power the brain's projects need.
7. **Less CPU.** One decision per base, not one election per constructor. His lag is the host's frame time.
8. **Failed helper laws go.** Code meant to help that does not work is deleted, not tuned. Example: retiring a T1 lab
   when a T2 lab finishes.

## What the games showed (12-09, v0.5.26 candidates against v0.5.23, +50, 1v1)

| Problem | Where it showed | What happened |
|---|---|---|
| T2 lab copies bought by T1 constructors | Ancient Vault; Altored Divide; Flats and Forests | Ancient Vault: copies at 13.8 and 21.0 min. Altored Divide: 19.0 and 23.3. Flats and Forests: 19.6, with spare 297 m/s and gain 430. A T1 constructor cannot build a gantry, so it never weighed one. |
| The gantry won its own category but lost to metal makers | Ancient Vault, from 14.7 min | Gantry v=3-9.5. A metal maker of 734 metal priced v=40-45 under the energy role. The scales do not agree. |
| No site deep enough, and cleared ground that still did not fit | Ancient Vault: 195 depth refusals. Altored Divide: three clearings. | Ancient Vault: one of our own T2 labs stood on the cleared ground. Altored Divide: 3 solars, then 3 solars, then a radar, 6 nanos, an advanced solar and 2 winds were reclaimed, each time followed by `plot-nofit`. `why=ok` on two of them shows that PlaceWhy and CanPlaceCell disagree. |
| T3 priced near T2 | All games | PlantLineWorth averaged the gantry's list (corjugg 0.118 power per metal, corcat 0.028), giving 1.45 against corlab's 1.21. Since d0c6217e the lift uses each line's best unit plus a concentration factor, which gives about 2.0. That is still a guess, not a measurement. |
| T1 plants became constructor plants | Altored Divide | The vehicle plant made 11-12 constructors per 3 minutes from 21 to 30 min. After minute 9 the bot lab made constructors and rez bots, with 1-2 fighters per 3 minutes. The contract check "log peak cons per income" failed in the g526 games. |

## Design

**The brain tick.**
- It runs once per seat every few seconds, spread across frames. For team-scoped things (the gantry, which allies
  share), the team-board seat decides.
- Each tick gets three things:
  - **The candidates:** every def any builder of ours can start, plus each unlock the next tier opens.
  - **The resources:** metal income and bank, idle and committed build power, energy, and ground.
  - **The standing projects:** frames and orders in the ledger (`gCom*`).

**One price.**
- Each candidate's value is its gain toward the target state per metal-second, build time included. That is the
  `eta.as` objective extended from the economy to army and production.
- The gain terms the market's proposers already compute become the brain's candidate list. The proposers stop being
  per-builder, and the code is moved, not rewritten.
- A gain's unit is stated and checked, so that a metal maker's 46 and the gantry's 136 are the same currency.
  Opportunity cost is part of the price: a T2 lab copy's metal is metal the gantry does not get.

**The portfolio.**
- Choose projects until the metal flow and the build power are spoken for. As many run at once as income and hands
  carry. The marginal price of a kind falls as it is bought, and nothing is serialized.

**Ground.**
- A chosen project reserves its site at once (`Base::ReserveSite`). The site's cost is priced through the risk
  model, never refused for depth.
- Ground is cleared only if a dry run of the footprint test, with the occupants ignored, says the building will fit
  there.

**Assignment.**
- A project needs a starter that can build its def, plus helpers. Each free builder is matched to the project where
  it adds most per second of its walk. Starting needs the capability; helping does not.
- Builders do not choose what to buy. Their per-unit election shrinks to "which project do I join", which is O(open
  projects).

**Factories.**
- Factory output is also the brain's: army in its share of spend, spam lines kept running, constructors only for the
  build power the projects need.

## Phases

Each phase ends with a watch game for him, a paired headless batch against the last release, and the code it
replaces deleted in the same commit.

0. **Contract checks first** (`tools/contract.py`), one per behaviour above:
   - no T2 lab copy is started while the gantry is affordable and not standing;
   - in a rich game, the gantry is ordered before the second advanced plant;
   - no ground is cleared and then abandoned (`plot-nofit` after `plot` clearing);
   - the T1 labs' army share of output does not fall to near zero while they stand;
   - decide CPU per minute.
1. **Plot fix.** Dry-run the fit before clearing anything, and find why `PlaceWhy` and `CanPlaceCell` disagree.
   This is small and independent, so it goes first.
2. **The brain decides production buildings:** plants, the gantry and air plants. It reserves their sites and assigns
   starters and helpers. Constructors stop proposing plants (WK_PLANT, WK_TECH, and the super market's gantry).
3. **The brain decides the rest.** Energy, conversion, extractors, defence, nanos and storage move into the candidate
   list. The per-builder `Market::Decide` becomes the join-a-project election.
   His 12-10 order: this step first, then 4 (with the army model choosing unit types), then 5; the counters plan
   after these. The step, in four parts, each measured before the next:
   - **3a, the base board (instrument).** Every want any builder is offered lands on one board, keyed by kind, def
     and site, the best price kept. A tick every 2 s sorts it and fills a portfolio: projects in value order until
     the metal flow (income plus bank over the payback horizon) and the build power are spoken for, standing builds
     charged first. Logged per minute next to what the elections actually started, by kind: what and how many.
   - **Measured 12-10, two base-level gates over the builders' own offers, both deleted (eco board, 4 seeds,
     minute 16, brain build 1037 m/s):** a per-def count from the board 557 (extractors 72 against 129); a value
     margin where the flow ran out 162 (25 extractors). A base that spends all it earns is the normal case, so
     the flow always "ran out" and the gate kept only the board's top entry. The prices already charge for
     scarce metal; a gate on top charges it twice and starves the cheap fast returns first. The board itself
     is thin: one answer per proposer per builder cell, so it cannot say how many. What replaces the gates:
     the base generates its own candidates (every open extractor spot, every site class), opens projects
     itself, and the builders choose among open projects; how many follows from in-flight accounting in the
     same prices, never from a budget cut.
   - **3b, elections become assignment.** A free builder takes the portfolio project it adds most to per second
     of its walk: start one it can start, or help one standing. The per-builder draw and the overrides the
     portfolio prices (turret floor, held, extractor cover, base front, the seat plan) are deleted with it.
     Emergencies (no AA under air loss, no defence under loss, a hard energy stall) become portfolio candidates
     priced by the loss they stop, not jumps.
   - **3c, how many hands.** Build power wanted is the portfolio's work over its horizon; turrets stand where the
     portfolio's projects are, and an idle turret flown to a project (lift, with drops only on cells that pass the
     engine's own unload test) is priced against building a new one. Constructors ordered from the same gap (4).
   - **3d, cleanup.** Dead proposer paths and their tunables deleted; decide CPU per minute against v0.5.26.
4. **Factory output under the brain:** continuous spam, and a constructor count derived from project build power.
5. **Measure T3.** Equal-metal fights in headless games: Juggernaut, Behemoth and Titan against T2 armies, and
   against a turret line. The exchange rates replace the power-per-metal guess in the gantry's price, including
   walking through defences and splash.
   - Measured 12-10 (results/economy/2026-12-10-t3-equal-metal-fights-mac.md). The power per metal the price reads
     (the square-law quality, sqrt(dps x hp) per metal) puts the Juggernaut and the Korgoth equal at 0.118 and 0.117.
     The fights do not: the Juggernaut killed 20 Marauders untouched, while the Korgoth died trading even with 30.
     The Titan lost to Cans and Goliaths at equal metal. What the formula leaves out is per matchup and in the stats:
     shots wasted on targets smaller than one shot (overkill), targets hit per shot (splash against the answer's
     spacing), and range against the answer's range and speed.
   - Next: an effective-dps term per (unit, answer the enemy fields), fitted to the seven fights, then the gantry's
     lift is the best unit's quality against what they field, not one number.

## Step 3 rebuilt: the base planner (12-12, `planner.as`, `apex_planner`)

Why the base plan (`basebrain.as`, `apex_base_plan`) failed: it never had the base's projects. It asked each proposer
for its one best answer per builder type, so the base held one extractor and one upgrade at a time; extractor claims
starved (3 extractors at minute 12 against 15-30) and the remaining choice was still each hand's own reach.

The planner:
- **Projects, generated by the base.** Every open extractor spot and every extractor of ours an owned builder can
  upgrade is its own project, priced from the base with no walk in it (our own extractors only: an ally upgrades its
  own). Every other kind (energy, geo, plants via the production pick, converter, storage, tech, nano, defence,
  radar, AA, supers) is its proposer's best site asked with a hand of each owned builder type, the asker's walk
  taken back out. Re-asked every 2 s and at once after a start, so the next copy is priced with this one in flight.
- **Assignment.** A free hand scores every project: an open one it can start at the project's value after its own
  walk; a started one at the project's value times the share of the remaining time it saves (none while the metal
  feed sets the pace), after its walk. It takes the best, unless guarding a factory is worth more. Any hand helps a
  started frame, so T2 hands start mohos and T1 hands finish them.
- **Hand work only** is left to the hand's own election: reclaim, repair, guard. The commander keeps his.
- Logs: `apex: planner` (30 s: open projects by kind, starts, helps, top ten), `apex: pn-assign` (5 s sample).

### What 12-12 measured (results/base-planner, pn24-pn36, vs BARb +0, Glacier + Mithril, Cortex)

- **The batches cannot resolve a change.** The same build on the same seeds read 23.4k and 32.1k metal at minute 20.
  BARb's lab is not fixed by the seed, and it decides the game: won or ahead in 11 of 27 where it went vehicles, 2 of 21
  where it went bots. Split every batch by its lab (`matches/pn_vsline.py`); judge against the releases head-to-head.
- **Kept:**
  - the T2 lab priced through its whole build tree, the gantry included (pn24);
  - a start's hold on open work as a price (pn29);
  - the planner's road carrying the election's risk, which it had dropped for every kind the learned risk covers (pn31);
  - rez bot deaths counted (a rez bot is no builder to the engine) and its wreck stream read from safe ground (pn32-33).
- **Measured losers, removed:** help scored in plan time (pn26); a start held to no-start (pn28).
- **Unresolved:** constructor count from the planner's own work (pn30); ground lines priced by their best unit, a
  second land line priced by the army spend it fields better (pn34-35: one vehicle plant in 8 games); unit worth with
  affordability and coverage (pn36: none).
- **Still wrong:** 20-24 constructors a game die in every version, the old election's too; T2 lab start to finish
  4-11 minutes, sometimes never.

## Progress (12-09 night, branch `brain`)

| Commit | What | State |
|---|---|---|
| d0a46902, b4da4143 | contract checks: lab copies before the gantry, first gantry minute, ground cleared then not built on, T1 lab army share (from `[BARAI_PROD]`) | on tonight's four watch games: copies 1.75 vs 0.00 FAIL, gantry 26.4 vs 21.1 min |
| 0f75855e | `CanPlaceCell` searched the gantry's 384-cell mask at low resolution and almost never fit: the `why=ok` then `plot-nofit` cases | Mac batch brain-site |
| 373767da | `PlotBlockers` ignored frames: the gantry was plotted over a rising lab copy, its turret cleared, then dropped | Mac batch brain-site |
| b4d32be9 | phase 2, first cut: `prodbrain.as`, one production pick for the base from every builder type's cached answers; other production wants leave every list; a builder that can start the pick is handed it (`why=brain`) | Mac batch brain-site; compiled clean |
| b4da4143 | the spam lab yields to a constructor only when no other plant makes one of its tier | not yet in a batch |
| 74e816e3 | a lab copy is worth the better use of its one pad, not production plus constructors | not yet in a batch |
| 59f27827 | seven equal-metal T3 fight scenarios (`tools/scenarios/t3_*.json`) | Mac batch t3-fights |
| d3059287 | brain-site (59f27827 vs v0.5.26, 32 games) lost 4-23: the hand-out forced the base's plant pick onto a builder whatever its price (an advanced lab at minute 1.6 at v=0.001 over a want at 102.8). The hand-out is deleted; the filter stays | Mac batch brain-d |

What the prices showed (Ancient Vault, candidate seat):

- **The copy outranked the gantry on gain per cost.** From minute 13 a lab copy priced v 10-12. Its gain was 213 at
  13.3 min: production 90.7 plus half of a 246.6 constructor term. The gantry's gain was about 150 at 2.85 times the
  metal, and it rose from v 0.7 to 9.5 by minute 21. The brain alone would have picked the copy.
- **What fixes that:**
  - the copy's double count (74e816e3);
  - the gantry's lift, a power-per-metal guess (2.0). The fights (results/economy/2026-12-10-t3-equal-metal-fights-mac.md) say it is not one number: the Juggernaut beat every equal-metal answer untouched, the Korgoth traded even with Marauders, the Titan lost to equal metal of Cans and Goliaths but broke a turret line. The lift becomes per unit against what the enemy fields.
- **T2 constructors were held by hoists, not prices.** In that game 45 of their decisions came from the role hoist
  (`why=role`), plus `t2fusion` and `upfirst`. All five hoists are gone (c23d6a6d, measured 13-12-7 vs v0.5.26 as brain-e,
  same as with them), and their dead code with them (260683b1).
- **Spam was steady but paused.** It ran at 4-10 units a minute, with pauses of 5-8 minutes while the spam lab built
  rez bots and constructors.

## Checks against his rulings

- Everything is priced, nothing is gated (`no-hard-vetoes`).
- The team thinks as one; allies share one gantry.
- Ground before air.
- The army is a share of spend.
- The first T2 constructors upgrade our own extractors.
- No hidden information.

A phase that needs a new rule to work has the design wrong.
