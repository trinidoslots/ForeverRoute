-- Accepts and turns in the quests of the current steps automatically, like
-- RestedXP. Only quests the guide asks for right now (the shown steps and
-- the next two) are touched. Hold Shift while talking to an NPC to do it by
-- hand. Quests with a choice of rewards are left to the player.
local _, ns = ...
local FR = ns.FR

local LOOKAHEAD = 2

-- Quest ids the guide wants accepted / turned in right now.
local function Wanted()
	local accept, turnin = {}, {}
	local g = FR.current
	if not (g and g.steps) then return accept, turnin end
	local steps = {}
	for _, s in ipairs(FR:GetActiveSteps()) do steps[#steps + 1] = s end
	local i = FR.stepIndex
	for _ = 1, LOOKAHEAD do
		i = FR:NextVisibleIndex(i)
		if not i then break end
		steps[#steps + 1] = g.steps[i]
	end
	for _, s in ipairs(steps) do
		if not FR:IsStepSkipped(s) then
			for _, e in ipairs(s.elements) do
				if e.noAuto then
					-- the guide wants this one done by hand (Parser.lua)
				elseif e.kind == "accept" and e.qid then
					accept[e.qid] = true
					for _, id in ipairs(e.qids or {}) do accept[id] = true end   -- ".acceptmultiple"
				elseif e.kind == "turnin" and e.qid then turnin[e.qid] = true end
			end
		end
	end
	return accept, turnin
end

local function Enabled(key)
	return ForeverRouteDB and FR:Get(key) and not (IsShiftKeyDown and IsShiftKeyDown())
end

local function TitleOf(qid)
	local t = FR.QuestTitle(qid)
	if t then return t end
	if C_QuestLog and C_QuestLog.GetTitleForQuestID then
		local ok, title = pcall(C_QuestLog.GetTitleForQuestID, qid)
		if ok and title then return title end
	end
end

-- Id from a list entry, or the wanted id whose title matches.
local function Match(id, title, wanted)
	if id and id > 0 then return wanted[id] and id or nil end
	if not title then return nil end
	for qid in pairs(wanted) do
		if TitleOf(qid) == title then return qid end
	end
end

local function CurrentQuestID()
	local id = GetQuestID and GetQuestID()
	return (id and id > 0) and id or nil
end

local handlers = {}

-- Id of the NPC whose talk window is open.
local function NpcId()
	local kind, id = FR.UnitNpcId("npc")
	if not kind then kind, id = FR.UnitNpcId("target") end
	if kind == "Creature" or kind == "Vehicle" then return id end
end

-- What the quest giver offers ------------------------------------------------------------
-- An accept step is only passed because "the quest is not available" after you stood in front of the
-- giver and opened their dialog and the quest was not in it (Engine.lua, FR:UnavailableReason).
-- FR.notOffered[qid] = { npc = id, name = NPC name } lives for this session only. Nothing is noted
-- when the NPC is not the giver of the quest, or when the list cannot be read with certainty.
FR.notOffered = FR.notOffered or {}
-- FR.offeredSeen[qid] = true: some NPC's dialog offered the quest this session. That is proof the quest can
-- be accepted, so FR.QuestAvailable (Conditions.lua) believes it over Questie.
FR.offeredSeen = FR.offeredSeen or {}

-- Quest actions (accept, hand in) are spaced ACTION_GAP seconds apart, so the game and the guide have
-- settled between a turn-in and the accept that follows it. The action only runs if the same dialog
-- is still open and Shift is not held by then.
local ACTION_GAP = 0.5
local lastAction = 0
local dialogToken = 0   -- changes with every dialog event: an action waiting for an older dialog is dropped

local function Spaced(fn)
	local now = GetTime()
	local at = math.max(now, lastAction + ACTION_GAP)
	lastAction = at
	if at <= now then
		fn()
		return
	end
	local mine = dialogToken
	C_Timer.After(at - now, function()
		if mine ~= dialogToken or not FR.dialogOpen then return end
		if IsShiftKeyDown and IsShiftKeyDown() then return end
		FR.Safe("quest action", fn)
	end)
end

-- Is the NPC whose dialog is open the giver of the quest line `qid` of this step?
local function IsGiver(step, qid, npc, name)
	if npc and FR.QuestGiverNpcs then
		for _, id in ipairs(FR.QuestGiverNpcs(qid)) do
			if id == npc then return true end
		end
	end
	if name == "" then return false end
	local low = name:lower()
	for _, t in ipairs(step.elements) do
		if t.kind == "target" and t.targets then
			for _, n in ipairs(t.targets) do
				n = tostring(n)
				if npc and t.npcIds and t.npcIds[n] == npc then return true end
				if n:lower() == low or tostring(FR.NpcName(n)):lower() == low then return true end
			end
		end
	end
	return false
end

-- `offers` = the quests the open dialog offers: a list of { id = questID or nil, title = text or nil }.
local function RecordOffers(offers)
	for _, o in ipairs(offers) do
		if o.id and o.id > 0 then FR.offeredSeen[o.id] = true end
	end
	if not (ForeverRouteDB and FR:Get("skipUnavailable")) then return end
	local npc, name = NpcId(), FR.SafeText(UnitName, "npc")
	local changed = false
	for _, step in ipairs(FR:GetActiveSteps()) do
		for _, e in ipairs(step.elements) do
			if e.kind == "accept" and not e.cond and not FR:ElementState(step, e) then
				for _, qid in ipairs(e.qids or { e.qid }) do
					local title = FR.QuestTitle(qid)
					local offered, unsure = false, false
					for _, o in ipairs(offers) do
						if o.id and o.id > 0 then
							if o.id == qid then offered = true end
						elseif title then
							if o.title == title then offered = true end
						else
							unsure = true   -- an entry without an id and no title to compare with
						end
					end
					if offered then
						if FR.notOffered[qid] then FR.notOffered[qid], changed = nil, true end
					elseif not unsure and not FR.notOffered[qid] and IsGiver(step, qid, npc, name)
						and not FR.IsOnQuest(qid) and not FR.IsQuestCompleted(qid) then
						FR.notOffered[qid], changed = { npc = npc, name = name }, true
					end
				end
			end
		end
	end
	if changed then FR:QueueRefresh() end
end

-- Gossip automation, like RestedXP: the steps on screen can ask for options
-- of the talk window (.skipgossip / .skipgossipid). Hold Shift to do it by hand.
local function SelectGossip()
	if not Enabled("autoGossip") then return false end
	local G = C_GossipInfo
	if not (G and G.GetOptions and G.SelectOption) then return false end
	local options = G.GetOptions() or {}
	if #options == 0 then return false end
	local quests = 0
	if G.GetAvailableQuests then quests = quests + #(G.GetAvailableQuests() or {}) end
	if G.GetActiveQuests then quests = quests + #(G.GetActiveQuests() or {}) end
	local npc = NpcId()
	local function Pick(i)
		local o = options[i]
		if o and o.gossipOptionID then G.SelectOption(o.gossipOptionID, "", true) return true end
		return false
	end
	for _, s in ipairs(FR:GetActiveSteps()) do
		if not FR:IsStepSkipped(s) then
			for _, e in ipairs(s.elements) do
				if e.gossipIds then
					for _, id in ipairs(e.gossipIds) do
						for _, o in ipairs(options) do
							if o.gossipOptionID == id then
								G.SelectOption(id, "", true)
								if e.timer and FR.StartTimer then FR:StartTimer(e.timer, e.timerText) end
								return true
							end
						end
					end
				elseif e.gossipId then
					-- ".gossipoption id": pick it and tick the line.
					for _, o in ipairs(options) do
						if o.gossipOptionID == e.gossipId then
							G.SelectOption(e.gossipId, "", true)
							FR:SetMarked(s, e, true)
							FR:QueueRefresh()
							return true
						end
					end
				elseif e.gossip then
					local args = e.gossip.args
					local n, id = #args, args[1]
					if n == 0 then
						if quests == 0 and Pick(1) then return true end
					elseif n == 1 then
						local index
						if npc and npc == id then index = 1 elseif id and id <= 9 then index = id end
						if index and quests == 0 and Pick(index) then return true end
					elseif npc and (id == npc or id == 0) then
						-- Several options for the same NPC: one more each time it is opened.
						e.gossipIndex = e.gossipIndex and (((e.gossipIndex - 1) % (n - 1)) + 2) or 2
						local option = args[e.gossipIndex]
						if option and Pick(option) then return true end
					end
				end
			end
		end
	end
	return false
end

-- A closed talk window starts the option cycle of ".skipgossip npc,1,2,..." over.
local function ResetGossipCycle()
	for _, s in ipairs(FR:GetActiveSteps()) do
		for _, e in ipairs(s.elements) do e.gossipIndex = nil end
	end
end

-- NPC with a gossip window: pick a finished quest to hand in, else a quest to take.
function handlers.GOSSIP_CLOSED() ResetGossipCycle() end

function handlers.GOSSIP_SHOW()
	local G = C_GossipInfo
	if not G then return end
	if G.GetAvailableQuests then
		local offers = {}
		for _, q in ipairs(G.GetAvailableQuests() or {}) do offers[#offers + 1] = { id = q.questID, title = q.title } end
		RecordOffers(offers)
	end
	if SelectGossip() then return end
	local accept, turnin = Wanted()
	local plain   -- a wanted quest without objectives: the list does not call it complete (like RestedXP: tried last)
	if Enabled("autoTurnin") and G.GetActiveQuests then
		for _, q in ipairs(G.GetActiveQuests() or {}) do
			local id = Match(q.questID, q.title, turnin)
			if id and q.isComplete then
				Spaced(function() G.SelectActiveQuest(id) end)
				return
			end
			if id and not plain and FR.QuestWithoutObjectives(id) then plain = id end
		end
	end
	if Enabled("autoAccept") and G.GetAvailableQuests then
		for _, q in ipairs(G.GetAvailableQuests() or {}) do
			local id = Match(q.questID, q.title, accept)
			if id then
				Spaced(function() G.SelectAvailableQuest(id) end)
				return
			end
		end
	end
	if plain then Spaced(function() G.SelectActiveQuest(plain) end) end
end

-- NPC without gossip that offers several quests.
function handlers.QUEST_GREETING()
	if GetNumAvailableQuests and GetAvailableTitle then
		local offers = {}
		for i = 1, GetNumAvailableQuests() do
			offers[#offers + 1] = {
				id = GetAvailableQuestID and GetAvailableQuestID(i) or nil,
				title = GetAvailableTitle(i),
			}
		end
		RecordOffers(offers)
	end
	local accept, turnin = Wanted()
	local plain   -- as in GOSSIP_SHOW
	if Enabled("autoTurnin") and GetNumActiveQuests then
		for i = 1, GetNumActiveQuests() do
			local title, done = GetActiveTitle(i)
			local id = GetActiveQuestID and GetActiveQuestID(i)
			local qid = Match(id, title, turnin)
			if qid and done ~= false then
				Spaced(function() SelectActiveQuest(i) end)
				return
			end
			if qid and not plain and FR.QuestWithoutObjectives(qid) then plain = i end
		end
	end
	if Enabled("autoAccept") and GetNumAvailableQuests then
		for i = 1, GetNumAvailableQuests() do
			local title = GetAvailableTitle(i)
			local id = GetAvailableQuestID and GetAvailableQuestID(i)
			if Match(id, title, accept) then
				Spaced(function() SelectAvailableQuest(i) end)
				return
			end
		end
	end
	if plain then Spaced(function() SelectActiveQuest(plain) end) end
end

-- Availability may have changed: what the NPCs did not offer before is asked again.
function handlers.QUEST_TURNED_IN() wipe(FR.notOffered) wipe(FR.offeredSeen) end
function handlers.PLAYER_LEVEL_UP() wipe(FR.notOffered) wipe(FR.offeredSeen) end

-- Only here so the events are registered: the dispatcher below notes them for the quest-condition hold.
function handlers.QUEST_ACCEPTED() end
function handlers.QUEST_FINISHED() end

function handlers.QUEST_DETAIL()
	-- A quest that is shown is offered: it is not "not offered" any more, and it can be accepted.
	local shown = CurrentQuestID()
	if shown then
		FR.notOffered[shown] = nil
		FR.offeredSeen[shown] = true
	end
	if not Enabled("autoAccept") then return end
	local id = CurrentQuestID()
	local accept = Wanted()
	if not (id and accept[id]) then return end
	Spaced(function()
		if QuestGetAutoAccept and QuestGetAutoAccept() then
			if AcknowledgeAutoAcceptQuest then AcknowledgeAutoAcceptQuest() end
		else
			AcceptQuest()
		end
	end)
end

function handlers.QUEST_PROGRESS()
	if not Enabled("autoTurnin") then return end
	local id = CurrentQuestID()
	local _, turnin = Wanted()
	if id and turnin[id] and IsQuestCompletable and IsQuestCompletable() then Spaced(CompleteQuest) end
end

function handlers.QUEST_COMPLETE()
	if not Enabled("autoTurnin") then return end
	local id = CurrentQuestID()
	local _, turnin = Wanted()
	if not (id and turnin[id]) then return end
	local choices = GetNumQuestChoices and GetNumQuestChoices() or 0
	if choices <= 1 then Spaced(function() GetQuestReward(choices) end) end
end

-- Quest events: a dialog is open from its first event until it closes, and every quest event renews the
-- short hold on quest conditions (Engine.lua, FR:NoteQuestEvent), so a step is not passed in the middle of
-- its own turn-in / accept chain.
local OPENS = { GOSSIP_SHOW = true, QUEST_GREETING = true, QUEST_DETAIL = true, QUEST_PROGRESS = true, QUEST_COMPLETE = true }
local CLOSES = { GOSSIP_CLOSED = true, QUEST_FINISHED = true }
local NOTES = { QUEST_ACCEPTED = true, QUEST_TURNED_IN = true }

local ev = CreateFrame("Frame")
for event in pairs(handlers) do pcall(ev.RegisterEvent, ev, event) end
ev:SetScript("OnEvent", function(_, event)
	if OPENS[event] then
		dialogToken = dialogToken + 1
		FR.dialogOpen = true
		FR:NoteQuestEvent()
	elseif CLOSES[event] then
		dialogToken = dialogToken + 1
		FR.dialogOpen = false
		FR:NoteQuestEvent()
	elseif NOTES[event] then
		FR:NoteQuestEvent()
	end
	if not FR.current then return end
	-- The quest log may be a moment behind; read it fresh.
	if FR.InvalidateQuestLog then FR:InvalidateQuestLog() end
	FR.Safe("quest " .. event, handlers[event])
end)
