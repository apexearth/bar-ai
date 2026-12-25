# Changelog

The major changes and improvements in each Apex release, newest first. A hosted game loads the highest Apex version
installed. Each release's full measurements are in its release commit message; the test batches behind them are under
`results/`.

## v0.6.0 (12-13)

The base now plans its own building. One list for the whole base holds every job worth doing (each open extractor
spot, each upgrade, the best site of every other kind), and free constructors are sent to the job worth most to them
after their walk, to start it or to help one already started. Against v0.5.28, 48 games on Glacier Pass, Mithril
Mountain and Comet Catcher, both factions: **14-5 with both at +50** (30 min; 5 timeouts, 2 ahead) and **5-3 at +0**
(25 min; 16 timeouts, 13 ahead), with metal income at minute 20 1.3-1.4 times v0.5.28's. Against v0.5.23: 9-10 at
+50 and 10-2 at +0 (12 timeouts, 6 ahead). Not yet measured against BARb or in team games.

- **Ground is counted by whether we can hold it.** The economy plan counted every extractor spot we did not own as
  ours to take, the enemy's half of the map included, so plain expansion always looked better than teching up.
  Each spot now counts by the chance we reach it before the enemy and keep it. Failed extractor trips per game fell
  from 168 to 72.
- **A building gets the crew the base can feed.** Each job is priced at the crew our metal and income could give it,
  and constructors go out in that order. The T2 lab had been priced at the one constructor left over by cheaper work,
  so its lone builder walked off and the frame decayed; twice as many T2 labs now get finished.
- **Constructors are no longer sent where they will be pulled back.** A site inside enemy reach, or under fire, is
  worth nothing to walk to; the planner stopped sending builder after builder to the same contested spot.
- **Leaving a building half-done is priced.** A constructor leaves only when its next job is worth more than the time
  its leaving adds, counting a fresh frame decaying away (expensive frames decay slower), and it helps a building only
  by the time it takes off it.
- **Old code no longer fights the plan.** Two older routines that trimmed builders off sites and pulled energy
  builders together had been taking up to 6,800 constructors a game off the planner's jobs.
- **Known worse than v0.5.28** (released on its win rate, fixes to follow): T2 comes later (none by minute 20 in
  half the games), more unfinished frames are left to decay, more extractors stand without a turret covering them,
  and fewer of the enemy's extractors are raided.

## v0.5.29 (12-25)

Against v0.5.28 at +50 over 18 games (Comet Catcher 4v4, Bismuth Valley and Altored Divide 1v1, both factions) it
won 5 and lost 2, and of the 11 games that reached the time limit it was ahead in 8. Its seats were winning or ahead
72% of the time, against 50% for an even match. What changed, mostly from ANikoliouk's PR #15:

- **Allies' gifts arrive.** Metal and energy sent to a living ally were silently dropped; they are now delivered.
- **Air:** bombers and gunships fly with fighter escort, scout planes are no longer all lost to enemy fighters, and
  fighters defend an ally under a large air raid instead of holding fixed patrols.
- **Defence:** about twice as many long-range plasma cannons; anti-nukes are planned against 2 nukes at once, not
  6; shield domes go up at the front while the enemy's long-range guns are known or firing.
- **The army:** each seat holds the front nearest its own base; waiting gunships guard behind the front.
- **Defence pricing:** passing enemy armies and scouts no longer make every extractor look under attack, so the
  economy is not spent on guns against threats that never land; heavy T2 guns are spread out instead of stacked in
  one gap.
- **Two crashes fixed.** A constructor could hold on to a build job that no longer existed and crash the game when
  it went idle (twice, in 8v8 games on Supreme Isthmus). A unit now always knows whether its job is still its own.
  The D-gun also holds its shot only for a heavy friendly unit in the beam.

## v0.5.28 (12-11)

The first version since v0.5.23 that beats it: 37-23-12 over 72 games at +50 across four maps and both factions.
Against BARb hard it is strong only with a bonus or room: 13-0-3 with both at +50 (v0.5.23: 12-2-2), but with
neither bonused 6-1-1 on large maps (Ancient Vault, Supreme Isthmus), 2-4-3 on medium ones (Altored, Comet
Catcher) and 1-13-2 on small ones (four maps from 8x8 to 12x12, both factions): there BARb's economy reaches twice ours and
its army is tanks against our bots and bombers. Since v0.5.23 it also prices nukes' and shields'
counters by what they protect, fields heavy gunships, and keeps the economy-building changes of v0.5.24-v0.5.27.
It is v0.5.27 with two settings changed:

- **The army judges enemy strength at full value again.** Since 12-02 it counted the enemy at a quarter of its
  strength when choosing attacks, took fights it could not win, lost its army and then its extractors. Back at full
  value it beat v0.5.23 17-11-4 (Mac, 32 games) and 7-1 (PC, 8 games), where v0.5.27 had lost 2-25-5 and 0-5.
- **The base plan is off.** It lost its extractors in real fights (5-24-3 against v0.5.23 even with the fix above);
  constructors choose their own buildings as in v0.5.26. The plan stays in the code, switched off, while it is fixed.

## v0.5.27 (installed for play, superseded by v0.5.28: lost to v0.5.23 2-25-5)

Rules only, no army model. The base now decides what to build:

- **One base plan.** The base keeps one list of the best next building of each kind for every constructor type it
  owns. A free constructor takes the item worth most to it after its walk, or helps a started building when that is
  worth more. Constructors no longer each run their own election for buildings.
- **Fewer forced priorities.** Five hard-coded "do this first" rules and the constructor roles are gone; their work
  is priced instead.
- **Construction turrets grow as a line** outward from the ones already standing, with room for buildings on both
  sides.
- **Anti-nukes and shields are priced** by the loss they prevent against what the enemy has been seen to
  field.
- **Heavy gunships fly as gunships**, not as bombers.
- **Measured so far:** economy against an idle opponent on Comet Catcher, 4 games: 1,007 metal/s at minute 16
  (905-1,158) against 1,037 (944-1,114) for the same build without the plan. Never tested in a fight before this
  install; the 12-game release gate has not been run.

## v0.5.26 (installed for play, gate not yet run)

Rules only: no army model. The fixes for the open GitHub issues (#3, #5, #6, #7, #8, #9, #10), plus:

- **No one-plant-at-a-time rule.** Factories start when their price wins, not in a queue.
- **The gantry is priced on what its units are worth.** It is compared with the best unit of the best lab we run,
  and big units count for more than a swarm of the same total stats. In watch games it is still late, because its
  ground is hard to find and constructors keep choosing other work; the fix is a base-wide build decision.
- **T1 labs are no longer reclaimed** when a T2 lab finishes.
- **Fighters answering an ally's raid** keep their escort duty unless the raid outweighs what they escort, and join
  only until they match the raid.
- **Measured so far:** 7 watch games against v0.5.23 on six maps over the evening's builds, 5 won and 2 lost. The 12-game release gate has not
  been run on this build.

## v0.5.25 (draft, experimental)

An experimental release. It adds a second army model on top of v0.5.24's, and it has been played far less than a
normal release.

**A zone model moves the army in team games.** Every ten seconds a model looks at the whole map in areas about
512 wide and decides which groups of the ground army move to which area. Groups that set out together leave
together and keep their spread on the way, instead of trickling forward one at a time or bunching onto a single
point. Close fighting is still done by v0.5.24's army model: a unit that can shoot an enemy, or be shot by one,
takes its orders from that model until the fight is over. Aircraft are unchanged.

- **Fewer idle units.** Armed units whose target died or whose order finished could stand still for minutes. The
  zone model no longer leaves a group with nothing to do where it stands: it gets a destination at its next decision.
- **Raiders join the army.** Pawns, Grunts and similar fast units are now commanded by the army models like the
  rest of the army; before, they stayed with the rule-based logic.
- **Other changes riding along** (not measured on their own): in team games the seat that teches first hands out
  advanced constructors one at a time, and they walk to their new base first; other seats wait for their army before
  building their own advanced lab; idle constructors help extractor upgrades and an unfinished advanced lab; a copy
  of a lab is priced by what spare metal can feed it (measured: economy, 12-06).
- **Chat commands.** Any player in the game (not spectators) can type `!apex help`, `!apex status`,
  `!apex model zone` or `!apex model 4m`, with an optional team number at the end, to switch between the zone model
  and v0.5.24's army model alone, mid-game. Replies appear in chat under the name of the player whose computer runs
  the AIs, prefixed "Apex:".
- **Measured so far:** filled in from the 12-08 test games before release.

## v0.5.24 (12-03)

A trained model now commands the army by default, and no setup is needed to run it. The rule-based army of earlier
releases is still there as a choice. Head-to-head numbers against v0.5.23 for the default model are not in yet; the
figures below say what was measured and with which model.

**A trained model commands the army.** Each bot has an **Army** option in the Play section of its lobby settings: a
model with 4 million weights (the default), smaller and larger ones with 1.6 and 8 million, or BARb, the rule-based
army that was standard before this release. The models were trained on recorded games between players. Nothing has
to be installed or started: a bot starts its own small helper program when the game begins and stops it when the game
ends. A bot's economy and production are the same whichever army it uses. (A fifth choice, Own server, is for running
a model server yourself.)

- **Cost.** Measured in an eight-bot game on the 4M model: about 30% of one processor core and 230 MB of memory per
  bot, with the game at full speed. The 1.6M model costs less and the 8M more. A host short on processor can set bots
  to 1.6M or BARb. If a helper cannot start or stops answering, the bot commands its own army again after 20 seconds.
- **What the model commands.** Ground armies: about three quarters of the army by metal before minute 10 and nearly
  all of it later. Aircraft stay with the standard air logic, and Pawns, Grunts and other scouts stay with the
  rule-based army.
- **How it plays.** Differently from the rule-based army: it spreads over the map and fights in more places. Measured
  with the 1.6M model against v0.5.23's rule-based army: 2 wins, 3 losses and 3 at the time limit on Comet Catcher,
  and 2 wins, 6 losses in Battle Blitz. It takes close fights with too little on the spot, its groups still get
  orders that contradict each other, and its units do not step back or spread under fire. These are being worked on
  in the model itself.
- **Linux.** The Linux download carries the same helper and models and gives the same orders as the Windows one on
  600 recorded game situations; it has not yet been played in a full game.

**The rule-based army attacks more readily.** The strength it wants before attacking is lowered to about a quarter
of what it was, a setting chosen from games against people. Against v0.5.23 in mirror games this costs: 8 wins, 20
losses and 4 at the time limit over 32 games, with the loss in its raiders, which now take fights they used to avoid.
It applies to bots set to BARb and to the units the model does not command.

**Bots no longer slow themselves down for lag that is not there.** A bot judges whether it is behind the game by
timing its own orders, and one unusually fast early reading could set a baseline that made every normal reading look
late; the bot then made its economy and building decisions far less often for the rest of the game. It depended on
where the bot started. In test games on Comet Catcher the affected start won 1 of 12 decided games with the fault and
9 of 28 with the check switched off. The baseline now needs a full set of readings and has a sensible minimum.

**Aircraft are never pulled between two commanders.** Strike wings used to be sent out by the air logic and called
home by the model. Every armed unit now has one owner, and a wing that launches flies its run: 170 of 174 strikes
finished in the test games.

**Fixes.** Units the model commands no longer block factory exits; scout flights are counted correctly while a model
holds other aircraft; the unit-stats fixes for randomizer games from the v0.5.23 patch are kept.

**Known issues.** The standard air logic still aims only at the enemy's economy, so late in a game against heavy
anti-air large air forces can sit unused; striking their army instead was built and measured (ahead in team games,
behind in 1v1) and is not in this release.

## v0.5.23 (11-28)

A Battle Blitz and commander update. In regular games this release plays about level with v0.5.18 (won or ahead in
11 of 24 head-to-head games on three maps, both factions and both start sides, with no behaviour check worse and the
same processor cost); the gains are in Battle Blitz and in how the base is defended.

**Battle Blitz plays properly.** The AI used to fall apart in this mode. Measured against the previous night's build
in 12 Blitz games: 7 wins, 4 losses, 1 capped.

- **Extractors are kept.** In Blitz an extractor also makes energy and levels up by itself; builders used to price a
  levelled one as a weak generator and reclaim it (58 and 35 reclaims in two games). Now none.
- **The commander fights and rebuilds.** He is strong in Blitz, where most weapons do far less damage to commanders.
  He read the enemy's damage as if it were dealt to an ordinary unit (21 units read as 4,850 damage a second; the
  true figure against him was 799 for 7 units), so he cloaked and ran while his base died, then waited on a retreat
  that only ends on health. He now reads damage against his own armour, stays and fights what he beats, and goes back
  to building when nothing is hurting him. Retreat decisions on the winning side fell from 93 of 220 to 1 of 65.
- **Builders make constructors and repair.** A seat no longer sits for minutes with no constructor, and builders
  repair damaged buildings without piling onto one target.
- **Army size counts upkeep.** In Blitz every combat unit costs metal while it stands. The army target is now capped
  at what the income can keep.

**The army answers a break-in.** The home groups stand toward the enemy-facing edge of our ground, and when enemy
units get in among our buildings the nearest groups are sent at them until the answer outweighs the break-in. In
Blitz this build beat the same build without it 7-4-1, and spent less time with enemies unanswered in the base in
every game; in regular games it was neutral (3-3 with 6 capped).

**Defences are rebuilt when the outer ones fall.** A turret was valued by the share of the enemy's whole army it
would stop, so against a large army no site was worth building, exactly when the base was being hit (a hosted game:
9,500 metal of defence wanted, 715 standing, 137 buildings lost). A turret is now valued against what actually
arrives. Over the same 24 games before and after: defence standing at minute 25 rose from 6,700 to 9,600 metal and
building losses fell (buildings killed with no answer 0.17 to 0.12).

**The experimental gantry is not held back by advanced labs.** A rich seat (700 metal a second in one watched game)
built no gantry because the order waited behind an advanced lab still under construction. It no longer waits.

**Smaller fixes.** A constructor is not forced out of a lab only to unlock a building our other builders can already
make; anti-air and torpedo units are no longer counted as a danger to the commander; the commander pulls back when a
turret or artillery is hurting him even with no enemy group nearby.

The army model stays an experimental lobby option and is off by default.

## v0.5.18 (11-23)

**A tight, gridded base.** Every building now lands on one shared grid, nearest free cell first, packed to leave the
fewest unusable slivers and share the most edges with what already stands. A building is never left one square off the
grid, and a stray placement that would spoil a buildable cell is refused. Streets are kept open only in front of our
ground factories (and our allies'), a whole block wide, instead of carving lanes through the entire base. The result
is a compact, tidy base with room left for big buildings. Measured with this layout against v0.5.17 (12 games, home
radar off): games won or ahead 75%, losses per kill 1.10 against 2.36.

**The early radar now helps instead of hurting.** Since 11-20 the AI raises a radar at home before the commander
leaves base. Tested against the same AI without it, that cost a lot: games won or ahead fell from 67% to 31% over 72
games, and income at minute 24 was about a fifth lower. The radar's sight was not the problem. Three behaviours
reacted badly to raiders that radar kept in view near home:

- **What counts as an aggressive enemy.** A few raiders seen near the base, or a building lost to one, used to read
  the enemy as aggressive, and that switched off the economy's growth bonus. Now the enemy is aggressive only when the
  army we see clearly outclasses our side's army, or when a force at our base outweighs the guns, army and commander
  that can answer it. Ten Pawns walking in still counts; two raiders passing a tower does not.
- **The commander's cloak.** Defending the base, the commander cloaked whenever he could afford the cloak standing
  still (100 energy a second), then walked into the fight, which costs 1,000 a second. He drained the energy the T2 lab
  needed. He now cloaks only when the walking cost is affordable.
- **The commander leaving the radar.** When the home radar was his best job, the rule that sends him to help the
  factory pulled him off it at minute 1.4. It now lets him finish the radar.

With all three, radar on is as good as or better than radar off (36 paired games on two seed sets): won or ahead 61%
against 53%, losses per kill 1.32 against 1.47, income at minute 20 134 against 127. Against v0.5.17 it passes every
check of the behaviour contract (18 games), and against BARb hard it does as well as v0.5.17 (7 wins, 4 timeouts,
1 loss each over 12 games).

T3: no change in this release. Putting spare metal into T3 production was tested (45-minute games) and left off: it acted on 4 of 40 gantry decisions, so it barely changed play (9 games each: 2 wins, 1 timeout, 6 losses with it on; 3, 1 and 5 with it off). A stronger version is next.

## v0.5.17 (11-18)

- Constructor escorts use stock BARb's rule, so raiders that stood beside constructors go raiding: income at minute 20
  263 against 228, enemy extractors killed by our raiders after minute 12 37 against 13. The cost: more early
  extractors lost to Ticks and scout cars (2.4 against 1.0 by minute 10), to be fixed with our own fight layer.
- Lobby options cut to the ones a player can understand and that are worth trying: Personalities and Economy player.

## v0.5.16 (11-17)

- Extractors get guards before Ticks arrive: extractors lost to Ticks by minute 10 37 against 70, first turret at 2.7
  against 3.1 minutes, income at minute 20 about 217 against 156 (vs WRDistilled, 16 pairs).
- The resurrection fleet is no longer capped. The raid answer is removed.
- The "is Apex" chat line is sent once per host.

## v0.5.15 (11-16)

- Runs on engine 2026.09.03, the version BAR's launcher moved to (Apex did not show in the lobby before this).
- One chat line at game start names each Apex AI and its version. Play is unchanged from v0.5.14.

## v0.5.14 (11-16)

- Long-range guns may fire on an enemy army on our half of the map, but never where the splash would hit our own line.
- Radars and jammers are spaced out instead of stacked.
- Units on an attack step aside when wrecks block their path.

## v0.5.13 (11-15)

- Factory orders are first in, first out, so older orders no longer starve on a busy lab.
- Gunships stay home when the strike would lose (one game had 100+ gunships hovering for 14 minutes).
- A stream of T1 raiders counts as many arrivals, so defence keeps up with it.

## v0.5.12 (11-15)

- The first T2 constructors upgrade extractors before anything else.
- Bombers press on to the target with their escort instead of turning home early.
- Every release must now pass a behaviour contract against the previous release before it can ship.

## v0.5.11 (11-12)

- Factory nano turrets are sized for the constructors the factories make, not only the army. Armada's air lab (also
  its constructor plant) was starved; Armada income rose about 25% over v0.5.10.

## v0.5.10 (11-12)

- Aircraft no longer count toward the ground army's composition.
- The army is a share of what we spend.
- The opening raider race ends once their raid is met.
- Old T1 labs whose units are all outclassed are reclaimed.
- Metal maps get proper extractor fields.
- Nukes and anti-air aim at the enemy.

## v0.5.09 and v0.5.08

v0.5.08 (danger-fill on, a fix for the all-AA online game, rush launch) was scrapped at his request. v0.5.09 was not
released.

## v0.5.07 (11-08)

- Air plants are priced against the ground war.
- Interceptors chase live air.
- BARb's unit limits no longer apply.

## v0.5.06 (11-07)

- Guards on extractors, BARb's fight settings, and spam units thrown at whatever shells our buildings.
- Against BARb hard (24 games): wins 6-5 became 9-1; income at minute 20 +53; metal produced against BARb at minute 20
  rose from 1.21x to 1.53x.

## v0.5.05 (11-03)

- The Linux build runs.
- v0.5.04's energy charge removed.

## v0.5.04 (11-03)

- The first lab goes up at home, on time, even with no handicap.
- First Linux build.

## v0.5.03 (11-02)

- Builders get their orders within a few frames.
- No nano turrets during an energy stall.
- Personalities off by default, with a lobby switch.

## v0.5.02 (11-01)

- No self-destruct that wrecks neighbours.
- Orders sized for the measured lag.
- A half economy seat, and the team's first gantry.

## v0.5.01 (10-31)

- Fighters owed come before the constructor floors.

## v0.5.0 (10-30)

- Factories keep their exits clear.
- Room is kept for big buildings.
- Converters are sized to the economy.
- Desync-safe in multiplayer.

## v0.4.x (10-24 to 10-26)

- v0.4.09: constructors guard the extractors they leave.
- v0.4.08: resurrection bots are back; the commander walks to each D-gun kill.
- v0.4.07: old buildings are obsolete only within reach of the economic target, and that target sees every generator.
- v0.4.06: the economy player really focuses on economy, two of them on 8-player teams.
- v0.4.05 and v0.4.04: per-seat trials (obsolete pricing, cutting the army when behind).
- v0.4.03: retreats walk the whole way to the medic station; spam does not stall on shores.
- v0.4.02: wounded units pull back to the medic station.
- v0.4.01: spam sent at their bases; no turret piles at the base core.
- v0.4.0: doorways kept clear, gunships do not hover under anti-air, anti-air crossed on the way is priced.

## v0.3.x (10-17 to 10-23)

- v0.3.9 and v0.3.8: air trials per seat.
- v0.3.7: basic extractor defence (18-6 against v0.3.6 over 24 games).
- v0.3.6: 14-9 against v0.3.5 over 24 games.
- v0.3.5: economy pricing reworked (spending as the goal, energy and crew fixes); transports off.
- v0.3.4: a double-click installer that also shows the full AI list.
- v0.3.3: one settings file for script and C++, team tech, anti-nukes sized to survive the worst salvo, fewer and
  stronger units.
- v0.3.2: performance work.
- v0.3.1: no more anti-air bot floods (mobile anti-air bounded by their whole air force).
- v0.3.0: commanders kept off the void, gunships counted as strike air, anti-air where air hurts us, fighters help
  allies, the commander answers air, jammer sight.

## v0.2.x (10-12 to 10-17)

- v0.2.9: air on every seat (fighters answer their air), Bastion priced at its real damage, the gantry beside the guns.
- v0.2.8: economy return, expanding far, lab nanos, our own air control.
- v0.2.7: stock BARb army control with our economy and production (5 wins, 2 draws, 1 loss against BARb on Red Comet).
- v0.2.6: one strict economy player, measured defence, extractor upgrades first.
- v0.2.5 to v0.2.2: defence no longer crowds out the economy's build sites, layout, commander, lab rebuilds, squads,
  raids, towers with splash.

## v0.1.x (10-03 to 10-08)

- The first releases: decision nets packaged with the AI, the commander helps the lab early, escorts for exposed
  constructors, constructors keep claiming outward, no advanced air lab before an advanced ground lab in 1v1.
