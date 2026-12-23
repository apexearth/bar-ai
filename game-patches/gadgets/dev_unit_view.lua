--------------------------------------------------------------------------------
-- dev_unit_view.lua -- how many finished units of each kind every team has, and
-- what each kind is, for the gameview units panel (tools/gameview.py reads the
-- lines; the grouping into rows is done in tools/gameview.html).
--
-- Every 300 frames (10 game seconds), one line per team:
--   [BARAI_UNITS] frame=F team=T ally=A armpw:12,armmex:5,...     ("-" = none left)
-- and, once per match, before the first census line that names a def:
--   [BARAI_UDEF] name=armpw t=1 mv=bot m=54 e=900 bp=0 grp=weapon f=- w=180 st=0 sp=0 ic=0 x=-
--     t tier, mv air|hover|sea|tank|bot|static, m/e cost, bp build power, grp BAR's
--     unitgroup, f what a factory builds, w longest weapon range, st commander,
--     sp stockpiles, ic interceptor, x eco kind (mex conv wind tidal geo estore mstore)
-- Once, at the first census from frame 9000 on, a self-check per team:
--   [BARAI_UCHK] frame=F team=T finished=N building=K engine=E ok=1 ms=0.42
--
-- Inert unless the start script sets `dev_stats=1` (run_match.py does).
--------------------------------------------------------------------------------

local modOptions = Spring.GetModOptions() or {}
local enabled = tostring(modOptions.dev_stats or "") == "1"

local function BARAI_Echo(line)
	if GG and GG.BARAI_LOG then
		GG.BARAI_LOG(line)
	else
		Spring.Echo(line)
	end
end

function gadget:GetInfo()
	return {
		name    = "Dev Unit View",
		desc    = "Per-team finished-unit counts and unit kind descriptions for the gameview units panel.",
		author  = "bar-ai (local)",
		date    = "2026-12-21",
		license = "GNU GPL, v2 or later",
		layer   = 1004,
		enabled = enabled,
	}
end

if not gadgetHandler:IsSyncedCode() then
	return
end

local PERIOD, OFFSET = 300, 7
local gaia = Spring.GetGaiaTeamID()
local described = {}   -- defID -> true once its UDEF line is out
local hadUnits = {}    -- teamID -> true if the previous census found finished units
local checked = false
local maxMs = 0

-- Synced Lua has no `os` table. Time the census with the engine's timers where they exist; where
-- they do not, the self-check line reports ms=-1.
local function now()
	return Spring.GetTimer and Spring.GetTimer() or nil
end
local function msSince(t0)
	if t0 and Spring.DiffTimers then
		return (Spring.DiffTimers(Spring.GetTimer(), t0) or 0) * 1000
	end
	return -1
end

local function moveKind(ud)
	if ud.canFly then
		return "air"
	end
	local md = ud.moveDef
	local name = md and md.name and string.upper(md.name) or nil
	if not name or ud.isImmobile then
		return "static"
	end
	if name:find("HOVER") then return "hover" end
	if name:find("BOAT") or name:find("SHIP") or name:find("SUB") then return "sea" end
	if name:find("TANK") or name:find("VEH") then return "tank" end
	return "bot"
end

local function describe(defID)
	local ud = UnitDefs[defID]
	if not ud then
		return
	end
	local cp = ud.customParams or {}
	local tier = math.floor(tonumber(cp.techlevel) or 1)
	if tier < 1 then tier = 1 elseif tier > 3 then tier = 3 end
	local range, stock, icept = 0, 0, 0
	for _, w in ipairs(ud.weapons or {}) do
		local wd = WeaponDefs[w.weaponDef]
		if wd then
			if (wd.range or 0) > range then range = wd.range end
			if wd.stockpile then stock = 1 end
			if (wd.interceptor or 0) ~= 0 then icept = 1 end
		end
	end
	local builds = ud.buildOptions or {}
	local fac = "-"
	if ud.isFactory and #builds > 0 then
		local first = UnitDefs[builds[1]]
		fac = first and moveKind(first) or "bot"
	end
	local bp = 0
	if (ud.isBuilder or ud.canAssist) and not ud.isFactory then
		bp = ud.buildSpeed or 0
	end
	local eco = "-"
	local unarmed = range == 0
	if (ud.extractsMetal or 0) > 0 then eco = "mex"
	elseif cp.energyconv_capacity then eco = "conv"
	elseif (ud.windGenerator or 0) > 0 then eco = "wind"
	elseif (ud.tidalGenerator or 0) > 0 then eco = "tidal"
	elseif ud.needGeo then eco = "geo"
	elseif ud.isImmobile and unarmed and bp == 0 and not ud.isFactory
		and (ud.energyMake or 0) <= 0 and (ud.energyUpkeep or 0) >= 0 then
		if (ud.energyStorage or 0) >= 1000 then eco = "estore"
		elseif (ud.metalStorage or 0) >= 500 then eco = "mstore" end
	end
	local grp = tostring(cp.unitgroup or "-"):gsub("[^%w_]", "")
	if grp == "" then grp = "-" end
	BARAI_Echo(string.format(
		"[BARAI_UDEF] name=%s t=%d mv=%s m=%d e=%d bp=%d grp=%s f=%s w=%d st=%d sp=%d ic=%d x=%s",
		ud.name, tier, moveKind(ud), ud.metalCost or 0, ud.energyCost or 0, bp, grp, fac, range,
		cp.iscommander and 1 or 0, stock, icept, eco))
end

function gadget:Initialize()
	if not enabled then
		gadgetHandler:RemoveGadget(self)
	end
end

function gadget:GameFrame(frame)
	if frame % PERIOD ~= OFFSET then
		return
	end
	local t0 = now()
	local doCheck = (not checked) and frame >= 9000
	local lines = {}
	for _, teamID in ipairs(Spring.GetTeamList()) do
		if teamID ~= gaia then
			local counts, building, finished = {}, 0, 0
			for _, unitID in ipairs(Spring.GetTeamUnits(teamID) or {}) do
				local _, _, _, _, progress = Spring.GetUnitHealth(unitID)
				local defID = Spring.GetUnitDefID(unitID)
				if defID and progress and progress >= 1 then
					counts[defID] = (counts[defID] or 0) + 1
					finished = finished + 1
				else
					building = building + 1
				end
			end
			local _, _, _, _, _, allyTeam = Spring.GetTeamInfo(teamID, false)
			if finished > 0 then
				local parts = {}
				for defID, n in pairs(counts) do
					if not described[defID] then
						described[defID] = true
						describe(defID)
					end
					parts[#parts + 1] = UnitDefs[defID].name .. ":" .. n
				end
				table.sort(parts)   -- pairs() order is not fixed; keep the line the same on every run
				lines[#lines + 1] = string.format("[BARAI_UNITS] frame=%d team=%d ally=%d %s",
					frame, teamID, allyTeam or -1, table.concat(parts, ","))
			elseif hadUnits[teamID] then
				-- a team that just lost everything: say so once, or the panel keeps its last counts
				lines[#lines + 1] = string.format("[BARAI_UNITS] frame=%d team=%d ally=%d -",
					frame, teamID, allyTeam or -1)
			end
			hadUnits[teamID] = finished > 0
			if doCheck then
				local engine = Spring.GetTeamUnitCount(teamID) or -1
				lines[#lines + 1] = string.format(
					"[BARAI_UCHK] frame=%d team=%d finished=%d building=%d engine=%d ok=%d ms=%.2f",
					frame, teamID, finished, building, engine, (finished + building == engine) and 1 or 0, maxMs)
			end
		end
	end
	for _, line in ipairs(lines) do
		BARAI_Echo(line)
	end
	if doCheck then
		checked = true
	end
	local ms = msSince(t0)
	if ms > maxMs then maxMs = ms end
end
