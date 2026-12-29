-- The tests of tools/Test-Engine.js. Each one runs in its own Lua VM: setup() before the addon loads, run() after login.
-- The world W and the helpers (Open, At, Fire, Tick, Talk, eq ...) are in tools/engine-stub.lua.
TESTS = {}
local function test(name, run, setup) TESTS[#TESTS + 1] = { name = name, run = run, setup = setup } end

-- The last step of the small guides here: something that is never done by itself.
local STOP = "\nstep\n+Stop here"

test("a plain guide runs: accept, objective, turn in", function()
	Open("step\n.accept 100 >> Accept\nstep\n.complete 100,1\nstep\n.turnin 100 >> Turn in" .. STOP)
	At(1)
	W.quests[100] = { title = "Q", objectives = { { text = "Boar slain: 0/3", finished = false } } }
	Fire("QUEST_ACCEPTED", 100) At(2)
	W.quests[100].objectives[1].finished = true
	Fire("QUEST_LOG_UPDATE") At(3)
	W.quests[100], W.completed[100] = nil, true
	Fire("QUEST_TURNED_IN", 100) At(4)
	eq("errors", ErrorCount(), 0)
end)

-- 1. Crashes and freezes ---------------------------------------------------------------------------------------------------

test("item quality / level of worn items without the old GetItemInfo", function()
	W.slots[16] = { id = 5, link = "item:5" }
	W.itemInfo[5] = { "Axe", "link", 2, 33 }
	W.itemStats["item:5"] = { ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 4.2 }
	eq("quality", FR.ItemStat(16, "QUALITY"), 2)
	eq("level", FR.ItemStat(16, "LEVEL"), 33)
	eq("damage", FR.ItemStat(16, "ITEM_MOD_DAMAGE_PER_SECOND_SHORT"), 4.2)
	Open("step\n.itemStat 16,QUALITY,<7\n+Equip it\nstep\n+Next")
	At(1)
	eq("errors", ErrorCount(), 0)
end)

test("crash guard: a broken step does not stop the guide", function()
	Open("step\n+One\nstep\n+Two")
	FR:GetStep().elements[1] = setmetatable({}, { __index = function() error("boom") end })
	Fire("BAG_UPDATE_DELAYED") Tick(1)
	eq("step stays", FR.stepIndex, 1)
	eq("error noted", ErrorCount() > 0, true)
	FR:NextStep()
	At(2)
end)

test("secret cooldowns and auras leave the step as it is", function()
	W.cooldowns.item6948 = { Secret(), Secret() }
	Open("step\n.cooldown item,6948,>2\n+Hearth\nstep\n+Next")
	At(1, "secret cooldown")
	eq("cooldown unknown", FR.Cooldown("item", 6948), nil)
	W.secretAuras = true
	Open("step\n.aura -123\n+While the aura is there\nstep\n+Next")
	At(1, "secret aura")
	Open("step\n.aura -123 >> Lose the aura\nstep\n+Next")
	At(1, "secret aura line")
	eq("errors", ErrorCount(), 0)
end)

test("errors in the quest automation are reported", function()
	Open("step\n.accept 100 >> Accept" .. STOP)
	AcceptQuest = function() error("accept failed") end
	Talk("QUEST_DETAIL", 1, "Giver", 100)
	eq("reported", ErrorCount(), 1)
	C_GossipInfo.GetAvailableQuests = function() error("gossip failed") end
	Talk("GOSSIP_SHOW", 1, "Giver")
	eq("both reported", ErrorCount(), 2)
end)

-- 2. Actions the game blocks ---------------------------------------------------------------------------------------------------

-- The window code with the real files: the texts, bars and settings.
local function LoadWindows()
	local keep = {}
	for _, m in ipairs({ "UpdateUI", "RestorePositions", "ApplySettings", "UpdateMinimapButton", "ResolveWaypoint", "GetWaypointVector", "GetZoneID" }) do
		keep[m] = FR[m]
	end
	FR.arrow = CreateFrame("Frame")
	for _, f in ipairs({ "UI.lua", "ActiveFrames.lua", "Settings.lua" }) do LoadAddonFile(f) end
	for m, fn in pairs(keep) do FR[m] = fn end
end

test("the bars are not moved in combat", function()
	LoadWindows()
	local bar = FR.targetsBar
	bar.secure = true
	bar.scripts.OnDragStart(bar)
	eq("moves out of combat", bar.moving, true)
	bar.scripts.OnDragStop(bar)
	eq("position saved", ForeverRouteDB.posActiveTargets ~= nil, true)
	W.combat = true
	bar.scripts.OnDragStart(bar)
	bar.scripts.OnDragStop(bar)
	eq("nothing blocked", W.blocked, nil)
	-- combat starts in the middle of a drag
	W.combat, ForeverRouteDB.posActiveTargets = false, nil
	bar.scripts.OnDragStart(bar)
	Fire("PLAYER_REGEN_DISABLED")
	W.combat = true
	eq("drag ended", bar.moving, false)
	eq("position saved at the start of combat", ForeverRouteDB.posActiveTargets ~= nil, true)
	bar.scripts.OnDragStop(bar)
	eq("still nothing blocked", W.blocked, nil)
end)

test("the settings never touch the game's options window", function()
	local entry
	Settings = {
		RegisterCanvasLayoutCategory = function(frame) entry = frame return { GetID = function() return 1 end } end,
		RegisterAddOnCategory = function() end,
		OpenToCategory = function() W.blocked = "OpenSettingsPanel" end,
	}
	HideUIPanel = function() W.blocked = "HideUIPanel" end
	SettingsPanel = CreateFrame("Frame")
	LoadWindows()
	FR:RegisterOptions()
	eq("the settings are not in the game's window", entry ~= nil and entry ~= FR.settingsFrame, true)
	for _, combat in ipairs({ false, true }) do
		W.combat = combat
		FR.settingsFrame:Hide()
		FR:ToggleSettings()
		eq("open", FR.settingsFrame:IsShown(), true)
		FR:ToggleSettings()
		eq("closed", FR.settingsFrame:IsShown(), false)
	end
	eq("nothing blocked", W.blocked, nil)
	eq("errors", ErrorCount(), 0)
end)

-- 3. Guide rules --------------------------------------------------------------------------------------------------------------

test(".train spell,1 passes the step when the spell is known", function()
	W.spells[772] = true
	Open("step\n.train 772,1\n+Learn Rend\nstep\n+Next")
	At(2)
	W.spells[772] = nil
	Open("step\n.train 772,1\n+Learn Rend\nstep\n+Next")
	At(1, "not known")
	W.spells[772] = true
	Fire("LEARNED_SPELL_IN_TAB") At(2, "learned")
end)

test(".train spell,3 passes the step when the spell is not known", function()
	Open("step\n.train 772,3\n+Use Rend\nstep\n+Next")
	At(2)
	W.spells[772] = true
	Open("step\n.train 772,3\n+Use Rend\nstep\n+Next")
	At(1, "known")
	Open("step\n.train 100 >> Learn Charge\nstep\n+Next")
	At(1, "a plain .train line waits")
	W.spells[100] = true
	Fire("LEARNED_SPELL_IN_TAB") At(2, "a plain .train line is done")
end)

test("a spell only the older function knows counts", function()
	IsPlayerSpell = function(id) return id == 5 end
	FR = nil
	for _, f in ipairs({ "Core.lua" }) do LoadAddonFile(f) end
	eq("known", ns.FR.SpellKnown(5), true)
	eq("not known", ns.FR.SpellKnown(6), false)
end)

test(".collect of an item that starts a quest is done with the quest", function()
	Open("step\n.collect 1307,1,123\n.accept 123 >> Accept" .. STOP)
	At(1)
	W.bags[1307] = 1
	Fire("BAG_UPDATE_DELAYED") At(1, "item found, quest not taken")
	W.bags[1307], W.quests[123] = nil, { title = "Q" }
	Fire("QUEST_ACCEPTED", 123) At(2, "quest taken, item used up")
	-- the item in an earlier step than the quest
	W.quests[123] = { title = "Q" }
	Open("step\n.collect 1307,1,123\nstep\n.accept 123 >> Accept" .. STOP)
	At(3, "had the quest already")
end)

test(".collect with a quest and no objective is done while you have the quest", function()
	W.quests[756] = { title = "Totem", objectives = { { text = "Claws: 0/6", finished = false } } }
	Open("step\n.collect 4802,6,756 >> Collect 6 claws" .. STOP)
	At(2)
	-- flag 16 does not change that
	Open("step\n.collect 4802,6,756,0,16 >> Collect 6 claws" .. STOP)
	At(2, "flag 16")
end)

test(".collect with an objective or without a quest waits for the items", function()
	W.quests[756] = { title = "Totem", objectives = { { text = "Claws: 0/6", finished = false } } }
	Open("step\n.collect 4802,6,756,1 >> Collect 6 claws" .. STOP)
	At(1)
	W.bags[4802] = 6
	Fire("BAG_UPDATE_DELAYED") At(2)
	Open("step\n.collect 4803,6 >> Collect 6 claws" .. STOP)
	At(1, "without a quest")
	Open("step\n.collect 4803,6,756,1 >> Collect 6 claws" .. STOP)
	At(1)
	W.quests[756].complete = true
	Fire("QUEST_LOG_UPDATE") At(2, "quest complete")
	Open("step\n.collect 4803,6,756,1,16 >> Collect 6 claws" .. STOP)
	At(1, "flag 16: the quest does not count")
end)

test(".collect: the skill lowers the amount", function()
	W.skills = { { "Cooking", 5 } }
	Open("step\n.collect 769,10,86,1,0x20,cooking" .. STOP)
	At(1)
	W.bags[769] = 4
	Fire("BAG_UPDATE_DELAYED") At(1, "4 of 5")
	W.skills[1][2] = 6
	Fire("SKILL_LINES_CHANGED") At(2, "4 of 4")
	W.skills[1][2] = 50
	W.bags = {}
	Open("step\n.collect 769,10,86,1,0x20,cooking" .. STOP)
	At(2, "none needed")
	Open("step\n.collect 769,10,86,1,0x20,cooking,1,1,3" .. STOP)
	At(1, "never below 3")
end)

test(".collect: quest progress lowers the amount", function()
	W.quests[905] = { title = "Q", objectives = { { text = "Nest: 1/1", finished = true, numFulfilled = 1 }, { text = "Nest: 0/1", finished = false, numFulfilled = 0 },
		{ text = "Nest: 0/1", finished = false, numFulfilled = 0 } } }
	W.bags[5165] = 2
	Open("step\n.collect 5165,3,905,7,2" .. STOP)
	At(2, "2 of 2")
	W.bags[5165] = 1
	Open("step\n.collect 5165,3,905,7,2" .. STOP)
	At(1, "1 of 2")
	local e = FR.current.steps[1].elements[1]
	local have, need = FR.CollectState(e)
	eq("have", have, 1) eq("need", need, 2)
end)

test(".collect: bank, several items, none at all", function()
	W.bank[10] = 5
	Open("step\n.collect 10,5,1,1" .. STOP)
	At(1, "bank not counted")
	Open("step\n.collect 10,5,1,1,8" .. STOP)
	At(2, "bank counted")
	W.bags[11], W.bags[12] = 2, 3
	Open("step\n.collect 11;12,5" .. STOP)
	At(2, "two kinds")
	Open("step\n.collect 13,5,1,1,64" .. STOP)
	At(2, "none anywhere: nothing to do")
	W.bank[13] = 1
	Open("step\n.collect 13,5,1,1,64" .. STOP)
	At(1, "one in the bank")
end)

test(".collect: a looted quest item counts after it is used up", function()
	W.itemInfo[20] = { "Letter", "link", 1, 1, 0, "Quest", "Quest", 1, "", 1, 0, 12 }
	W.itemInfo[21] = { "Cloth", "link", 1, 1, 0, "Trade", "Cloth", 1, "", 1, 0, 7 }
	Open("step\n.collect 20,1\nstep\n.collect 21,1" .. STOP)
	Fire("CHAT_MSG_LOOT", "You receive loot: |Hitem:20::|h", "", "", "", "Someone") At(1, "looted by another player")
	Fire("CHAT_MSG_LOOT", "You receive loot: |Hitem:20::|h", "", "", "", "Tester") At(2)
	Fire("CHAT_MSG_LOOT", "You receive loot: |Hitem:21::|h", "", "", "", "Tester") At(2, "not a quest item")
	Fire("CHAT_MSG_LOOT", Secret(), "", "", "", "Tester") At(2, "secret text")
	eq("errors", ErrorCount(), 0)
end)

test(".accept quest,1 is not accepted automatically", function()
	Open("step\n.accept 100,1 >> Accept (starts an escort)" .. STOP)
	Talk("QUEST_DETAIL", 1, "Giver", 100)
	eq("left to the player", Called("AcceptQuest"), false)
	Open("step\n.accept 200 >> Accept" .. STOP)
	Talk("QUEST_DETAIL", 1, "Giver", 200)
	eq("a normal quest is accepted", Called("AcceptQuest"), true)
end)

test(".subzone area,2 is done inside the dungeon", function()
	W.areas[2437] = "Ragefire Chasm"
	Open("step\n.subzone 2437,2 >> Enter the dungeon\nstep\n+Next")
	W.subzone = "Ragefire Chasm"
	Fire("ZONE_CHANGED") At(1, "at the entrance")
	W.subzone, W.zone, W.map = "", "Ragefire Chasm", nil
	Fire("ZONE_CHANGED_NEW_AREA") At(2, "inside")
	-- without the flag: the zone's name counts as well
	W.zone, W.map = "Undercity", 1458
	W.areas[1497] = "Undercity"
	Open("step\n.subzone 1497 >> Go to Undercity\nstep\n+Next")
	At(2, "zone name")
end)

test(".subzoneskip area,2 passes the step inside only", function()
	W.areas[2437] = "Ragefire Chasm"
	W.zone = "Ragefire Chasm"
	Open("step\n.subzoneskip 2437,2\n+Walk to the entrance\nstep\n+Next")
	At(1, "map known")
	W.map = nil
	Fire("ZONE_CHANGED_NEW_AREA") At(2, "inside")
end)

test(".skill reads professions in every language", function()
	W.skills = { { "Professions" }, { "First Aid", 80 }, { "Cooking", 40 } }
	eq("firstaid", FR.SkillRank("firstaid"), 80)
	eq("cooking", FR.SkillRank("cooking"), 40)
	eq("not learned", FR.SkillRank("alchemy"), 0)
	W.spellNames[3273], W.spellNames[2550] = "Erste Hilfe", "Kochkunst"
	W.professionNames[762] = "Reiten"
	W.skills = { { "Berufe" }, { "Erste Hilfe", 75 }, { "Kochkunst", 50 }, { "Reiten", 75 } }
	eq("German first aid", FR.SkillRank("firstaid"), 75)
	eq("German cooking", FR.SkillRank("cooking"), 50)
	eq("German riding", FR.SkillRank("riding"), 75)
	Open("step\n.skill firstaid,<80,1\n+Bandages\nstep\n.skill firstaid,80 >> Get 80\nstep\n+Next")
	At(2)
	W.skills[2][2] = 80
	Fire("SKILL_LINES_CHANGED") At(3)
end)

test(".skill does not skip while the skill list is not loaded", function()
	W.skills = {}
	Open("step\n.skill firstaid,<1,1\n+Bandages\nstep\n+Next")
	At(1)
	W.skills = { { "Weapon Skills" }, { "Axes", 50 } }
	Fire("SKILL_LINES_CHANGED") At(2)
end)

test(".deathskip is hidden in hardcore mode", function()
	Open("step\n.deathskip >> Die and respawn\nstep\n+Next")
	eq("two steps", #FR.current.steps, 2)
	W.hardcore = true
	Open("step\n.deathskip >> Die and respawn\nstep\n+Next")
	eq("one step", #FR.current.steps, 1)
end)

test(".maxlevel 14,label goes on at the label", function()
	local text = "step\n+Start\nstep\n#optional\n.maxlevel 14,after\nstep\n+Low level work\nstep\n+More\nstep\n#label after\n+After"
	W.level = 14
	Open(text)
	FR:ToggleGoal(FR:GetStep().elements[1]) At(3, "level 14")
	W.level = 15
	Open(text)
	FR:ToggleGoal(FR:GetStep().elements[1]) At(5, "level 15")
	-- levelling up while such a step is open
	W.level = 14
	Open("step\n.maxlevel 14,after\n+Work\nstep\n+More\nstep\n#label after\n+After")
	At(1)
	W.level = 15
	Fire("PLAYER_LEVEL_UP", 15) At(3, "level up")
	-- a label that is not there: the step stays
	Open("step\n.maxlevel 14,nowhere\n+Work\nstep\n+Next")
	At(1, "no such label")
	Open("step\n.maxlevel 14\n+Work\nstep\n+Next")
	At(2, "without a label")
end)

test(".complete quest,objective,4 needs four only", function()
	W.quests[818] = { title = "Q", objectives = { { text = "Scorpid slain: 3/10", finished = false, numFulfilled = 3, numRequired = 10 } } }
	Open("step\n.complete 818,1,4\nstep\n.complete 818,1" .. STOP)
	At(1)
	W.quests[818].objectives[1] = { text = "Scorpid slain: 4/10", finished = false, numFulfilled = 4, numRequired = 10 }
	Fire("QUEST_LOG_UPDATE") At(2)
	W.quests[818].objectives[1].numFulfilled = nil
	eq("count from the text", FR.ObjectiveCount and FR.ObjectiveCount(818, 1), 4)
end)

test(".home area is done when the hearthstone is set there", function()
	W.areas[415] = "Astranaar"
	W.bind = "Orgrimmar"
	Open("step\n.home 415 >> Set your Hearthstone to Astranaar\nstep\n+Next")
	At(1)
	W.bind = "Astranaar"
	Fire("HEARTHSTONE_BOUND") At(2)
	Open("step\n.home 415 >> Set your Hearthstone to Astranaar\nstep\n+Next")
	At(2, "set there before")
end)

test("Astral Recall counts as the hearthstone", function()
	Open("step\n.hs >> Hearth to Orgrimmar\nstep\n+Next")
	At(1)
	Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast", 556) At(2)
	W.cooldowns.item6948 = { W.now, 1800 }
	Open("step\n.cooldown item,6948,>2\n+Hearth\nstep\n+Next")
	At(2, "hearthstone cooling down")
	W.spells[556] = true
	Open("step\n.cooldown item,6948,>2\n+Hearth\nstep\n+Next")
	At(1, "Astral Recall ready")
	W.cooldowns.spell556 = { W.now, 900 }
	Open("step\n.cooldown item,6948,>2\n+Hearth\nstep\n+Next")
	At(2, "both cooling down")
end)

test("worn items count as had", function()
	W.equipped[10] = true
	Open("step\n.collect 10,1\nstep\n.itemcount 10,<1\n+Get it\nstep\n+Next")
	At(3)
end)

test("#xprate ranges", function()
	Open("step\n#xprate 1.49-1.59\n+Fast\nstep\n#xprate <1.5\n+Normal\nstep\n#xprate >1.49\n+Fast\nstep\n#xprate 1-1.2\n+Normal")
	eq("steps", #FR.current.steps, 2)
end)

test(".turnin -quest,1 is passed while the quest is not complete", function()
	W.quests[2930] = { title = "Q", complete = false }
	Open("step\n.turnin -2930,1 >> Turn in" .. STOP)
	At(2)
	W.quests[2930].complete = true
	Fire("QUEST_LOG_UPDATE") Tick(1)
	Open("step\n.turnin -2930,1 >> Turn in" .. STOP)
	At(1, "complete")
end)

-- 4. Quest tracking ----------------------------------------------------------------------------------------------------------

test("a turn-in counts when the game confirms it, not when the button is pressed", function()
	W.quests[100] = { title = "Q", complete = true }
	Open("step\n.turnin 100 >> Turn in\nstep\n+Next")
	W.questID = 100
	GetQuestReward(1)   -- bags full: nothing happens after this
	At(1, "button only")
	W.quests[100], W.completed[100] = nil, true
	Fire("QUEST_TURNED_IN", 100) At(2, "confirmed")
end)

test("a repeatable turn-in finishes its own step, not the later ones", function()
	W.quests[100] = { title = "Again", complete = true }
	Open("step\n.accept 100 >> Accept\n.turnin 100 >> Turn in\nstep\n+Between\nstep\n.turnin 100 >> Turn in again\nstep\n+Next")
	At(1)
	W.quests[100] = nil   -- the game keeps no record of it
	Fire("QUEST_TURNED_IN", 100) At(2)
	FR:NextStep() Tick(10)
	Fire("BAG_UPDATE_DELAYED") At(3, "second turn-in")
	W.quests[100] = { title = "Again", complete = true }
	Fire("QUEST_ACCEPTED", 100) At(3)
	W.quests[100] = nil
	Fire("QUEST_TURNED_IN", 100) At(4)
end)

test("two repeatable turn-ins in a row need two turn-ins", function()
	W.quests[100] = { title = "Again", complete = true }
	Open("step\n.turnin 100 >> Turn in\nstep\n.turnin 100 >> Turn in again\nstep\n+Next")
	Fire("QUEST_TURNED_IN", 100) At(2)
	Fire("QUEST_TURNED_IN", 100) At(3)
end)

test("a quest without objectives is handed in", function()
	W.quests[100] = { title = "A letter", complete = false, objectives = {} }
	W.quests[101] = { title = "Boars", complete = false, objectives = { { text = "Boar slain: 0/3", finished = false } } }
	Open("step\n.turnin 101 >> Turn in\n.turnin 100 >> Turn in" .. STOP)
	W.active = { { questID = 101, title = "Boars", isComplete = false }, { questID = 100, title = "A letter", isComplete = false } }
	Talk("GOSSIP_SHOW")
	eq("letter", Called("SelectActiveQuest", 100), true)
	eq("boars", Called("SelectActiveQuest", 101), false)
end)

test("quests that are only listed by title are found", function()
	W.quests[100] = { title = "Q", complete = true }
	Open("step\n.turnin 100 >> Turn in" .. STOP)
	W.active = { { title = "Q", isComplete = true } }
	Talk("GOSSIP_SHOW")
	eq("selected by its id", Called("SelectActiveQuest", 100), true)
end)

test("quests under a collapsed header are in the log", function()
	-- the old functions leave them out
	function GetNumQuestLogEntries() return 1 end
	function GetQuestLogTitle() return "Durotar", 0, nil, true, true end
	W.quests[100] = { title = "Q", complete = true }
	FR:InvalidateQuestLog()
	local n = 0
	for _, q in ipairs(FR.LoggedQuests()) do if q.id == 100 and q.complete then n = n + 1 end end
	eq("listed", n, 1)
end)

-- 5. Speed -----------------------------------------------------------------------------------------------------------------

test("cooldown events update the window every 2 seconds at most", function()
	Open("step\n.cooldown item,6948,>2\n+Hearth\nstep\n+Next")
	Tick(10)
	local before = W.updates
	for _ = 1, 100 do Fire("BAG_UPDATE_COOLDOWN") Tick(0.1) end
	eq("few updates in 10 seconds", W.updates - before <= 6, true)
	W.cooldowns.item6948 = { W.now, 1800 }
	Fire("BAG_UPDATE_COOLDOWN") At(2, "the last event is not lost")
end)

test("one window update works everything out once and keeps nothing", function()
	Open("step\n#completewith next\n+Side\nstep\n+Main\nstep\n+Next")
	FR:ShareAnswers(true)
	eq("same list", FR:GetActiveSteps() == FR:GetActiveSteps(), true)
	eq("both steps", #FR:GetActiveSteps(), 2)
	local side, checks, state = FR.current.steps[1], 0, FR.ElementState
	function FR:ElementState(...) checks = checks + 1 return state(self, ...) end
	for _ = 1, 5 do eq("open", FR:IsStepFinished(side), false) end
	eq("line checks", checks <= 1, true)
	FR:ShareAnswers(false)
	FR:SetMarked(side, side.elements[1], true)
	FR.sideSeen = nil
	eq("done right after the update", FR:IsStepFinished(side), true)
	eq("the steps on screen too", #FR:GetActiveSteps(), 1)
end)
