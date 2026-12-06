-- The route adapts to the player: suggestions that drop work that makes no sense any more.
-- Nothing changes without a click: each suggestion is a card above the steps (the same card as the
-- missing-quest card of MissingQuest.lua, which goes first; UI.lua draws FR.suggestion).
--
--   * Trips: a flight, hearthstone or zone step whose steps up to the next trip hold nothing to do
--     (every open line is a quest that is in no log and no step of the leg takes, or one Questie says
--     cannot be accepted) offers to skip the trip and those steps. /fr adapt shows what was seen.
--
-- FR.suggestion = { kind, key, step, text, buttons = { { label, onClick, weight }, ... } }
local _, ns = ...
local FR = ns.FR

local DELAY = 1.5          -- a suggestion has to hold this long before the card shows (the game settles)
local MAX_LEG = 60         -- steps looked at after a trip
local declined = {}        -- [key] = true: "Not now" (until the next /reload)
local cand                 -- { key, since }: a suggestion waiting for DELAY

FR.suggestion = nil

local function Never()
	if not ForeverRouteCharDB then return {} end
	ForeverRouteCharDB.adaptNever = ForeverRouteCharDB.adaptNever or {}
	return ForeverRouteCharDB.adaptNever
end

-- Trips -------------------------------------------------------------------------------------------------

local function IsTeleportCast(e)
	local low = e.text and e.text:lower()
	return low ~= nil and (low:find("teleport", 1, true) ~= nil or low:find("portal", 1, true) ~= nil)
end

-- A step that only travels: a flight, the hearthstone, a zone to reach or a teleport spell (and the
-- points that lead there). Side steps and the steps the addon adds itself are not trips.
local function IsTravelStep(s)
	if s.empty or s.blank or s.generated or FR.IsSideStep(s) then return false end
	local travel = false
	for _, e in ipairs(s.elements) do
		if not e.cond and FR.IsCompletableElement(e) then
			local k = e.kind
			if k == "fly" or k == "hs" or k == "zone" or (k == "cast" and IsTeleportCast(e)) then
				travel = true
			elseif k ~= "goto" and k ~= "subzone" then
				return false
			end
		end
	end
	return travel
end

-- Is this open line still something to do? alive, why. `accepted` = quests the steps of the leg accept.
local function LineAlive(e, accepted)
	local k = e.kind
	if k == "accept" then
		local alive = false
		for _, id in ipairs(e.qids or { e.qid }) do
			if not FR.IsGivenUp(id) and FR.QuestAvailable(id) then
				alive = true
				accepted[id] = true
			end
		end
		return alive, alive and "accept" or "accept: the quest cannot be taken"
	elseif (k == "turnin" or k == "complete" or k == "collect") and e.qid then
		if FR.IsGivenUp(e.qid) then return false, "quest skipped" end
		if FR.IsOnQuest(e.qid) or accepted[e.qid] then return true, k .. " " .. e.qid end
		return false, k .. " " .. e.qid .. ": the quest is not in the log"
	end
	return true, tostring(k or "line")
end

-- Does the step hold anything to do? alive, why. A step is dead when it is finished, or when every
-- open line of it is dead. A step without any line to tick (a note, a path) counts as dead only when
-- it points somewhere (it just moves you), otherwise it may be advice that matters: it stays alive.
local function StepAlive(step, accepted)
	if step.empty or step.blank then return false, "nothing in it" end
	if FR:IsStepSkipped(step) then return false, "skipped / condition" end
	local anyLine, alive, why, pins, deadWhy = false, false, nil, false, nil
	for _, e in ipairs(step.elements) do
		if not e.cond then
			local done, completable = FR:ElementState(step, e)
			if e.kind == "goto" then
				pins = true
			elseif completable then
				anyLine = true
				if not done then
					local a, w = LineAlive(e, accepted)
					if a then alive, why = true, why or w else deadWhy = deadWhy or w end
				end
			end
		end
	end
	if alive then return true, why end
	if anyLine then return false, deadWhy or "done" end
	if pins then return false, "only points" end
	return true, "text only"
end

-- The place a step flies to ("Fly to <place>"), or nil.
local function FlyDest(s)
	for _, e in ipairs(s.elements) do
		if not e.cond and e.kind == "fly" and e.dest then return e.dest end
	end
end

-- Do two flights lead to the same place (Flight.lua)?
local function SameTrip(a, b)
	return FR.SameFlightPlace ~= nil and FR.SameFlightPlace(a, b)
end

-- What the trip at step `i` of guide `g` leads to. Returns nil when step i is no trip, else
-- { from = i, to = index of the next trip (0 = none within reach), steps = { { idx, alive, why } }, dead = bool, place }.
local function AnalyzeTrip(g, i)
	local trip = g.steps[i]
	if not (trip and IsTravelStep(trip)) then return nil end
	local r = { from = i, to = 0, steps = {}, dead = false }
	local flyDest = FlyDest(trip)
	r.place = flyDest
	local accepted, real, allDead = {}, 0, true
	for j = i + 1, math.min(#g.steps, i + MAX_LEG) do
		local s = g.steps[j]
		if IsTravelStep(s) and not FR:IsStepSkipped(s) then
			-- A second flight to the same place is the same trip (the guides list one flight per class), not the
			-- end of the leg: what follows it is what this trip leads to.
			if not SameTrip(flyDest, FlyDest(s)) then r.to = j break end
			r.steps[#r.steps + 1] = { idx = j, alive = false, why = "the same flight again", same = true }
		else
			local alive, why = StepAlive(s, accepted)
			r.steps[#r.steps + 1] = { idx = j, alive = alive, why = why }
			-- The steps ForeverRoute adds itself (a way to a flight master, a way to the hearthstone place) are
			-- no work of the leg: they are shown only while the trip cannot be taken.
			if s.generated then
				r.steps[#r.steps].why, r.steps[#r.steps].added = "added by ForeverRoute, not counted", true
			else
				if not (s.empty or s.blank) then real = real + 1 end
				if alive then allDead = false end
			end
		end
		if not r.place then
			for _, e in ipairs(s.elements) do
				if e.kind == "goto" and e.wp and FR:ResolveWaypoint(e.wp) and e.wp.zone then r.place = e.wp.zone break end
			end
		end
	end
	-- Only a leg that ends at another trip counts: at the end of a guide the next guide decides what comes.
	r.dead = r.to > 0 and real > 0 and allDead
	r.real = real
	return r
end

local function TripWhy() return "nothing left to do there" end

local function SkipTrip(sug)
	local g = FR.current
	if not (g and sug and sug.from) then return end
	for j = sug.from, sug.to - 1 do
		local s = g.steps[j]
		if s and not (s.empty or s.blank) then
			FR:SetManuallySkipped(s, true)
			FR.skipWhy[s] = TripWhy()
		end
	end
	FR.suggestion, cand = nil, nil
	FR:Print(string.format(FR.L["Skipped the trip and %d step(s) after it: nothing left to do there. Step history lists them."], sug.count or 0))
	FR:SaveState()
	FR:Refresh()
end

local function TripCard(g, step)
	if not FR:Get("adaptTravel") then return nil end
	if FR:IsStepFinished(step) then return nil end
	local r = AnalyzeTrip(g, step.idx)
	if not (r and r.dead) then return nil end
	local key = g.title .. "|trip|" .. FR.StepKey(step)
	if declined[key] or Never()[key] then return nil end
	local text
	if r.place then
		text = string.format(FR.L["Nothing is left to do in %s: the %d steps up to the next trip are done, skipped or cannot be taken. Skip the trip and those steps?"], r.place, r.real)
	else
		text = string.format(FR.L["Nothing is left to do after this trip: the %d steps up to the next trip are done, skipped or cannot be taken. Skip the trip and those steps?"], r.real)
	end
	local sug = { kind = "trip", key = key, step = step, from = r.from, to = r.to, count = r.real, text = text }
	sug.buttons = {
		{ label = FR.L["Skip trip"], weight = 0.4, onClick = function() SkipTrip(sug) end },
		{ label = FR.L["Not now"], weight = 0.3, onClick = function()
			declined[key] = true
			FR.suggestion, cand = nil, nil
			FR:Refresh()
		end },
		{ label = FR.L["Never"], weight = 0.3, onClick = function()
			Never()[key] = true
			FR.suggestion, cand = nil, nil
			FR:Refresh()
		end },
	}
	return sug
end

-- Quests that give little XP ----------------------------------------------------------------------------------
-- You are well above the level the guide is made for: the quests still ahead that are grey for you, or
-- give far less XP than the rest, can be dropped. Needs the Questie addon (quest level and XP). A quest
-- that another quest of the guide needs stays, unless that one is dropped as well. The dropped quests
-- are kept in ForeverRouteCharDB.pruned: FR.IsGivenUp counts them, so their steps pass by themselves.
local AHEAD = 2             -- levels above the top level of the guide
local LOW_SHARE = 0.25      -- less than this share of the median XP of the quests ahead is little
local MAX_NAMES = 3

local function QuestieModule(name)
	local loader = _G.QuestieLoader
	if loader and loader.ImportModule then
		local ok, m = pcall(loader.ImportModule, loader, name)
		if ok and type(m) == "table" then return m end
	end
end

-- Quests more than this many levels below you are grey.
local function GreenRange()
	local ok, r = pcall(function() return GetQuestGreenRange and GetQuestGreenRange() end)
	return (ok and tonumber(r)) or 8
end

local function Pruned()
	if not ForeverRouteCharDB then return {} end
	ForeverRouteCharDB.pruned = ForeverRouteCharDB.pruned or {}
	return ForeverRouteCharDB.pruned
end

local scanCache = {}   -- [guide title] = { steps, level, entries = { { qid, idx, level, xp, low, keep, why } }, nextGuide }

-- Every quest the steps from `from` on accept, with what is known about its level and XP.
local function Scan(g, from)
	local db = FR.QuestieDB and FR.QuestieDB()
	if not db then return nil end
	local lvl = UnitLevel("player") or 1
	local c = scanCache[g.title]
	if c and c.steps == g.steps and c.level == lvl then return c end
	local XP = QuestieModule("QuestXP")
	local green = GreenRange()
	local seen, entries = {}, {}
	for i = from, #g.steps do
		for _, e in ipairs(g.steps[i].elements) do
			if e.kind == "accept" and e.qid and not e.qids and not seen[e.qid] then
				seen[e.qid] = true
				if not FR.IsOnQuest(e.qid) and not FR.IsQuestCompleted(e.qid) and not FR.IsGivenUp(e.qid) then
					local okL, ql = pcall(db.QueryQuestSingle, e.qid, "questLevel")
					local xp = 0
					if XP and XP.GetQuestLogRewardXP then
						local okX, v = pcall(XP.GetQuestLogRewardXP, XP, e.qid, false)
						if okX and tonumber(v) then xp = tonumber(v) end
					end
					entries[#entries + 1] = { qid = e.qid, idx = i, level = okL and tonumber(ql) or nil, xp = xp }
				end
			end
		end
	end
	-- the median of the XP that is known
	local xs = {}
	for _, x in ipairs(entries) do if x.xp > 0 then xs[#xs + 1] = x.xp end end
	table.sort(xs)
	local median = #xs > 0 and xs[math.ceil(#xs / 2)] or 0
	local lowSet = {}
	for _, x in ipairs(entries) do
		if x.level and lvl - x.level > green then
			x.low, x.why = true, "grey (quest level " .. x.level .. ")"
		elseif median > 0 and x.xp > 0 and x.xp < LOW_SHARE * median then
			x.low, x.why = true, string.format("%d XP, median %d", x.xp, median)
		end
		x.keep = x.low
		if x.low then lowSet[x.qid] = true end
	end
	-- A quest that a quest which stays needs, stays: dropped quests have to take their followers along.
	for _ = 1, 5 do
		local changed = false
		for _, x in ipairs(entries) do
			if x.keep then
				local list, more = FR.MissedPreview(g, x.idx - 1, x.qid)
				local blocked = more > 0
				for _, r in ipairs(list) do
					if r.qid ~= x.qid and not lowSet[r.qid] then blocked = true end
				end
				if blocked then x.keep, x.why, changed = false, "another quest needs it", true; lowSet[x.qid] = nil end
			end
		end
		if not changed then break end
	end
	c = { steps = g.steps, level = lvl, entries = entries }
	if FR.FindSuggestedGuide then
		local title = FR:FindSuggestedGuide(g)
		if title and title ~= g.title then c.nextGuide = title end
	end
	scanCache[g.title] = c
	return c
end

local function LevelCard(g, step)
	if not FR:Get("adaptLevel") then return nil end
	local lo, hi = FR.GuideLevelRange(g)
	local lvl = UnitLevel("player") or 1
	if not (lo and hi and lvl >= hi + AHEAD) then return nil end
	local key = g.title .. "|level"
	if declined[key] or Never()[key] then return nil end
	local c = Scan(g, step.idx)
	if not c then return nil end
	local list = {}
	for _, x in ipairs(c.entries) do
		if x.keep and not FR.IsOnQuest(x.qid) and not FR.IsQuestCompleted(x.qid) and not FR.IsGivenUp(x.qid) then
			list[#list + 1] = x
		end
	end
	if #list == 0 then return nil end
	local names = {}
	for i = 1, math.min(#list, MAX_NAMES) do names[i] = FR.QuestName(list[i].qid) end
	local shown = table.concat(names, ", ") .. (#list > MAX_NAMES and ", ..." or "")
	local sug = { kind = "level", key = key, step = step,
		text = string.format(FR.L["You are level %d, ahead of this guide (levels %d-%d). %d quest(s) ahead give little or no XP at your level: %s. Skip them?"],
			lvl, lo, hi, #list, shown) }
	sug.buttons = {
		{ label = FR.L["Skip them"], weight = 0.3, onClick = function()
			local pruned = Pruned()
			for _, x in ipairs(list) do pruned[x.qid] = "level" end
			scanCache[g.title] = nil
			FR.suggestion, cand = nil, nil
			FR:Print(string.format(FR.L["Skipped %d quest(s) that give little XP at your level. /fr missed lists them."], #list))
			FR:Refresh()
		end },
	}
	if c.nextGuide then
		sug.buttons[#sug.buttons + 1] = { label = FR.L["Other guide"], weight = 0.3, onClick = function()
			FR.suggestion, cand = nil, nil
			FR:SetGuide(c.nextGuide, 1)
		end }
	end
	sug.buttons[#sug.buttons + 1] = { label = FR.L["Keep them"], weight = 0.25, onClick = function()
		declined[key] = true
		FR.suggestion, cand = nil, nil
		FR:Refresh()
	end }
	sug.buttons[#sug.buttons + 1] = { label = FR.L["Never"], weight = 0.2, onClick = function()
		Never()[key] = true
		FR.suggestion, cand = nil, nil
		FR:Refresh()
	end }
	return sug
end

-- Quests along the way ----------------------------------------------------------------------------------------
-- A quest the guides never mention, that Questie says you can accept, whose giver stands next to where you
-- are (or next to the points of the next steps), whose objectives lie close to its giver and that is handed
-- in nearby: offered as a detour (MissingQuest.lua: FR:StartDetour) that accepts it, does it and goes back to
-- the guide. Needs the Questie addon. The search runs over a few frames (never a hitch) every few seconds.
local Q_SCAN_EVERY = 15     -- seconds between two searches
local Q_FRESH = 45          -- seconds a result is still offered
local Q_GIVER_MAX = 250     -- yards from you or from the points of the next steps
local Q_TURNIN_MAX = 300    -- yards from the giver or from you / the points of the next steps
local Q_OBJ_MAX = 700       -- median yards from the objectives to the giver
local Q_MIN_SHARE = 0.01    -- share of a level the quest has to give
local Q_MAX_ABOVE = 3       -- quests more than this many levels above you are left out
local Q_LOOKAHEAD = 8       -- steps whose points count as "on the way"
local Q_MS_PER_FRAME = 4

local nearQ = { at = 0, last = 0, checked = 0 }   -- result = { qid, name, giver, giverDist, level, share, behind }
local scan      -- the search that is running
local zoneDB

local function Qdb() return FR.QuestieDB and FR.QuestieDB() end

local function QueryFn(kind)
	local db = Qdb()
	if not db then return nil end
	if kind == "quest" then return db.QueryQuestSingle
	elseif kind == "obj" then return db.QueryObjectSingle
	elseif kind == "item" then return db.QueryItemSingle end
	return db.QueryNPCSingle
end

local function QQ(kind, id, key)
	local fn = QueryFn(kind)
	if not fn then return nil end
	local ok, v = pcall(fn, id, key)
	if ok then return v end
end

local function ZoneMap(areaId)
	zoneDB = zoneDB or QuestieModule("ZoneDB")
	if not (zoneDB and zoneDB.GetUiMapIdByAreaId) then return nil end
	local ok, m = pcall(zoneDB.GetUiMapIdByAreaId, zoneDB, areaId)
	return ok and m or nil
end

local function IsDungeonArea(areaId)
	zoneDB = zoneDB or QuestieModule("ZoneDB")
	local d = zoneDB and zoneDB.GetDungeons and zoneDB:GetDungeons()
	return type(d) == "table" and d[areaId] ~= nil
end

-- A Questie spot (0-100 on a zone map) as a point of the world, like the guide's own points.
local function ToWorld(map, x, y)
	if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
	local ok, cont, pos = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(x / 100, y / 100))
	if not (ok and pos) then return nil end
	local n, w = pos:GetXY()
	return { n = n, w = w, cont = cont }
end

local function SameCont(a, b)
	return not a or not b or a == -1 or b == -1 or a == b
end

local function Dist(a, b)
	if not SameCont(a.cont, b.cont) then return nil end
	local dn, dw = a.n - b.n, a.w - b.w
	return math.sqrt(dn * dn + dw * dw)
end

-- The places of an NPC / object / item (its drops), as points; only those on the maps in `maps` when given.
-- Second value: some place lies in a dungeon.
local function Places(kind, id, maps)
	local spawns = QQ(kind, id, "spawns")
	if type(spawns) ~= "table" then return nil end
	local out, dungeon = {}, false
	for areaId, list in pairs(spawns) do
		if IsDungeonArea(areaId) then dungeon = true end
		local map = type(list) == "table" and ZoneMap(areaId)
		if map and (not maps or maps[map]) then
			local stepBy = math.max(1, math.floor(#list / 4))
			for i = 1, #list, stepBy do
				local c = list[i]
				if type(c) == "table" and tonumber(c[1]) and tonumber(c[2]) and c[1] >= 0 and c[2] >= 0 then
					local p = ToWorld(map, c[1], c[2])
					if p then out[#out + 1] = p end
				end
			end
		end
	end
	return out, dungeon
end

local function MinDist(pts, others)
	local best
	for _, a in ipairs(pts) do
		for _, b in ipairs(others) do
			local d = Dist(a, b)
			if d and (not best or d < best) then best = d end
		end
	end
	return best
end

-- Where you are and where the next steps lead: the places "on the way". Also the maps they are on.
local function Anchors(g, step)
	local list, maps = {}, {}
	local n, w, inst = FR.PlayerWorld()
	if n and w then list[#list + 1] = { n = n, w = w, cont = inst } end
	local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
	if map then maps[map] = true end
	for j = step.idx, math.min(#g.steps, step.idx + Q_LOOKAHEAD) do
		for _, e in ipairs(g.steps[j].elements) do
			if e.kind == "goto" and e.wp and FR:ResolveWaypoint(e.wp) and e.wp.north then
				list[#list + 1] = { n = e.wp.north, w = e.wp.west, cont = e.wp.instance }
				if e.wp.mapID then maps[e.wp.mapID] = true end
				break
			end
		end
	end
	return list, maps
end

-- Daily, weekly and repeatable quests are not part of a route.
local function Repeatable(qid)
	local special, flags = QQ("quest", qid, "specialFlags"), QQ("quest", qid, "questFlags")
	if type(special) == "number" and special % 2 == 1 then return true end
	if type(flags) == "number" then
		for _, bit in ipairs({ 4096, 32768, 65536 }) do
			if math.floor(flags / bit) % 2 == 1 then return true end
		end
	end
	return false
end

-- Judges one quest that its giver `npc` offers. Keeps the best one in scan.best.
local function Consider(qid, npc, giverPts, dGiver)
	local s = scan
	if s.seen[qid] then return end
	s.seen[qid] = true
	if FR.IsOnQuest(qid) or FR.IsQuestCompleted(qid) or FR.IsGivenUp(qid) or s.skip[qid] then return end
	if FR.GuideMentions(qid) then return end
	if not FR.QuestAvailable(qid) then return end
	if Repeatable(qid) then return end
	local req = QQ("quest", qid, "requiredSourceItems")
	if type(req) == "table" and #req > 0 then return end
	local ql = tonumber(QQ("quest", qid, "questLevel"))
	if ql and (s.lvl - ql > s.green or ql - s.lvl > Q_MAX_ABOVE) then return end
	local xp = 0
	if s.XP and s.XP.GetQuestLogRewardXP then
		local ok, v = pcall(s.XP.GetQuestLogRewardXP, s.XP, qid, false)
		if ok and tonumber(v) then xp = tonumber(v) end
	end
	local share = xp / s.xpMax
	if share < s.minShare then return end

	-- Where it is handed in: next to the giver, or next to you / the next steps.
	local fin = QQ("quest", qid, "finishedBy")
	local finPts = {}
	for _, id in ipairs(type(fin) == "table" and type(fin[1]) == "table" and fin[1] or {}) do
		for _, p in ipairs(Places("npc", id) or {}) do finPts[#finPts + 1] = p end
	end
	for _, id in ipairs(type(fin) == "table" and type(fin[2]) == "table" and fin[2] or {}) do
		for _, p in ipairs(Places("obj", id) or {}) do finPts[#finPts + 1] = p end
	end
	if #finPts == 0 then return end
	local dFin = math.min(MinDist(finPts, giverPts) or math.huge, MinDist(finPts, s.anchors) or math.huge)
	if dFin > Q_TURNIN_MAX * s.reach then return end

	-- Objectives: every one needs a known place, and they lie close to the giver.
	local dists = {}
	local obj = QQ("quest", qid, "objectives")
	if type(obj) == "table" then
		if obj[4] or (type(obj[6]) == "table" and #obj[6] > 0) then return end   -- reputation / spell objectives
		local function Group(kind, ids)
			local best
			for _, id in ipairs(ids) do
				local pts, dungeon = Places(kind, id)
				if dungeon then return false end
				local d = pts and #pts > 0 and MinDist(pts, giverPts)
				if d and (not best or d < best) then best = d end
			end
			if not best then return false end
			dists[#dists + 1] = best
			return true
		end
		for _, c in ipairs(type(obj[1]) == "table" and obj[1] or {}) do
			if not Group("npc", { c[1] }) then return end
		end
		for _, o in ipairs(type(obj[2]) == "table" and obj[2] or {}) do
			if not Group("obj", { o[1] }) then return end
		end
		for _, it in ipairs(type(obj[3]) == "table" and obj[3] or {}) do
			local ids = {}
			for _, id in ipairs(QQ("item", it[1], "npcDrops") or {}) do if #ids < 6 then ids[#ids + 1] = id end end
			local objs = {}
			for _, id in ipairs(QQ("item", it[1], "objectDrops") or {}) do if #objs < 4 then objs[#objs + 1] = id end end
			local best
			local function Try(kind, list)
				for _, id in ipairs(list) do
					local pts, dungeon = Places(kind, id)
					if dungeon then return end
					local d = pts and #pts > 0 and MinDist(pts, giverPts)
					if d and (not best or d < best) then best = d end
				end
			end
			Try("npc", ids)
			Try("obj", objs)
			if not best then return end
			dists[#dists + 1] = best
		end
	end
	table.sort(dists)
	local median = #dists > 0 and dists[math.ceil(#dists / 2)] or 0
	if median > Q_OBJ_MAX * s.reach then return end

	local detour = dGiver + median * 2 + dFin
	local score = share * 100 / (detour + 300)
	if not s.best or score > s.best.score then
		s.best = { qid = qid, npc = npc, level = ql, share = share, giverDist = dGiver, score = score, behind = s.behind }
	end
end

local function ScanNpc(npc)
	local s = scan
	local quests = s.by[npc]
	if type(quests) ~= "table" then return end
	local pts, dungeon = Places("npc", npc, s.maps)
	if dungeon or not pts or #pts == 0 then return end
	local d = MinDist(pts, s.anchors)
	if not d or d > Q_GIVER_MAX * s.reach then return end
	for qid in pairs(quests) do Consider(qid, npc, pts, d) end
end

local function StartScan(g, step)
	local AQ = QuestieModule("AvailableQuests")
	local by = AQ and AQ.__availableQuestsByNpc
	if type(by) ~= "table" then return end
	local anchors, maps = Anchors(g, step)
	if #anchors == 0 then return end
	local lo = FR.GuideLevelRange(g)
	local lvl = UnitLevel("player") or 1
	local behind = lo ~= nil and lvl <= lo - 2
	local npcs = {}
	for npc in pairs(by) do npcs[#npcs + 1] = npc end
	scan = { guide = g, by = by, npcs = npcs, i = 1, anchors = anchors, maps = maps, seen = {}, skip = {},
		lvl = lvl, green = GreenRange(), xpMax = math.max(1, UnitXPMax("player") or 1), XP = QuestieModule("QuestXP"),
		behind = behind, reach = behind and 1.5 or 1, minShare = behind and Q_MIN_SHARE / 2 or Q_MIN_SHARE }
	for key in pairs(declined) do
		local q = tostring(key):match("|quest|(%d+)$")
		if q then scan.skip[tonumber(q)] = true end
	end
	for key in pairs(Never()) do
		local q = tostring(key):match("|quest|(%d+)$")
		if q then scan.skip[tonumber(q)] = true end
	end
end

local worker = CreateFrame("Frame")
local function Work()
	local s = scan
	if not s then worker:SetScript("OnUpdate", nil) return end
	if s.guide ~= FR.current then scan = nil return end   -- another guide: this search is of no use
	local t0 = debugprofilestop()
	while s.i <= #s.npcs do
		local ok, err = pcall(ScanNpc, s.npcs[s.i])
		if not ok then nearQ.err, nearQ.last, scan = err, GetTime(), nil return end
		s.i = s.i + 1
		if debugprofilestop() - t0 > Q_MS_PER_FRAME then return end
	end
	nearQ.checked, nearQ.last, nearQ.at, nearQ.err = #s.npcs, GetTime(), GetTime(), nil
	local best = s.best
	if best then
		best.name = FR.QuestName(best.qid)
		best.giver = QQ("npc", best.npc, "name") or "?"
	end
	nearQ.result = best
	scan = nil
	FR:QueueRefresh()
end

local function MaybeScan()
	if scan or FR.suggestion or FR.peek or not FR:Get("adaptNearbyQuests") then return end
	local g = FR.current
	if not g or g.detour or not Qdb() then return end
	if GetTime() - nearQ.last < Q_SCAN_EVERY then return end
	if UnitAffectingCombat("player") or UnitIsDeadOrGhost("player") then return end
	local step = FR:GetStep()
	if not step or FR:IsStepFinished(step) then return end
	nearQ.last = GetTime()
	StartScan(g, step)
	if scan then worker:SetScript("OnUpdate", Work) end
end

local function QuestCard(g, step)
	if not FR:Get("adaptNearbyQuests") or FR.peek then return nil end
	local r = nearQ.result
	if not (r and GetTime() - nearQ.at <= Q_FRESH) then return nil end
	if step.empty or step.blank or step.generated or FR.IsSideStep(step) or IsTravelStep(step) or FR:IsStepFinished(step) then return nil end
	if UnitAffectingCombat("player") then return nil end
	if FR.IsOnQuest(r.qid) or FR.IsQuestCompleted(r.qid) or not FR.QuestAvailable(r.qid) then return nil end
	local key = g.title .. "|quest|" .. r.qid
	if declined[key] or Never()[key] then return nil end
	local text = string.format(FR.L["On your way: %s (level %d, about %d%% of a level) from %s, %d yd from your route. Add it? The guide goes on afterwards."],
		r.name or "?", r.level or 0, math.max(1, math.floor(r.share * 100 + 0.5)), r.giver or "?", math.floor(r.giverDist))
	if r.behind then text = text .. " " .. FR.L["(You are behind this guide's level.)"] end
	local sug = { kind = "quest", key = key, step = step, text = text }
	sug.buttons = {
		{ label = FR.L["Add quest"], weight = 0.4, onClick = function()
			local routeText = FR.BuildQuestRoute({ r.qid })
			FR.suggestion, cand = nil, nil
			declined[key] = true
			if not routeText then
				FR:Print(FR.L["No route to this quest is known."])
				FR:Refresh()
				return
			end
			FR:StartDetour({ name = r.name or "?", qid = r.qid, chain = { r.qid }, routeText = routeText })
		end },
		{ label = FR.L["Not now"], weight = 0.3, onClick = function()
			declined[key] = true
			FR.suggestion, cand = nil, nil
			FR:Refresh()
		end },
		{ label = FR.L["Never"], weight = 0.3, onClick = function()
			Never()[key] = true
			FR.suggestion, cand = nil, nil
			FR:Refresh()
		end },
	}
	return sug
end

-- A later step that is close by ----------------------------------------------------------------------------
-- The step you are on sends you far away, and one of the next steps lies right here: do it now. The guide
-- itself is never reordered. FR:PeekStep moves the current step to the nearby one and the guide comes back
-- to the step it started from once that one is done (Engine.lua: FR.peek, LeavePeek).

local NEAR_LOOKAHEAD = 12   -- steps looked at after the current one
local NEAR_MIN_AWAY = 400   -- the current step is at least this far away (yards)
local NEAR_MAX = 120        -- a later step has to be closer than this ...
-- ... and closer than a third of the way to the current step.

-- Labels other steps refer to ("#requires", "#completewith"): such a step is not done ahead of time.
local refsCache = setmetatable({}, { __mode = "k" })
local function Referenced(g, s)
	if type(s.label) ~= "string" then return false end
	local refs = refsCache[g.steps]
	if not refs then
		refs = {}
		for _, t in ipairs(g.steps) do
			if type(t.requires) == "string" then refs[t.requires] = true end
			if type(t.completewith) == "string" then refs[t.completewith] = true end
		end
		refsCache[g.steps] = refs
	end
	return refs[s.label] == true
end

-- Can the step be done right now, from where it stands? Only quest lines that are ready: an accept that
-- is possible, a turn-in that is complete, objectives of a quest in the log. Anything else (a vendor,
-- an item, a level, a note) is left to the guide's own order.
local function StepReady(step)
	if step.empty or step.blank or step.generated or step.requires or step.sticky or FR.IsSideStep(step) then return false end
	if FR:IsStepFinished(step) then return false end
	local work = false
	for _, e in ipairs(step.elements) do
		if not e.cond then
			local done, completable = FR:ElementState(step, e)
			if completable and not done and e.kind ~= "goto" then
				local k = e.kind
				if k == "accept" then
					local ok = false
					for _, id in ipairs(e.qids or { e.qid }) do
						if not FR.IsOnQuest(id) and FR.QuestAvailable(id) then ok = true end
					end
					if not ok then return false end
				elseif k == "turnin" then
					if not (e.qid and FR.IsOnQuest(e.qid) and FR.IsQuestReady(e.qid)) then return false end
				elseif k == "complete" then
					if not (e.qid and FR.IsOnQuest(e.qid)) then return false end
				else
					return false
				end
				work = true
			end
		end
	end
	return work
end

-- Yards from the player to the first point of a step, or nil (other continent, no point).
local function StepDistance(s)
	for _, e in ipairs(s.elements) do
		if e.kind == "goto" and e.wp and FR:ResolveWaypoint(e.wp) and e.wp.north then
			return (FR:GetWaypointVector({ wx = e.wp.north, wy = e.wp.west, cont = e.wp.instance }))
		end
	end
end

-- The nearest later step that qualifies: s, index, yards, yards to the current step.
local function FindNearby(g, step)
	local info = FR:GetWaypointInfo()
	if not (info and info.step == step) then return nil end
	local here = FR:GetWaypointVector(info)
	if not (here and here > NEAR_MIN_AWAY) then return nil end
	local best, bestI, bestD
	for j = step.idx + 1, math.min(#g.steps, step.idx + NEAR_LOOKAHEAD) do
		local s = g.steps[j]
		if IsTravelStep(s) and not FR:IsStepSkipped(s) then break end   -- never across a trip
		if not Referenced(g, s) and StepReady(s) then
			local d = StepDistance(s)
			if d and d < NEAR_MAX and d < here / 3 and (not bestD or d < bestD) then best, bestI, bestD = s, j, d end
		end
	end
	return best, bestI, bestD, here
end

function FR:PeekStep(j)
	local g = self.current
	if not (g and g.steps[j] and g.steps[self.stepIndex]) then return end
	self.peek = { guide = g, from = self.stepIndex, fromKey = FR.StepKey(g.steps[self.stepIndex]) }
	self.stepIndex = j
	self.wpOverride, self.pinnedStep, self.returnTo, self.replaying = nil, nil, nil, false
	self.suggestion, cand = nil, nil
	self:SaveState()
	self:Refresh()
end

local function NearCard(g, step)
	if not FR:Get("adaptNearbyStep") or FR.peek then return nil end
	if step.empty or step.blank or step.generated or FR.IsSideStep(step) or IsTravelStep(step) or FR:IsStepFinished(step) then return nil end
	local s, j, d, here = FindNearby(g, step)
	if not s then return nil end
	local key = g.title .. "|near|" .. FR.StepKey(step) .. "|" .. FR.StepKey(s)
	if declined[key] or Never()[key] then return nil end
	local sug = { kind = "near", key = key, step = step, to = j,
		text = string.format(FR.L["Step %d (%s) is only %d yd away, while this step is %d yd away. Do it now?"],
			j, FR.StepSummary(s), math.floor(d), math.floor(here)) }
	sug.buttons = {
		{ label = FR.L["Do it now"], weight = 0.4, onClick = function() FR:PeekStep(j) end },
		{ label = FR.L["Not now"], weight = 0.3, onClick = function()
			declined[key] = true
			FR.suggestion, cand = nil, nil
			FR:Refresh()
		end },
		{ label = FR.L["Never"], weight = 0.3, onClick = function()
			Never()[key] = true
			FR.suggestion, cand = nil, nil
			FR:Refresh()
		end },
	}
	return sug
end

-- Called from Refresh: keeps FR.suggestion in step with the current step.
function FR:UpdateSuggestions()
	local g = self.current
	local step = g and not g.detour and not self.peek and self:GetStep()
	local found
	-- The missing-quest card goes first.
	if step and not self.prompt then found = TripCard(g, step) or LevelCard(g, step) or NearCard(g, step) or QuestCard(g, step) end
	if not found then
		cand, self.suggestion = nil, nil
		return
	end
	local s = self.suggestion
	if s and s.key == found.key and s.step == step then return end
	self.suggestion = nil
	if not (cand and cand.key == found.key) then
		cand = { key = found.key, since = GetTime() }
		C_Timer.After(DELAY + 0.1, function() FR:QueueRefresh() end)
		return
	end
	if GetTime() - cand.since < DELAY then return end
	self.suggestion = found
end

-- Where you stand changes without any game event, so the position-based suggestions look again every second
-- (and the search for quests along the way starts from here).
local ticker = CreateFrame("Frame")
local tacc = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
	tacc = tacc + elapsed
	if tacc < 1 then return end
	tacc = 0
	if not (FR.current and (FR:Get("adaptNearbyStep") or FR:Get("adaptNearbyQuests"))) then return end
	MaybeScan()
	local before = FR.suggestion
	FR:UpdateSuggestions()
	if FR.suggestion ~= before then FR:UpdateUI() end
end)

-- /fr adapt ---------------------------------------------------------------------------------------------

function FR:PrintAdapt(reset)
	if reset then
		for k in pairs(declined) do declined[k] = nil end
		local never = Never()
		for k in pairs(never) do never[k] = nil end
		cand, self.suggestion = nil, nil
		self:Print(FR.L["Forgot the suggestions you turned off."])
		self:Refresh()
		return
	end
	local g = self.current
	local step = g and self:GetStep()
	if not step then
		self:Print(FR.L["No guide selected"])
		return
	end
	local function Line(t) DEFAULT_CHAT_FRAME:AddMessage("   " .. t) end
	self:Print(string.format("Step %d: %s", step.idx, FR.StepSummary(step)))
	local r = AnalyzeTrip(g, step.idx)
	if not r then
		Line("not a trip (a flight, hearthstone or zone step on its own)")
	else
		Line(string.format("trip: next trip at step %s, %d steps in between, place: %s",
			r.to > 0 and tostring(r.to) or "- (none within " .. MAX_LEG .. ")", r.real, tostring(r.place)))
		for _, x in ipairs(r.steps) do
			local s = g.steps[x.idx]
			if not (s.empty or s.blank) then
				local mark = (x.added or x.same) and "|cff888888-----|r" or x.alive and "|cff40ff40alive|r" or "|cffff8040dead |r"
				Line(string.format("%s step %d: %s |cff888888(%s)|r", mark, x.idx, FR.StepSummary(s), x.why))
			end
		end
		Line(r.dead and "-> every step is dead: the trip is offered" or "-> something is left to do: nothing is offered")
	end
	do
		local lo, hi = FR.GuideLevelRange(g)
		local lvl = UnitLevel("player") or 1
		if not (lo and hi) then
			Line("level: this guide has no level range in its name")
		elseif lvl < hi + AHEAD then
			Line(string.format("level: you are level %d, the guide is %d-%d (quests are only looked at from level %d)", lvl, lo, hi, hi + AHEAD))
		else
			local c = Scan(g, step.idx)
			if not c then
				Line("level: needs the Questie addon (quest levels and XP)")
			else
				Line(string.format("level: you are level %d, ahead of the guide %d-%d; quests still ahead:", lvl, lo, hi))
				for _, x in ipairs(c.entries) do
					local verdict = x.keep and "|cffff8040drop|r" or "keep"
					Line(string.format("   %s %s |cff888888(quest level %s, %d XP%s)|r", verdict, FR.QuestName(x.qid),
						tostring(x.level or "?"), x.xp, x.why and (", " .. x.why) or ""))
				end
				Line("   other guide: " .. tostring(c.nextGuide))
			end
		end
	end
	if self.peek then
		Line(string.format("doing step %d ahead of time; the guide goes back to step %d afterwards", step.idx, self.peek.from))
	else
		local info = self:GetWaypointInfo()
		local here = info and info.step == step and self:GetWaypointVector(info)
		if not here then
			Line("nearby step: this step's point is not measurable (other continent, or no point)")
		elseif here <= NEAR_MIN_AWAY then
			Line(string.format("nearby step: this step is %d yd away (a later step is only offered from %d yd)", here, NEAR_MIN_AWAY))
		else
			Line(string.format("nearby step: this step is %d yd away, looking at the next %d steps:", here, NEAR_LOOKAHEAD))
			for j = step.idx + 1, math.min(#g.steps, step.idx + NEAR_LOOKAHEAD) do
				local s = g.steps[j]
				if IsTravelStep(s) and not self:IsStepSkipped(s) then Line("   step " .. j .. ": a trip, nothing beyond it is looked at") break end
				if not (s.empty or s.blank) then
					local d = StepDistance(s)
					local why = Referenced(g, s) and "another step refers to its label"
						or (not StepReady(s)) and "not ready, or more than quests in it"
						or (not d) and "no point to measure"
						or (d >= NEAR_MAX) and "too far (" .. math.floor(d) .. " yd)"
						or (d >= here / 3) and "not much closer than this step"
						or "OK"
					Line(string.format("   step %d: %s |cff888888(%s)|r", j, FR.StepSummary(s), why))
				end
			end
		end
	end
	do
		if not Qdb() then
			Line("quests along the way: needs the Questie addon")
		else
			local age = nearQ.at > 0 and string.format("%d s ago", GetTime() - nearQ.at) or "not yet"
			Line(string.format("quests along the way: last search %s, %d giver(s) checked%s", age, nearQ.checked,
				scan and string.format(", running (%d of %d)", scan.i, #scan.npcs) or ""))
			if nearQ.err then Line("   |cffff8040search failed: " .. tostring(nearQ.err) .. "|r") end
			local r = nearQ.result
			if r then
				Line(string.format("   best: %s (quest %d, level %s, %.1f%% of a level) from %s, %d yd away%s", r.name or "?", r.qid,
					tostring(r.level or "?"), r.share * 100, r.giver or "?", r.giverDist, r.behind and ", you are behind the guide" or ""))
			else
				Line("   nothing found that is on the way and not in the guides")
			end
		end
	end
	if self.suggestion then Line("card: " .. self.suggestion.kind .. " " .. self.suggestion.key) end
	for k in pairs(declined) do Line("not now: " .. k) end
	for k in pairs(Never()) do Line("never: " .. k) end
end
