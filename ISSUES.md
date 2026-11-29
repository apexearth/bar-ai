# Issues: what is wrong now

One file per issue in `issues/`, one line per file here. When an issue's fix is measured, delete its file and its
line, and put the measurement in the commit message. A new issue gets a file (what is wrong, the evidence, what was
tried) and a line here. The fight layer is stock BARb since 2026-09-07 (`7a1a9895`).

**Validation list**: [`issues/validation.md`](issues/validation.md), every fix for one of his issues that no game
has proven yet, grouped by status: 1 trial running, 12 broken or inert, 35 never measured, 37 firing but
unproven. `python tools/trial_report.py` after his games.

| Issue | Since | In one line |
|---|---|---|
| [battle-blitz-open](issues/battle-blitz-open.md) | 11-28 | after v0.5.23: beaten seats do not rebuild, unit upkeep uncounted, spare metal not army, fusions late; the reach cut and builder repair unmeasured in normal games |
| [defence-not-rebuilt](issues/defence-not-rebuilt.md) | 11-28 | after the outer defences fall none go up nearer the base: the target asks 5k-50k, 0.5k-4k stands; a gun is priced by its share of their whole army |
| [commander-stuck-in-retreat](issues/commander-stuck-in-retreat.md) | 11-27 | after losing its base the commander stands in retreat to the end: no threat reaches it, health 0.36 never rises with no hands left, and the release waits for health |
| [army-off-axis-corner](issues/army-off-axis-corner.md) | 11-27 | the army model parks a group in the same far corner off the line between the bases (Comet Catcher: model bottom-left, group top-left); contract "army off the line" |
| [unit-cap-filled-air-boats](issues/unit-cap-filled-air-boats.md) | 11-25 | at the unit cap (800) a seat's slots were fighters and boats, no ground army; the slot price is lag-only, mobile-only, and reads the lobby maxunits, not the per-player limit |
| [slow-opening](issues/slow-opening.md) | 11-25 | AA panic on unarmed enemy drones (17/20 seats, AA by 2 min) and radar by 2 min, both before the third mex; energy is the opening limit (mex 500 E, radar 630, AA 900) |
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
| [air-late-game](issues/air-late-game.md) | 11-05 | long games: 4 in 10 waves unescorted, half short of their target, no fighters against massed air |
| [gunships-hover-in-aa](issues/gunships-hover-in-aa.md) | 10-23 | the air net picks GO over WAIT; next is targeted training on scored runs |
| [gunships-held-big-wing](issues/gunships-held-big-wing.md) | 11-13 | 80+ gunships held a whole game: the race prices a big wing as lost to AA that it would kill; launched runs show losses ~2x high from 6 planes up |
| [army-order-volume](issues/army-order-volume.md) | 10-22 | ~33 commands per army unit a minute; units re-path every ~2 s |
| [eco-half-his-curve](issues/eco-half-his-curve.md) | 10-22 | energy and build power behind his curve from minute 2; what was measured and removed |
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

Entries dated before 10-15 were measured on code that has changed a great deal since; re-measure before acting.
The September findings (pre-policy-net) were dropped 2026-11-03: `git show 2aefc570:ISSUES.md`.
