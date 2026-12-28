-- The lane drill (tools/lane_drill.py, 12-27): four of our seats, each with an outpost and an army before its start; after a quiet spell groups of theirs come down one lane, then another.
-- Plan: LuaUI/Config/lane_plan.txt, first line "frames a round, our seats, their team"; then a round a line, groups joined by "|":
--   who:def:n:lane:x:z:second[:aim]    who o (the lane's seat) or e (theirs); x, z from that lane's start toward them and across; aim 1: fights its way to the lane's outpost
function widget:GetInfo()
	return { name = "Lane drill", desc = "tests only", author = "bar-learned", date = "2026", license = "GNU GPL, v2 or later", layer = 0, enabled = true }
end

local plan, ROUND, SEATS, FOE = {}, 4500, 4, 4
local FIRST, GAP = 90, 150
local homes, dir = {}, 1
local round, lost, post, waiting = 1, { 0, 0 }, 0, {}
local quiet = true
local PX = 900        -- the outpost, from the start

local function split(s, sep)
	local t = {}
	for w in s:gmatch("[^" .. sep .. "]+") do t[#t + 1] = w end
	return t
end

function widget:Initialize()
	local s = VFS.LoadFile("LuaUI/Config/lane_plan.txt", VFS.RAW)
	if not s then widgetHandler:RemoveWidget() return end
	for ln in s:gmatch("[^\r\n]+") do plan[#plan + 1] = ln end
	local a, b, c = table.remove(plan, 1):match("(%d+) (%d+) (%d+)")
	ROUND, SEATS, FOE = tonumber(a), tonumber(b), tonumber(c)
end

local function clear()
	local ids = Spring.GetAllUnits()
	for i = 1, #ids, 40 do Spring.SendLuaRulesMsg("$dev$:removeunits " .. table.concat(ids, " ", i, math.min(i + 39, #ids))) end
end

local function at(lane, x, z)
	local h = homes[lane]
	return math.max(64, math.min(Game.mapSizeX - 64, h[1] + dir * x)), math.max(64, math.min(Game.mapSizeZ - 64, h[2] + z))
end

local function give(q)
	local lane = tonumber(q[4])
	local x, z = at(lane, tonumber(q[5]), tonumber(q[6]))
	local team = q[1] == "o" and lane or FOE
	Spring.SendCommands(string.format("give %s %s %d @%d,%d,%d", q[3], q[2], team, x, Spring.GetGroundHeight(x, z), z))
	if q[8] == "1" then
		local ax, az = at(lane, PX, 0)
		waiting[#waiting + 1] = { x, z, ax, az, Spring.GetGameFrame() + 240 }
	end
end

local function attack(u)
	local x, _, z = Spring.GetUnitPosition(u)
	local best, d
	for _, w in ipairs(waiting) do
		local e = (w[1] - x) ^ 2 + (w[2] - z) ^ 2
		if Spring.GetGameFrame() <= w[5] and (not d or e < d) then best, d = w, e end
	end
	if best and d < 900 ^ 2 then
		Spring.GiveOrderToUnit(u, CMD.MOVE_STATE, { 2 }, 0)
		Spring.GiveOrderToUnit(u, CMD.FIGHT, { best[3], Spring.GetGroundHeight(best[3], best[4]), best[4] }, 0)
	end
end

function widget:UnitDestroyed(u, def, team)
	if quiet then return end
	local ud = UnitDefs[def]
	if team == FOE then lost[2] = lost[2] + ud.metalCost
	else
		lost[1] = lost[1] + ud.metalCost
		if (ud.speed or 0) == 0 then post = post + ud.metalCost end
	end
end

-- where our army stands: metal of each seat, by the lane whose stretch (half way to the next start) it is in, before and past the outposts
local function census(f, t)
	local rows = {}
	for s = 0, SEATS - 1 do
		local by, idle, all = {}, 0, 0
		for l = 0, SEATS - 1 do by[l] = 0 end
		for _, u in ipairs(Spring.GetTeamUnits(s)) do
			local ud = UnitDefs[Spring.GetUnitDefID(u)]
			if (ud.speed or 0) > 0 and ud.weapons and #ud.weapons > 0 then
				local _, _, z = Spring.GetUnitPosition(u)
				local best, d
				for l = 0, SEATS - 1 do local e = math.abs(z - homes[l][2]) if not d or e < d then best, d = l, e end end
				by[best], all = by[best] + ud.metalCost, all + ud.metalCost
			end
		end
		local c = {}
		for l = 0, SEATS - 1 do c[#c + 1] = string.format("%d", by[l]) end
		rows[#rows + 1] = table.concat(c, ",")
	end
	Spring.Echo(string.format("[LANE_ARMY] round=%d t=%d by=%s", round, t, table.concat(rows, "/")))
end

function widget:GameFrame(f)
	if f == 1 then Spring.SendCommands("cheat 1") Spring.SendCommands("godmode 3") end
	if f == FIRST - 60 then
		for s = 0, SEATS - 1 do local x, _, z = Spring.GetTeamStartPosition(s) homes[s] = { x, z } end
		dir = homes[0][1] < Game.mapSizeX / 2 and 1 or -1
		local h = {}
		for s = 0, SEATS - 1 do h[#h + 1] = string.format("%d,%d", homes[s][1], homes[s][2]) end
		Spring.Echo("[LANE_HOMES] " .. table.concat(h, "/"))
	end
	if f == FIRST - 30 then clear() end
	local t = f - FIRST - (round - 1) * ROUND
	if t < 0 or round > #plan then return end
	if t == 30 then quiet, lost, post = false, { 0, 0 }, 0 end
	if t < ROUND - GAP and t % 30 == 0 then
		for _, g in ipairs(split(plan[round], "|")) do
			local q = split(g, ":")
			if tonumber(q[7]) == t / 30 then give(q) end
		end
		for _, u in ipairs(Spring.GetTeamUnits(FOE)) do
			if (UnitDefs[Spring.GetUnitDefID(u)].speed or 0) > 0 and (Spring.GetUnitCommandCount(u) or 0) == 0 then attack(u) end
		end
		if t % 300 == 0 then census(f, t / 30) end
	end
	if t == ROUND - GAP then
		Spring.Echo(string.format("[LANE_END] round=%d frame=%d theirs=%d ours=%d buildings=%d", round, f, lost[2], lost[1], post))
		quiet, waiting = true, {}
		clear()
		Spring.SendCommands("luarules clearwrecks")
	elseif t == ROUND - 60 then
		clear()
		Spring.SendCommands("luarules clearwrecks")
	elseif t == ROUND - 1 then
		round = round + 1
		if round > #plan then Spring.Echo("[LANE_DONE]") end
	end
end
