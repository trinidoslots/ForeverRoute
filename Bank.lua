-- Bank automation, like RestedXP's: a step with ".bankdeposit <items>" or ".bankwithdraw <items>" moves
-- those items between the bags and the bank as soon as the bank window is open. Whole stacks only, no
-- counts (the guides give item ids only). The line is done when none of the items is left in the bags
-- (deposit) or in the bank (withdraw). Setting "autoBank"; hold Shift to do it by hand.
--
-- This file also holds the small bag API shared with Inventory.lua (FR.Bag).
local _, ns = ...
local FR = ns.FR

-- Bag API ------------------------------------------------------------------------------------------
-- C_Container on new clients, the global functions on old ones.

local function Container(name)
	local c = C_Container and C_Container[name]
	return c or _G[name]
end

local Bag = {}
FR.Bag = Bag

function Bag.Slots(bag)
	local f = Container("GetContainerNumSlots")
	local ok, n = pcall(f or error, bag)
	return ok and type(n) == "number" and n or 0
end

function Bag.ItemID(bag, slot)
	local f = Container("GetContainerItemID")
	local ok, id = pcall(f or error, bag, slot)
	return ok and type(id) == "number" and id or nil
end

-- count, locked, quality, link of what is in the slot (nil for an empty slot).
function Bag.ItemInfo(bag, slot)
	if C_Container and C_Container.GetContainerItemInfo then
		local ok, info = pcall(C_Container.GetContainerItemInfo, bag, slot)
		if ok and type(info) == "table" then
			return info.stackCount or 1, info.isLocked and true or false, info.quality, info.hyperlink
		end
		return nil
	end
	if GetContainerItemInfo then
		local ok, _, count, locked, quality, _, _, link = pcall(GetContainerItemInfo, bag, slot)
		if ok and count then return count, locked and true or false, quality, link end
	end
end

-- free slots, bag type (0 = a bag that takes anything)
function Bag.Free(bag)
	local f = Container("GetContainerNumFreeSlots")
	local ok, free, kind = pcall(f or error, bag)
	if ok then return free or 0, kind or 0 end
	return 0, 0
end

function Bag.Pickup(bag, slot)
	local f = Container("PickupContainerItem")
	if f then f(bag, slot) end
end

-- Right-click: with the bank open the game moves the item to a place it accepts (bags -> bank, bank -> bags).
function Bag.Use(bag, slot)
	local f = Container("UseContainerItem")
	if not f then return false end
	return (pcall(f, bag, slot))
end

-- The bag families an item may go into (0 = only ordinary bags).
function Bag.ItemFamily(id)
	local f = (C_Item and C_Item.GetItemFamily) or GetItemFamily
	if not f then return 0 end
	local ok, fam = pcall(f, id)
	return ok and type(fam) == "number" and fam or 0
end

local NUM_BAGS = NUM_BAG_SLOTS or 4
Bag.FIRST = BACKPACK_CONTAINER or 0
Bag.LAST = NUM_BAG_FRAMES or NUM_BAGS

-- The bank: its main container and the bags bought for it.
local function BankBags()
	local list = { BANK_CONTAINER or (Enum and Enum.BagIndex and Enum.BagIndex.Bank) or -1 }
	for b = NUM_BAGS + 1, NUM_BAGS + (NUM_BANKBAGSLOTS or 7) do list[#list + 1] = b end
	return list
end
Bag.BankBags = BankBags

local function Name(id)
	local name = GetItemInfo and GetItemInfo(id)
	return name or ("item:" .. id)
end
local function Link(id)
	local _, link = GetItemInfo and GetItemInfo(id)
	return link or Name(id)
end
Bag.ItemLink = Link

-- What is in the bags, and what was in the bank the last time it was open ------------------------------

local bagCounts, bagDirty, bagsReady = {}, true, false

local function BagCounts()
	if bagDirty then
		bagDirty = false
		for k in pairs(bagCounts) do bagCounts[k] = nil end
		for bag = Bag.FIRST, Bag.LAST do
			for slot = 1, Bag.Slots(bag) do
				local id = Bag.ItemID(bag, slot)
				if id then bagCounts[id] = (bagCounts[id] or 0) + (Bag.ItemInfo(bag, slot) or 1) end
			end
		end
	end
	return bagCounts
end

local bankOpen = false
function FR.BankIsOpen() return bankOpen end

local function SaveBankSnapshot()
	if not (bankOpen and ForeverRouteCharDB) then return end
	local snap, any = {}, false
	for _, bag in ipairs(BankBags()) do
		local n = Bag.Slots(bag)
		if n > 0 then any = true end
		for slot = 1, n do
			local id = Bag.ItemID(bag, slot)
			if id then snap[id] = (snap[id] or 0) + (Bag.ItemInfo(bag, slot) or 1) end
		end
	end
	if not any then return end   -- the bank could not be read (yet): keep the old snapshot
	ForeverRouteCharDB.bank = snap
end

-- Is the line done? Deposit: none of the items is in the bags. Withdraw: none of them was in the bank
-- at the last visit (nil snapshot = never opened: not done). Not before the bags are known after login.
function FR.BankLineDone(e)
	if e.mode == "withdraw" then
		local snap = ForeverRouteCharDB and ForeverRouteCharDB.bank
		if not snap then return false end
		for _, id in ipairs(e.items) do if (snap[id] or 0) > 0 then return false end end
		return true
	end
	if not bagsReady then return false end
	local have = BagCounts()
	for _, id in ipairs(e.items) do if (have[id] or 0) > 0 then return false end end
	return true
end

-- Moving ---------------------------------------------------------------------------------------------

-- The bank lines of the steps on screen that still have something to move: { deposit = set, withdraw = set }.
local function Wanted()
	local want = { deposit = {}, withdraw = {} }
	local any = false
	for _, step in ipairs(FR:GetActiveSteps()) do
		if not FR:IsStepSkipped(step) then
			for _, e in ipairs(step.elements) do
				if e.kind == "bank" and e.items and #e.items > 0 and not FR:IsMarked(step, e) and not FR.BankLineDone(e) then
					local set = want[e.mode == "withdraw" and "withdraw" or "deposit"]
					for _, id in ipairs(e.items) do set[id] = true; any = true end
				end
			end
		end
	end
	return any and want or nil
end

-- A slot whose item did not leave it after MAX_TRIES moves is left alone until the bank is opened again.
-- rejected["id:bag"]: a bag that refused that item (only the pick-up-and-drop fallback chooses bags itself).
local MAX_TRIES = 4
local tries, blocked, rejected = {}, {}, {}

-- The next stack to move: { bag, slot, id, count, deposit = bool } or nil.
local function NextMove(want)
	if next(want.deposit) then
		for bag = Bag.FIRST, Bag.LAST do
			for slot = 1, Bag.Slots(bag) do
				local id = Bag.ItemID(bag, slot)
				if id and want.deposit[id] and not blocked[bag .. ":" .. slot] then
					local count, locked = Bag.ItemInfo(bag, slot)
					if not locked then return { bag = bag, slot = slot, id = id, count = count or 1, deposit = true } end
				end
			end
		end
	end
	if next(want.withdraw) then
		for _, bag in ipairs(BankBags()) do
			for slot = 1, Bag.Slots(bag) do
				local id = Bag.ItemID(bag, slot)
				if id and want.withdraw[id] and not blocked[bag .. ":" .. slot] then
					local count, locked = Bag.ItemInfo(bag, slot)
					if not locked then return { bag = bag, slot = slot, id = id, count = count or 1, deposit = false } end
				end
			end
		end
	end
end

-- The first empty slot of a bag that takes the item `id`, in the bank (deposit) or the bags (withdraw).
-- Only the fallback uses this: normally the game itself chooses the place (Bag.Use).
local function EmptySlot(deposit, id)
	local bags = {}
	if deposit then
		bags = BankBags()
	else
		for bag = Bag.FIRST, Bag.LAST do bags[#bags + 1] = bag end
	end
	local family = Bag.ItemFamily(id)
	for _, bag in ipairs(bags) do
		local free, kind = Bag.Free(bag)
		local fits = kind == 0 or (bit and bit.band(family, kind) ~= 0)
		if free > 0 and fits and not rejected[id .. ":" .. bag] then
			for slot = 1, Bag.Slots(bag) do
				if not Bag.ItemID(bag, slot) then
					local _, locked = Bag.ItemInfo(bag, slot)
					if not locked then return bag, slot end
				end
			end
		end
	end
end

local pumping, warnedFull = false, false

local function CanRun()
	if not (bankOpen and ForeverRouteDB and FR:Get("autoBank")) then return false end
	if IsShiftKeyDown and IsShiftKeyDown() then return false end
	if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return false end
	if InCombatLockdown and InCombatLockdown() then return false end
	if GetCursorInfo and GetCursorInfo() then return false end
	return true
end

-- The move that was just made and not yet checked: { bag, slot, id, count, deposit, link, target = bag or nil }.
local pending, verifyWaits = nil, 0
-- What the game last said when something was refused (UI_ERROR_MESSAGE), and when.
local lastError, lastErrorAt = nil, 0
local warnedRefused = {}

local function Stack(p)
	return p.link .. (p.count > 1 and (" x" .. p.count) or "")
end

-- Did the last move work? The game answers a moment later: the slot is locked until then. true = go on.
local function Verify()
	local p = pending
	if not p then return true end
	local count, locked = Bag.ItemInfo(p.bag, p.slot)
	if locked and verifyWaits < 8 then verifyWaits = verifyWaits + 1 return false end
	pending, verifyWaits = nil, 0
	if Bag.ItemID(p.bag, p.slot) ~= p.id or (count or 1) < p.count then
		tries[p.bag .. ":" .. p.slot] = nil
		FR:Print(string.format(FR.L[p.deposit and "Deposited %s" or "Withdrew %s"], Stack(p)))
		FR:QueueRefresh()
		return true
	end
	-- The item is still where it was: the game did not take it.
	local key = p.bag .. ":" .. p.slot
	if p.target then rejected[p.id .. ":" .. p.target], rejected[p.id .. "*"] = true, true end
	if (tries[key] or 0) >= MAX_TRIES then
		blocked[key] = true
		if not warnedRefused[p.id] then
			warnedRefused[p.id] = true
			local why = (lastError and GetTime() - lastErrorAt < 5) and lastError or FR.L["the game refused it"]
			FR:Print(string.format(FR.L["Could not move %s: %s"], Stack(p), why))
		end
	end
	return true
end

-- One stack per call, then again after a moment: the game needs the cursor free in between.
-- First try: right-click (the game picks a place that takes the item). If the item stays, pick it up
-- and drop it into a bag whose type fits, skipping bags that refused it. The result is checked, not assumed.
local function Pump()
	pumping = false
	SaveBankSnapshot()
	if not CanRun() then return end
	if not Verify() then
		pumping = true
		C_Timer.After(0.2, Pump)
		return
	end
	local want = Wanted()
	if not want then FR:QueueRefresh() return end
	local move = NextMove(want)
	if not move then FR:QueueRefresh() return end
	local key = move.bag .. ":" .. move.slot
	local n = (tries[key] or 0) + 1
	local _, _, _, link = Bag.ItemInfo(move.bag, move.slot)
	move.link = link or Link(move.id)
	local dropBag, dropSlot
	if n > 1 or not Container("UseContainerItem") then
		dropBag, dropSlot = EmptySlot(move.deposit, move.id)
		if not dropBag then
			if rejected[move.id .. "*"] then
				blocked[key] = true   -- every bag that could take it refused it
				FR:Print(string.format(FR.L["Could not move %s: %s"], Stack(move), lastError or FR.L["the game refused it"]))
			elseif not warnedFull then
				warnedFull = true
				FR:Print(FR.L[move.deposit and "The bank has no room left." or "Your bags have no room left."])
			end
			return
		end
	end
	tries[key] = n
	lastError = nil
	if dropBag then
		move.target = dropBag
		Bag.Pickup(move.bag, move.slot)
		if GetCursorInfo and GetCursorInfo() then
			Bag.Pickup(dropBag, dropSlot)
			if GetCursorInfo and GetCursorInfo() and ClearCursor then ClearCursor() end
		end
	else
		Bag.Use(move.bag, move.slot)
	end
	pending, verifyWaits = move, 0
	bagDirty = true
	pumping = true
	C_Timer.After(0.3, Pump)
end

local function Schedule(delay)
	if pumping then return end
	pumping = true
	C_Timer.After(delay or 0.2, Pump)
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "BANKFRAME_OPENED", "BANKFRAME_CLOSED", "BAG_UPDATE", "BAG_UPDATE_DELAYED", "PLAYERBANKSLOTS_CHANGED",
	"PLAYERBANKBAGSLOTS_CHANGED", "UI_ERROR_MESSAGE" }) do
	pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event, a, b)
	if event == "UI_ERROR_MESSAGE" then
		-- (errorType, message) on new clients, (message) on old ones. Only noted while something is being moved.
		local msg = type(b) == "string" and b or (type(a) == "string" and a or nil)
		if pending and msg then lastError, lastErrorAt = msg, GetTime() end
	elseif event == "BANKFRAME_OPENED" then
		bankOpen, warnedFull = true, false
		tries, blocked, rejected, warnedRefused = {}, {}, {}, {}
		pending, verifyWaits = nil, 0
		Schedule(0.4)   -- the bank's contents are readable a moment after the window opens
	elseif event == "BANKFRAME_CLOSED" then
		bankOpen = false
		FR:QueueRefresh()
	elseif event == "BAG_UPDATE" then
		bagDirty = true
	elseif event == "BAG_UPDATE_DELAYED" then
		bagDirty = true
		if not bagsReady then
			bagsReady = true
			FR:QueueRefresh()   -- the deposit lines can be judged now
		end
		if bankOpen then Schedule(0.2) end
	elseif bankOpen then   -- PLAYERBANKSLOTS_CHANGED, PLAYERBANKBAGSLOTS_CHANGED
		Schedule(0.2)
	end
end)
