--------------------------------------------------------------------------------
-- dev_tunables.lua -- let a match command line override AI combat constants.
--
-- The combat constants in CircuitAI are #defines, so testing a value meant a
-- Docker rebuild. The arena resolves a 2v2 matchup in about a minute, so the
-- build, not the measurement, was setting the pace of the experiment.
--
-- Any modoption whose name starts with apex_ is republished as a game rules
-- param of the same name. CCircuitAI::GetTunable reads it once and falls back to
-- the compiled default when the param is absent, which is every game that does
-- not set the modoption -- so this changes nothing off the bench, and nothing
-- ships to multiplayer.
--
--   python tools/run_match.py ... --modoption apex_orbit_rate=0
--
-- Every name in NAMES below, with its default and where it is read, is listed
-- in tools/dashboard_audit.py. Twelve are read by the DLL and three by AngelScript;
-- a name missing from NAMES is silently ignored, so add both together.
--------------------------------------------------------------------------------

local modOptions = Spring.GetModOptions() or {}

-- Named explicitly rather than discovered by iterating the modoptions table:
-- pairs() over it yields nothing here even though direct key access works, so a
-- prefix scan silently found no options and the gadget disabled itself.
local NAMES = {
	"apex_adv_air_income",
	"apex_afloat_land_pct",
	"apex_afloat_near",
	"apex_afloat_seen",
	"apex_afloat_streak",
	"apex_afloat_sub_cost",
	"apex_aid_fresh",
	"apex_aid_min_loss",
	"apex_aid_reach",
	"apex_air_mandatory_income",
	"apex_air_recycle",
	"apex_air_spread",
	"apex_air_station_near",
	"apex_antinuke_income",
	"apex_attack_edge",
	"apex_base_attack_infl",
	"apex_bomb_dist_scale",
	"apex_bomb_min_value",
	"apex_bomb_eco_h",       -- BombTask.cpp: seconds of a generator's energy stream added to its bomb value (300)
	"apex_build_threat_bar",
	"apex_ord_retry_s",     -- BuilderTask.cpp: seconds a builder's command queue must be empty under a live task before the task re-issues (3; 0 off)
	"apex_catalog_dump",
	"apex_decide_log",
	"apex_nn_blend",
	"apex_nn_explore",
	"apex_nn_plan_explore",
	"apex_gunp_rule",
	"apex_con_rule",
	"apex_nn_explore_team",
	"apex_plan_force", "apex_plan_explore",
	"apex_team_army", "apex_squad_form", "apex_air_form", "apex_side_with",
	"apex_nn_imitate",
	"apex_nnraid",
	"apex_elec_frame_us",
	"apex_eta_log",
	"apex_protect_field_s",
	"apex_stall_answer_s",
	"apex_stall_answer_max_e",
	"apex_unprot_discount",
	"apex_def_alpha_w",
	"apex_spot_m",
	"apex_plant_pipe",
	"apex_plant_income_per",
	"apex_pipe_latency_h",
	"apex_tech_pipe",
	"apex_e_response",
	"apex_e_bill_share",
	"apex_stock_army",
	"apex_our_air",                -- aircraft back to our air control under apex_stock_army=1
	"apex_squads",                 -- military/army/: Army + Squad own the ground army (needs apex_stock_army=1)
	"apex_space_m",
	"apex_bp_headroom",
	"apex_assist_share",
	"apex_e_stall_boost",
	"apex_bp_lookahead",
	"apex_fly_short",
	"apex_farm_back",
	"apex_e_lookahead",
	"apex_e_headroom",
	"apex_e_realize",
	"apex_energy_growth_arrive",   -- want_energy.as: charge the energy growth premium only on income that lands inside the plan's horizon (0 off)
	"apex_e_waste_worth",
	"apex_m_realize",
	"apex_m_waste_worth",
	"apex_dgun_ff",
	"apex_dgun_ff_cost",           -- DGunAction.cpp: a friendly in the beam holds the shot only if mobile and >= this metal (13000)
	"apex_def_sight_share",        -- protect_measured.as: sightings count at the recent loss share (1; 0 off)
	"apex_def_sight_floor",        -- protect_measured.as: floor of that share (0.25)
	"apex_t2_spread",              -- protect_fill.as: each nearby standing T2+ gun multiplies a T2 site's value (0.5; 1 off)
	"apex_gun_guard",              -- nnair.as: waiting gunships guard behind the front (1; 0 home as before)
	"apex_gun_guard_r",            -- nnair.as: how near a base or our front a big enemy unit must be (2500)
	"apex_gun_guard_m",            -- nnair.as: least cost of that unit (1500)
	"apex_heavy_patrol_frac",      -- nnair.as: patrol point as a fraction of home->front (0.8)
	"apex_heavy_patrol_thr",       -- nnair.as: air threat allowed at the patrol point (0.05; <0 fixed point)
	"apex_raid_big",               -- air/update.as: ally air raid metal that starts raid defence (20000)
	"apex_raid_ftr_mul",           -- production.as: fighter multiplier during raid defence (10)
	"apex_raid_hold_s",            -- air/update.as: raid defence lasts this long after the raid (30)
	"apex_lrpc_mul",               -- want_super.as: long-range plasma cannon count multiplier (2)
	"apex_anti_at_once",           -- nukes.as: nukes one anti is planned to stop at once (2)
	"apex_shield_front",           -- protect_senseprice.as: domes face their long-range guns (1; 0 stock)
	"apex_shield_shell_m",         -- protect_senseprice.as: enemy super-weapon metal in reach per dome (4600)
	"apex_shield_stack_max",       -- protect_senseprice.as: most domes at one stretch of front (4)
	"apex_lane_own",               -- posture.as: each seat holds the front nearest its own base (1; 0 one team lane)
	"apex_lane_merge_r",           -- posture.as: seats this near a lower seat's lane stand on it (1500)
	"apex_lane_choke_r",           -- posture.as: the team choke is held by a seat it lies ahead of within this (3500)
	"apex_raid_massive_m",         -- posture.as: least metal of a raid that pulls a group off its front (3000)
	"apex_raid_massive_x",         -- posture.as: and how many times what fights there already (2)
	"apex_con_escort",
	"apex_escort_max_cost",
	"apex_mex_cover_floor",
	"apex_mex_growth",
	"apex_range_worth",
	"apex_auction_diag",
	"apex_techcand_diag",
	"apex_efloor_diag",
	"apex_wanttest",
	"apex_late_build",
	"apex_task_trace",
	"apex_eco_only",
	"apex_comm_rules",
	"apex_conv_horizon",
	"apex_tech_survival",
	"apex_bp_backlog_s",
	"apex_front_line",
	"apex_standoff_cover",
	"apex_cover_push",
	"apex_comm_fight",
	"apex_speed_worth",
	"apex_los_worth",
	"apex_screen_worth",
	"apex_threat_gradient",
	"apex_reclaim_amort",
	"apex_mobile_bp_eff",
	"apex_insure_rate",
	"apex_nuke_risk",
	"apex_targfac_want",
	"apex_obsolete_ratio",
	"apex_expose_r",
	"apex_exposed_loss_s",
	"apex_enemy_prior",
	"apex_match_ratio",
	"apex_ally_share",
	"apex_army_fill_s",
	"apex_rez_horizon",
	"apex_eco_rear_margin",
	"apex_eco_safe_r",
	"apex_eco_aa_mult",
	"apex_eco_danger_m",
	"apex_line_floor",
	"apex_eco_con_keep",
	"apex_eco_leash",
	"apex_join_min_m",
	"apex_gift_army",
	"apex_line_pull",
	"apex_nano_sink_bank",
	"apex_squad_m",
	"apex_intel_rate",
	"apex_water_pct",
	"apex_big_e",
	"apex_nano_sink_m",
	"apex_fus_back",
	"apex_reclaim_age_s",
	"apex_front_n",
	"apex_eco_reach_frac",
	"apex_eco_army_min_m",
	"apex_aa_match",
	"apex_retreat_cost_scale",
	"apex_retreat_floor",
	"apex_stake_weight",
	"apex_static_guard",
	"apex_wave_meet",
	"apex_chase_min_ratio",
	"apex_comm_cloak_share",
	"apex_con_outmassed",
	"apex_conservative_hold",
	"apex_coward_rear_mod",
	"apex_def_reach_cap",
	"apex_def_site_walk",
	"apex_def_off",
	"apex_army_eco_s",
	"apex_eco_target_base",
	"apex_eco_target_base8",
	"apex_line_terrain",
	"apex_cover_leaves",
	"apex_cover_by_raid",
	"apex_team_line",
	"apex_def_dominance",
	"apex_def_afford_s",
	"apex_conv_afford_s",
	"apex_attack_share",
	"apex_raid_first",
	"apex_escort_share",
	"apex_shell_answer",
	"apex_spam_shell",
	"apex_wing_build",
	"apex_air_aa_unlock",
	"apex_air_army_cells",
	"apex_air_late_copy",
	"apex_air_full_loss",
	"apex_wing_rule",
	"apex_air_hold_home",
	"apex_dup_bp_subst",
	"apex_replant_discount",
	"apex_replant_window_s",
	"apex_e_committed",
	"apex_plant_inflight",
	"apex_cover_push_s",
	"apex_radar_price",
	"apex_defjoin_price",
	"apex_field_priced",
	"apex_cover_priced",
	"apex_def_measured",
	"apex_mexup_boost",
	"apex_foe_tier_fade",
	"apex_own_tier_fade",
	"apex_stock_stall_abort",
	"apex_stock_stall_wait",
	"apex_def_ttd_h",
	"apex_defend_home",
	"apex_dive_eco_cost",
	"apex_colossus_prey_frac",
	"apex_colossus_chaff_pen",
	"apex_dodge",
	"apex_dodge_cd",
	"apex_counter_battery",
	"apex_counter_cd",
	"apex_counter_sprint",
	"apex_standoff",
	"apex_standoff_frac",
	"apex_attack_ceiling",
	"apex_attack_threat_mod",
	"apex_dodge_sec",
	"apex_elect_rich_income",
	"apex_escort_squad_value",
	"apex_fac_queue",
	"apex_fac_queue_brain",
	"apex_feed_static_w",
	"apex_fence_loss_memory",
	"apex_flak_floor_income",
	"apex_flak_per",
	"apex_fodder_cost",
	"apex_frame_risk",
	"apex_front_band_frac",
	"apex_front_min_reach",
	"apex_front_safe_edge",
	"apex_hot_radius",
	"apex_hz_approach",
	"apex_incoming_closing",
	"apex_incoming_cost",
	"apex_incoming_danger_cost",
	"apex_incoming_danger_pad",
	"apex_incoming_notice_r",
	"apex_intel_air_income",
	"apex_kill_edge",
	"apex_kill_off_frac",    -- killingblow.as: disarm fraction of KILL_EDGE; wide band survives the retreat-zeroing dip (0.35)
	"apex_focus_finish",     -- SquadTask.cpp: 1 = rows set-target the lowest-HP enemy in reach (finish the wounded)
	"apex_brawl_pass",       -- SquadTask.cpp: 1 = rows without a range edge hand the brawl to engine auto-fight
	"apex_arc_span",         -- SquadTask.cpp: ring arc width as a fraction of pi; small = the squad fights as a fist (0.9)
	"apex_line_adapt",       -- army.as: enemy static share bends the reach composition target up (1)
	"apex_line_alloc",       -- production.as: 1 = draw within the ground line class the lab owes most metal (0)
	"apex_ally_key",         -- want_assist.as: 1 = hands go to an ally's important frame (silo, gun, launcher, Juno, anti-nuke) (1; TEST switch, 11-13)
	"apex_air_cadence_net",  -- nnair.as: 1 = the held wing's cadence launch needs a run priced at no net loss (1; TEST switch, 11-14)
	"apex_air_gun_race",     -- nnair.as NaEval: 1 = a gunship wing and the AA under it both fall as they fire (square law) instead of the AA at full fire the whole crossing (1; TEST switch, 11-14)
	"apex_con_floor_cap",    -- production.as: 1 = the con floors stop at the constructor fleet cap like the draw does (1; TEST switch, 11-14)
	"apex_protect",          -- deathledger.as ProtectMult: 1 = the army row grows while the ground power they have shown beats our team's (1; TEST switch, 11-14)
	"apex_protect_cap",      -- deathledger.as ProtectMult: the most the army row grows by (3)
	"apex_con_bare_floor",   -- production.as: below the base con floor the con floor never yields to army, so a seat can rebuild (1; TEST switch, 11-14)
	"apex_con_bare_ceiling", -- production.as: below the base con floor in T2 cons (walking + flying) the T2 con floor never yields and either lab fills it (1; TEST switch, 11-15)
	"apex_air_press_on",     -- air/update.as ReArm: a bomber wave is not recalled for losses before it reaches its cell (1; TEST switch, 11-14)
	"apex_nuke_on_ground",   -- nukes.as NukeGuessOnBaseGround: the unscouted-base guess moves off ground no walker reaches (1; TEST switch, 11-14)
	"apex_crew_one_number",  -- requests/join.as CrewCapFor: every join rung admits to the seat plan's crew the peel trims to (1; TEST switch, 11-14)
	"apex_keep_on_draw",     -- decide.as: a draw re-election keeps the job in hand unless it outbids it, like a hoist (1; TEST switch, 11-14)
	"apex_gift_own_first",   -- gift.as OwnUpgradesFirst: a seat gives away only the advanced cons beyond its own extractor-upgrade hands (1; TEST switch, 11-14)
	"apex_keep_same_job",    -- decide.as: a re-election whose winner is the building in hand keeps the job, not a re-order (1; TEST switch, 11-14)
	"apex_peel_near_done",   -- requests/peel.as CrewFinishesFirst: no peel, ring trim or energy consolidation off a site its crew finishes before a peeled hand reaches other work (1; TEST switch, 11-14)
	"apex_con_spot_count",   -- production.as ConsNeedAt: the open-spot hands are a count, not scaled by the con floor multiplier (1; TEST switch, 11-14)
	"apex_con_spare",        -- floor.as SpareHands: the con floor subtracts constructors the market had nothing for in 30 s (1; TEST switch, 11-14)
	"apex_team_front",       -- want_plant.as TeamFrontMul: a ground army plant's production half x (1 + w x AI mates with no ground plant) (1; TEST switch, 11-14)
	"apex_plant_class_army", -- want_plant.as PlantClass: a lab offering an air con stays a ground line while it fields ground combat (1; TEST switch, 11-14)
	"apex_plant_site_odds",  -- builder/events.as PlantSiteOdds: a plant priced at 1/(1+no-site deaths) (1; TEST switch, 11-14)
	"apex_test_turtle",      -- production.as + facqueue.as: 1 = TEST opponent only: plants build constructors, no fighters (0)
	"apex_mex_expose",       -- want_protect.as: per-mex floor grows with forwardness, floor*(1+fwd*this) (1.5)
	"apex_rezzer_fwd",       -- rules_rezzer.as: idle rezzer past this forward fraction retires to the haven (0.25)
	"apex_consolidate_r",    -- withdraw.as: tracked-pack distance that starts pre-contact consolidation (2000)
	"apex_consolidate_edge", -- withdraw.as: local ally metal must meet pack metal times this or fall back (1)
	"apex_kill_from",
	"apex_seen_halflife",
	"apex_commit_bail",
	"apex_retreat_behind",
	"apex_con_stand_heal",
	"apex_con_stand_floor",
	"apex_retreat_healed",
	"apex_retreat_stand",
	"apex_medic_setback",
	"apex_mex_nearest",
	"apex_draw_lane",
	"apex_draw_heal",
	"apex_retreat_log",
	"apex_kill_floor",
	"apex_kite_frac",
	"apex_kite_min_range",
	"apex_lane_behind_guns",
	"apex_lane_forward",
	"apex_lane_sticky",
	"apex_mass_cap",
	"apex_mass_cap_mult",
	"apex_mass_commit_frac",
	"apex_mass_hold_ratio",
	"apex_mass_meet_frac",
	"apex_mass_no_commit_ratio",
	"apex_mass_per_army",
	"apex_max_detour",
	"apex_max_risk",
	"apex_nearmiss_merge",
	"apex_nuke_army_min",
	"apex_nuke_home_weight",
	"apex_nuke_trade",
	"apex_oneshot_bomber_scale",
	"apex_perf",
	"apex_asprof",
	"apex_porc_obsolete_ratio",
	"apex_porc_obsolete_secs",
	"apex_push_boost",
	"apex_push_keep",
	"apex_push_min_army",
	"apex_push_quota",
	"apex_push_team_ratio",
	"apex_raid_min_early",
	"apex_raid_tau",
	"apex_reinforce_frac",
	"apex_request_drain",
	"apex_path_infl_margin",
	"apex_scout_blind_mult",
	"apex_share_airdef",
	"apex_siege",
	"apex_site_cost_per_worker",
	"apex_site_bt_per_worker",
	"apex_spam_suicidal",
	"apex_squad_retreat",
	"apex_home_stand_ratio",
	"apex_stance_aggro_army",
	"apex_stance_aggro_def",
	"apex_stance_aggro_eco",
	"apex_stance_greed_army",
	"apex_stance_greed_eco",
	"apex_stance_pressure",
	"apex_stance_rival",
	"apex_stance_seen_hi",
	"apex_stance_seen_lo",
	"apex_stance_seen_min",
	"apex_static_defense_weight",
	"apex_t1_push_edge",
	"apex_t1_push_off",
	"apex_t2_army_hold",
	"apex_t2_army_floor", -- army.as: army target while the T2 switch is on; 0 = the hard zero, 1 = hold the defensive need
	"apex_aa_fighter_share", -- production.as: share of the enemy-air AA target only a fighter can fill (0 = off, one role as before)
	"apex_com_berth", -- main.as: scale the commander threat kernel so paths and squads keep out of D-gun range (1 = off)
	"apex_unlock_afford", -- want_plant.as: discount a plant's unlock by whether the plant plus one product is reachable (0 = off)
	"apex_conv_feed_cap", -- want_energy.as: a converter can only eat the energy we make plus the bank (0 = off)
	"apex_support_per_metal", -- production.as: price a squad sensor against the cheapest source of the same sensor (0 = off)
	"apex_energy_growth_flat", -- want_energy.as: take the growth premium from the economy's appetite instead of the generator's own size (0 = off)
	"apex_bp_travel", -- production.as: discount a hand's build power by its speed against the quickest builder we own (0 = off)
	"apex_bp_vs_lathe", -- production.as: price a constructor's build-power capture against the best lathe per metal (0 = off, 1 = full)
	"apex_eta_commit_bonus", -- want_energy.as: share of the extra fleet-time a bigger reactor commits, credited to the ladder's smaller pick in the tie-break (0 = off)
	"apex_retreat_scale", -- posture.as: scale every def's retreat hp threshold (1 = config value; lower fights longer before pulling out)
	"apex_budget_after", -- decide.as: apply the budget correction to the draw ticket instead of the value the draw sharpens (0 = off)
	"apex_t2_hold_boost",
	"apex_withdraw_ally_r",
	"apex_withdraw_behind",
	"apex_withdraw_infl",
	"apex_trade_window",      -- withdraw.as: seconds the local-trade death ledger remembers (15)
	"apex_losing_trade",      -- withdraw.as: pull back when our combat metal dead nearby > theirs times this (3)
	"apex_losing_floor",      -- withdraw.as: our combat metal that must die nearby before the trade trigger speaks (250)
	"apex_withdraw_near",
	"apex_withdraw_reissue",
	"apex_range_mod",
	"apex_los_standoff",
	"apex_prefer_target",
	"apex_siege_fight",
	"apex_raid_commit",
	"apex_raid_side",
	"apex_bomb_enroute",
	"apex_mstall_prem",
	"apex_fight_travel",
	"apex_target_value",     -- Attack/DefendTask + SquadTask: targets by worth per second of fire, fire split in lethal doses (0)
	"apex_birth_defend",     -- MilitaryManager MakeTask + withdraw.as: fighters tasked under fire defend that spot; defenders hold our structures (0)
	"apex_aoe_vs_blob",      -- production.as + splash.as: ground splash units priced by the enemy their shell catches; splash demand tracks their clumped army (0)
	"apex_unit_upkeep",      -- upkeep.as + production.as: under lag every mobile unit ordered pays a slot price; cheap bodies order less (0)
	"apex_rush_aware",       -- rush.as + army.as ArmyFloor + want_tech/plant/super/energy: army floor and tech price from their walk time vs our next tier's lock (0)
	"apex_map_share",        -- mapshare.as + army.as + massing.as + plannet.as TaPick + nnraid.as + want_mex.as: under our seat share of the extractor spots, army nudge, aggression and claim value (0)
	"apex_budget_hold",      -- budget.as + production.as con floors/builder price + decide.as hoists: orders that skip the budget's draw pay mult(row)/mult(army) while army is under its share (0)
	"apex_danger_assist",    -- decide.as: under danger breach the commander and near hands assist the lab (0)
	"apex_e_hold",           -- price.as EHoldM: a build deepening the energy stall pays the work it postpones (0)
	"apex_prio_rank",        -- lift.as PrioRankPass: income handed down the ranked lathes, the rest at low build priority (0)
	"apex_breach_plant",     -- army.as BreachPlantMul: plants and tier-ups under a ground breach worth b/(b+s) (0)
	"apex_plant_lee",        -- sites.as InteriorSite: plant flank away from where their army comes in (0)
	"apex_def_spread",       -- execute.as DefSpread: guns keep half their reach from our other towers (0)
	"apex_metal_full",       -- C++ MetalManager::ParseMetalSpots: a metal map keeps its whole spot tiling (0)
	"apex_metal_box_n",      -- C++ ParseMetalSpots: lattice spots per start box on a metal map (400)
	"apex_mex_push_real",    -- econet.as EcoMexPush: extractor push scaled by the realize share (0)
	"apex_plant_choice",     -- want_plant.as: plant copy vs nano by pad-limited throughput per cost (0)
	"apex_air_escort_priced", -- air/nnair.as NaEscorted + wave.as EscortWant: escorts priced against their fighters at the cell, escort sized to them (0)
	"apex_small_hard",       -- smallhard.as + army.as ArmyFloor + production.as + nnraid.as + plannet.as TaPick + want_assist.as + comdecide.as: short path contact prices army to their strength at arrival, starves their extractors (0)
	"apex_com_home_assist",  -- decide.as: past the first plant the commander takes no job farther than 1,400 from home; a far choice becomes the lab (0)
	"apex_learned_risk",     -- risk.as: the learned job risk replaces the exposure charge and trip risk (0)
	"apex_seat_plan",        -- plan.as: the seat plan steers builders (1) or only logs (0)
	"apex_con_prio",         -- lift.as: constructors on over-share kinds work at low build priority
	"apex_plant_free",       -- want_plant.as CopyWaived: a plant copy is never refused (0)
	"apex_early_ball",       -- earlyball.as + production.as + massing.as + army.as PatrolCensus: short contact prices the cheap fast ball by the base it razes and holds the pool to that ball; field watch per metal; air scouts by the unseen metal their sweep adds (0)
	"apex_open_race",        -- openrace.as + production.as con floor/e-stall + budget.as hold ledger + DefendTask/GuardTask.cpp catchability: con vs fighter on one clock (0)
	"apex_eco_return",       -- ecoreturn.as + want_energy.as ProposeConvert/ProposeEnergy + price.as ERealizeShare/ValueOf + want_mex.as + smallhard.as/rush.as/army.as/budget.as: eco by return at the energy available, army extras by the threat arriving (0)
	"apex_expand_far",       -- expandfar.as + want_mex.as PickSpot/ProposeMex + events.as claim release + BuilderTask.cpp road + EconomyManager.cpp FindOpenMexSpot: claims priced by P(we hold it), no threat bar (0)
	"apex_com_fight",        -- comfight.as + FighterTask.cpp ScriptMove + RaidTask.cpp committed path: one fight estimate per group, engage or fall back and pool (0)
	"apex_counter_mix",      -- countermix.as + production.as draw + facqueue.as: production priced by fight value against the army we have seen, raid value where it outruns what it cannot fight (0)
	"apex_base_plan",      -- basebrain.as: the base plans every building, constructors are handed planned items (0)
	"apex_surf_dps",         -- catalog.as gSurfDps/gAirDps + every land/AA valuation + CircuitAI.cpp DpsVs (SquadTask.cpp): damage per domain, not the max of all three (0)
	"apex_focus_fire",       -- SquadTask.cpp FocusTick + FighterTask.cpp ScriptMove + Attack/Defend/RaidTask FocusHold: set targets by enemy damage removed per second of our fire, lethal doses (0)
	"apex_join_arrive",      -- requests/joinarrive.as + want_assist/decide defjoin + floor.as + want_mex JoinBig + take.as fork + rules_rezzer.as + gift.as + lift.as: a hand joins live work only for what it adds after it arrives (0)
	"apex_gather",           -- gather.as + nnraid.as + DefendTask.cpp pool join/promote + RaidTask.cpp sealed goal pack, bounded path: raid packs launch whole from the gathered raiders and keep their members (0)
	"apex_safety_net",       -- safetynet.as: pools stand at the facing edge of our ground; a breach draws them
	"apex_team_air",       -- air/teamair.as + plannet.as rule/PlanSet + production.as gunships + air/state.as + air/update.as HoldsUnit + nnair.as: priced team AIR plan, one rally, joint launch (0)
	"apex_aa_threat",        -- aathreat.as + protect_senseprice.as AA site/gain + decide.as AA panic/exposure + budget.as AIRDEF row + production.as lab AA/AASplit + hooks.as AA guard: AA where their air hurts us (0)
	"apex_lab_nano",         -- labnano.as + want_nano.as + execute.as NS_LAB: a nano at a lab priced by the army m/s it adds, bounded by income / labs less its ring (0)
	"apex_army_price",       -- labnano.as ArmyPriceGain: lab turret priced at the defence rate plus the take rate on their extractors (0)
	"apex_stall_metal",      -- want_energy.as: a stall's closes-soonest pick waits for the metal feed as well as the lathe (0)
	"apex_unstick",        -- unstick.as + nanopack.as: ordered units that do not move get nudged, pen-tested and their wall priced for self-d; nanos keep door lanes and corridors (0)
	"apex_air_every",        -- air/every.as + want_plant.as ProposePlant air gates/yield + wing.as IntelPlantToBuild + nnair.as NaCands/NaDecide + state.as Hunts + update.as Intercept + production.as fighters + decide.as: every seat's air plant priced, the wing flies what it has, fighters answer their air (0)
	"apex_unit_life",        -- air/life.as: scout/support plane gains scaled by the life our losses show
	"apex_flow_e_bill",      -- production.as opportunity floor: with metal free, the pick still pays its E bill
	"apex_nano_early",       -- sites.as PlantFrames/GantryShortSite + want_nano.as FactoryNanoShort + execute.as nano batch: T2+ plant frames take their nanos while rising (0)
	"apex_t2_eco",           -- t2eco.as + nntech.as rule + decide.as super push/next-tier hoist: the ladder's evidence for the next tier (0)
	"apex_inflight_hold",    -- price.as displacedM: a build pays for the projects in progress it holds up (0)
	"apex_income_accel",     -- floor.as IncomeAccelM: income wants credited the share of income times the in-flight gain (0)
	"apex_lab_assist",       -- want_assist.as LabAssistGuard: lab orders priced, lab guards priced by the time they save (0)
	"apex_site_cache",       -- sites.as: LatheSite/SuperSite answers cached one memo lifetime (0)
	"apex_travel_lean",      -- MoveAction/FightAction/SupportAction: walkers told 4 waypoints at once, re-ordered near the last; speed and escort only on change (1); 2 = Move/Fight also within armed reach
	"apex_catchup_wall",     -- perf.as CatchingUp: behind the server, elections budgeted per wall second (1)
	"apex_reach_orders",     -- CircuitUnit ReachOrder: a move/fight/patrol point the unit cannot reach goes to the nearest reachable one (0)
	"apex_elec_avg_us",      -- decide.as ElecFrameRoll: average election budget per frame, us (0 off)
	"apex_elec_avg_adapt",   -- decide.as ElecFrameRoll: the average budget binds only while Perf::HostShort (1)
	"apex_nn_record",        -- nnlog.as NnRecord: the per-election training record (1; his hosted lane 0)
	"apex_spill_outgrown",   -- production.as: 1 = a full bank lifts the outgrown T1 tier (the 10-18 behaviour), 0 = it stays out (0)
	"apex_reclaim_idle_nano", -- want_reclaim.as: idle nano turrets priced for reclaim (1)
	"apex_gift_stake",       -- gift.as: gifts asked only while the seat has more standing than the gap (0)
	"apex_lab_inherit",      -- want_tech.as: the advanced lab priced from its upgrades' own prices, time as a horizon share (1)
	"apex_air_feed_cap",     -- want_plant.as: air plant yield capped at spare metal (1)
	"apex_nano_upgrade",     -- want_reclaim.as: turrets guard a rising mex upgrade in reach (1)
	"apex_draw_best",        -- decide.as: builders take the best-priced want, no category draw (0)
	"apex_crew_split",       -- crew.as: field and home crews (1)
	"apex_lift_turrets", -- lift.as: transports priced on idle turrets moved (0)
	"apex_lift_hands", -- lift.as: transports fly builders to far jobs (0)
	"apex_lag_reclaim", -- want_reclaim.as: idle turrets reclaimed sooner while the host lags (1)
	"apex_air_finish", -- nnair.as: cadence launch waits for a finishing wing (1)
	"apex_nuke_blind", -- nukes.as: no re-strike on ground hit twice since its last look (1)
	"apex_nuke_landed_stop", -- nukes.as: a base volley stops at its first seen landing (1)
	"apex_air_form_fit", -- BombTask.cpp: a bomber grid shrinks its spacing to fit the target cell (1)
	"apex_planner", -- planner.as: the base planner assigns constructors (1)
	"apex_lane_reclaim", -- want_reclaim.as: idle plants in a lane priced for reclaim (1)
	"apex_air_rich",
	"apex_score_read", -- worth.as: score reads damage-only reach, volley alpha, aircraft sweep per pass (0)
	"apex_air_yield", -- production.as: air plants yield to better lines, compared on ground-hitting units (0)
	"apex_lrpc_prize", -- want_super.as: LRPC kills priced like a bomber's (1)
	"apex_spam_send", -- hooks.as: late fodder sent once at their base, never re-ordered (1)
	"apex_mex_cover_site", -- execute.as: no interior gun waived for a mex it does not cover (1)
	"apex_stock_heal", -- RetreatTask.cpp: stock wounded to a manned medic station (1)
	"apex_strike_schedule", -- strike.as: his timed play (0)
	"apex_sched_hold_min",
	"apex_sched_go_min",
	"apex_sched_hold_mod",
	"apex_sched_all",
	"apex_strike_phases", -- strike.as: RUSH as build-up, strike, tech (0)
	"apex_strike_mod", -- strike.as: attack threat modifier during the strike (0.3)
	"apex_plan_from_price", -- planprice.as: the team plays the best-priced plan (0)
	"apex_plan_price", -- planprice.as: the plan pricer runs (1)
	"apex_verbose", -- plannet.as: thinking in chat, local watch games only (0)
	"apex_produce_focus", -- strike.as: one best unit per lab in PRODUCE (0)
	"apex_produce_nocons", -- strike.as: no new constructors in PRODUCE (0)
	"apex_dyn_mod", -- strike.as: threat modifier from the balance (0)
	"apex_door_clear", -- BuilderTask.cpp: nothing in a friendly factory's doorway (1)
	"apex_lrpc_focus", -- brain/lrpc.as: the LRPC battery fires as one, armies on our half included (1)
	"apex_aa_dwell", -- nnair.as NaEval: a strike pays the AA it crosses in the cell (1)
	"apex_gun_refuse", -- RaidTask.cpp + nnair.as: gunships do not hover under AA (1)
	"apex_mex_basic", -- protect_target.as: basic mex defence with the raider buffer (1)
	"apex_hot_road_memo", -- decide.as ChargeTrip: a still-hot refused road zeroes that hand's want (1)
	"apex_air_obs_evidence", -- state.as SettleStrike: run weight by bombers sent over the planned wing (1)
	"apex_fac_lanes", -- FactoryTask.cpp: the lab site test refuses lanes and other factories' doors (1)
	"apex_forecast_log", -- forecast.as: forecast error log in real games (0)
	"apex_travel_samestep",  -- Move/FightAction: the same first waypoint is not re-sent while the unit has an order (0)
	"apex_flush_place", -- C++ BuilderTask: 2 (default since v0.5.18) lattice cells ranked by slivers and contact; 1 the old flush; 0 lattice only
	"apex_streets", -- base/grid.as + C++: 1 street grid everywhere, 2 only forward of a ground plant, block-aligned
	"apex_value_plot", -- plot.as: big eco also plots cleared core ground when it beats its legal site (0)
	"apex_t3_sink", -- production.as: the gantry takes spare metal flow even when the bank is not spilling (1)
	"apex_home_radar", -- protect_senseprice.as: a radar mast at home while home is unwatched (1)
	"apex_com_escort", -- decide.as: comescort, the commander sent to assist the lab for 60 s while the top job is no mex (1)
	"apex_hoist_waits", -- decide.as: hoists wait for a hand walking to a live job (0)
	"apex_army_one_currency", -- production.as: army products in metal/s, one currency (0)
	"apex_lab_best",         -- production.as: a lab builds its best-priced unit, not a draw (0)
	"apex_unlock_once", -- register.as: a plant is the metal unlock only once (0)
	"apex_memo_reprice", -- decide.as: memo answers shared by region, walk re-priced (0)
	"apex_reelect_ttl", -- C++ BuilderTask: re-confirm a walking builder at the price refresh, not 3 s (0)
	"apex_unit_limit",       -- decide.as ProposeStep: TEST ONLY, drop wants for a def at its unit count limit (0)
	"apex_hands_once",       -- want_plant.as HandKinOf: a plant's build-power half divided by plants of any domain already making builders of its tier (0)
	"apex_com_air",          -- comdecide.as ComAirAssess/ComAirApply + safety.as ComSelfGun: the commander answers strike air he would die to (0)
	"apex_ally_air",         -- air/update.as Intercept + aathreat.as AatRaidNow: interceptors fly to an ally's worst air-damage place, not only its home (0)
	"apex_air_answer",       -- aathreat.as raid memory/AatReach/AatNoteLoss + air/every.as EvFighterMemM + state.as HuntFighterGainFor + production.as all-quiet: fighters against the raid that hurt us, AA priced by the reach it covers (0)
	"apex_jam_sight",        -- military/jamsight.as + coverage.as ThreatAt/HazardWith/TripRiskWith + raid/guards ArmedNearM + jamsight_want.as: a suspected unseen force is priced, and sight over it bought (0)
	"apex_order_release",    -- requests/register.as + governed.as LiveOfDef/LiveCountOf + take.as + commit.as + want_super.as SuperCensus + want_plant.as unlocks + nntech.as: an order with no worker and no frame stops counting as coming (0)
	"apex_live_not_ban",     -- liveban.as + sites.as NearBlockedFor/graves + execute.as gun grave + want_mex.as spot table + stuck.as + events.as/take.as abort streak + want_tech.as UpRefused: site judgements live or priced, no clock bans (0)
	"apex_defend_engage_margin",
	"apex_defend_muster",
	"apex_defend_solo_deep",
	"apex_defend_post",
	"apex_intercept",
	"apex_guard_posts",      -- DefendTask.cpp: idle pool members stand at script-assigned posts (1)
	"apex_dgun_log",         -- DGunAction.cpp: sampled trace of the D-gun gates (0)
	"apex_defend_home_odds",
	"apex_defend_towers",
	"apex_home_muster",
	"apex_dgun_close_mult",
	"apex_dgun_close_worth",
	"apex_escort_standoff",
	"apex_con_energy_reclaim",
	"apex_ally_aggregate",
	"apex_support_radius",
	"apex_ally_converge",
	"apex_defend_aid",     -- DefendTask.cpp: a guard pool elects the fight an ally is already in (1)
	-- Army splitting: read in the fight C++ but never published, so S8 applied --
	-- they ran their defaults with no error and could not be switched off.
	-- The constructor floor (2.7 + income/44). Read in production.as but never
	-- published, so it could not be swept: apexearth 2026-09-08 "i suspect we
	-- arent making enough cons and fail to expand properly".
	"apex_con_base",
	"apex_con_per_m",
	"apex_t2_con_base",
	"apex_t2_con_per_m",
	"apex_army_split",
	"apex_split_cd",
	"apex_split_hold",
	"apex_split_margin",
	"apex_split_min_dist",
	"apex_wall_commit",
	"apex_static_plain_attack",
	"apex_medic_share",
	"apex_medic_r",
	"apex_rez_flee_s",
	"apex_rez_scan_s",
	"apex_rez_react_s",
	"apex_reclaim_energy_dist",
	-- Economy-first targeting and group sizing (2026-08-09). The first three of
	-- the fighter tunables above no longer have a reader; the fighter delta was
	-- reverted to upstream. These do.
	-- Formation-coherence A/B (2026-08-16): the per-row fragility pushback
	-- and standoff modifiers suspected of scattering the fight shape.
	"apex_fragile_standoff_scale",
	"apex_fragile_cap",
	"apex_static_commit",
	"apex_eco_unseen",
	"apex_mass_vs_army",
	"apex_mass_hold_secs",
	"apex_mass_floor",
	"apex_unseen_parity",     -- massing.as: pre-T2 enemy-army parity floor (1.2)
	"apex_press_health",      -- AttackTask: squad HP fraction below which it stops pressing (0.6)
	"apex_withdraw_odds",     -- withdraw.as: enemy-threat/our-power ratio that pulls a unit back (1.5)
	"apex_withdraw",          -- withdraw.as: master switch (1)
	"apex_defend_leash",
	"apex_hold_committed",
	"apex_wrap_edge",
	"apex_wrap_min_w",
	"apex_wrap_over",
	"apex_brawl_stand",
	"apex_wrap_arc",      -- withdraw.as: forward fraction past which a DEFEND unit on enemy ground is recalled (0.55)
	"apex_recall_home",       -- withdraw.as: master switch, ATTACK/RAID squads come home while base is under attack and no killing blow is armed (1)
	"apex_recall_home_fwd",   -- withdraw.as: forward fraction past which an ATTACK/RAID squad is recalled home (0.5)
	"apex_assemble",          -- AttackTask.cpp: pre-contact assembly gate master switch (1)
	"apex_assemble_secs",     -- AttackTask.cpp: max seconds to wait for stragglers (8)
	"apex_siege_fear_frac",   -- SquadTask.cpp: siege row's fear radius as a share of its own range (0.9)
	"apex_stance",            -- stance.as: master switch for stance budget/scout effects (1)
	"apex_stance_unheld",     -- stance.as: AGGRESSIVE only when the seen army outclasses ours or a group at home outweighs what answers it (1)
	"apex_eco_danger_force",  -- army.as: eco danger = an unheld force at home or raid pressure; 0 = the old never-arming count test (1)
	"apex_nuke_ally_ratio",   -- nukes.as: with allies under the blast, fire only at this many times their kill vs ours (5)
	"apex_retreat_cost_secs", -- posture.as: cost-vs-income no-retreat bar, 0 = off
	"apex_bleed_engage",      -- deathledger.as: caution gain per forward-bleed fraction (2)
	"apex_bleed_cap",         -- deathledger.as: caution ceiling (1.6)
	"apex_air_home_wave",     -- air: non-lead aircraft mass at home, strike as a wave (1)
	"apex_bomb_defend_aa",    -- air: enemy AA metal below which home defense may bomb armies (1000)
	"apex_bomb_fat_mobile",   -- BombTask: heavy-role mobile above this metal is always bombable (4000)
	"apex_bomb_revisit_s",    -- BombTask: seconds a committed target stays discounted for other squads (90)
	"apex_bomb_revisit_disc", -- BombTask: score multiplier at 0s since commit, fading to 1 (0.2)
	"apex_coward_hp",         -- FighterTask: hp fraction where a squad member takes the rear ring (0.6; 0=sliver only)
	"apex_squad_fall_hp",     -- SquadTask: squad falls back together when its power-weighted TOTAL hp drops under this (0.5; 0=off)
	"apex_nano_space_reclaim", -- C++: idle nanos area-reclaim features and the static reclaim task survives a full bank (1=on, 0=stock emergency-only)
	"apex_brain_nuke",        -- 1 = script nuke director owns silo targeting, 0 = C++ auto-fire
	"apex_trade_vol",         -- deathledger.as: seconds of income lost before the trade is judged (20)
	"apex_trade_bad",         -- deathledger.as: kill/loss ratio below which posture turns defensive (0.6)
	"apex_loss_army",         -- deathledger.as: army budget tilt per unit of net loss pressure (2)
	"apex_loss_army_cap",     -- deathledger.as: ceiling on the loss-driven army budget tilt (1.7)
	"apex_lane_defensive",    -- posture.as: home->enemy fraction the army holds at while trading badly (0.15)
	"apex_lane_back_step",    -- posture.as: elmos per step the anchor retreats off enemy-held ground (300)
	"apex_push_notice_r",     -- basedefence.as: distance from home inside which an approach is tracked (4500)
	"apex_charger_strike",    -- hooks.as: 1 = T3 chargers take solo base-strike tasks, 0 = massing pool
	"apex_arty_mass",         -- hooks.as: 1 = mobile artillery masses into squads as the back row, 0 = solo ArtilleryTask
	"apex_choke_gates",       -- want_protect.as: 1 = every gate of our territory is a defence-site candidate, 0 = near-anchor choke only
	"apex_def_ring",          -- want_protect.as: 1 = every open closure-ring bearing (flanks, rear) is a defence-site candidate, 0 = asset/gate/front only
	"apex_wave_conc",         -- want_protect.as: 1 = a site prices vs the enemy's whole fielded army capped by the stake behind it, 0 = per-site share only
	"apex_wall",              -- protect_wall.as: 1 = ground defence sites are wall slots on the base rim (replaces asset/front/ring candidates), 0 = old candidate set
	"apex_wall_standoff",     -- protect_wall.as: wall stands this fraction of light-tower range outside the outermost building per bearing (0.5)
	"apex_wall_pitch",        -- protect_wall.as: arc spacing between wall slots, fraction of light-tower range (1.2; <=2 keeps adjacent fields overlapping)
	"apex_wall_cluster",      -- protect_wall.as: guns per wall cluster; the saved space becomes a gap before the next cluster (3; 1 = the old even spread)
	"apex_wall_cluster_tight",-- protect_wall.as: how tightly a cluster packs, fraction of the pitch (0.5)
	"apex_wall_reach",        -- protect_wall.as: per-bearing wall radius cap, multiple of the worth-weighted RMS radius of what we own (2.5)
	"apex_wall_rear",         -- want_protect.as: share of the wall pull a directly-rear slot keeps; enemy-facing slots get full pull, tapering by bearing (0.2)
	"apex_wall_line_w",       -- want_protect.as: the front line's pull relative to the ring -- completing the line outbids deepening it (2.0)
	"apex_rez_util",          -- production.as: share of a rez bot's work rate actually delivered; the fleet saturates when have x buildPower x this covers the wreck stream (0.25)
	"apex_leak_screen_m",     -- want_protect.as: fielded army value at which the mobile screen takes over leak defence; below it every mex carries the full cover floor (800)
	"apex_air_aa_split",      -- air/state.as: 1 = strike sizes vs enemy AA divided by their base count (one raid, one base), 0 = whole-map AA census
	"apex_gate_depth",       -- want_protect.as: gate threat floor as a multiple of the arriving wave (2)
	"apex_guard_forward",     -- protect_field.as: asset guard sites stand this fraction of tower reach enemy-ward of the assets (0.5)
	"apex_con_scratch_gate",  -- BuilderTask.cpp: 1 = a scratched builder above the stand floor retreats only where danger is read, 0 = always
	"apex_t1_def_late",
	"apex_def_dps_linear",   -- protect_field.as: 1 = tower cover priced on linear surface DPS, 0 = the engine's sqrt(dps) threat (1)
	"apex_wall_efficient",   -- want_protect.as: 1 = wall slots rank towers by cover per metal, not absolute power (1)
	"apex_raider_massing",   -- hooks.as: 1 = raiders become line army at T2, 0 = they raid all game like stock (0)
	"apex_spam_raiders",     -- hooks.as: 1 = cheap raiders spot as solo scouts after T2, 0 = they keep raiding (0)
	"apex_def_outrange",     -- protect_field.as: kill power lifted by the share of attackers a tower outranges (1)
	"apex_def_kill_cap",     -- protect_field.as: 1 = a defence site's stake is capped by what the tower can kill in the exposure window
	"apex_radar_overlap",    -- want_protect.as: fraction of a standing radar's radius that blocks a new mast (0.45; was hardcoded 0.8)       -- want_protect.as: a T1 tower's gain multiplier once a standing T2 builder can make defence (0.15)
	"apex_behemoth_threat",   -- main.as: threat multiplier on corjugg so everything keeps its distance (2)
	"apex_charge_threat_mod", -- AttackTask.cpp: charge-path threat weight; bends the route around Behemoths only (0.1)
	"apex_retreat_threat_mod",-- RetreatTask.cpp: threat weight on a wounded unit's path home (4; attack squads use 2)
	"apex_kite_foe_pad",      -- SquadTask.cpp: margin over the closing enemy's range that triggers the backstep (120)
	"apex_extra_plant_army",  -- choose.as: fraction of the army budget target extras must see fed (0.85)
	"apex_eta",               -- eta.as: 0 shadow-log the ETA ladder, 1 let it re-rank the economic categories
	"apex_flank_pct",         -- AttackTask.cpp: percent of attack squads that route around a side (35)
	"apex_flank_frac",        -- AttackTask.cpp: lateral offset as fraction of the approach distance (0.45)
	"apex_flank_min_dist",    -- AttackTask.cpp: extra floor on the flank's approach length; 0 = the squad's own weapon range rules (0)
	"apex_flank_guard",       -- flankguard.as: 1 = groups stand guard at the economy's untowered approaches (0)
	"apex_def_refill",        -- protect_refill.as: 1 = a gun the enemy killed is re-offered on its gap (0)
	"apex_t2con_unlock",      -- production.as: 1 = an advanced con is priced by the upgrades it brings forward (0)
	"apex_upgrade_first",     -- roles.as: 1 = the oldest advanced hands take the best mex upgrade first (0)
	"apex_crew_elect",        -- crewelect.as: 1 = nearby hands of one def share one election's job and list (0)
	"apex_mexup_horizon",     -- price.as: 1 = a mex upgrade's walk/build cost its share of apex_payback_h (0)
	"apex_assist_eco",        -- want_assist.as: 1 = an assist on an economy frame is priced at its gain x the seconds saved (0)
	"apex_walk_forgone",      -- price.as: 1 = a builder's walk/build seconds cost its own BP x the fed metal per BP-second, not income / workers (0)
	"apex_merge_threat",      -- SquadTask.cpp: merge-line threat ceiling as fraction of combined squad power (0.5)
	"apex_merge_every",       -- SquadTask.cpp: task updates between merge attempts (8, was 32)
	"apex_attack_break",      -- AttackTask.cpp: power fraction of task peak below which the attack aborts (0.4)
	"apex_mass_vs_enemy",     -- massing.as: outmatched hold bar as share of ENEMY army power (0.5)
	"apex_assist_release",    -- rules_hold.as: surplus assisters re-enter the auction (1=on)
	"apex_peel_eco_keep",
	"apex_nano_fed_s",     -- requests.as: eco builds keep this multiple of the ETA crew before peeling (2.0)
	"apex_ghost_purge_secs",  -- CircuitAI: seconds a VISION-CONFIRMED-absent ghost survives (90)
	"apex_ghost_stale_min",   -- CircuitAI: minutes a never-re-viewed ghost survives (15)
	"apex_seen_cap_mult",     -- massing.as: enemy estimate ceiling as multiple of peak-seen-at-once (2.5)
	"apex_intercept_r",      -- air/update.as: radius of the home air-raid sensor (1400)
	"apex_intercept_min",    -- air/update.as: enemy air value that summons the pool (500)
	"apex_intercept_min_fighters", -- air/update.as: fighters held before we answer an ally (4)
	"apex_air_cover", -- air/cover.as: held fighters guard every scout, radar plane and bomber sent out (1)
	"apex_air_dominance_aa",
	"apex_air_dominance_army",
	"apex_draw_defzone",
	"apex_defzone_dynamic",
	"apex_defzone_pad",     -- rules_commander.as: health below which the commander is hand-steered away (0.55)
	"apex_lag_speed",        -- perf.as: measured sim speed below which the host counts as lagging (0.98)
	"apex_stuck_retry",      -- unblock.as: seconds before a terrain-penned unit may be re-asked for reclaim (120)
	"apex_lag_step",         -- perf.as: severity gained per still-lagging 3s window (0.34)
	"apex_unblock",
	"apex_unblock_still",
	"apex_unblock_period",
	"apex_kill_quota",
	"apex_dup_bank",
	"apex_raid_mexline",
	"apex_roam_front",
	"apex_roam_r",
	"apex_super_self_frac",
	"apex_gantry_afford_s",
	"apex_copy_overflow_m",
	"apex_con_feed_headroom",
	"apex_unit_afford_s",
	"apex_aid_respond",
	"apex_scout_over_s",
	"apex_eco_role",
	"apex_eco_force",
	"apex_eco_lean", -- army.as: a 3-4 player team's farthest seat leans eco, this share of the phase, not strict (0)
	"apex_ladder_yields", -- decide.as: the ladder's mex claim yields to a tower priced above it (0)
	"apex_bare_mex_hz", -- protect_measured.as: a bare extractor's guard on our bare extractors' death rate (0)
	"apex_inflight_ps", -- price.as: the in-flight hold under shared metal, min(cost, remaining) (0)
	"apex_persona", -- persona_style.as + persona.as: hidden team style and seat flavours (0)
	"apex_persona_force", -- persona_style.as: the team plays this style all game, -1 hidden draw (-1)
	"apex_calib_risk", -- calib.as: survival on our measured structure death rate (0)
	"apex_opp_wait", -- decide.as: the opportunity charge waits only until another hand takes the job (0)
	"apex_land_value", -- land.as: rent from the neighbours' metal per cell (0)
	"apex_nano_payback", -- want_nano.as: nanos pay the plant payback rule, gain x the share of turrets working (1)
	"apex_pn_explore", -- policy.as: training push on every network output (0)
	"apex_pn_explore_tilt", -- policy.as: training push on a choice or list option's output (0.05)
	"apex_pn_log_rate", -- policy.as: share of auction/production option calls logged (0.02)
	"apex_threat_mul", -- coverage.as: threat perception multiplier, 0 in the eco test (1)
	"apex_eco_gift", -- ecogift.as: the eco seat sends spare metal to allies who are short
	"apex_fight_whole", -- StockFight.inl: a fight weighs their whole group against all of ours that arrives with the squad
	"apex_gen_rival", -- planner.as: a generator scores against the better one a hand of ours could build
	"apex_eco_seat_t3", -- ecoseat.as: past half its growth target the eco seat builds the team gantry and its T3 (0)
	"apex_eco_seats", -- army.as: the N most sheltered seats play eco, the second on 8-player teams (2)
	"apex_eco_seat2_share", -- army.as: the second eco seat's growth target as a share of the first's (1)
	"apex_travel_lag", -- MoveAction.cpp: lean waypoints far enough ahead for speed x measured order lag (1)
	"apex_bomb_lag", -- BombTask.cpp FindTarget: a moving target weighed by splash over its walk in lag + flight (1)
	"apex_lag_behind", -- perf.as BehindS: the lag ladder holds while the order lag says we are behind the server (1)
	"apex_team_gantry", -- teamgant.as: a middle seat hosts the team's first gantry, the others pay (1)
	"apex_foe_air_mem", -- foemem.as: their planes remembered until seen dying; the fighter answer sizes on it (1)
	"apex_ftr_team", -- every.as: fighters priced on the team's whole shortfall (1)
	"apex_eco_seat_strict",   -- ecoseat.as: 1 = the growing eco seat's hands and labs take only economy (1)
	"apex_team_tech",         -- teamtech.as + gift.as: one seat techs and hands out advanced cons; the others price their own first lab down (0)
	"apex_team_pay",          -- teamtech.as: the other seats pay the tech seat's shortfall for its advanced lab and team constructors (1)
	"apex_role_share",
	"apex_flank_deep_pct",    -- AttackTask: share of flanking squads whose via sits at the MAP EDGE (35)
	"apex_def_setback",
	"apex_gantry_insure",
	"apex_offense_def_floor",
	"apex_gantry_host_inc",
	"apex_shield_cover_frac",
	"apex_shield_urgency",
	"apex_local_edge",
	"apex_local_edge_on",
	"apex_local_edge_r",
	"apex_front_band",
	"apex_front_setback",
	"apex_draw_front",
	"apex_hold_release",
	"apex_budget",
	"apex_nosite_diag", -- protect_want.as: log WHY a defence site scored zero gain (0 = off)
	"apex_com_mex_price", -- want_mex.as: what a mex spot outside the commander's leash is worth to him, 0..1 (0 = the veto)
	"apex_share_army",
	"apex_share_defence",
	"apex_share_economy",
	"apex_share_buildpower",
	"apex_unblock_test_wait",
	-- The Brain's mex upgrades (2026-08-10): how many the engine holds open.
	"apex_mexup_per_income",
	"apex_mexup_full_bonus",
	"apex_mexup_first",
	-- T3 heavies hold the defence line (2026-08-09). 0 restores stock routing:
	-- one solo CAttackTask per super, the frame it finishes.
	"apex_super_guard",
	"apex_super_cost",
	-- Reclaim our own cheap buildings to free units walled in by them
	-- (2026-08-09). 0 leaves a penned unit penned.
	"apex_unblock",
	-- Dev aid: one map marker per attack group when it first picks a target.
	-- Both default OFF in the script so nothing draws in a hosted game; these
	-- are how a dev run turns the overlay back on.
	"apex_ping",
	-- How much a never-re-seen enemy unit still counts for. 1.0 = the old
	-- behaviour, where our picture of the enemy never expires.
	"apex_ghost_weight",
	-- The golden-metric exponents (manager/brain/market/worth.as).
	"apex_worth_dps",
	"apex_worth_alpha",
	"apex_worth_hp",
	"apex_worth_range",
	"apex_worth_aoe",
	"apex_worth_cost",
	"apex_worth_diag",
	"apex_record_bite", -- market/worth.as: a type's measured damage/health record discounts its price (1)
	"apex_record_load", -- CircuitAI.cpp: 0 = start each game from a blank record, history not read (1)
	"apex_pool_leash", -- DefendTask.cpp: elmos past our staging line a gathering pool may chase (0 = off)
	"apex_evidence_shrink", -- market/worth.as: how hard a def outside its class's spread with no record is priced back to that class (0 = off)
	"apex_record_prior", -- CircuitAI.cpp: units of "justified" the record starts from (10)
	"apex_record_window", -- CircuitAI.cpp: the moving average spans this many deaths (40)
	"apex_line_abs",
	"apex_line_range_exp",
	"apex_line_median",
	"apex_aim_miss",
	-- CircuitUnit.cpp: 1 = drop a move order that is bit-identical to the one
	-- this unit is already executing. Counted either way in `apex: orders`, so
	-- a run with it off says what turning it on would buy (0).
	"apex_order_dedupe",
	"apex_order_trace",
	-- RaidTask: how much a raid party flatters its CURRENT target's distance.
	-- 1.0 = no commitment (what the nulled-out form was effectively doing).
	"apex_raid_sticky",
	-- RaidTask: multiplies how far a raid party may look for a target. 1.0 is
	-- the leader's own weapon-or-sight radius +200, i.e. only what is already
	-- in its face -- which is why 97% of target picks chose nothing.
	"apex_raid_reach",
	-- The order arbiter: a centre ranked below the one whose decision the unit
	-- is still carrying out may not overwrite it. 0 restores last-writer-wins.
	"apex_order_arbiter",
	"apex_intent_hold",
	-- SquadTask.cpp: 1 = the arc-end DISTANCE tiebreak stops reversing a row's
	-- slot assignment once it has picked a side; a real threat asymmetry still
	-- re-decides. Counted either way in `apex: order-src` (arcflip=churn/held).
	"apex_arc_sticky",
	-- SquadTask.cpp: seconds between standoff-ring re-issues (1 = shipped).
	-- Every re-issue is a forced engine re-path; this prices that against
	-- ms/frame. See docs/tunables.md.
	"apex_standoff_s",
	-- SquadTask::HoldGoal: 1 = a squad keeps the destination it is still
	-- closing on unless something is actually THERE. 0 restores the old
	-- re-elect-from-scratch behaviour, for the A/B only.
	"apex_goal_hold",
	-- CircuitUnit::IsForceUpdate: 1 = a wake armed by taking damage no longer
	-- re-opens the squad's destination question (the reaction to the hit is
	-- handled inline in OnUnitDamaged either way). 0 restores the old
	-- everything-wakes-everything signal.
	"apex_wake_split",
	-- protect_want.as: 1 = the team-best-tower discount ranks a light tower
	-- against the strongest tower we could BUY now, not the strongest that
	-- exists in any builder's list. 0 restores the old behaviour, which held
	-- the winning defence candidate at xTeamPow=0.352 all game while defHave
	-- sat at 85 against a defTarget of 3,356.
	"apex_def_teampow_afford",
	-- coverage.as: weight on MOBILE cover (posted guards) when reading how
	-- covered a place is. 1 = a guard counts like a turret (his ruling);
	-- 0 removes it, to measure whether an arriving escort is what cancels the
	-- tower the builder was already walking to.
	"apex_unit_cover",
	-- stuck.as: seconds of no movement AND no progress before the watchdog
	-- aborts a builder's task. 0 disables it. Never published until now, so
	-- every earlier "sweep" of it silently ran the 30s default (S8).
	"apex_stuck_secs",
	-- BuilderTask.cpp: 1 = a builder only skips pathing when it can already
	-- reach the site. 0 restores the in-base shortcut, which excused pathing
	-- for any build inside a 1,120-elmo radius and left builders standing up
	-- to 1,952 elmos from a job with a 112 build range.
	"apex_inbase_path",
	-- production.as: 1 = the 0.05 portfolio floor on a role's weight is NOT
	-- applied to a role whose target is zero. AA is a pure counter and is
	-- refused a baseline share by RoleTarget; the floor put it back, and the
	-- draw bought 1,500 metal of AA against an empty sky. 0 restores the floor.
	"apex_role_floor_zero",
	-- the opening lab test (2026-10-13): 1 vehicle plant first, 2 bot lab first, 0 the market
	"apex_first_lab",
	-- the posture test (2026-10-13): 0 lets the rule pick the army posture instead of the policy net
	"apex_pn_post",
}

local pending = {}
for _, k in ipairs(NAMES) do
	local raw = modOptions[k]
	if raw ~= nil and raw ~= "" then
		local n = tonumber(raw)
		if n then
			pending[k] = n
		else
			BARAI_Echo("[BARAI_TUNABLE] ignoring non-numeric " .. k .. "=" .. tostring(raw))
		end
	end
end

-- apex_worth_<unitname>: a per-def worth multiplier, one name per unit in the
-- game, so NAMES cannot enumerate them. It does not have to -- only pairs() over
-- the modoptions table is broken here (see the note above NAMES); direct key
-- access works, and UnitDefs gives us every key worth asking for.
for _, ud in pairs(UnitDefs) do
	local k = "apex_worth_" .. ud.name
	local raw = modOptions[k]
	if raw ~= nil and raw ~= "" then
		local n = tonumber(raw)
		if n then
			pending[k] = n
		else
			BARAI_Echo("[BARAI_TUNABLE] ignoring non-numeric " .. k .. "=" .. tostring(raw))
		end
	end
end

local enabled = next(pending) ~= nil

-- Telemetry goes through the log sink (dev_log_sink.lua), not the console.
local function BARAI_Echo(line)
	if GG and GG.BARAI_LOG then
		GG.BARAI_LOG(line)
	else
		Spring.Echo(line)
	end
end

function gadget:GetInfo()
	return {
		name    = "Dev Tunables",
		desc    = "Republishes apex_* modoptions as game rules params for the AI.",
		author  = "bar-ai",
		date    = "2026",
		license = "GNU GPL, v2 or later",
		-- Ahead of the AI's first frame; rules params must exist before the DLL
		-- caches them.
		layer   = -1000,
		enabled = enabled,
	}
end

if not gadgetHandler:IsSyncedCode() then
	return
end

function gadget:Initialize()
	for k, v in pairs(pending) do
		Spring.SetGameRulesParam(k, v)
		BARAI_Echo(string.format("[BARAI_TUNABLE] %s=%s", k, tostring(v)))
	end
end
