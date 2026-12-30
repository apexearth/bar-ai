# What apexearth wants and has not got yet

One entry per open ask: the ask (his words where they are the record), then its state. Deleted
when built and measured; a repeat means it is still open, so edit the line. The standing
principles behind these are in `docs/doctrine.md`; evidence and mechanisms in `ISSUES.md`; named
plays in `TODO.md`; the full older text is in git (`git log -p USER-FEEDBACK.md`).

## Before v0.6.0 ships (12-17)

He set the release's scope after the b9ef02ff gate failed (Full Metal Plate 0/6, Comet Catcher vs BARb 2/6):
performance, the anti-nuke, and building nukes, long-range plasma and the other endgame superweapons better, on top
of the slow opening the gate showed (extractors at minute 4: 4.8 vs the release's 7.4). The gate is re-run on the
build that carries all four. Contract checks already in place: `silo_without_anti_minutes`,
`anti_absent_late_minutes`, `antis_short_of_volley`, `nuke_kills_nothing`, `lrpc_futile_min`,
`supers_before_upgrades`. Open.

Added the same evening, from his Supreme Isthmus 8v8 on lane beta (b9ef02ff's parent):
- The eco seat started 18 fusions (minutes 8.5-24.9) before its first advanced fusion at 25.1.
- Missiles kept landing (up to 8 in one volley) and no seat built another anti: their rate read 0.5 a minute
  from silo stock alone, and the anti projects got no metal feed (`fM=0`) behind fusions and extractors.
- 33k energy income, 11k converted: ~18k/s spilled with the bank at 99%; advanced converters scored 0.24 against
  nano turrets at 1.40, the ladder's spill rung filled with ~260 basic converters.
- Several labs started at once: two gantries 0.8 min apart, three basic plants in four minutes.
- Late game: too few air plants, and rarely a real fighter force against their air.
- Far into the late game advanced solars and wind turbines still stand, never reclaimed: base ground is wasted.

## The planner build in a very long game (12-25, a replay he watched)

We won it on nuclear missiles; the army was worse than BARb's throughout. Each line has a contract check; all open.
- A rich seat keeps making the cheapest gantry units (`cheap_gantry_metal_share`).
- Advanced labs keep producing, and stand in several copies, after the economy has outgrown them; one of each kind
  is enough by then (`adv_lab_army_after_gantry_share`, `plant_copies_standing_late`).
- The Cortex seat fielded no gantry unit; it did build Dragon's Teeth, which he liked
  (`no_gantry_unit_in_long_game`).
- Far fewer and weaker gantry units than BARb (`gantry_metal_short_of_foe`).
- Obsolete economy buildings are cleared slowly (`old_generators_standing_late`).
- The win came from missiles, not the army (`kills_by_silo_share`).
- Almost no heavy guns of the Pulsar class late on, so their gantry units meet only our army
  (`foe_gantry_metal_per_heavy_gun`).
- Army control is weak; he would consider the BAR Learned model for the armed units and perhaps the rez bots only.
  Not decided.
- Main and v0.5.29 merged into the branch (df2a9fb5); DLL build and first game owed.

## The planner build, 4v4 Comet watch games (12-28)

- Army orders come from two places: units get a move and then a fight seconds apart. Fight changes must work inside
  BARb's own logic (what it may target, where it falls back) and issue no orders of their own; understand the code
  fully before changing it. Lanes matter to him and must come in the same way.
- Push the enemy out of ground that should be ours; one light tower holds it for them and they take the metal.
- Towers stand in the middle of the base; they should be forward, holding territory.
- Advanced solars early: after five or six basic solars, a short energy stall accepted. Too many basic solars on
  this map; where many stand, reclaim them to pay for the advanced ones. Keep the metal for army.
- A commander died at home with no energy for his D-gun: low energy is a large risk.
- Not enough army against the other team.
- The planner rebuilds its whole plan too often: keep a standing plan and extend it unless something large changed.
- Lanes on froze the game (0 freezes off, 26 on, same seed headless).

- A base under attack: answer first. Enemy air hit one seat for 5-10 minutes with no anti-air finished; one
  anti-air tower over what is being hit, given priority, ends it. No nano turret started on energy we do not have.
  While attacked, only defence and the economy that pays for it; rez bots then reclaim what we killed.
- Watch games run with lanes on. Each seat's army holds its own lane; a seat was besieged while its army stood
  mid-map, and the bottom of the map is never retaken.
- The lab goes up at home first (12-29): no walk across the map for far extractors before it; a tower beside a spot gets its extractor; raise the worst games. Open.
- Lobby resource multipliers (12-29: conversion 0.1, income 0.5, extraction and energy x2): converters and a steady economy share are wasted there; the AI should see it. Open.
- The early game is weak (12-29, online on the beta): more army early; plant time goes to constructors. Open, first topic of the next iteration.
- The commander takes the early extractors toward the front; we are slow on extractors and quick on turrets.
- Air plants cost the ground army; the towers built inside the base belong on the ground we take, as soon as we
  take it.

## Unresolved, his headline complaints

- **The army model flies the aircraft badly** (12-09, a watch game, r1 at 60k with the zone model flying the air against the installed build, Flats and Forests 4v4): planes go in a few at a time, with no massing before a strike and no grouping into wings; they fly into known anti-air without weighing their own loss; they attack cheap small units over valuable ones; they die to fighters and anti-air having killed little. The fix is a design change, not tuning: the rules air is the guide. It keeps holding, the strike roster, recall, re-arm and each bomber's aim. A model scores the WAIT/GO and target choice it already makes (expected kill and expected loss per wing and target), and `--zone-air` is deleted. Contract checks: `air metal lost, share of air trade`, `air kills worth less than the plane`, `strike wing size at first contact`, `aircraft metal lost to fighters, none of ours near`, `strike metal lost in known anti-air, wing outweighed`. In that game the zone-air side was worse than the rules-air side on four of the five; the rules air also loses most of the metal it flies. Open.
- **No early raiding, so human opponents get an easy opening** (12-09, his v0.5.25 online games): in the early game our seats no longer go after the enemy's extractors and builders; the army moves to the middle and holds territory, which is right, but the deep early raids the rules army made are gone. If we are not raiding, we should at least cover the extractors we mean to hold. Suspect: v0.5.25 set `armynet_scout_attr` to 0, which moved raiders off the stock raid task onto the zone model, which sends armies together. Contract checks first: `enemy extractors+builders killed by min 8` / `by min 12`, `unit-min in enemy-held zones by min 10`, `own extractors lost uncovered by min 12`. Open.
- **An air plant in the opening costs the ground army** (12-05, his hosted 2v2 at +50): every seat has a ground lab and an air plant by about minute 4.5, in every game; that metal should be army and ground. Fine after about minute 10. Open: `issues/air-plant-in-the-opening.md`, contract `air plant before min 8, no enemy air seen`.
- **Every builder waits 2-3 s before its next building, worst in the opening** (11-02): watched at 1x, the commander does nothing for a few seconds between buildings, every builder the same; on SpeedMetal BAR (everything fast) humans crushed it because those pauses dominate. Measured 11-02 over ~450 commander-games (harness, speed 20): our commander has no orders 14% of the first 2 min vs BARb's 8% (~7 s), builds 49% vs 55%; v0.5.02 identical, so it is old. The target is about zero (his 11-02): a human queues the next jobs behind the current one; within 4-5 frames of a job ending is fine -- queueing ahead only if it is simple. Open: find where the seconds go.
- **An early push kills us, and our labs never race it** (11-09, his v0.5.07 online games): the closer their army is to our base, the harder we should make units. Measured in his 17-minute loss: their seen army 1.5k -> 6.8k metal min 6 -> 13 while each of our seats held 1-2k; the danger model (seconds until their army, where it stands, beats our base) fed only the nets, and the labs filled the army gap over a flat 180 s. Built: `apex_danger_fill` (bench dfill). Open.
- **Under a ground push we build the wrong things in the wrong places** (11-09, watching +0 vs hard_aggressive, Red Comet, danger fill + ranked build priority): the T2 lab goes up in the path their army attacks along; we start an air lab while their ground army is on our doorstep ("what does an air lab gonna do"); one seat's base keeps getting crushed with little defence; the towers stand packed together so one hit lands on all of them -- spread them and cover more area; they make plenty of energy and converters and their income keeps climbing, we have few converters. Open.
- **They only make anti-air and never push** (11-10, his online game, six v0.5.07 seats on one team, scavengers about): "you can't win with only defense, needed to see more aggression from the AI"; no scav air units built by them either. Measured from the live logs at 38.8 min: of ~11.3k factory orders ~2k were AA bots, ~3k constructors, ~1.8k cheap T1 ground; the AA role target reached 170-220k metal on one seat against a whole-army target of 69-100k, fed by REMEMBERED enemy air 779k while the air seen raw was 128k -- the foe air memory (TUNE_FOE_AIR_MEM, "remembered until seen dying") never forgets scav planes that die out of our sight. Their unit catalog listed only the scav bosses and spawners, no buildable scav air. Open.
- **Bomber strikes go with too few fighters, and the fighters arrive first** (11-09): fighters sent at the launch at twice the bombers' speed got there first and gave the strike away (`Vanguard`, his 09-29 "fighters go in first"); the strike price never credited our escorts against their fighters. Built: `apex_air_vanguard_late`, `apex_air_escort_priced`. Open.
- **No real rush, and the army dithers** (11-02): against an equal opponent (v0.5.02 at a matching bonus) the winning play is mass army and attack at once, trade one-for-one, kill it before it scales. Ours never rushes; the army hangs around the enemy base without attacking, and walks into the commander and gets D-gunned. Timing is the point (his words): idle time gives them time to get strong; a rush army that is not sent at once, or staged right beside their base, walks the whole map and arrives to an army as big as it was when it left. Also: if every style plays worse than v0.5.02 in an even match, suspect the implementation. Open.

- **We do not take the economy seriously** (09-22): *"it looks like a player who doesn't care that much about expanding their economy... if you take it seriously, you're going to do crazy phenomenal."* Our extractors plateau near seven from minute 4 while BARb's roughly double; the market chose energy 1,243 times to metal 263 over 20 games, and several terms price against enemy strength rather than our own growth. Open.
- **Too much army, behind on economy** (09-25, again 09-30): our army led all game while they put the difference into economy and pulled away (minute 16 income 623 vs 1,343). Ruling: spare metal goes to the economy while the enemy out-earns us, to army only once we out-earn them. `EcoBehind()` built; the split did not move (cover demand and the navy budget were the buyers). Open.
- **They reach T2 first and stay ahead "for a long, long, long time"** (09-26), while we make ~10k+ of T1 that trades horribly against their T2. At +100% there is almost no window for a T1 army: make far less of it and get to T2 fast. Built: before a T2 lab, spare metal is not army. Open.
- **We build things we do not want the output of** (09-22): *"we're like a crazy cancer virus that spreads all around the map but we lack any good organization."* A plant is built only for units we want from it; AFUS before the Epic reactor, chosen by the algorithm itself; no hovers unless it is a water move; far too much build power, often out of reach of anything; T1 construction turrets obsolete once T2 ones exist. Open.
- **Beat BARb stable hard reliably in his 2v2** (Glacier Pass, Armada both, +100% both, 0.2 lr boxes). Open; the 16-24 minute window is where it is lost.
- **Fusions start soon, alongside the moho walk** (09-22): *"we also do need to get started on making fusions. Pretty soon."* (The fusion hoist was deleted 12-10; when the first fusion comes is the price's job.) Open.

- **Self-destructing our own buildings hurts what stands around them** (10-31): never self-destruct a building if its blast will badly hurt nearby things. The wall unstick (`UnstickSelfD`, unstick.as) weighs only the wall's own metal; a self-destruct is its own, bigger weapon (solar/radar 1,000 dmg r240 vs 89 on death; adv converter 2,650 r480). In progress: C++ reads the self-destruct weapon (`GetSelfDRadius/Damage/Edge`, lane nnlog, not built), catalog fields added; next: turrets reclaim the wall first, self-destruct only past its blast collateral. Open.
- **Every order is given for the lag we measure** (10-31): at ~8 s of order lag, an order must still be good when it lands -- move points far enough ahead for the unit's speed, and bombers sent to attack ground that probably holds their stuff (the front line) rather than a precise target that will have moved. `gOrderLagMax` (stuck.as, a max, builders only) read 450 frames (15 s) in his 10-31 game and only hurries the stuck rule; nothing that orders reads it. Needs a live smoothed lag that C++ can read. Open.
- **Fast bombers, or a lagging game, turn around between orders** (10-31): give move orders further ahead. `CMoveAction` queues a fixed number of path steps ahead (`increment * LEAN_AHEAD`), not scaled by the unit's speed or by the order lag (`stuck.as gOrderLagMax`), so a fast plane reaches its last ordered point before the next order lands. Open.

## Economy and builders

- Upgrade the extractors first, ours and allies' (09-30): one T2 con stays on the fusion with T1 help, the rest upgrade every extractor, one hand each, each priced on its own walk and danger; give a T2 con to an ally with none. Built, unmeasured (`UpgradeHandsWant`, `UpgradesFirst`, `UpdateConGift`).
- An advanced lab goes near our extractors, not in the map corner (09-30). Built, unmeasured (`UpgradeAnchor`).
- Expansion: an unsafe mex is not refused, the constructor calls for support and builds it; under the constructor cap advanced hands come first (09-29). Investigate every cause of the stall. Open.
- Metal first, in his order: build the mexes, upgrade them, then protect them (09-20). The upgrade lost its elections to the role seat and the draw. Open.
- The eco seat runs on nano turrets, not constructors (~4 advanced land cons, ~10 T1 air cons, 5-6 advanced air cons); it opens an air plant. `expect.py` "eco seat hands are turrets" is RED. Open, partly his call (the T2-con floor at 1k income).
- 8v8 allies never scale (09-21): the seven non-seat players reach a third of BARb's income by minute 16. Open; the split between lab and eco hands is his to rule on.
- On big 8v8 maps he sees no eco player (09-20, again 10-15). `TUNE_ECO_SEAT_STRICT` off until an A/B.
- The front players of an 8v8 scale past one fusion (09-19). Open.
- At 1,000 m/s no basic converter; at 32k E/s with 5k pulled, advanced converters in numbers. Open until a watched game shows it.
- Idle factories must not exist while the bank is full; an idle gantry never justifies another (four reports). `RedrawFor` built 09-21 (empty lines 46% -> 22%); unverified by him.
- Air labs make longer queues so the line never runs out (09-21). Same fix; unverified.
- No nano turret while the bank is empty, "not so much" (09-20, 09-26): bids on an empty bank 35% -> 6%. Unverified by him.
- Ten fusions before the first advanced fusion (09-26, Omega 3v3). Proposed, awaiting his go: the ETA override only while build power binds.
- Reactors: several at once when affordable, never a gap between them (09-25). Built, unverified.
- At T3 all resources go to the big units: T1 labs make only spam (Pawn, Tick, Grunt), T2 labs only the bigger T2 units (09-25). Built (`OutgrownAtT3`), unverified.
- More anti-nukes as the base grows out from under one (09-25). Built (`UncoveredClusterM`), unverified.
- A dead mex is rebuilt quickly (six reports). Structural; a rebuild preemption would be a rule and needs his say.
- A T2 lab is built by many hands; is T2 at ~4 min and ~27 income what he wants? Gantry timing open.
- A T2 lab is not started while the front is being lost. Open.
- A pulsar alone at mid-map mexes with 79 nanos and nothing else: if we commit that hard there, we should build more defensive turrets around it. The guns of a second base where the economy commits are not built.
- Guarding a constructor ends when the job no longer needs the hands. Built 09-13/14, unverified.
- Constructors do not walk out alone onto ground where the last one died; lost mexes are not passively conceded. First half built; the army retaking the mexes is open.

## Base layout and defence

- Allies block each other's walkways: one lane system for the whole team (09-21). Built 10-08, unverified.
- Grid snapping, raised three times: same-size buildings line up exactly, nanos form blocks, tight packing with room only for units (09-16). Built (census 55% -> 100% aligned), unverified by him.
- Big builds go where the nano turrets are. Built, unverified.
- Factories to one side of an eco base; two or three bodies so one blast does not take everything. Not built.
- Dragon's teeth obsolete past ~100 m/s should be reclaimed. Not built (teeth are off at his call 10-14).
- The eco seat's guns stand inside its base with walk gaps; two gantries starve for nanos with a full bank; LRPCs belong on hills. Recorded, not built.
- Shields only where they can be shelled; one jammer per location (09-16). Built, unverified.
- We make far less defence than BARb and no LRPCs: *"we need to do better"* (09-20). Defence ~3x at 16-24 min after three fixes, still a third of BARb's share. Open.
- Outer mexes get guns; pushing our mexes must cost the enemy. Built 09-15, one seed.
- T2/T3 defence and jammers when the enemy closes on a T2 base: *"a life/death situation."* Open.
- Jammer logic *"still needs improvement"* (09-09), no detail: ask what he sees before changing anything.
- Flak spread round the base, not clustered at the nano block. Open.
- With most of the army away the base buys extra defence; army at home counts as cover. Built 09-20, nearly inert until the cover reach is his.
- Team games under scarcity: grow ballistic only when intelligent, concentrate spending, and *"understand our potential untapped mex economy."* Built 09-16 (in-flight cap from income), unverified.

## Army

- **Too afraid of static defences** (10-22, a player's feedback passed on by him): our army holds off fortified ground it could take. Open, unmeasured -- the army is stock BARb since 10-16, so the fear is likely its threat read of towers (C++ threat map), not our layers.
- Multiple groups coordinate an attack, across allies too (10-07: six of ours probed a 37k tower line one 4k squad at a time). Team push built; the MASS vs NORMAL A/B is open.
- Break a defended line: mass T3, missiles, banked nukes together, LRPCs/Starfall, combined air and ground on one point, one shared gantry in an 8v8. Built as plan options; a gantry where nanos already stand is open.
- Games should END: decisiveness, sooner when possible.
- Reach units never arrive in numbers (0.04-0.07 of army metal against a 0.35 target); five pricing changes failed.
- Raids hit their energy first, then metal, then build power; scouts find it. The raid director finds a target in 1-3% of asks. Open.
- Bots almost always; on vehicle maps we underperform. Put the line's army worth where the opening plant and the T2 plant are chosen. Open.
- When an enemy outranges us with high dps, the T2 lab answers with longer range; the draw drew Sharpshooter 0 of 22. Sharpening it is his call.
- Fight orders are used too freely (08-31). Unattributed.
- Are we more cautious than BARb? Yes on `thr_mod` (neutral vs stock hard's 0.6-0.8 / 0.3-0.5); the JSON A/B is not run.
- Titans are never walked or parked home (built 09-20, unverified). His to rule: solo beeline, or the group together as BARb's (*"walk them through the ocean, come up the side and win"*).
- Escorts are for workers outside the base; late, cheap units die forward as spam; air cons get fighters. Built 09-13, not seen in a game of his.
- All-terrain units never squad with units that cannot climb (09-26). Built, unverified.

## Air and water

- Transports are good but not active enough (10-07): move busy nano turrets to higher-value work, carry groups past hard pathing. Drop fixes landed (61% -> 75%); moving busy turrets is open.
- Bombers, not only gunships (09-26): bombers would have demolished their base. The first scored run no longer replaces the model; unverified. Gunships rarely go for economy or the base.
- Air: be braver about the economy (09-30). Built, unmeasured.
- The seat, once military, sends devastating bombing raids; late game is LRPC and nukes. Open until a game of his shows a raid.
- A wave over the enemy base commits (09-20). Built in the DLL, unverified.
- Junos spread out like nukes (09-30). Built.
- On a small map where an LRPC reaches their base, build a ton of them (09-30). Built; artillery in the army is not.
- Composition follows where the enemy is: an enemy on water demands ships, seaplanes or advanced air. Not built.
- A naval player contests water mexes; the advanced construction sub never elects. Open.
- Legion in water made 90% constructors and rez subs. Partly fixed.

## Rez bots and the commander

- Wrecks on our side of a big map are an army: reclaim and resurrect them (10-04). Bots now leave base; residue in ISSUES.
- Rez bots 4-5 by minute 12, productive between jobs, behind our units. Residues in ISSUES.
- The commander: mid early with the army, well protected; home from T2; turrets, not chases (09-25). Chases fixed; the turret answer to raiders is not there yet.
- The commander's D-gun must not kill our own buildings behind the target.
- T1 attacking the base is the commander's to kill (09-20). Built, unverified in a team game.

## Performance

- No AI operation may pause the game; hosting an 8v8 must not lag the host (0.417 ms/AI/frame). Open until an hour-scale 8v8 shows no emergency collect.

## How he works

- Watching beats measuring: deploy and hand him a windowed run first, measure alongside.
- Fix mechanisms, not win rate; validate outcomes (the structure, the metal, the mex), never log lines; work through his whole list.
- He watches Greenest Fields 2v2/8v8 and Carrot/Isthmus 8v8, same faction both sides; match player count to map size.
- He reverts behaviours freely, including ones he asked for, and keeps build rules.
- Visualisation: what the AI believes, drawn as persistent lines on the map, never pings.
- Longer term: surprising strategies against humans, cooperation between allied Apex AIs, water and mixed maps. Multiplayer is host-side only.
