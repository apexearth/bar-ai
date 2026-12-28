-- Plays drill after drill in one headless game (tools/drill.py --rounds N, 12-25): clears the field, places the next round, writes what became of it.
-- Round 1 is placed by the dev_scenario gadget, which also keeps the banks full. Lives in the game's own write folder, never in BAR's.
function widget:GetInfo()
	return { name = "Drill rounds", desc = "tests only", author = "bar-learned", date = "2026", license = "GNU GPL, v2 or later", layer = 0, enabled = true }
end

local plan, ROUND, GAP = {}, 3000, 150       -- LuaUI/Config/drill_plan.txt: first line frames a round; then a round a line, groups as dev_scenario_units has them
local FIRST = 90
local placed = -100
local LATE = 60        -- frames: on a busy machine what is given appears many frames after the asking; with 5, half the attacks of 12-26 stood without an order
local starts, fx, fz = {}, 1, 0
local round, com, aims, lost, comAt = 1, nil, {}, { [0] = 0, [1] = 0 }, nil

local function world(ref, x, z)
	local o = (ref == "s0" and starts[0]) or (ref == "s1" and starts[1]) or { Game.mapSizeX / 2, Game.mapSizeZ / 2 }
	local wx, wz = o[1] + x * fx - z * fz, o[2] + x * fz + z * fx
	return math.max(48, math.min(Game.mapSizeX - 48, wx)), math.max(48, math.min(Game.mapSizeZ - 48, wz))
end

local function split(s, sep)
	local t = {}
	for w in s:gmatch("[^" .. sep .. "]+") do t[#t + 1] = w end
	return t
end

function widget:Initialize()
	local s = VFS.LoadFile("LuaUI/Config/drill_plan.txt", VFS.RAW)
	if not s then widgetHandler:RemoveWidget() return end
	for ln in s:gmatch("[^\r\n]+") do plan[#plan + 1] = ln end
	ROUND = tonumber(table.remove(plan, 1))
end

local function isCom(def) return UnitDefs[def] and UnitDefs[def].customParams and UnitDefs[def].customParams.iscommander end

local function finish(f)
	local hp, max = 0, 1
	if com and Spring.ValidUnitID(com) and not Spring.GetUnitIsDead(com) then hp, max = Spring.GetUnitHealth(com) end
	Spring.Echo(string.format("[DRILL_END] round=%d frame=%d com=%.3f died=%d theirs=%d ours=%d", round, f, (hp or 0) / (max or 1), comAt or -1, lost[1], lost[0]))
end

local function clear()
	local ids = {}
	for _, u in ipairs(Spring.GetAllUnits()) do
		local d = UnitDefs[Spring.GetUnitDefID(u) or 0]
		if d and not ((d.extractsMetal or 0) > 0 and Spring.GetUnitTeam(u) == 0) then ids[#ids + 1] = u end
	end
	for i = 1, #ids, 40 do Spring.SendLuaRulesMsg("$dev$:removeunits " .. table.concat(ids, " ", i, math.min(i + 39, #ids))) end      -- the game's own test helper: no wreck, no blast
end

local function left()
	local n = 0
	for _, u in ipairs(Spring.GetAllUnits()) do
		local d = UnitDefs[Spring.GetUnitDefID(u) or 0]
		if d and not ((d.extractsMetal or 0) > 0 and Spring.GetUnitTeam(u) == 0) then n = n + 1 end
	end
	return n
end

local function place()
	aims, placed = {}, Spring.GetGameFrame()
	for _, g in ipairs(split(plan[round] or "", "|")) do
		local q = split(g, ":")
		if #q > 7 and q[8] ~= "spots" and q[8] ~= "late" and q[8] ~= "wave" then
			local x, z = world(q[4], tonumber(q[5]), tonumber(q[6]))
			if q[8] == "fight" then aims[q[1] .. q[2]] = { world(q[9], tonumber(q[10]), tonumber(q[11])) } end
			Spring.SendCommands(string.format("give %s %s %s @%d,%d,%d", q[3], q[2], q[1], x, Spring.GetGroundHeight(x, z), z))
		end
	end
end

function widget:UnitCreated(u, def, team)
	if team == 0 and isCom(def) then com, comAt = u, nil end
end

-- a round marked W: the builders and labs of the base have work already, as in a game (12-25); the drill's orders, not the network's
local function work(u, def)
	local ud = UnitDefs[def]
	if not (plan[round] or ""):find("^W|") or isCom(def) or not ud.isBuilder or not ud.buildOptions or #ud.buildOptions == 0 then return end
	local x, y, z = Spring.GetUnitPosition(u)
	if ud.isFactory then
		local best
		for _, o in ipairs(ud.buildOptions) do local w = UnitDefs[o].weapons; if w and #w > 0 and (not best or UnitDefs[o].metalCost < UnitDefs[best].metalCost) then best = o end end
		if best then for _ = 1, 10 do Spring.GiveOrderToUnit(u, -best, {}, 0) end end
		return
	end
	local solar = UnitDefNames["armsolar"].id
	for i = 0, 5 do
		local bx, _, bz = Spring.Pos2BuildPos(solar, x + 80 * (i % 3) - 80, y, z + 80 + 80 * math.floor(i / 3))
		Spring.GiveOrderToUnit(u, -solar, { bx, Spring.GetGroundHeight(bx, bz), bz, 0 }, i > 0 and { "shift" } or 0)
	end
end

function widget:UnitFinished(u, def, team)
	if team == 0 and Spring.GetGameFrame() <= placed + LATE then work(u, def) end
	local a = Spring.GetGameFrame() <= placed + LATE and aims[team .. UnitDefs[def].name]
	if a then
		Spring.GiveOrderToUnit(u, CMD.MOVE_STATE, { 2 }, 0)
		Spring.GiveOrderToUnit(u, CMD.FIGHT, { a[1], Spring.GetGroundHeight(a[1], a[2]), a[2] }, 0)
	end
end

local quiet = false
local wave, waveUntil = nil, -1
function widget:UnitDestroyed(u, def, team)
	if quiet or not lost[team] or UnitDefs[def].name == "armeyes" then return end
	lost[team] = lost[team] + (UnitDefs[def].metalCost or 0)
	if u == com then comAt = Spring.GetGameFrame() end
end

function widget:GameFrame(f)
	if f == 1 then
		for t = 0, 1 do local x, _, z = Spring.GetTeamStartPosition(t); starts[t] = { x, z } end
		local dx, dz = starts[1][1] - starts[0][1], starts[1][2] - starts[0][2]
		if math.abs(dx) >= math.abs(dz) then fx, fz = dx >= 0 and 1 or -1, 0 else fx, fz = 0, dz >= 0 and 1 or -1 end
		Spring.SendCommands("cheat 1") Spring.SendCommands("godmode 3")
	end
	if f == FIRST - 5 then placed = FIRST end
	if f == FIRST - 30 then quiet = true elseif f == FIRST + 10 then quiet, lost = false, { [0] = 0, [1] = 0 } end
	local t = f - FIRST - (round - 1) * ROUND
	if t > 10 and t <= 150 and t % 10 == 0 then        -- whoever of them still has no order gets it
		for _, u in ipairs(Spring.GetTeamUnits(1)) do
			local a = aims["1" .. UnitDefs[Spring.GetUnitDefID(u)].name]
			if a and (Spring.GetUnitCommandCount(u) or 0) == 0 then
				Spring.GiveOrderToUnit(u, CMD.MOVE_STATE, { 2 }, 0)
				Spring.GiveOrderToUnit(u, CMD.FIGHT, { a[1], Spring.GetGroundHeight(a[1], a[2]), a[2] }, 0)
			end
		end
	end
	if t == 60 or t == 900 then        -- do they come? how far they are from where they were sent, and how many have an order
		local n, d, q, w = 0, 0, 0, 0
		for _, u in ipairs(Spring.GetTeamUnits(1)) do
			local ud = UnitDefs[Spring.GetUnitDefID(u)]
			local a = aims["1" .. ud.name]
			w = w + (ud.metalCost or 0)
			if a then
				local x, _, z = Spring.GetUnitPosition(u)
				n, d, q = n + 1, d + math.sqrt((x - a[1]) ^ 2 + (z - a[2]) ^ 2), q + math.min(Spring.GetUnitCommandCount(u) or 0, 1)
			end
		end
		Spring.Echo(string.format("[DRILL_FOES] round=%d t=%d n=%d away=%d ordered=%d worth=%d", round, t, n, d / math.max(n, 1), q, w))
	end
	-- "late" groups: one more of it every q[9] seconds, q[3] in all, a step of q[7] apart: his defence grows while we wait (the user, 12-25)
	if t > 0 and t < ROUND - GAP and t % 30 == 0 then
		for _, g in ipairs(split(plan[round] or "", "|")) do
			local q = split(g, ":")
			local k = q[8] == "late" and (t / 30) / tonumber(q[9])
			if k and k == math.floor(k) and k <= tonumber(q[3]) then
				local x, z = world(q[4], tonumber(q[5]), tonumber(q[6]) + k * tonumber(q[7]))
				Spring.SendCommands(string.format("give 1 %s %s @%d,%d,%d", q[2], q[1], x, Spring.GetGroundHeight(x, z), z))
			end
		end
	end
	-- "wave" groups: they come q[9] seconds in, for the place our commander is at then: who stayed there hurt meets them, who went home has his base (12-26, the user)
	if t > 0 and com and not comAt and Spring.ValidUnitID(com) then
		for _, g in ipairs(split(plan[round] or "", "|")) do
			local q = split(g, ":")
			if q[8] == "wave" and t == tonumber(q[9]) * 30 then
				local cx, _, cz = Spring.GetUnitPosition(com)
				local x, z = world(q[4], tonumber(q[5]), tonumber(q[6]))
				wave, waveUntil = { cx, cz }, f + 150
				Spring.SendCommands(string.format("give %s %s %s @%d,%d,%d", q[3], q[2], q[1], x, Spring.GetGroundHeight(x, z), z))
				Spring.Echo(string.format("[DRILL_WAVE] round=%d frame=%d away=%d", round, f, math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2)))
			end
		end
	end
	if wave and f <= waveUntil then
		for _, u in ipairs(Spring.GetTeamUnits(1)) do
			if (Spring.GetUnitCommandCount(u) or 0) == 0 and UnitDefs[Spring.GetUnitDefID(u)].name == "armflash" then
				Spring.GiveOrderToUnit(u, CMD.MOVE_STATE, { 2 }, 0)
				Spring.GiveOrderToUnit(u, CMD.FIGHT, { wave[1], Spring.GetGroundHeight(wave[1], wave[2]), wave[2] }, 0)
			end
		end
	end
	if t == 150 then      -- the look at the place is over: what was seen stays remembered, as after a scout
		for _, u in ipairs(Spring.GetTeamUnits(0)) do
			if UnitDefs[Spring.GetUnitDefID(u)].name == "armeyes" then Spring.SendLuaRulesMsg("$dev$:removeunits " .. u) end
		end
	end
	if t == ROUND - GAP then
		finish(f)
		quiet = true
		clear()
		Spring.SendCommands("luarules clearwrecks")
	elseif t == ROUND - 60 then
		clear()          -- what died with a blast after the first sweep, or was just finished
		Spring.SendCommands("luarules clearwrecks")
	elseif t == ROUND then
		round = round + 1
		if round > #plan then Spring.Echo("[DRILL_DONE]") return end
		quiet, lost, comAt, com = false, { [0] = 0, [1] = 0 }, nil, nil
		Spring.Echo(string.format("[DRILL_START] round=%d frame=%d left=%d", round, f, left()))
		place()
	end
end
