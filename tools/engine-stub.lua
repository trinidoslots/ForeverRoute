-- A stand-in for the game, for tools/Test-Engine.js. W is the world the tests change; the functions below answer
-- from it the way the client 1.60 does: GetItemInfo and other old globals do not exist, "secret" values raise an
-- error when they are compared or calculated with.
unpack = unpack or table.unpack
table.maxn = table.maxn or function(t) local n = 0 for k in pairs(t) do if type(k) == "number" and k > n then n = k end end return n end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
tinsert, tremove = table.insert, table.remove
function strsplit(sep, s)
	local out = {}
	for part in (s .. sep):gmatch("(.-)%" .. sep) do out[#out + 1] = part end
	return unpack(out)
end
date, time = os.date, os.time
bit = { band = function(a, b) return a & b end, bor = function(a, b) return a | b end }

W = {
	now = 1000, level = 10, xp = 0, xpMax = 1000, money = 0, class = "WARRIOR", race = "Orc", faction = "Horde", locale = "enUS",
	bags = {}, bank = {}, equipped = {}, spells = {}, quests = {}, completed = {}, skills = {}, auras = {}, cooldowns = {}, itemInfo = {},
	itemStats = {}, slots = {}, areas = {}, maps = {}, spellNames = {}, professionNames = {},
	zone = "Durotar", subzone = "", map = 1411, combat = false, bind = "", hardcore = false, npc = nil, calls = {},
}

local secretMeta = {}
local function Boom() error("attempt to use a secret value") end
for _, op in ipairs({ "__lt", "__le", "__add", "__sub", "__mul", "__div", "__concat", "__unm", "__index" }) do secretMeta[op] = Boom end
function Secret() return setmetatable({}, secretMeta) end
function issecretvalue(v) return type(v) == "table" and getmetatable(v) == secretMeta end

-- Time and timers --------------------------------------------------------------------------------------------------------
local timers = {}
function GetTime() return W.now end
C_Timer = { After = function(delay, fn) timers[#timers + 1] = { at = W.now + delay, fn = fn } end }
-- Lets `seconds` pass and runs what falls due, in order.
function Tick(seconds)
	local stop = W.now + (seconds or 0.3)
	while true do
		local best
		for i, t in ipairs(timers) do if t.at <= stop and (not best or t.at < timers[best].at) then best = i end end
		if not best then break end
		local t = table.remove(timers, best)
		W.now = math.max(W.now, t.at)
		t.fn()
	end
	W.now = stop
end

-- Frames -------------------------------------------------------------------------------------------------------------------
-- Any method exists; the ones the tests look at do something.
local frames = {}
local Frame = {}
Frame.RegisterEvent = function(self, event) self.events[event] = true end
Frame.RegisterUnitEvent = Frame.RegisterEvent
Frame.SetScript = function(self, name, fn) self.scripts[name] = fn end
Frame.GetScript = function(self, name) return self.scripts[name] end
Frame.HookScript = function(self, name, fn)
	local old = self.scripts[name]
	self.scripts[name] = function(...) if old then old(...) end fn(...) end
end
Frame.Show = function(self) local was = self.shown self.shown = true if not was and self.scripts.OnShow then self.scripts.OnShow(self) end end
Frame.Hide = function(self) local was = self.shown self.shown = false if was and self.scripts.OnHide then self.scripts.OnHide(self) end end
Frame.IsShown = function(self) return self.shown end
Frame.IsVisible = Frame.IsShown
Frame.SetShown = function(self, v) if v then self:Show() else self:Hide() end end
Frame.GetWidth = function() return 300 end
Frame.GetHeight = function() return 200 end
Frame.GetStringWidth = function() return 50 end
Frame.GetStringHeight = function() return 12 end
Frame.GetEffectiveScale = function() return 1 end
Frame.GetScale = function() return 1 end
Frame.GetFrameLevel = function() return 1 end
Frame.GetAlpha = function() return 1 end
Frame.GetNumPoints = function() return 1 end
Frame.GetPoint = function() return "LEFT", UIParent, "LEFT", 10, 10 end
Frame.GetText = function(self) return self.text end
Frame.SetText = function(self, t) self.text = t end
Frame.GetValue = function() return 1 end
Frame.GetFont = function() return "font", 12, "" end
Frame.GetParent = function(self) return self.parent end
Frame.SetParent = function(self, p) self.parent = p end
-- Protected frames (and frames that hold one) may not be moved in combat.
Frame.StartMoving = function(self)
	if self.secure and W.combat then W.blocked = "StartMoving" error("ADDON_ACTION_BLOCKED StartMoving") end
	self.moving = true
end
Frame.StopMovingOrSizing = function(self)
	if self.secure and W.combat then W.blocked = "StopMovingOrSizing" error("ADDON_ACTION_BLOCKED StopMovingOrSizing") end
	self.moving = false
end
for _, m in ipairs({ "SetPoint", "ClearAllPoints" }) do
	Frame[m] = function(self)
		if self.secure and W.combat then W.blocked = m error("ADDON_ACTION_BLOCKED " .. m) end
	end
end
local function NewFrame(name, parent, template)
	local f = { events = {}, scripts = {}, shown = true, name = name, parent = parent }
	if type(template) == "string" and template:find("Secure") then
		f.secure = true
		if parent then parent.secure = true end
	end
	setmetatable(f, { __index = function(_, k)
		if Frame[k] then return Frame[k] end
		if type(k) ~= "string" then return nil end
		if k:find("^Create") then return function(self) return NewFrame(nil, self) end end
		if k:find("^Set") or k:find("^Enable") or k:find("^Register") or k:find("^Unregister") or k:find("^Raise")
			or k:find("^Lock") or k:find("^Unlock") or k:find("^Add") or k:find("^Update") or k:find("^Play") or k:find("^Stop")
			or k == "ClearFocus" or k == "Disable" or k == "Clear" then
			return function() end
		end
		if k:find("^Get%u") or k:find("^Is%u") then return function() return nil end end
	end })
	frames[#frames + 1] = f
	if name then _G[name] = f end
	return f
end
function CreateFrame(_, name, parent, template) return NewFrame(name, parent, template) end
UIParent = NewFrame("UIParent")
GameTooltip = NewFrame("GameTooltip")
Minimap = NewFrame("Minimap")
UISpecialFrames = {}
function CreateFont() return NewFrame() end
-- Sends a game event to every frame that registered it, like the client: an error in a handler is thrown here.
function Fire(event, ...)
	for i = 1, #frames do
		local f = frames[i]
		if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f, event, ...) end
	end
end
function hooksecurefunc(a, b, c)
	local t, name, fn = _G, a, b
	if type(a) == "table" then t, name, fn = a, b, c end
	local old = t[name]
	t[name] = function(...) old(...) fn(...) end
end
CHAT = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) CHAT[#CHAT + 1] = text end }
SlashCmdList = {}
StaticPopupDialogs = {}
function InCombatLockdown() return W.combat end
function IsShiftKeyDown() return false end
function IsControlKeyDown() return false end
function IsAltKeyDown() return false end

-- The player ----------------------------------------------------------------------------------------------------------------
C_AddOns = { GetAddOnMetadata = function() return "test" end }
function GetLocale() return W.locale end
function UnitLevel() return W.level end
function UnitClass() return W.class, W.class end
function UnitRace() return W.race, W.race end
function UnitFactionGroup() return W.faction, W.faction end
function UnitSex() return 2 end
function UnitXP() return W.xp end
function UnitXPMax() return W.xpMax end
function UnitName(unit) if unit == "npc" then return W.npc and W.npc.name end return "Tester" end
function UnitGUID(unit) if unit == "npc" and W.npc then return "Creature-0-1-1-1-" .. W.npc.id .. "-0" end end
function UnitIsDeadOrGhost() return W.dead or false end
function UnitIsGhost() return W.ghost or false end
function UnitOnTaxi() return false end
function GetMoney() return W.money end
function GetZoneText() return W.zone end
function GetRealZoneText() return W.zone end
function GetSubZoneText() return W.subzone end
function GetBindLocation() return W.bind end
function IsInInstance() return W.instance or false, "none" end
C_GameRules = { IsHardcoreActive = function() return W.hardcore end }
C_Map = {
	GetBestMapForUnit = function() return W.map end,
	GetMapInfo = function(id) return W.maps[id] and { name = W.maps[id] } end,
	GetAreaInfo = function(id) return W.areas[id] end,
}
C_SpellBook = { IsSpellKnown = function(id) return W.spells[id] or false end }
C_Spell = {
	GetSpellCooldown = function(id)
		local c = W.cooldowns["spell" .. id] or { 0, 0 }
		return { startTime = c[1], duration = c[2] }
	end,
	GetSpellName = function(id) return W.spellNames[id] end,
	GetSpellInfo = function(id) return W.spellNames[id] and { name = W.spellNames[id] } end,
}
C_Container = { GetItemCooldown = function(id) local c = W.cooldowns["item" .. id] or { 0, 0 } return c[1], c[2], 1 end }
C_UnitAuras = { GetPlayerAuraBySpellID = function(id) return W.auras[id] and { spellId = id } or nil end }
C_Secrets = { ShouldAurasBeSecret = function() return W.secretAuras or false end }
C_Item = {
	GetItemCount = function(id, withBank) return (W.bags[id] or 0) + (withBank and W.bank[id] or 0) end,
	IsEquippedItem = function(id) return W.equipped[id] or false end,
	GetItemInfo = function(id) if W.itemInfo[id] then return unpack(W.itemInfo[id]) end end,
	GetItemStats = function(link) return W.itemStats[link] end,
}
function GetInventoryItemID(_, slot) return W.slots[slot] and W.slots[slot].id end
function GetInventoryItemLink(_, slot) return W.slots[slot] and W.slots[slot].link end
-- C_SkillInfo gives a table per line on this client.
C_SkillInfo = {
	GetNumSkillLines = function() return #W.skills end,
	GetSkillLineInfo = function(i) local s = W.skills[i] return { name = s[1], rank = s[2], maxRank = 300, isHeader = s[2] == nil } end,
}
C_TradeSkillUI = { GetTradeSkillDisplayName = function(id) return W.professionNames[id] end }

-- Quests ------------------------------------------------------------------------------------------------------------------------
-- W.quests[id] = { title =, complete =, objectives = { { text =, finished =, numFulfilled =, numRequired = } } }
local function QuestList()
	local ids = {}
	for id in pairs(W.quests) do ids[#ids + 1] = id end
	table.sort(ids)
	return ids
end
C_QuestLog = {
	GetNumQuestLogEntries = function() return #QuestList() end,
	GetInfo = function(i) local id = QuestList()[i] return id and { questID = id, title = W.quests[id].title or ("Quest " .. id), isHeader = false } end,
	IsOnQuest = function(id) return W.quests[id] ~= nil end,
	IsComplete = function(id) return W.quests[id] ~= nil and W.quests[id].complete or false end,
	IsQuestFlaggedCompleted = function(id) return W.completed[id] or false end,
	GetQuestObjectives = function(id) return W.quests[id] and W.quests[id].objectives or {} end,
	GetTitleForQuestID = function(id) return W.quests[id] and W.quests[id].title end,
}
function GetQuestID() return W.questID or 0 end
local function Note(name) return function(...) W.calls[#W.calls + 1] = { name, ... } end end
AcceptQuest, CompleteQuest, GetQuestReward = Note("AcceptQuest"), Note("CompleteQuest"), Note("GetQuestReward")
function IsQuestCompletable() return true end
function GetNumQuestChoices() return W.choices or 0 end
C_GossipInfo = {
	GetOptions = function() return {} end, SelectOption = Note("SelectOption"),
	GetAvailableQuests = function() return W.offers or {} end, GetActiveQuests = function() return W.active or {} end,
	SelectAvailableQuest = Note("SelectAvailableQuest"), SelectActiveQuest = Note("SelectActiveQuest"),
}
-- Was the game function called (with this first argument)?
function Called(name, arg)
	for _, c in ipairs(W.calls) do if c[1] == name and (arg == nil or c[2] == arg) then return true end end
	return false
end
function Talk(event, npcId, npcName, questID)
	W.npc, W.questID = { id = npcId or 1, name = npcName or "Somebody" }, questID
	Fire(event)
	Tick(1)
end

-- The addon ------------------------------------------------------------------------------------------------------------------------
ns = {}
-- After the engine files: what the window, the map and the saved positions would do.
function AfterEngine()
	FR = ns.FR
	W.updates = 0
	function FR:UpdateUI() W.updates = W.updates + 1 end
	for _, m in ipairs({ "RestorePositions", "RestoreActivePositions", "ApplySettings", "RegisterOptions", "UpdateMinimapButton", "LoadImports" }) do
		FR[m] = function() end
	end
	FR.frame = FR.frame or NewFrame()
	function FR:GetZoneID(name) for id, n in pairs(W.maps) do if n == name then return id end end end
	function FR:ResolveWaypoint() return false end
	function FR:GetWaypointVector() return nil end
	function FR:Confirm(_, fn) fn() end
end

-- Opens a guide with these steps ("\n" separated text after the header); `at` = the step to stand on.
function Open(text, header)
	local n = (OPENED or 0) + 1
	OPENED = n
	local g, why = FR.RegisterGuide("#forever\n#name " .. n .. "-" .. (n + 1) .. " Test\n#group Test\n" .. (header or "") .. "\n" .. text)
	assert(g, why)
	FR:SetGuide(g.title, 1)
	Tick(1)
	return g
end
function ErrorCount()
	local n = 0
	for _, e in ipairs(ForeverRouteDB and ForeverRouteDB.errors or {}) do n = n + (e.count or 1) end
	return n
end
function eq(what, got, want)
	if got ~= want then error(what .. ": got " .. tostring(got) .. ", wanted " .. tostring(want), 0) end
end
-- On which step is the guide? Fails with the step that is open instead.
function At(want, what) Tick(3) eq((what or "step") .. " number", FR.stepIndex, want) end
