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
