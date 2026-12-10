--------------------------------------------------------------------------------
-- dev_arena.lua -- hand both AIs an identical army and see which one fights
-- better with it.
--
-- A normal match measures fighting logic through the economy that paid for the
-- army, the build order that chose its composition and the map position it
-- arrived at. Those dominate: a side that out-produces its opponent wins the
-- fight regardless of how it micros. This gadget removes all of that. Both
-- sides get the SAME units, the SAME count, at MIRRORED positions, and the only
-- variable left is what each AI does with them.
--
-- Rounds repeat inside one match, so a five-minute run yields ~15 independent
-- samples instead of one. Sides swap positions on alternate rounds, so terrain
-- advantage at either spawn cancels out across a pair.
--
-- Installed by tools/deploy_ai.py into BAR.sdd/luarules/gadgets/. Inert unless
-- the start script sets dev_arena, so it cannot affect a normal game.
--
--   dev_arena         "1" to enable
--   dev_arena_def     unit def, or a mixed list "armrock*8,armham*6"
--                     (default armpw; bare names use dev_arena_count)
--   dev_arena_def_b   override for ally 1 only; blank = same as dev_arena_def
--   dev_arena_count   units per side per round          (default 8)
--   dev_arena_start   first spawn frame                 (default 900)
--   dev_arena_round   max frames per round              (default 1800)
--   dev_arena_gap     frames between rounds             (default 150)
--   dev_arena_sep     elmos between the two lines       (default 700)
--   dev_arena_random  "1": random rosters each round PAIR (rezbots ~30%,
--                     1-4 def types, 3-10 each, one round in three
--                     asymmetric with the short side swapping inside the
--                     pair), rounds also end on mutual disengagement, and
--                     wreckage is cleared between rounds.
--   dev_arena_pure    "1": park the commanders in the corners, paralyzed and
--                     neutral -- no economy, no building, ONLY the arena
--                     armies act. The game cannot end (they stay alive).
--
-- Output, one line per round, parsed by tools/arena.py:
--   [BARAI_ARENA] round=N ally=A team=T def=D n=K x=.. z=..
--   [BARAI_ARENA_END] round=N frames=F winner=A alive0=.. alive1=..
--                     metal0=.. metal1=.. spawn0=.. spawn1=.. flip=0|1
--
-- SCENARIO MODE (the scenario gym, results/armynet/2026-11-27-scenario-gym-design.md):
--   dev_arena_scenario  name: loads luarules/configs/arena_scenarios/<name>.lua, a table of units, buildings,
--                       health, who holds still, the end rule and the time limit, per side; each try (round)
--                       draws its jitter from dev_arena_seed + try. Sides do not flip.
--   dev_arena_seed      the jitter seed (default 1)
--   [BARAI_SCENARIO] try=N name=S seed=K frame=F
--   [BARAI_SCENARIO_END] try=N name=S frames=F result=win|loss|timeout score=X killed=.. lost=.. objective=..
--------------------------------------------------------------------------------

local modOptions = Spring.GetModOptions() or {}
local enabled = tostring(modOptions.dev_arena or "") == "1"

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
		name    = "Dev Arena",
		desc    = "Mirrored equal-army fights for AI combat benchmarking.",
		author  = "bar-ai",
		date    = "2026",
		license = "GNU GPL, v2 or later",
		layer   = 1001,
		enabled = enabled,
	}
end

if not gadgetHandler:IsSyncedCode() then
	return
end

local function opt(name, default)
	local v = modOptions[name]
	if v == nil or v == "" then
		return default
	end
	return v
end

local function optNum(name, default)
	return tonumber(opt(name, default)) or default
end

local DEF_A      = tostring(opt("dev_arena_def", "armpw"))
local DEF_B      = tostring(opt("dev_arena_def_b", ""))
if DEF_B == "" then DEF_B = DEF_A end
local COUNT      = math.floor(optNum("dev_arena_count", 8))
-- 120, was 900: "Make the first wave spawn at ~0s" -- four seconds is
-- enough for both AIs to finish init, and in pure mode nothing else needs
-- the warm-up.
local START      = math.floor(optNum("dev_arena_start", 120))
local ROUND      = math.floor(optNum("dev_arena_round", 5400))
local GAP        = math.floor(optNum("dev_arena_gap", 150))
-- 500, was 700: "They need to start a little closer to each other so
-- they'll start fighting. Sometimes they just run away from each other."
local SEP        = optNum("dev_arena_sep", 500)
-- 0 none, 1 ally 0, 2 ally 1, 3 both. CircuitAI drops a unit carrying
-- disableAiControl from its own control, so the engine's default auto-fight is
-- all that remains. Setting 3 asks whether the two AIs' ORDERS explain the
-- measured gap at all: with neither side commanding, any residual edge must
-- come from the arena itself rather than from tactics.
local NOCTRL     = math.floor(optNum("dev_arena_nocontrol", 0))

-- Spacing between neighbours in a spawn line. Wide enough that the engine does
-- not have to shove overlapping units apart on the first frame, which would
-- scatter the formation before either AI issues an order.
local PITCH = 64

local mapX = Game.mapSizeX
local mapZ = Game.mapSizeZ

local defIDs = {}   -- ally -> unitDefID
local metalOf = {}  -- ally -> metal cost per unit

local spawned = { [0] = {}, [1] = {} }  -- ally -> { unitID = true }
local roundNo = 0
local dirty = false  -- an outsider joined this round; see UnitDestroyed
local roundStart = 0
local waitUntil = START
local active = false
local flip = false
local anchorA, anchorB  -- {x, z} spawn centres, before flip

-- PURE MODE (apexearth: "they still have commanders and are building stuff.
-- So not quite what I want"): every starting unit is teleported to its own
-- map corner, permanently paralyzed and set neutral -- alive so the game
-- cannot end, invisible to targeting, building nothing. The arena armies are
-- the only actors left.
local PURE       = tostring(opt("dev_arena_pure", "")) == "1"
-- RANDOM MODE (apexearth 2026-08-29): "pick random unit defs and have them
-- fight until both sides are out of LOS of each other. Make sure to clear
-- wreckage each time. Include rezbots in some of the fights, have lots of
-- variety... don't limit to just 20v20, sometimes have one team be smaller
-- than the other, but keep it fair so it happens to both sides."
-- Rosters are generated per PAIR of rounds; the handicapped side and the
-- spawn side both swap inside the pair, so every asymmetry is mirrored.
local RANDOM     = tostring(opt("dev_arena_random", "")) == "1"
local rndPool, rezPool = {}, {}
local pairRoster, pairTotal, pairSight = nil, 0, 300
local hcFactor = 1.0
local curRoster, curTotal = {}, {}   -- ally -> roster/total this round
local spawnM = { [0] = 0, [1] = 0 }  -- metal spawned per side this round
local dealt = { [0] = 0, [1] = 0 }   -- scenario mode: damage each side's spawned units dealt this try
-- scenario mode, ally 0's units against ally 1's guns (the Fable session 11-28): the frame each unit first stood
-- inside an ally-1 armed building's weapon range, and its first shot at ally 1
local firstIn, firstShot, guns = {}, {}, {}
-- scenario.fight_log (s5, the field fight): the try's first hit between the sides, how much of ally 0 stood within 600
-- of its lead unit then, and ally 0's units that left the fight alive (in it: within FIGHT_R of an enemy unit)
local contactF, arriveStr, inFight, leftN, leftM, leftHM = nil, "", {}, 0, 0, 0
local FIGHT_R, LEAD_R, HEALTHY = 1200, 600, 0.55
-- side.together (s5): that side's scripted fight marches at its slowest unit's speed until the first hit between the
-- sides, then each unit fights at its own (the rules army gathers before it goes; a ceiling that won off stragglers
-- would teach the wrong lesson). unitID -> its own maxSpeed, elmos per frame
local slowed = {}
local pendingFight = {}   -- side.fight orders, given once our AI has let go of the units (runControl)
local CTL_DELAY = 75      -- frames after a try starts before any scripted order (the AI releases once a second)
local apartSince = -1
local roundReason = "cap"
local pureDone = false
local parked = {}   -- unitID -> true, re-stunned every second

-- SCENARIO MODE: the scenario table, this try's objective buildings and spawned metal
local SCEN_NAME  = tostring(opt("dev_arena_scenario", ""))
local SCEN_SEED  = math.floor(optNum("dev_arena_seed", 1))
local SCEN       = nil
local objective  = {}   -- unitID -> metal, the buildings whose death wins the try
local objectiveM = 0
local rngState   = 1
local CONTROL0   = tostring(opt("dev_arena_control0", ""))   -- a scripted plan for ally 0, see runControl
local SCEN_DEBUG = tostring(opt("dev_arena_debug", "")) == "1"   -- one line of LOS and command state 30 s into each try
local ARM_LABEL  = tostring(opt("dev_arena_label", ""))   -- the arm's name in [BARAI_DEFEND] when no control0 names it
local ctlSteps, ctlDone, groupOf, ctlLast = {}, {}, {}, {}   -- ctlLast: group -> its latest executed step
local ctlStarted = false   -- this try's first control pass after CTL_DELAY has cleared the AI's orders
local focusOf = {}         -- group -> the enemy its "focus" step attacks, or "ball" while none is in reach
-- DEFEND MODE (scenario.defend, the Fable session 11-30), defined after clearRound; nil for every other scenario
local spawnDefend, defendControl, defendResult, defendEnd

local function srand(s)
	rngState = (s * 2654435761) % 4294967296
	if rngState == 0 then rngState = 1 end
end

local function rnd()   -- uniform [0, 1), a plain LCG so a seed gives the same try on every run
	rngState = (rngState * 1664525 + 1013904223) % 4294967296
	return rngState / 4294967296
end

local function loadScenario(name)
	local path = "luarules/configs/arena_scenarios/" .. name .. ".lua"
	if not VFS.FileExists(path) then
		BARAI_Echo("[BARAI_SCENARIO] ERROR no file " .. path)
		return nil
	end
	local ok, t = pcall(VFS.Include, path)
	if not ok or type(t) ~= "table" or type(t.sides) ~= "table" then
		BARAI_Echo("[BARAI_SCENARIO] ERROR bad scenario " .. path .. ": " .. tostring(t))
		return nil
	end
	for ally = 0, 1 do
		local s = t.sides[ally] or {}
		for _, e in ipairs(s.units or {}) do
			if not UnitDefNames[e.def] then
				BARAI_Echo("[BARAI_SCENARIO] ERROR unknown def " .. tostring(e.def))
				return nil
			end
		end
		for _, e in ipairs(s.buildings or {}) do
			if not UnitDefNames[e.def] then
				BARAI_Echo("[BARAI_SCENARIO] ERROR unknown def " .. tostring(e.def))
				return nil
			end
		end
	end
	return t
end

local function parkStarters()
	for ally = 0, 1 do
		local corner = (ally == 0) and { 96, 96 }
				or { mapX - 96, mapZ - 96 }
		local teams = Spring.GetTeamList(ally) or {}
		for _, teamID in ipairs(teams) do
			for _, uID in ipairs(Spring.GetTeamUnits(teamID) or {}) do
				if not (spawned[0][uID] or spawned[1][uID]) then
					Spring.SetUnitPosition(uID, corner[1], corner[2])
					Spring.MoveCtrl.Enable(uID)
					Spring.MoveCtrl.SetPosition(uID, corner[1],
						Spring.GetGroundHeight(corner[1], corner[2]), corner[2])
					Spring.SetUnitNeutral(uID, true)
					parked[uID] = true
				end
			end
		end
	end
	-- "I hope we have enough storage": the only storage left is the parked
	-- commander's ~500E, and a dozen lasers drain that between top-ups.
	-- Storage itself goes huge, once.
	for _, teamID in ipairs(Spring.GetTeamList() or {}) do
		Spring.SetTeamResource(teamID, "es", 200000)
		Spring.SetTeamResource(teamID, "ms", 50000)
	end
	pureDone = true
	BARAI_Echo("[BARAI_ARENA] pure mode: starters parked and neutralized")
end

local function restun(frame)
	if frame % 10 ~= 7 then
		return
	end
	-- "give each team energy so all units have energy to fire": with the
	-- economy parked, laser weapons would starve and misreport the fight.
	-- Topping the pools to storage each second is a fusion farm with nothing
	-- on the map to target.
	for _, teamID in ipairs(Spring.GetTeamList() or {}) do
		local _, eMax = Spring.GetTeamResources(teamID, "energy")
		Spring.SetTeamResource(teamID, "e", eMax or 1000)
		local _, mMax = Spring.GetTeamResources(teamID, "metal")
		Spring.SetTeamResource(teamID, "m", mMax or 500)
	end
	for uID in pairs(parked) do
		if Spring.ValidUnitID(uID) then
			local maxH = select(2, Spring.GetUnitHealth(uID)) or 1000
			Spring.SetUnitHealth(uID, { paralyze = maxH * 100 })
		else
			parked[uID] = nil
		end
	end
end

--------------------------------------------------------------------------------

local function resolveDef(name)
	local ud = UnitDefNames[name]
	if not ud then
		BARAI_Echo("[BARAI_ARENA] ERROR unknown unit def '" .. tostring(name) .. "'")
		return nil
	end
	return ud.id, ud.metalCost
end

-- MIXED ARMIES (apexearth: "would be good if it is a variety of unit types
-- in the fights"). The def option accepts "armrock*8,armham*6,armwar*6";
-- a bare name keeps the old one-def behaviour at dev_arena_count. The line
-- spawns in the order given, so the spec controls the layout, mirrored on
-- both sides.
local rosterOf = {}   -- ally -> { {id, n, name}... }
local sideTotal = {}  -- ally -> units per spawn

-- AA-only units are dead weight in an all-ground fight ("Avoid putting AA
-- into the fights"): a unit joins the combat pool only if some weapon of
-- its can target ground -- a weapon restricted to a lone air category
-- (onlyTargets = {vtol}) does not count.
local function groundCapable(ud)
	for _, w in ipairs(ud.weapons or {}) do
		local ot = w.onlyTargets
		local aaOnly = false
		if ot then
			local n, vt = 0, false
			for cat in pairs(ot) do
				n = n + 1
				local c = string.lower(tostring(cat))
				if c == "vtol" or c == "air" then vt = true end
			end
			aaOnly = vt and n == 1
		end
		if not aaOnly then
			return true
		end
	end
	return false
end

local function buildPools()
	for id, ud in pairs(UnitDefs) do
		-- No ships and no subs: anything that REQUIRES water depth beaches
		-- itself at a land spawn ("it is very funny when boats spawn").
		-- Hovers and amphibians keep their invitations -- they can walk.
		if ud.speed and ud.speed > 0 and not ud.canFly
			and not ud.canKamikaze and (ud.kamikazeDist or 0) <= 0
			and (ud.selfDCountdown or 5) > 0
			and not (ud.customParams and ud.customParams.detonaterange)
			and (ud.minWaterDepth or 0) <= 0 then
			if ud.canResurrect then
				rezPool[#rezPool + 1] = id
			elseif ud.canAttack and ud.weapons and #ud.weapons > 0
				and groundCapable(ud)
				and not ud.isBuilder and (ud.metalCost or 0) >= 30
				and (ud.metalCost or 0) <= 2500 then
				rndPool[#rndPool + 1] = id
			end
		end
	end
	BARAI_Echo(string.format("[BARAI_ARENA] random pools: %d combat, %d rez",
		#rndPool, #rezPool))
end

local function genPairRoster()
	local roster, total, minSight = {}, 0, 1e9
	local k = math.random(2, 6)
	for _ = 1, k do
		local id = rndPool[math.random(#rndPool)]
		local ud = UnitDefs[id]
		local n = math.random(6, 20)
		roster[#roster + 1] = { id = id, n = n, name = ud.name }
		total = total + n
		local los = ud.losRadius or 300
		if los < minSight then minSight = los end
	end
	if #rezPool > 0 and math.random() < 0.3 then
		local id = rezPool[math.random(#rezPool)]
		roster[#roster + 1] = { id = id, n = math.random(2, 5),
			name = UnitDefs[id].name }
	end
	-- one round in three is asymmetric; the short side swaps inside the pair
	local f = 1.0
	local r = math.random()
	if r < 0.18 then f = 0.5 elseif r < 0.33 then f = 0.75 end
	return roster, total, minSight, f
end

local function rosterString(roster)
	local parts = {}
	for _, e in ipairs(roster) do
		parts[#parts + 1] = e.name .. "*" .. e.n
	end
	return table.concat(parts, "+")
end

local function parseRoster(spec)
	local roster, total, metal, minSight = {}, 0, 0, 1e9
	for part in tostring(spec):gmatch("[^,]+") do
		local name, cnt = part:match("^%s*([%w_]+)%s*%*%s*(%d+)%s*$")
		if not name then
			name = part:match("^%s*([%w_]+)%s*$")
			cnt = COUNT
		end
		if not name then
			return nil
		end
		local id, m = resolveDef(name)
		if not id then
			return nil
		end
		local los = UnitDefs[id].losRadius or 300
		if los < minSight then
			minSight = los
		end
		cnt = math.floor(tonumber(cnt) or COUNT)
		roster[#roster + 1] = { id = id, n = cnt, name = name }
		total = total + cnt
		metal = metal + m * cnt
	end
	if total == 0 then
		return nil
	end
	return roster, total, metal / total, minSight
end

-- The two spawn centres, offset from the map middle along the line joining the
-- start positions. Falls back to the map's long axis when start positions are
-- unavailable, which happens with some box configurations.
local function computeAnchors()
	local cx, cz = mapX / 2, mapZ / 2
	local dx, dz = 1, 0
	local p = {}
	for ally = 0, 1 do
		local teams = Spring.GetTeamList(ally)
		if teams and teams[1] then
			local x, _, z = Spring.GetTeamStartPosition(teams[1])
			if x and x > 0 then
				p[ally] = { x, z }
			end
		end
	end
	if p[0] and p[1] then
		dx, dz = p[1][1] - p[0][1], p[1][2] - p[0][2]
		local len = math.sqrt(dx * dx + dz * dz)
		if len > 1 then
			dx, dz = dx / len, dz / len
		else
			dx, dz = 1, 0
		end
	elseif mapZ > mapX then
		dx, dz = 0, 1
	end
	local h = SEP / 2
	-- x, z, the perpendicular, and the away-from-centre axis (ranks stack
	-- along it, behind the front line)
	anchorA = { cx - dx * h, cz - dz * h, -dz, dx, -dx, -dz }
	anchorB = { cx + dx * h, cz + dz * h, -dz, dx, dx, dz }
end

-- Nudge a spawn point off water or off the map edge. Units created underwater
-- would be a different fight entirely, and CreateUnit off-map silently fails.
local function landNear(x, z)
	local step = 128
	for r = 0, 8 do
		for _, d in ipairs({ { 0, 0 }, { r, 0 }, { -r, 0 }, { 0, r }, { 0, -r } }) do
			local px = math.max(256, math.min(mapX - 256, x + d[1] * step))
			local pz = math.max(256, math.min(mapZ - 256, z + d[2] * step))
			if Spring.GetGroundHeight(px, pz) > 8 then
				return px, pz
			end
		end
	end
	return math.max(256, math.min(mapX - 256, x)),
	       math.max(256, math.min(mapZ - 256, z))
end

local function spawnSide(ally, anchor, facingAway)
	local teams = Spring.GetTeamList(ally)
	local team = teams and teams[1]
	if not team then
		return 0
	end
	local px, pz, perpX, perpZ = anchor[1], anchor[2], anchor[3], anchor[4]
	local awayX, awayZ = anchor[5] or 0, anchor[6] or 0
	px, pz = landNear(px, pz)

	local n = 0
	local total = curTotal[ally]
	local i = 0
	spawnM[ally] = 0
	-- Ranked formation ("more columns of units"): roster order fills the
	-- front rank first, later ranks stack behind it away from the enemy,
	-- so the spec's first defs are the ones that meet the fight.
	local rowW = math.max(4, math.ceil(math.sqrt(total * 2.5)))
	for _, entry in ipairs(curRoster[ally]) do
		for _ = 1, entry.n do
			local rank = math.floor(i / rowW)
			local col = i % rowW
			local off = (col - (math.min(total, rowW) - 1) / 2) * PITCH
			i = i + 1
			local ux = px + perpX * off + awayX * rank * PITCH
			local uz = pz + perpZ * off + awayZ * rank * PITCH
			ux = math.max(64, math.min(mapX - 64, ux))
			uz = math.max(64, math.min(mapZ - 64, uz))
			local y = Spring.GetGroundHeight(ux, uz)
			local id = Spring.CreateUnit(entry.id, ux, y, uz, facingAway and 2 or 0, team)
			if id then
				if (NOCTRL == 3) or (NOCTRL == ally + 1) then
					Spring.SetUnitRulesParam(id, "disableAiControl", 1)
				end
				spawned[ally][id] = true
				spawnM[ally] = spawnM[ally] + (UnitDefs[entry.id].metalCost or 0)
				n = n + 1
			end
		end
	end
	BARAI_Echo(string.format(
		"[BARAI_ARENA] round=%d ally=%d team=%d def=%s n=%d x=%d z=%d",
		roundNo, ally, team, ally == 0 and DEF_A or DEF_B, n, px, pz))
	return n
end

local function aliveCount(ally)
	local n = 0
	for id in pairs(spawned[ally]) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			n = n + 1
		else
			spawned[ally][id] = nil
		end
	end
	return n
end

local function aliveMetal(ally)
	local m = 0
	for id in pairs(spawned[ally]) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			local d = Spring.GetUnitDefID(id)
			m = m + ((d and UnitDefs[d].metalCost) or 0)
		end
	end
	return m
end

-- One scenario try: every side's units and buildings at the scenario's offsets from the map centre (x along the
-- line from ally 0's start toward ally 1's, z across it), each drawn within its spread and health band from the
-- try's seed. A side marked hold is taken from AI control and stands its ground.
local function spawnScenario(frame)
	if SCEN.defend then
		return spawnDefend(frame)
	end
	srand(SCEN_SEED * 7919 + roundNo)
	groupOf, ctlDone, ctlLast, ctlStarted, focusOf = {}, {}, {}, false, {}
	ctlSteps = (CONTROL0 ~= "" and SCEN.controls and SCEN.controls[CONTROL0]) or {}
	local cx = (anchorA[1] + anchorB[1]) / 2
	local cz = (anchorA[2] + anchorB[2]) / 2
	local ax, az = anchorB[5], anchorB[6]   -- toward ally 1
	local px, pz = anchorA[3], anchorA[4]   -- across
	local jit = SCEN.jitter or 0
	objective, objectiveM = {}, 0
	dealt = { [0] = 0, [1] = 0 }
	firstIn, firstShot, guns = {}, {}, {}
	contactF, arriveStr, inFight, leftN, leftM, leftHM = nil, "", {}, 0, 0, 0
	slowed = {}
	pendingFight = {}
	local made = { [0] = 0, [1] = 0 }
	for ally = 0, 1 do
		local side = SCEN.sides[ally] or {}
		local teams = Spring.GetTeamList(ally)
		local team = teams and teams[1]
		spawnM[ally] = 0
		curTotal[ally] = 0
		if team then
			local function place(e, isBuilding)
				local n = e.n or 1
				for k = 1, n do
					local sp = e.spread or 0
					local ox = (e.x or 0) + (rnd() * 2 - 1) * (sp + jit)
					local oz = (e.z or 0) + (n > 1 and (k - (n + 1) / 2) * (e.pitch or PITCH) or 0)
						+ (rnd() * 2 - 1) * (sp + jit)
					local ux = math.max(64, math.min(mapX - 64, cx + ax * ox + px * oz))
					local uz = math.max(64, math.min(mapZ - 64, cz + az * ox + pz * oz))
					local d = UnitDefNames[e.def]
					local facing = (ally == 0) and 0 or 2
					local id = Spring.CreateUnit(d.id, ux, Spring.GetGroundHeight(ux, uz), uz, facing, team)
					if id then
						local hb = e.health or { 1, 1 }
						local h = hb[1] + (hb[2] - hb[1]) * rnd()
						local maxH = select(2, Spring.GetUnitHealth(id)) or 1
						Spring.SetUnitHealth(id, math.max(1, maxH * h))
						if (side.hold or (ally == 0 and CONTROL0 ~= "")) and not isBuilding then
							Spring.SetUnitRulesParam(id, "disableAiControl", 1)
						end
						if side.hold and not isBuilding then
							Spring.GiveOrderToUnit(id, CMD.MOVE_STATE, { 0 }, 0)
						end
						groupOf[id] = e.group or "all"
						spawned[ally][id] = true
						spawnM[ally] = spawnM[ally] + (d.metalCost or 0)
						curTotal[ally] = curTotal[ally] + 1
						made[ally] = made[ally] + 1
						if e.objective then
							objective[id] = d.metalCost or 0
							objectiveM = objectiveM + (d.metalCost or 0)
						end
					end
				end
			end
			for _, e in ipairs(side.buildings or {}) do place(e, true) end
			for _, e in ipairs(side.units or {}) do place(e, false) end
			-- side.seen = true: that side's buildings stay in the other side's sight (scouted before the try): the model's
			-- memory holds only what was in sight, and a radar dot carries no type (11-28: on radar alone it never
			-- knew the cluster was there)
			if side.seen then
				for id in pairs(spawned[ally]) do
					if UnitDefs[Spring.GetUnitDefID(id)].isBuilding then
						Spring.SetUnitLosMask(id, 1 - ally, 15)
						Spring.SetUnitLosState(id, 1 - ally, 15)
					end
				end
			end
			-- side.fight = {x, z}: that side is taken from its AI and fights its way to the point, the same every try
			if side.fight then
				local fx, fz = cx + ax * side.fight[1] + px * side.fight[2], cz + az * side.fight[1] + pz * side.fight[2]
				local ids = {}
				for id in pairs(spawned[ally]) do
					if not UnitDefs[Spring.GetUnitDefID(id)].isBuilding then
						Spring.SetUnitRulesParam(id, "disableAiControl", 1)
						ids[#ids + 1] = id
					end
				end
				pendingFight[#pendingFight + 1] = { ids = ids, x = fx, z = fz, together = side.together == true }
			end
		end
	end
	for id in pairs(spawned[1]) do
		local d = UnitDefs[Spring.GetUnitDefID(id)]
		if d and d.isBuilding and (d.maxWeaponRange or 0) > 0 then
			local x, _, z = Spring.GetUnitPosition(id)
			guns[#guns + 1] = { id = id, x = x, z = z, r = d.maxWeaponRange }
		end
	end
	BARAI_Echo(string.format("[BARAI_SCENARIO] try=%d name=%s seed=%d frame=%d spawned0=%d spawned1=%d "
		.. "metal0=%.0f metal1=%.0f objective=%.0f", roundNo, SCEN_NAME, SCEN_SEED, frame, made[0], made[1],
		spawnM[0], spawnM[1], objectiveM))
	return made[0], made[1]
end

-- SCRIPTED CONTROLS (dev_arena_control0): ally 0 taken from AI control and played by a fixed plan, to check that
-- a scenario separates a known-bad play from a known-good one before any model learns on it. The plans are the
-- scenario's own (SCEN.controls[name]): a list of steps, each {who = group, cmd = "move"|"fight"|"attack_defences"|
-- "attack_objective", at = {x, z}, after = {group, within}} run once its condition holds.
local function worldAt(o)
	local cx = (anchorA[1] + anchorB[1]) / 2
	local cz = (anchorA[2] + anchorB[2]) / 2
	return cx + anchorB[5] * o[1] + anchorA[3] * o[2], cz + anchorB[6] * o[1] + anchorA[4] * o[2]
end

local function groupUnits(g)
	local out = {}
	for id in pairs(spawned[0]) do
		if groupOf[id] == g and Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			out[#out + 1] = id
		end
	end
	return out
end

local function groupCentre(g)
	local sx, sz, n = 0, 0, 0
	for _, id in ipairs(groupUnits(g)) do
		local x, _, z = Spring.GetUnitPosition(id)
		sx, sz, n = sx + x, sz + z, n + 1
	end
	if n == 0 then return nil end
	return sx / n, sz / n
end

-- "focus": the group stands as one tight ball at `at`; while an enemy is within st.r of the ball's centre, every unit
-- attacks the one nearest that centre, re-picked each control pass (s5_even's added ceiling, the Fable session 11-28)
local function focusStep(st, units, force)
	local gx, gz = groupCentre(st.who)
	if not gx or #units == 0 then
		return
	end
	local best, bd = nil, (st.r or 700) ^ 2
	for id in pairs(spawned[1]) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			local d = UnitDefs[Spring.GetUnitDefID(id)]
			if d and d.weapons and #d.weapons > 0 then
				local x, _, z = Spring.GetUnitPosition(id)
				local dd = (x - gx) ^ 2 + (z - gz) ^ 2
				if dd <= bd then
					best, bd = id, dd
				end
			end
		end
	end
	local want = best or "ball"
	if not force and focusOf[st.who] == want then
		return
	end
	focusOf[st.who] = want
	if best then
		Spring.GiveOrderToUnitArray(units, CMD.ATTACK, { best }, 0)
	else
		local x, z = worldAt(st.at)
		Spring.GiveOrderToUnitArray(units, CMD.MOVE, { x, Spring.GetGroundHeight(x, z), z }, 0)
	end
end

local function issueStep(st, units, queue)
	if #units == 0 then
		return
	end
	if st.cmd == "focus" then
		focusStep(st, units, true)
	elseif st.cmd == "move" or st.cmd == "fight" then
		local x, z = worldAt(st.at)
		local c = (st.cmd == "move") and CMD.MOVE or CMD.FIGHT
		Spring.GiveOrderToUnitArray(units, c, { x, Spring.GetGroundHeight(x, z), z }, queue and { "shift" } or 0)
	else
		-- attack every target of the kind in turn, the nearest first (units stop at their own range)
		local targets = {}
		for id in pairs(spawned[1]) do
			local d = UnitDefs[Spring.GetUnitDefID(id) or -1]
			local armed = d and d.weapons and #d.weapons > 0
			if Spring.ValidUnitID(id) and ((st.cmd == "attack_defences" and armed and (d.speed or 0) == 0)
					or (st.cmd == "attack_objective" and objective[id])) then
				targets[#targets + 1] = id
			end
		end
		local gx, gz = groupCentre(st.who)
		if gx then
			table.sort(targets, function(a, b)
				local ax, _, az = Spring.GetUnitPosition(a)
				local bx, _, bz = Spring.GetUnitPosition(b)
				return (ax - gx) ^ 2 + (az - gz) ^ 2 < (bx - gx) ^ 2 + (bz - gz) ^ 2
			end)
		end
		for k, t in ipairs(targets) do
			Spring.GiveOrderToUnitArray(units, CMD.ATTACK, { t }, (k > 1 or queue) and { "shift" } or 0)
		end
	end
end

local function runControl(frame)
	-- no scripted order before our AI has let go of the try's new units: it releases a hands-off unit once a second,
	-- and the release can clear an order given before it (11-28: in s1 the scripted plays won try 1, then stood idle
	-- with empty queues in most later tries, by where each try's start fell in that second)
	if frame - roundStart < CTL_DELAY then
		return
	end
	if SCEN.defend then
		return defendControl(frame)
	end
	for _, pf in ipairs(pendingFight) do
		Spring.GiveOrderToUnitArray(pf.ids, CMD.FIGHT, { pf.x, Spring.GetGroundHeight(pf.x, pf.z), pf.z }, 0)
		if pf.together then
			local own, slow = {}, math.huge
			for _, id in ipairs(pf.ids) do
				local mt = Spring.ValidUnitID(id) and Spring.GetUnitMoveTypeData(id)
				if mt and mt.maxSpeed and mt.maxSpeed > 0 then
					own[id] = mt.maxSpeed
					slow = math.min(slow, mt.maxSpeed)
				end
			end
			local n = 0
			for id, sp in pairs(own) do
				local ok = pcall(Spring.MoveCtrl.SetGroundMoveTypeData, id, { maxSpeed = slow, maxWantedSpeed = slow })
				if ok then
					slowed[id] = sp
					n = n + 1
				end
			end
			BARAI_Echo(string.format("[BARAI_SCENARIO] try=%d together: %d of %d units at %.1f elmos/s", roundNo, n,
				#pf.ids, (slow < math.huge) and slow * 30 or -1))
		end
	end
	pendingFight = {}
	if CONTROL0 ~= "" and not ctlStarted then
		-- before letting a new unit go, our AI may give it an order of its own; a group with no step yet would follow
		-- it away (11-28: in s3 group A walked off while B waited at the gather point). Clear them all once.
		ctlStarted = true
		local all = {}
		for id in pairs(spawned[0]) do
			if Spring.ValidUnitID(id) and not UnitDefs[Spring.GetUnitDefID(id)].isBuilding then
				all[#all + 1] = id
			end
		end
		Spring.GiveOrderToUnitArray(all, CMD.STOP, {}, 0)
	end
	for i, st in ipairs(ctlSteps) do
		if not ctlDone[i] then
			local ready = true
			if st.after then
				local ax, az = groupCentre(st.after[1])
				local bx, bz = groupCentre(st.who)
				ready = ax and bx and ((ax - bx) ^ 2 + (az - bz) ^ 2 <= st.after[2] ^ 2) or false
			end
			if ready then
				ctlDone[i] = true
				ctlLast[st.who] = i
				issueStep(st, groupUnits(st.who), st.queue)
			end
		end
	end
	-- a group's units with an empty queue get its latest step again (11-28: in s3 an order was lost now and then, and
	-- the group stood the whole try)
	for g, i in pairs(ctlLast) do
		if ctlSteps[i].cmd == "focus" then
			local units = groupUnits(g)
			focusStep(ctlSteps[i], units, false)
			local idle = {}
			for _, id in ipairs(units) do
				local q = Spring.GetUnitCommands(id, 1)
				if type(q) == "table" and #q == 0 and focusOf[g] ~= "ball" then
					idle[#idle + 1] = id
				end
			end
			if #idle > 0 then
				Spring.GiveOrderToUnitArray(idle, CMD.ATTACK, { focusOf[g] }, 0)
			end
		else
			local idle = {}
			for _, id in ipairs(groupUnits(g)) do
				local q = Spring.GetUnitCommands(id, 1)
				if type(q) == "table" and #q == 0 then
					idle[#idle + 1] = id
				end
			end
			issueStep(ctlSteps[i], idle, false)
		end
	end
end

-- every half second: ally 0's mobile units not yet inside a live ally-1 gun's weapon range are checked against them
local function markEntries(frame)
	if #guns == 0 then
		return
	end
	for id in pairs(spawned[0]) do
		if not firstIn[id] and Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			local d = UnitDefs[Spring.GetUnitDefID(id)]
			if d and not d.isBuilding then
				local x, _, z = Spring.GetUnitPosition(id)
				for _, gn in ipairs(guns) do
					if Spring.ValidUnitID(gn.id) and not Spring.GetUnitIsDead(gn.id)
							and (x - gn.x) ^ 2 + (z - gn.z) ^ 2 <= gn.r ^ 2 then
						firstIn[id] = frame
						break
					end
				end
			end
		end
	end
end

-- the entries summary for the try's end line: units that entered, shot from outside first, waited inside before the
-- first shot (median s), entered and never shot, and the largest number entering within any 5 s (and its share)
local function entrySummary(frame)
	local times, waits, outside, noshot = {}, {}, 0, 0
	for id, fi in pairs(firstIn) do
		times[#times + 1] = fi
		local fs = firstShot[id]
		if fs and fs < fi then
			outside = outside + 1
		elseif fs then
			waits[#waits + 1] = (fs - fi) / 30
		else
			noshot = noshot + 1
		end
	end
	table.sort(times)
	table.sort(waits)
	local wave, j = 0, 1
	for i = 1, #times do
		while times[i] - times[j] > 150 do j = j + 1 end
		wave = math.max(wave, i - j + 1)
	end
	local med = (#waits > 0) and waits[math.floor((#waits + 1) / 2)] or -1
	return string.format("entered=%d shot_outside=%d inwait_med=%.1f noshot=%d wave5=%d wave5_share=%.2f",
		#times, outside, med, noshot, wave, (#times > 0) and wave / #times or 0)
end

local function mobilesOf(ally)
	local out = {}
	for id in pairs(spawned[ally]) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			local d = UnitDefs[Spring.GetUnitDefID(id)]
			if d and not d.isBuilding and (d.speed or 0) > 0 then
				local x, _, z = Spring.GetUnitPosition(id)
				out[#out + 1] = { id = id, x = x, z = z, m = d.metalCost or 0 }
			end
		end
	end
	return out
end

-- at the first hit: ally 0's units and metal within LEAD_R of its unit nearest the enemy's centre (trickle-in shows as
-- a small share)
local function arrivalAt()
	local ours, theirs = mobilesOf(0), mobilesOf(1)
	if #ours == 0 or #theirs == 0 then
		return "arrive600=0/0 arrive600_m=0.00"
	end
	local ex, ez = 0, 0
	for _, u in ipairs(theirs) do ex, ez = ex + u.x / #theirs, ez + u.z / #theirs end
	local lead, best = ours[1], math.huge
	for _, u in ipairs(ours) do
		local d2 = (u.x - ex) ^ 2 + (u.z - ez) ^ 2
		if d2 < best then lead, best = u, d2 end
	end
	local n, m, tm = 0, 0, 0
	for _, u in ipairs(ours) do
		tm = tm + u.m
		if (u.x - lead.x) ^ 2 + (u.z - lead.z) ^ 2 <= LEAD_R ^ 2 then n, m = n + 1, m + u.m end
	end
	return string.format("arrive600=%d/%d arrive600_m=%.2f", n, #ours, (tm > 0) and m / tm or 0)
end

-- every 10 s from the first hit: an ally-0 unit in the fight at the last sample and out of it now, alive, has left
-- it; healthy when it had more than HEALTHY of its hp then (our AI's fighter retreat point; model-held units have none)
local function sampleLeaving()
	local theirs = mobilesOf(1)
	local now = {}
	for _, u in ipairs(mobilesOf(0)) do
		local near = false
		for _, e in ipairs(theirs) do
			if (u.x - e.x) ^ 2 + (u.z - e.z) ^ 2 <= FIGHT_R ^ 2 then near = true break end
		end
		local hp, maxH = Spring.GetUnitHealth(u.id)
		if near then
			now[u.id] = (hp and maxH and maxH > 0) and hp / maxH or 1
		elseif inFight[u.id] then
			leftN, leftM = leftN + 1, leftM + u.m
			if inFight[u.id] > HEALTHY then leftHM = leftHM + u.m end
		end
	end
	inFight = now
end

local function fightSummary()
	return string.format(" contact_s=%.1f %s left_n=%d left_m=%.0f left_healthy_m=%.0f",
		contactF and (contactF - roundStart) / 30 or -1, (arriveStr ~= "") and arriveStr or "arrive600=0/0 arrive600_m=0.00",
		leftN, leftM, leftHM)
end

local function armedAlive(ally)
	local n = 0
	for id in pairs(spawned[ally]) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			local d = UnitDefs[Spring.GetUnitDefID(id)]
			if d and (d.speed or 0) > 0 and d.weapons and #d.weapons > 0 then
				n = n + 1
			end
		end
	end
	return n
end

local function objectiveLeft()
	local m = 0
	for id, metal in pairs(objective) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			m = m + metal
		end
	end
	return m
end

-- the try's result by the scenario's rule; nil while it runs
local function scenarioResult(frame)
	if SCEN.defend then
		return defendResult(frame)
	end
	local rule = SCEN.result or "wipe"
	if armedAlive(0) == 0 then
		return "loss"
	end
	if rule == "objective" and objectiveM > 0 and objectiveLeft() == 0 then
		return "win"
	end
	if rule == "wipe" and armedAlive(1) == 0 then
		return "win"
	end
	if frame - roundStart >= ROUND then
		return (rule == "survive") and "win" or "timeout"
	end
	return nil
end

local function clearRound()
	for ally = 0, 1 do
		for id in pairs(spawned[ally]) do
			if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
				Spring.DestroyUnit(id, false, true)
			end
		end
		spawned[ally] = {}
	end
	-- "Make sure to clear wreckage each time" -- corpses from the last round
	-- feed rezbots and reclaim, and block the next spawn line.
	if anchorA and anchorB then
		local cx = (anchorA[1] + anchorB[1]) / 2
		local cz = (anchorA[2] + anchorB[2]) / 2
		local R = SEP + 1800 + ((SCEN and SCEN.defend) and 6000 or 0)   -- defend tries spread wider
		for _, fid in ipairs(Spring.GetFeaturesInRectangle(
				cx - R, cz - R, cx + R, cz + R) or {}) do
			Spring.DestroyFeature(fid)
		end
	end
end

local function endScenario(frame, result)
	if SCEN.defend then
		return defendEnd(frame)
	end
	local lost = spawnM[0] - aliveMetal(0)
	local killed = spawnM[1] - aliveMetal(1)
	local objKilled = objectiveM - objectiveLeft()
	local score = (SCEN.score == "objective_minus_lost") and (objKilled - lost) or (killed - lost)
	BARAI_Echo(string.format(
		"[BARAI_SCENARIO_END] try=%d name=%s frames=%d result=%s score=%.0f killed=%.0f lost=%.0f "
		.. "objective=%.0f/%.0f alive0=%d alive1=%d dealt0=%.0f dealt1=%.0f %s clean=%d%s",
		roundNo, SCEN_NAME, frame - roundStart, result, score, killed, lost, objKilled, objectiveM,
		armedAlive(0), armedAlive(1), dealt[0], dealt[1], entrySummary(frame), dirty and 0 or 1,
		SCEN.fight_log and fightSummary() or ""))
	clearRound()
	active = false
	waitUntil = frame + GAP
end

--------------------------------------------------------------------------------
-- DEFEND MODE (scenario.defend; the Fable session 11-30): does sending the army to a costly building under attack pay,
-- and in which cells? One costly building of ally 0 at the home end; ally 0's army posted away from it, on the flank
-- away from the attack, at a travel time set against the attacker's (timing: seconds after the attacker's arrival);
-- ally 1's group, its metal a multiple of the building's cost, walks at it from a random bearing within `arc` of the
-- line toward ally 1, and in a `feint` share of tries turns back at `feint_at`. Ally 0's army is a multiple of the
-- attacker's metal, the same unit type. Ally 0 is played by the arm (dev_arena_control0): held stands at its post;
-- sent fights to the building with all of it; matched sends the units nearest the building until their metal reaches
-- the attacker's, the rest stand. The fight ends when the attackers are dead or back out at 0.9 of their start
-- distance, the building is dead, or fight_s passes (the trade is taken then and the attackers removed); the sent
-- survivors then walk back to their posts, and the try ends when 80% of them are within return_r or return_s passes.
-- The cell cycles with the try number, so arms run with the same seed meet the same tries.
local dt = nil

local function aliveIds(ids)
	local out = {}
	for _, id in ipairs(ids) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			out[#out + 1] = id
		end
	end
	return out
end

local function idsMetal(ids)
	local m = 0
	for _, id in ipairs(ids) do
		m = m + (UnitDefs[Spring.GetUnitDefID(id)].metalCost or 0)
	end
	return m
end

local function idsCentre(ids)
	local sx, sz, n = 0, 0, 0
	for _, id in ipairs(ids) do
		local x, _, z = Spring.GetUnitPosition(id)
		sx, sz, n = sx + x, sz + z, n + 1
	end
	if n == 0 then return nil end
	return sx / n, sz / n
end

local function defendCell(n)
	local D = SCEN.defend
	local nt, ns, no = #D.timing, #D.size, #D.ours
	-- engage.mults (the engaged grid): the post fight's size is a fourth dimension of the cell
	local ne = (D.engage and D.engage.mults) and #D.engage.mults or 1
	local c = (n - 1) % (nt * ns * no * ne)
	return c % nt + 1, math.floor(c / nt) % ns + 1, math.floor(c / (nt * ns)) % no + 1, c,
		math.floor(c / (nt * ns * no)) % ne + 1
end

-- n units of def in a square block centred on (x, z), rows along (rx, rz)
local function spawnBlock(team, ally, def, n, x, z, rx, rz)
	local ids = {}
	local side = math.ceil(math.sqrt(n))
	local jit = SCEN.jitter or 0
	for k = 0, n - 1 do
		local o1 = (k % side - (side - 1) / 2) * PITCH
		local o2 = (math.floor(k / side) - (side - 1) / 2) * PITCH
		local ux = math.max(64, math.min(mapX - 64, x + rx * o1 - rz * o2 + (rnd() * 2 - 1) * jit))
		local uz = math.max(64, math.min(mapZ - 64, z + rz * o1 + rx * o2 + (rnd() * 2 - 1) * jit))
		local id = Spring.CreateUnit(def.id, ux, Spring.GetGroundHeight(ux, uz), uz, (ally == 0) and 0 or 2, team)
		if id then
			-- ally 1 is always scripted; ally 0 only under a scripted arm (no arm: our AI, or the model through it)
			if ally == 1 or CONTROL0 ~= "" then
				Spring.SetUnitRulesParam(id, "disableAiControl", 1)
			end
			spawned[ally][id] = true
			ids[#ids + 1] = id
		end
	end
	return ids
end

spawnDefend = function(frame)
	local D = SCEN.defend
	srand(SCEN_SEED * 7919 + roundNo)
	dt = nil
	local ti, si, oi, cell, ei = defendCell(roundNo)
	local tl0, tl1 = Spring.GetTeamList(0), Spring.GetTeamList(1)
	local team0, team1 = tl0 and tl0[1], tl1 and tl1[1]
	if not team0 or not team1 then
		return 0, 0
	end
	local cx, cz = (anchorA[1] + anchorB[1]) / 2, (anchorA[2] + anchorB[2]) / 2
	local ax, az = anchorB[5], anchorB[6]
	local px, pz = anchorA[3], anchorA[4]
	local bdef, udef = UnitDefNames[D.building], UnitDefNames[D.unit]
	local bx, bz = landNear(cx + ax * (D.home or -1800), cz + az * (D.home or -1800))
	local th = math.rad((rnd() * 2 - 1) * (D.arc or 60))
	local feint = rnd() < (D.feint or 0.25)
	local dx, dz = ax * math.cos(th) + px * math.sin(th), az * math.cos(th) + pz * math.sin(th)
	local ph = ((th >= 0) and -1 or 1) * math.rad(D.post_deg or 70)
	local ox, oz = ax * math.cos(ph) + px * math.sin(ph), az * math.cos(ph) + pz * math.sin(ph)
	local v = math.max(udef.speed or 1, 1)   -- elmos per second
	local Da = D.attack_dist or 2000
	local Do = math.max(D.min_post or 400, v * (Da / v + D.timing[ti]))
	local ex, ez = landNear(bx + dx * Da, bz + dz * Da)
	local qx, qz = landNear(bx + ox * Do, bz + oz * Do)
	local nA = math.max(1, math.floor(D.size[si] * bdef.metalCost / udef.metalCost + 0.5))
	local nO = math.max(1, math.floor(nA * D.ours[oi] + 0.5))
	local bid = Spring.CreateUnit(bdef.id, bx, Spring.GetGroundHeight(bx, bz), bz, 0, team0)
	if not bid then
		return 0, 0
	end
	spawned[0][bid] = true
	local ours = spawnBlock(team0, 0, udef, nO, qx, qz, -oz, ox)
	local foes = spawnBlock(team1, 1, udef, nA, ex, ez, -dz, dx)
	-- defend.task (the Fable session 11-30: a feint must cost what the army leaves behind): an outpost beside our post,
	-- and a raid of task.raid times the attacker's metal that walks at it from beyond the post, arriving task.after s
	-- after the attacker would reach the lab. The army at its post beats the raid; an army sent away leaves it the outpost
	local outpost, raid, rx, rz = {}, {}, nil, nil
	if D.task then
		local tdef = UnitDefNames[D.task.building]
		local sx, sz = -oz, ox   -- across the post's bearing
		rx, rz = landNear(qx + sx * (D.task.side or 350), qz + sz * (D.task.side or 350))
		for k = 1, (D.task.n or 6) do
			local o2 = (k - ((D.task.n or 6) + 1) / 2) * 96
			local tx, tz = rx + ox * o2, rz + oz * o2
			local id = Spring.CreateUnit(tdef.id, tx, Spring.GetGroundHeight(tx, tz), tz, 0, team0)
			if id then
				spawned[0][id] = true
				outpost[#outpost + 1] = id
			end
		end
		local nR = math.max(1, math.floor((D.task.raid or 0.5) * nA + 0.5))
		local Dr = v * (Da / v + (D.task.after or 0))
		local wx, wz = landNear(rx + ox * Dr, rz + oz * Dr)
		raid = spawnBlock(team1, 1, udef, nR, wx, wz, -oz, ox)
	end
	-- defend.engage (the Fable session 11-30: an idle army answering tells little): an enemy group of engage.mult times
	-- our army's metal starts engage.dist beyond our post and fights at it, so the army is in a fight when the lab is hit
	local engage, emult = {}, 0
	if D.engage then
		emult = D.engage.mults and D.engage.mults[ei] or (D.engage.mult or 0.5)
		local nE = math.max(1, math.floor(emult * nO + 0.5))
		local gx_, gz_ = landNear(qx + ox * (D.engage.dist or 500), qz + oz * (D.engage.dist or 500))
		engage = spawnBlock(team1, 1, udef, nE, gx_, gz_, -oz, ox)
	end
	local post = {}
	for _, id in ipairs(ours) do
		local x, _, z = Spring.GetUnitPosition(id)
		post[id] = { x, z }
	end
	if CONTROL0 ~= "" then
		Spring.GiveOrderToUnitArray(ours, CMD.MOVE_STATE, { 0 }, 0)   -- held units hold their post until the arm decides
	end
	spawnM[0], spawnM[1] = idsMetal(ours), idsMetal(foes)
	local Da2 = math.sqrt((ex - bx) ^ 2 + (ez - bz) ^ 2)
	local Do2 = math.sqrt((qx - bx) ^ 2 + (qz - bz) ^ 2)
	dt = { cell = cell, ti = ti, si = si, oi = oi, feint = feint, bid = bid, bcost = bdef.metalCost, bx = bx, bz = bz,
		ex = ex, ez = ez, ours = ours, foes = foes, post = post, oursM = spawnM[0], foesM = spawnM[1],
		Da = Da2, Do = Do2, Ta = Da2 / v, To = Do2 / v, sent = {}, nSent = 0, sentM = 0, started = false,
		turned = nil, phase = "fight", fightEnd = nil, retEnd = nil, bdeath = nil,
		outpost = outpost, outpostM = idsMetal(outpost), raid = raid, raidM = idsMetal(raid), rx = rx, rz = rz,
		engage = engage, engageM = idsMetal(engage), qx = qx, qz = qz, emult = emult, keptM = 0 }
	BARAI_Echo(string.format("[BARAI_SCENARIO] try=%d name=%s seed=%d frame=%d spawned0=%d spawned1=%d "
		.. "metal0=%.0f metal1=%.0f objective=%.0f", roundNo, SCEN_NAME, SCEN_SEED, frame, #ours + 1, #foes,
		spawnM[0], spawnM[1], bdef.metalCost))
	return #ours + 1, #foes
end

defendControl = function(frame)
	if not dt then
		return
	end
	local D = SCEN.defend
	local bgh = Spring.GetGroundHeight(dt.bx, dt.bz)
	if not dt.started then
		dt.started = true
		Spring.GiveOrderToUnitArray(dt.foes, CMD.FIRE_STATE, { 2 }, 0)
		Spring.GiveOrderToUnitArray(dt.foes, CMD.FIGHT, { dt.bx, bgh, dt.bz }, 0)
		if #dt.raid > 0 then
			Spring.GiveOrderToUnitArray(dt.raid, CMD.FIRE_STATE, { 2 }, 0)
			Spring.GiveOrderToUnitArray(dt.raid, CMD.FIGHT, { dt.rx, Spring.GetGroundHeight(dt.rx, dt.rz), dt.rz }, 0)
		end
		if #dt.engage > 0 then
			Spring.GiveOrderToUnitArray(dt.engage, CMD.FIRE_STATE, { 2 }, 0)
			Spring.GiveOrderToUnitArray(dt.engage, CMD.FIGHT, { dt.qx, Spring.GetGroundHeight(dt.qx, dt.qz), dt.qz }, 0)
		end
		if CONTROL0 == "" then
			return   -- no scripted arm: ally 0 is our AI's (or the model's) to command
		end
		local send = {}
		if CONTROL0 == "split" then
			-- the engaged grid's split: units nearest the post fight stay until their metal is 1.2x what fights there
			-- (breach.py's parity); the rest go. With nothing left over, nothing goes (the cell records it)
			local byE = {}
			for _, id in ipairs(dt.ours) do byE[#byE + 1] = id end
			local ex_, ez_ = idsCentre(aliveIds(dt.engage))
			ex_, ez_ = ex_ or dt.qx, ez_ or dt.qz
			table.sort(byE, function(a, b)
				local x1, _, z1 = Spring.GetUnitPosition(a)
				local x2, _, z2 = Spring.GetUnitPosition(b)
				return (x1 - ex_) ^ 2 + (z1 - ez_) ^ 2 < (x2 - ex_) ^ 2 + (z2 - ez_) ^ 2
			end)
			local need, kept = 1.2 * dt.engageM, 0
			for _, id in ipairs(byE) do
				if kept < need then
					kept = kept + (UnitDefs[Spring.GetUnitDefID(id)].metalCost or 0)
				else
					send[#send + 1] = id
				end
			end
			dt.keptM = kept
		elseif CONTROL0 == "sent" then
			send = dt.ours
		elseif CONTROL0 == "matched" then
			local byD = {}
			for _, id in ipairs(dt.ours) do byD[#byD + 1] = id end
			table.sort(byD, function(a, b)
				local x1, _, z1 = Spring.GetUnitPosition(a)
				local x2, _, z2 = Spring.GetUnitPosition(b)
				return (x1 - dt.bx) ^ 2 + (z1 - dt.bz) ^ 2 < (x2 - dt.bx) ^ 2 + (z2 - dt.bz) ^ 2
			end)
			local m = 0
			for _, id in ipairs(byD) do
				if m >= dt.foesM then break end
				send[#send + 1] = id
				m = m + (UnitDefs[Spring.GetUnitDefID(id)].metalCost or 0)
			end
		end
		for _, id in ipairs(send) do dt.sent[id] = true end
		dt.nSent, dt.sentM = #send, idsMetal(send)
		Spring.GiveOrderToUnitArray(dt.ours, CMD.STOP, {}, 0)
		if #send > 0 then
			Spring.GiveOrderToUnitArray(send, CMD.MOVE_STATE, { 1 }, 0)
			Spring.GiveOrderToUnitArray(send, CMD.FIGHT, { dt.bx, bgh, dt.bz }, 0)
		end
		return
	end
	if dt.phase == "fight" then
		local foes = aliveIds(dt.foes)
		if dt.feint and not dt.turned then
			local gx, gz = idsCentre(foes)
			if gx and (gx - dt.bx) ^ 2 + (gz - dt.bz) ^ 2 <= (D.feint_at or 800) ^ 2 then
				dt.turned = frame
				Spring.GiveOrderToUnitArray(foes, CMD.MOVE, { dt.ex, Spring.GetGroundHeight(dt.ex, dt.ez), dt.ez }, 0)
			end
		end
		-- an order lost now and then would leave a unit standing the whole try (as runControl's re-issue)
		local idleSent, idleFoe = {}, {}
		for id in pairs(dt.sent) do
			if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
				local q = Spring.GetUnitCommands(id, 1)
				if type(q) == "table" and #q == 0 then idleSent[#idleSent + 1] = id end
			end
		end
		for _, id in ipairs(foes) do
			local q = Spring.GetUnitCommands(id, 1)
			if type(q) == "table" and #q == 0 then idleFoe[#idleFoe + 1] = id end
		end
		if #idleSent > 0 then
			Spring.GiveOrderToUnitArray(idleSent, CMD.FIGHT, { dt.bx, bgh, dt.bz }, 0)
		end
		if #dt.raid > 0 then
			local idleRaid = {}
			for _, id in ipairs(aliveIds(dt.raid)) do
				local q = Spring.GetUnitCommands(id, 1)
				if type(q) == "table" and #q == 0 then idleRaid[#idleRaid + 1] = id end
			end
			if #idleRaid > 0 then
				Spring.GiveOrderToUnitArray(idleRaid, CMD.FIGHT, { dt.rx, Spring.GetGroundHeight(dt.rx, dt.rz), dt.rz }, 0)
			end
		end
		if #dt.engage > 0 then
			local idleE = {}
			for _, id in ipairs(aliveIds(dt.engage)) do
				local q = Spring.GetUnitCommands(id, 1)
				if type(q) == "table" and #q == 0 then idleE[#idleE + 1] = id end
			end
			if #idleE > 0 then
				Spring.GiveOrderToUnitArray(idleE, CMD.FIGHT, { dt.qx, Spring.GetGroundHeight(dt.qx, dt.qz), dt.qz }, 0)
			end
		end
		if #idleFoe > 0 then
			if dt.turned then
				Spring.GiveOrderToUnitArray(idleFoe, CMD.MOVE, { dt.ex, Spring.GetGroundHeight(dt.ex, dt.ez), dt.ez }, 0)
			else
				Spring.GiveOrderToUnitArray(idleFoe, CMD.FIGHT, { dt.bx, bgh, dt.bz }, 0)
			end
		end
	elseif dt.phase == "return" then
		for id in pairs(dt.sent) do
			if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
				local q = Spring.GetUnitCommands(id, 1)
				local p = dt.post[id]
				if type(q) == "table" and #q == 0 and p then
					Spring.GiveOrderToUnit(id, CMD.MOVE, { p[1], Spring.GetGroundHeight(p[1], p[2]), p[2] }, 0)
				end
			end
		end
	end
end

defendResult = function(frame)
	if not dt then
		return "error"
	end
	local D = SCEN.defend
	local el = frame - roundStart
	if dt.phase == "fight" then
		local bAlive = Spring.ValidUnitID(dt.bid) and not Spring.GetUnitIsDead(dt.bid)
		if not bAlive and not dt.bdeath then
			dt.bdeath = frame
		end
		local foes = aliveIds(dt.foes)
		local gone = false
		if dt.turned and #foes > 0 then
			local gx, gz = idsCentre(foes)
			gone = (gx - dt.bx) ^ 2 + (gz - dt.bz) ^ 2 >= (0.9 * dt.Da) ^ 2
		end
		local raidAlive = aliveIds(dt.raid)
		local outAlive = aliveIds(dt.outpost)
		local raidDone = #raidAlive == 0 or #outAlive == 0
		-- the post fight is decided too (the engaged grid: its outcome for those left behind is in the net)
		local engDone = #dt.engage == 0 or #aliveIds(dt.engage) == 0 or #aliveIds(dt.ours) == 0
		if ((#foes == 0 or not bAlive or gone) and raidDone and engDone) or el >= (D.fight_s or 180) * 30 then
			dt.phase, dt.fightEnd = "return", frame
			dt.killed = dt.foesM - idsMetal(foes)
			dt.lost = dt.oursM - idsMetal(aliveIds(dt.ours))
			dt.survived = bAlive and 1 or 0
			dt.foesLeft = #foes
			dt.raidKilled = dt.raidM - idsMetal(raidAlive)
			dt.taskLost = dt.outpostM - idsMetal(outAlive)
			local engAlive = aliveIds(dt.engage)
			dt.engKilled = dt.engageM - idsMetal(engAlive)
			for _, id in ipairs(engAlive) do
				Spring.DestroyUnit(id, false, true)
			end
			-- the trade is taken: the attackers leave the try so the walk back measures only the walk
			for _, id in ipairs(foes) do
				Spring.DestroyUnit(id, false, true)
			end
			for _, id in ipairs(raidAlive) do
				Spring.DestroyUnit(id, false, true)
			end
			for id in pairs(dt.sent) do
				local p = dt.post[id]
				if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) and p then
					Spring.GiveOrderToUnit(id, CMD.MOVE, { p[1], Spring.GetGroundHeight(p[1], p[2]), p[2] }, 0)
				end
			end
		end
		return nil
	end
	-- return phase: 80% of the sent survivors back within return_r of their own post, or return_s gone
	local n, back = 0, 0
	for id in pairs(dt.sent) do
		if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
			n = n + 1
			local x, _, z = Spring.GetUnitPosition(id)
			local p = dt.post[id]
			if p and (x - p[1]) ^ 2 + (z - p[2]) ^ 2 <= (D.return_r or 300) ^ 2 then
				back = back + 1
			end
		end
	end
	dt.sentAlive = n
	if n == 0 or back >= 0.8 * n then
		dt.retEnd = frame
		return "done"
	end
	if frame - dt.fightEnd >= (D.return_s or 180) * 30 then
		return "done"
	end
	return nil
end

defendEnd = function(frame)
	if dt then
		local D = SCEN.defend
		local ret = dt.retEnd and (dt.retEnd - dt.fightEnd) / 30 or -1
		BARAI_Echo(string.format("[BARAI_DEFEND] try=%d seed=%d arm=%s cell=%d timing=%d size=%.2f ours=%.2f feint=%d "
			.. "bcost=%.0f nA=%d nO=%d foesM=%.0f oursM=%.0f sent=%d sentM=%.0f Da=%.0f Do=%.0f Ta=%.1f To=%.1f "
			.. "survived=%d fight_s=%.1f bdeath_s=%.1f turned_s=%.1f killed=%.0f lost=%.0f foes_left=%d ret_s=%.1f "
			.. "sent_alive=%d clean=%d task_m=%.0f task_lost=%.0f raid_m=%.0f raid_killed=%.0f eng_m=%.0f eng_killed=%.0f eng_mult=%.2f kept_m=%.0f",
			roundNo, SCEN_SEED, (ARM_LABEL ~= "") and ARM_LABEL or CONTROL0, dt.cell, D.timing[dt.ti], D.size[dt.si], D.ours[dt.oi], dt.feint and 1 or 0,
			dt.bcost, #dt.foes, #dt.ours, dt.foesM, dt.oursM, dt.nSent, dt.sentM, dt.Da, dt.Do, dt.Ta, dt.To,
			dt.survived or -1, ((dt.fightEnd or frame) - roundStart) / 30,
			dt.bdeath and (dt.bdeath - roundStart) / 30 or -1, dt.turned and (dt.turned - roundStart) / 30 or -1,
			dt.killed or 0, dt.lost or 0, dt.foesLeft or -1, ret, dt.sentAlive or 0, dirty and 0 or 1,
			dt.outpostM or 0, dt.taskLost or 0, dt.raidM or 0, dt.raidKilled or 0, dt.engageM or 0, dt.engKilled or 0,
			dt.emult or 0, dt.keptM or 0))
		BARAI_Echo(string.format("[BARAI_SCENARIO_END] try=%d name=%s frames=%d result=%s score=%.0f killed=%.0f "
			.. "lost=%.0f objective=%.0f/%.0f", roundNo, SCEN_NAME, frame - roundStart,
			(dt.survived == 1) and "win" or "loss", (dt.killed or 0) - (dt.lost or 0) - (1 - (dt.survived or 0)) * dt.bcost,
			dt.killed or 0, dt.lost or 0, (1 - (dt.survived or 0)) * dt.bcost, dt.bcost))
	end
	dt = nil
	clearRound()
	active = false
	waitUntil = frame + GAP
	-- defend.tries: one pass over the cells per run, so every arm's run with a seed holds the same tries
	if SCEN.defend.tries and roundNo >= SCEN.defend.tries then
		BARAI_Echo(string.format("[BARAI_DEFEND] done tries=%d seed=%d arm=%s", roundNo, SCEN_SEED,
			(ARM_LABEL ~= "") and ARM_LABEL or CONTROL0))
		waitUntil = math.huge
		Spring.GameOver({ 0 })
	end
end

local function beginRound(frame)
	roundNo = roundNo + 1
	roundStart = frame
	dirty = false
	if SCEN then
		local n0, n1 = spawnScenario(frame)
		active = (n0 > 0 and n1 > 0)
		if not active then
			BARAI_Echo("[BARAI_SCENARIO] ERROR spawn failed, arena disabled")
			waitUntil = math.huge
		end
		return
	end
	apartSince = -1
	roundReason = "cap"
	flip = (roundNo % 2 == 0)
	if RANDOM then
		if (roundNo % 2 == 1) or (pairRoster == nil) then
			pairRoster, pairTotal, pairSight, hcFactor = genPairRoster()
			SEP = math.max(200, pairSight * 0.85)
			computeAnchors()
		end
		-- the short side swaps inside the pair, mirroring every asymmetry
		local shortAlly = (roundNo % 2 == 1) and 0 or 1
		for ally = 0, 1 do
			if (hcFactor < 1.0) and (ally == shortAlly) then
				local scaled, tot = {}, 0
				for _, e in ipairs(pairRoster) do
					local n = math.max(1, math.floor(e.n * hcFactor))
					scaled[#scaled + 1] = { id = e.id, n = n, name = e.name }
					tot = tot + n
				end
				curRoster[ally], curTotal[ally] = scaled, tot
			else
				curRoster[ally], curTotal[ally] = pairRoster, pairTotal
			end
		end
	else
		curRoster[0], curTotal[0] = rosterOf[0], sideTotal[0]
		curRoster[1], curTotal[1] = rosterOf[1], sideTotal[1]
	end
	local a = flip and anchorB or anchorA
	local b = flip and anchorA or anchorB
	local n0 = spawnSide(0, a, flip)
	local n1 = spawnSide(1, b, not flip)
	active = (n0 > 0 and n1 > 0)
	if not active then
		BARAI_Echo("[BARAI_ARENA] ERROR spawn failed, arena disabled")
		waitUntil = math.huge
	end
end

local function endRound(frame)
	local a0, a1 = aliveCount(0), aliveCount(1)
	local winner = -1
	if a0 > 0 and a1 == 0 then
		winner = 0
	elseif a1 > 0 and a0 == 0 then
		winner = 1
	end
	if a0 == 0 or a1 == 0 then
		roundReason = "wipe"
	end
	BARAI_Echo(string.format(
		"[BARAI_ARENA_END] round=%d frames=%d winner=%d alive0=%d alive1=%d "
		.. "metal0=%.0f metal1=%.0f spawn0=%d spawn1=%d flip=%d clean=%d "
		.. "reason=%s hc=%.2f spawnM0=%.0f spawnM1=%.0f def=%s",
		roundNo, frame - roundStart, winner, a0, a1,
		aliveMetal(0), aliveMetal(1), curTotal[0] or 0, curTotal[1] or 0,
		flip and 1 or 0, dirty and 0 or 1,
		roundReason, hcFactor, spawnM[0], spawnM[1],
		RANDOM and rosterString(pairRoster) or DEF_A))
	clearRound()
	active = false
	waitUntil = frame + GAP
end

--------------------------------------------------------------------------------

function gadget:Initialize()
	if NOCTRL > 0 then
		Spring.SetGameRulesParam("barai_handsoff", 1)  -- our AI reads disableAiControl live only when this is set
	end
	local rosterA, totalA, avgA, sightA = parseRoster(DEF_A)
	local rosterB, totalB, avgB, sightB = parseRoster(DEF_B)
	if not rosterA or not rosterB then
		gadgetHandler:RemoveGadget(self)
		return
	end
	rosterOf[0], sideTotal[0], metalOf[0] = rosterA, totalA, avgA
	rosterOf[1], sideTotal[1], metalOf[1] = rosterB, totalB, avgB
	if RANDOM then
		buildPools()
		if #rndPool == 0 then
			gadgetHandler:RemoveGadget(self)
			return
		end
	end
	-- WITHIN LOS OF EACH OTHER (apexearth: "Important to make sure each side
	-- is within LOS of each other" -- blind spawns wandered instead of
	-- fighting). Unless the sep option is set explicitly, the lines stand
	-- just inside the SHORTEST sight range in the fight.
	if tostring(modOptions.dev_arena_sep or "") == "" then
		local sight = math.min(sightA, sightB)
		SEP = math.max(200, math.min(SEP, sight * 0.85))
	end
	if SCEN_NAME ~= "" then
		SCEN = loadScenario(SCEN_NAME)
		if not SCEN then
			gadgetHandler:RemoveGadget(self)
			return
		end
		if CONTROL0 ~= "" and not (SCEN.controls and SCEN.controls[CONTROL0]) then
			BARAI_Echo("[BARAI_SCENARIO] ERROR no control '" .. CONTROL0 .. "' in " .. SCEN_NAME)
			gadgetHandler:RemoveGadget(self)
			return
		end
		local held = CONTROL0 ~= "" or SCEN.defend ~= nil   -- defend's attackers are always scripted
		for ally = 0, 1 do
			held = held or ((SCEN.sides[ally] or {}).hold == true) or ((SCEN.sides[ally] or {}).fight ~= nil)
		end
		if held then
			Spring.SetGameRulesParam("barai_handsoff", 1)  -- our AI reads disableAiControl live only when this is set
		end
		ROUND = math.floor(SCEN.limit or ROUND)
		GAP = math.floor(SCEN.gap or GAP)
		SEP = SCEN.sep or SEP
		BARAI_Echo(string.format("[BARAI_SCENARIO] init name=%s seed=%d limit=%d result=%s score=%s",
			SCEN_NAME, SCEN_SEED, ROUND, tostring(SCEN.result), tostring(SCEN.score)))
	end
	computeAnchors()
	BARAI_Echo(string.format(
		"[BARAI_ARENA] init defA=%s defB=%s count=%d/%d sep=%d round=%d",
		DEF_A, DEF_B, totalA, totalB, SEP, ROUND))
end

-- The arena sits at the map centre of a live match, so each AI's real army can
-- wander in and decide a round. A round where anything outside the two spawned
-- sets dealt a killing blow measures the surrounding game, not the fight, and is
-- dropped by tools/arena.py. Without this the instrument reported a 0.72
-- unit/round gap even with BOTH sides' units removed from AI control, which is a
-- fight neither AI was steering.
-- A resurrected unit belongs to the fight that raised it: adopt it into
-- its resurrector's side, or its kills mark the round dirty and the rez
-- rounds all get dropped.
function gadget:UnitCreated(unitID, unitDefID, teamID, builderID)
	if not active then
		return
	end
	if builderID and spawned[0][builderID] then
		spawned[0][unitID] = true
		return
	end
	if builderID and spawned[1][builderID] then
		spawned[1][unitID] = true
		return
	end
	-- No builder attribution (some engines pass none for resurrection):
	-- in pure mode a unit created mid-round on an arena ally can only be
	-- a resurrection product; count it for its side.
	if PURE then
		local _, _, _, _, _, aa = Spring.GetTeamInfo(teamID, false)
		if aa == 0 or aa == 1 then
			spawned[aa][unitID] = true
		end
	end
end

function gadget:UnitDamaged(unitID, unitDefID, unitTeam, damage, paralyzer, weaponDefID, projectileID, attackerID)
	if not (active and SCEN) or paralyzer or not attackerID then
		return
	end
	for ally = 0, 1 do
		if spawned[ally][attackerID] and spawned[1 - ally][unitID] then
			dealt[ally] = dealt[ally] + damage
		end
	end
	if spawned[0][attackerID] and spawned[1][unitID] and not firstShot[attackerID] then
		firstShot[attackerID] = Spring.GetGameFrame()
	end
	local across = (spawned[0][attackerID] and spawned[1][unitID]) or (spawned[1][attackerID] and spawned[0][unitID])
	if across and next(slowed) then
		for id, sp in pairs(slowed) do
			if Spring.ValidUnitID(id) and not Spring.GetUnitIsDead(id) then
				pcall(Spring.MoveCtrl.SetGroundMoveTypeData, id, { maxSpeed = sp, maxWantedSpeed = sp })
			end
		end
		slowed = {}
	end
	if SCEN.fight_log and not contactF and across then
		contactF = Spring.GetGameFrame()
		arriveStr = arrivalAt()
		sampleLeaving()
	end
end

function gadget:UnitDestroyed(unitID, unitDefID, teamID, attackerID)
	if not active then
		return
	end
	if not (spawned[0][unitID] or spawned[1][unitID]) then
		return
	end
	if attackerID == nil then
		return  -- terrain, self-destruct, or our own end-of-round cleanup
	end
	if not (spawned[0][attackerID] or spawned[1][attackerID]) then
		-- Pure mode has exactly three unit sources: the spawns, the parked
		-- starters, and resurrection. A live non-parked attacker on an arena
		-- ally can only be a resurrection the create-hook missed -- adopt it.
		if PURE and not parked[attackerID] then
			local at = Spring.GetUnitTeam(attackerID)
			local aa = at and select(6, Spring.GetTeamInfo(at, false))
			if aa == 0 or aa == 1 then
				spawned[aa][attackerID] = true
				return
			end
		end
		local adid = Spring.GetUnitDefID(attackerID)
		BARAI_Echo(string.format(
			"[BARAI_ARENA] dirty round=%d atk=%s team=%s parked=%s",
			roundNo, (adid and UnitDefs[adid].name) or "?",
			tostring(Spring.GetUnitTeam(attackerID)),
			tostring(parked[attackerID] ~= nil)))
		dirty = true
	end
end

function gadget:GameFrame(frame)
	-- Pure mode parks the starters just before the first spawn: late enough
	-- that every starting unit exists, early enough that nothing was built.
	if PURE then
		-- Frame 90: after every starting unit exists, before anything builds.
		if (not pureDone) and (frame >= 90) then
			parkStarters()
		end
		if pureDone then
			restun(frame)
		end
	end
	if active and SCEN then
		if frame % 15 == 9 then
			runControl(frame)
		end
		if frame % 15 == 11 then
			markEntries(frame)
		end
		if SCEN.fight_log and contactF and frame > contactF and (frame - contactF) % 300 == 0 then
			sampleLeaving()
		end
		if SCEN_DEBUG and frame - roundStart == 900 then
			local los, cmds = {}, {}
			for id in pairs(spawned[1]) do
				if Spring.ValidUnitID(id) then
					local st = Spring.GetUnitLosState(id, 0, true)
					los[#los + 1] = tostring(st)
				end
			end
			for id in pairs(spawned[0]) do
				if Spring.ValidUnitID(id) then
					local q = Spring.GetUnitCommands(id, -1)
					cmds[#cmds + 1] = tostring(type(q) == "table" and #q or q)
				end
			end
			local gs = {}
			for _, g in ipairs({ "A", "B", "art", "all" }) do
				local gx, gz = groupCentre(g)
				if gx then
					gs[#gs + 1] = string.format("%s:%.0f,%.0f(%d)", g, gx, gz, #groupUnits(g))
				end
			end
			local done = {}
			for i = 1, #ctlSteps do done[#done + 1] = ctlDone[i] and "1" or "0" end
			BARAI_Echo(string.format("[BARAI_SCENARIO_DEBUG] try=%d los1to0=%s cmds0=%s groups=%s steps=%s", roundNo,
				table.concat(los, ","), table.concat(cmds, ","), table.concat(gs, " "), table.concat(done, "")))
		end
		if frame % 15 == 4 then
			local r = scenarioResult(frame)
			if r then
				endScenario(frame, r)
			end
		end
		return
	end
	if active then
		-- "fight until both sides are out of LOS of each other": when the
		-- nearest pair of survivors has been out of the fight's own sight
		-- range for five seconds, the round is over as a disengagement.
		if (frame % 15 == 3) and RANDOM then
			local minD2 = 1e18
			for idA in pairs(spawned[0]) do
				if Spring.ValidUnitID(idA) then
					local ax, _, az = Spring.GetUnitPosition(idA)
					for idB in pairs(spawned[1]) do
						if Spring.ValidUnitID(idB) then
							local bx, _, bz = Spring.GetUnitPosition(idB)
							local dx, dz = ax - bx, az - bz
							local d2 = dx * dx + dz * dz
							if d2 < minD2 then minD2 = d2 end
						end
					end
				end
			end
			local apartAt = (pairSight * 1.15 + 100)
			if minD2 > apartAt * apartAt then
				if apartSince < 0 then apartSince = frame end
			else
				apartSince = -1
			end
			if (apartSince > 0) and (frame - apartSince > 150) then
				roundReason = "apart"
				endRound(frame)
				return
			end
		end
		if aliveCount(0) == 0 or aliveCount(1) == 0 or (frame - roundStart) >= ROUND then
			endRound(frame)
		end
	elseif frame >= waitUntil then
		beginRound(frame)
	end
end
