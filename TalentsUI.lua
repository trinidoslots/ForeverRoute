-- The talent advisor on the talent window (decisions and game reading are in Talents.lua):
--   * a round ForeverRoute button outside the window's top-right corner, right of the close button;
--   * a popup beside it to choose the build (per talent group: Primary / Secondary);
--   * level badges on the talent buttons: the next pick with a glow ring, the picks after it with their levels.
-- Only frames of our own are added on top of Blizzard's window (PlayerSpellsFrame.TalentsFrame, a load-on-demand
-- addon): Blizzard's buttons are never replaced, moved or given scripts other than a tooltip hook.
local _, ns = ...
local FR = ns.FR
local T = FR.Talents
local C = FR.colors

local UI = {}
FR.TalentsUI = UI

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil
local TEX = FR.DIR .. "\\Textures\\"
local POPUP_W = 272
local GAP = 6                 -- between the window / button and the popup
local BUTTON_Y = -6           -- button top below the window's top edge
local ROW_H = 40
local PAD = 12
local MAX_RETRIES = 8

local button, popup
local badges, warns, rows, heads = {}, {}, {}, {}
local hookedButtons = {}
local tipInfo = {}            -- [nodeID] = { levels, ranks, outside, expected }: what the tooltips add
local retries = 0

-- The window --------------------------------------------------------------------------------------

local function Frames()
	local window = _G.PlayerSpellsFrame
	local talents = window and window.TalentsFrame
	if window and talents then return window, talents end
end

local function ButtonOf(talents, node)
	local map = talents.nodeIDToButton
	return map and map[node] or nil
end

-- Opens the game's talent window (its API differs between clients, so each way is tried safely).
function UI.OpenWindow()
	if PlayerSpellsUtil then
		for _, name in ipairs({ "OpenToClassTalentsTab", "TogglePlayerSpellsFrame" }) do
			local fn = PlayerSpellsUtil[name]
			if fn then
				local arg = (name == "TogglePlayerSpellsFrame" and PlayerSpellsUtil.FrameTabs) and PlayerSpellsUtil.FrameTabs.ClassTalents or nil
				if pcall(fn, arg) then return true end
			end
		end
	end
	if ToggleTalentFrame and pcall(ToggleTalentFrame) then return true end
	if PlayerSpellsFrame and ShowUIPanel and pcall(ShowUIPanel, PlayerSpellsFrame) then return true end
	return false
end

-- The round button -----------------------------------------------------------------------------------

local function ShowButtonTooltip(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:AddLine(FR.L["ForeverRoute: talent build"])
	local build = T.ChosenBuild()
	if build then
		GameTooltip:AddLine(T.Summary(T.ClassToken(), build), 1, 1, 1)
	else
		GameTooltip:AddLine(FR.L["No build chosen. Click to choose one."], 0.75, 0.77, 0.82, true)
	end
	GameTooltip:Show()
end

local function EnsureButton(window)
	if button then return button end
	local size = 34
	local pc = window.PortraitContainer
	if pc and pc.GetWidth and pc:GetWidth() and pc:GetWidth() > 0 then size = math.max(26, math.min(56, math.floor(pc:GetWidth() + 0.5))) end
	button = CreateFrame("Button", "ForeverRouteTalentButton", window)
	button:SetSize(size, size)
	button:SetFrameLevel((window:GetFrameLevel() or 1) + 10)
	button:RegisterForClicks("LeftButtonUp")
	button.bg = button:CreateTexture(nil, "BACKGROUND")
	button.bg:SetAllPoints()
	button.bg:SetTexture(TEX .. "Circle")
	button.bg:SetVertexColor(0.06, 0.07, 0.1, 0.95)
	button.icon = button:CreateTexture(nil, "ARTWORK")
	button.icon:SetPoint("TOPLEFT", 3, -3)
	button.icon:SetPoint("BOTTOMRIGHT", -3, 3)
	button.icon:SetTexture(TEX .. "Logo")
	if button.CreateMaskTexture then
		local mask = button:CreateMaskTexture()
		mask:SetAllPoints(button.icon)
		mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		button.icon:AddMaskTexture(mask)
	end
	button.ring = button:CreateTexture(nil, "OVERLAY")
	button.ring:SetAllPoints()
	button.ring:SetTexture(TEX .. "Ring")
	FR.Accent(button.ring, 1)
	-- a dot when the advisor has something to say: no build chosen, or a point is due
	button.dot = button:CreateTexture(nil, "OVERLAY", nil, 2)
	button.dot:SetSize(math.max(9, size * 0.3), math.max(9, size * 0.3))
	button.dot:SetPoint("TOPRIGHT", 2, 2)
	button.dot:SetTexture(TEX .. "Circle")
	button.dot:SetVertexColor(C.pin[1], C.pin[2], C.pin[3], 1)
	button.dot:Hide()
	button:SetScript("OnEnter", function(self)
		self.icon:SetAlpha(0.8)
		ShowButtonTooltip(self)
	end)
	button:SetScript("OnLeave", function(self)
		self.icon:SetAlpha(1)
		GameTooltip:Hide()
	end)
	button:SetScript("OnClick", function()
		T.SetPopupWanted(not T.PopupWanted())
		UI.Refresh()
	end)
	return button
end

-- The popup -------------------------------------------------------------------------------------------

local function NewRow(i)
	local row = CreateFrame("Button", nil, popup)
	row:SetHeight(ROW_H)
	row.hl = row:CreateTexture(nil, "BACKGROUND")
	row.hl:SetAllPoints()
	row.hl:SetColorTexture(1, 1, 1, 0.05)
	row.hl:Hide()
	row.radio = row:CreateTexture(nil, "ARTWORK")
	row.radio:SetSize(14, 14)
	row.radio:SetPoint("LEFT", 6, 0)
	row.radio:SetTexture(TEX .. "Ring")
	row.dot = row:CreateTexture(nil, "OVERLAY")
	row.dot:SetSize(8, 8)
	row.dot:SetPoint("CENTER", row.radio, "CENTER")
	row.dot:SetTexture(TEX .. "Circle")
	FR.Accent(row.dot, 1)
	row.name = FR.MakeText(row, FR.fontUIBody)
	row.name:SetPoint("TOPLEFT", row.radio, "TOPRIGHT", 8, 3)
	row.name:SetPoint("RIGHT", row, "RIGHT", -6, 0)
	row.name:SetWordWrap(false)
	row.name:SetTextColor(C.text[1], C.text[2], C.text[3])
	row.sub = FR.MakeText(row, FR.fontUISmall)
	row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
	row.sub:SetPoint("RIGHT", row, "RIGHT", -6, 0)
	row.sub:SetWordWrap(false)
	row:SetScript("OnEnter", function(self)
		self.hl:Show()
		if self.reason then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(FR.L["Unverified build"], 1, 0.82, 0.2)
			GameTooltip:AddLine(self.reason, 0.9, 0.9, 0.9, true)
			GameTooltip:Show()
		end
	end)
	row:SetScript("OnLeave", function(self)
		self.hl:Hide()
		GameTooltip:Hide()
	end)
	row:SetScript("OnClick", function(self)
		if self.buildId then T.Choose(nil, self.buildId) end
	end)
	rows[i] = row
	return row
end

local function Head(i)
	local fs = heads[i]
	if not fs then
		fs = FR.MakeText(popup, FR.fontUISmall)
		fs:SetTextColor(C.dim[1], C.dim[2], C.dim[3])
		heads[i] = fs
	end
	return fs
end

local GOAL_TEXT = { leveling = "Level up", dungeons = "Dungeons" }

local function BuildPopup(window)
	if popup then return popup end
	popup = CreateFrame("Frame", "ForeverRouteTalentPopup", window, BACKDROP)
	popup:SetWidth(POPUP_W)
	popup:SetFrameLevel((window:GetFrameLevel() or 1) + 12)
	popup:EnableMouse(true)
	FR.Skin(popup, "bg")
	popup.title = FR.MakeText(popup, FR.fontUITitle)
	popup.title:SetPoint("TOPLEFT", PAD, -PAD)
	popup.title:SetTextColor(C.text[1], C.text[2], C.text[3])
	popup.who = FR.MakeText(popup, FR.fontUISmall)
	popup.who:SetPoint("TOPLEFT", popup.title, "BOTTOMLEFT", 0, -3)
	popup.who:SetTextColor(C.dim[1], C.dim[2], C.dim[3])
	popup.note = FR.MakeText(popup, FR.fontUISmall)
	popup.note:SetWidth(POPUP_W - PAD * 2)
	popup.note:SetWordWrap(true)
	popup.note:SetTextColor(1, 0.55, 0.35)
	return popup
end

-- Beside the window at the height of the button: on the right of the button, or on the left of the window when the
-- screen has no room on the right.
local function PlacePopup(window)
	popup:ClearAllPoints()
	local scale = button:GetEffectiveScale() or 1
	local right = (button:GetRight() or 0) * scale
	local screen = (UIParent:GetRight() or 0) * (UIParent:GetEffectiveScale() or 1)
	local width = POPUP_W * (popup:GetEffectiveScale() or 1)
	if right + GAP * scale + width <= screen then
		popup:SetPoint("TOPLEFT", button, "TOPRIGHT", GAP, 0)
	else
		popup:SetPoint("TOPRIGHT", window, "TOPLEFT", -GAP, BUTTON_Y)
	end
end

local function PaintPopup(window, advice)
	BuildPopup(window)
	local class = advice.class
	local race = UnitRace and select(1, UnitRace("player")) or ""
	local classLocal = UnitClass and select(1, UnitClass("player")) or T.ClassToken()
	local group = T.ActiveGroup()
	local groups = GetNumSpecGroups and GetNumSpecGroups() or 1
	popup.title:SetText(FR.L["Talent build"])
	popup.who:SetText(classLocal .. " · " .. race .. (groups > 1 and (" · " .. (group == 2 and FR.L["Secondary"] or FR.L["Primary"])) or ""))
	local builds = T.BuildsFor(T.ClassToken(), T.Race())
	local chosen = advice.build and advice.build.id
	local y = -(PAD + 36)
	local nr, nh, lastGoal = 0, 0, nil
	for _, b in ipairs(builds) do
		if b.goal ~= lastGoal then
			lastGoal = b.goal
			nh = nh + 1
			local h = Head(nh)
			h:SetText(FR.L[GOAL_TEXT[b.goal] or b.goal])
			h:ClearAllPoints()
			h:SetPoint("TOPLEFT", popup, "TOPLEFT", PAD, y - 4)
			h:Show()
			y = y - 22
		end
		nr = nr + 1
		local row = rows[nr] or NewRow(nr)
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", popup, "TOPLEFT", 4, y)
		row:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -4, y)
		local treeName = b.spec
		for i, tree in ipairs(class.trees) do if tree.key == b.spec then treeName = T.TreeName(i) end end
		local variant = (b.races and #b.races > 0) and (" (" .. string.format(FR.L["%s variant"], tostring(b.races[1])) .. ")") or ""
		row.name:SetText(treeName .. variant)
		local state = b.verified == false and ("|cffffa860" .. FR.L["unverified"] .. "|r") or ("|cff8fd694" .. FR.L["verified"] .. "|r")
		row.sub:SetText(state .. "  |cff9aa0aa" .. T.Summary(T.ClassToken(), b) .. "|r")
		row.buildId, row.reason = b.id, b.verified == false and b.reason or nil
		row.dot:SetShown(b.id == chosen)
		row.radio:SetVertexColor(b.id == chosen and C.pin[1] or 0.6, b.id == chosen and C.pin[2] or 0.62, b.id == chosen and C.pin[3] or 0.68)
		row:Show()
		y = y - ROW_H
	end
	for i = nr + 1, #rows do rows[i]:Hide() end
	for i = nh + 1, #heads do heads[i]:Hide() end
	local gone = advice.build and T.Missing(advice.build) or {}
	if #gone > 0 then
		popup.note:SetText(FR.L["The build doesn't match the talent tree."])
		popup.note:ClearAllPoints()
		popup.note:SetPoint("TOPLEFT", popup, "TOPLEFT", PAD, y - 6)
		popup.note:Show()
		y = y - 6 - (popup.note:GetStringHeight() or 14)
	else
		popup.note:Hide()
	end
	popup:SetHeight(-y + PAD)
	PlacePopup(window)
	popup:Show()
end

-- Badges on the talent buttons ----------------------------------------------------------------------------

local function NewBadge()
	local b = CreateFrame("Frame", nil, UIParent)
	b:EnableMouse(false)
	b.num = b:CreateFontString(nil, "OVERLAY")
	b.num:SetFont("Fonts\\ARIALN.TTF", 11, "OUTLINE")
	b.num:SetPoint("CENTER", 0, 0)
	b.num:SetShadowOffset(0, 0)
	b.ring = b:CreateTexture(nil, "OVERLAY")
	b.ring:SetTexture(TEX .. "Ring")
	b.ring:SetVertexColor(C.pin[1], C.pin[2], C.pin[3], 1)
	b.ring:Hide()
	b.pulse = b.ring:CreateAnimationGroup()
	b.pulse:SetLooping("BOUNCE")
	local a = b.pulse:CreateAnimation("Alpha")
	a:SetFromAlpha(1)
	a:SetToAlpha(0.35)
	a:SetDuration(0.8)
	return b
end

local function NewWarn()
	local w = CreateFrame("Frame", nil, UIParent)
	w:EnableMouse(false)
	w:SetSize(14, 14)
	w.text = w:CreateFontString(nil, "OVERLAY")
	w.text:SetFont("Fonts\\ARIALN.TTF", 14, "OUTLINE")
	w.text:SetPoint("CENTER")
	w.text:SetText("!")
	w.text:SetTextColor(1, 0.55, 0.2)
	return w
end

local function HideBadges(from)
	for i = from, #badges do
		badges[i].pulse:Stop()
		badges[i].ring:Hide()
		badges[i]:Hide()
	end
end

local function HideWarns(from)
	for i = from, #warns do warns[i]:Hide() end
end

-- Adds ForeverRoute's lines to the tooltip of a Blizzard talent button, once per button.
local function HookTooltip(btn)
	if hookedButtons[btn] then return end
	hookedButtons[btn] = true
	btn:HookScript("OnEnter", function(self)
		local node = self.GetNodeID and self:GetNodeID() or self.nodeID
		local info = node and tipInfo[node]
		if not info or GameTooltip:GetOwner() ~= self then return end
		if info.levels then
			local parts = {}
			for i, level in ipairs(info.levels) do parts[i] = string.format(FR.L["rank %d at %d"], info.ranks[i], level) end
			GameTooltip:AddLine(string.format(FR.L["ForeverRoute: %s"], table.concat(parts, ", ")), C.pin[1], C.pin[2], C.pin[3], true)
		end
		if info.outside then
			GameTooltip:AddLine(string.format(FR.L["ForeverRoute: not in this build. Expected: %s"], info.expected or "?"), 1, 0.6, 0.3, true)
		end
		GameTooltip:Show()
	end)
end

local function PaintBadges(talents, advice)
	wipe(tipInfo)
	local res = advice and advice.result
	if not res then
		HideBadges(1)
		HideWarns(1)
		return
	end
	local groups = T.GroupPicks(res.picks)
	local missing = false
	local used = 0
	for _, g in ipairs(groups) do
		local btn = ButtonOf(talents, g.node)
		if not btn then
			missing = true
		else
			used = used + 1
			local b = badges[used] or NewBadge()
			badges[used] = b
			local next = g.index == 1
			b:SetParent(btn)
			b:SetFrameLevel((btn:GetFrameLevel() or 1) + 20)
			b:ClearAllPoints()
			b:SetPoint("BOTTOM", btn, "TOP", 0, 1)
			local alpha = FR.StyleStepNumber(b.num, next, g.index, false)
			b.num:SetText(g.text)
			b:SetSize(math.max(b.num:GetStringWidth() or 8, 8) + 2, (b.num:GetStringHeight() or 8) + 2)
			FR.UnsnapText(b.num)
			b:SetAlpha(alpha)
			if next then
				local size = math.max(btn:GetWidth() or 40, 30) * 1.45
				b.ring:ClearAllPoints()
				b.ring:SetPoint("CENTER", btn, "CENTER", 0, 0)
				b.ring:SetSize(size, size)
				b.ring:Show()
				if not b.pulse:IsPlaying() then b.pulse:Play() end
			else
				b.pulse:Stop()
				b.ring:Hide()
			end
			b:Show()
			tipInfo[g.node] = { levels = g.levels, ranks = g.ranks }
			HookTooltip(btn)
		end
	end
	HideBadges(used + 1)

	-- talents taken outside the build: a small warning, and the tooltip says what was expected
	local expected = res.picks[1] and T.TalentName(res.picks[1].node) or nil
	local nw = 0
	for node in pairs(res.outside) do
		local btn = ButtonOf(talents, node)
		if btn then
			nw = nw + 1
			local w = warns[nw] or NewWarn()
			warns[nw] = w
			w:SetParent(btn)
			w:SetFrameLevel((btn:GetFrameLevel() or 1) + 20)
			w:ClearAllPoints()
			w:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 3, 3)
			w:Show()
			tipInfo[node] = tipInfo[node] or {}
			tipInfo[node].outside = res.outside[node]
			tipInfo[node].expected = expected
			HookTooltip(btn)
		end
	end
	HideWarns(nw + 1)

	-- Blizzard builds its buttons a moment after the window opens: look again a few times
	if missing and retries < MAX_RETRIES then
		retries = retries + 1
		C_Timer.After(0.3, UI.Refresh)
	elseif not missing then
		retries = 0
	end
end

-- Painting ---------------------------------------------------------------------------------------------------

local function HideAll()
	if button then button:Hide() end
	if popup then popup:Hide() end
	HideBadges(1)
	HideWarns(1)
	wipe(tipInfo)
end

local function Paint()
	local window, talents = Frames()
	if not (FR:Get("talentAdvisor") and ForeverRouteDB and window and talents and talents:IsVisible() and T.Supported() and T.Class()) then
		HideAll()
		return
	end
	local advice = T.Advice(nil, true)
	if not advice then
		HideAll()
		return
	end
	EnsureButton(window)
	button:ClearAllPoints()
	button:SetPoint("TOPLEFT", window, "TOPRIGHT", GAP - 2, BUTTON_Y)
	button:Show()

	-- the first time the window opens with no build chosen, the popup opens by itself
	if not advice.build and not T.PopupAsked() then
		T.SetPopupAsked()
		T.SetPopupWanted(true)
	end
	local due = advice.build and advice.result and advice.result.picks[1] and advice.result.picks[1].due and (advice.unspent or 0) > 0
	button.dot:SetShown((not advice.build and (advice.unspent or 0) > 0) or due or false)
	if T.PopupWanted() then PaintPopup(window, advice) elseif popup then popup:Hide() end
	PaintBadges(talents, advice)
end

local queued = false
local HookWindow   -- (defined below: the refresh hooks the window the first time the advisor is on and the window exists)
function UI.Refresh()
	if queued then return end
	queued = true
	C_Timer.After(0, function()
		queued = false
		if HookWindow then pcall(HookWindow) end
		local ok, err = pcall(Paint)
		if not ok then
			if FR.debug then FR:Print("talent window: " .. tostring(err)) end
			pcall(HideAll)
		end
	end)
end

-- /fr talents choose: the talent window with the popup open.
function UI.Choose()
	T.SetPopupWanted(true)
	UI.OpenWindow()
	UI.Refresh()
end

-- Hooking the window -----------------------------------------------------------------------------------------

local hookedFrames = {}
function HookWindow()
	-- With the advisor off nothing of ours touches Blizzard's talent window: no hooks, no frames. (Switching it
	-- on again hooks the window at the next refresh, see UI.Refresh.)
	if not (ForeverRouteDB and FR:Get("talentAdvisor")) then return end
	local window, talents = Frames()
	if not window or hookedFrames[talents] then return end
	hookedFrames[talents] = true
	talents:HookScript("OnShow", UI.Refresh)
	talents:HookScript("OnHide", UI.Refresh)
	window:HookScript("OnHide", UI.Refresh)
	UI.Refresh()
end

T.OnChange(UI.Refresh)

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(_, event, name)
	if event == "ADDON_LOADED" and name ~= "Blizzard_PlayerSpells" then return end
	pcall(HookWindow)
end)
