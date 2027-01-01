# Issues: what is wrong now

One file per issue in `issues/`, one line per file here. When an issue's fix is measured, delete its file and its
line, and put the measurement in the commit message. A new issue gets a file (what is wrong, the evidence, what was
tried) and a line here. The fight layer is stock BARb since 2026-09-07 (`7a1a9895`).

**Validation list**: [`issues/validation.md`](issues/validation.md), every fix for one of his issues that no game
has proven yet, grouped by status: no trial running, 12 broken or inert, 35 never measured, 37 firing but
unproven. `python tools/trial_report.py` after his games.

| Issue | Since | In one line |
|---|---|---|
| [8v8-spend-minutes-16-24](issues/8v8-spend-minutes-16-24.md) | 12-30 | level army at minute 16, half of theirs at 20 on equal income: twice their energy spend, a quarter of their T3, twice their wasted energy |
| [army-sits-at-home](issues/army-sits-at-home.md) | 12-30 | over half the army metal made on Isthmus never goes forward (Comet 12%, BARb 0%); each pool weighs the front alone and goes home |
| [t1-bombers-cost-more-than-they-kill](issues/t1-bombers-cost-more-than-they-kill.md) | 12-30 | 14k metal of T1 bombers a game on Isthmus, 85% shot down, 0.62 of damage per metal |
| [raids-in-our-base-unanswered](issues/raids-in-our-base-unanswered.md) | 12-30 | raiders stand in our bases 143 times in 12 games to our 40 in theirs, with 2.5-6k of the seat's army elsewhere |
| [towers-piled-at-the-back](issues/towers-piled-at-the-back.md) | 12-30 | 93 of 315 towers in one game stood in the rear fifth of the base, most from the perimeter wall and extractor guards |
| [army-arrives-piecemeal](issues/army-arrives-piecemeal.md) | 12-30 | attacks reach the enemy a few units at a time instead of formed up together |
| [jammers-not-hunted](issues/jammers-not-hunted.md) | 12-29 | aircraft and raiders pass enemy jammers without attacking; what a jammer hides is never targeted |
| [heavy-units-walk-into-dgun](issues/heavy-units-walk-into-dgun.md) | 12-29 | a heavy unit advances with nothing cheap ahead and is killed by a cloaked commander |
| [attack-fire-spread-over-buildings](issues/attack-fire-spread-over-buildings.md) | 12-29 | an attacking group shoots many buildings at once; construction turrets repair them and little dies |
| [shield-domes-priced-never-started](issues/shield-domes-priced-never-started.md) | 12-29 | Under long-range fire six of eight seats priced a dome for 12 minutes and started none: the planner read every dome as 1e9 s from the target; fix written (kept figure on the ladder), untested |
| [old-turrets-stand-heavy-defence-thin](issues/old-turrets-stand-heavy-defence-thin.md) | 12-29 | At minute 45 seats have placed 20-40 light and T1.5 guns each to 2-5 heavier and no T3; old guns are kept by a shortfall rule (97 kept, 6 reclaimed) and crowd the base |
| [retreat-stands-at-forward-post](issues/retreat-stands-at-forward-post.md) | 12-29 | 47% of the army metal lost on retreat dies standing at a post short of home; change written, unproven |
| [cons-walk-past-the-front](issues/cons-walk-past-the-front.md) | 12-29 | constructors expand ahead of the front line and the army; check, then price the site |
| [front-line-does-not-creep-forward](issues/front-line-does-not-creep-forward.md) | 12-29 | the tower line should follow ground the army takes |
| [bombers-turn-back-to-rebomb](issues/bombers-turn-back-to-rebomb.md) | 12-29 | after a drop a wing comes round for a second pass instead of flying on to what lies ahead |
| [test-starts-trap-a-seat](issues/test-starts-trap-a-seat.md) | 12-31 | run_match places one commander a side on ground it cannot leave in 4v4 Comet with 0.2 boxes: those games were 3v3; use BARAI_OWN_START=1 |
| [lane-end-squads-stuck](issues/lane-end-squads-stuck.md) | 12-29 | a squad past the end of its lane may only take targets also past it and waits there; change written, unproven |
| [exploding-units-retreat](issues/exploding-units-retreat.md) | 12-29 | units with a large death blast go home hurt instead of dying among their buildings |
| [commander-walks-before-first-lab](issues/commander-walks-before-first-lab.md) | 12-29 | the commander walks far for extractors before the first lab; a tower beside a spot left empty |
| [walled-start-builds-no-plant](issues/walled-start-builds-no-plant.md) | 12-29 | a walled start built no plant; lab fixed, air and labs outside the walls open |
| [eco-share-ignores-lobby-multipliers](issues/eco-share-ignores-lobby-multipliers.md) | 12-29 | economy spend does not follow the lobby resource multipliers (conversion 0.1, income 0.5) |
| [early-game-army-thin](issues/early-game-army-thin.md) | 12-29 | the early game is weak: plant time goes to constructors, the army is thin |
| [rez-bots-feed](issues/rez-bots-feed.md) | 12-29 | resurrection bots run into the enemy and die one after another (multiplayer, beta lane) |
| [pushes-not-coordinated](issues/pushes-not-coordinated.md) | 12-29 | seats push alone; a team at 3x their army with every seat pushing got under halfway for 14 minutes |
| [army-walks-into-fights](issues/army-walks-into-fights.md) | 01-01 | the army walks into fights that trade a third worse than the same fight met on our ground |
| [team-overflows-in-8v8](issues/team-overflows-in-8v8.md) | 12-29 | 5% of the side's metal spilled; economy seat built no plant (fixed, unproven); half the turret requests expire unmanned |
| [reclaim-one-at-a-time](issues/reclaim-one-at-a-time.md) | 12-29 | reclaim chain built; first game 18 of 161 chained |
| [glacial-gap-ships-air-no-land-army](issues/glacial-gap-ships-air-no-land-army.md) | 12-29 | Glacial Gap 8v8 online: five of eight seats build only shipyards and air plants, anti-air is up to half a seat's army on an inflated enemy-air figure, and a basic lab idles with every unit ruled out; to reproduce and test |
| [team-games-12-28](issues/team-games-12-28.md) | 12-28 | planner branch in team games: 0 of 16 4v4s at +0; plants of many kinds, rez bots walking to the enemy, an overrun seat never growing again, the eco seat's build power, no anti-nuke |
| [beta-carries-release-issues](issues/beta-carries-release-issues.md) | 12-27 | six of the release's late-game issues read present on the beta (old generators standing, energy full with metal short, no advanced fusion, T1 bombers, hover plants on Comet, constructors late); the planner-side fixes are to do |
| [zone-memory-forgets-buildings-off-grid](issues/zone-memory-forgets-buildings-off-grid.md) | 12-09 | the installed zone helper forgets an enemy building seen between 10-s building samples once it leaves sight (16% of known buildings by min 15 in his Seven Rivers); fix is the `--absent-grid` flag for grid-trained models, 192 keeps the old rule |
| [chat-replies-stop-when-lowest-seat-dies](issues/chat-replies-stop-when-lowest-seat-dies.md) | 12-08 | in v0.5.25 the !apex commands still act but nobody answers once the lowest-numbered Apex seat is dead; fixed in the next build |
| [armed-units-stand-without-orders](issues/armed-units-stand-without-orders.md) | 12-08 | armed units under the army model sit with no command for long stretches (47-67% of armed unit-seconds in a Flats 4v4, both layers), some in enemy range; in what he hosts |
| [raiders-never-reach-army-model](issues/raiders-never-reach-army-model.md) | 12-08 | the bridge keeps armpw, corak and corgator (scout attribute in the config) with the rules army in every release with the army model; training orders them; his decision |
| [armynet-bridge-one-writer](issues/armynet-bridge-one-writer.md) | 12-07 | each served seat writes its own state (1.3-3.3 ms a frame for 8 seats on the sim thread), and a team's first seat writes enemy rows one refresh older than its teammates; training read current positions |
| [plant-yield-by-kind](issues/plant-yield-by-kind.md) | 12-08 | Air and sea plants answer the shared army gap by different rules than land labs; air's main exemption under test (`apex_air_yield`), the rest listed for his ruling |
| [legion-air-martyrs-not-mosquitos](issues/legion-air-martyrs-not-mosquitos.md) | 12-07 | Legion air seats build Martyrs by the hundred (no damage ever credited to one) and 0-1 Mosquitos, whose core worth prices near zero |
| [adv-air-plant-never-built](issues/adv-air-plant-never-built.md) | 12-07 | air seats strike with T1 bombers past minute 25: the air layer wants the advanced air plant from minute 7, the market never elects it for the air constructor (105 mex, 59 nanos instead) |
| [bridge-seat-commands](issues/bridge-seat-commands.md) | 12-04 | in team games only the first model seat on a side sees its units' current orders; the others read every unit as unordered, so their model, force-idle and stand head run blind (fixed: the v0.5.24 library is the rc9 build (cb4ffed2), the rc9 and rc10 packages carry it; the fixed T3 bed and both Red Comet air batches pass the seat check on every seat) |
| [own-root-thin-read](issues/own-root-thin-read.md) | 12-05 | --own on a folder of sets read only its loose games; no past PC run was affected (sets came after); Mac runs to check |
| [armynet-token-cap](issues/armynet-token-cap.md) | 12-04 | the army model sees at most 160 of a seat's own units; past that a held unit had no orders (rc12 hands those to the rules army; scouts and rules air still take slots) |
| [lag-floor-detection](issues/lag-floor-detection.md) | 12-04 | the lag ladder never sees a host behind from its first reading, and needs just over 3 s of lag to read behind |
| [model-order-churn](issues/model-order-churn.md) | 12-04 | the army model re-orders gantry units every 0.4 s to points 335 elmos away (players 4.5 s, 1,250), so slow turners stand still while ordered; his Carrot 8v8 T3 group |
| [hosted-army-unreadable](issues/hosted-army-unreadable.md) | 12-04 | a hosted game's army model cannot be read without its replay: no living-unit positions, no per-force decisions, serve.log overwritten; what to log next build |
| [v0524-review-notes](issues/v0524-review-notes.md) | 12-03 | eight review notes on v0.5.24: the armynet parse takes any string as on, the attack setting reaches bomb/raid/scout tasks, its 0.3 never plays, stale comments, three small model-off differences, one gap with the model on, the lobby section |
| [t1-only-air-spend](issues/t1-only-air-spend.md) | 12-03 | with advanced labs closed our seats put ~370k metal into aircraft in a 4v4 (about 80% of what they build), under either owner of the aircraft; the rules price of air when T2 is closed |
| [battle-blitz-open](issues/battle-blitz-open.md) | 11-28 | after v0.5.23: beaten seats do not rebuild, unit upkeep uncounted, spare metal not army, fusions late; the reach cut and builder repair unmeasured in normal games |
| [overspend-stall](issues/overspend-stall.md) | 11-29 | starts more than the economy carries: stalled on energy 37% of the game from minute 5 (v0.5.18 50%), several generators at once while production stops |
| [army-ignores-buildings-at-risk](issues/army-ignores-buildings-at-risk.md) | 11-29 | the army carries on while important buildings come under growing threat; 26% of building metal lost on our half had no army near in the 30 s before (v0.5.23 44%) |
| [planner-defence-under-share](issues/planner-defence-under-share.md) | 12-26 | planner on, 4v4 Comet: defence at 9-14% of spend against its own 21% target; v0.5.28 fields 3-4x our gun metal, its guns kill 9-10k of ours by minute 12; half our extractors fall by minute 12, most with no gun near |
| [eco-watch-plan-out-of-sync](issues/eco-watch-plan-out-of-sync.md) | 12-27 | five +0 economy watch games: the reclaim and the labs priced on their own against the plan; metal still overflows from minute 12 with 8-13 frames open at once |
| [ground-lost-to-barb](issues/ground-lost-to-barb.md) | 12-27 | planner on, 4v4 Comet vs BARb hard: four of four 50-minute games lost at 25-38 min; their towers stand on our ground (62 gun-minutes by 20 to v0.5.28's 6) and their vehicles raid our bases from minute 4 |
| [advanced-extractors-starved](issues/advanced-extractors-starved.md) | 12-27 | planner on, 4v4 Comet vs v0.5.28: advanced extractors by minute 20 run 0-27 a game (level over 8 seeds on brj18, half that on two later variants); one traced upgrade waited 3 minutes behind 7,500 metal of solars, converters and guns |
| [army-share-of-spending-low](issues/army-share-of-spending-low.md) | 11-30 | army gets 0.24-0.33 of spending from minute 5 where players give 0.44-0.57, on Blitz and on Comet Catcher; defence started about 3x as often as players start it |
| [air-plant-in-the-opening](issues/air-plant-in-the-opening.md) | 12-05 | every seat orders an air plant at minute 2.5-4.5 with no enemy air seen (his 2v2 at +50); the army caution covers only 1v1 and front seats, and the constructor half is never held |
| [factory-ordered-with-no-metal](issues/factory-ordered-with-no-metal.md) | 12-06 | a seat orders another factory with the bank empty and spending above income; a lab copy is now bounded by free metal in Unstable (39 -> 13 on six seeds), not in his install |
| [early-t2-no-army](issues/early-t2-no-army.md) | 11-28 | non-economy seats order the advanced lab at minute 4-5 with 300-1,400 metal of army in his 8-seat games; air plant second on every seat |
| [defence-not-rebuilt](issues/defence-not-rebuilt.md) | 11-28 | after the outer defences fall none go up nearer the base: the target asks 5k-50k, 0.5k-4k stands; a gun is priced by its share of their whole army |
| [commander-stuck-in-retreat](issues/commander-stuck-in-retreat.md) | 11-27 | after losing its base the commander stands in retreat to the end: no threat reaches it, health 0.36 never rises with no hands left, and the release waits for health |
| [army-off-axis-corner](issues/army-off-axis-corner.md) | 11-27 | the army model parks a group in the same far corner off the line between the bases (Comet Catcher: model bottom-left, group top-left); contract "army off the line" |
| [unit-cap-filled-air-boats](issues/unit-cap-filled-air-boats.md) | 11-25 | at the unit cap (800) a seat's slots were fighters and boats, no ground army; the slot price is lag-only, mobile-only, and reads the lobby maxunits, not the per-player limit |
| [cons-die-in-the-middle](issues/cons-die-in-the-middle.md) | 12-18 | constructors lost walking toward their ground and killed working the middle; in 4v4s vs BARb hard 7-9k metal of constructors a game by minute 20, all retreating from raiders on our own half; nothing asks our army to clear ground the constructors want |
| [slow-opening](issues/slow-opening.md) | 12-18 | Comet and Full Metal Plate gate parts fail on the opening: energy bank read as an endless flow (fix under test), lab late and its price swinging, army first at zero army, constructors guarding the lab or walking to the middle |
| [spam-stops](issues/spam-stops.md) | 11-25 | spam needs T2 (never in T1-only games); ends for good when the one spam plant dies; that plant mostly makes rez bots and AA bots (3-35 spam sent in 9-14 min) |
| [held-air-ignores-base-attack](issues/held-air-ignores-base-attack.md) | 11-25 | held aircraft hover while the base is shot: the defend release read the enemy AA of the whole map (6,580 > 1,000) and only the base centre; fixed in source, unmeasured |
| [enemy-walls-block-army](issues/enemy-walls-block-army.md) | 11-25 | our army stops at enemy walls; nothing reclaims them (unblock.as handles our own buildings only) |
| [breakthrough-follow-through](issues/breakthrough-follow-through.md) | 11-24 | after killing a defensive line the army turns to another front instead of looking behind it; tools/breakthrough.py: AI breaks lines outnumbered (3 of 63 with 2x, humans 46 of 161) |
| [ticks-flank-extractors](issues/ticks-flank-extractors.md) | 11-18 | stock escorts: ~3 flank extractors lost to Ticks by min 10 vs 1 for v0.5.16; home army idles; deferred to our own fight layer |
| [modoption-overridden-by-lobby](issues/modoption-overridden-by-lobby.md) | 11-18 | 10-07..11-18 the lobby's nn_blend default beat `--modoption apex_nn_blend=0`: rules-only controls likely ran the nets |
| [v0512-targets](issues/v0512-targets.md) | 11-16 | his v0.5.12 targets and the 11-15/16 asks, one row each: check, v0.5.14 vs v0.5.13, aim, status |
| [v0514-review-deferred](issues/v0514-review-deferred.md) | 11-16 | eleven findings left for the next version (held gun idles after its kill, first-arrival weight jump, sensor spacing vs nanoframes, perf, near-done check counts volume) |
| [no-rebuild-after-base-loss](issues/no-rebuild-after-base-loss.md) | 11-14 | open ground recovers in v0.5.14 (rebuild_bare: lab at 4.2 min); recent frozen seats are bases under an enemy army (row 114) |
| [fighters-dropped-510](issues/fighters-dropped-510.md) | 11-12 | v0.5.10/11 build 20-40% less fighter metal than v0.5.07 and 1.5-2x the bombers; his watch: enemy owns the sky |
| [v0510-review-deferred](issues/v0510-review-deferred.md) | 11-12 | five findings left for the next version (metal-field site check, army-target readers, race end, perf) |
| [cons-flee-to-map-edge](issues/cons-flee-to-map-edge.md) | 11-04 | constructors run to the map edge when threat covers the whole map, and idle there |
| [off-switches](issues/off-switches.md) | 11-03 | 56 deleted 11-04; left: 26 of his asks awaiting his test-or-delete call |
| [glacier-pass-plus0](issues/glacier-pass-plus0.md) | 11-03 | too many sites at once; energy short after the opening; slow to finish |
| [8v8-first-gantry-late](issues/8v8-first-gantry-late.md) | 10-31 | the team's first T3 lab 22-26 min vs BARb's 14-18; waiting on his ruling on who hosts and pays |
| [lrpc-orders-die](issues/lrpc-orders-die.md) | 10-24 | ~90% of long-range gun tasks never finish at forward sites; risk model reads them 0.44-0.50 |
| [turret-knot](issues/turret-knot.md) | 10-24 | the knot rule piles turrets at one site; his call: leave for now, watch |
| [static-defence-fear](issues/static-defence-fear.md) | 10-23 | a player says we fear towers; scenarios pass; needs what the player saw |
| [antinuke-blind](issues/antinuke-blind.md) | 11-05 | BARb builds one anti-nuke; our salvo counts only antis seen, so the guessed base gets single missiles |
| [air-late-game](issues/air-late-game.md) | 11-05 | long games: 4 in 10 waves unescorted, half short of their target, no fighters against massed air; the planner prices an air plant at zero once the ground lines spend the army share |
| [eco-rows-no-start-baseline](issues/eco-rows-no-start-baseline.md) | 12-18 | an economy build that shortens nothing scores near the best: late wind and solars bought with 9k E/s spilling, 70-90 small generators standing past minute 25 vs BARb's 21-26 |
| [gunships-hover-in-aa](issues/gunships-hover-in-aa.md) | 10-23 | the air net picks GO over WAIT; next is targeted training on scored runs |
| [gunships-held-big-wing](issues/gunships-held-big-wing.md) | 11-13 | 80+ gunships held a whole game: the race prices a big wing as lost to AA that it would kill; launched runs show losses ~2x high from 6 planes up |
| [army-order-volume](issues/army-order-volume.md) | 10-22 | ~33 commands per army unit a minute; units re-path every ~2 s |
| [eco-half-his-curve](issues/eco-half-his-curve.md) | 10-22 | energy and build power behind his curve from minute 2; what was measured and removed |
| [energy-bound-priorities](issues/energy-bound-priorities.md) | 12-14 | energy binds from minute 8; we buy upgrades, labs, Juno and home towers instead of generators |
| [performance](issues/performance.md) | 10-31 | 16-AI budget fails 1.7x in v0.5.01; his seats 2-3.5 ms; scav 8v8 4x; LatheSiteRaw spikes |
| [site-moved-after-pricing](issues/site-moved-after-pricing.md) | 10-15 | the defence-site net moves a priced site 4,450 elmos; the commander leash misses it |
| [commander-flees-forward](issues/commander-flees-forward.md) | 11-16 | with their army in our base the commander's evade steps him toward their side; faster chasers follow |
| [t3-switch-army-aa](issues/t3-switch-army-aa.md) | 10-10 | forward AA dies unbuilt; queued T3 counted at nameplate; cons as costly as T2 army |
| [mex-losses-vs-barb](issues/mex-losses-vs-barb.md) | 10-10 | fewer claims by m5; the raider that kills our mex lives; small DEFEND pools never detach |
| [defence-funnel](issues/defence-funnel.md) | 10-09 | 68% of ground-gun attempts refused; T2 guns late and the slow kinds |
| [code-review-2026-10-08](issues/code-review-2026-10-08.md) | 10-08 | ten unfixed silent bugs from the 10-08 review, file and line each |
| [base-edge-leaks](issues/base-edge-leaks.md) | 10-08 | enemy ground kills 2.86M of economy at the base rim over 121 games |
| [home-siege-prior](issues/home-siege-prior.md) | 10-07 | the siege prior discounts home ground; his ruling says it must not |
| [exceptions-to-price](issues/exceptions-to-price.md) | 10-04 | four rule exceptions still to become prices (valuation job) |
| [freed-squad-lane-count](issues/freed-squad-lane-count.md) | 12-31 | a squad freed from its lane leaves the lane push count and may never be bound again |

Entries dated before 10-15 were measured on code that has changed a great deal since; re-measure before acting.
The September findings (pre-policy-net) were dropped 2026-11-03: `git show 2aefc570:ISSUES.md`.
