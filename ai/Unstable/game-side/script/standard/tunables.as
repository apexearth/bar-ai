// ONE PLACE FOR EVERY DEFAULT.
//
// apexearth 2026-08-21: "I would like to reference them by a config module
// or something like that so that there's just one file that I can go to in
// order to modify all of our defaults. Then I can see myself and tweak
// things without needing to ask you for help on tiny little tweaks."
//
// EDIT A NUMBER HERE, run `python tools/deploy_ai.py deploy apex`, done.
// Every ai.GetTunable call in the AI passes one of these as its default, so
// this file IS the shipped behaviour. A live dev game can still override any
// of them per match (modoption -> dev_tunables.lua -> rules param), which is
// what the names are for; the value here is what applies when nothing does.
//
// Included FIRST in main.as: AngelScript resolves globals in declaration
// order, so every consumer must be compiled after this file.
//
// Naming: TUNE_<NAME> mirrors the tunable "apex_<name>" exactly.
//
// One line per entry: its units where the name implies them, then what the
// knob does. The reasoning behind a default -- the measurement, the A/B that
// failed, the ruling -- is in docs/tunables.md under the same
// TUNE_ name; "See docs/tunables.md" on an entry means there is more there. Where the
// knob is READ is not written down, because it rots: grep the apex_ name, or
// read the dashboard's Balance tab, which derives it from the source tree.
//
// WHAT IS NOT HERE: build RATIOS. The army/economy/defence split lives in
// targets.as (SPEND_ARMY, SPEND_ECONOMY, ... -- five columns, one per build
// phase, normalized against each other), and unit mixes per factory live in
// config/standard/factory.json. "Build less army" is targets.as; "when
// is a fusion allowed" is here.

// ---------------------------------------------------------------------------
// Economy — energy, fusion, converters, reclaim
// ---------------------------------------------------------------------------
// [ratio] -- Duplicate in-flight orders of the same building the bank
//   justifies: one extra copy per (its cost x this) of banked metal.
const float TUNE_DUP_BANK = 1.f;


// [toggle 0/1] -- THE ECONOMY-ONLY ETA OBJECTIVE. 0 changes nothing; 1 lets the
//   ETA re-rank wants WITHIN the four economic categories. See docs/tunables.md.
const float TUNE_ETA = 1.f;

// [switch] -- economy-only benchmark: no army products, no defence, AA or
//   superweapon wants. For measuring how fast the economy alone scales against
//   an inactive opponent (apexearth's canon scenario, 2026-09-08). See docs/tunables.md.
const float TUNE_ECO_ONLY = 0.f;

// [toggle 0/1] -- The `apex: eta` shadow log with the ETA layer OFF. One line
//   costs a full ladder simulation per ranked want; on when apex_eta is.
const float TUNE_ETA_LOG = 0.f;










// ---------------------------------------------------------------------------
// Constructors, build power, nanos
// ---------------------------------------------------------------------------
// [toggle 0/1] -- The conservative stance (hold rather than attack while
//   behind) is allowed; 0 removes it.
const float TUNE_CONSERVATIVE_HOLD = 1.f;





// [ratio] -- Outmassed reads true while enemy massing threat exceeds our team
//   army value times this; being outmassed suspends cheap-constructor growth.
const float TUNE_CON_OUTMASSED = 1.f;


// [metal] -- Workers allowed on one build site: one more per this much of the
//   building's cost -- past that another pair of hands beats opening the next
//   site less.
const float TUNE_SITE_COST_PER_WORKER = 215.8f;

// Buildtime per worker -- the other arm of the site crew, taken as a MAX with
//   the cost arm so it only ever raises the cap. See docs/tunables.md.
const float TUNE_SITE_BT_PER_WORKER = 4700.f;

// ---------------------------------------------------------------------------
// Expansion — mexes, upgrades, claims
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Build phases (manager/factory/phase.as ComputePhase)
//
// BUILD_PHASE 0-7 gates WHICH one-off structures are allowed; it is recomputed
// every update from live state and never latched, so losing a fusion or a
// gantry drops the phase back down. Phases 3-4 and 6-7 are decided by tech
// (RushReady / owning an advanced plant / a gantry), not by these numbers.
// The army-vs-economy RATIO is a separate system -- see targets.as.
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Factories, tech, quotas
// ---------------------------------------------------------------------------
// [ratio] -- The advanced air plant waits until army spend reaches this
//   fraction of its target share -- a luxury while the army is starved, unless
//   the enemy actually flies.
const float TUNE_EXTRA_PLANT_ARMY = 0.85f;

// [ratio] -- How deep the facqueue keeps each driven line, as a multiple of
//   the line's re-election gap, measured in that line's own build seconds. See
//   docs/tunables.md.
const float TUNE_FAC_QUEUE = 1.5f;

// [toggle 0/1] -- The Brain drives every factory line (quota-based orders,
//   factory.json bypassed); 0 returns the lines to stock CircuitAI.
const float TUNE_FAC_QUEUE_BRAIN = 1.f;

// [toggle 0/1] -- Hold the aggressive posture while still short of the T1 army
//   the advanced plant is gated on; closes itself once T2 exists.
const float TUNE_T2_ARMY_HOLD = 1.f;

// ---------------------------------------------------------------------------
// Military — stance, engagement, squads
// ---------------------------------------------------------------------------
// [toggle 0/1] -- Siege a fortification on purpose (nnsiege.as). Off until the
//   siege squad is fixed (his 10-14: search on the one-army code, siege off).
const float TUNE_SIEGE = 0.f;



// [toggle 0/1] -- One election per crew: a hand of the same def and crew side near a hand that
//   just ran the market takes its job or the next want of its list (crewelect.as). His 10-15.
const float TUNE_CREW_ELECT = 0.f;

// [toggle 0/1] -- AA counts what the whole side loses to aircraft, not only this
//   seat (deathledger.as TeamAirLossRate). His 10-14; A/B before default.
const float TUNE_TEAM_AIRLOSS = 1.f;

// [toggle 0/1] -- A policy network's output 0 plays each continuous head at the
//   rule's value (policy.as PnValueRule), not the log-middle of its range (aa
//   0.63x, gunp 0.45x, mass 1.22x). His 10-14; A/B before default.
const float TUNE_PN_RULE_CENTRE = 0.f;
const float TUNE_PN_EXPLORE = 0.f;   // policy.as: the training push on every network output, N(0, sigma); 0 off (releases, tests)
const float TUNE_PN_EXPLORE_TILT = 0.05f;   // policy.as: the push on a choice or list option's output under exploration (a tilt exp(8 x o): 0.05 is about x1.5)
const float TUNE_PN_LOG_RATE = 0.02f;   // policy.as: share of auction/production option calls logged under exploration


// [toggle 0/1] -- Flank guards (flankguard.as): groups from the home pools stand
//   on stock GUARD tasks at the economy's approaches no tower covers. His 10-14;
//   A/B before default.
const float TUNE_FLANK_GUARD = 1.f;

// [toggle 0/1] -- Tower refill (protect_refill.as): a finished gun an enemy killed
//   is offered back on its gap, priced by the stake behind the breach at the
//   exposure window's rate while the loss is fresh, exempt from the in-flight
//   cap. His 10-14; A/B before default.
const float TUNE_DEF_REFILL = 1.f;

// [toggle 0/1] -- A basic hand's tower is outdated against the guns our ADVANCED
//   hands can build and afford, not only its own list: beaten on reach and kill
//   by one, it keeps that share of its price. His 10-14; A/B before default.
const float TUNE_DEF_TEAM_OBSOLETE = 1.f;

// [toggle 0/1] -- A lower plant's combat unit keeps the share of per-metal worth
//   the best unit of its role (AA, bomber, other) from a higher plant we own and
//   can afford delivers; the rest of its ticket defers to that line. His 10-15.
const float TUNE_LINE_OBSOLETE = 1.f;

// [toggle 0/1] -- Under measured lag every mobile unit a factory orders pays a slot
//   price (lag x team metal per body / (1 - team bodies / team maxunits)); its draw
//   weight keeps cost/(cost+price), the rest orders nothing. His 10-15.
const float TUNE_UNIT_UPKEEP = 1.f;

// [toggle 0/1] -- A rez bot is priced by the wreck stream it banks over its
//   expected life (fleet metal / the fleet's death rate), net of its cost,
//   instead of over the whole payback horizon. His 10-15.
const float TUNE_REZ_LIFE = 1.f;
const float TUNE_T2CON_UNLOCK = 1.f;     // an advanced con is priced by the mex upgrades it brings forward (UpgradeUnlockM), not the room
const float TUNE_UPGRADE_FIRST = 0.f;    // the oldest advanced hands UpgradeHandsWant licenses take the best upgrade, not guns (roles.as)
const float TUNE_MEXUP_HORIZON = 1.f;    // a mex upgrade's walk and build cost their share of apex_payback_h, not gain x seconds
const float TUNE_ECO_HORIZON = 1.f;     // energy and converters priced on the payback-horizon share, not gain x late seconds (his 10-15 eco seat: fusions at v=0.00)
const float TUNE_ASSIST_ECO = 1.f;       // an assist on an economy frame is priced at the frame's gain x the seconds this hand saves it (want_assist.as)
const float TUNE_WALK_FORGONE = 0.f;     // a builder's walk and build seconds cost its own BP at what the economy can feed per BP-second, not income / worker count (price.as BuilderRate)

// [toggle 0/1] -- A factory line's unserved spend counts the army's budget
//   shortfall (target share - actual share) x metal income, so nanos are bought
//   for the lines when the eco spends all the free flow (sites.as LineUnserved).
//   His 10-14; A/B before default.
const float TUNE_LINE_ARMY_GAP = 1.f;

// [toggle 0/1] -- Against T1 the commander takes any fight his estimate says he
//   ends above 0.2 of his health (comdecide.as ComBar). His 10-14; A/B first.
const float TUNE_COM_BOLD = 0.f;

// [toggle 0/1] -- A withdrawing commander steps back to the nearest ground the
//   threat no longer reaches, not the back of the base (comdecide.as
//   ComSafePoint). His 10-14; A/B first.
const float TUNE_COM_STEP = 1.f;

// [influence] -- Enemy influence at our own base above which the base counts
//   as under attack (converter placement pauses).
const float TUNE_BASE_ATTACK_INFL = 10.f;

// [ratio] -- How hard bleeding forward (dying on their ground) raises the
//   engage caution -- multiplies the engage margin.
const float TUNE_BLEED_ENGAGE = 2.f;

// [ratio] -- How much enemy STATIC defence counts when deciding to leave home
//   (0 = ignore porc when judging their mobile mass; it still counts fully for
//   attacking into it).
const float TUNE_FEED_STATIC_W = 0.f;

// [ratio] -- The forward-suppression lifts when our massed pool outweighs the
//   enemy actually defending the ground it stands on by this factor -- that is a
//   fight we are winning.
const float TUNE_LOCAL_EDGE = 1.3f;

// [toggle 0/1] -- Enable the local-edge exception above; 0 keeps the
//   suppression unconditional.
const float TUNE_LOCAL_EDGE_ON = 1.f;

// [elmos] -- What is actually defending the ground we stand on: enemy group
//   value within reach of the lane, not every enemy on the map.
const float TUNE_LOCAL_EDGE_R = 2200.f;

// [ratio] -- How hard loss pressure (army eaten faster than it eats back)
//   tilts the budget toward ARMY.
const float TUNE_LOSS_ARMY = 2.f;

// [ratio] -- Cap on the loss-pressure army tilt, so a massacre cannot starve
//   the economy that pays for the rebuild.
const float TUNE_LOSS_ARMY_CAP = 1.7f;
const float TUNE_PROTECT = 1.f;       // [toggle 0/1] deathledger.as ProtectMult: the army row grows while the ground power they have shown beats our team's (his 11-14; TEST switch)
const float TUNE_PROTECT_CAP = 3.f;   // deathledger.as ProtectMult: the most the army row grows by (docs/tunables.md)

// [ratio] -- The ceiling scales with the floor: a flat MASS_CAP of 48 sits
//   BELOW the army-scaled floor past ~14k of standing army, which...
const float TUNE_MASS_CAP_MULT = 2.5f;

// [ratio] -- Commit partway toward the cap, NOT at the floor: expiring
//   straight to the floor sent a 20%-of-army group into the exact mass...
const float TUNE_MASS_COMMIT_FRAC = 0.5f;

// [power] -- Degenerate-case floor on the massing bar (~2 Pawns) for an army
//   of nearly nothing; the real size is the share of standing army.
const float TUNE_MASS_FLOOR = 5.f;

// [seconds] -- Bound the hold. A pool commits when it reaches its want or a
//   killing blow opens, never on a clock: the expiry sent under-strength
//   pushes into the enemy's T2 wave ("committing at 78" of 110 wanted, then
//   the army halved in two minutes). See docs/tunables.md.
const float TUNE_MASS_HOLD_SECS = 100000.f;

// [ratio] -- The massing floor is also bounded below by the biggest enemy
//   group we can see, times this -- a pool that cannot meet it does not go.
const float TUNE_MASS_MEET_FRAC = 1.3f;   // meet the biggest seen group with EDGE: 1.0 sent even fights that lost (K/D 0.43, easy ladder)

// [ratio] -- Feeding guard: while enemy mobile mass exceeds ours by this
//   factor (and no local edge), the pool holds instead of trickling into them.
const float TUNE_MASS_NO_COMMIT_RATIO = 2.f;

// [ratio] -- Massing bar as a share of our own standing army (metal to power);
//   0.012 is ~70% of the army per group -- one force that wins its fight, not
//   two that lose.
const float TUNE_MASS_PER_ARMY = 0.012f;

// [toggle 0/1] -- Sized against what the group can actually kill, not against
//   the enemy's whole army: comparing to their total army answers "can...
const float TUNE_MASS_VS_ARMY = 1.f;

// [ratio] -- While ahead, the massing bar also rises to this fraction of
//   per-ally enemy mobile threat.
const float TUNE_MASS_VS_ENEMY = 0.5f;

// [elmos/s] -- How fast an enemy group must be closing on the base to count as
//   an incoming push.
const float TUNE_INCOMING_CLOSING = 150.f;

// [metal] -- Minimum enemy group value to register as an incoming push.
const float TUNE_INCOMING_COST = 2500.f;

// [metal] -- An enemy group at least this expensive inside its own range (plus
//   pad) of our fence is the danger signal.
const float TUNE_INCOMING_DANGER_COST = 800.f;

// [elmos] -- Padding added to the enemy group's own weapon range when testing
//   whether it already threatens the base edge.
const float TUNE_INCOMING_DANGER_PAD = 500.f;

// [elmos] -- Radius around the base within which enemy groups are evaluated as
//   a possible incoming push.
const float TUNE_INCOMING_NOTICE_R = 4500.f;

// RAID_ASK [0/1] -- 1 = the raid director ASKS for a raid: it finds enemy
//   ground nothing is holding, sizes a pack against what does hold it, and
//   pulls units out of their current tasks to make it. 0 = the stock pool
//   only, which waits for raiders to trickle in and merge. See docs/tunables.md.
const float TUNE_RAID_ASK = 1.f;

// [seconds] -- EXPERIMENT, default off. A no-retreat bar at units cheaper
//   than this many seconds of income measured army K/D 0.33 to 0.11 (retreat is
//   also disengage-and-repair).
const float TUNE_RETREAT_COST_SECS = 0.f;

// [toggle 0/1] -- Stance (aggressive/passive) moves the budget shares; 0 lets
//   stance read but never act, for isolation A/Bs.
const float TUNE_STANCE = 1.f;
const float TUNE_STANCE_UNHELD = 1.f;   // [toggle 0/1] 1 = the enemy reads AGGRESSIVE (from home) only while a ground group at our base outweighs the guns and army where it stands (his 11-23: a few raiders are not aggressive, 10 pawns are); 0 = contact, contested ground or any raid loss

// [ratio] -- ARMY share multiplier while the stance is AGGRESSIVE (base being
//   hit or pressured).
const float TUNE_STANCE_AGGRO_ARMY = 1.0f;

// [ratio] -- DEFENCE share multiplier while AGGRESSIVE.
const float TUNE_STANCE_AGGRO_DEF = 1.0f;

// [ratio] -- ECONOMY share multiplier while AGGRESSIVE (below 1: guns before
//   growth while under attack).
const float TUNE_STANCE_AGGRO_ECO = 1.0f;

// [ratio] -- ARMY share multiplier while PASSIVE (enemy visibly quiet): greed
//   trims army to grow faster.
const float TUNE_STANCE_GREED_ARMY = 0.85f;

// [ratio] -- ECONOMY share multiplier while PASSIVE.
const float TUNE_STANCE_GREED_ECO = 1.3f;

// [pressure] -- Raid pressure above which the stance turns AGGRESSIVE even
//   without base contact.
const float TUNE_STANCE_PRESSURE = 1.2f;

// [ratio] -- 1v1 only: freshly seen enemy army above ours times this reads as
//   an aggressive rival (in teams, only threat to OUR ground counts).
const float TUNE_STANCE_RIVAL = 0.7f;

// SPLIT THRESHOLDS, or the boundary lives inside fog noise: one 60m game
//   flapped 47 times at a single 0.2 bar.
const float TUNE_STANCE_SEEN_HI = 0.25f;

// [ratio] -- Fresh enemy sighting below this fraction of the seen-peak reads
//   as their army having died off (exits PASSIVE).
const float TUNE_STANCE_SEEN_LO = 0.08f;

// [metal] -- Absolute floor on what counts as seeing the enemy army: passive
//   requires eyes on a SQUAD, not one scout flickering through LOS.
const float TUNE_STANCE_SEEN_MIN = 300.f;

// [metal] -- Mobile non-flying units at least this expensive get a super
//   escort (guards travel with them) even without the SUPER role.
const float TUNE_SUPER_COST = 7000.f;

// [toggle 0/1] -- Supers travel with an escort instead of stock's one solo
//   attack task each; 0 is the control arm.
const float TUNE_SUPER_GUARD = 1.f;

// [ratio] -- Held supers stop waiting for an army once they ARE this share of
//   our whole army value -- two titans by a hill are the army.
const float TUNE_SUPER_SELF_FRAC = 0.4f;

// [ratio] -- Kill/loss ratio below which we are trading badly enough to change
//   posture.
const float TUNE_TRADE_BAD = 0.6f;

// [seconds] -- Recent losses must be worth this many seconds of income before
//   the trade ratio is trusted at all.
const float TUNE_TRADE_VOL = 20.f;

// [toggle 0/1] -- ATTACK/RAID squads reform on the chokepoint behind our front
//   while the base is under attack and no killing blow is committed, instead of
//   continuing to roam; 0 disables the recall (they keep fighting wherever their
//   task sends them).
const float TUNE_RECALL_HOME = 1.f;

// [fraction 0-1] -- Only squads this far past our own territory
//   (ForwardFraction) are recalled -- units already fighting near home need no
//   order, they are already where they are needed. See docs/tunables.md.
const float TUNE_RECALL_HOME_FWD = 0.5f;

// [toggle 0/1] -- ForwardFraction takes its bearing from the REMEMBERED enemy
//   centre and its scale from the deepest separation seen, so enemies inside our
//   base cannot move the axis they are measured on; 0 restores the live-centroid
//   reading.
const float TUNE_FWD_STABLE = 1.f;

// [seconds] -- Half-life of that high-water separation, so a front that
//   genuinely moves is eventually re-normalised.
const float TUNE_FWD_SPAN_HALFLIFE = 300.f;

// [toggle 0/1] -- Units on clearly-lost ground pull back behind the nearest
//   fence tower; 0 disables the withdraw system.
const float TUNE_WITHDRAW = 1.f;

// [elmos] -- Radius in which allied power counts toward a unit's local odds
//   when judging whether to withdraw.
const float TUNE_WITHDRAW_ALLY_R = 600.f;

// [elmos] -- How far behind the sheltering tower (toward home) a withdrawing
//   unit stands.
const float TUNE_WITHDRAW_BEHIND = 220.f;

// [influence] -- Ground counts as clearly losing when net influence (ally
//   minus enemy) is below minus this.
const float TUNE_WITHDRAW_INFL = 1.f;

// Already behind the guns: nothing to do but fight.
const float TUNE_WITHDRAW_NEAR = 300.f;

// [ratio] -- Withdraw when local enemy threat exceeds our local strength times
//   this.
const float TUNE_WITHDRAW_ODDS = 1.5f;

// [flag] -- A unit standing within its own range of a mex spot we hold or could
//   claim ignores the influence and incoming-group withdrawals while the odds
//   are not against it; the outgunned, losing-trade, leash and base-attacked
//   pull-backs still apply. 0 restores the withdrawals. See docs/tunables.md.
const float TUNE_HOLD_MEX_GROUND = 0.f;

// [seconds] -- A withdrawing unit's pull-back order is re-issued at most once
//   per this interval.
const float TUNE_WITHDRAW_REISSUE = 6.f;

// [seconds] -- How far back the local-trade ledger looks: combat deaths older
//   than this no longer say who is winning the spot.
const float TUNE_TRADE_WINDOW = 15.f;

// [ratio] -- The trade trigger: pull back when our combat metal dead nearby
//   exceeds theirs times this (0 disables via the floor).
const float TUNE_LOSING_TRADE = 3.f;

// [metal] -- Ignore the trade trigger until at least this much of OUR combat
//   metal died nearby -- one cheap death is noise, not a verdict.
const float TUNE_LOSING_FLOOR = 250.f;


// [ratio] -- metal-vs-metal army ratio (ours/theirs) at which the massed pool
//   starts attacking; 1.0 is true parity, below it we attack while slightly
//   behind.
const float TUNE_ATTACK_EDGE = 0.95f;

// [metal] -- units at or under this cost are fodder: exempt from massing,
//   always sent forward (their job is vision and pulled fire). See docs/tunables.md.
const float TUNE_FODDER_COST = 100.f;

// [seconds] -- half-life of gSeenPeak, the largest enemy massing threat ever
//   seen at once. See docs/tunables.md.
const float TUNE_SEEN_HALFLIFE = 300.f;


// [ratio] -- enemy/our army ratio at or above which we stop attacking entirely
//   and let them come to the defences.
const float TUNE_MASS_HOLD_RATIO = 1.5f;

// [power] -- ceiling on the massing bar so "wait for a bigger group" cannot
//   postpone attacking forever.
const float TUNE_MASS_CAP = 48.f;

// [power] -- early-game floor for raiders held home on defence.
const float TUNE_RAID_MIN_EARLY = 45.f;

// [seconds] -- how long a raid stays "current" in the raid-pressure memory; a
//   raid is current, not history.
const float TUNE_RAID_TAU = 60.f;

// [ratio] -- how much enemy STATIC defence counts in the massing decision, per
//   metal. See docs/tunables.md.
const float TUNE_STATIC_DEFENSE_WEIGHT = 0.5f;

// ---------------------------------------------------------------------------
// Defence, towers, AA, insurance
// ---------------------------------------------------------------------------
// [metal or metal/s] -- Antinukes and shield domes are INSURANCE: real once
//   the threat class exists, premature at eco-opening scale (apexearth...
const float TUNE_ANTINUKE_INCOME = 60.f;

// [light towers] -- MINIMUM PROTECTION PER MEX, per gun the spot earns
//   (MexGunsWanted): 1.0 is one light tower's cover per wanted gun. A mex
//   nothing has attacked yet reads a wave of zero and was skipped outright
//   until something came for it. See docs/tunables.md.
const float TUNE_MEX_COVER_FLOOR = 1.0f;

// [metal] -- Fielded army value at which the mobile screen, not per-mex
//   towers, takes over answering leaks. See docs/tunables.md.
const float TUNE_LEAK_SCREEN_M = 800.f;

// [ratio] -- A choke-gate site's threat floor as a multiple of the arriving
//   wave: the gate keeps deepening until its cover OVERWHELMS the push, not
//   merely matches it ("Have an unusual amount of tower at some spots. See
//   docs/tunables.md.
const float TUNE_GATE_DEPTH = 2.f;


// [ratio] -- HOW HARD A BUILDER PREFERS THE GROUND IT IS ALREADY STANDING ON.
//   See docs/tunables.md.
const float TUNE_DEF_SITE_WALK = 1.f;

// [toggle 0/1] -- COVER WHAT YOU JUST BUILT. The category draw is
//   proportional, not argmax, so a tower worth twice the mex beside it still
//   loses the roll about half the time -- which is what "we don't immediately
//   make the light tower" looks like from the outside (apexearth, twice). See
//   docs/tunables.md.
const float TUNE_COVER_PUSH = 1.f;

// [metal] -- Bombers join home-base defence only while seen enemy AA value is
//   below this -- against flak trucks they would just die.
const float TUNE_BOMB_DEFEND_AA = 1000.f;

// [toggle 0/1] -- Chargers (beeline supers) defend home instead of striking
//   while the base is being hit; 0 lets them keep charging.
const float TUNE_DEFEND_HOME = 1.f;

// [fraction 0-1] -- A DEFEND-task unit farther forward than this (on losing
//   ground) is recalled first -- it is in the wrong place by the task's own
//   meaning. See docs/tunables.md.
const float TUNE_DEFEND_LEASH = 0.55f;

// apex_hold_committed: units standing on ground the enemy's guns cover are
//   never given solo pull-out orders -- the split (half fights, half runs) loses
//   the fight twice. See docs/tunables.md.
const float TUNE_HOLD_COMMITTED = 1.f;

// [ratio] -- A tower's counted reach is capped at the light tower's range
//   times this, so one big gun cannot claim the whole line is covered.
const float TUNE_DEF_REACH_CAP = 6.0f;

// [seconds] -- How long a lost fence tower stays fresh in the loss memory;
//   positions that keep eating towers score higher for replacements.
const float TUNE_FENCE_LOSS_MEMORY = 180.f;

// [metal/s] -- Metal income from which one flak is always held around the
//   base, whatever the seen air threat.
const float TUNE_FLAK_FLOOR_INCOME = 60.f;

// [metal/s] -- One further baseline flak per this much income beyond the floor
//   bar.
const float TUNE_FLAK_PER = 60.f;

// [fraction 0-1] -- While trading badly, the army's staging anchor pulls back
//   to this fraction of the way from home toward the enemy.
const float TUNE_LANE_DEFENSIVE = 0.15f;

// Shield metal we aim to have standing per metal of enemy bombardment -- the
//   plasma twin of AA_COVER_FRAC, and the term that stops dome-stacking without
//   a cap or a count. See docs/tunables.md.
const float TUNE_SHIELD_COVER_FRAC = 0.5f;

// SHIELD_URGENCY: multiplier on the bombardment arrival rate, the plasma twin
//   of AA_URGENCY. Replaces an undocumented literal x4. See docs/tunables.md.
const float TUNE_SHIELD_URGENCY = 1.f;
const float TUNE_SHIELD_FRONT = 1.f;   // apex-patch (local) 103: while their long-range guns are known or firing, domes go on the rim toward them, stacked by guns in reach; 0 = stock
const float TUNE_SHIELD_SHELL_M = 4600.f;   // apex-patch (local) 103: enemy super-weapon metal in reach per dome wanted (one LRPC)
const float TUNE_SHIELD_STACK_MAX = 4.f;   // apex-patch (local) 103: most domes at one stretch of front
// apex-patch (local) 115: with their long-range guns known but none in sight, the rim bearings facing the enemy and those
// where shelled buildings died count the known gun metal, so domes go up before the losses outbid fusions
const float TUNE_SHIELD_AHEAD = 1.f;
const float TUNE_NAVY_MIX = 1.f;   // apex-patch (local) 105: armed ships with a radar are army; flagships, subs and fleet AA kept in the fleet's mix; 0 = as before
const float TUNE_NAVY_CAPITAL_M = 8000.f;   // apex-patch (local) 105: a yard's costliest armed ship at or above this is its flagship
const float TUNE_NAVY_CAPITAL_FROM = 10000.f;   // apex-patch (local) 105: fleet metal before the first flagship is owed
const float TUNE_NAVY_CAPITAL_PER = 30000.f;   // apex-patch (local) 105: one more flagship per this much fleet metal
const float TUNE_NAVY_SUB_SHARE = 0.2f;   // apex-patch (local) 105: subs' share of the fleet's metal
const float TUNE_NAVY_AA_SHARE = 0.15f;   // apex-patch (local) 105: naval AA's share of the fleet's metal while enemy air has been seen
const float TUNE_SUB_RAID = 1.f;   // apex-patch (local) 105: our armed subs held by the script: a home guard and raiding packs; 0 = as before
const float TUNE_SUB_RAID_N = 4.f;   // apex-patch (local) 105: subs at the rally (guards apart) that launch a pack
const float TUNE_SUB_RAID_KEEP = 0.5f;   // apex-patch (local) 105: a pack below this share of its launch count goes home
const float TUNE_SUB_HOME_SHARE = 0.25f;   // apex-patch (local) 105: share of held subs kept home as guards (at least one from two)
const float TUNE_SHIELD_LAYOUT = 1.f;   // apex-patch (local) 104: ground guns at a shelled dome go on its enemy-facing edge; AA, anti-nukes, plants and our long-range cannons sited in their guns' reach go behind or beside one; 0 = as before
const float TUNE_SHIELD_LAY_R = 2000.f;   // apex-patch (local) 104: how far a plant or our long-range cannon is moved to a shelled dome (AA: half its range; anti-nuke: 500)

// [toggle 0/1] -- Stuck units get an unblock nudge (reclaim/move of what pins
//   them); 0 disables.
const float TUNE_UNBLOCK = 1.f;
const float TUNE_EXIT_CLEAR_S = 8.f;   // [s] apex-patch (local) 194: our building in a factory's exit (ours or a teammate's) this long is eaten by our nearest constructor, held on it until it is gone, and an order still raising it is dropped (0 = only offered to the reclaim market, as before)

// ---------------------------------------------------------------------------
// Nukes (manager/brain/nukes.as) -- restored 2026-08-24 with the pre-kill
// defaults from fcbabf2^. Per-entry meaning is documented at each call site.
// ---------------------------------------------------------------------------
const float TUNE_NUKE_DEF_WINDOW = 25.f;

const float TUNE_NUKE_PER_ANTI = 8.f;

const float TUNE_NUKE_VALUE_PER = 12000.f;

const float TUNE_ANTI_COVER = 2500.f;

const float TUNE_NUKE_ASSUME_ANTIS = 1.f;

const float TUNE_NUKE_DEF_BIAS = 2.f;

const float TUNE_NUKE_DEF_MINFWD = 0.05f;

const float TUNE_NUKE_ALLY_MAX = 0.f;

const float TUNE_NUKE_ASSUME_FROM = 30.f;

const float TUNE_NUKE_BASE_VALUE = 30000.f;

const float TUNE_NUKE_EMERGENCY = 5000.f;

const float TUNE_NUKE_MIN_VALUE = 10000.f;

const float TUNE_NUKE_MISSILE_COST = 1500.f;

const float TUNE_NUKE_PAYOFF = 3.f;

const float TUNE_NUKE_REPEAT_DECAY = 0.5f;
const float TUNE_LAG_RECLAIM = 1.f;   // [toggle 0/1] want_reclaim.as: an idle turret's reclaim wait falls with the lag ladder (hz / (1 + gLagSev))
const float TUNE_AIR_FINISH = 1.f;   // [toggle 0/1] nnair.as: the cadence launch waits for the wing that finishes the best cell
const float TUNE_NUKE_BLIND = 1.f;   // [toggle 0/1] nukes.as: no strike on ground believed spent (cost halved per strike since the last look, under apex_nuke_min_value)

const float TUNE_NUKE_RESIGHT_R = 1600.f;

const float TUNE_NUKE_SPREAD = 450.f;

// ---------------------------------------------------------------------------
// Air eco-assassination (manager/air/state.as)
// ---------------------------------------------------------------------------
// [elmos] -- Radius around the enemy centroid sampled for how packed their
//   base is. See docs/tunables.md.
const float TUNE_AIR_CLUSTER_R = 900.f;

// [AA metal soaked per point of bomber health] -- Wing HEALTH is what absorbs
//   AA, so a 16,700 hp Dragon soaks 25x what a 670 hp Thunder does. See docs/tunables.md.
const float TUNE_AIR_AA_SOAK = 0.05f;

// [toggle 0/1] -- The strike sizes against the enemy AA census divided by
//   their base count (mirrored from our own team size): a raid overflies ONE
//   base and static AA cannot concentrate. See docs/tunables.md.
const float TUNE_AIR_AA_SPLIT = 1.f;

// [multiple] -- Expected damage a raid must return against its own metal
//   before it is worth mounting.
const float TUNE_AIR_PAYOFF = 1.f;

// [seconds] -- How long after a strike launches before it is scored. See
//   docs/tunables.md.
const float TUNE_AIR_SETTLE_S = 90.f;

// [weight 0-1] -- How much one scored run moves the running estimate of a
//   bomber type's survival and delivered damage.
const float TUNE_AIR_OBS_W = 0.5f;

// ---------------------------------------------------------------------------
// Commander
// ---------------------------------------------------------------------------
// [toggle 0/1] -- All commander-specific safety rules apply; 0 hands the
//   commander to stock CBuilderManager.
const float TUNE_COMM_RULES = 1.f;

// [fraction 0-1] -- A cautious commander abandons work farther forward than
//   this fraction of the way to the enemy; standing there is the mistake, not
//   the contact after it.
const float TUNE_COMM_FWD_CAP = 0.25f;
const float TUNE_STUCK_SECS = 30.f;   // build task held, still, no progress -> re-elect

// [influence] -- Enemy influence at his tile (or on the ring, while cautious)
//   above which he leaves. See docs/tunables.md.
const float TUNE_COMM_FLEE_INFLUENCE = 0.01f;

// [elmos] -- While cautious he reads the WORST influence on a ring this size
//   around him, not just at his feet.
const float TUNE_COMM_FLEE_RING = 600.f;

// [fraction 0-1] -- Below this health he is steered directly away from the
//   enemy centroid instead of given a retreat task, because the retreat haven
//   can be the ground being overrun.
const float TUNE_COMM_FLEE_HP = 0.85f;

// ---------------------------------------------------------------------------
// Air
// ---------------------------------------------------------------------------
// [metal/s] -- One advanced air plant wanted per this much metal income (the
//   per-def curve still bounds it).
const float TUNE_ADV_AIR_INCOME = 150.f;

// [toggle 0/1] -- Non-lead players hold their aircraft at the plant until the
//   wave releases them together; 0 sends them out as built.
const float TUNE_AIR_HOME_WAVE = 1.f;

// [ratio] -- Enemy AA under this fraction of our own team army counts as
//   DOMINATED: the assassin's absolute AA ceiling waives and a standing abort
//   un-latches, so a beaten enemy's leftover flak cannot veto the one weapon
//   that targets the win condition. See docs/tunables.md.
const float TUNE_AIR_DOMINANCE_AA = 0.15f;

// [ratio] -- Enemy field army under this fraction of ours counts as gone for
//   the dominance waiver.
const float TUNE_AIR_DOMINANCE_ARMY = 0.2f;

// [metal/s] -- Metal income at which the first air plant becomes mandatory for
//   a player who is NOT the air lead (the lead builds at apex_intel_air_income,
//   25). See docs/tunables.md.
const float TUNE_AIR_MANDATORY_INCOME = 200.f;

// [toggle 0/1] -- Obsolete T1 fighters are recycled once T2 fighters produce;
//   0 keeps them.
const float TUNE_AIR_RECYCLE = 1.f;

// [toggle 0/1] -- Idle fighters spread out on patrol stations instead of
//   clumping at the plant; 0 disables stationing.
const float TUNE_AIR_SPREAD = 1.f;

// [elmos] -- A fighter already within this of its station is left alone --
//   re-ordering every pass keeps it permanently in transit.
const float TUNE_AIR_STATION_NEAR = 400.f;

// [metal/s] -- The elected air lead builds its first air plant from this
//   income -- earlier than everyone else, for the team's eyes.
const float TUNE_INTEL_AIR_INCOME = 25.f;

// [count] -- No intercept is launched with fewer fighters than this; a pair
//   feeding into flak is worse than waiting.
const float TUNE_INTERCEPT_MIN_FIGHTERS = 4.f;

// 1 = held fighters guard every scout, radar plane and bomber sent out
//   (enough to match the route's air threat, never none); 0 = they fly alone.
//   See docs/tunables.md.
const float TUNE_AIR_COVER = 1.f;
const float TUNE_AIR_VANGUARD_LATE = 1.f;   // apex-patch (local) 99p: on (was 0).   // [toggle 0/1] wave fighters guard the bombers and break ahead only when the bombers reach the target cell plus its AA reach (his 11-09: fighters sent at launch arrived first and gave the strike away)
// apex-patch (local): [share of the wing's metal] a bomber strike goes, by rule or by the cadence, only when its priced
//   net exceeds this share of the wing's cost, not merely zero. 0 = stock.
const float TUNE_AIR_NET_MARGIN = 0.15f;
// apex-patch (local): [ratio] the escort a bomber wave waits for, and asks the air plant for, times this. 1 = stock.
const float TUNE_ESCORT_MUL = 1.5f;
const float TUNE_AIR_ESCORT_PRICED = 1.f;   // apex-patch (local): on, so bombers wait for an escort sized to the fighters at the target. ACCEPTED: bombers may wait at home longer. Was: [toggle 0/1] a bomber strike counts its escort fighters against the fighters of theirs that reach the cell, and the escort asked of the plant covers those fighters (his 11-09: too few fighters went with the bombers)

// [ratio] -- One-shot bombers (Legion Martyr) get their wanted count scaled by
//   this -- they die on delivery, so a full bomber count overbuys.
const float TUNE_ONESHOT_BOMBER_SCALE = 0.4f;

// ---------------------------------------------------------------------------
// Nukes and superweapons
// ---------------------------------------------------------------------------
// [toggle 0/1] -- The sentinel: the brain checks its own concepts every 45s
//   and logs a verdict per check ("apex: thought <name> CONCERN ...");
//   observer-first, each enforcement earned separately. See docs/tunables.md.
const float TUNE_BRAIN_NUKE = 1.f;

// ---------------------------------------------------------------------------
// Scouting, intel, ghosts
// ---------------------------------------------------------------------------
// [metal] -- Enemy value that must actually be SEEN before the enemy-afloat
//   detector may trust the centroid at all.
const float TUNE_AFLOAT_SEEN = 500.f;

// [ratio] -- Weight of stale (ghost) enemy sightings against fresh ones in the
//   territory model.
const float TUNE_GHOST_WEIGHT = 0.5f;

// [ratio] -- Scout wants multiply by this while the stance reads UNKNOWN --
//   silence is a scouting demand, not safety.
const float TUNE_SCOUT_BLIND_MULT = 2.f;

// [ratio] -- The sanity ceiling: a GENEROUS multiple of the most we ever saw
//   at once, never the estimate itself -- limited sensor coverage...
const float TUNE_SEEN_CAP_MULT = 2.5f;

// [ratio] -- Pre-T2, an unseen enemy is assumed to field at least our own army
//   times this, so opening groups commit at real size instead of trickling.
const float TUNE_UNSEEN_PARITY = 1.2f;

// squad metal value above which it is owed a sensor escort. See docs/tunables.md.
const float TUNE_ESCORT_SQUAD_VALUE = 2000.f;

// ---------------------------------------------------------------------------
// Base layout and placement
// ---------------------------------------------------------------------------
// Against the ring's radius on THIS position's bearing.
const float TUNE_FRONT_BAND = 0.18f;

// [ratio] -- Width of the front band as a fraction of the territory radius
//   (floored at one influence-grid cell). See docs/tunables.md.
const float TUNE_FRONT_BAND_FRAC = 0.35f;

// [elmos] -- Step size of the staging anchor's walk back toward home while the
//   ground ahead is lost.
const float TUNE_LANE_BACK_STEP = 300.f;

// [toggle 0/1] -- THE ANCHOR MUST NOT STAND FORWARD OF OUR OWN GUNS.
const float TUNE_LANE_BEHIND_GUNS = 1.f;

// [fraction 0-1] -- How far from base toward the enemy the army's staging
//   anchor sits; higher stands the army further forward on the map.
const float TUNE_LANE_FORWARD = 0.35f;

// [elmos] -- The front must move this far before the army re-stages with it;
//   below that it is jitter (~two turret ranges).
const float TUNE_LANE_STICKY = 900.f;

// ---------------------------------------------------------------------------
// Diagnostics and switches
// ---------------------------------------------------------------------------
// [frames] -- Ceiling on a memoised proposer answer. Validity is the stamps of
//   its inputs; this bounds only the per-frame prices no stamp can reach.
//   45 = what the clock alone used to be. See docs/tunables.md.
const float TUNE_MEMO_TTL = 300.f;

// [microseconds] -- What one sim frame may spend assembling builder elections.
//   The election is sliced against this between proposers, so it bounds the
//   frame it is checked on. Lower = smaller hitch, slower orders. See docs/tunables.md.
const float TUNE_ELEC_FRAME_US = 8000.f;
const float TUNE_ELEC_AVG_US = 250.f;   // [us, 0 off] the average a frame may spend on builder elections; saved credit still pays a burst up to TUNE_ELEC_FRAME_US (decide.as ElecFrameRoll; 250 = 60% of the 417 us AI budget)
const float TUNE_ELEC_AVG_ADAPT = 1.f;   // [toggle 0/1] the average election budget binds only while the host is short of time (Perf::HostShort: the server lowered the speed, the game is below 1x, or catching up); 0 = always

// [toggle 0/1] -- The perf governor (lag-severity measures and its production
//   cuts) is active; read once at startup. Off by default -- the harness passes
//   apex_perf=1.
const float TUNE_PERF = 0.f;

// [toggle 0/1] -- WHY THE ARMY IS THERE, ON THE MAP: this is the anchor
//   FillFrontPos picks the regroup cluster from, so it is the single most...
const float TUNE_PING = 0.f;

// [toggle 0/1] -- Dump every available def's catalog row at init (one log line
//   per def, parsed by tools/check_catalog.py). See docs/tunables.md.
const float TUNE_CATALOG_DUMP = 0.f;

// [toggle 0/1] -- The `apex: decide` and `apex: exec` lines, one per election
//   and per execution. On: every harness tool parses them. See docs/tunables.md.
const float TUNE_DECIDE_LOG = 1.f;
const float TUNE_NN_RECORD = 0.f;   // [toggle 0/1] the `apex: nn` training record per election; the trainer reads only harness games, so a hosted game can set 0 (nnlog.as NnRecord)
const float TUNE_GIFT_STAKE = 0.f;   // [toggle 0/1] gift.as: a seat asks for gifted army only while its standing economy plus a living commander outweighs the gap it asks to cover (his 10-19)
const float TUNE_LAB_BEST = 0.f;   // [toggle 0/1] production.as: a lab builds its best-priced unit, not a value-weighted draw (his 10-19)
const float TUNE_ANTI_AT_ONCE = 2.f;   // apex-patch (local): was 6. Players landed nukes through single antis (nukepress landed, countNeed=1 against salvos of 3-6), so plan for 2 stopped per anti: about 3x the antis over each target. [count] nukes one anti stops at once (his 10-19: "about 6"); the worst salvo / this = antis a target needs
const float TUNE_LAB_INHERIT = 1.f;   // [toggle 0/1] want_tech.as: the advanced lab's gain is its upgrades at their own prices, its time a horizon share (his 10-19)
const float TUNE_AIR_FEED_CAP = 1.f;   // [toggle 0/1] want_plant.as: a new air plant's production yield is capped at the metal nothing spends while an air plant stands (his 10-19; first or replacement air plant uncapped since his 11-05)
const float TUNE_NANO_UPGRADE = 1.f;   // [toggle 0/1] want_reclaim.as: a patrolling nano turret in reach of a rising mex upgrade guards it (his 10-19)
const float TUNE_DRAW_BEST = 1.f;   // [toggle 0/1] decide.as CategoryDraw: a builder takes its best-priced want, not a category draw (the mex ladder stays)
const float TUNE_CREW_SPLIT = 1.f;   // [toggle 0/1] crew.as: the field crew and the home crew (his 10-01); 0 lets pricing alone send hands out

// [0..2] -- How strongly the value net reweights each builder decision
//   (nnlog.as): an option the net expects to do one spread better gets
//   exp(blend) times its market value. 0 = the net only watches. See docs/how-it-works.md.
const float TUNE_NN_BLEND = 1.f;

// [0..1] -- Chance per AI that it is a DISCOVERY explorer this game: every
//   decision head mixes a uniform share into its odds. See docs/how-it-works.md.
const float TUNE_NN_EXPLORE = 0.f;
const float TUNE_NN_PLAN_EXPLORE = 0.1f;   // [0..1] of explorers, the chance it also leads its team with one drawn strategy until our tier rises
const float TUNE_PLAN_EXPLORE = 0.f;
const float TUNE_NN_EXPLORE_TEAM = -1.f;   // [team] >= 0: that team is the explorer, the other plays normally (watched self-play)
const float TUNE_GUNP_RULE = 1.f;   // [0..4] the forced-gun head's rule value (protect_nn.as); A/B 10-10
const float TUNE_CON_RULE = 2.5f;   // [0.25..8] the constructor head's rule value (econet.as); docs/tunables.md
const float TUNE_TEAM_ARMY_SHARE = 1.f;   // apex-patch (local) 238: on; [toggle 0/1] production.as, openrace.as: in a team game the con-floor yield, WeOutEarnThem, ArmyShortOfFoe and the open race compare this seat's army and income with its share of the answer (AnswerShare) instead of the whole enemy side
const float TUNE_CON_YIELD_K = 0.8f;   // apex-patch (local) 238: [0.2..1.5] production.as: with apex_team_army_share on, the con floor yields to army while ShareOf(ARMY) < TargetShare(ARMY) x this
const float TUNE_PLAN_FORCE = -1.f;   // [plan] >= 0: every team plays that plan (0 NORMAL 1 T3 2 MISSILE 3 ARTY 4 MASS); an A/B instrument
const float TUNE_TEAM_ARMY = 1.f;    // [plan] 0: no team-army operation (A/B instrument for the 10-11 team army)

// [0..2] -- How strongly constructors lean toward what BARb would build in our
//   situation (tools/imitate.py prior, NNI_*): an option of the class BARb
//   favours gets exp(imitate x log-odds) of its value. 0 = off. See docs/how-it-works.md.
const float TUNE_NN_IMITATE = 0.f;

// [toggle 0/1] -- Raiders go where the raid price (military/nnraid.as) says, as a
//   recorded WAIT/GO decision a raid net refines; 0 restores the stock raid
//   pools and the old ask director. A/B switch until judged.
const float TUNE_NNRAID = 1.f;

// Replace with a spot-income binding.
const float TUNE_SPOT_M = 2.0f;

// PLANT_PIPE: the constructor pipeline's return in spot-streams. See docs/tunables.md.
const float TUNE_PLANT_PIPE = 2.0f;

// Income one production line is worth: apexearth 2026-08-23, "below 50 metal
//   per second you don't want multiple T1 labs even of varying types." The
//   marginal plant's gain is zero beyond 1 + income/this -- income-derived,
//   never a count.
const float TUNE_LEARNED_RISK = 1.f;   // [toggle 0/1] a build job's risk is the learned chance its frame dies and its builder is killed (risk.as, tools/risknet.py), replacing the exposure charge, the trip risk and the extractor's job survival (his 11-04)
const float TUNE_SEAT_PLAN = 0.f;   // [toggle 0/1] plan.as: the seat plan steers builders (1) or only logs beside them (0); his 11-05, todo/seat-plan.md
const float TUNE_CON_PRIO = 0.f;   // [toggle 0/1] lift.as: a constructor on a job of a kind over its spend share works at low build priority; his 11-06
const float TUNE_PLANT_FREE = 0.f;   // [toggle 0/1] his 11-03 experiment vs WRDistilled: a second copy of a plant we own is never refused (nanos-first lifted); run with apex_plant_income_per=1 to lift the line count too (want_plant.as CopyWaived)
const float TUNE_PLANT_INCOME_PER = 50.f;

// PIPE_LATENCY_H: the horizon against which a production pipeline's delivery
//   latency discounts (h/(h+latency)) -- the temporal-consistency law applied to
//   plants; what makes mex-solar-lab the emergent opening.
const float TUNE_PIPE_LATENCY_H = 78.1f;

// Discount a tech want's deferred gain by the risk borne over its pipeline.
//   See docs/tunables.md.
const float TUNE_TECH_SURVIVAL = 1.f;

// The same survival discount on the ENERGY want, so a long-payback generator
//   (afus, fusion) is priced on the base it needs to still be standing. See
//   docs/tunables.md.
const float TUNE_ECO_SURVIVAL = 1.f;

// The siege prior: what share of our OWN total economy we assume the enemy has
//   converted into army and may be walking at us right now, seen or not. See
//   docs/tunables.md.
const float TUNE_SIEGE_PRIOR = 1.f;

// ARMY COMPOSITION TARGET, shares of army metal (apexearth 2026-08-24:
//   30/25/25/20; re-ruled 2026-08-29 to 28/20/35/17 -- "build up these guys
//   [snipers/hounds/arty] in unit numbers so our army can grow very powerful",
//   "Rocket bots, artillery. See docs/tunables.md.
const float TUNE_LINE_TANK = 0.28f;

const float TUNE_LINE_MID = 0.20f;

const float TUNE_LINE_REACH = 0.35f;

const float TUNE_LINE_DPS = 0.17f;

// [ratio] -- How hard the enemy's observed STATIC share of fielded metal bends
//   the reach target up (renormalized). See docs/tunables.md.
const float TUNE_LINE_ADAPT = 0.f;

// [guns] -- Light towers a mex earns beyond its first, at the enemy's
//   doorstep (forward fraction 1); linear in between, one at home. See docs/tunables.md.
const float TUNE_MEX_GUARD_FAR = 3.f;

// [forward fraction] -- An IDLE rezzer past this retires to the haven
//   regardless of the threat read (the sensor is the documented liar); working
//   rezzers are untouched.
const float TUNE_REZZER_FWD = 0.25f;

// [elmos] -- Pre-contact consolidation: a DEFEND unit within this of a tracked
//   incoming group compares local ally metal against the pack and falls back to
//   the rally BEFORE contact.
const float TUNE_CONSOLIDATE_R = 2000.f;

// [ratio] -- Local ally metal times this must meet the tracked pack's metal or
//   the defender consolidates; 1 = meet them at even strength or from behind the
//   guns.
const float TUNE_CONSOLIDATE_EDGE = 1.f;

// [0/1] -- A fighter tasked while armed enemies engage where it stands defends that spot
//   until they are gone (C++ MakeTask), and a defender beside our structures does not
//   consolidate away from them.
const float TUNE_BIRTH_DEFEND = 1.f;
const float TUNE_AOE_VS_BLOB = 1.f;   // [toggle 0/1] factory prices ground splash units by the enemy units their shell catches in the ball they bring, and splash demand tracks their clumped army (his 2026-10-15)
const float TUNE_RUSH_AWARE = 1.f;   // [toggle 0/1] the army floor covers the enemy army that can walk in while our next tier is being paid for, and T2/T3 plants, the gantry and long energy builds are priced by the share of that rush we can hold (his 2026-10-15, small maps)
const float TUNE_MAP_SHARE = 1.f;   // [toggle 0/1] while our team holds fewer extractor spots than its seat share of the map: army target x (1 + gap), the leave-home bar and the stance hold lean to attack, raids and the team operation go for their extractors on the ground between, and a free spot's mex is worth (1 + gap) more (his 2026-10-15)
const float TUNE_SMALL_HARD = 1.f;   // [toggle 0/1] where our pathfinder's walk to them is shorter than their time to outbuild our holding army: army floor covers their strength at arrival (seen army, their commanders, their likely extractor income x the walk), fast units priced by the income they can deny, raids and the team operation price their extractors by income denied for the rest of the horizon, the commander's lathe at the lab is army owed and his claims fear their unseen commander; mex pricing untouched (his 2026-10-16)
const float TUNE_DANGER_ASSIST = 0.f;   // [toggle 0/1] while their army breaches us sooner than apex_army_fill_s, the commander and hands near home assist the lab when free metal can feed them (decide.as rush branch; his 11-09: not die from an enemy rush)
const float TUNE_E_HOLD = 0.f;   // [toggle 0/1] a build that deepens the energy stall pays the metal-work it postpones on every job (price.as EHoldM; his 11-09: "if i do this will i have enough energy?")
const float TUNE_PRIO_RANK = 0.f;   // [toggle 0/1] lift.as PrioRankPass: every factory, constructor build and turret ranked by its kind's distance under its spend share (army x danger urgency) then job value; income handed down the list, the rest at low build priority (his 11-09)
const float TUNE_BREACH_PLANT = 0.f;   // [toggle 0/1] army.as BreachPlantMul: while their army breaches us in b s, a new plant or tier-up that takes s s to stand is worth b/(b+s) (want_plant, want_tech; his 11-09 air lab under a ground push)
const float TUNE_PLANT_LEE = 0.f;   // [toggle 0/1] sites.as InteriorSite: a new plant takes the base flank farther from where their army has come in (basedefence.as ApproachPoint, 300 s fade), not the rearward flank by their base bearing (his 11-09)
const float TUNE_DEF_SPREAD = 0.f;   // [toggle 0/1] execute.as DefSpread: a ground gun keeps half its reach from every team tower and tower frame, nearest site that still reaches its post; none, it stays (his 11-09: spread them, close only when out of room)
const float TUNE_MEX_PUSH_REAL = 1.f;   // [toggle 0/1] econet.as EcoMexPush: the expansion head lifts an extractor only by the share of its metal we can spend (MRealizeShare); a spilling bank is not pushed back into extractors (his 11-10 metal maps); metal-field maps only (FieldMexOn)
const float TUNE_PLANT_CHOICE = 1.f;   // [toggle 0/1] want_plant.as PlantChoiceMul: a copy of a plant vs a nano at the standing line, priced by throughput (pad-limited) per cost at today's prices; replaces the nanos-first copy price (his 11-10)
const float TUNE_COM_HOME_ASSIST = 0.f;   // [toggle 0/1] past the first plant the commander's best job farther than 1,400 from home sends him to assist the lab instead (decide.as, comescort; his 11-03 vs WRDistilled)
const float TUNE_TEAM_AIR = 0.f;   // [toggle 0/1] the team leader prices the AIR plan against NORMAL every 30 s (square-law ground fight with and without the hold's army spend, plus one air sortie through the AA we have seen); under AIR every seat builds an air plant, bombers and gunships priced on the team target's shortfall, fighters only against seen fighters, holds them at one rally behind our lines, and all launch together when the gathered wing finishes the target; the scored strikes reprice the plan (his 2026-10-16)
const float TUNE_BUDGET_HOLD = 1.f;   // [toggle 0/1] while army is under its budget share, the orders that skip the budget's draw price -- constructor floors, priced builders at the lab, and the hoisted nano, defence and defence-assist wants -- keep budget mult(row)/mult(army) of their odds or value when their row is over its share (his 2026-10-16, small maps)
const float TUNE_EARLY_BALL = 1.f;   // [toggle 0/1] on short contact (apex_small_hard's k) a fast cheap unit is priced by the enemy metal a ball of them razes before their production answers, the massing pool waits for that ball, units are priced by the ground they watch per metal until income saturates it, scouts stop counting as patrol, and an air scout is priced by the unseen enemy metal its sweep adds (his 2026-10-16)
const float TUNE_OPEN_RACE = 1.f;   // [toggle 0/1] (needs apex_small_hard) each con-floor order races a constructor's income to the horizon against the lab's best fighter's denial of their eco plus the hold it adds against their raiders, both timed from build, walk and feed share; a lab under an energy stall prices every unit by its feed share instead of ordering nothing; the budget hold counts ordered units; fight pools and escorts do not pursue a target fleeing faster than they close; on short contact a con is priced by the open spots it reaches before their cons (spotrace.as), a fighter's strength by the square law, and the team army and raiders contest their extractors, cons and raced spots at each target's local defence (his 2026-10-16)
const float TUNE_ECO_RETURN = 1.f;   // [toggle 0/1] mex, generator, converter and storage priced by metal returned per metal over the horizon at the energy actually available: a converter chews only energy no standing or ordered converter reaches, a generator counts only demand energy would unlock (a metal-bound ask is not energy demand), energy bills at no less than the conversion floor; small_hard's k, the rush floor, the map-share army nudge and the budget's army row scale by the threat arriving (their army on our edge, raids on our economy) or our odds of killing them (2026-10-16, large-map scaling)
const float TUNE_EXPAND_FAR = 1.f;   // [toggle 0/1] (C++ apex_expand_far too) a mex claim is worth its spot's income x P(we hold it) -- P(open) = their arrival over theirs plus ours, 0 under a seen enemy extractor, x (1 - the road's heat share) -- against the walk and the hand; hot spots, hot roads and death walks are priced instead of refused, a dead task's claim frees its spot at once, the extractor def is never held after aborts, a walker lets go only when its road turns riskier than it was priced, a crewless claim is adopted only when it outscores the elected spot, and the DLL walks a mex task through a hot road (2026-10-16, large-map expansion stall)
const float TUNE_COM_FIGHT = 0.f;   // [toggle 0/1] every second each ground squad with an armed enemy in reach (army, commanders, towers that reach where it stands to fight) is fought out on paper, calibrated online by the team's real-over-predicted metal lost and killed: it fights while (loss - kill) is under what falling back abandons (our metal and open spots in the threat's reach, as much as the fight would hold them, plus the walk out and back), a verdict moving only past the measured error band; losing groups fall back onto one point against their largest group; attack groups out of contact walk onto their groups they beat by more than the band; raid packs and split-off packs go only at a size that wins at the target; a commander in our base pulls the base groups onto it when they win together (his 2026-10-16)
const float TUNE_SURF_DPS = 1.f;   // [toggle 0/1] (C++ apex_surf_dps too; needs the rebuilt DLL) every ground-combat valuation reads a unit's damage against the surface alone and every anti-air one its damage against aircraft, instead of the max over both, and the same for reach (land range vs air range), so an anti-air missile is no ground gun (armamph, his 2026-10-16)
const float TUNE_COUNTER_MIX = 0.f;   // [toggle 0/1] each ground army candidate's draw value is multiplied by its square-law fight value per metal against the enemy mobile army we have seen (splash on our clumped units, one-shot units do not engage, outranged units pay the closing time, a slower winner cannot catch), where it outruns a foe it cannot fight it keeps a raid value from their known economy less our raiders, and the army candidates are renormalised so army vs eco is unchanged (his 2026-10-16)
const float TUNE_FOCUS_FIRE = 0.f;   // [toggle 0/1] (C++ apex_focus_fire) a ground group in contact sets its targets together each second: the enemy whose death removes the most of their damage per second of our fire first (towers, commander, splash over our clump), in lethal doses among members in range, units it one-shots on the next; set-target only, nobody is moved; unarmed buildings after every armed enemy in reach; with apex_com_fight a group in contact keeps fighting until the estimate pulls it out (his 2026-10-16)
const float TUNE_AA_THREAT = 1.f;   // [toggle 0/1] anti-air where their air hurts us: places are ground where their armed air was seen over our buildings or killed something of ours; static AA goes to the place where it stops the most of that air's cost at its catalog exchange rate, mobile AA guards the army their air is killing and the lab makes one when that army is short; the AA panic ends only on AA finished or with hands on it; the anti-air budget row is the air share of their force or of our losses over that exchange rate (his 2026-10-16)
const float TUNE_GATHER = 0.f;   // [toggle 0/1] (also C++ apex_gather) raid packs keep the members they launched with: the raiders gathered at home and the pack in the field are priced apart, a GO launches the gathered group whole as a new pack, a pack sent home dissolves into the pools; their army counts at the target if it can arrive while we walk and work there; pools never walk out to a launched squad, an all-raider pool never promotes itself, a goal pack paths around what beats it; every squad's join window shuts when it launches -- attacks, raids, bomber waves, gunship wings, sieges -- and nothing joins it until it is home (his 2026-10-16)
const float TUNE_SAFETY_NET = 1.f;   // [toggle 0/1] (needs the DLL's SetNetMove) safetynet.as: home pools stand on the edge of our ground facing them, and a breach that outweighs what reaches it draws our pools, nearest first
const float TUNE_JOIN_ARRIVE = 0.f;   // [toggle 0/1] one test for every hand sent into work already under way (defence/unlock joins, priced assists and the idle floor, joins onto a big build, the commander rescue, army gifts to an ally, nano lifts): it counts only the seconds the job lands sooner after the hand arrives, given the hands already on it, times the job's worth, less the trip's risk; nothing joins work that finishes before it gets there or a crew already full; a rez bot goes only to a commander nobody is raising that will not rot first; a gift goes as one wave of units that reach the ally before its fight ends (his 2026-10-16)
const float TUNE_LAB_NANO = 1.f;   // [toggle 0/1] a nano turret at a lab is priced by the army metal per second it adds there, bounded by income / labs less the turrets already there (the nanos-first ratio as an output), run at the feed share a stalled economy gives it, instead of by spare metal only (his 2026-10-16)
const float TUNE_UNSTICK = 1.f;  // [toggle 0/1] ordered combat units that do not move are nudged to open ground, pen-tested, their wall self-destructed once the trapped metal's lost service exceeds it; nanos and converters keep ground plants' door lanes and never split open ground (his 2026-10-15)
const float TUNE_AIR_EVERY = 1.f;   // [toggle 0/1] every seat's air plant is priced by what it yields (air constructors' build power and spilled metal, its bombers' and gunships' net against the AA seen, fighters against their air, the look) instead of income bars on one seat; the held wing flies at the best cell the planes at home beat; fighters are bought against the enemy air seen and hunt it as whole flights (his 2026-10-16)
const float TUNE_UNIT_LIFE = 1.f;   // [toggle 0/1] a scout or support plane is worth the work over the life it is expected to have, read from our own losses of that def (the window as the prior life), not the whole window (329 scout planes, ~28 a minute dying, in a 1v1, 2026-10-17)
const float TUNE_NANO_EARLY = 1.f;   // [toggle 0/1] a T2/T3 plant under construction (its frame, or its manned order whose site has not moved) takes the nanos its finished plant would, at its own ground: a gantry's income-derived ring takes the batch, a T2 lab or air plant its floor of 4 (his 2026-10-17: "the nano turrets should get built while the gantry is being built too")
const float TUNE_FLOW_E_BILL = 1.f;   // [toggle 0/1] with metal spilling, a factory order still pays its energy bill out of its gain (the line floor read per E bill), so a near-worthless energy-heavy unit is not built just because the line would idle (2026-10-17: armpeep at gain 0.00 built ~28 a minute)
const float TUNE_T2_ECO = 0.f;   // [toggle 0/1] the next-tier rule also says NOW when the ETA ladder took the plant over the best economy rung (each such election counted at the plant's funded share, NOW at one whole); the super push yielding to upgrades is no longer under it (always on since 11-15) (his 2026-10-17: "focus on getting the fusions and upgrading the mexes")
const float TUNE_INFLIGHT_HOLD = 1.f;   // [toggle 0/1] every build pays for the returns of the projects in progress it holds up, for the share of its metal free flow cannot pay (price.as displacedM; his 2026-10-18: every simultaneous build slows the ones in progress)
const float TUNE_INCOME_ACCEL = 1.f;   // [toggle 0/1] the hold's other half: an extractor, upgrade or converter is credited the share of income it adds times the gain of the projects in flight it speeds up (floor.as IncomeAccelM; his 2026-10-18)
const float TUNE_LAB_ASSIST = 1.f;   // [toggle 0/1] a lab's order is a priced project in flight (the hold charges for delaying it, the income credit counts it) and a guard on the lab is priced by the seconds it brings that order forward (want_assist.as LabAssistGuard; his 2026-10-18)
const float TUNE_SITE_CACHE = 1.f;   // [toggle 0/1] perf: LatheSite and SuperSite answers kept one memo lifetime while our building set holds (sites.as)
const float TUNE_CATCHUP_WALL = 1.f;   // [toggle 0/1] a host running faster than the game's speed is catching up behind the server: the election budget accrues per wall-clock frame, not per frame replayed (perf.as CatchingUp; his 2026-10-19)
const float TUNE_FLUSH_PLACE = 2.f;   // [0/1/2] (C++ apex_flush_place; needs the rebuilt DLL) 1: a farm build takes the nearest free site flush against an edge of one of our buildings before the lattice rings (BuilderTask.cpp; his 2026-10-18: "build up down left right off one of the existing types when you can"); 2 (his 11-22, no off-by-one): only lattice cells, near first, ranked by slivers left then edge shared; an off-lattice fallback that spoils a buildable cell is refused
const float TUNE_STREETS = 2.f;   // [1/2] base/grid.as + C++ (needs the rebuilt DLL): 1 the street grid everywhere forward of the anchor; 2 (his 11-22) a street only forward of one of our ground plants, block-wide on the 12-square block grid
const float TUNE_VALUE_PLOT = 0.f;   // [toggle 0/1] plot.as (his 11-22, "if i remove these 9 con turrets I can fit in one more AFUS here"): a big reactor or converter with a legal site also prices clearing core ground for it -- output started sooner under the build power there plus the loss avoided, against the occupants' output until rebuilt -- and plots the best site whose net is positive
const float TUNE_T3_SINK = 1.f;   // apex-patch (local) 236: on (a finished gantry stood idle at gap0 for 10 min in the 2026-12-22 Tropical 8v8); [toggle 0/1] production.as (his 11-22: "extra income always should be going into more production of T3"): a T3 ground line takes the spare metal flow (gMSpareEma x the fill window) as army gap whether or not the bank is spilling; prodrank src=t3sink
const float TUNE_T1_CUT = 1.f;   // apex-patch (local) 237: on [toggle 0/1] worth.as Outgrown: T1 combat units stop once a T2 lab stands and either the T2 plant has stood for apex_t1_cut_after_s or the identified foe metal above T1 reaches apex_t1_cut_foe, even while the T2 switch is still pending (the T1 lab kept turning out units into T2 fights)
const float TUNE_T1_CUT_AFTER_S = 90.f;   // apex-patch (local) 237: [seconds] how long a T2 land plant must have stood before the T1 combat line is cut
const float TUNE_T1_CUT_FOE = 0.4f;   // apex-patch (local) 237: [0..1] share of identified enemy metal above T1 that cuts the T1 combat line at once
const float TUNE_HOME_RADAR = 1.f;   // [toggle 0/1] protect_senseprice.as (his 11-20: "radar should be up before the commander leaves the home base"): a radar mast offered at home while home is not under our radar, priced at what we own over the fill horizon. Unmeasured; bisected for v0.5.18
const float TUNE_HOIST_WAITS = 1.f;   // [toggle 0/1] a hoist (floor, role, field, defjoin, metalfirst...) waits while the hand is still walking to a live job; the draw and the emergencies still move it (decide.as; his 2026-10-18: cons walk far, work 2 s, walk back)
const float TUNE_UNLOCK_ONCE = 1.f;   // [toggle 0/1] a T2/T3 plant is the metal unlock (metal-first assists, MetalPathStarved) only if its units upgrade extractors and only until such a plant stands -- the extractor rule's sibling (register.as IsMetalUnlock; his 2026-10-18); and the tech market prices the unlock once: a second plant beside a standing or ordered kin gets no unlock value (want_tech.as)
const float TUNE_MEMO_REPRICE = 1.f;   // [toggle 0/1] position-keyed memo answers are shared over a region four cells wide and their walk re-priced per asker (decide.as MemoServe; perf, his scav 8v8 at 3.9x the frame budget)
const float TUNE_REELECT_TTL = 1.f;   // [toggle 0/1] (C++ apex_reelect_ttl; needs the rebuilt DLL) a walking builder re-confirms its job no more often than the prices refresh (apex_memo_ttl), not every 3 s; with an enemy near it keeps 3 s (BuilderTask.cpp Reevaluate; perf)
const float TUNE_ARMY_ONE_CURRENCY = 0.f;   // [toggle 0/1] a factory product's gain is the gap its own cost fills (min(cost, gap)/fill, m/s), not the whole gap's stream: army in the builder market's currency (production.as; his 2026-10-18 balance)
const float TUNE_UNIT_LIMIT = 0.f;   // [toggle 0/1] TEST ONLY: drop a want whose def is at its unit count limit (maxThisUnit, which folds a lobby restriction with behaviour.json's limit) -- for run_match --restrict-mex games; off in play because the JSON caps are BARb's, not ours (2026-10-17)
const float TUNE_HANDS_ONCE = 1.f;   // [toggle 0/1] a plant's build-power half is divided by the finished or manned plants of ANY domain that already make a builder of at least its builder's tier: an advanced air plant beside a T2 lab making T2 cons is bought for its planes, not as second hands (his 2026-10-17)
const float TUNE_COM_AIR = 1.f;   // [toggle 0/1] the commander counts strike air: when what reaches him kills him before our AA at him kills it, he builds an AA tower where he stands if it is up in time and turns it, else he retreats (his 2026-10-17)
const float TUNE_ALLY_AIR = 1.f;   // [toggle 0/1] an ally's interceptors fly to where their air is killing our things, not only to our home: each seat publishes its worst air-damage place (aathreat) beside the air over its home (his 2026-10-17: fighters used to protect allies; their gunships do tons of damage)
const float TUNE_AIR_ANSWER = 1.f;   // [toggle 0/1] fighters are bought against the strike raid that came over our ground (the most seen there at once, or a plane that killed ours, remembered over BLEED_TAU), not only the air in sight this second; an AA def's exchange rate counts the share of their firing positions it reaches (their stand-off reach against its own), what killed us joins the air it is priced against, a loss under standing AA raises that place's air to the cover plus the plane that got through, and a plant whose fighters are owed is not all-quiet (his 2026-10-17: bombed five minutes with no AA; fighters no longer protect allies)
const float TUNE_JAM_SIGHT = 1.f;   // [toggle 0/1] a force we cannot see is suspected where contacts dropped off our radar inside its coverage, where a jammer was seen, and where our things died to a shooter nobody saw; its metal enters the threat, hazard and trip reads, and sight over it (a camera tower at our edge facing it, a scout look) is priced by the loss it threatens (his 2026-10-17: players attack us with jammer-supported armies)
const float TUNE_ORDER_RELEASE = 1.f;   // [toggle 0/1] a build order the market elected someone to that now has no worker and no frame stops counting as coming: the lab, gantry and super lanes ask for its def again, the ask adopts it on the same ground or aborts it and founds afresh, and a lab order on ground the asker cannot work is founded afresh (2026-10-17: a T2 lab order sat five minutes with zero workers after its builder was pulled off)
const float TUNE_LIVE_NOT_BAN = 1.f;   // [toggle 0/1] a site judgement is read live or priced, never held on a clock: a dead tower's site priced by its killers still in reach, a footprint refusal blocks only footprints that hold it, the stuck watch marks only unreachable ground, abort streaks price one site not the def, a dropped mex upgrade lifts when its threat is gone (his 2026-10-16)

// The defaults below reproduce the previous gCombat/costM ranking EXACTLY --
//   dps * sqrt(alpha) * hp / cost is what power^2/cost expands to -- so the
//   first deploy is a no-op and every later setting is a clean A/B against it.
const float TUNE_WORTH_DPS = 1.f;

const float TUNE_WORTH_ALPHA = 0.5f;

const float TUNE_WORTH_HP = 1.f;

const float TUNE_WORTH_RANGE = 0.f;

const float TUNE_WORTH_AOE = 0.f;

// COST IS A CHOICE OF LANCHESTER LAW. See docs/tunables.md.
const float TUNE_WORTH_COST = 1.f;

// 1 = print the exponents and field means once; 2 = also dump the ranked
//   field. See docs/tunables.md.
const float TUNE_WORTH_DIAG = 0.f;

// 1 = a unit type's measured damage-dealt/health record discounts its price
//   (fodder and fighters exempt); 0 = record only. See docs/tunables.md.
const float TUNE_RECORD_BITE = 1.f;

// How hard a def scoring outside its line class's own spread, with no exchange
//   record of its own, is priced back toward that class. 0 = off. See docs/tunables.md.
const float TUNE_EVIDENCE_SHRINK = 0.f;

// What a weapon's reach is worth when it CANNOT hit a moving target -- a slow
//   un-tracked rocket. See docs/tunables.md.
const float TUNE_AIM_MISS = 1.f;

// Judge each class axis against the field MEDIAN rather than its mean. See
//   docs/tunables.md.
const float TUNE_LINE_MEDIAN = 1.f;

// Read the tank and dps axes PER BODY rather than per metal (see LineAbs in
//   market/army.as). See docs/tunables.md.
const float TUNE_LINE_ABS = 1.f;

// Exponent on the range axis of the class argmax. See docs/tunables.md.
const float TUNE_LINE_RANGE_EXP = 1.f;

// How far above the field's REFERENCE an axis must stand for a unit to count
//   as that class rather than as middle.
const float TUNE_LINE_EDGE = 1.15f;

// [0/1] -- 1 = the factory draw runs among the GROUND line class the team owes
//   the most metal to, instead of over every candidate weighted by apex_line_bite.
//   See docs/tunables.md.
const float TUNE_LINE_ALLOC = 0.f;

const float TUNE_LINE_BITE = 1.5f;

// How much ground-covered-per-metal is worth while the fleet is short of the
//   sites it must watch. See docs/tunables.md.
const float TUNE_COVER_WORTH = 1.5f;

// Discount a mex/upgrade's income stream by the share of it we expect to still
//   be collecting over the stake horizon. See docs/tunables.md.
const float TUNE_STREAM_SURVIVAL = 1.f;

// Rent a building pays for standing on DEFENDED ground: covering turrets'
//   metal spread over the area they cover, per cell of footprint. See docs/tunables.md.
const float TUNE_SPACE_RENT = 2.f;

// A gain is credited only for the share of this horizon it will actually be
//   collecting, so a build that delivers nothing for most of it is discounted
//   against the small compounding steps that deliver now. See docs/tunables.md.
const float TUNE_PAYBACK_H = 900.f;

// the option cost of tying capital up in an unfinished frame, as a multiple of
//   (cost x duration / payback horizon). See docs/tunables.md.
const float TUNE_LOCKUP = 0.5f;

// [toggle 0/1] -- the late-start charge (gain x seconds before the asset pays)
//   counts the BUILD as well as the walk. See docs/tunables.md.
const float TUNE_LATE_BUILD = 1.f;

// How much sharper the category draw gets for a COMMITMENT -- added to
//   apex_draw_sharp in proportion to the candidate's cost as a share of what the
//   economy can produce over the payback horizon. See docs/tunables.md.
const float TUNE_COMMIT_SHARP = 12.f;

// elmos one farm row runs before the next stacks behind it. See docs/tunables.md.
const float TUNE_FARM_ROW_W = 320.f;

// Matches the bank clause's horizon in BPGap; 0 disables the term.
const float TUNE_BP_BACKLOG_S = 60.f;

// Offer the spaced front posts (Military::FrontBuildSpots) to the defence
//   auction alongside mexes and big structures. See docs/tunables.md.
const float TUNE_FRONT_LINE = 1.f;

// Measure turret coverage on the ring the enemy can SHOOT FROM (their observed
//   weapon range), taking the weakest bearing, instead of asking only whether a
//   turret reaches the target itself. See docs/tunables.md.
const float TUNE_STANDOFF_COVER = 1.f;

// Let the commander fight while he still outclasses the field. See docs/tunables.md.
const float TUNE_COMM_FIGHT = 1.f;

// TECH_PIPE: discount on a tech plant's unlock demand. See docs/tunables.md.
const float TUNE_TECH_PIPE = 2.0f;

// E_RESPONSE: seconds for the market's own energy supply to answer a scarcity
//   spike (~one solar build); long builds earn the floor, not the spike.
const float TUNE_E_RESPONSE = 45.f;

// E_BILL_SHARE [toggle 0/1] -- WHILE E-STALLED, price a build's ENERGY bill by
//   the share of energy INCOME its own drain eats, instead of by how long the
//   build runs. See docs/tunables.md.
const float TUNE_E_BILL_SHARE = 1.f;

// CHOSEN, not derived. Short on purpose (apexearth: "it pays off eventually
//   and that's fine -- by the time this stuff matters less we're on to fusions
//   and afus"): a long window credits the converter with a payback the economy
//   has already outgrown, which reads back as energy being worth more than it
//   is.
const float TUNE_CONV_HORIZON = 417.1f;

// MODEL (flat until base-crowding senses drive it): what makes dense energy
//   beat a field of solars at equal payback.
const float TUNE_SPACE_M = 1.0f;

// BP_HEADROOM: lathe capacity target as a fraction of income (slightly above 1
//   so the bank drains instead of pooling) -- the closed loop's one constant, a
//   headroom fraction, never a count.
const float TUNE_BP_HEADROOM = 1.0f;

// ASSIST_SHARE: fraction of the standing lathe fleet expected to fold onto a
//   priced build (Requests::Take joins same-def askers).
const float TUNE_ASSIST_SHARE = 0.3f;

// BP_LOOKAHEAD: seconds of income GROWTH folded into the BP target -- the
//   compounding term; a flat economy adds nothing.
const float TUNE_BP_LOOKAHEAD = 60.f;

// FLY_SHORT: an air con's effective travel fraction vs the ground path --
//   straight line, no blockage, no pathfinding.
const float TUNE_FLY_SHORT = 0.6f;

// FARM_BACK: how far behind the base anchor the eco farm is planned, elmos
//   (the axis points at the front, so behind = away from threat/influence).
const float TUNE_FARM_BACK = 500.f;

// E_LOOKAHEAD: seconds of energy-pull GROWTH folded into the scarcity price --
//   anticipation, so the solar starts before the bank empties.
const float TUNE_E_LOOKAHEAD = 30.f;

// E_FEED_BOUND: 1 = the standing fleet's energy ask is bounded by the metal
//   feed that would actually run those hands, the same bound EPrice already
//   puts on the same fleet. 0 = the ask stands at full nominal speed (the
//   behaviour before 2026-09-22). Measured flat and left OFF; see docs/tunables.md.
const float TUNE_E_FEED_BOUND = 0.f;

// E_HEADROOM: energy income target as a multiple of trending pull -- the
//   standing reserve that keeps the bank from ever being raced to zero. See
//   docs/tunables.md.
const float TUNE_E_HEADROOM = 1.75f;   // 1.5 still read 'not that great' in a watched war game

// CON_ESCORT: exposed constructors claim one army guard each (master).
const float TUNE_CON_ESCORT = 1.f;

// STOCK_ARMY: 1 hands every combat unit (ground, air, AA) to stock BARb: its
// DefaultMakeTask and fight code; our army layers stand down. See docs/tunables.md.
const float TUNE_STOCK_ARMY = 1.f;

// OUR_AIR: 1 (with STOCK_ARMY 1) keeps aircraft under our air control; the ground army stays stock. See docs/tunables.md.
const float TUNE_OUR_AIR = 1.f;

// SQUADS: 1 (with STOCK_ARMY 1) hands the ground army to Army/Squad (military/army/). See docs/tunables.md.
const float TUNE_SQUADS = 0.f;


// ESCORT_MAX_COST: only cheap T1 takes escort duty (apexearth) -- a Bull
//   guarding a con is a Bull missing from the line.
const float TUNE_ESCORT_MAX_COST = 120.f;

// ESCORT_SPEED: an escort must CATCH a raider or be a riot unit (apexearth:
//   "we want fast or tough units on escort, rocket bots die in a 1v1 vs a
//   pawn/grunt"). See docs/tunables.md.
const float TUNE_ESCORT_SPEED = 1.f;

// A spot is worth what it RAISES us by, not what it yields (apexearth: "when a
//   mex would double our income it is very important. See docs/tunables.md.
const float TUNE_MEX_GROWTH = 6.f;

// [toggle 0/1] -- Discount a generator by how much better a one any
//   constructor we own could build instead, so a worker restricted to the
//   inferior option prefers to spend its build power on the better one. See
//   docs/tunables.md.

const float TUNE_ENERGY_GROWTH = 10.f;

// [toggle 0/1] DEFAULT OFF -- charge the energy growth premium above on the
//   share of the plan's own horizon a generator would actually be paying over,
//   so a reactor that lands after the target is due stops out-valuing one that
//   lands before it. See docs/tunables.md.
const float TUNE_ENERGY_GROWTH_ARRIVE = 0.f;

// E_REALIZE [toggle 0/1]: the overflow-aware half of the energy market --
//   generation priced by the share of it anything would actually use (real
//   demand at E_HEADROOM plus standing converter capacity), the converter want
//   reading the true remaining waste, and the same eco-compounding premium on
//   both halves of the generator/converter pair. See docs/tunables.md.
const float TUNE_E_REALIZE = 1.f;

// So an overflow makes a generator LOSE to the converter that realizes it, and
//   never makes it unbuildable (apexearth 2026-08-26; his standing ruling is
//   that the generator ladder never pauses on waste). See docs/tunables.md.
const float TUNE_E_WASTE_WORTH = 0.25f;

// M_REALIZE [toggle 0/1]: the metal twin of E_REALIZE -- extraction priced by
//   the share of its metal we could actually spend. DEFAULT OFF: inert where it
//   was measured and its premise is unproven. Also gates the rich seat spending: while the bank
//   overflows, the :losing/:outgrown drops (one tier below the top) and the metal con role stand down; the T1 air mute holds. See docs/tunables.md.
const float TUNE_M_REALIZE = 1.f;

// The unspendable band keeps this share, because demand grows and the spot is
//   still ours when it does -- the same reason E_WASTE_WORTH is not zero.
const float TUNE_M_WASTE_WORTH = 0.3753f;

// Spatial threat prior: 0 at our start box, 1 at theirs. See docs/tunables.md.
const float TUNE_THREAT_GRADIENT = 1.f;

// RANGE_WORTH: standing weight of weapon reach in unit selection (reach = free
//   damage before the answer), on top of the reactive outranging term.
const float TUNE_RANGE_WORTH = 2.f;

// LOS matters beyond the unit: every danger sense we have reads zero while
//   blind, and EnemyArmyCost can read 0 for a whole game.
const float TUNE_SPEED_WORTH = 0.5f;

const float TUNE_LOS_WORTH = 1.f;

// SCREEN_WORTH: the scout/screen axis in production.as -- sight and dash per
//   metal, read INSTEAD OF combat worth when it is the larger of the two, so a
//   unit that is a hopeless soldier can still be a good screen. See docs/tunables.md.
const float TUNE_SCREEN_WORTH = 0.2f;

// [count] -- Standing units of a screen class (power at the Tick floor) a
//   player fields at once; the screen axis stops buying past it. See docs/tunables.md.
const float TUNE_SCREEN_MAX = 5.f;


// ECO_REAR_MARGIN: how much farther from the enemy than the #2 ally the
//   rear-most home must be to count as "obviously" rear (distance ratio).
const float TUNE_ECO_REAR_MARGIN = 1.15f;

// ECO_SAFE_R: front distance beyond which the rear specialist skips ground
//   defense entirely -- past any raid's reach, insurance is dead money.
const float TUNE_ECO_SAFE_R = 2500.f;

// RECLAIM_AGE_S: a con must be at least this old before the surplus reclaimer
//   may eat it -- younger is churn against our own buildtime.
const float TUNE_RECLAIM_AGE_S = 180.f;

// NANO_SINK_BANK: bank fraction of storage above which "not empty on metal"
//   holds and live build sites compete for nano placement by their crew drain.
const float TUNE_NANO_SINK_BANK = 0.1f;

// SQUAD_M: metal value of fielded army that deserves one mobile radar and one
//   mobile jammer in support (apexearth: "support squads which are ~2k metal
//   value or higher").
const float TUNE_SQUAD_M = 2000.f;

// INTEL_RATE: fraction of a squad's value per minute that its radar/jammer
//   pair is worth -- what prices support "just behind T2 cons".
const float TUNE_INTEL_RATE = 0.1f;

// WATER_PCT: minimum real water share of the map before amphib capability is
//   worth anything -- a tiny pond must not price Platypuses (his ~15%).
const float TUNE_WATER_PCT = 15.f;

// WATER_FIRST: MODEL. What land-locked metal is worth ON TOP of its own stream
//   while the water is still uncontested -- the denial half of taking it first
//   ("the earlier you get into the water the more likely you are to own it").
//   See docs/tunables.md.
const float TUNE_WATER_FIRST = 1.0f;

// BIG_E: E/s of generation that makes a def "fusion-tier" -- packs in the deep
//   rear, earns a nano ring (fusion ~1000, afus ~3000; advsol ~75 not).
const float TUNE_BIG_E = 500.f;

// NANO_SINK_M: build cost that makes a live frame a nano-worthy site.
const float TUNE_NANO_SINK_M = 1000.f;

// FUS_BACK: how deep behind the base anchor the first fusion founds.
const float TUNE_FUS_BACK = 700.f;

// USER FIELD-REPORT MULTIPLIERS on computed unit worth (apexearth: the
// stats cannot see projectile speed or accuracy -- "in terms of unit vs
// unit damage, snipers are much better than recluse spiders"). Applied to
// power-per-cost in the army market. Edit freely; 1.0 = trust the stats.
float UnitWorthMod(const string &in name)
{
	if (name == "armsnipe") return 1.6f;   // Sharpshooter: hitscan-grade accuracy
	if (name == "armsptk") return 0.6f;    // Recluse: slow arcing rockets miss
// Thor: behaviour.json's power 0.1 is a THREAT statement ("cause of its
// paralyzer weaponry" -- paralysis doesn't kill), but UnitCore inherits
// it via PowerMod as production worth, so the push experimental priced
// at a tenth of its stats. x10 cancels it to net 1.0: trust the stats.
	if (name == "armthor") return 10.f;
	return 1.f;
}

// WHAT A UNIT IS GOOD FOR when the ground is being lost (apexearth
// 2026-09-16, Cortex losing Supreme Isthmus: "the best thing to do in this
// situation is to make a Behemoth. They're super duper defensive"). Applied
// on top of UnitWorthMod only while Military::LosingGround() or the base is
// contested; 1.0 = no opinion.
float UnitHoldMod(const string &in name)
{
	if (name == "corjugg") return 2.f;     // Behemoth: the answer when losing
	return 1.f;
}
// AA_URGENCY: multiplier on the insurance rate for anti-air. See docs/tunables.md.
const float TUNE_AA_URGENCY = 1.f;

// AA metal we are aiming to have standing per metal of enemy air we have seen
//   (apexearth: "if the enemy rolls up with 100k metal worth of air. See
//   docs/tunables.md.
const float TUNE_AA_COVER_FRAC = 0.5f;

// ECO_AA_MULT: the share of the air census the rear eco specialist answers,
//   relative to an even split. See docs/tunables.md.
const float TUNE_ECO_AA_MULT = 1.5f;

// JOIN_MIN_M: def cost above which a second builder JOINS the standing build
//   instead of opening a parallel copy (fusion-and-up territory).
const float TUNE_JOIN_MIN_M = 354.f;

// ECO_LEASH: work radius of the quiet rear's builders from home -- the safe
//   radius it prices everything else against.
const float TUNE_ECO_LEASH = 2500.f;

// ECO_CON_KEEP: land T1 cons the quiet rear always keeps -- nano turrets and
//   small works still need hands (his floor-of-3 number).
const float TUNE_ECO_CON_KEEP = 3.f;

// T2_CON_BASE / T2_CON_PER_M: how many cons able to build the game's best
//   extractor we always want standing -- BASE plus one per PER_M of metal income
//   (apexearth 2026-08-23: "1 T2 con + 1 per 25 metal . See docs/tunables.md.
const float TUNE_T2_CON_BASE = 1.f;

const float TUNE_T2_CON_PER_M = 31.f;

// [count] -- constructors of ANY TIER the line orders before the draw, the
//   plain "how many hands" floor. See docs/tunables.md.
const float TUNE_CON_BASE = 4.38f;

// [count] -- basic air constructors kept once an air lab stands, one in the
//   queue at a time so the other air keeps coming. See docs/tunables.md.

// [metal/s per extra constructor] --
const float TUNE_CON_PER_M = 44.f;

// LINE_FLOOR: a factory order must be worth at least this fraction of the
//   rolling executed-want value, unless metal is overflowing (idle is free).
const float TUNE_LINE_FLOOR = 0.25f;

// ECO_DANGER_M: enemy cost inside the safe radius that counts as "base close
//   to being under attack" -- two T1 raiders' worth (2 x ~110).
const float TUNE_ECO_DANGER_M = 250.f;
const float TUNE_ECO_DANGER_FORCE = 1.f;   // [toggle 0/1] army.as EcoSeatDangerNear: the strict eco seat stops growing while a force at its base outweighs what answers it, or raid pressure (stance.as, his 11-23 definition); EcoDangerNear and its other users unchanged (arming it for all cost -27% income at 30, 12 8v8 games); 0 = the eco seat keeps the old never-arming test
const float TUNE_NUKE_ALLY_RATIO = 5.f;   // nukes.as AimOffAllies: with allies under the blast, fire only when their kill is at least this many times ours (his 11-24: "fire if it kills far more of theirs"; 5 was the example he picked)

// ECO_REACH_FRAC: the quiet rear claims no spot whose enemy distance is under
//   this fraction of its own -- it expands sideways/back, never forward.
const float TUNE_ECO_REACH_FRAC = 0.7f;

// ECO_ARMY_MIN_M: quiet-rear army floor -- the cheapest gantry-tier assault;
// below it, army money is ladder money.
const float TUNE_ECO_ARMY_MIN_M = 1500.f;

// RECLAIM_AMORT: seconds a one-shot reclaim refund is spread over when it
//   competes with perpetual streams (the market's typical payback scale).
const float TUNE_RECLAIM_AMORT = 300.f;

// [multiplier] -- How much more a reclaim is worth in the hands of a dedicated
//   reclaimer (rezbot: builds nothing, so it has no expansion to be pulled off)
//   than in the hands of a constructor that could be claiming open ground
//   instead. See docs/tunables.md.
const float TUNE_RECLAIM_REZ_BIAS = 3.f;

// [share] -- How much of the metal nothing is spending one build site may
//   claim as nano demand. See docs/tunables.md.
const float TUNE_NANO_SITE_SHARE = 1.f;

// [count] -- Ranked metal spots offered to the engine per election before
//   extraction gives up for that tick. See docs/tunables.md.
const float TUNE_MEX_TRIES = 10.f;

// [multiplier] -- What the ROOM under an obsolete building is worth, as a
//   multiple of (base fill x metal per build cell x the building's own cells).
//   See docs/tunables.md.
const float TUNE_ROOM_WORTH = 1.f;

// MOBILE_BP_EFF: fraction of a mobile builder's workertime that is real
//   lathing rather than transit; nanos and other statics count at 1.0.
const float TUNE_MOBILE_BP_EFF = 0.6f;

// INSURE_RATE: protection value per metal of covered assets, per second -- the
//   one modeled risk quantity for eyes and turrets. See docs/tunables.md.
const float TUNE_INSURE_RATE = 0.0003f;   // was 5e-5: radar lost to marginal solars until assets were huge (watched)

// TARGFAC_WANT: pinpointers wanted across the whole alliance, allies' included (apexearth 2026-08-23: "3 wanted
//   max"; 11-08: "only need 3 total per alliance").
const float TUNE_TARGFAC_WANT = 3.f;

// ---------------------------------------------------------------------------
// Strategic structures -- manager/brain/market/want_super.as
// ---------------------------------------------------------------------------
// SUPER_WANT: master switch for the strategic want (gantry, nuke silo,
//   anti-nuke, long-range gun). See docs/tunables.md.
const float TUNE_SUPER_WANT = 1.f;

// SUPER_PUSH: 1 = an affordable strategic want skips the category lottery
//   rather than taking a proportional share of it. See docs/tunables.md.
const float TUNE_SUPER_PUSH = 1.f;

// SUPER_AFFORD_S [seconds] -- the whole affordability test: the bill (metal
//   plus energy at the conversion floor) must be smaller than what the economy
//   makes in this many seconds. See docs/tunables.md.
const float TUNE_SUPER_AFFORD_S = 60.f;

// SUPER_PER_INCOME [metal/s] -- income per additional anti-nuke; the offensive
//   classes (silo, long-range gun) space at twice this. See docs/tunables.md.
const float TUNE_SUPER_PER_INCOME = 150.f;

// SUPER_SHARE: the slice of total economic power the strategic market may
//   claim as a want's gain. See docs/tunables.md.
const float TUNE_SUPER_SHARE = 0.25f;

// COPY_OVERFLOW_M [metal/s] -- the wealth waiver: overflow above this lifts
//   the plant-copy ban and the one-advanced-plant-at-a-time serialization ("make
//   more nanos around our gantry and if we can't do that then make another
//   gantry"; "multiple adv air are ok if we are crazy wealthy").
const float TUNE_COPY_OVERFLOW_M = 140.f;

// CON_FEED_HEADROOM -- how many hands the production draw may price toward, as
//   a multiple of income/apex_request_drain (the hands income keeps fed). See
//   docs/tunables.md.
const float TUNE_CON_FEED_HEADROOM = 1.847f;

// UNIT_AFFORD_S [seconds of income] -- a mobile unit's bid fades as its cost
//   approaches this much income, dying at the full bill (mass first, T3 from
//   surplus -- the supers' 60s affordability bar applied to units). See docs/tunables.md.
const float TUNE_UNIT_AFFORD_S = 120.f;

// STANDOUT_X [times the field median] -- in a game with changed unit stats, a ground unit this far above the
//   median of dps x hp / cost^2 is the one to mass. See docs/tunables.md.
const float TUNE_STANDOUT_X = 20.f;

// DEF_SETBACK [elmos] -- front defence sites step this far back from the
//   contested edge toward home, so the frame survives building; most tower
//   ranges (430+) still cover the edge it stepped back from.
const float TUNE_DEF_SETBACK = 250.f;

// SCOUT_OVER_S [seconds] -- one idle cheap air scout is sent across the enemy
//   position this often ("I don't see any scouts flying over their base"). See
//   docs/tunables.md.
const float TUNE_SCOUT_OVER_S = 45.f;
// apex-patch (local): [toggle 0/1] scout planes vary their approach -- direct, left/right flank, along the nearer or
//   the far map edge. Watch scouts rotate through them; look scouts take the least-threat one, ties to the least
//   recently flown, skipping the one whose last look died blind. 0 = stock.
const float TUNE_SCOUT_ROUTES = 1.f;
// apex-patch (local): [count] scout planes each seat keeps while their fighters are up (was 1). Every idle one flies
//   each overflight (apex_scout_over_s), so this is roughly how many go out per pass. ACCEPTED: more of them die.
const float TUNE_SCOUT_WATCH_N = 3.f;
// apex-patch (local): [toggle 0/1] every plant that makes scouts keeps one of each tier (T1 look, T2 radar) up,
//   ordered ahead of its ranked queue. 0 = stock.
const float TUNE_SCOUT_FLOOR = 1.f;
// apex-patch (local): [toggle 0/1] T2 radar scouts join the overflight instead of the forward radar post. 0 = stock.
const float TUNE_SCOUT_T2_OVER = 1.f;
// apex-patch (local): [toggle 0/1] an LRPC battery's focus out of sight registers a wanted look. 0 = stock.
const float TUNE_LRPC_LOOK = 1.f;
// apex-patch (local): [toggle 0/1] a commander refuses an abandoned job outside his leash (ComFar) and more than
//   HERE_R from him. 0 = stock.
const float TUNE_COM_ADOPT_LEASH = 1.f;
// apex-patch (local): [toggle 0/1] the bomber wing's need counts only wings we can field within apex_air_finish_s
//   (what we own plus what our air plants build in that time). 0 = stock.
const float TUNE_AIR_REACH = 1.f;
// apex-patch (local): [seconds] the plant time a wing may wait to be built (apex_air_reach).
const float TUNE_AIR_FINISH_S = 240.f;
// apex-patch (local): [toggle 0/1] the nuke volley the anti count answers is the worst one we or a teammate ever
//   took (kept for the game, shared as the team value npsalvo). 0 = stock (recent shots only, our own).
const float TUNE_NUKE_SALVO_KEEP = 1.f;
// apex-patch (local): [missiles] one anti per this many missiles of the volley, rounded down (user, 2026-12-10).
//   0 = stock (ceil of the volley over apex_anti_at_once).
const float TUNE_ANTI_PER_NUKES = 3.f;
// apex-patch (local): [toggle 0/1] an anti-nuke site takes the whole feedable crew while a nuke threat is known.
//   0 = stock.
const float TUNE_ANTI_CREW = 1.f;
// apex-patch (local): [toggle 0/1] once T1 bombers have had no paying run for apex_t2air_block_s, the air mandate
//   asks for the first T2 air plant (and the T1 air plant makes the air con to place it). 0 = stock.
const float TUNE_T2AIR_UNBLOCK = 1.f;
// apex-patch (local): [seconds] how long T1 bombers must have had no paying run before T2 air is owed.
const float TUNE_T2AIR_BLOCK_S = 120.f;
// apex-patch (local): [toggle 0/1] while metal floats, add one land factory at a time halfway to the army front,
//   past the nanos-first copy rule. 0 = stock.
const float TUNE_SPEND_MANDATE = 1.f;
// apex-patch (local): [seconds] how long metal must float before the spend mandate is live.
const float TUNE_SPEND_FLOAT_S = 60.f;
// apex-patch (local) 182: [toggle 0/1] while the spend mandate is live it also offers an air plant (none held, past 10 min) and a further gantry,
//   and sites land labs and gantries on the line from the base to the seat's own front, behind our finished turrets. 0 = as before.
const float TUNE_FWD_PLANT = 1.f;
// apex-patch (local) 181: [share 0..1] once a gantry stands, the share of the land army metal that comes from T3 (the lower land labs may spend
//   (1 - share) / share of what the gantries spend, plus 2,000 metal in hand that halves every 5 min); off while metal overflows. 0 = as before.
const float TUNE_T3_SHARE = 0.75f;
// apex-patch (local) 99m: [toggle 0/1] a raid bomber in the strike cell keeps one eco or production target, and a
//   bomber at home one invader of our or an ally's base, until it dies. 0 = stock.
const float TUNE_BOMB_STICK = 1.f;
// apex-patch (local) 99m: [share] how far from home toward the army front HeavyPatrolPoint lies (110's gun-guard).
const float TUNE_HEAVY_PATROL_FRAC = 0.8f;
// apex-patch (local) 99n: [toggle 0/1] held bombers at Apex's wing bar (DeadlineBombBar) all launch, at the best
//   cell by net, past the price, patch 50's margin and the escort minimum. 0 = stock.
const float TUNE_HOARD_GO = 1.f;
// apex-patch (local) 99n: [s] a destroyed producer's output counts for at least this long in its prize, and
//   factories and nanos count their build power as army. 0 = stock (rebuild time only).
const float TUNE_AIR_IMPACT_S = 180.f;
// apex-patch (local) 99n: [elmos] raid survivors with nothing left in their cell hunt in-sight eco and production
//   buildings within this range, and the run goes on while they do. 0 = stock (cell cleared ends the run).
const float TUNE_BOMB_SEEK_R = 1500.f;
// apex-patch (local) 99o: [toggle 0/1] every other free scout explores the stalest map cell, edges first. 0 = stock.
const float TUNE_SCOUT_EXPLORE = 1.f;
// apex-patch (local) 99o: [elmos] the sight memory's cell size.
const float TUNE_SIGHT_CELL = 1024.f;
// apex-patch (local) 99o: [toggle 0/1] a scout looks at the strike cell; a stale cell holds the launch. 0 = stock.
const float TUNE_STRIKE_LOOK = 1.f;
// apex-patch (local) 99o: [s] a strike cell seen within this long is fresh.
const float TUNE_STRIKE_LOOK_S = 60.f;
// apex-patch (local) 99o: [s] the longest a launch waits for its look.
const float TUNE_STRIKE_LOOK_WAIT_S = 45.f;
// apex-patch (local) 99p: [share] a bomber launch waits until this share of the held bombers' mass is home. 0 = off.
const float TUNE_MUSTER_FRAC = 0.8f;
// apex-patch (local) 99p: [s] the longest a launch waits to muster.
const float TUNE_MUSTER_S = 60.f;
// apex-patch (local) 99p: [toggle 0/1] a run that leaves its cell standing makes the next bar x1.5 (to x4). 0 = stock.
const float TUNE_RAID_GROW = 1.f;
// apex-patch (local) 99p: [toggle 0/1] cells at the edge of their base, and cells the wing can clear, first.
const float TUNE_EDGE_FIRST = 1.f;
// apex-patch (local) 99p: [toggle 0/1] half the fighters at home stay; none fly ahead of under 3 bombers.
const float TUNE_FIGHTER_RESERVE = 1.f;
// apex-patch (local) 99p: [s] after a run, fighters are rebuilt before bombers for at most this long. 0 = off.
const float TUNE_REFIT_S = 180.f;
// apex-patch (local) 99q: [toggle 0/1] mobile anti-nukes ordered when owed and posted. 0 = stock (never built).
const float TUNE_HEAVY_STAND = 1.f;   // apex-patch (local) 99zzzzzzz [toggle 0/1] military/superguard.as HeavyStandMark: every ground armed heavy T3 type (role super, charger, or >= apex_super_cost) gets retreat 0 and the spearhead flag when the first one is tasked, before the stock army takes it; RetreatRefresh leaves them alone
const float TUNE_AN_FRONT = 1.f;   // apex-patch (local) 99zzzzzz [toggle 0/1] military/hooks.as MobAnElect: every land mobile anti-nuke stands behind a ground squad near the front (spread by rank, following it), every anti-nuke ship guards the fleet; 0 = 99q's split
const float TUNE_HEAVY_PATROL_THR = 0.05f;   // apex-patch (local) 102: the heavy patrol stands at the furthest point toward the front (from apex_heavy_patrol_frac, 0.1 steps) whose air threat (CellAA, worst of five reads over 1,400) is at most this, else the least; it moves out only after 20 s clean; < 0 = the fixed point
const float TUNE_BOMB_COMMIT_R = 2400.f;   // apex-patch (local) 102: a raid's wave bomber within this of the strike point is held on a target in the area (straight in); apex_air_cluster_r or less = 99m/101
const float TUNE_BOMB_AREA = 1.f;   // apex-patch (local) 101 [toggle 0/1] air/wave.as BsTick, air/update.as ReArm: a raid bomber holds on anything in the strike area (eco first, then other buildings, then ground and sea units) until it or the area is dead; the run does not end while a raid bomber holds; 0 = 99m/99zz
const float TUNE_BOMB_AREA_IDLE_S = 90.f;   // apex-patch (local) 101: a raid hold keeps the run only while one was taken, re-aimed or killed within this many seconds
const float TUNE_AIR_SOAK = 1.f;   // apex-patch (local) 100 [toggle 0/1] air/wave.as SoakWantN, air/nnair.as NaEval: fighters are held for the bombers held (apex_air_soak_frac of their metal) and bought, whether or not their fighters are seen; half fly with the wave guarding a bomber each, and the raid price splits the AA between bombers and fighters by health; 0 = stock
const float TUNE_AIR_SOAK_FRAC = 0.4f;   // apex-patch (local) 100: fighter metal held per metal of bombers held at home (half flies under apex_fighter_reserve)
const float TUNE_AIR_SOAK_MAX = 60.f;   // apex-patch (local) 100: most fighters held for the soak
// apex-patch (local) 121: [toggle 0/1] military/hooks.as MobAnElect: every land mobile anti-nuke covers its share of
// our sector of the front line from as far back as its radius allows; 0 = 99zzzzzz's squad post
const float TUNE_AN_LINE = 1.f;
// apex-patch (local) 137: land mobile anti-nukes stand behind the army's standing point: [on/off], the setback as
// a share of the interception radius, [elmo] sideways spacing between a bot's anti-nukes
const float TUNE_AN_ARMY = 1.f;
const float TUNE_AN_ARMY_BACK = 0.5f;
const float TUNE_AN_ARMY_SPREAD = 250.f;
// apex-patch (local) 121: [fraction] of the interception radius a line post plans with (a margin for drift)
const float TUNE_AN_LINE_COVER = 0.8f;
// apex-patch (local) 121: [elmos] the least distance a line post stands behind the line
const float TUNE_AN_LINE_MIN_BACK = 400.f;
const float TUNE_AN_FRONT_BACK = 300.f;   // apex-patch (local) 99zzzzzz: elmos a front-posted mobile anti-nuke stands behind its squad's centre, toward home
const float TUNE_MOBILE_AN = 1.f;
// apex-patch (local) 99q: [count] most mobile anti-nukes of a kind owed against nukes (silos + 1 up to this).
const float TUNE_MOBILE_AN_MAX = 6.f;
// apex-patch (local) 106: [s] a mobile anti-nuke trigger (enemy silo seen, nuke landed or intercepted, a silo of ours
// or an ally's) holds this long after it was last true. 0 = a silo in sight now only, as 99q.
const float TUNE_MOBILE_AN_MEM = 600.f;
// apex-patch (local) 219: [toggle 0/1] anti-nukes follow the enemy nuke threat: a silo of ours or an ally's owes no
// mobile anti-nuke, and with no enemy silo seen and no enemy nuke the static count stops at 1 (2 when rich). 0 = as before.
const float TUNE_AN_THREAT_ONLY = 1.f;
// apex-patch (local) 219: [metal/s] smoothed metal income from which a seat with no enemy nuke threat may stand a
// second static anti-nuke (the 400 step of AntiNukeSite's core depth).
const float TUNE_AN_BLIND_RICH = 400.f;
// apex-patch (local) 107: [toggle 0/1] late game, more T2 air constructors (a floor by energy income), every other one
// an expander that takes a safe free metal spot first; a T2 air constructor judges spots as a flyer. 0 = as before.
const float TUNE_AIRCON_EXPAND = 1.f;
const float TUNE_AIRCON_FROM_E = 10000.f;   // 107: [E/s] energy income from which T2 air constructors are owed
const float TUNE_AIRCON_PER_E = 10000.f;   // 107: [E/s] one more owed per this much energy income (2 + income / this)
const float TUNE_AIRCON_MAX = 10.f;   // 107: [count] most T2 air constructors owed
// apex-patch (local) 108: [toggle 0/1] a heavy gun (Pulsar / Bulwark / Bastion) on each bot's front, counted as a team,
// more while the enemy near it outweighs our army there, each screened by light T2 towers. 0 = as before.
const float TUNE_HFRONT = 1.f;
const float TUNE_HFRONT_R = 2000.f;   // 108: [elmos] a bot's front zone around its forward-most wall slot
const float TUNE_HFRONT_MAX = 4.f;   // 108: [count] most heavies in a front zone
// apex-patch (local) 243: [toggle 0/1] enemy T3 seen (Military::FoeT3M() > 0) counts a front as pressed and lifts its heavy cap. 0 = as before.
const float TUNE_T3_HEAVY = 1.f;
const float TUNE_T3_HEAVY_EXTRA = 2.f;   // 243: [count] heavies added to apex_hfront_max while enemy T3 is seen
const float TUNE_HFRONT_SCREEN = 3.f;   // 108: [count] light T2 towers in front of each heavy (0 = none)
const float TUNE_HFRONT_SCREEN_D = 300.f;   // 108: [elmos] how far in front of the heavy the screen stands
// apex-patch (local) 117: [toggle 0/1] no new screen while the screens near the front (standing + ordered, ours and
// allies') reach apex_hfront_screen x the heavies there (98 placed against 13 heavies, 2026-12-11)
const float TUNE_HFRONT_SCREEN_CAP = 1.f;
const float TUNE_HFRONT_SCREEN_FILL = 180.f;   // 117: [elmos] a screen this near a spot fills it (was 120)
// apex-patch (local) 118: [toggle 0/1] a builder on a forced front-tower order (heavyfront, heavyscreen, leaktower)
// keeps it on re-election like a cover gun; only an emergency or a hot site takes it off (124 of 281 unstarted
// front orders were dropped by the next routine election, 2026-12-11)
const float TUNE_FRONT_HOLD = 1.f;
// 118: [toggle 0/1] the heavy slot and screen spot skip a point carrying a fresh no-path / blocked mark for that tower
const float TUNE_FRONT_SKIP_MARK = 1.f;
// apex-patch (local) 120: [toggle 0/1] a forced front tower (heavy, screen, leak tower, commander LLT) is built even
// when priced at 0; v0.5.28's zero-value skip dropped most of them. 0 = the skip applies to them too.
const float TUNE_FRONT_ZERO_KEEP = 1.f;
// apex-patch (local) 108c: [s] a front heavy or screen tower may cost up to this many seconds of our economic power
// (the base-front 10 s refused a 3,000 m Bulwark until 35 min, game of 2026-12-11).
const float TUNE_HFRONT_AFFORD_S = 90.f;
// apex-patch (local) 119: [n] finished light T2 screens in front of a front heavy's slot before the heavy is ordered;
// the third follows the heavy (117). 0 = 108's order: the heavy first.
const float TUNE_HFRONT_PRESCREEN = 2.f;
// apex-patch (local) 119: [s] a pinned heavy slot waits at most this long for its screens, then the heavy goes anyway
const float TUNE_HFRONT_PRESCREEN_WAIT = 360.f;
// apex-patch (local) 108d: [s] while pressed, the affordable horizon (metal and energy) for a front heavy or screen.
// The 108c banked-energy share is gone: storage of 4,000-12,000 could never hold a quarter of a Pulsar's or a
// Bastion's energy (18,500 / 14,500; game of 2026-12-11); energy INCOME over the horizon must cover the cost instead.
const float TUNE_HFRONT_AFFORD_PRESSED_S = 180.f;
// apex-patch (local) 108f: no super (LRPC and the like) for a hand that could build an owed heavy at a pressed front
const float TUNE_HFRONT_SUPER_WAIT = 1.f;
// apex-patch (local) 208: the hold lets go while this bot's metal storage is at least this full (0 = never on float)
const float TUNE_HFRONT_SUPER_FLOAT = 0.5f;
// apex-patch (local) 208: the hold lets go for this long after standing this long with no new heavy (0 = no limit)
const float TUNE_HFRONT_SUPER_MAX_S = 180.f;
// apex-patch (local) 113: bombers pause while the front is pressed (and apex_bomb_pause_hold_s after); Dragon and
// Tyrannus are kept. The commander's early tower facing the enemy, and his front fight for the opening.
const float TUNE_BOMB_PAUSE = 1.f;
const float TUNE_BOMB_PAUSE_HOLD_S = 60.f;
const float TUNE_COM_LLT = 1.f;
// apex-patch (local) 122: [count] eco buildings (extractor, energy, geo, converter) the commander executes before its LLT
const float TUNE_COM_LLT_ECO = 6.f;
// apex-patch (local) 125: [on/off] the record prices damage per metal; [x their best] T3 strength floor; [s] forget
const float TUNE_RECORD_PER_METAL = 1.f;
const float TUNE_T3_MATCH = 1.f;
const float TUNE_T3_MATCH_FORGET_S = 600.f;
// apex-patch (local) 123: Supreme Isthmus sea seats: [on/off], [elmos] spawn-to-seat match radius, [count] shore turrets
const float TUNE_ISTH_SEA = 1.f;
const float TUNE_ISTH_SEAT_R = 400.f;
const float TUNE_ISTH_NANO = 2.f;
// apex-patch (local) 134: a sea seat's first yard waits for its base (start metal, a land lab, no energy stall) or
// this many seconds, and the metal counted is every spot within ISTH_BASE_R of home
const float TUNE_ISTH_GO_S = 360.f;
const float TUNE_ISTH_BASE_R = 1000.f;
// apex-patch (local) 141: [s] an Isthmus sea seat starts no T2/T3 plant before its first yard is ordered, for at
// most this long from the start (0 off)
const float TUNE_ISTH_T2_HOLD_S = 600.f;
// apex-patch (local) 126: Isthmus island outposts: [on/off], [count] armed ships before the constructor ship,
// [s] rest after 3 failed tries, [metal] enemy armed value near an island that skips it
const float TUNE_ISTH_ISLE = 1.f;
const float TUNE_ISTH_ISLE_SHIPS = 3.f;
const float TUNE_ISTH_ISLE_REST_S = 120.f;
const float TUNE_ISTH_ISLE_THREAT = 300.f;
// apex-patch (local) 127: Isthmus hover raids: [on/off], [count] smallest pack, [x] pack metal over the defence,
// [share] of the launch count below which it falls back, [s] a stuck target's ban
const float TUNE_ISTH_HOVER = 1.f;
const float TUNE_ISTH_HOVER_MIN = 4.f;
const float TUNE_ISTH_HOVER_MARGIN = 1.5f;
const float TUNE_ISTH_HOVER_KEEP = 0.5f;
const float TUNE_ISTH_HOVER_BAN_S = 300.f;
// apex-patch (local) 130: Isthmus air seats 14/15 strike the enemy islands: [on/off], [x] island value, [elmo] island radius
const float TUNE_ISTH_AIR = 1.f;
const float TUNE_ISTH_AIR_MUL = 3.f;
const float TUNE_ISTH_AIR_R = 300.f;
// apex-patch (local) 131: sightings count at the share that became losses ([on/off], [floor]); each T2+ gun
// within a T2+ site's reach multiplies its value by apex_t2_spread (1 = off)
const float TUNE_DEF_SIGHT_SHARE = 1.f;
const float TUNE_DEF_SIGHT_FLOOR = 0.25f;
const float TUNE_T2_SPREAD = 0.5f;
// apex-patch (local) 132: Isthmus land seats 11/7/10/6 build a yard at their partner sea seat's spot: [on/off],
// [s] from when, [s] rest between tries
const float TUNE_ISTH_JOIN = 1.f;
const float TUNE_ISTH_JOIN_S = 1200.f;
const float TUNE_ISTH_JOIN_REST_S = 180.f;
// apex-patch (local) 198: Isthmus sea seats' beach defences: [on/off; 0 = as before, the water gun against hovers on every map too],
// [elmo] site search radius round a point, [s] a point rests after 3 losses in 5 min or 4 orders that raised nothing,
// [s] the longest walk of a hand to a point
const float TUNE_ISTH_BEACH = 1.f;
const float TUNE_ISTH_BEACH_R = 400.f;
const float TUNE_ISTH_BEACH_REST_S = 180.f;
const float TUNE_ISTH_BEACH_WALK_S = 90.f;
const float TUNE_COM_FRONT = 1.f;
const float TUNE_COM_FRONT_S = 600.f;
const float TUNE_COM_FRONT_R = 3000.f;
const float TUNE_COM_FRONT_HP_OUT = 0.5f;
const float TUNE_COM_FRONT_HP_BACK = 0.9f;
const float TUNE_COM_FRONT_MANY = 5.f;      // light enemies within 600 of him: too many, home
const float TUNE_COM_FRONT_ENGAGE = 900.f;  // a light enemy this close turns his work into a fight
// apex-patch (local) 114: each seat holds the front nearest its own base (the team choke only where it lies ahead of
// that seat, within apex_lane_choke_r); seats within apex_lane_merge_r of a lower seat's lane stand on it. A group at a
// front is drawn to a raid only when the raid is massive: >= apex_raid_massive_m metal and > apex_raid_massive_x times
// what fights there already (Market::CoverAt).
const float TUNE_LANE_OWN = 1.f;
const float TUNE_LANE_MERGE_R = 1500.f;
const float TUNE_LANE_CHOKE_R = 3500.f;
const float TUNE_RAID_MASSIVE_M = 3000.f;
const float TUNE_RAID_MASSIVE_X = 2.f;
// apex-patch (local) 109: [toggle 0/1] the commander cloaks, walks up to an enemy T3 unit near him and D-guns it; from
// one in water he steps away. 0 = as before.
const float TUNE_COM_HUNT = 1.f;
const float TUNE_COM_HUNT_R = 2.f;   // 109: [x D-gun range] how near a T3 unit must be to start
const float TUNE_COM_HUNT_E = 1000.f;   // 109: [E] stored energy kept above the D-gun's cost, for the cloak
const float TUNE_COM_HUNT_HP = 0.4f;   // 109: [share] his least health to start a hunt
// apex-patch (local) 110: [toggle 0/1] a strike aircraft near a big invader in our or an ally's base is held on it, in a
// wave or a muster too (a Tyrannus flew past a Sol Invictus in an ally's base, 2026-12-11). 0 = as before.
const float TUNE_BOMB_DIVERT = 1.f;
const float TUNE_BOMB_DIVERT_M = 1500.f;   // 110: [metal] least cost of an invader worth a divert
const float TUNE_BOMB_DIVERT_R = 2500.f;   // 110: [elmos] how near the aircraft the invader must be
// apex-patch (local) 110: [toggle 0/1] gunships waiting for a GO wait behind our front, not at home, and go for a big
// enemy ground unit near our base, an Apex ally's base or our front (25 Wasps idle at home, 2026-12-11). 0 = as before.
const float TUNE_GUN_GUARD = 1.f;
const float TUNE_GUN_GUARD_R = 2500.f;   // 110: [elmos] how near a base or our front a big enemy unit must be
const float TUNE_GUN_GUARD_M = 1500.f;   // 110: [metal] least cost of a big enemy unit (or tier 3)
// apex-patch (local) 111: [toggle 0/1] a tower stronger than an LLT (light T2, else the T1 heavy) where enemy ground
// units have killed our buildings lately on our side, while that spot is short of towers. 0 = as before.
const float TUNE_LEAKT = 1.f;
const float TUNE_LEAKT_M = 300.f;   // 111: [metal] least of our buildings killed near a spot in the leak window
const float TUNE_LEAKT_COVER = 2.f;   // 111: [x lost] tower metal near the spot that counts as covered
const float TUNE_LEAKT_MAX = 3.f;   // 111: [count] most leak towers at one spot
const float TUNE_LEAKT_FWD = 0.6f;   // 111: [share] how far toward the enemy a spot outside the base may lie
const float TUNE_AIRCON_SAFE_THR = 0.05f;   // 107: most threat to the flyer at a spot it may take
// apex-patch (local) 138: [count] naval anti-nukes owed on a nuke threat; they guard the fleet.
const float TUNE_MOBILE_AN_NAVY_MAX = 2.f;
// apex-patch (local) 138: [ships] one more naval anti-nuke, kept at our yards, per this many of our T2+ warships alive,
//   while metal and energy are not short. 0 = none.
const float TUNE_MOBILE_AN_NAVY_PER_T2 = 5.f;
// apex-patch (local) 99r: [toggle 0/1] super guns aim themselves and are fed and sited (below). 0 = stock.
const float TUNE_SUPER_GUN_AUTO = 1.f;
// apex-patch (local) 99r: [metal] an LRPC costing at least this is a super gun (Ragnarok 70k; a Bertha a few k).
const float TUNE_SUPER_GUN_M = 20000.f;
const float TUNE_SUPER_GUN_EVERY = 5.f;   // [count] apex-patch (local) 178: the team's every this many-th long-range cannon is a super one, built by one elected seat (0 = bought on price by any seat, as before)
const float TUNE_PLAIN_GUN_DUE = 1.f;   // [toggle 0/1] apex-patch (local) 266: the team's next plain long-range cannon is due as soon as none is rising, built by the elected seat whatever its price, and every plain cannon frame gets 203's crew (0 = 178 and 203 as before)
const float TUNE_DUE_GUN_PB_KEEP = 1.f;   // [toggle 0/1] apex-patch (local) 276: the due cannon of the elected seat is not dropped by the production pick (0 = 266 as before)
const float TUNE_SUPER_GUN_PAY_S = 300.f;   // [s] apex-patch (local) 178: a seat may build a super cannon when this much of its income, its bank and teammates' surplus cover it
const float TUNE_BIG_GUNS = 1.f;   // [toggle 0/1] apex-patch (local) 203: cannon sites inside the forward limit and tried for the builder, no zero-want skip for the super cannon's order, a banned site after a dead super order, a crew for the team's rising super cannon, dead orders released (0 = 178, 99r and 99v as before)
const float TUNE_BIG_GUN_CREW = 3.f;   // [count] apex-patch (local) 203: hands of one seat on the team's rising super cannon at most, its own builder included
const float TUNE_BIG_GUN_CREW_TEAM = 12.f;   // [count] apex-patch (local) 203: hands on it over the whole team at most
const float TUNE_EMP_GROUPS = 1.f;   // [toggle 0/1] apex-patch (local) 205: strong turret groups are found, Paralyzers (and Catalyst, Perdition) are ordered where they reach one from outside its range and are crewed and retried like 203's cannons, and a finished Paralyzer fires for the heavies a script steers (0 = as before 205)
const float TUNE_EMP_GROUP_M = 3000.f;   // [metal] apex-patch (local) 205: a turret group this costly is strong and needs a launcher
const float TUNE_EMP_GROUP2_M = 8000.f;   // [metal] apex-patch (local) 205: a group this costly needs two launchers
const float TUNE_EMP_RISING = 2.f;   // [count] apex-patch (local) 205: launchers ordered or rising over the whole team at most (one per seat)
const float TUNE_EMP_CREW = 3.f;   // [count] apex-patch (local) 205: hands of one seat on the team's rising launcher at most, its own builder included (the team's: the same)
const float TUNE_T1_HEAVY_LATE = 1.f;   // [toggle 0/1] apex-patch (local) 207: a T1 builder starts no Gauntlet or Agitator while this bot has a finished T2 builder (0 = as before 207)
const float TUNE_T1_HEAVY_M = 1000.f;   // [metal] apex-patch (local) 207: a T1 tower this costly or more is refused to T1 builders once the bot has a T2 builder
// apex-patch (local) 99r: [share] a super gun's site is at most this far from home toward the enemy (0-1).
const float TUNE_SUPER_GUN_FWD = 0.45f;
// apex-patch (local) 99r: [share] starved share of the last minute at which the guns ask for energy and storage.
const float TUNE_GUN_STARVE = 0.25f;
// apex-patch (local) 99r: [share] of the guns' full fire rate asked of the energy economy while starved.
const float TUNE_GUN_FIRE_SHARE = 1.f;
// apex-patch (local) 99r: [E] energy per shot and [E/s] at full rate, from this game version's unit files
// (override per def with apex_gun_shot_e_<name>, apex_gun_rate_e_<name>). apex-patch (local) 233: Starfall's salvo draws 360,000 E at
// once (energypershot, 63 shots per 14 s reload); its charger weapon is 0 E and no game gadget charges the gun. With apex_gun_store_early 0 its shot stays 0, as 99r left it.
const float TUNE_GUN_SHOT_E_ARMVULC = 15000.f;
const float TUNE_GUN_SHOT_E_CORBUZZ = 18000.f;
const float TUNE_GUN_SHOT_E_LEGSTARFALL = 360000.f;
const float TUNE_GUN_SHOT_E_OTHER = 20000.f;
const float TUNE_GUN_RATE_E_ARMVULC = 25000.f;
const float TUNE_GUN_RATE_E_CORBUZZ = 24000.f;
const float TUNE_GUN_RATE_E_LEGSTARFALL = 25714.f;
const float TUNE_GUN_RATE_E_OTHER = 25000.f;
// apex-patch (local) 233: [toggle 0/1] a seat that has a super cannon ordered, framed or standing wants energy storage of its largest shot x 1.2, from the order on, not held while metal is short and without the starve test or the converter-level division; 0 = 99r as installed
const float TUNE_GUN_STORE_EARLY = 1.f;
// apex-patch (local) 244: [toggle 0/1] with apex_gun_store_early on, a seat's gun-store target follows its super cannon's frame: the largest shot x 1.2 / converter level x min(1, build progress + lead) (a finished gun: 1; an order with no frame: 0), bought as T2 energy stores hoisted ahead of other builds like the converter floor; 0 = 233 as installed
const float TUNE_GUN_STORE_TRACK = 1.f;
// apex-patch (local) 244: [share of the shot bank] added to the frame's build progress when the gun-store target is read (one T2 store is about 7% of a Starfall's bank)
const float TUNE_GUN_STORE_LEAD = 0.1f;
// apex-patch (local) 99t: [silos] past this many team silos (ours + allies'), bombers hunt enemy anti-nukes.
const float TUNE_ANTI_HUNT_SILOS = 10.f;
// apex-patch (local) 99t: [x cost] an enemy anti-nuke's bomber value while hunting.
const float TUNE_ANTI_HUNT_MUL = 5.f;
// apex-patch (local) 99t: [toggle 0/1] enemy anti-nukes counted in script (all defs, mobile too, dead skipped). 0 = engine.
const float TUNE_ANTI_COUNT_SCRIPT = 1.f;
// apex-patch (local) 99t: [s] a dead enemy anti-nuke's ground stays a gap this long.
const float TUNE_ANTI_GAP_S = 180.f;
// apex-patch (local) 99t: [x score] a nuke target in a gap.
const float TUNE_ANTI_GAP_MUL = 100.f;
// apex-patch (local) 99u: [toggle 0/1] while wasting on a water map, the owed shipyard (T1, then T2) before any other plant.
const float TUNE_YARD_FIRST = 1.f;
// apex-patch (local) 99u: [s] owed this long with nothing started, other plants go ahead.
const float TUNE_YARD_FIRST_S = 300.f;
// apex-patch (local) 112: contest the sea -- once the enemy has a yard (or apex_sea_ships warships), each seat with a
// reachable shore within apex_sea_shore_r of home owes its own T1 yard, up to the enemy's yard count; a give-up
// re-arms after apex_sea_retry_s; a sunk yard is rebuilt without waiting for a water gun when no enemy is near.
const float TUNE_SEA_CONTEST = 1.f;
const float TUNE_SEA_SHIPS = 3.f;
const float TUNE_SEA_SHORE_R = 2500.f;
const float TUNE_SEA_RETRY_S = 300.f;
// apex-patch (local) 99v: [orders] LRPC orders at one site (a minute apart) with no gun standing there that ban it.
const float TUNE_LRPC_SITE_FAILS = 2.f;
// apex-patch (local) 99v: [s] how long such a site stays banned. 0 = no bans.
const float TUNE_LRPC_BAN_S = 600.f;
// apex-patch (local) 99v: [x] a T3 unit's metal in the LRPC army term.
const float TUNE_LRPC_T3_MUL = 2.f;
// apex-patch (local) 99v: [share] of the enemy ground army in reach each new LRPC is worth.
const float TUNE_LRPC_ARMY_SHARE = 0.25f;
// apex-patch (local) 99v: [min] the LRPC ramp starts here...
const float TUNE_LRPC_RAMP_FROM = 20.f;
// apex-patch (local) 99v: [min] ...and adds 1x per this many minutes. 0 = no ramp.
const float TUNE_LRPC_RAMP_MIN = 30.f;
// apex-patch (local) 99v: [x] the most the LRPC ramp reaches (review: unbounded it outbids every other want late).
const float TUNE_LRPC_RAMP_MAX = 3.f;
// apex-patch (local) 99v: [guns] no LRPC want at this many owned.
const float TUNE_LRPC_CAP = 24.f;
// apex-patch (local) 99v: [min] new LRPC sites start stepping forward here...
const float TUNE_LRPC_FWD_FROM = 30.f;
// apex-patch (local) 99v: [min] ...reaching apex_lrpc_fwd_max here.
const float TUNE_LRPC_FWD_FULL = 90.f;
// apex-patch (local) 99v: [fraction] the most forward an LRPC site steps (0.5 = the middle). 0 = off.
const float TUNE_LRPC_FWD_MAX = 0.4f;
// apex-patch (local) 99v: [toggle 0/1] the LRPC director shoots enemy T3 units anywhere in reach.
const float TUNE_LRPC_T3_ANY = 1.f;
// apex-patch (local) 99w: [toggle 0/1] while land mobile anti-nukes are owed and no plant of ours makes one, that
//   plant is owed: other plants wait for it.
const float TUNE_AN_PLANT = 1.f;
// apex-patch (local) 99w: [s] the owed anti-nuke plant is released after this long owed with nothing started.
const float TUNE_AN_PLANT_S = 300.f;
// apex-patch (local) 99w: [gain] an owed plant (99u yard, 99w anti-nuke plant) is worth at least this.
const float TUNE_OWED_PLANT_GAIN = 1.f;
// apex-patch (local) 99w: [toggle 0/1] a lab owing both anti-air and a mobile anti-nuke alternates them.
const float TUNE_AN_AA_TURNS = 1.f;
// apex-patch (local) 99y: [toggle 0/1] the anti-nuke plant chain: the constructor that can build it, else the plant
//   that makes that constructor. 0 = 99w only.
const float TUNE_AN_CHAIN = 1.f;
// apex-patch (local) 99y: [s] an owed anti-nuke plant no able builder has asked for this long gets a new constructor.
const float TUNE_AN_ASK_S = 60.f;
// apex-patch (local) 99y: [count] constructors ordered for the chain per owed episode.
const float TUNE_AN_CON_MAX = 2.f;
// apex-patch (local) 186: [toggle 0/1] the team keeps every bot supplied with mobile anti-nukes: a bot with the plant builds a spare
//   and gives it to a teammate in debt that has none; the own plant is asked for only when nobody can supply. 0 = as before.
const float TUNE_AN_SUPPLY = 1.f;
// apex-patch (local) 186: [s] a bot that lost a mobile anti-nuke asks the team for none this long (a falling base is no place to send them).
const float TUNE_AN_SUPPLY_CALM_S = 120.f;
// apex-patch (local) 186: [s] after giving up, the owed anti-nuke plant rests this long and is asked for again.
const float TUNE_AN_RETRY_S = 120.f;
// apex-patch (local) 186: [s] one gift per this long to the same bot (its published debt needs the time to fall).
const float TUNE_AN_SUPPLY_GIVE_S = 30.f;
// apex-patch (local) 186: [s] a spare ordered and not finished after this long is released.
const float TUNE_AN_SUPPLY_WAIT_S = 360.f;
// apex-patch (local) 186: [s] a bot whose debt has not fallen for this long asks for its own plant again, whatever the team can supply.
const float TUNE_AN_SUPPLY_LATE_S = 480.f;
// apex-patch (local) 186: [s] a finished spare with no taker stays on offer this long, then is kept.
const float TUNE_AN_SUPPLY_OFFER_S = 120.f;
// apex-patch (local) 186: [s] after a gift, the receiver's published debt is checked this long later.
const float TUNE_AN_SUPPLY_CHK_S = 45.f;
// apex-patch (local) 186: [s] a receiver whose debt did not fall after a gift is not supplied this long.
const float TUNE_AN_SUPPLY_BAD_S = 600.f;
// apex-patch (local) 186: [count] at most this many gifts to one bot within apex_an_supply_cap_s.
const float TUNE_AN_SUPPLY_CAP_N = 2.f;
// apex-patch (local) 186: [s] the window of the cap above.
const float TUNE_AN_SUPPLY_CAP_S = 600.f;
// apex-patch (local) 186: [s] a spare ordered and not seen in production after this long is released.
const float TUNE_AN_SUPPLY_SEEN_S = 60.f;
// apex-patch (local) 186: [s] a claim on a bot with no order after this long is let go (and not made again for as long).
const float TUNE_AN_SUPPLY_CLAIM_S = 90.f;
// apex-patch (local): [toggle 0/1] a commander retreating because he is past his leash at T2 walks home
// (Builder::gHomePos), not to the safe point, unless home is more threatened for him than where he stands.  // 99z
const float TUNE_COM_FAR_HOME = 1.f;
// apex-patch (local) 99zz: [toggle 0/1] a raid bomber ranks targets by value cut by distance and route air threat.
const float TUNE_BOMB_NEAR = 1.f;
// apex-patch (local) 99zz: [elmos] the distance at which a target counts half its value.
const float TUNE_BOMB_NEAR_D = 250.f;   // 99zzzz: was 400 (33 picks averaged 834 away)
// apex-patch (local) 99zz: [0-1] how much of its value the most AA-covered route loses.
const float TUNE_BOMB_AA_W = 0.75f;
// apex-patch (local) 99zz review: [threat] the route threat the AA cut is measured against at least (trace is not AA).
const float TUNE_BOMB_AA_FLOOR = 1.f;
// apex-patch (local) 99zzz: [toggle 0/1] scout sortie slots rotate across sorties; shell looks take the edge farthest
// from their army.
const float TUNE_SCOUT_ROTATE = 1.f;
// apex-patch (local) 99zzzz: [toggle 0/1] a raid bomber's candidates include eco buildings in sight within
// apex_bomb_seek_r of him.
const float TUNE_BOMB_SIGHT = 1.f;
// apex-patch (local) 99zz: [count] the richest candidates scored per pick (bounds the threat reads).
const float TUNE_BOMB_NEAR_N = 16.f;
const float TUNE_NUKE_VOLLEY = 1.f;   // apex-patch (local) 185 [toggle 0/1] air/volley.as: a fifth of the Armada's advanced bombers are Liches that fly with the wing; a wave of enough of them stages outside fixed anti-air and opens with a volley; 0 = solo Liche runs (atomic.as)
const float TUNE_NUKE_SHARE = 0.2f;   // apex-patch (local) 185: the share of the team's Liches plus Phoenixes (standing and on order) that are Liches
const float TUNE_NUKE_PER = 3.f;   // apex-patch (local) 185 [count]: at most this many Liches on one target in the first volley
const float TUNE_NUKE_MIN_N = 3.f;   // apex-patch (local) 185 [count]: Liches in a launched wave that make it stage and volley
const float TUNE_NUKE_AA_PAD = 400.f;   // apex-patch (local) 185: elmos beyond a known fixed anti-air gun's range that the staging line keeps
const float TUNE_NUKE_GAP = 350.f;   // apex-patch (local) 185: elmos between two Liches' places on the staging line
const float TUNE_NUKE_STAGE_S = 25.f;   // apex-patch (local) 185: seconds on the line at most
const float TUNE_NUKE_ARRIVE_R = 400.f;   // apex-patch (local) 185: a staged plane is there within this of its place
const float TUNE_NUKE_ARRIVE_F = 0.8f;   // apex-patch (local) 185: the volley starts when this share of the staged planes is there
const float TUNE_NUKE_REACH = 2400.f;   // apex-patch (local) 185: the volley's targets are enemy buildings within this of the strike point
const float TUNE_NUKE_SPLASH = 250.f;   // apex-patch (local) 185: a building this near a target already taken is skipped (the blast takes it)
const float TUNE_NUKE_MIN_M = 300.f;   // apex-patch (local) 185: metal a building must cost to be a volley target
const float TUNE_NUKE_LIFE_S = 40.f;   // apex-patch (local) 185: seconds a Liche stays on its volley target at most
const float TUNE_NUKE_PHX_S = 2.f;   // apex-patch (local) 185: seconds after the volley that the other planes leave the line
const float TUNE_NUKE_PAY_S = 240.f;   // apex-patch (local) 185: a seat buys a Liche only if its metal income pays the Liche in this many seconds
const float TUNE_NUKE_STAGE_MAX_S = 90.f;   // apex-patch (local) 185: the whole staging, flight to the line included, ends by this many seconds
const float TUNE_NUKE_RANK_D = 200.f;   // apex-patch (local) 185: depth each launching seat's line is set back from the one before it
const float TUNE_NUKE_PLANE_GAP = 150.f;   // apex-patch (local) 185: spacing of the non-Liche planes behind the Liche line, and between ranks
const float TUNE_RAID_FLY = 1.f;   // apex-patch (local) 187 [toggle 0/1] air/raidfly.as: the script flies a launched wave itself (every bomber taken at the launch, one place each), the first one under fire commits it, a raid bomber keeps its target until it is dead, a run ends on time and is scored on the bombers that arrived; 0 = exactly as before 187
const float TUNE_RAID_MUL_MAX = 2.f;   // apex-patch (local) 187: the most the go-anyway bar is multiplied by after raids that arrived and did not clear their cell (was 4)
const float TUNE_RAID_LATE_S = 240.f;   // apex-patch (local) 187: a run ends this many seconds after its launch (the volley's go with 185) when no bomber has arrived
const float TUNE_FLEET = 1.f;   // apex-patch (local) 189 [toggle 0/1] military/fleet.as, fleetbomb.as: each bot takes its armed ships and subs in its sea, counts them with its allies' in the same sea against the enemy's there, defends before the yards, attacks at 1.0 for 10 s and goes back under 0.8, and shells the land once the sea is won; 0 = exactly as before 189
const float TUNE_FLEET_REZ = 1.f;   // apex-patch (local) 189 [toggle 0/1] military/fleetrez.as: the resurrection boats of a bot with a fleet raise or eat the wrecks around the fleet and repair its ships, and production keeps 2 (+1 per 10 ships, 6 at most) once it has 5 warships; 0 = the boats work as before 189
const float TUNE_RAID_GHOST_S = 20.f;   // apex-patch (local) 187: seconds a raid bomber may stand over a remembered target it cannot see before the target counts as dead
const float TUNE_RAID_PICK_R = 1500.f;   // apex-patch (local) 187: a raid bomber whose target died picks the next one within this of itself first
const float TUNE_RAID_TIE = 0.25f;   // apex-patch (local) 187: targets within this share of the best value are tied; the one ahead and nearest wins
const float TUNE_RAID_PLACE = 150.f;   // apex-patch (local) 187: spacing of the places a launched wave flies to
const float TUNE_RAID_RESEND_S = 5.f;   // apex-patch (local) 187: seconds a flying raid bomber may stand with no order before it gets one again
const float TUNE_RAID_CAP_S = 360.f;   // apex-patch (local) 187: a flown raid ends this long after its launch at the latest, and so does a bomber's hold on a standing target
const float TUNE_HEAVY_WING = 1.f;   // apex-patch (local) 199 [toggle 0/1] air/heavywing.as: every Tyrannus and Dragon leaves its task and is flown by the script as one wing: it stands at the front with our army, attacks any enemy ground army round our home, front or an ally's home with no strength test, and raids the building cluster the NaEval race says it wins (the bots' wings together when this one is the largest); a raid committed near its target never turns back; 0 = exactly as before 199
const float TUNE_HEAVY_WING_HP = 0.5f;   // apex-patch (local) 199: a plane of the heavy wing under this share of its health flies back to the repair spot (not in a committed raid); 0 = none retreats
const float TUNE_HEAVY_WING_BACK = 0.8f;   // apex-patch (local) 199: ...and rejoins the wing above this
const float TUNE_HEAVY_WING_LEASH = 700.f;   // apex-patch (local) 199: a plane standing with the army is ordered again only when it is farther than this from its place
const float TUNE_HEAVY_WING_FRONT_R = 1500.f;   // apex-patch (local) 199: the bot's main ground group counts as at the front within this of the army's front
const float TUNE_HVY_TURN = 1.f;   // apex-patch (local) 206 [toggle 0/1] air/heavywing.as: the heavy wing turns back (and avoids the place for a while) when the planes waiting, or fighting at our front or an ally's home, would die within apex_hvy_turn_ttd seconds at their loss rate of the last 6 s; 0 = exactly as 199
const float TUNE_HVY_TURN_TTD = 20.f;   // apex-patch (local) 206: seconds the group's remaining health may last at its loss rate before it turns back
const float TUNE_HVY_HOT_S = 180.f;   // apex-patch (local) 206: seconds a place where the wing turned back stays marked hot
const float TUNE_HVY_HOT_R = 1200.f;   // apex-patch (local) 206: radius of a hot mark
const float TUNE_FTR_SPARE = 1.f;   // apex-patch (local) 188 [toggle 0/1] air/spare.as: in a quiet sky (no armed enemy plane seen by any seat for apex_ftr_quiet_s) the fighters but the home guard fly with the raids (own wave, or an ally's), draw the anti-air fire, and no fighter is bought past the guard plus the soak; 0 = exactly as before 188
const float TUNE_FTR_QUIET_MIN = 20.f;   // apex-patch (local) 188: minutes of play before the sky can be quiet
const float TUNE_FTR_QUIET_S = 300.f;   // apex-patch (local) 188: seconds with no armed enemy plane seen (in sight or on radar, identified) by any seat before the sky is quiet
const float TUNE_FTR_SEEN_S = 600.f;   // apex-patch (local) 188: seconds (at most 600) of enemy planes seen that the home guard is sized on (the square-law count)
const float TUNE_FTR_GUARD_MIN = 8.f;   // apex-patch (local) 188: the home guard's floor, in fighters per seat
const float TUNE_FTR_GUARD_MUL = 2.f;   // apex-patch (local) 188: the home guard is this many times the fighters that beat the enemy planes seen
const float TUNE_FTR_JOIN_MIN = 10.f;   // apex-patch (local) 188: bombers an ally's raid needs before spare fighters join it
const float TUNE_FTR_STALE_S = 10.f;   // apex-patch (local) 188: seconds an ally's published raid is believed without a renewal (at least 12 s per Perf::Stretch, the air update's slowest cadence)

// RE-ARMED 2026-08-31 on his ask, with the mechanism replaced. See docs/tunables.md.
const float TUNE_ECO_ROLE = 1.f;

// [toggle 0/1] -- The eco seat is elected once and keeps the role until its heartbeat stops (his
//   10-15: "just have 1 eco"). See docs/tunables.md.
const float TUNE_ECO_LATCH = 1.f;

// [toggle 0/1] -- Team games (3+ of our seats): one seat, elected once, takes its advanced lab
//   at the normal time and hands out advanced constructors in proportion to the allies'
//   uncovered upgrade hands; the others price their own first advanced lab down by the share
//   of those hands the handouts cover. His 10-15. See docs/tunables.md.
const float TUNE_TEAM_TECH = 1.f;
const float TUNE_TEAM_GANTRY_MIN = 5.f;   // apex-patch (local) 133: the fewest seats for the team gantry (was 6; a five-bot team never elected a host)
const float TUNE_GANTRY_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 140: hold second advanced plants, LRPCs, silos and insurance anti-nukes while the team gantry is affordable and unordered; the host pushes it
const float TUNE_GANTRY_FIRST_MAX_S = 40.f;   // apex-patch (local) 140; 263: 40 (was 240): seconds before an unmet gantry-first hold lapses (until the host changes). ACCEPTED (263): non-host seats may open their own gantry 40 s after the host is ready (OwnT3Open reads this too)
const float TUNE_TG_RICH_MARGIN = 0.25f;   // apex-patch (local) 140: how much richer an eligible seat must be to take the team gantry host role
const float TUNE_GANT_SITE = 1.f;   // [toggle 0/1] apex-patch (local) 142: a gantry is sited no further toward the enemy than its builder's own base
const float TUNE_GANT_ALLY_SG = 1.f;   // [toggle 0/1] apex-patch (local) 209: a teammate's finished gantry lets this seat elect a super gun (0 = its own only)
const float TUNE_GANT_RETRY_S = 60.f;   // apex-patch (local) 209: a dead gantry order is tried again within this many seconds (0 = no retry)
const float TUNE_GANT_SITE_MUL = 2.f;   // apex-patch (local) 209: a gantry's site rings reach this many times the base radius (1 = as before)
const float TUNE_GANT_GUARD = 1.f;   // [toggle 0/1] apex-patch (local) 142: the host guards its rising gantry with part of its army and up to apex_gant_guard_towers towers
const float TUNE_GANT_GUARD_MIN = 4.f;   // apex-patch (local) 142: the fewest units posted at the rising gantry
const float TUNE_GANT_GUARD_SHARE = 0.5f;   // apex-patch (local) 142: the share of the host's ground army posted at it
const float TUNE_GANT_GUARD_TOWERS = 2.f;   // apex-patch (local) 142: towers put up within 400 of the rising gantry
const float TUNE_GANT_CREW_R = 4000.f;   // apex-patch (local) 142: a seat whose home is this near the host's rising gantry sends constructors to it
const float TUNE_GANT_CREW_N = 2.f;   // apex-patch (local) 142: constructors our seats have on one ally gantry at most (0 off)
const float TUNE_GANT_COM_R = 2500.f;   // apex-patch (local) 142: the host's commander helps its gantry within this reach (0 off)
const float TUNE_GANT_HOME = 1.f;   // [toggle 0/1] apex-patch (local) 240: a gantry site stands no further forward than the builder's home fraction + apex_gant_home_fwd (0 = the anchor's limit alone)
const float TUNE_GANT_HOME_FWD = 0.05f;   // apex-patch (local) 240: forward fraction a gantry site may stand beyond the builder's home
const float TUNE_NANO_WAVE = 4.f;   // apex-patch (local) 143: construction-turret sites rising at once per seat (0 = today's rule)
const float TUNE_NANO_WAVE_WASTE = 8.f;   // apex-patch (local) 143: the same while metal is wasting
const float TUNE_BANK_FLOOR = 0.10f;   // apex-patch (local) 144: the bank above this share of storage is spare metal (0 = today's 80% rule)
const float TUNE_BANK_SPEND_S = 60.f;   // apex-patch (local) 144: the spare bank is spent over this many seconds
const float TUNE_MSTORE_S = 30.f;   // apex-patch (local) 144: T1 metal storage is built while storage holds under this many seconds of income (0 off)
const float TUNE_STOR_UP_N = 3.f;   // apex-patch (local) 144: completed T1 storages of a kind before its T2 storage is offered (0 off)
const float TUNE_SEA_CON_T1 = 2.f;   // apex-patch (local) 145: T1 sea constructors each yard keeps (0 turns the sea constructors and their area work off)
const float TUNE_SEA_CON_T2 = 2.f;   // apex-patch (local) 145: T2 sea constructors each T2 yard keeps
const float TUNE_YARD_FLOOR_T1 = 9.f;   // apex-patch (local) 145: construction turrets a T1 yard wants (0 = stock floor)
const float TUNE_YARD_FLOOR_T2 = 18.f;   // apex-patch (local) 145: a T2 yard's turrets when the seat has no gantry to copy
const float TUNE_SEA_AREA = 1200.f;   // apex-patch (local) 145: sea constructors' eco and defence work stays this near their yard
const float TUNE_SEA_T2YARD_MAX = 3.f;   // apex-patch (local) 145: T2 yards the seat grows to while the bank is rich
const float TUNE_ELEC_AVG_MUL = 4.f;   // apex-patch (local) 180: the average election budget grows by 1 + queued builders / 8, up to this times (1 = as before)
const float TUNE_WAIT_JOB_S = 10.f;   // [s, 0 off] apex-patch (local) 180: a builder queued this long takes the better of its nearest metal spot and extractor upgrade; idle constructors are counted without the queued ones
const float TUNE_CON_MIN_PER = 100.f;   // [metal income, 0 off] apex-patch (local) 180: each seat keeps 3 + income / this land constructors, and as many air ones, at most 10 of each
const float TUNE_YARD_RING = 1.f;   // [toggle 0/1] apex-patch (local) 183: a yard's missing construction turrets are asked by the sea builders who can fill them, and hoisted like a land plant's floor (0 = as before)
const float TUNE_NANO_BARE_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 235: a plant with no construction turret in reach gets one before any other plant's, is not refused it for a forecast energy shortfall (no stall), and an outpost's turret stands at its bare plant (0 = as before)
const float TUNE_PLANT_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 252: a seat that had a plant and now has none that makes a hand able to build a construction turret, and none in flight, orders one first, above every other hoist (0 = as before)
const float TUNE_NANO_HANDS_MIN = 2.f;   // [count, 0 off] apex-patch (local) 252: each seat keeps this many mobile non-commander units whose build list holds a construction turret; below it a standing plant that can build one orders one, a floor apart from 180's
const float TUNE_T3_MIX_N = 12.f;   // apex-patch (local) 146: the last this many judged T3 orders are the mix ring
const float TUNE_T3_MIX_LIGHT = 0.34f;   // apex-patch (local) 146: the share of a seat's T3 orders that may be lighter than 125's match (0 = 125 exactly)
const float TUNE_T3_MIX_LIGHT_WASTE = 0.5f;   // apex-patch (local) 146: the same share while the bank is rich
const float TUNE_CONV_FLOOR = 1.f;   // [toggle 0/1] apex-patch (local) 147: converters are a floor want while the energy bank averages above the conversion slider (0 = today's pricing)
const float TUNE_CONV_FLOOR_BAND = 0.03f;   // apex-patch (local) 147: the bank must average this share of storage above the slider to switch the floor on (it switches off at the slider)
const float TUNE_CONV_FLOOR_INFLIGHT = 2.f;   // apex-patch (local) 147: converters of one tier in flight at most while the floor is on
const float TUNE_REACTOR_FLOOR = 1.f;   // [toggle 0/1] apex-patch (local) 239: from apex_reactor_from_m metal income a seat that can build a land reactor gets one as a floor want, one at a time, and no advanced solar is started while it builds (0 = today's ladder)
const float TUNE_REACTOR_FROM_M = 25.f;   // apex-patch (local) 239: metal income per second from which the reactor floor is offered
const float TUNE_AFUS_FROM_M = 60.f;   // apex-patch (local) 239: metal income per second from which the reactor floor picks the largest reactor once one stands (before: the cheapest)
const float TUNE_CONV_FLOOR_WALK_S = 40.f;   // apex-patch (local) 147: the floor want is not offered to a constructor farther than this many seconds' walk from its site
const float TUNE_RICH_LINES = 1.f;   // [toggle 0/1] apex-patch (local) 148: while the bank is rich each working plant counts its share of the spare bank as army demand, and a T3 plant never idles (0 = off)
const float TUNE_SEA_T2 = 1.f;   // [toggle 0/1] apex-patch (local) 149: every sea seat gets a T2 yard once it has a T2 plant, its T2 sea constructors upgrade naval eco, and no T1 naval converter or tidal is eaten before its T2 kind stands (0 = off)
const float TUNE_E_SURPLUS_SENT = 1.f;   // [toggle 0/1] apex-patch (local) 155: the surplus converters are sized by counts the energy sent to allies as well as the excess (0 = off)
const float TUNE_CONV_SERIAL = 1.f;   // [toggle 0/1] apex-patch (local) 155: while metal is short at most one converter per tier is ordered or framed at a time (0 = off)
const float TUNE_E_HOLD_UNCONV = 1.f;   // [toggle 0/1] apex-patch (local) 155: no new energy while metal is short and unconverted energy stands above one converter (0 = off)
const float TUNE_CONV_T2_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 156: once a T2 constructor can raise a T2 converter the floor gives T1 hands none and prices a T2 per E/s (0 = off)
const float TUNE_CONV_FLOOR_T2_INFLIGHT = 4.f;   // apex-patch (local) 156: advanced converters in flight at most per seat while the floor is on and T2 comes first
const float TUNE_CONV_REPLACE = 1.f;   // [toggle 0/1] apex-patch (local) 156: a T1 converter is eaten above the slider once standing T2 converters cover it (0 = off)
const float TUNE_PLOT_PROTECT = 1.f;   // [toggle 0/1] apex-patch (local) 156: a plot clears only T1 energy, T1 converters, spare T1 metal storage and walls, and a crowded plot grows the base (0 = off)
const float TUNE_ESTORE_FLOOR = 1.f;   // [toggle 0/1] apex-patch (local) 157: from apex_estore_floor_s a seat with no energy storage gets one T1 energy storage, ahead of 147's floor (0 = off)
const float TUNE_ESTORE_FLOOR_S = 180.f;   // apex-patch (local) 157: seconds into the game from which the energy storage is wanted
const float TUNE_CONV_SLIDER = 1.f;   // [toggle 0/1] apex-patch (local) 164: converters are built while the bank EMA stands above the conversion slider or energy is shipped, sized by one gap (0 = as before)
const float TUNE_CONV_SLIDER_FROM_S = 180.f;   // apex-patch (local) 164 review: game seconds before slider-short can be true
const float TUNE_CONV_SLIDER_MARGIN = 0.03f;   // apex-patch (local) 164: the bank fraction above the slider that reads short
const float TUNE_SEA_YARD_REACH = 1.f;   // [toggle 0/1] apex-patch (local) 163: a wet yard is worked only by a hand that can reach it, the site moves shoreward for a land asker, and the sea seat tries its second spot (0 = as before)
const float TUNE_SEA_YARD_RETRY_S = 180.f;   // apex-patch (local) 163: seconds the sea seat waits after both spots failed twice before it starts again at the first
const float TUNE_ESTORE_SCALE_S = 720.f;   // apex-patch (local) 162: game seconds before storage scaling starts, and only with a finished T2 lab or gantry (0 = as 157, scaling from the first store)
const float TUNE_ESTORE_SECS = 3.f;   // apex-patch (local) 195 (was 157's 15): seconds of energy income the seat's energy storage keeps (user, 2026-12-20: "lower it to 3 for now")
const float TUNE_MSTORE_HOLD = 1.f;   // [toggle 0/1] apex-patch (local) 157: no new T1 metal storage while the seat has no energy storage standing or while metal is short (0 = off)
const float TUNE_CONV_GAP_CAP = 1.f;   // [toggle 0/1] apex-patch (local) 158: while metal is short the converters in flight per tier are sized to the gap, and T1 hands help on a big one (0 = 155 and 156 as they were)
const float TUNE_CONV_T1_RELIEF_N = 2.f;   // apex-patch (local) 158: T1 hands may build converters while the gap is the T2 in flight plus this many advanced converters
const float TUNE_RAID_POSTS = 1.f;   // [toggle 0/1] apex-patch (local) 159: after apex_raidmem_from_s, raided sectors get towers on the base rim facing them (0 = off)
const float TUNE_RAIDMEM_FROM_S = 600.f;   // apex-patch (local) 159: game seconds from which losses to an enemy are booked to a sector
const float TUNE_RAIDMEM_HALF_S = 900.f;   // apex-patch (local) 159: half-life of a sector's lost metal
const float TUNE_RAIDMEM_V2 = 1.f;   // [toggle 0/1] apex-patch (local) 166: raid posts stand at the loss-weighted raid centre pulled back, are ordered only once the sector is quiet and safe, and air kills book as air (0 = 159's rim post and old booking)
const float TUNE_RAIDMEM_PULLBACK = 400.f;   // apex-patch (local) 166: the raid centre is pulled this far toward the base anchor (and held inside BaseR)
const float TUNE_RAIDMEM_QUIET_S = 45.f;   // apex-patch (local) 166: seconds since the sector's last loss before a post is ordered
const float TUNE_RAIDMEM_HELPERS = 4.f;   // apex-patch (local) 166: extra builders a raid-post tower takes (con-help and crew)
const float TUNE_RAIDMEM_AIR_SEEN_R = 1500.f;   // apex-patch (local) 166: a loss books as air when enemy aircraft were seen within this of it
const float TUNE_RAIDMEM_AIR_SEEN_S = 10.f;   // apex-patch (local) 166: ...in the last this many seconds
const float TUNE_AIR_PLAN_T1_MAX = 1.f;   // apex-patch (local) 167: T1 air labs the AIR plan owes at most (3 = the net's whole count, as before); the rest of the net's count goes to T2 labs
const float TUNE_COM_HUNT_GRACE = 3.f;   // apex-patch (local) 168: whole seconds the commander's hunt keeps on a target it cannot see before it ends (1 = the old behaviour)
const float TUNE_COM_HUNT_HOLD = 1.f;   // apex-patch (local) 170: a hunting commander takes no job and no hurt retreat, and gets the D-gun action the idle task lacks (0 = the old behaviour)
const float TUNE_RAID_SQUAD = 1.f;   // [toggle 0/1] apex-patch (local) 171: a raid is answered by single new units near our bases, counted across the team; whole groups go only at a massive one (0 = every seat sends whole groups, as before)
const float TUNE_HOLD_PUSH = 1.f;   // [toggle 0/1] apex-patch (local) 172: one team decision on our army against their estimated one: hold before the forward turrets, or push together; army spending first while behind or pushing (0 = the edge posts and stock attack groups, as before)
const float TUNE_HOLD_PUSH_ARMY = 1.25f;   // apex-patch (local) 172: the army row's planned weight while pushing
const float TUNE_HOLD_PUSH_REZ = 1.5f;   // apex-patch (local) 172: rez bots wanted in a push, times those owned when it began
const float TUNE_HOLD_LANE_R = 3500.f;   // [elmos] apex-patch (local) 179: a bot whose own lane is no real front holds a teammate's only within this of its base (0 = any distance and no wait before a change, as in 172)
const float TUNE_FRONT_ALARM = 1.f;   // [toggle 0/1] apex-patch (local) 191: the hold-or-push rule counts only the bots' own finished armies, and an enemy army at a hold point stronger than ours there ends a push and calls the main groups and raid squads near it (0 = as in 172; needs apex_hold_push)
const float TUNE_LOCAL_PUSH = 1.f;   // [toggle 0/1] apex-patch (local) 204: the hold points of the bots form fronts; a front whose army is clearly stronger than the enemy's before it attacks its own target, the other seats within reach joining; an alarm at one front no longer holds the others (0 = 172's one team decision and 191's one alarm exactly; needs apex_hold_push and apex_front_alarm)
const float TUNE_LOCAL_PUSH_AT = 1.f;   // apex-patch (local) 204: a front's army over the enemy's there, from which it attacks; 211: 1.0 (207: 1.5), so a quiet front with a target in reach attacks (with apex_local_push_back 1.0, apex_local_push_rest_s 30, apex_hold_push_back 0.8, apex_local_join_r 4500 this is 207's rule)
const float TUNE_LOCAL_PUSH_BACK = 0.7f;   // apex-patch (local) 211: a front's attack ends when its army over the enemy's there stays under this for 5 s (207: 1.0)
const float TUNE_LOCAL_PUSH_REST_S = 60.f;   // [seconds] apex-patch (local) 211: a front that turned back for being weaker rests this long before it attacks again (207: 30; other ends rest 30)
const float TUNE_HOLD_PUSH_BACK = 0.7f;   // apex-patch (local) 211: the team push ends when the army over the enemy's stays under this (207: 0.8)
const float TUNE_HOLD_PUSH_REST_S = 60.f;   // [seconds] apex-patch (local) 211: after the team push turned back for being weaker, no new push for this long (0 = none, as in 207)
const float TUNE_RALLY_LATE = 1.f;   // [toggle 0/1] apex-patch (local) 241: on (Apex's own groups average 1-2 units against the enemy's 6-11, each late group walking alone); holdpush.as HopOrders: on GO a group that is not yet sent and is more than HOP_NEAR from the nearest group already sent walks to it first, when the sent groups hold HOP_JOIN_M or more and the ground connects; within HOP_NEAR of it the group is sent with it (0 = a late group goes by the old join rule)
const float TUNE_RALLY_LATE_S = 90.f;   // [seconds] apex-patch (local) 241: a late group rallies on the sent groups only this long after the push's GO began; after that it goes by the old join rule (0 = no rally window)
const float TUNE_LOCAL_JOIN_R = 7000.f;   // [elmos] apex-patch (local) 211: a holding seat joins the attacking front with the best target within this of its hold point (207: 4500, the nearest)
const float TUNE_ALARM_MAX_S = 120.f;   // [seconds] apex-patch (local) 212: an alarm a seat asks lasts at most this long, then it ends and that seat cannot ask again for apex_alarm_rest_s (0 = no limit, as in 207)
const float TUNE_ALARM_REST_S = 60.f;   // [seconds] apex-patch (local) 212: a seat whose alarm timed out cannot ask again for this long
const float TUNE_ALARM_SHARE = 0.5f;   // apex-patch (local) 212: of the seats that would answer one alarm at most this share (rounded up, the nearest first) answer (1 = all, as in 207)
const float TUNE_ALARM_PER_FRONT = 1.f;   // [toggle 0/1] apex-patch (local) 213: one alarm clock per front: the age counts from the earliest ask start among the front's seats, and at apex_alarm_max_s every seat of the front ends and rests (0 = each seat on its own clock, as in 212)
const float TUNE_ALARM_SURGE = 2.f;   // [ratio] apex-patch (local) 213: in a front's rest a seat may ask when the enemy seen at its hold point is this many times what it saw when the rest began (0 = never in a rest)
const float TUNE_FLOAT_AGGR = 1.f;   // [toggle 0/1] apex-patch (local) 214: a seat that throws metal away (bank at apex_float_on of storage for apex_float_on_s) makes every plant produce, cycles its T1 land / sea / hover plants and sends the units out, and the team pushes earlier while it floats (0 = 213 exactly)
const float TUNE_FLOAT_ON = 0.9f;   // [share of storage] apex-patch (local) 214: the metal bank at or over this share, held apex_float_on_s, starts floating
const float TUNE_FLOAT_ON_S = 30.f;   // [seconds] apex-patch (local) 214: the bank must stay over apex_float_on this long
const float TUNE_FLOAT_FROM_S = 120.f;   // [seconds] apex-patch (local) 214: no floating before this game time (the start bank is full and not thrown away)
const float TUNE_FLOAT_OFF = 0.5f;   // [share of storage] apex-patch (local) 214: floating ends when the metal bank is under this share
const float TUNE_FLOAT_TEAM = 0.8f;   // [share of storage] apex-patch (local) 214: the team floats when the mean metal bank share of its fresh seats is at least this (it ends 0.1 under)
const float TUNE_FLOAT_PUSH_AT = 0.8f;   // [ratio] apex-patch (local) 214: while the team floats the push (and a front's attack) starts at this ratio of ours over theirs (1.0 otherwise)
const float TUNE_FLOAT_PUSH_BACK = 0.5f;   // [ratio] apex-patch (local) 214: while the team floats the push (and a front's attack) turns back under this ratio (apex_hold_push_back and apex_local_push_back otherwise)
const float TUNE_HOVER_RAID = 1.f;   // [toggle 0/1] apex-patch (local) 214: a seat that owns a hover plant holds its armed hovers at a rally and raids with packs on any map (127's table stays on Supreme Isthmus at its seats; 0 = 127 only)
const float TUNE_HOVER_RAID_MIN = 4.f;   // [units] apex-patch (local) 214: the smallest hover pack that launches (half of it, at least 2, while the seat floats)
const float TUNE_HOVER_RAID_MARGIN = 1.5f;   // [ratio] apex-patch (local) 214: the pack's metal over the enemy's armed metal within 1000 of the target that launches it
const float TUNE_HOVER_RAID_KEEP = 0.5f;   // [share] apex-patch (local) 214: a pack under this share of its launch count goes back
const float TUNE_HOVER_RAID_BAN_S = 300.f;   // [seconds] apex-patch (local) 214: a target the pack could get no nearer to in 60 s is banned this long
const float TUNE_OUTPOST = 1.f;   // [toggle 0/1] apex-patch (local) 216: clusters of our extractors far from home become outposts, shared with the team, each with a crew sized by its income share that claims, upgrades and guards there, and the allied extractors near it join the protection stake (0 = 214 exactly: no founding, publishing, crew or stake)
const float TUNE_OUTPOST_MIN_MEX = 3.f;   // [extractors] apex-patch (local) 216: a group of our extractors this many or more, within 1,200 of their mean, can be founded as an outpost
const float TUNE_OUTPOST_GAP = 2500.f;   // [elmos] apex-patch (local) 216: an outpost's centre is more than this from home and from our other outposts
const float TUNE_OUTPOST_INCOME = 20.f;   // [metal/s] apex-patch (local) 216: no outpost is founded while our metal income is under this
const float TUNE_OUTPOST_MAX = 3.f;   // [outposts] apex-patch (local) 216: at most this many outposts per seat (clamped to 4)
const float TUNE_OUTPOST_CREW_CAP = 0.25f;   // [share of build power] apex-patch (local) 216: one outpost's crew holds at most this share of our build power
const float TUNE_OUTPOST_HOME_KEEP = 0.4f;   // [share of build power] apex-patch (local) 216: the home crew always keeps at least this share (the field crew's third and the outposts come out of the rest)
const float TUNE_OUTPOST_ALLY_W = 0.5f;   // apex-patch (local) 216: an allied extractor within 1,800 of our outpost, no tower over it, joins the protection stake at this share of its worth
const float TUNE_OUTPOST_GROW = 1.f;   // [toggle 0/1] apex-patch (local) 218: outposts grow: their crews also build plants, energy, converters, nanos and storage at the outpost, their own plants are counted per base, units made there rally forward, and a lost home moves to the best outpost (0 = 216 as installed; apex_outpost 0 turns off both)
const float TUNE_OUTPOST_PLANTS = 3.f;   // [plants] apex-patch (local) 218: at most this many plants stand at one outpost (never two of one def)
const float TUNE_OUTPOST_PAIR = 1.f;   // [toggle 0/1] apex-patch (local) 226: an outpost is founded at 2 of our extractors (apex_outpost_min_mex is capped at 2) and holds until none of ours is left within 1,200 for 60 s, on every map (0 = as installed: apex_outpost_min_mex as set, ends under 2)
const float TUNE_OUTPOST_R_STEP = 600.f;   // [elmos] apex-patch (local) 229: an outpost's area grows by this when its building-site searches keep failing (patch 150's rule, per outpost; at most one step per 2 minutes); ground nearer home stays home's (0 = every outpost area is 1,800 as installed)
const float TUNE_OUTPOST_R_MAX = 3600.f;   // [elmos] apex-patch (local) 229: an outpost's area never grows past this
const float TUNE_OUTPOST_OWN_PER_PLANT = 2.f;   // [constructors] apex-patch (local) 229: an outpost's own plants keep this many constructors per finished plant at the outpost (plus one per radius step) in its own crew, extra to home's constructor floor (0 = none are ordered or kept)
const float TUNE_OUTPOST_R_FULL = 12.f;   // [buildings] apex-patch (local) 229: an outpost's area also grows (same step, rest and cap) when our finished non-extractor buildings on its ground number this x (steps taken + 1) (0 = grow on failed site searches only)
const float TUNE_OUTPOST_OWN_MAX = 8.f;   // [constructors] apex-patch (local) 229: at most this many own constructors at one outpost
const float TUNE_REHOME_TEST_S = 0.f;   // [seconds] apex-patch (local) 218: test only: above 0, the seat of team 0 treats its home as lost once at this game time
const float TUNE_HOLD_AHEAD_WIN = 600.f;   // [elmos] apex-patch (local) 212: a seat whose front is at 1.0 or more by the seen count, with no alarm, holds this far ahead of its forward-most tower (150 = as in 207)
const float TUNE_LANE_REAL_HOME = 1.f;   // [toggle 0/1] apex-patch (local) 246: a lane is a real front (179's test) when it lies 0.2 of the way from this seat's own home to the enemy anchor; ForwardFraction measured from the holdings' centroid, which outposts drag across the map, so a corner seat's base rim passed (0 = ForwardFraction as before)
const float TUNE_HOLD_STAND = 1.f;   // [toggle 0/1] apex-patch (local) 246: after a push the hold point stays where the seat's army got to while that ground is ours and its front is winning (0 = the forward-most tower, as before)
const float TUNE_HOLD_STAND_DROP_S = 30.f;   // [seconds] apex-patch (local) 246: the stand is dropped after its front has not been winning this long
const float TUNE_HOLD_STAND_SIDE = 2000.f;   // [elmos] apex-patch (local) 246: a stand is at most this far off the line from the lane to the enemy anchor
const float TUNE_SEA_FRONT = 1.f;   // [toggle 0/1] apex-patch (local) 265: a sea seat's front is at sea until 260 lets it build land plants; its lane is not published meanwhile (0 = off)
const float TUNE_SEA_FRONT_DWELL_S = 60.f;   // [s] apex-patch (local) 265: the sea/land front changes only after the new reading held this long
const float TUNE_SEA_FRONT_FOE = 1.f;   // [toggle 0/1] apex-patch (local) 277: a sea seat's sea front is the nearest enemy fleet to home when one is known (0 = our own fleet's place, as 265)
const float TUNE_SEEN_COUNT = 1.f;   // [toggle 0/1] apex-patch (local) 210: the attack decisions (the team push, the fronts, the alarm, the pressed test) count the enemy army seen now (in sight or on radar), radar dots at apex_blip_w, and only the towers that reach the front's route; production, anti-air and strikes keep the full estimate (0 = every reading as in 207)
const float TUNE_SEEN_MEM_S = 0.f;   // [seconds] apex-patch (local) 210: an enemy unit that left our sight and radar still counts as seen this long
const float TUNE_BLIP_W = 0.1f;   // apex-patch (local) 210: an unidentified radar dot counts this share of the mean armed ground unit (most dots are buildings, builders and rez bots)
const float TUNE_FRONT_TUR_W = 1.f;   // apex-patch (local) 210: an enemy tower that reaches a front's route counts this share of its metal
const float TUNE_FRONT_GUN_R = 2500.f;   // [elmos] apex-patch (local) 210: an enemy gun with this much range or more never counts as a tower (Berthas, Intimidators, super guns: a target as any other)
const float TUNE_TARGET_GEO_MUL = 2.f;   // apex-patch (local) 210: an enemy geothermal plant's target value is this many times its own, plus the valuable buildings within its death explosion (1 = as in 207)
const float TUNE_RAID_HOME = 1.f;   // [toggle 0/1] apex-patch (local) 197: a raid on a bot's own base is answered before any other raid or the front: ranked first, followed outside the hull, gathered together, groups near home added when single units run out (0 = exactly as 171; needs apex_raid_squad)
const float TUNE_RAID_HOME_R = 2500.f;   // [elmos] apex-patch (local) 197: enemy land and hover fighters this near a bot's home, or within 800 of its finished building that is within 3500 of home, are a raid on its base
const float TUNE_BREAKTHROUGH = 1.f;   // [toggle 0/1] apex-patch (local) 184: during a push the T3 heavies (Titan, Juggernaut, Behemoth, Sol Invictus) are taken from the stock army, gathered, and walk into their base with a plain move, each picking the most valuable building in its own reach (0 = they fight-move with their groups, as in 172; needs apex_hold_push)
const float TUNE_BT_GROUP = 3.f;   // apex-patch (local) 184: heavies ready on the team before they leave together (one that has waited 60 s leaves with what is there)
const float TUNE_BT_WALK = 1.f;   // [toggle 0/1] apex-patch (local) 202: a heavy with a target never stops: it walks a ring of 8 points round it with move orders, its guns held on it by the DLL's CmdAimAt (0 = 184's attack orders and stuck rule exactly)
const float TUNE_BT_RING = 0.45f;   // apex-patch (local) 202: the ring's radius as a share of the heavy's main gun range (Titan 450, Juggernaut 495, Sol Invictus 360, Behemoth 265)
const float TUNE_BT_REACH = 600.f;   // [elmos] apex-patch (local) 184: a heavy picks a target within its main gun's range plus this
const float TUNE_BUILD_STAND = 0.5f;   // apex-patch (local) 172: a builder stays on an armed static while our army between the site and theirs is at least this share of theirs (0 = off; needs apex_hold_push)
const float TUNE_ONE_TURRET = 1.f;   // [toggle 0/1] apex-patch (local) 173: a builder helps finish a big turret of the same class rising near its site, a teammate's too, before it starts its own (0 = off)
const float TUNE_ONE_TURRET_M = 400.f;   // apex-patch (local) 173: metal cost from which a turret counts as big (174: 400, was 600; takes in the 440-480 heavy laser turrets)
const float TUNE_ONE_TURRET_R = 600.f;   // apex-patch (local) 173: how near the rising turret stands to the wanted site
const float TUNE_ONE_TURRET_CREW = 8.f;   // apex-patch (local) 173: hands on one such turret at most, over the team
const float TUNE_METAL_SHARE = 1.f;   // [toggle 0/1] apex-patch (local) 176: any seat with metal above 30% of its storage gives it to a fighting seat under 20% (0 = economy seats only, as in 172)
const float TUNE_FLOOR_STAND = 1.f;   // [toggle 0/1] apex-patch (local) 175: idle help goes only to a builder or plant the hand can reach where it stands (0 = the job site alone is tested, a plant not at all)
const float TUNE_COM_REZ_MAX = 4.f;   // apex-patch (local) 168: rez bots across the team that may hold a commander-corpse rescue at once (1 = the old behaviour)
const float TUNE_HOST_SHORT_SPEED = 0.98f;   // apex-patch (local) 169: the sim speed (x the bar) under which the elections run at their average budget (GameLagging; was apex_lag_speed 0.98)
const float TUNE_UPKEEP_BANK_FREE = 0.9f;   // apex-patch (local) 169: [share of storage] the unit-upkeep price is 0 while our metal bank is at or above this (2 = off)
const float TUNE_SPEND_ANY_PLANT = 1.f;   // [toggle 0/1] apex-patch (local) 169: the spend mandate picks the best plant the asking builder can build, not only the best plant (0 = off)
const float TUNE_HANDS_FULL = 0.95f;   // apex-patch (local) 169: [share of storage] at or above this the hands-rich pull test is waived (2 = off)
const float TUNE_COM_REZ_CLEAR_R = 700.f;   // apex-patch (local) 168: a commander corpse is raised only with no seen, armed, mobile enemy ground or sea unit this near
const float TUNE_RAID_POST_M = 800.f;   // apex-patch (local) 159: metal lost in a sector and domain that qualifies it for a post (two raids also do)
const float TUNE_RAID_POST_COVER = 1.5f;   // apex-patch (local) 159: the post wants tower metal near it of this x the sector's biggest raid
const float TUNE_RAID_POST_MAX = 4.f;   // apex-patch (local) 159: towers per domain per post at most
const float TUNE_COM_CLOAK_GUARD = 1.f;   // [toggle 0/1] apex-patch (local) 160: the commander cloaks while an armed T3 or a big armed unit is within apex_com_cloak_r x his D-gun range (0 = off)
const float TUNE_COM_CLOAK_R = 3.f;   // apex-patch (local) 160: cloak guard reach, in D-gun ranges
const float TUNE_COM_CLOAK_E = 300.f;   // apex-patch (local) 160: the guard cloaks at his D-gun cost plus this much energy, and drops it below the D-gun cost
const float TUNE_COM_CLOAK_M = 1500.f;   // apex-patch (local) 160: an armed mobile enemy of this metal cost also draws the cloak
const float TUNE_COM_CLOAK_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 200: the commander holds fire, stops and cloaks before he walks to a T3 unit, and stays quiet while one is near (0 = as before 200)
const float TUNE_COM_CLOAK_WAIT_S = 5.f;   // apex-patch (local) 200: seconds he must be quiet (no shot, no job, no order) before the walk (the game refuses a cloak for 4.3 s after a decloak it forced, such as a shot)
const float TUNE_COM_CLOAK_LATE_S = 8.f;   // apex-patch (local) 200: he sets off uncloaked after this many seconds if the quiet is not reached
const float TUNE_COM_CLOAK_PREP_S = 30.f;   // apex-patch (local) 200: one guard prep (held quiet before a T3 unit) lasts at most this many seconds without a hunt starting
const float TUNE_COM_CLOAK_REST_S = 60.f;   // apex-patch (local) 200: after a prep ran out, no new prep for this many seconds (the old guard, cloak only, applies)
const float TUNE_DECIDE_REST = 1.f;   // [toggle 0/1] apex-patch (local) 201 decide.as Decide: while builders queue for a decision, a builder whose last full decision found nothing is given the idle floor without an election, and one asked again about a job it took or confirmed in a full decision a moment ago keeps it (0 = exactly as before 201)
const float TUNE_DECIDE_REST_Q = 4.f;   // [builders] apex-patch (local) 201: the skips apply only while at least this many builders are queued for a decision
const float TUNE_DECIDE_REST_S = 30.f;   // [s] apex-patch (local) 201: a builder whose full decision found nothing rests this long, twice as long when the full decision before it found nothing too
const float TUNE_DECIDE_KEEP_S = 20.f;   // [s] apex-patch (local) 201: a job taken or confirmed in a full decision is kept without an election for this long (a skip does not renew it)
const float TUNE_COM_BUSY = 1.f;   // [toggle 0/1] apex-patch (local) 160: an idle commander assists or guards inside the base (0 = off)
const float TUNE_CON_HELP = 1.f;   // [toggle 0/1] apex-patch (local) 161: a constructor that waits assists a busy one, guards a factory with a queue, or patrols the base (0 = off)
const float TUNE_CON_HELP_S = 10.f;   // apex-patch (local) 161: seconds a constructor waits before it helps
const float TUNE_CON_HELP_R = 1500.f;   // apex-patch (local) 161: reach to a job or factory to help (twice for air)
const float TUNE_CON_HELP_MAX = 6.f;   // apex-patch (local) 161: helpers one constructor's job takes at most
const float TUNE_CON_HELP_FAC_MAX = 4.f;   // apex-patch (local) 161: helpers one factory takes at most
const float TUNE_CON_HELP_HOLD_S = 20.f;   // apex-patch (local) 161: seconds a help order holds before the unit is stopped and elected again
const float TUNE_COM_BUSY_FROM_S = 180.f;   // apex-patch (local) 160: game seconds from which an idle commander is put to work
const float TUNE_HANDS_RICH = 1.f;   // [toggle 0/1] apex-patch (local) 154: while the bank is rich, hands are bought by the metal pull, not held by the army share, and the converter floor pauses (0 = off)
const float TUNE_HANDS_PULL_FRAC = 0.6f;   // apex-patch (local) 154: a rich bank buys hands while the metal pull is under this share of the income
const float TUNE_HANDS_CONV_PAUSE = 1.f;   // [toggle 0/1] apex-patch (local) 165: 154's converter pause lifts while energy is wasted or hands are not being bought (0 = pause all the while the bank is rich)
const float TUNE_ROTATE = 1.f;   // [toggle 0/1] apex-patch (local) 153: combat units' prices are scaled by a per-seat freshness that drops when ordered and recovers while not (0 = off)
const float TUNE_ROTATE_DROP = 0.85f;   // apex-patch (local) 153: freshness multiplier per order of a unit
const float TUNE_ROTATE_FLOOR = 0.5f;   // apex-patch (local) 153: the least a unit's freshness falls to
const float TUNE_ROTATE_GAIN = 0.05f;   // apex-patch (local) 153: freshness regained per whole minute since the unit was last ordered
const float TUNE_ROTATE_CAP = 1.3f;   // apex-patch (local) 153: the most a unit's freshness rises to; an unordered unit reads it
const float TUNE_MIX_LINES = 1.f;   // [toggle 0/1] apex-patch (local) 152: a seat adds a T1 plant of the other land class as its second line, and seats alternate bot / vehicle openers where the map suits both (0 = off)
const float TUNE_MIX_OPEN_BAND = 0.10f;   // apex-patch (local) 152: the terrain scores of the bot lab and the vehicle plant count as close within this share
const float TUNE_KIT = 1.f;   // [toggle 0/1] apex-patch (local) 151: every seat keeps a T2 constructor of each team faction (gifts) and prices a second T2 lab or gantry of another faction as variety (0 = off)
const float TUNE_KIT_SPARE = 3.f;   // apex-patch (local) 151: own-faction T2 constructors a seat must hold before it gives one to a teammate missing the faction
const float TUNE_KIT_REST_S = 60.f;   // apex-patch (local) 151: seconds of rest after each faction-kit gift
const float TUNE_KIT_VARIETY = 1.25f;   // apex-patch (local) 151: value multiplier of a T2 lab or gantry of another faction beside one of the seat's own
const float TUNE_OWN_GANT_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 177: while a seat's own first gantry is allowed and affordable it is offered before Berthas and silos, and no second T2 plant is started for up to apex_gantry_first_max_s (40 s since 263) (0 = off)
const float TUNE_PB_GANT_FIRST = 1.f;   // [toggle 0/1] apex-patch (local) 263: while a gantry push (140/150) would order our first gantry, the base's production pick counts every land plant just below the gantry's price (0 = off)
const float TUNE_OWN_T3 = 1.f;   // [toggle 0/1] apex-patch (local) 150: once the team gantry stands (or no host / the host role lapsed) a seat with a T2 plant that can afford one hoists its own land gantry (0 = off)
const float TUNE_BASE_GROW = 1.f;   // [toggle 0/1] apex-patch (local) 150: the base radius doubles, up to the map, while building-site searches keep failing (0 keeps it at apex_eco_leash)
const float TUNE_BASE_GROW_FAILS = 3.f;   // apex-patch (local) 150: failed site searches in 2 minutes (and at least half of the searches) that double the base radius
const float TUNE_BASE_GROW_STRICT = 1.f;   // [toggle 0/1] apex-patch (local) 231: a dead build order counts as a failed site search only when the site, not the order, failed (not a threatened site, an unreachable one, or an order its builder replaced); 0 = every dead order counts
const float TUNE_TEAM_GANTRY = 1.f;   // [toggle 0/1] teamgant.as: a middle seat hosts the team's first gantry on the team's purse and the others pay what it is short (his 10-31)
const float TUNE_TEAM_PAY = 1.f;   // [toggle 0/1] teamtech.as: the other seats pay the tech seat's shortfall while its advanced lab or its constructors for the team wait on metal (his 10-29); A/B gate, deleted with the result

// [0..1 of the eco target] -- FORCE THIS AI TO PLAY THE ECO PLAYER. 0 leaves
//   the ordinary seat election alone. Above 0 it takes the seat whatever
//   the team's size or shape, and the value is how FAR it grows before army
//   and defence come back: 1 the whole eco target, 0.5 half of it, so half the
//   eco phase. See docs/tunables.md.
const float TUNE_ECO_FORCE = 0.f;
const float TUNE_ECO_LEAN = 0.f;   // share of the eco phase a 3-4 player team's middle-back seat plays, strict (his 10-25 4v4 lean; 0 = no eco seat, his 09-02)
const float TUNE_THREAT_MUL = 1.f;   // [0..] coverage.as: one multiplier on threat perception at every danger figure's root; the eco test sets 0 (his 10-27)
const float TUNE_LAND_VALUE = 0.f;   // [toggle 0/1] land.as: a footprint pays the neighbourhood's standing metal per cell (his 10-27 land value)
const float TUNE_NANO_PAYBACK = 1.f;   // [toggle 0/1] want_nano.as: a nano that cannot repay its cost within the payback horizon is not bought (his 10-20 plant rule; 10-28 T1 game: 631 turrets, 383 idle)
const float TUNE_OPP_WAIT = 1.f;   // [toggle 0/1] decide.as OppTimeReprice: the runner-up waits only until another hand takes its kind, measured per kind (calib.as)
const float TUNE_CALIB_RISK = 1.f;   // [toggle 0/1] calib.as: the survival price reads our structures' measured death rate by class and forward fraction in place of the siege prior (StreamRisk, TechHomeRisk)
const float TUNE_PERSONA = 0.f;   // [toggle 0/1] persona_style.as + persona.as: the team draws a hidden style (3.5x on its key prices, fades on a losing trade) and each seat its own flavour inside it, up to 2x (his 11-01)
const float TUNE_PERSONA_FORCE = -1.f;   // [style] persona_style.as: >= 0 the team plays that style all game (0 BALANCED 1 ARTY 2 STEALTH 3 AIR 4 FAST 5 T3 6 NUKE 7 SHIELD 8 SCOUT); -1 hidden random draw. Needs apex_persona
const float TUNE_INFLIGHT_PS = 1.f;   // [toggle 0/1] price.as displacedM: each job in progress waits min(this cost, its remaining cost)/income, as stalled metal is shared (floor.as InFlightHoldM)
const float TUNE_BARE_MEX_HZ = 1.f;   // [toggle 0/1] protect_measured.as: an unguarded extractor's guard is priced on how fast our unguarded extractors die, by forward fraction (his 10-26 insurance ruling)
const float TUNE_LADDER_YIELDS = 1.f;   // [toggle 0/1] decide.as CategoryDraw: the ladder's spot claim no longer jumps a constructor's tower priced above it (the commander was always exempt)
const float TUNE_ECO_SEAT_T3 = 0.f;   // [toggle 0/1] ecoseat.as EcoSeatT3: past half its growth target the eco seat builds the team's gantry and its T3 (his 10-26)
const float TUNE_ECO_WAR_S = 120.f;   // [s] apex-patch (local) 196: from a front alarm (191) until this long after it, a growing eco seat may build a gantry, its T3 and Dragon or Tyrannus (0 = economy only, as before)
const float TUNE_ECO_SEAT2_SHARE = 0.33f;   // [0.33/0.5/1] army.as EcoRoleTargetM: the second eco seat grows to this share of the first's target (his 10-31: a half eco)
const float TUNE_ECO_SEATS = 2.f;   // [1/2] how many of the most sheltered seats play eco (his 10-25: 2 on bigger maps, 1 on smaller)
const float TUNE_ECO_SEAT_STRICT = 1.f;  // the growing eco seat's hands and labs take only economy (+AA while air kills us); see docs/tunables.md

// GANTRY_AFFORD_S [seconds] -- the gantry's affordability horizon, over TEAM
//   income: one shared line the whole team's nanos man, so one team purse. See
//   docs/tunables.md.
const float TUNE_GANTRY_AFFORD_S = 100.f;

// GANTRY_INSURE: the gantry's capability-insurance gain as a share of team
//   income ("if the enemy comes at us with a Behemoth and we do not have one we
//   are in big trouble") -- the answer to enemy T3 is worth this even with no
//   army gap and no overflow on the books.
const float TUNE_GANTRY_INSURE = 0.5f;

// GANTRY_HOST_INC [metal/s] -- the proposing player's OWN income at which the
//   gantry gain is whole; below it the gain scales by (own/anchor)^2. See
//   docs/tunables.md.
const float TUNE_GANTRY_HOST_INC = 150.f;

// OFFENSE_DEF_FLOOR: the share of its gain an offensive super (silo, LRPC)
//   keeps at ZERO standing defence; the rest scales in with the defence target's
//   fill ("we consistently make Basilisk before T3 or even T2 defense"). See
//   docs/tunables.md.
const float TUNE_OFFENSE_DEF_FLOOR = 0.1f;

// ANTINUKE_R [elmos] -- an anti-nuke's assumed umbrella, for deciding whether
//   ground is already covered by one we own.
const float TUNE_ANTINUKE_R = 2000.f;

// OBSOLETE_RATIO: how many times better the best standing alternative must be
//   (per cell for generators, in power for defences) before a building is scrap
//   -- his "much better".
const float TUNE_OBSOLETE_RATIO = 4.f;

// RECYCLE_EPM: while metal is short, a small generator (not a reactor) may be
//   reclaimed once a generator our constructors can build makes this many times
//   its energy per metal (advanced fusion over advanced solar is 1.35-1.46,
//   fusion over advanced solar 0.98-1.10). 0 = off, as before.
const float TUNE_RECYCLE_EPM = 1.25f;   // apex-patch (local) 232

// LATHE_OBSOLETE: 1 = a construction turret a denser one per cell of ground
//   replaces is obsolete on arrival and a candidate for retirement; 0 = the
//   basic turret is built and kept forever. See docs/tunables.md.

// NANO_SHIFT_IDLE [share] -- how much of the lathe standing with nothing to
//   lathe is netted off a line's shift demand. 0 = the shift is bid whole.
//   See docs/tunables.md.

// EXPOSE_R: elmos from the core at which a structure counts fully exposed (a
//   walk away from where the army lives).
const float TUNE_EXPOSE_R = 1200.f;

// EXPOSED_LOSS_S: seconds over which a fully exposed, unguarded asset is
//   expected to be lost against a real opponent -- his "almost guaranteed". See
//   docs/tunables.md.
const float TUNE_EXPOSED_LOSS_S = 120.f;

// DEFAULT 0 -- the mechanism is wired but priced out. See docs/tunables.md.
const float TUNE_FRAME_RISK = 0.0f;

// DEF_TRADE: metal of enemy wave a standing turret is expected to stop, per
//   metal of its own cost. See docs/tunables.md.
const float TUNE_DEF_TRADE = 3.f;

// A defence is discounted by H/(H+buildSec), so a slow turret keeps only the
//   share of the threat window it will actually cover. See docs/tunables.md.
const float TUNE_DEF_TTD_H = 120.f;

// How often the protection field is rebuilt, in game seconds. See docs/tunables.md.
const float TUNE_PROTECT_FIELD_S = 15.f;

// How often the energy-stall answer re-asks which worker should drop what it
//   is doing. See docs/tunables.md.
const float TUNE_STALL_ANSWER_S = 1.f;

// Energy income above which the stall answer stops asking at all. See docs/tunables.md.
const float TUNE_STALL_ANSWER_MAX_E = 400.f;

// WHAT A BUILDING IS WORTH WHILE NOTHING GUARDS IT (apexearth: "give buildings
//   a ~20% reduced value when they are unprotected. See docs/tunables.md.
const float TUNE_UNPROT_DISCOUNT = 0.20f;

// A TURRET ONLY SHOOTS WHILE IT IS ALIVE. See docs/tunables.md.
const float TUNE_DEF_ALPHA_W = 1.f;

// ECO_RAID_TAU: seconds of memory in the structure-loss field. See docs/tunables.md.
const float TUNE_ECO_RAID_TAU = 180.f;

// THREAT_R: radius the enemy-mass prior is sampled over. See docs/tunables.md.
const float TUNE_THREAT_R = 900.f;

// STAKE_HORIZON_S: seconds of a mex's stream that count as the stake standing
//   on it. See docs/tunables.md.
const float TUNE_STAKE_HORIZON_S = 300.f;

// RISK_FLOOR: a flat hazard every asset carries whether or not anything has
//   been seen. 0 since 2026-09-11: the blind floor is the siege prior, a
//   mirror of our own army, so it is an output. See docs/tunables.md.
const float TUNE_RISK_FLOOR = 0.f;

// HZ_APPROACH [weight]: hazard floor from enemy formations WALKING at this
//   ground -- horizon/ETA, weighed by their metal against what defends it.
//   Measured (LOS-slaved) and a floor only, so it never fires where nothing
//   was seen. See docs/tunables.md.
const float TUNE_HZ_APPROACH = 0.f;

// ENEMY_PRIOR: pre-contact estimate of enemy army as a share of OUR total
//   value (symmetric start); the observed census replaces it once larger.
const float TUNE_ENEMY_PRIOR = 0.25f;   // 0.35 + a continuous line drained the bank into army (watched: out of metal)

// MATCH_RATIO: army fielded per metal of enemy army SEEN.
const float TUNE_MATCH_RATIO = 1.2f;

// ALLY_SHARE: 1 = scale the SEEN census in ArmyTarget by our income share of
//   the team (the census is side-wide; the answer is split by the roster). See
//   docs/tunables.md.
const float TUNE_ALLY_SHARE = 1.f;

// ARMY_FILL_S: seconds over which an army-value gap counts as a stream.
const float TUNE_ARMY_FILL_S = 180.f;   // the 120 compensation was fighting the Wait throttle, not the price; with the line continuous, 180 shares honestly

// REZ_HORIZON: seconds over which the army's REPAIR backlog is closed. New
//   wrecks are a measured rate (Military::WreckRateM) and need no horizon.
const float TUNE_REZ_HORIZON = 120.f;

// [ratio] -- Share of a rez bot's work rate it actually delivers (the rest is
//   walking between wrecks). See docs/tunables.md.
const float TUNE_REZ_UTIL = 0.35f;

// REZ_RICH_M [metal]: a corpse at least this rich is RESURRECTED whatever the
//   pre-AFUS eat-the-field doctrine says -- a unit for the rez cost ("we
//   shouldn't be reclaiming something like that", on a Vanguard corpse).
const float TUNE_REZ_RICH_M = 900.f;

// AA_MATCH: our AA value per metal of enemy air seen.
const float TUNE_AA_MATCH = 0.7f;

// RETREAT_COST_SCALE: metal at which a unit's retreat threshold reaches ~+0.33
//   over the floor (retreat = floor + cost/this, cap 0.5) -- cheap units fight
//   to the end, expensive ones preserve.
const float TUNE_RETREAT_COST_SCALE = 3000.f;

// RETREAT_FLOOR: the HP fraction where the cheapest unit starts to flee. See
//   docs/tunables.md.
const float TUNE_RETREAT_FLOOR = 0.08f;

// STAKE_WEIGHT: how strongly an army DEFICIT borrows urgency from the total
//   value at risk (expected loss = everything x defeat probability).
const float TUNE_STAKE_WEIGHT = 1.f;



// STATIC_GUARD: how much a metal of CORE static defense counts toward the army
//   when computing the stake -- under 1 because towers cannot chase.
const float TUNE_STATIC_GUARD = 0.7f;

// [toggle 0/1] -- Draw the computed front line. Allies and spectators see
//   every map overlay below, so each ships off unless someone deliberately
//   turned it on.
const float TUNE_DRAW_FRONT = 0.f;

// [toggle 0/1] -- Draw the defense zone on the map: the inner ring is the C++
//   base-defence range (the army fights at any odds inside it), the outer ring
//   the incoming-push alarm radius. See docs/tunables.md.
const float TUNE_DRAW_DEFZONE = 0.f;

// [toggle 0/1] -- Draw the army's staging anchor and, when apex_medic_setback
//   is set, the medic station behind it plus the step between them. See docs/tunables.md.
const float TUNE_DRAW_LANE = 0.f;

// [toggle 0/1] -- Ping the heal post: the exact point CRetreatTask sends
//   wounded units to (front + apex_retreat_behind toward home). See docs/tunables.md.
const float TUNE_DRAW_HEAL = 0.f;

// ---------------------------------------------------------------------------
// Everything else
// ---------------------------------------------------------------------------
// [percent] -- On maps with at most this much land, a water-borne enemy
//   centroid may read as the enemy living afloat.
const float TUNE_AFLOAT_LAND_PCT = 85.f;

// Tight: the enemy's mass must sit ON the water's edge, not a screen from a
//   lake -- 900 bought shipyards against a land army...
const float TUNE_AFLOAT_NEAR = 350.f;

// [count] -- Consecutive positive reads before the enemy-afloat answer latches
//   -- one jittering centroid sample must not flip the reaction.
const float TUNE_AFLOAT_STREAK = 3.f;

// [metal] -- Seen enemy submarine value that reads as the enemy afloat
//   immediately, whatever the land fraction -- when it also outweighs the
//   seen land army.
const float TUNE_AFLOAT_SUB_COST = 400.f;

// [toggle 0/1] -- Mobile artillery masses into the squad pool (long-range back
//   row, allied vision, kite/set-target) instead of soloing on CArtilleryTask,
//   which only elects static targets and walks in blind (weapon range exceeds
//   own sight for the whole family).
const float TUNE_ARTY_MASS = 1.f;

// [ratio] -- Threat-map multiplier on the Behemoth's def power, so squads
//   respect it; our own read stronger too (they are chargers and ignore the
//   margin anyway).
const float TUNE_BEHEMOTH_THREAT = 2.f;
const float TUNE_COM_BERTH = 3.f;
const float TUNE_AA_FIGHTER_SHARE = 0.5f;

// [ratio] -- Cap on the forward-bleed engage caution.
const float TUNE_BLEED_CAP = 1.6f;

// [toggle 0/1] -- The Brain's category budget scales wants by target-vs-actual
//   share; 0 turns budget shaping off.
const float TUNE_BUDGET = 1.f;




// [toggle 0/1] -- A commander already outside his leash finishes the work
//   around him (1bf6732c) instead of walking home for it. 1 is the behaviour
//   since 2026-09-22; forward is also where he dies. See docs/tunables.md.

// [0..1] -- What an extractor spot outside the commander's leash is WORTH to
//   him, as a multiplier on its score. 0 keeps the veto (the behaviour before
//   2026-09-23); 0.35 ranks a far spot below a near one of equal yield instead
//   of hiding it. The veto is the largest single refuser of extraction and
//   does not keep the commander alive. See docs/tunables.md.
const float TUNE_COM_MEX_PRICE = 0.f;

// [multiplier] -- What the army target is while the T2 switch is on. 0 is the
//   behaviour since 8aef73b1: literally zero, for ~80% of the game. 1 holds
//   the defensive need (Military::HoldNeedM) instead, capped at the full
//   target. The switch's stated purpose is a defensive army, not a stand-down.
const float TUNE_T2_ARMY_FLOOR = 0.f;

const float TUNE_BUDGET_AFTER = 1.f;
const float TUNE_RETREAT_SCALE = 1.f;
const float TUNE_ETA_COMMIT_BONUS = 0.f;
const float TUNE_BP_VS_LATHE = 1.f;
const float TUNE_BP_TRAVEL = 0.f;
const float TUNE_LIFT_TURRETS = 0.f;   // [toggle 0/1] lift.as: with no line short of lathe a transport is priced on the idle turrets it can fly to the frame furthest from done, and eco-only mode may build it (his 10-20)
const float TUNE_LIFT_HANDS = 0.f;   // [toggle 0/1] lift.as: a ground builder walking to a far job is flown when the seconds saved at its own lathe beat the AA risk on the route times plane and cargo (the commander: everything we own) (his 10-20)
const float TUNE_AIR_RICH = 1.f;
const float TUNE_SCORE_READ = 0.f;   // [toggle 0/1] worth.as: the unit score reads damage-only reach, one volley as alpha, an aircraft's sweep per pass (12-08 test arm)
const float TUNE_AIR_YIELD = 0.f;   // [toggle 0/1] production.as: air plants yield to better lines like any lab, every plant compared on ground-hitting units only (12-08 test arm)
const float TUNE_LRPC_PRIZE = 1.f;   // [toggle 0/1] want_super.as LrpcGain: a gun's kills priced like a bomber's (metal + output until rebuilt, NaPrizeOf)
const float TUNE_MEX_COVER_SITE = 1.f;   // [toggle 0/1] execute.as: the interior-gun waiver needs the site to cover the mex; doorway slides to the nearer lane edge
const float TUNE_STOCK_HEAL = 1.f;   // [toggle 0/1] RetreatTask.cpp + rules_rezzer.as: a wounded stock unit goes to the manned medic station when nearer than the haven
const float TUNE_STRIKE_SCHEDULE = 0.f;   // [toggle 0/1] strike.as: his timed play (mod 1 -> 2 -> all-in, no T2 before the go minute); a test
const float TUNE_SCHED_HOLD_MIN = 5.f;   // [min] strike.as schedule: the hold starts
const float TUNE_SCHED_GO_MIN = 10.f;   // [min] strike.as schedule: the all-in attack and T2 start
const float TUNE_SCHED_HOLD_MOD = 2.f;   // [mod] strike.as schedule: attack threat modifier while holding (high = cautious)
const float TUNE_SCHED_ALL = 0.05f;   // [mod] strike.as schedule: attack threat modifier all-in (the engine divides by it)
const float TUNE_STRIKE_PHASES = 0.f;   // [toggle 0/1] strike.as: the RUSH plan as build-up (T2 held) -> strike together (aggression) -> T2 during it
const float TUNE_STRIKE_MOD = 0.15f;   // apex-patch (local): floor raised from 0.05 so the balance-following modifier below never ignores their defences almost entirely. [0.1-1] strike.as: the attack threat modifier while the strike is out (stock BARb 0.25-0.3)
const float TUNE_PLAN_FROM_PRICE = 0.f;   // [toggle 0/1] planprice.as PpChoose: the team plays the best-priced plan (a fifth better, two readings)
const float TUNE_PLAN_PRICE = 1.f;   // [toggle 0/1] planprice.as: the plan pricer runs (a bisect switch: it calls into the air model)
const float TUNE_VERBOSE = 0.f;   // [toggle 0/1] plannet.as Say: the team's thinking in chat -- HIS LOCAL WATCH GAMES ONLY (never on in a hosted game)
const float TUNE_PRODUCE_FOCUS = 0.f;   // [toggle 0/1] strike.as: in PRODUCE each lab builds its best-priced unit, not a mix
const float TUNE_PRODUCE_NOCONS = 0.f;   // [toggle 0/1] strike.as: in PRODUCE no new constructor while 3 stand
const float TUNE_BASE_PLAN = 0.f;   // [toggle 0/1] basebrain.as: one base table holds the best next building of each kind per owned builder type; a constructor takes the entry worth most to it after its walk, or helps a started build when that is worth more; it elects only hand work itself (todo/central-build-brain.md step 3)
const float TUNE_DYN_MOD = 1.f;   // apex-patch (local): on, so armies (T3s included) attack when we outweigh them instead of weighing every target at face value. ACCEPTED: more units fed into defences. Was 0. [toggle 0/1] strike.as DynMod: the attack threat modifier follows the balance -- (theirs/ours)^2 when we outweigh them
const float TUNE_DOOR_CLEAR = 1.f;   // [toggle 0/1] BuilderTask.cpp SitePredicate: no building in any friendly factory's doorway (ours or an ally's)
const float TUNE_LRPC_FOCUS = 1.f;   // [toggle 0/1] brain/lrpc.as: every long-range gun in reach fires at one focus cell (buildings, or an army on our half), switched whole
// apex-patch (local): [x] standing long-range plasma cannons count 1/mul toward the enemy buildings in reach they
//   already grind, so about mul times as many get built. 1 = stock.
const float TUNE_LRPC_MUL = 2.f;
const float TUNE_AA_DWELL = 1.f;   // [toggle 0/1] nnair.as NaEval: a strike pays the AA it crosses inside the cell (2 x its air reach at the wing's speed)
const float TUNE_GUN_REFUSE = 1.f;   // [toggle 0/1] RaidTask.cpp + nnair.as: a gunship wing that takes nothing at its goal for 3 s is recalled and the cell remembered (pain point); the unseen-base cell from the enemy start box
const float TUNE_MEX_BASIC = 1.f;   // [toggle 0/1] protect_target.as: mex cover is tower reach less raider reach, guard sites cover several mexes, a mex's first gun not scaled by the gunp head
const float TUNE_HOT_ROAD_MEMO = 1.f;   // [toggle 0/1] decide.as ChargeTrip: a want on a road C++ refused for heat, still hot, is worth 0 to that hand
const float TUNE_AIR_OBS_EVIDENCE = 1.f;   // [toggle 0/1] state.as SettleStrike: a strike run weighs by bombers sent over the wing planned
const float TUNE_FAC_LANES = 1.f;   // [toggle 0/1] FactoryTask.cpp: the lab site test refuses lanes and other factories' doors
const float TUNE_LANE_RECLAIM = 1.f;   // [toggle 0/1] want_reclaim.as: an idle plant on a street or in an ally's factory door is priced for reclaim
const float TUNE_FORECAST_LOG = 0.f;   // [toggle 0/1] forecast.as: log the 60-second forecast's error outside eco-only games too
const float TUNE_ENERGY_GROWTH_FLAT = 1.f;
const float TUNE_SUPPORT_PER_METAL = 1.f;
const float TUNE_CONV_FEED_CAP = 1.f;
const float TUNE_UNLOCK_AFFORD = 1.f;

// [toggle 0/1] -- The keep-job hold tests the removals that are OURS (peel,
//   consolidate, con-letgo) instead of crew membership. The engine detaches a
//   hand before every re-election, so the crew test is false every time and
//   the hold has never fired: keeps=0 against offCrew=7,370 over 32 games.
//   See docs/tunables.md.

// [0..1] -- A hand already this fraction of the way to its site KEEPS the job
//   even when the site reads hot. 0 is the behaviour before 2026-09-23: any
//   hot site drops the incumbency, which is every contested site, which is
//   where 70-99% of our builds are abandoned mid-walk. 0.6 = past 60% of the
//   original walk. See docs/tunables.md.

// [toggle 0/1] -- A defence def that has NEVER had its site list built gets one
//   extra fill slot per frame, until it has been filled once. Without it the
//   one-fill-per-frame throttle returns an empty site array and the caller
//   reads it as "nowhere worth a gun". See docs/tunables.md.

// [toggle 0/1] -- THE SAFE GROUND CLOSEST TO THE LINE: the FURTHEST workable
//   sample, not the first threatened one.
const float TUNE_BUILD_THREAT_BAR = 1.f;

// [toggle 0/1] -- T3 CHARGERS GO FOR THE BASE.
const float TUNE_CHARGER_STRIKE = 1.f;

// [toggle 0/1] -- Every gate of our held territory (choke with our side ours,
//   far side not) is a defence-site candidate, priced by what it shields; 0
//   keeps only the near-anchor choke.
const float TUNE_CHOKE_GATES = 1.f;

// [toggle 0/1] -- Every OPEN bearing of the closure ring (approach angles no
//   standing gun covers, map edges count as walls) offers a defence-site
//   candidate, so flanks and the rear are for sale at every angle; 0 leaves only
//   asset/gate/front candidates.
const float TUNE_DEF_RING = 1.f;

// [toggle 0/1] -- A defence site prices against the enemy's whole fielded army
//   (capped by the stake behind the site), not a per-site share of it: their
//   mass all takes one approach, and the rate term already says how often. See
//   docs/tunables.md.
const float TUNE_WAVE_CONC = 1.f;

// [toggle 0/1] -- Ground defence sites are slots along the WALL: the rim of
//   our own buildings plus a standoff, sampled at tower pitch so filled slots
//   form a contiguous line that grows with the base. See docs/tunables.md.
const float TUNE_WALL = 1.f;

// [fraction of light-tower range] -- How far outside the outermost building on
//   each bearing the wall stands, so the guns meet the approach before it
//   reaches what they guard.
const float TUNE_WALL_STANDOFF = 0.5f;

// [fraction of light-tower range] -- Arc spacing between wall slots. At or
//   below 2.0 adjacent light towers' fields overlap; lower is a denser wall.
const float TUNE_WALL_PITCH = 1.2f;

// [count] -- guns per wall CLUSTER. The wall's slots are grouped this many at
//   a time, tight enough to cover each other, with the saved space taken as a
//   gap before the next cluster. 1 restores the old even spread.
const float TUNE_WALL_CLUSTER = 3.f;
// [ratio of the pitch] -- how tightly a cluster's guns pack.
const float TUNE_WALL_CLUSTER_TIGHT = 0.5f;

// [ratio] -- Cap on how far one bearing's buildings can drag the wall, as a
//   multiple of the worth-weighted RMS radius of everything we own. See docs/tunables.md.
const float TUNE_WALL_REACH = 2.5f;

// [ratio] -- Share of the wall pull a slot DIRECTLY BEHIND the base keeps
//   (enemy-facing slots get the full pull, tapering by bearing). See docs/tunables.md.
const float TUNE_WALL_REAR = 0.08f;

// [ratio] -- The front LINE's pull relative to the ring: his completeness
//   ruling (a wall the enemy can walk around is useless) makes an extending
//   section worth more than a redundant deepening. See docs/tunables.md.
const float TUNE_WALL_LINE_W = 2.f;

// [fraction of tower reach] -- Asset guard sites stand this far enemy-ward of
//   the asset centroid, between the buildings and the approach; 0 sites the gun
//   amid the buildings.
const float TUNE_GUARD_FORWARD = 0.5f;

// [0/1] -- 1 = a WALL slot, whose gain is the def-independent unmet-target
//   pull, ranks candidate towers by cover per metal. See docs/tunables.md.
const float TUNE_WALL_EFFICIENT = 1.f;

const float TUNE_DEF_OUTRANGE = 1.f;

// [0/1] -- Cap a defence site's stake at the metal of attackers the candidate
//   turret can actually destroy over apex_exposed_loss_s. See docs/tunables.md.
const float TUNE_DEF_KILL_CAP = 1.f;

// [0/1] -- Price a turret's cover on its SURFACE DPS (linear) instead of the
//   engine's sqrt(dps)-compressed threat. See docs/tunables.md.
const float TUNE_DEF_DPS_LINEAR = 1.f;

// [ratio] -- A T1 tower's gain once our own advanced lab stands; 1 prices
//   tiers equally. See docs/tunables.md.
const float TUNE_T1_DEF_LATE = 0.02f;

// [fraction of radar radius] -- A gap must sit outside this share of every
//   standing radar's reach before a new mast is blocked; lower = more
//   overlapping radars, sturdier intel. See docs/tunables.md.
const float TUNE_RADAR_OVERLAP = 0.45f;

// [toggle 0/1] -- The base-defence ring follows the BUILT base (farthest
//   finished rear structure plus the pad) instead of the frozen map-diagonal
//   formula; 0 keeps the static C++ ring.
const float TUNE_DEFZONE_DYNAMIC = 1.f;

// [elmos] -- Padding added to the built extent when the dynamic ring is
//   applied (roughly two T1 tower ranges of approach ground).
const float TUNE_DEFZONE_PAD = 400.f;

// [ratio] -- Minimum forward reach of a territory ray for it to yield a front
//   spot.
const float TUNE_FRONT_MIN_REACH = 0.5f;


// [toggle 0/1] -- Front spots are pulled back to the safe side of the
//   influence edge; 0 uses the raw edge.
const float TUNE_FRONT_SAFE_EDGE = 1.f;

// [fraction 0-1] -- How far back from the influence edge the front line is
//   drawn.
const float TUNE_FRONT_SETBACK = 0.12f;

// [toggle 0/1] -- A HOLD MUST NEVER STOP US DEFENDING OUR OWN GROUND.
const float TUNE_HOLD_RELEASE = 1.f;

// [metal] -- Minimum enemy air value over an ally's home before the team
//   intercept flies.
const float TUNE_INTERCEPT_MIN = 500.f;

// [elmos] -- Radius around each home in which enemy air value is measured for
//   the intercept decision.
const float TUNE_INTERCEPT_R = 1400.f;
// apex-patch (local): [metal] an air raid on any seat at least this big is a BIG raid: air plants build fighters
//   first (v0.5.28's intercept already joins and diverts fighters on its own). Effectively off at a very large value.
const float TUNE_RAID_BIG = 20000.f;
// apex-patch (local): [x] fighter candidates' price in production while a big raid is live. 1 = stock.
const float TUNE_RAID_FTR_MUL = 10.f;
// apex-patch (local): [s] a big raid stays live this long after it last read big (no flapping).
const float TUNE_RAID_HOLD_S = 30.f;

// THE SEVERITY LADDER (apexearth: "keep cutting back until we've caught up"):
//   every window still under the bar climbs it, every...
const float TUNE_LAG_SPEED = 0.3f;   // apex-patch (local) 169: was 0.98; lag is a measured sim speed under this x the bar
const float TUNE_FTR_TEAM = 1.f;   // [toggle 0/1] every.as EveryFighterGainFor: fighters (and an air plant for them) priced on the team's whole shortfall against the team's fighters, not this seat's army share (his 11-01)
const float TUNE_FOE_AIR_MEM = 1.f;   // [toggle 0/1] foemem.as: their armed planes counted once by id and kept until seen dying; the fighter answer sizes on that memory, not on what is in sight (11-01 mirror 4v4s)
const float TUNE_FOEMEM_NO_ORIGIN = 1.f;   // [toggle 0/1] apex-patch (local) 278: a unit first met out of sight is remembered at the engine's last known place, or not at all while that is 0,0 (0 = the slot keeps 0,0 or the last unit's place, as before)
const float TUNE_LAG_BEHIND = 1.f;   // [toggle 0/1] perf.as BehindS: the lag ladder holds and deepens while the measured order lag says we are behind the server, not only while the sim is under 1x (his 10-31)

// [severity] -- How much lag severity rises per slow-speed sample; higher cuts
//   kick in at severity 1, 2 and 3.
const float TUNE_LAG_STEP = 0.34f;

// [metal/s] -- In-flight build requests allowed per this much metal income
//   (min 2) -- the governor on parallel sites.
const float TUNE_REQUEST_DRAIN = 7.0f;

// Assisters beyond a site's ETA-derived worker count fall back into the
//   auction instead of being held to completion. See docs/tunables.md.
const float TUNE_ASSIST_RELEASE = 1.f;

// Eco builds (energy, converter, mex, moho) keep this multiple of the
//   ETA-derived crew before the peeler calls them over-staffed -- income
//   finishing fast outranks a perfectly even build-power spread.
const float TUNE_PEEL_ECO_KEEP = 2.f;

// NANO_FED_S [seconds] -- a join is refused when standing-nano lathe alone
//   clears the site's remaining bill within the joiner's walk plus this many
//   seconds; the freed constructor founds a new frame instead (a nano can assist
//   a frame but never place one). See docs/tunables.md.
const float TUNE_NANO_FED_S = 15.f;

// how sharply the category draw follows value. See docs/tunables.md.
const float TUNE_DRAW_SHARP = 2.903f;

// [ratio] -- the advanced hands the advanced-defence role may hold (defrole.as). See docs/tunables.md.
const float TUNE_ROLE_SHARE = 0.5f;

// [seconds] -- how far back the SPEND budget's realised share is averaged
//   (brain/budget.as). Lifetime totals compare a whole game against a
//   steady-state target, so the opening reads 100% build power. See docs/tunables.md.
const float TUNE_BUDGET_TAU = 240.f;

// [ratio] -- share of the rez fleet that serves as battlefield medics: they
//   stay with the army's staging anchor, repair the wounded during fights and
//   reclaim the aftermath there. See docs/tunables.md.
const float TUNE_MEDIC_SHARE = 0.4f;

// [elmos] -- how far around the staging anchor a medic looks for wounded
//   units, and how close it holds station.
const float TUNE_MEDIC_R = 1200.f;

// [elmos] -- how far BEHIND the lane a medic holds station. See docs/tunables.md.
const float TUNE_MEDIC_SETBACK = 0.f;

// [seconds] -- how long one hit keeps a rez bot retreating. See docs/tunables.md.
const float TUNE_REZ_FLEE_S = 20.f;

// [seconds] -- spacing on ONE bot's own wreck and resurrect scans. See
//   docs/tunables.md.
const float TUNE_REZ_SCAN_S = 1.f;

// apex-patch (local) 135: rez bots resurrect when quick or safe and pool on one corpse: [on/off], [s] the quick
// limit, [elmo] reach slack for very safe, [elmo] join radius, [bots] per corpse, [s] a pooled corpse's target time,
// corpse metal as a share of the unit's cost, [s] game time per extra rez bot while safe corpses wait
const float TUNE_REZ_PICK = 1.f;
const float TUNE_REZ_QUICK_S = 60.f;
const float TUNE_REZ_SAFE_SLACK = 500.f;
const float TUNE_REZ_POOL_R = 1000.f;
const float TUNE_REZ_POOL_MAX = 4.f;
const float TUNE_REZ_POOL_S = 15.f;
const float TUNE_REZ_WRECK_SHARE = 0.6f;
const float TUNE_REZ_GROW_S = 300.f;

// [seconds] -- how much of the enemy's own walking counts as being in range
//   already: a rez bot backs away while the nearest enemy is still this long
//   short of its firing envelope, and refuses work inside it. See docs/tunables.md.
const float TUNE_REZ_REACT_S = 1.f;

// [0/1] -- 1 = raiders join the massing pool once our advanced lab stands and
//   fight as line army (the pre-2026-08-30 behaviour). See docs/tunables.md.
const float TUNE_RAIDER_MASSING = 0.f;

// [0/1] -- 1 = cheap RAIDER-role units are routed to solo scout tasks in spam
//   phase, spreading over unscouted clusters. See docs/tunables.md.
const float TUNE_SPAM_RAIDERS = 1.f;

const float TUNE_SPAM_SEND = 1.f;   // [toggle 0/1] hooks.as SpamSend: late fodder gets one fight order at their base and none after
const float TUNE_SPAM_SHELL = 1.f;   // [toggle 0/1] hooks.as SpamShellPick: late fodder moves to where fire on our structures comes from (his 11-07)
const float TUNE_WING_BUILD = 1.f;   // [toggle 0/1] air/wing.as WingShort: the armed wing's bombers/fighters unmuted on the basic plant and its escort in the fighter target (his 11-07)
const float TUNE_AIR_ARMY_CELLS = 0.f; // [toggle 0/1] air/nnair.as NaArmyCands: their ground army blobs are strike cells when no economy cell is in reach (12-03; 4v4 2-0-2, 1v1 2-4-2, left off)
const float TUNE_AIR_AA_UNLOCK = 0.f; // [toggle 0/1] air/nnair.as NaAACands: seen AA clusters offered to the bombers at their metal plus the strike they unlock (his 11-07)
const float TUNE_AIR_LATE_COPY = 0.f; // [toggle 0/1] want_plant.as AirLateCopy: a copy of the advanced air plant once its nano block is full while the wing waits (his 11-07)
const float TUNE_AIR_FULL_LOSS = 1.f; // apex-patch (local): on -- every bomber run is priced as losing the whole wing (players may hide fighters). ACCEPTED: bombers go only at targets worth more than the wing. Was 0. [toggle 0/1] air/nnair.as NaEval: a bomber run is priced at its whole wing's cost (his 11-07)
const float TUNE_WING_RULE = 1.f;    // apex-patch (local): on, so the net cannot send bombers on a strike the rule prices as losing. ACCEPTED: bombers may wait at home longer. Was: [toggle 0/1] air/nnair.as NaDecide: the net may not turn the bomber rule's WAIT into GO (his 11-07)
const float TUNE_AIR_HOLD_HOME = 1.f; // [toggle 0/1] air/update.as HoldHome: a held strike plane away from home with no orders flies home
const float TUNE_SPAM_SUICIDAL = 1.f;

// [seconds] -- A stuck unit already asked for unblocking is not re-asked for
//   this long.
const float TUNE_STUCK_RETRY = 120.f;

// [toggle 0/1] -- A GROW slot must keep the cluster aisle to a foreign def,
//   not just avoid touching it. See docs/tunables.md.
const float TUNE_AISLE_GROW = 1.f;

// [count] -- How many of one def stand together before the next starts a fresh
//   cluster elsewhere, so the whole economy is not in one spot. See docs/tunables.md.
const float TUNE_CLUSTER_N = 16.f;


// [toggle 0/1] -- THE NO-TURRET TEST (docs/doctrine.md): 1 proposes
//   no ground or AA turret at all, so radar and units are the whole defence. See
//   docs/tunables.md.
const float TUNE_DEF_OFF = 0.f;

const float TUNE_ARMY_ECO_S = 66.f;

// The economy the rear specialist names before it spends anything on war, in
//   metal/s of economic power AT NO BONUS -- EcoRoleTargetM multiplies by the
//   game's own handicap, so 250 here is 500 in a +100% game. See docs/tunables.md.
const float TUNE_ECO_TARGET_BASE = 250.f;

// The same economy for an EIGHT-player team, where the rear seat is far enough
//   from the war to spend the whole early game on it. 2026-09-14: "just let
//   it go full military and normal behavior at 1k metal instead of 2k" --
//   500 x the +100% handicap is his 1k. See docs/tunables.md.
const float TUNE_ECO_TARGET_BASE_8 = 500.f;

// Weigh a production line by how much of the map its ARMY can move around in
//   (ai.DefMapCoverage, the engine's own per-movement-type partition). See
//   docs/tunables.md.
const float TUNE_LINE_TERRAIN = 1.f;


// The production half is divided by (1 + this * matesWithIt), so at 1.0 the
//   second team copy is worth half and the third a third. See docs/tunables.md.
const float TUNE_TEAM_LINE = 1.f;

// [toggle 0/1] -- A cover pool promotes to ATTACK like stock's massing pool, so
//   a full pool leaves and home keeps what is still filling. 0: the pool never
//   converts (the pre-2026-09-12 hold). See docs/tunables.md.
const float TUNE_COVER_LEAVES = 1.f;

// [toggle 0/1] -- No more metal is posted to cover than our share of the raider
//   metal they have fielded (the AA counter's answer law). 0: the coverage
//   need alone decides, which at scale never closed. See docs/tunables.md.
const float TUNE_COVER_BY_RAID = 1.f;


// A new line escapes the copy ban only while the best combat unit it would ADD
//   is worth at least this share of the best one we already produce, and a
//   product the unit market refuses on this map (the amphib x0) prices its line
//   at nothing. 1 is parity with what we field; 0 restores the old test, which
//   asked only whether the product was new. See docs/tunables.md.

// A defence slot holds ONE building, so a tower beaten on BOTH reach and
//   killing power by a gun we can afford right now is not a cheaper option, it
//   is stranded metal (apexearth: "why build something that so quickly becomes
//   outdated?"). See docs/tunables.md.
const float TUNE_DEF_DOMINANCE = 1.f;

// Seconds of total economic power a defence building may cost and still count
//   as affordable -- the guard that stops a Pulsar we cannot pay for making
//   every tower obsolete and leaving us with nothing. See docs/tunables.md.
const float TUNE_DEF_AFFORD_S = 30.f;

// Seconds of economic power the converter burst may commit at once. See
//   docs/tunables.md.
const float TUNE_CONV_AFFORD_S = 30.f;

// [toggle 0/1] -- Count the energy draw of work already ORDERED into the pull
//   that prices energy. See docs/tunables.md.
const float TUNE_E_COMMITTED = 1.f;


// [toggle 0/1] -- Discount a plant want by the plants of ANOTHER domain
//   already under construction. See docs/tunables.md.
const float TUNE_PLANT_INFLIGHT = 1.f;

// [seconds of economic power] -- The mex-cover QUEUE JUMP only fires once the
//   tower costs less than this many seconds of total economic power. See
//   docs/tunables.md.
const float TUNE_COVER_PUSH_S = 10.f;

// [toggle 0/1] x5 -- Defence as a crutch (his 10-14): each prices one rule that
//   bypassed the draw. 0 = before. See docs/tunables.md; counted on `apex: ecodef-stat`.
const float TUNE_RADAR_PRICE = 1.f;    // radar worth what the eyes give our army and the ground it holds
const float TUNE_DEFJOIN_PRICE = 1.f;  // the defence assist offered to the draw at its price, not hoisted
const float TUNE_FIELD_PRICED = 1.f;   // the field crew's towers and radar go to the draw
const float TUNE_COVER_PRICED = 1.f;   // the coverall and base-front towers go to the draw
const float TUNE_DEF_MEASURED = 1.f;   // [toggle 0/1] defence demand on the measured attack rate, not the 1/120 s prior (his 10-15); docs/tunables.md

// [multiplier] -- What a mex UPGRADE'S extra metal stream is worth, over its
//   honest arithmetic. See docs/tunables.md.
const float TUNE_MEXUP_BOOST = 1.f;

// apex-patch (local) 224: [toggle 0/1] a T2 builder upgrades a base extractor before it builds a T2 converter, unless metal floats.
const float TUNE_MEX_FIRST = 1.f;

// apex-patch (local) 242: [toggle 0/1] 224's mex-first also fires for a T1 converter (floor too), and the candidate may be a new mex.
//   0 = 224 exactly (tier 2 only, upgrades only). Hold-out: spec 2026-12-22-apex-beat-barb-design.md.
const float TUNE_MEX_FIRST_T1 = 1.f;

// [toggle 0/1] -- Price a DUPLICATE line's throughput against the cheaper way
//   to buy the same build power. See docs/tunables.md.
const float TUNE_DUP_BP_SUBST = 1.f;

// [multiplier] -- What a plant def we RECLAIMED ON PURPOSE prices at while the
//   window below runs. See docs/tunables.md.
const float TUNE_REPLANT_DISCOUNT = 0.15f;

// [seconds] -- How long the retirement memory above holds. See docs/tunables.md.
const float TUNE_REPLANT_WINDOW_S = 600.f;

// [ratio] -- How fast a unit's -- and a plant's PRODUCTION -- value fades as
//   the share of identified enemy metal above its own tier rises. See docs/tunables.md.
const float TUNE_FOE_TIER_FADE = 1.f;

// [ratio] -- The same fade against OUR OWN fielded tier: once a T2 lab or
//   gantry stands, lower-tier units lose 1/(1+this*tiersBelow) of their worth
//   ("in late game, aside from spam we should mostly only be putting our
//   resources into T3 units and advanced air"). See docs/tunables.md.
const float TUNE_OWN_TIER_FADE = 0.8f;

// [ratio] -- Share of the SYMMETRIC enemy expectation that the defence target
//   assumes could arrive at our own base before anything has been seen. See
//   docs/tunables.md.
const float TUNE_DEF_PRIOR_SHARE = 0.35f;

// ---------------------------------------------------------------------------
// ValueOf term weights -- search scaffolding for tools/ecoclimb.py. Every
// default reproduces the unweighted formula; delete each once a value is kept.
// ---------------------------------------------------------------------------
const float TUNE_VW_WALK = 1.f;        // builder wage over the walk
const float TUNE_VW_BUILD = 1.f;       // builder wage over the build
const float TUNE_VW_DISP = 1.f;        // upgrade stream the build postpones
const float TUNE_VW_LATE = 1.f;        // the asset's own late start (gain x walk/build); 0 measured +14% eco at minute 20 but -12% army / -14% metal vs BARb (10-21), so the build half is tested alone (TUNE_LATE_BUILD)
const float TUNE_VW_FLOW = 0.6598f;        // fleet throttle from an unfunded E drain
const float TUNE_VW_ECOST = 1.f;       // the energy bill
const float TUNE_VW_FEED_BANK = 0.5f;  // share of the metal bank counted toward a build's feed
const float TUNE_VW_MCS_FROM = 0.35f;  // bank fill where metal-cost forgiveness starts
const float TUNE_VW_MCS_SPAN = 0.45f;  // bank fill over which it ramps to full
const float TUNE_VW_MCS_DEPTH = 0.8f;  // forgiveness at full ramp (cost x (1 - this))
const float TUNE_REDECIDE_S = 2.f;     // [seconds] cap on the wait after repeated young returns (the first re-decides at once) (C++ twins: apex_idle_ask_f 1, apex_idle_settle_f 2 frames)
const float TUNE_MEX_LOSS_COVER = 0.1f;  // [share] extractors killed recently / (standing + killed) at which every extractor's gun jumps the queue (his 2026-10-03)
const float TUNE_BASE_FRONT = 1.f;      // [toggle 0/1] while the enemy is aggressive, medium/heavy lasers on the base's enemy-facing rim rank with the forward line (his 2026-10-04)
const float TUNE_COM_ESCORT = 1.f;      // [toggle 0/1] while constructors are owed escorts the commander assists the nearest lab with a queue (his 2026-10-04)
const float TUNE_COM_LAB_EARLY = 1.f;    // [toggle 0/1] before our first T2 lab, while the army is under its target, the commander assists the lab with a queue (his 2026-10-04)
const float TUNE_ESCORT_CAP = 8.f;       // [count] escorts on duty at once, across all exposed constructors (stock 3; his 2026-10-04 "more escorts")
const float TUNE_ESCORTS_PER_CON = 2.f;  // [count] guards each exposed constructor is owed (was 1)

// SETTINGS ONLY THE C++ READS. Same rule as everything above: the value here is the default of apex_<name>
// (InitScript.cpp hands every TUNE_ constant to CCircuitAI::SetScriptDefaults); the comment names the read.
const float TUNE_AIR_FORM = 1.f;   // C++ only: task/fighter/BombTask.cpp:117
const float TUNE_ATTACK_SHARE = 0.34f;   // C++ only: module/MilitaryManager.cpp:2435
const float TUNE_BOMB_DIST_SCALE = 4000.f;   // C++ only: task/fighter/BombTask.cpp:784
const float TUNE_BOMB_ECO_H = 300.f;   // C++ only: task/fighter/BombTask.cpp:577
const float TUNE_BOMB_ENROUTE = 0.f;   // C++ only: task/fighter/BombTask.cpp:320
const float TUNE_BOMB_FAT_MOBILE = 4000.f;   // C++ only: task/fighter/BombTask.cpp:700
const float TUNE_BOMB_MIN_VALUE = 200.f;   // C++ only: task/fighter/BombTask.cpp:783
const float TUNE_BOMB_REVISIT_DISC = 0.2f;   // C++ only: task/fighter/BombTask.cpp:802
const float TUNE_BOMB_REVISIT_S = 90.f;   // C++ only: task/fighter/BombTask.cpp:799
const float TUNE_CON_SCRATCH_GATE = 1.f;   // C++ only: task/builder/BuilderTask.cpp:996
const float TUNE_CON_STAND_FLOOR = 0.5f;   // C++ only: task/builder/BuilderTask.cpp:970
const float TUNE_CON_STAND_HEAL = 1.f;   // C++ only: task/builder/BuilderTask.cpp:969
const float TUNE_DGUN_CLOSE_MULT = 2.f;   // C++ only: unit/action/DGunAction.cpp:84
const float TUNE_DGUN_CLOSE_WORTH = 0.f;   // C++ only: unit/action/DGunAction.cpp:168
const float TUNE_DGUN_FF = 1.f;   // C++ only: unit/action/DGunAction.cpp:104
const float TUNE_DGUN_LOG = 0.f;   // C++ only: unit/action/DGunAction.cpp:55
const float TUNE_FIGHT_TRAVEL = 1.f;   // C++ only: unit/action/MoveAction.cpp:44
const float TUNE_GHOST_PURGE_SECS = 90.f;   // C++ only: CircuitAI.cpp:1089
const float TUNE_GHOST_STALE_MIN = 15.f;   // C++ only: CircuitAI.cpp:1091
const float TUNE_HOT_RADIUS = 1000.f;   // C++ only: CircuitAI.cpp:3753
const float TUNE_IDLE_ASK_F = 1.f;   // C++ only: task/IdleTask.cpp:64 (his 11-02: a freed builder asked within 4-5 frames; was 15)
const float TUNE_IDLE_SETTLE_F = 2.f;   // C++ only: task/IdleTask.cpp:65 (was 20)
const float TUNE_INBASE_PATH = 0.f;   // C++ only: task/builder/BuilderTask.cpp:1444
const float TUNE_INTENT_HOLD = 3.f;   // C++ only: unit/CircuitUnit.cpp:532
const float TUNE_MEX_NEAREST = 0.f;   // C++ only: module/EconomyManager.cpp:1054
const float TUNE_NANO_SPACE_RECLAIM = 1.f;   // C++ only: module/FactoryManager.cpp:1526
const float TUNE_NUKE_HOME_WEIGHT = 4.f;   // C++ only: task/static/SuperTask.cpp:219
const float TUNE_ORDER_ARBITER = 0.f;   // C++ only: unit/CircuitUnit.cpp:531
const float TUNE_ORDER_DEDUPE = 0.f;   // C++ only: unit/CircuitUnit.cpp:542
const float TUNE_ORDER_TRACE = 0.f;   // C++ only: unit/CircuitUnit.cpp:490
const float TUNE_POOL_LEASH = 0.f;   // C++ only: task/fighter/DefendTask.cpp:421
const float TUNE_PREFER_TARGET = 1.f;   // C++ only: unit/CircuitUnit.cpp:1066
const float TUNE_RAID_COMMIT = 2.f;   // C++ only: task/fighter/RaidTask.cpp:338
const float TUNE_RAID_FIRST = 1.f;   // C++ only: module/MilitaryManager.cpp:2359
const float TUNE_REACH_ORDERS = 0.f;   // C++ only: unit/CircuitUnit.cpp:609
const float TUNE_RECORD_LOAD = 1.f;   // C++ only: CircuitAI.cpp:2827
const float TUNE_RECORD_PRIOR = 10.f;   // C++ only: CircuitAI.cpp:2619
const float TUNE_RECORD_WINDOW = 40.f;   // C++ only: CircuitAI.cpp:2858
const float TUNE_RETREAT_BEHIND = 600.f;   // C++ only: task/RetreatTask.cpp:218
const float TUNE_RETREAT_LOG = 0.f;   // C++ only: task/RetreatTask.cpp:258
const float TUNE_RETREAT_STAND = 0.f;   // C++ only: task/RetreatTask.cpp:611
const float TUNE_RETREAT_THREAT_MOD = 4.f;   // C++ only: task/RetreatTask.cpp:327
const float TUNE_ROAM_FRONT = 1.f;   // C++ only: task/fighter/FighterTask.cpp:381
const float TUNE_ROAM_R = 1200.f;   // C++ only: task/fighter/FighterTask.cpp:382
const float TUNE_SIDE_WITH = 1.f;   // C++ only: task/fighter/AttackTask.cpp:1024
const float TUNE_SIEGE_FIGHT = 1.f;   // C++ only: task/fighter/AntiAirTask.cpp:111
const float TUNE_SQUAD_FORM = 1.f;   // C++ only: task/fighter/AttackTask.cpp:121
const float TUNE_STOCK_STALL_ABORT = 0.f;   // C++ only: task/builder/BuilderTask.cpp:1206
const float TUNE_STOCK_STALL_WAIT = 0.f;   // C++ only: task/builder/BuilderTask.cpp:1258
const float TUNE_TARGET_VALUE = 1.f;   // C++ only: task/fighter/AttackTask.cpp:1073
const float TUNE_TASK_TRACE = 0.f;   // C++ only: task/builder/BuilderTask.cpp:446
const float TUNE_TRAVEL_LEAN = 2.f;   // [0/1/2] C++ only: unit/action/FightAction.cpp, MoveAction.cpp; 2 = also in contact (11-15 stalled pushes)
const float TUNE_TRAVEL_SAMESTEP = 0.f;   // C++ only: unit/action/FightAction.cpp:97
const float TUNE_WAKE_SPLIT = 1.f;   // C++ only: unit/CircuitUnit.cpp:210

// SETTINGS THAT WERE READ WITH A LITERAL DEFAULT (moved here 10-19 so the file holds every value).
const float TUNE_AUCTION_DIAG = 0.f;   // script: manager/brain/market/decide.as
const float TUNE_DEF_TEAMPOW_AFFORD = 1.f;   // script: manager/brain/market/protect_want.as
const float TUNE_EFLOOR_DIAG = 0.f;   // script: manager/brain/market/price.as
const float TUNE_ETA_TRACE = 0.f;   // script: manager/brain/market/decide.as
const float TUNE_FIRST_LAB = 0.f;   // script: manager/brain/market/want_plant.as
const float TUNE_GUARD_POSTS = 1.f;   // script: manager/military/guardposts.as
const float TUNE_MSTALL_PREM = 1.f;   // script: manager/brain/market/price.as
const float TUNE_NOSITE_DIAG = 0.f;   // script: manager/brain/market/protect_want.as
const float TUNE_PN_POST = 1.f;   // script: manager/military/nnpost.as
const float TUNE_POLICY = 1.f;   // script: manager/brain/market/policy.as
const float TUNE_RECLAIM_IDLE_NANO = 1.f;   // script: manager/brain/market/want_reclaim.as
const float TUNE_ROLE_FLOOR_ZERO = 1.f;   // script: manager/brain/market/production.as
const float TUNE_SPILL_OUTGROWN = 0.f;   // script: manager/brain/market/production.as
const float TUNE_TECHCAND_DIAG = 0.f;   // script: manager/brain/market/want_tech.as
const float TUNE_UNIT_COVER = 1.f;   // script: manager/brain/market/coverage.as
const float TUNE_WANTTEST = 0.f;   // script: manager/brain/market/wanttest.as
// apex-patch (local) 215: the Starlight and the Sharpshooter (role anti_heavy_ass) join the massing pool; 0 = the stock support task
const float TUNE_AHA_MASS = 1.f;
// apex-patch (local) 221: [toggle 0/1] a tech 2 outpost's crew also builds a gantry, an anti-nuke (a nuke threat known, nothing covering it) and a silo (home has one, our side of the map), one of each at most per outpost; home's anti-nuke count leaves outpost areas out. 0 = 218 as installed (apex_outpost_grow 0 or apex_outpost 0 turn it off too)
const float TUNE_OUTPOST_SUPERS = 1.f;
// apex-patch (local) 222: [toggle 0/1] an outpost by water connected to the enemy gets one shipyard of its own (only when home already owns a water plant outside every outpost, and the outpost's metal income reaches apex_outpost_wet_inc); the fleet's defend place and the sea build-out's anchor leave outpost yards alone. 0 = 221 as installed (apex_outpost_grow 0 or apex_outpost 0 turn it off too)
const float TUNE_OUTPOST_NAVAL = 1.f;
const float TUNE_OUTPOST_WET_INC = 10.f;   // [metal/s] apex-patch (local) 222: the outpost's own metal income needed before it buys a yard
const float TUNE_OUTPOST_WET_R = 900.f;    // [elmos] apex-patch (local) 222: a yard site must lie this near the outpost's centre
// apex-patch (local) 223: a seat's first this-many long-range cannons (plain and super) stand behind one of its own turrets; 0 = the old site rules
const float TUNE_LR_BEHIND_N = 5.f;
// apex-patch (local) 223: ...this far from the turret, on the side away from the enemy
const float TUNE_LR_BEHIND_D = 350.f;
// apex-patch (local) 233: [toggle 0/1] a plain long-range cannon's site must reach remembered enemy structure metal (within 0.9 of its range): 223's turret points that reach nothing are skipped, else the site walks from our base toward the nearest enemy structure to the first safe point in reach; 0 = 223 as installed
const float TUNE_LR_REACH = 1.f;
// apex-patch (local) 227: [toggle 0/1] Supreme Isthmus only: two cut-off plateaus and two underwater pairs of 2 extractors may found an outpost from 2, end at 0, crew only by path-data reach; 0 = 224 as installed
const float TUNE_OUTPOST_ISLE = 1.f;
// apex-patch (local) 228: [toggle 0/1] Supreme Isthmus only: one seat of our team per plateau (the nearest with an air plant or air constructor) orders an air constructor if it has none and claims the plateau's two extractor spots, then one anti-air tower, by force; 0 = 227 as installed (apex_outpost_isle 0 turns it off too)
const float TUNE_ISTH_PLATEAU = 1.f;
// apex-patch (local) 234: [toggle 0/1] outposts are founded and held on the team's extractors: ours and our allies' within 1,200 of each other count together, a seat founds only a group with at least one extractor of its own, never within apex_outpost_gap of an ally's published outpost, and the higher team id ends a duplicate; 0 = 233 as installed
const float TUNE_OUTPOST_TEAM = 1.f;
// apex-patch (local) 264 (spec docs/superpowers/specs/2026-12-22-apex-gantry-ground-design.md): [toggle 0/1] from its first finished T2 plant a seat holds ground at home for its own gantry (a plot with no occupants, with the door lane free), and LatheSite answers it first; 0 = 263 as installed
const float TUNE_GANT_HOLD = 1.f;
// apex-patch (local) 264: [s] the rest after a held gantry plot is dropped (or none was found) before another is tried
const float TUNE_GANT_HOLD_REST_S = 60.f;
// apex-patch (local) 264: [toggle 0/1] congift never gives away a constructor whose task is an own gantry order; 0 = 263 as installed
const float TUNE_GIFT_KEEP_GANT = 1.f;
// apex-patch (local) 260: [toggle 0/1] a seat whose commander spawned on water (home height below 0) is a sea seat: T1 yard first, naval mandate whatever the quota, own T2 yard, no land or air plant until it has won the sea; 0 = the stack as installed
const float TUNE_SEA_SEAT = 1.f;
// apex-patch (local) 260: [s] a sea seat's first plant is a yard for at most this long after the seat is known; then the rule releases
const float TUNE_SEA_SEAT_FIRST_S = 60.f;
// apex-patch (local) 260: [s] a sea seat owes its own T2 yard this long after its own T1 yard first stood
const float TUNE_SEA_T2_AFTER_S = 360.f;
// apex-patch (local) 260: [toggle 0/1] while a sea seat owns a yard it proposes no land or air plant until SeaDominant; 0 = no hold
const float TUNE_SEA_FIRST = 1.f;
// apex-patch (local) 260: [metal] a sea seat's own navy metal must reach this before it counts as having won the sea by fleet
const float TUNE_SEA_DOM_MIN = 3000.f;
// apex-patch (local) 260: own navy metal must also reach this multiple of (known enemy wet metal x answer share)
const float TUNE_SEA_DOM_RATIO = 1.5f;
// apex-patch (local) 261: [toggle 0/1] ProposeConvert offers floating and underwater converters on a water map, sited at a wet place the hand can reach (the generator ladder's rule); 0 = every floater skipped, as before
const float TUNE_SEA_CONV = 1.f;
// apex-patch (local) 262: [toggle 0/1] the generator ladder admits underwater generators (underwater fusion) on a water map, and a wet generator or converter want orders a batch of separate wet sites; 0 = as before
const float TUNE_SEA_ENERGY = 1.f;
// apex-patch (local) 262: [count] most wet sites ordered at once for a wet generator or converter want (the first plus the rest)
const float TUNE_SEA_BATCH = 4.f;
// apex-patch (local) 247 (spec docs/superpowers/specs/2026-12-22-apex-spill-sink-design.md): THE SPILL SINK, rung 1. Every switch at 0 = today's code path.
const float TUNE_SPILL = 1.f;   // [toggle 0/1] apex-patch (local) 247: a seat whose metal bank stays full (30 s EMA) is "spilling"; the four parts below read this one flag (0 = no flag, all parts as before)
const float TUNE_SPILL_ON = 0.90f;   // apex-patch (local) 247: the metal bank EMA at or above this turns the flag on
const float TUNE_SPILL_OFF = 0.80f;   // apex-patch (local) 247: the metal bank EMA under this turns the flag off (between the two it keeps its state)
const float TUNE_SPILL_CONV_STOP = 1.f;   // [toggle 0/1] apex-patch (local) 247: while spilling no new converter is proposed and the converter floor reads not short (0 = as before)
const float TUNE_SPILL_E_NOW = 1.f;   // [toggle 0/1] apex-patch (local) 247: while spilling the nano energy check reads the pull now, not the held peak (0 = peak held as before)
const float TUNE_SPILL_NANO = 1.f;   // [toggle 0/1] apex-patch (local) 247: while spilling a T2 plant wants apex_spill_nano_t2 nanos and the floor picks bare > gantry > fewest-nano T2 > largest gap (0 = as before)
const float TUNE_SPILL_NANO_T2 = 12.f;   // apex-patch (local) 247: the nanos a T2 plant (and a T2 yard, if lower) wants while its seat spills
// apex-patch (local) 248 (spec docs/superpowers/specs/2026-12-22-apex-spill-rungs-design.md): THE SPILL CLOCK and rung 2. Every switch at 0 = today's code path.
const float TUNE_SPILL_RUNG2_MIN = 2.f;   // apex-patch (local) 248: minutes the spill flag must have stood on before rung 2 (more plants) opens
const float TUNE_SPILL_RUNG3_MIN = 4.f;   // apex-patch (local) 248: the same for rung 3 (front fortification, patch 249; read by RungOpen(3))
const float TUNE_SPILL_RUNG4_MIN = 6.f;   // apex-patch (local) 248: the same for rung 4 (outposts, patch 250; read by RungOpen(4))
const float TUNE_SPILL_PLANTS = 1.f;   // [toggle 0/1] apex-patch (local) 248: rung 2: while open the spend mandate allows apex_spill_plants_inflight plants in flight, skips the income test, and picks a copy of the busiest T2 plant > a second gantry once the first has its nanos > today's pick (0 = as before)
const float TUNE_SPILL_PLANTS_INFLIGHT = 2.f;   // apex-patch (local) 248: plants the spend mandate lets be in flight while rung 2 is open
// apex-patch (local) 249 (spec docs/superpowers/specs/2026-12-22-apex-spill-rungs-design.md part 2): rung 3, the front's dome and nanos. Switch at 0 = today's code path.
const float TUNE_SPILL_FRONT = 1.f;   // [toggle 0/1] apex-patch (local) 249: rung 3: once open, 108's front zone takes up to apex_spill_hfront_max heavies, one shield dome per zone once 1 heavy or 2 screen towers stand (stacked up to apex_spill_front_domes_max under plasma fire), and construction turrets per standing structure: apex_spill_front_nanos_heavy / _light (0 = as before)
const float TUNE_SPILL_HFRONT_MAX = 8.f;   // [count] apex-patch (local) 249: most heavies in a front zone while rung 3 is open (apex_hfront_max applies when closed; the larger of the two wins)
const float TUNE_SPILL_FRONT_NANOS_HEAVY = 2.f;   // [count] apex-patch (local) 249 rework: construction turrets (ours, in reach) wanted beside each of our standing shields and heavy statics (tier 2+, long-range plasma, paralyzer and tactical-missile launchers) in the front zone (0 with the light count at 0 = no front nanos)
const float TUNE_SPILL_FRONT_NANOS_LIGHT = 1.f;   // [count] apex-patch (local) 249 rework: the same for our standing light statics (T1 and pop-up turrets)
const float TUNE_SPILL_FRONT_DOMES_MAX = 4.f;   // [count] apex-patch (local) 249 rework: most overlapping domes over the front zone while enemy plasma or artillery is known in reach of it or shelling it (1 = one dome per zone, as before)
const float TUNE_SPILL_FRONT_PULL = 150.f;   // [elmos] apex-patch (local) 249: the dome stands at the heavies' centroid pulled this far toward home
const float TUNE_SPILL_FRONT_MIN_HEAVIES = 1.f;   // [count] apex-patch (local) 249 fix: standing heavies in the zone that anchor the front's dome (was 2; 108 rarely finished one, the stack games saw heavies=0/1 throughout)
const float TUNE_SPILL_FRONT_MIN_TOWERS = 2.f;   // [count] apex-patch (local) 249 fix: with fewer heavies than that, this many standing screen towers (108's light T2 turrets) in the zone anchor the dome instead (0 = heavies only)
// apex-patch (local) 250 (spec docs/superpowers/specs/2026-12-22-apex-spill-rungs-design.md part 3): rung 4, outposts as self-sufficient bases. Switch at 0 = today's code path.
const float TUNE_SPILL_OUTPOSTS = 1.f;   // [toggle 0/1] apex-patch (local) 250: rung 4: once open, outposts take apex_spill_outpost_plants plants, apex_spill_outpost_own own constructors and apex_spill_outpost_crew of our build power (each the larger of it and today's cap), and each outpost lacking it gets, in order, a T2 plant that makes T2 constructors, a fusion-class generator, then nanos at its plants (0 = as before)
const float TUNE_SPILL_OUTPOST_PLANTS = 5.f;   // [count] apex-patch (local) 250: most plants at one outpost while rung 4 is open (apex_outpost_plants applies when closed; the larger wins)
const float TUNE_SPILL_OUTPOST_OWN = 16.f;   // [constructors] apex-patch (local) 250: most own constructors at one outpost while rung 4 is open (apex_outpost_own_max applies when closed; the larger wins)
const float TUNE_SPILL_OUTPOST_CREW = 0.40f;   // [share of build power] apex-patch (local) 250: one outpost's crew holds at most this share while rung 4 is open (apex_outpost_crew_cap applies when closed; the larger wins)
// apex-patch (local) 251 (spec docs/superpowers/specs/2026-12-22-apex-spill-rungs-design.md part 4): rung 5, overflow buys nanos, not constructors.
const float TUNE_SPILL_HANDS = 1.f;   // [toggle 0/1] apex-patch (local) 251: while rung 2 is open (it needs apex_spill_plants on) the rich-bank pull (154/169) buys no constructors at or above 180's floor (3 + income / apex_con_min_per); the nanos 247 wants take the metal, so it relies on 247's apex_spill_nano to spend it (0 = as before)
// apex-patch (local) 268: [count] a sea seat orders no plain-floor constructor from its yard (all game, 268 live fix) once it owns this many constructors (standing plus in flight); 0 = off
const float TUNE_SEA_CON_CAP = 8.f;
// apex-patch (local) 275: [toggle 0/1] a sea seat has won the sea when its navy reaches apex_sea_dom_min and no known enemy ship, sea constructor or water plant is in the water body its yard's ships reach; 0 = 260's share test
const float TUNE_SEA_DOM_BODY = 1.f;
// apex-patch (local) 275 (user: "should be at least 30,000 in case enemy drops an assisted shipyard into sea, 3000 will be overrun"): [metal] own combat ships a sea seat must field before the body rule can call the sea won
const float TUNE_SEA_DOM_BODY_MIN = 30000.f;
