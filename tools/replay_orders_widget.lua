function widget:GetInfo()
	return { name = "BARAI order capture", desc = "orders, per-allyteam sight, deaths and damage, from a replay",
		author = "bar-ai", layer = 0, enabled = true }
end

local out, maxFrame
local eco                -- where the R and N lines go (the same file as out)
local ecoTeams = {}
local classOf, mobileDef = {}, {}
local allies = {}
local dmg = {}
local GetUnitLosState = Spring.GetUnitLosState

local function cls(ud)
	if ud.customParams and ud.customParams.iscommander then return "com" end
	local mobile = (ud.speed or 0) > 0 and not ud.isBuilding
	if not mobile then return "static" end
	if ud.isBuilder or (ud.buildSpeed or 0) > 0 then return "builder" end
	if (ud.radarDistanceJam or ud.jammerRadius or 0) > 0 then return "jammer" end
	if (ud.radarDistance or ud.radarRadius or 0) > 0 and #(ud.weapons or {}) == 0 then return "radar" end
	if ud.canFly then return "air" end
	if #(ud.weapons or {}) > 0 then return "army" end
	return "other"
end

-- Weapon stats as a player reads them (stats v5, 12-21; docs/unit-stats.md). Damage a second against each kind of
-- target: land units (incl. hover), air, ships, submarines. Each kind is the set of unit types of that kind in this
-- game; a weapon hits a kind as far as its onlyTargets categories cover those types (a share 0..1), a torpedo that
-- is not a sub-missile never hits land or air, a weapon that is not a water weapon never hits submarines. Damage is
-- against the armour class most types of the kind have. Not in these sums: manual-fire weapons (d-gun: manual_*),
-- stockpiled ones (nukes: stock_*), interceptors (anti-nuke: intercept_range), shields (shield_*), paralyzers
-- (emp_dps), a high-trajectory backup gun (customParams.smart_backup: only one of the pair fires), 0-damage dummies.
local KINDS = { "land", "air", "ship", "sub" }
local kindDefs, kindArmor

local function kindOf(ud)
	if ud.canFly then return "air" end
	if (ud.speed or 0) <= 0 or ud.isBuilding then return nil end
	local md = ud.moveDef or {}
	if md.isSubmarine then return "sub" end
	if md.smClass == 3 then return "ship" end
	return "land"
end

local function setupKinds()
	kindDefs, kindArmor = {}, {}
	for _, k in ipairs(KINDS) do kindDefs[k] = {} end
	local count = {}
	for _, ud in pairs(UnitDefs) do
		local k = kindOf(ud)
		if k then
			local list = kindDefs[k]
			list[#list + 1] = ud
			count[k] = count[k] or {}
			count[k][ud.armorType or 0] = (count[k][ud.armorType or 0] or 0) + 1
		end
	end
	for _, k in ipairs(KINDS) do
		local best, n = 0, -1
		for a, c in pairs(count[k] or {}) do
			if c > n or (c == n and a < best) then best, n = a, c end
		end
		kindArmor[k] = best
	end
end

-- A unit type's categories, read once: the engine makes a new table at every read, and a table per weapon and unit type
-- came to over 256 MB, at which newer game versions turn a widget off (12-23: a whole game recorded as its first lines).
local catsOf = {}
local function categories(ud)
	local c = catsOf[ud.id]
	if not c then
		c = ud.modCategories or {}
		catsOf[ud.id] = c
	end
	return c
end

local function hitShare(w, wd, k)
	if k ~= "sub" and wd.type == "TorpedoLauncher" then   -- Lua does not show subMissile (none in BAR)
		if k == "land" or k == "air" then return 0 end
	end
	if k == "sub" and not wd.waterWeapon then return 0 end
	local only = w.onlyTargets
	if not only then return 1 end     -- an empty set hits nothing, as the engine's category mask 0
	local list = kindDefs[k]
	if #list == 0 then return 0 end
	local hit = 0
	for _, ud in ipairs(list) do
		for c in pairs(categories(ud)) do
			if only[c] then
				hit = hit + 1
				break
			end
		end
	end
	return hit / #list
end

local function dmgVs(wd, armor)
	local d = 0
	pcall(function() d = wd.damages[armor] or wd.damages[0] or 0 end)
	return d
end

local weaponCache = {}
local function weaponStats(ud)
	if weaponCache[ud.id] then return weaponCache[ud.id] end
	if not kindDefs then setupKinds() end
	local s = { range = 0, ground_dps = 0, aa_dps = 0, aa_range = 0, sea_dps = 0, sub_dps = 0, water_range = 0,
		emp_dps = 0, manual_dps = 0, manual_range = 0, fire_energy = 0, aoe = 0, stock_time = 0, stock_metal = 0,
		stock_energy = 0, stock_damage = 0, stock_range = 0, intercept_range = 0, shield_radius = 0, shield_power = 0 }
	for _, w in ipairs(ud.weapons or {}) do
		local wd = WeaponDefs[w.weaponDef]
		if wd then
			local shots = (wd.salvoSize or 1) * (wd.projectiles or 1)
			local reload = math.max(wd.reload or 1, 0.03)
			local backup = wd.customParams and wd.customParams.smart_backup
			if (wd.shieldRadius or 0) > 0 then
				s.shield_radius = math.max(s.shield_radius, wd.shieldRadius)
				s.shield_power = math.max(s.shield_power, wd.shieldPower or 0)
			elseif (wd.interceptor or 0) > 0 then
				s.intercept_range = math.max(s.intercept_range, wd.coverageRange or 0)
			elseif wd.stockpile then
				s.stock_time = math.max(s.stock_time, wd.stockpileTime or 0)
				s.stock_metal = math.max(s.stock_metal, wd.metalCost or 0)
				s.stock_energy = math.max(s.stock_energy, wd.energyCost or 0)
				s.stock_damage = math.max(s.stock_damage, dmgVs(wd, kindArmor.land) * shots)
				s.stock_range = math.max(s.stock_range, wd.range or 0)
			elseif wd.manualFire then
				s.manual_dps = s.manual_dps + dmgVs(wd, kindArmor.land) * shots / reload
				s.manual_range = math.max(s.manual_range, wd.range or 0)
			elseif not backup then
				local per = shots / reload
				if wd.paralyzer then
					s.emp_dps = s.emp_dps + dmgVs(wd, kindArmor.land) * hitShare(w, wd, "land") * per
				else
					local land = dmgVs(wd, kindArmor.land) * hitShare(w, wd, "land") * per
					local air = dmgVs(wd, kindArmor.air) * hitShare(w, wd, "air") * per
					local ship = dmgVs(wd, kindArmor.ship) * hitShare(w, wd, "ship") * per
					local sub = dmgVs(wd, kindArmor.sub) * hitShare(w, wd, "sub") * per
					s.ground_dps, s.aa_dps, s.sea_dps, s.sub_dps = s.ground_dps + land, s.aa_dps + air,
						s.sea_dps + ship, s.sub_dps + sub
					if land > 0 then s.range = math.max(s.range, wd.range or 0) end
					if air > 0 then s.aa_range = math.max(s.aa_range, wd.range or 0) end
					if ship + sub > 0 then s.water_range = math.max(s.water_range, wd.range or 0) end
					if land + air + ship + sub > 0 then
						s.fire_energy = s.fire_energy + (wd.energyCost or 0) / reload
						s.aoe = math.max(s.aoe, wd.damageAreaOfEffect or 0)
					end
				end
			end
		end
	end
	weaponCache[ud.id] = s
	return s
end

local function deathStats(ud)
	local wd = ud.deathExplosion and WeaponDefNames[ud.deathExplosion]
	if not wd then return 0, 0 end
	return dmgVs(wd, 0), wd.damageAreaOfEffect or 0
end

-- O frame fid name x z metal energy: a feature (tree, rock, wreck) there, with what reclaiming it gives;
-- P frame fid: it is gone. Map features come at frame 0.
local function writeFeature(fid)
	local d = Spring.GetFeatureDefID(fid)
	local fd = d and FeatureDefs[d]
	local x, _, z = Spring.GetFeaturePosition(fid)
	local m, _, e = Spring.GetFeatureResources(fid)
	out:write(string.format("O %d %d %s %.0f %.0f %.0f %.0f\n", Spring.GetGameFrame(), fid, fd and fd.name or "?",
		x or -1, z or -1, m or (fd and fd.metal) or 0, e or (fd and fd.energy) or 0))
end

function widget:FeatureCreated(featureID)
	if out then writeFeature(featureID) end
end

function widget:FeatureDestroyed(featureID)
	if out then out:write(string.format("P %d %d\n", Spring.GetGameFrame(), featureID)) end
end

function widget:Initialize()
	if not Spring.IsReplay() then
		widgetHandler:RemoveWidget(self)
		return
	end
	local f = io.open("LuaUI/Config/orders_maxframe.txt", "r")
	maxFrame = f and tonumber(f:read("*l")) or 1e9
	if f then f:close() end
	for _, t in ipairs(Spring.GetTeamList()) do
		if t ~= Spring.GetGaiaTeamID() then ecoTeams[#ecoTeams + 1] = t end
	end
	out = io.open("LuaUI/Config/orders.txt", "w")
	eco = out
	out:write(string.format("V 4 %d %d\n", Game.mapSizeX, Game.mapSizeZ))
	-- M wind_min wind_max tidal water_damage gravity max_units: what the map's info shows a player; an order
	-- aimed at a feature names it as max_units + feature id
	out:write(string.format("M %.1f %.1f %.1f %.1f %.1f %d\n", Game.windMin or 0, Game.windMax or 0, Game.tidal or 0,
		Game.waterDamage or 0, Game.gravity or 0, Game.maxUnits or 32000))
	for _, fid in ipairs(Spring.GetAllFeatures()) do
		writeFeature(fid)
	end
	-- every stat a player can read in the unit's tooltip or infer, as this game has it (mods, randomized stats)
	local function num(v) return tonumber(v) or 0 end
	local fields = {
		{ "metal", function(ud) return ud.metalCost end },
		{ "energy", function(ud) return ud.energyCost end },
		{ "buildtime", function(ud) return ud.buildTime end },
		{ "health", function(ud) return ud.health end },
		{ "speed", function(ud) return ud.speed end },
		{ "buildpower", function(ud) return ud.buildSpeed end },
		{ "build_range", function(ud) return ud.buildDistance end },
		{ "range", function(ud) return weaponStats(ud).range end },
		{ "ground_dps", function(ud) return weaponStats(ud).ground_dps end },
		{ "aa_dps", function(ud) return weaponStats(ud).aa_dps end },
		{ "sight", function(ud) return ud.sightDistance or ud.losRadius end },
		{ "radar", function(ud) return ud.radarDistance or ud.radarRadius end },
		{ "sonar", function(ud) return ud.sonarDistance or ud.sonarRadius end },
		{ "jam", function(ud) return ud.radarDistanceJam or ud.jammerRadius end },
		{ "metal_make", function(ud) return ud.metalMake end },
		{ "metal_extract", function(ud) return ud.extractsMetal end },
		{ "energy_make", function(ud) return num(ud.energyMake) - math.min(num(ud.energyUpkeep), 0) end },
		{ "energy_upkeep", function(ud) return math.max(num(ud.energyUpkeep), 0) end },
		{ "wind", function(ud) return ud.windGenerator end },
		{ "tidal", function(ud) return ud.tidalGenerator end },
		{ "convert_e", function(ud) return ud.customParams and ud.customParams.energyconv_capacity end },
		{ "convert_eff", function(ud) return ud.customParams and ud.customParams.energyconv_efficiency end },
		{ "metal_store", function(ud) return ud.metalStorage end },
		{ "energy_store", function(ud) return ud.energyStorage end },
		{ "foot_x", function(ud) return ud.xsize end },
		{ "foot_z", function(ud) return ud.zsize end },
		{ "factory", function(ud) return ud.isFactory and 1 or 0 end },
		{ "fly", function(ud) return ud.canFly and 1 or 0 end },
		{ "min_water", function(ud) return ud.minWaterDepth end },
		{ "max_water", function(ud) return ud.maxWaterDepth end },
		{ "max_slope", function(ud) return ud.maxHeightDif end },
		{ "cloak", function(ud) return ud.canCloak and 1 or 0 end },
		{ "stealth", function(ud) return ud.stealth and 1 or 0 end },
		-- stats v5 (12-21): what the first 33 hid (docs/unit-stats.md)
		{ "aa_range", function(ud) return weaponStats(ud).aa_range end },
		{ "sea_dps", function(ud) return weaponStats(ud).sea_dps end },
		{ "sub_dps", function(ud) return weaponStats(ud).sub_dps end },
		{ "water_range", function(ud) return weaponStats(ud).water_range end },
		{ "emp_dps", function(ud) return weaponStats(ud).emp_dps end },
		{ "manual_dps", function(ud) return weaponStats(ud).manual_dps end },
		{ "manual_range", function(ud) return weaponStats(ud).manual_range end },
		{ "fire_energy", function(ud) return weaponStats(ud).fire_energy end },
		{ "aoe", function(ud) return weaponStats(ud).aoe end },
		{ "stock_time", function(ud) return weaponStats(ud).stock_time end },
		{ "stock_metal", function(ud) return weaponStats(ud).stock_metal end },
		{ "stock_energy", function(ud) return weaponStats(ud).stock_energy end },
		{ "stock_damage", function(ud) return weaponStats(ud).stock_damage end },
		{ "stock_range", function(ud) return weaponStats(ud).stock_range end },
		{ "intercept_range", function(ud) return weaponStats(ud).intercept_range end },
		{ "shield_radius", function(ud) return weaponStats(ud).shield_radius end },
		{ "shield_power", function(ud) return weaponStats(ud).shield_power end },
		{ "armored", function(ud) return ud.armoredMultiple end },
		{ "death_damage", function(ud) return select(1, deathStats(ud)) end },
		{ "death_aoe", function(ud) return select(2, deathStats(ud)) end },
		{ "transport_cap", function(ud) return ud.transportCapacity end },
		{ "transport_size", function(ud) return ud.transportSize end },
		{ "need_geo", function(ud) return ud.needGeo and 1 or 0 end },
		{ "resurrect", function(ud) return ud.canResurrect and 1 or 0 end },
		{ "cloak_cost", function(ud) return ud.cloakCost end },
		{ "cloak_cost_moving", function(ud) return ud.cloakCostMoving end },
		{ "hover", function(ud) return (ud.moveDef or {}).smClass == 2 and 1 or 0 end },
		{ "ship", function(ud) return kindOf(ud) == "ship" and 1 or 0 end },
		{ "sub", function(ud) return kindOf(ud) == "sub" and 1 or 0 end },
		-- stats v6 (12-21 night): the game's commander flag (a side that loses all of its commanders loses)
		{ "commander", function(ud) return (ud.customParams and ud.customParams.iscommander) and 1 or 0 end },
	}
	local names = {}
	for i, f in ipairs(fields) do names[i] = f[1] end
	out:write("DH id name class " .. table.concat(names, " ") .. "\n")
	for id, ud in pairs(UnitDefs) do
		classOf[id] = cls(ud)
		mobileDef[id] = classOf[id] ~= "static"
		local vals = {}
		for i, f in ipairs(fields) do
			local ok, v = pcall(f[2], ud)
			v = ok and num(v) or 0
			if v > 1e9 then v = 1e9 end
			vals[i] = string.format("%.4g", v)
		end
		out:write(string.format("D %d %s %s %s\n", id, ud.name, classOf[id], table.concat(vals, " ")))
		if ud.buildOptions and #ud.buildOptions > 0 then
			out:write(string.format("B %d %s\n", id, table.concat(ud.buildOptions, " ")))
		end
	end
	for _, a in ipairs(Spring.GetAllyTeamList()) do
		if a ~= select(6, Spring.GetTeamInfo(Spring.GetGaiaTeamID())) then allies[#allies + 1] = a end
	end
	out:write("A " .. table.concat(allies, " ") .. "\n")
	for _, t in ipairs(Spring.GetTeamList()) do
		local _, _, _, isAI, _, ally = Spring.GetTeamInfo(t)
		out:write(string.format("T %d %d %s\n", t, ally or -1, tostring(isAI)))
	end
	local n = Spring.GetGameRulesParam("mex_count") or 0
	for i = 1, n do
		out:write(string.format("S %d %.0f %.0f\n", i, Spring.GetGameRulesParam("mex_x" .. i) or -1,
			Spring.GetGameRulesParam("mex_z" .. i) or -1))
	end
	local step = 64
	local hs = {}
	for z = step / 2, Game.mapSizeZ, step do
		for x = step / 2, Game.mapSizeX, step do
			hs[#hs + 1] = string.format("%.0f", Spring.GetGroundHeight(x, z))
		end
	end
	out:write("H " .. step .. " " .. table.concat(hs, " ") .. "\n")
	Spring.SendCommands({ "specfullview 1", "setmaxspeed 1000", "setminspeed 1000" })
end

local function optStr(o)
	if type(o) ~= "table" then return tostring(o) end
	return (o.shift and "s" or "") .. (o.ctrl and "c" or "") .. (o.alt and "a" or "") .. (o.meta and "m" or "") .. (o.right and "r" or "")
end

local function params(ps)
	local s = {}
	for i = 1, math.min(#ps, 8) do s[i] = string.format("%.0f", ps[i]) end
	return table.concat(s, ",")
end

-- A builder's queue, as its owner sees it on screen. One item: cmdid,x,z for a place; cmdid,u<uid> for a unit
-- target; cmdid alone otherwise. A lab's queue is its unit orders (GetFactoryCommands).
local builderDef = {}
for id, ud in pairs(UnitDefs) do
	builderDef[id] = ud.isFactory and "lab" or ((ud.isBuilder or (ud.buildSpeed or 0) > 0) and "con" or nil)
end
local MAX_ITEMS = 40      -- 128 when everything is recorded again: the AI's reader and every recording must agree

local function queueOf(uid, kind)
	if kind == "lab" then
		return Spring.GetFactoryCommands(uid, MAX_ITEMS) or {}
	end
	return Spring.GetUnitCommands(uid, MAX_ITEMS) or {}
end

local function itemStr(c)
	local p = c.params or {}
	if #p >= 3 then
		return string.format("%d,%.0f,%.0f", c.id, p[1], p[3])
	elseif #p == 1 and c.id ~= CMD.REMOVE then
		return string.format("%d,u%d", c.id, p[1])
	end
	return tostring(c.id)
end

local lastQueue = {}
-- Q frame uid n item item ...   a builder's or lab's queue, written when it changed (n: its length, items: the
-- first MAX_ITEMS)
local function writeQueues(frame)
	local seen = {}
	for _, uid in ipairs(Spring.GetAllUnits()) do
		local kind = builderDef[Spring.GetUnitDefID(uid) or -1]
		if kind then
			seen[uid] = true
			local q = queueOf(uid, kind)
			local items = {}
			for i, c in ipairs(q) do items[i] = itemStr(c) end
			local n = kind == "lab" and (Spring.GetFactoryCommands(uid, 0) or #q) or (Spring.GetUnitCommands(uid, 0) or #q)
			local s = n .. " " .. table.concat(items, " ")
			if lastQueue[uid] ~= s then
				lastQueue[uid] = s
				out:write(string.format("Q %d %d %s\n", frame, uid, s))
			end
		end
	end
	for uid in pairs(lastQueue) do
		if not seen[uid] then lastQueue[uid] = nil end
	end
end

function widget:UnitCommand(unitID, unitDefID, unitTeam, cmdID, cmdParams, cmdOpts, cmdTag)
	if not out then return end
	local frame = Spring.GetGameFrame()
	local x, _, z = Spring.GetUnitPosition(unitID)
	out:write(string.format("C %d %d %d %d %d %s %.0f %.0f %s\n", frame, unitTeam, unitID,
		unitDefID or -1, cmdID, optStr(cmdOpts), x or -1, z or -1, params(cmdParams)))
	-- QR frame uid item...: what a remove order takes out of the queue (it names queue items by tag, or by
	-- cmdid with alt)
	if cmdID == CMD.REMOVE and builderDef[unitDefID or -1] then
		local want = {}
		for _, v in ipairs(cmdParams or {}) do want[v] = true end
		local gone = {}
		for _, c in ipairs(queueOf(unitID, builderDef[unitDefID])) do
			if (cmdOpts and cmdOpts.alt and want[c.id]) or (not (cmdOpts and cmdOpts.alt) and want[c.tag]) then
				gone[#gone + 1] = itemStr(c)
			end
		end
		out:write(string.format("QR %d %d %s\n", frame, unitID, table.concat(gone, " ")))
	end
end

function widget:UnitDestroyed(unitID, unitDefID, unitTeam, attackerID, attackerDefID, attackerTeam)
	if not out then return end
	local x, _, z = Spring.GetUnitPosition(unitID)
	out:write(string.format("K %d %d %d %d %.0f %.0f %d %d %d\n", Spring.GetGameFrame(), unitID, unitDefID or -1,
		unitTeam or -1, x or -1, z or -1, attackerID or -1, attackerDefID or -1, attackerTeam or -1))
end

function widget:UnitFinished(unitID, unitDefID, unitTeam)
	if not out then return end
	local x, _, z = Spring.GetUnitPosition(unitID)
	out:write(string.format("F %d %d %d %d %.0f %.0f\n", Spring.GetGameFrame(), unitID, unitDefID or -1, unitTeam, x or -1, z or -1))
end

function widget:UnitGiven(unitID, unitDefID, newTeam, oldTeam)
	if not out then return end
	out:write(string.format("G %d %d %d %d\n", Spring.GetGameFrame(), unitID, newTeam, oldTeam))
end

-- BAR's handler passes widgets no attacker (and refuses user widgets the handler); the engine's
-- last-attacker record names it. -1 when absent:
local GetUnitLastAttacker = Spring.GetUnitLastAttacker
function widget:UnitDamaged(unitID, unitDefID, unitTeam, damage, paralyzer)
	if not out or paralyzer or not damage or damage <= 0 then return end
	local a = (GetUnitLastAttacker and GetUnitLastAttacker(unitID)) or -1
	-- by attacker, then victim: one number (a * 2^20 + victim) lost the victim's low digits in Lua's floats once
	-- attackers were known (11-19: victims read 2048, 3072, 768 ...)
	local row = dmg[a]
	if not row then row = {} dmg[a] = row end
	row[unitID] = (row[unitID] or 0) + damage
end

local function sightMask(uid)
	local m = 0
	for i, a in ipairs(allies) do
		local raw = GetUnitLosState(uid, a, true) or 0
		m = m + (raw % 4) * (4 ^ (i - 1))
	end
	return m
end

local function sample(frame, statics)
	for _, uid in ipairs(Spring.GetAllUnits()) do
		local d = Spring.GetUnitDefID(uid)
		if d and (mobileDef[d] or statics) then
			local x, _, z = Spring.GetUnitPosition(uid)
			local vx, _, vz = Spring.GetUnitVelocity(uid)
			local h, mh, _, _, bp = Spring.GetUnitHealth(uid)
			local c, tx, tz = -1, -1, -1
			if mobileDef[d] then
				local q = Spring.GetUnitCommands(uid, 1)
				if q and q[1] then
					c = q[1].id
					local p = q[1].params or {}
					if #p >= 3 then
						tx, tz = p[1], p[3]
					elseif #p == 1 then
						local ux, _, uz = Spring.GetUnitPosition(p[1])
						tx, tz = ux or -1, uz or -1
					end
				end
			end
			out:write(string.format("U %d %d %d %d %.0f %.0f %.1f %.1f %.2f %.2f %d %d %.0f %.0f\n", frame, uid, d,
				Spring.GetUnitTeam(uid), x or -1, z or -1, (vx or 0) * 30, (vz or 0) * 30, (h or 0) / math.max(mh or 1, 1),
				bp or 1, sightMask(uid), c, tx, tz))
		end
	end
end

-- R frame team: metal current storage pull income expense, then energy the same (GetTeamResources), every second
local GetTeamResources = Spring.GetTeamResources
-- N frame uid defid team x z progress: every building under construction, every second (the U samples give buildings
-- every 10 s only, too stale for a build's share built)
local GetUnitIsBeingBuilt, GetUnitDefID, GetUnitTeam, GetUnitPosition =
	Spring.GetUnitIsBeingBuilt, Spring.GetUnitDefID, Spring.GetUnitTeam, Spring.GetUnitPosition
local staticDef = {}
for id, ud in pairs(UnitDefs) do
	staticDef[id] = ud.isBuilding or (ud.speed or 0) <= 0
end

local function writeEco(frame)
	for _, uid in ipairs(Spring.GetAllUnits()) do
		local d = GetUnitDefID(uid)
		if d and staticDef[d] then
			local bb, bp = GetUnitIsBeingBuilt(uid)
			if bb then
				local x, _, z = GetUnitPosition(uid)
				eco:write(string.format("N %d %d %d %d %.0f %.0f %.3f\n", frame, uid, d, GetUnitTeam(uid) or -1,
					x or -1, z or -1, bp or 0))
			end
		end
	end
	for _, t in ipairs(ecoTeams) do
		local mc, ms, mp, mi, me = GetTeamResources(t, "metal")
		local ec, es, ep, ei, ee = GetTeamResources(t, "energy")
		if mc then
			eco:write(string.format("R %d %d %.1f %.0f %.2f %.2f %.2f %.1f %.0f %.2f %.2f %.2f\n", frame, t, mc, ms or 0,
				mp or 0, mi or 0, me or 0, ec or 0, es or 0, ep or 0, ei or 0, ee or 0))
		end
	end
end

local function closeAll()
	if out then out:close() end
	if eco and eco ~= out then eco:close() end
	out, eco = nil, nil
end

local nextSpeed = 300
function widget:GameFrame(frame)
	if not out and not eco then return end
	if eco and frame % 30 == 0 then
		writeEco(frame)
	end
	-- every 10 frames (his 11-19: decisions under 500 ms; players re-order a unit in a fight every 0.23 s median)
	if out and frame % 10 == 0 then
		for a, row in pairs(dmg) do
			for v, amount in pairs(row) do
				out:write(string.format("X %d %d %d %.0f\n", frame, a, v, amount))
			end
		end
		dmg = {}
		sample(frame, frame % 300 == 0)
		writeQueues(frame)
	end
	if frame >= nextSpeed then
		nextSpeed = frame + 300
		Spring.SendCommands({ "setmaxspeed 1000", "setminspeed 1000" })
		if out then out:flush() end
		if eco and eco ~= out then eco:flush() end
	end
	if frame >= maxFrame then
		closeAll()
		Spring.SendCommands("quitforce")
	end
end

function widget:GameOver(winners)
	local w = out or eco
	if w then
		w:write(string.format("W %d %s\n", Spring.GetGameFrame(), table.concat(winners or {}, ",")))
	end
	closeAll()
	Spring.SendCommands("quitforce")
end

function widget:Shutdown()
	closeAll()
end
