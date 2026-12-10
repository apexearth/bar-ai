--------------------------------------------------------------------------------
-- dev_pipegate.lua -- the army-model bridge's phase 2 gate (runtime/armynet/arms/l9/p2_gate.py): a seat resigned
-- mid-game, and many units at once for a large state.
--
-- Inert unless the start script sets one of:
--   dev_pipegate_killteam  "<frame>:<team>[|...]"            Spring.KillTeam at that frame (a resign)
--   dev_pipegate_spawn     "<frame>:<team>:<def>:<n>[|...]"  n units of def in a square at the team's start
--
-- Lines: [BARAI_PIPEGATE] killteam frame= team=  |  [BARAI_PIPEGATE] spawn frame= team= def= asked= made=
--------------------------------------------------------------------------------

local modOptions = Spring.GetModOptions() or {}
local KILL = tostring(modOptions.dev_pipegate_killteam or "")
local SPAWN = tostring(modOptions.dev_pipegate_spawn or "")
local enabled = (KILL ~= "") or (SPAWN ~= "")

function gadget:GetInfo()
	return {
		name    = "Dev Pipe Gate",
		desc    = "Resign a team or spawn units at a frame, for the army-model bridge gate.",
		author  = "bar-ai",
		date    = "2026",
		license = "GNU GPL, v2 or later",
		layer   = 1005,
		enabled = enabled,
	}
end

if not gadgetHandler:IsSyncedCode() then
	return
end

local function Echo(line)
	if GG and GG.BARAI_LOG then
		GG.BARAI_LOG(line)
	else
		Spring.Echo(line)
	end
end

local kills, spawns = {}, {}
for item in string.gmatch(KILL, "[^|]+") do
	local f, t = string.match(item, "^(%d+):(%d+)$")
	if f then
		kills[#kills + 1] = { frame = tonumber(f), team = tonumber(t) }
	end
end
for item in string.gmatch(SPAWN, "[^|]+") do
	local f, t, d, n = string.match(item, "^(%d+):(%d+):([%w_]+):(%d+)$")
	if f then
		spawns[#spawns + 1] = { frame = tonumber(f), team = tonumber(t), def = d, n = tonumber(n) }
	end
end

function gadget:GameFrame(n)
	for _, k in ipairs(kills) do
		if k.frame == n then
			Echo(string.format("[BARAI_PIPEGATE] killteam frame=%d team=%d", n, k.team))
			Spring.KillTeam(k.team)
		end
	end
	for _, s in ipairs(spawns) do
		if s.frame == n then
			local ud = UnitDefNames[s.def]
			local made = 0
			if ud then
				local x0, _, z0 = Spring.GetTeamStartPosition(s.team)
				local side = math.ceil(math.sqrt(s.n))
				local step = 32
				for i = 0, s.n - 1 do
					local x = x0 + ((i % side) - side / 2) * step
					local z = z0 + (math.floor(i / side) - side / 2) * step
					local y = Spring.GetGroundHeight(x, z)
					if Spring.CreateUnit(ud.id, x, y, z, 0, s.team) then
						made = made + 1
					end
				end
			end
			Echo(string.format("[BARAI_PIPEGATE] spawn frame=%d team=%d def=%s asked=%d made=%d", n, s.team, s.def,
				s.n, made))
		end
	end
end
