-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA

-------------------------------------------------------------------------------
-- (1.8.0) Curator in the window of the NPCs the collector talks to (the window of dialogue of the game,
-- GossipFrame): the innkeepers (Inns.lua) and the battlemasters (Pvp.lua) get lines of Curator under
-- their own options, drawn as theirs (the lines of the game's list, ScrollBox and DataProvider: Curator
-- adds its own after each build of the list, and its own clicks on them). A line: { text, icon, click }.
-- What a line does may answer with a line of the NPC (Say): it goes under the greeting of the window.
-- A window of dialogue replaced by another addon: the lines come in a small window of their own,
-- beside it.
-------------------------------------------------------------------------------
local G = { providers = {}, lines = {} }
ns.Gossip = G

-- the icons of the options the game shows: the inn (the hearthstone bound there), the battlemaster
G.ICONS = {
	inn = { [132052] = true, [4955461] = true },
	battle = { [132051] = true },
}
G.ICON = MEDIA .. "Icon"

local function Secret(v)
	return issecretvalue and issecretvalue(v)
end

-- What gives the lines of an NPC of a role: fn(npc, name) -> { { text, icon, click }, ... }.
function G:Provide(role, fn)
	self.providers[role] = self.providers[role] or {}
	CuratorOctoFull.Insert(self.providers[role], fn)
end

-- The id of the NPC the player talks to (nil: not one, or the game does not say).
function G:NpcId()
	if UnitCreatureID then
		local ok, id = pcall(UnitCreatureID, "npc")
		if ok and type(id) == "number" and not Secret(id) and id > 0 then
			return id
		end
	end
	if UnitGUID then
		local ok, guid = pcall(UnitGUID, "npc")
		if ok and type(guid) == "string" and not Secret(guid) then
			local kind, _, _, _, _, id = strsplit("-", guid)
			if kind == "Creature" then
				return tonumber(id)
			end
		end
	end
end

-- The options of the window now (C_GossipInfo.GetOptions), {} when the game gives none.
function G:Options()
	if C_GossipInfo and C_GossipInfo.GetOptions then
		local ok, list = pcall(C_GossipInfo.GetOptions)
		if ok and type(list) == "table" then
			return list
		end
	end
	return {}
end

-- What the NPC is for Curator: "inn" (an innkeeper), "battle" (a battlemaster), "leader" (1.10.0: a leader
-- who gives the golden quests), "warlock", "priest" (1.12.0: their masters, Seal.lua), "enchanter" (1.13.0: he
-- restores the copies, Restore.lua), "rogue" (1.15.1: a master of the rogues, who sells cases: Cases.lua, CS:MasterSells),
-- "alchemist" (1.15.1: a master of the alchemists, who sells the potions of experience: Gifts.lua, ns.Potions),
-- nil.
function G:Role(npc, options)
	if ns.Golden and ns.Golden:LeaderByNpc(npc) then
		return "leader"
	end
	-- (1.12.0: a Master of Warlocks, a Master of Priests: the corrupted cards, Seal.lua)
	local master = ns.Masters and ns.Masters:Role(npc)
	if master then
		return master
	end
	-- (1.13.0: an enchanter, who restores the copies of the cards: Restore.lua)
	if ns.Restore and ns.Restore:IsEnchanter(npc) then
		return "enchanter"
	end
	-- (1.15.1, his words of November 18: « le maitre des voleurs vend les caisses de paladin »; Data/Trainers.lua)
	if ns.ROGUE_MASTERS and type(npc) == "number" and ns.ROGUE_MASTERS[npc] then
		return "rogue"
	end
	-- (1.15.1, his words of November 20, 1 h 54: « je veux que le maitre des alchimistes vendent des potions »; Data/Trainers.lua,
	-- UI/Merchant.lua)
	if ns.ALCHEMY_MASTERS and type(npc) == "number" and ns.ALCHEMY_MASTERS[npc] then
		return "alchemist"
	end
	-- (1.15.1, his words of November 20: the masters of the shamans, of the Horde and of the Alliance, tell why the
	-- thunderforged cards come no more; Data/Trainers.lua)
	if ns.STORM_MASTERS and type(npc) == "number" and ns.STORM_MASTERS[npc] then
		return "storm"
	end
	if ns.Inns and ns.Inns:IsInnkeeper(npc, options) then
		return "inn"
	end
	if ns.BATTLEMASTERS and npc and ns.BATTLEMASTERS[npc] then
		return "battle"
	end
	for _, o in ipairs(options or {}) do
		local icon = type(o) == "table" and (o.overrideIconID or o.icon) or nil
		if icon and not Secret(icon) and self.ICONS.battle[icon] then
			return "battle"
		end
	end
	return nil
end

-- The lines of Curator for the NPC talked to now.
function G:Lines()
	local out = {}
	if ns.Beta and ns.Beta:Over() then
		return out
	end
	for _, fn in ipairs(self.providers[self.role or ""] or {}) do
		local ok, lines = pcall(fn, self.npc, self.name)
		if ok and type(lines) == "table" then
			for _, line in ipairs(lines) do
				out[CuratorOctoFull.Length(out) + 1] = line
			end
		elseif not ok then
			geterrorhandler()(lines)
		end
	end
	return out
end

-------------------------------------------------------------------------------
-- The window of dialogue opens, closes
-------------------------------------------------------------------------------
-- The NPC talked to, known (once a dialogue: at the first build of its list or at its event, whichever
-- comes first).
function G:Begin()
	if self.open then
		return
	end
	local npc = self:NpcId()
	local options = self:Options()
	self.open, self.injected = true, false
	-- (1.15.1: another addon's window of dialogue, known once its lines come beside it: G:Fallback)
	self.foreign, self.waits = false, 0
	self.npc, self.role, self.say = npc, self:Role(npc, options), nil
	self.name = nil
	if UnitName then
		local ok, name = pcall(UnitName, "npc")
		if ok and type(name) == "string" and not Secret(name) then
			self.name = name
		end
	end
	if self.role then
		ns.Fire("NPC_TALK", self.role, npc, self.name)
	end
end

function G:Open()
	self:Begin()
	-- (the list of the game built before the NPC was known: built again, with Curator's lines)
	if self.role and not self.injected then
		self:Refresh()
	else
		self:Fallback()
	end
end

function G:Close()
	self:HideLegacyRows()
	local foreign = self.foreign
	self.open, self.injected = false, false
	self.npc, self.role, self.say, self.name = nil, nil, nil, nil
	self.foreign, self.waits = false, 0
	if self.panel then
		self.panel:Hide()
	end
	ns.Fire("NPC_LEFT", foreign)
end

-- The lines again (what they say changed): the list of the window built again.
function G:Refresh()
	local f = rawget(_G, "GossipFrame")
	if self.legacyHooked and f and f:IsVisible() then
		GossipFrameUpdate()
		return
	end
	if f and f.IsShown and f:IsShown() and self.hooked and f.Update then
		local ok, err = pcall(f.Update, f)
		if not ok then
			geterrorhandler()(err)
		end
	end
	self:Fallback()
end

-- A line of the NPC, under the greeting of its window (an answer to a line of Curator).
function G:Say(text)
	self.say = text
	self:Refresh()
end

-------------------------------------------------------------------------------
-- The lines in the list of the window of the game
-------------------------------------------------------------------------------
-- (the button of the game measured for a line of several rows, as the game measures its own)
local measure

local function Info(line, i)
	return {
		name = line.text, icon = line.icon or G.ICON, flags = 0, status = 0, rewards = {},
		orderIndex = 1000 + i, selectOptionWhenOnlyOption = false,
	}
end

-- The list just built (GossipFrame:Update): Curator's lines after the NPC's options, its answer under the
-- greeting.
function G:Inject(frame)
	local box = frame.GreetingPanel and frame.GreetingPanel.ScrollBox
	local dp = box and box.GetDataProvider and box:GetDataProvider()
	self:Begin()
	if not self.role then
		return
	end
	-- (1.14.0) The NPC known just now: what that set off may have said something at once (the round of an innkeeper), the
	-- list built again with it, Curator's lines in it. That list is the one shown: this one is no longer there.
	if box and box.GetDataProvider and box:GetDataProvider() ~= dp then
		return
	end
	if not (dp and dp.Insert) then
		return
	end
	self.injected = true
	if self.say and dp.Find and dp.ReplaceAtIndex then
		local first = dp:Find(1)
		if type(first) == "table" and first.buttonType == GOSSIP_BUTTON_TYPE_TITLE then
			dp:ReplaceAtIndex(1, {
				buttonType = GOSSIP_BUTTON_TYPE_TITLE, greetingTextFrame = first.greetingTextFrame,
				text = (first.text or "") .. "\n\n" .. self.say,
			})
		end
	end
	local lines = self:Lines()
	if CuratorOctoFull.Length(lines) == 0 then
		return
	end
	if not measure and CreateFrame then
		local ok, b = pcall(CreateFrame, "Button", nil, frame, "GossipTitleOptionButtonTemplate")
		if ok and b then
			b:Hide()
			measure = b
		end
	end
	dp:Insert({ buttonType = GOSSIP_BUTTON_TYPE_DIVIDER })
	for i, line in ipairs(lines) do
		dp:Insert({ buttonType = GOSSIP_BUTTON_TYPE_OPTION, info = Info(line, i), titleOptionButton = measure, curator = line })
	end
end

-- A button of the list shows a line of Curator: its click is Curator's (and the game's again when the
-- button shows one of the NPC's options).
local function Initialized(_, button, data)
	if type(data) == "table" and data.curator then
		if not button.curatorOwn then
			button.curatorOwn = button:GetScript("OnClick") or false
		end
		local line = data.curator
		CuratorOctoFull.SetScript(button, "OnClick", function()
			G:Click(line)
		end)
		button.curatorLine = line
	elseif button.curatorLine then
		CuratorOctoFull.SetScript(button, "OnClick", button.curatorOwn or nil)
		button.curatorLine = nil
	end
end

local function Released(_, button)
	if button.curatorLine then
		CuratorOctoFull.SetScript(button, "OnClick", button.curatorOwn or nil)
		button.curatorLine = nil
	end
end

function G:Click(line)
	if ns.Play then
		ns.Play(ns.SND.click)
	end
	if line and line.click then
		local ok, err = pcall(line.click, self.npc, self.name)
		if not ok then
			geterrorhandler()(err)
		end
	end
end

-- Curator into the window of the game (once, at login).
-- 1.12.1 builds its gossip list with GossipTitleButtonTemplate and a scroll child.
-- Give Curator its own buttons so the game keeps the IDs and scripts of its options.
function G:HideLegacyRows()
    self.legacyShown = nil
    for _, row in ipairs(self.legacyRows or {}) do
        row:Hide()
    end
end

function G:PaintLegacy()
    self:HideLegacyRows()
    local frame = GossipFrame
    if not (self.open and self.role == "inn" and frame:IsVisible()) or self:Other() then return end
    if type(frame.buttonIndex) ~= "number" then return end
    local index = frame.buttonIndex - 1
    local previous = (index > 0 and _G["GossipTitleButton" .. index]) or GossipGreetingText
    local lines = self:Lines()
    local rows = self.legacyRows
    for i, line in ipairs(lines) do
        local row = rows[i]
        if not row then
            row = CreateFrame("Button", "CuratorGossipRow" .. i,
                GossipGreetingScrollChildFrame, "GossipTitleButtonTemplate")
            rows[i] = row
            CuratorOctoFull.SetScript(row, "OnClick", function(self)
                G:Click(self.curatorLine)
            end)
        end
        row.curatorLine = line
        row:SetText(line.text)
        _G[row:GetName() .. "GossipIcon"]:SetTexture(line.icon or self.ICON)
        GossipResize(row)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, i == 1 and -10 or 0)
        row:Show()
        previous = row
    end
    if self.say then
        GossipGreetingText:SetText((GossipGreetingText:GetText() or "") .. "\n\n" .. self.say)
    end
    if table.getn(lines) > 0 then
        GossipSpacerFrame:SetPoint("TOP", previous, "BOTTOM", 0, 0)
        GossipSpacerFrame:Show()
    end
    GossipGreetingScrollFrame:UpdateScrollChildRect()
    self.legacyShown = true
end

function G:HookLegacy()
    if self.legacyHooked then return true end
    local update = GossipFrameUpdate
    if not (type(update) == "function" and type(GossipResize) == "function" and GossipFrame
        and GossipGreetingText and GossipGreetingScrollChildFrame and GossipGreetingScrollFrame and GossipSpacerFrame) then
        return false
    end
    self.legacyRows = {}
    GossipFrameUpdate = function()
        update()
        local ok = pcall(G.PaintLegacy, G)
        if not ok then G:HideLegacyRows() end
        if G.open then G:Fallback() end
    end
    self.legacyHooked = true
    return true
end

function G:Hook()
	if self.hooked then
		return true
	end
	local f = rawget(_G, "GossipFrame")
	local box = f and f.GreetingPanel and f.GreetingPanel.ScrollBox
	if not (f and f.Update and box and hooksecurefunc and ScrollUtil and ScrollUtil.AddInitializedFrameCallback
		and GOSSIP_BUTTON_TYPE_OPTION and GOSSIP_BUTTON_TYPE_DIVIDER and GOSSIP_BUTTON_TYPE_TITLE) then
		return self:HookLegacy()
	end
	hooksecurefunc(f, "Update", function(frame)
		local ok, err = pcall(G.Inject, G, frame)
		if not ok then
			geterrorhandler()(err)
		end
	end)
	ScrollUtil.AddInitializedFrameCallback(box, Initialized, G)
	if ScrollUtil.AddReleasedFrameCallback then
		ScrollUtil.AddReleasedFrameCallback(box, Released, G)
	end
	self.hooked = true
	return true
end

-------------------------------------------------------------------------------
-- A window of dialogue the game does not show (another addon shows its own): the lines in a small
-- window of Curator.
-- (1.14.3, the players' word, many of them: "Dialogue UI compatibility") Dialogue UI (and Immersion) show their own
-- window and hide the whole interface of the game while the NPC talks (SetUIVisibility): this small window is none of
-- it (no parent, the scale of the interface), beside theirs; a click on a line of Curator brings the interface back
-- first, so that what it opens is seen (out of a fight), the NPC still talked to.
-------------------------------------------------------------------------------
local ROW = 22
-- the windows of dialogue of the other addons this one goes beside (the first one shown)
G.OTHERS = { "DUIQuestFrame", "ImmersionFrame" }

-- The window of another addon shown for this NPC (nil: none).
function G:Other()
	for _, name in ipairs(self.OTHERS) do
		local w = rawget(_G, name)
		if type(w) == "table" and w.IsShown and w:IsShown() then
			return w
		end
	end
	return nil
end

-------------------------------------------------------------------------------
-- (1.15.0, his word of November 12, after « BEAUCOUP de commentaire » of the players: « Is there any way to move the
-- UI elements for the Innkeeper menus? I use Dialogue UI and it covers most of the menu. », and the window of the
-- expertise over the tabs of the bank) Curator's windows beside an NPC's (the counter of an inn, the windows of its
-- tavern, the expertise at a banker):
-- * dragged by the player (their top, or anywhere on them but their buttons), they stay where they were left, kept with
--   the collection (db.npcAt: their middle from the middle of the screen, by window); a right click on their top gives
--   them back their own place;
-- * else beside the window of the NPC (the game's, or the lines of Curator beside another addon's), on the side away
--   from the window of dialogue of another addon (Dialogue UI, Immersion: G.OTHERS) and on the side with room for
--   them; one that would still lie over it, beside it, on its side with the more room.
-------------------------------------------------------------------------------
-- The edges of a frame on the screen (in pixels of the screen): left, right, top, bottom; nil without them.
local function Edges(f)
	if not (f and f.GetLeft) then
		return nil
	end
	local l, r, t, b = f:GetLeft(), f:GetRight(), f:GetTop(), f:GetBottom()
	local k = CuratorOctoFull.GetEffectiveScale(f)
	if not (l and r and t and b and k) then
		return nil
	end
	return l * k, r * k, t * k, b * k
end
G.Edges = Edges

local function ScreenWidth()
	local ui = rawget(_G, "UIParent")
	return ui and ui.GetWidth and ui:GetWidth() * CuratorOctoFull.GetEffectiveScale(ui) or 1920
end

-- Whether two frames lie over each other on the screen.
function G.Over(a, b)
	local al, ar, at, ab = Edges(a)
	local bl, br, bt, bb = Edges(b)
	if not (al and bl) then
		return false
	end
	return al < br and bl < ar and ab < bt and bb < at
end

-- f beside rel (a window shown), on its right as before; on its left when the window of dialogue of another addon is
-- on its right, or when the right has no room for it and the left has.
function G:Beside(f, rel, gap)
	gap = gap or 14
	f:ClearAllPoints()
	local rl, rr = Edges(rel)
	local w = (f:GetWidth() or 0) * (CuratorOctoFull.GetEffectiveScale(f) or 1)
	local left = false
	local other = self:Other()
	if other and other ~= rel and rl then
		local ol, orr = Edges(other)
		left = ol ~= nil and (ol + orr) / 2 > (rl + rr) / 2
	end
	if rl then
		local W = ScreenWidth()
		if left and rl - gap - w < 0 and rr + gap + w <= W then
			left = false
		elseif not left and rr + gap + w > W and rl - gap - w >= 0 then
			left = true
		end
	end
	if left then
		f:SetPoint("TOPRIGHT", rel, "TOPLEFT", -gap, 0)
	else
		f:SetPoint("TOPLEFT", rel, "TOPRIGHT", gap, 0)
	end
end

-- f (shown, placed) moved aside should it lie over the window of dialogue of another addon: beside it, on its side
-- with the more room.
function G:Clear(f)
	local other = self:Other()
	if not (other and other ~= f and self.Over(f, other)) then
		return false
	end
	local ol, orr = Edges(other)
	f:ClearAllPoints()
	if ol >= ScreenWidth() - orr then
		f:SetPoint("TOPRIGHT", other, "TOPLEFT", -12, 0)
	else
		f:SetPoint("TOPLEFT", other, "TOPRIGHT", 12, 0)
	end
	return true
end

-- (the patch list, bug 9: Peach774#1396, the bet of the innkeeper not seen with Dialogue UI, which hides the interface:
-- the windows of Curator at an innkeeper were its children) A window of Curator at an NPC out of the interface, as the
-- lines of Curator are: no parent, the scale of the interface (set each time it is placed: it may change).
function G:Free(f)
	if type(f) ~= "table" or not f.SetParent then
		return
	end
	if f:GetParent() ~= nil then
		f:SetParent(nil)
	end
	local ui = rawget(_G, "UIParent")
	if ui and ui.GetEffectiveScale then
		f:SetScale(CuratorOctoFull.GetEffectiveScale(ui))
	end
end

-- Where the player left a window (key), should he have moved it: placed there. True when it was.
function G:Kept(f, key)
	local at = ns.db and type(ns.db.npcAt) == "table" and ns.db.npcAt[key]
	if type(at) ~= "table" or not tonumber(at.x) or not tonumber(at.y) then
		return false
	end
	f:ClearAllPoints()
	f:SetPoint("CENTER", UIParent, "CENTER", tonumber(at.x), tonumber(at.y))
	return true
end

-- Its place kept, where the player left it.
function G:Keep(f, key)
	local ui = rawget(_G, "UIParent")
	local x, y = f:GetCenter()
	local es, ps = CuratorOctoFull.GetEffectiveScale(f), ui and CuratorOctoFull.GetEffectiveScale(ui)
	if not (ns.db and ui and x and y and es and ps and ps > 0) then
		return
	end
	local k = es / ps
	ns.db.npcAt = type(ns.db.npcAt) == "table" and ns.db.npcAt or {}
	ns.db.npcAt[key] = { x = math.floor(x * k - ui:GetWidth() / 2 + 0.5), y = math.floor(y * k - ui:GetHeight() / 2 + 0.5) }
	-- (anchored again by its middle, as it comes back next time; never in the layout of the game)
	f:ClearAllPoints()
	f:SetPoint("CENTER", ui, "CENTER", ns.db.npcAt[key].x, ns.db.npcAt[key].y)
	if f.SetUserPlaced then
		pcall(f.SetUserPlaced, f, false)
	end
end

-- A window that moves where the player drags it (by handle, else by itself), and stays there (key); a right click on
-- handle: its own place again (replace: what places it then).
function G:Movable(f, key, handle, replace)
	f:SetMovable(true)
	CuratorOctoFull.SetClampedToScreen(f, true)
	handle = handle or f
	handle:EnableMouse(true)
	handle:RegisterForDrag("LeftButton")
	CuratorOctoFull.SetScript(handle, "OnDragStart", function()
		f:StartMoving()
	end)
	CuratorOctoFull.SetScript(handle, "OnDragStop", function()
		f:StopMovingOrSizing()
		G:Keep(f, key)
	end)
	CuratorOctoFull.HookScript(handle, "OnMouseUp", function(_, button)
		if button ~= "RightButton" or not (ns.db and type(ns.db.npcAt) == "table" and ns.db.npcAt[key]) then
			return
		end
		ns.db.npcAt[key] = nil
		if ns.Play and ns.SND then
			ns.Play(ns.SND.click)
		end
		if replace then
			replace(f)
		end
	end)
	-- (shown where it was not moved: never over the window of another addon)
	CuratorOctoFull.HookScript(f, "OnShow", function()
		if not (ns.db and type(ns.db.npcAt) == "table" and ns.db.npcAt[key]) then
			G:Clear(f)
		end
	end)
	if handle ~= f then
		CuratorOctoFull.HookScript(handle, "OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(L["Drag: move this window. Right click: its place beside the NPC again."], 0.85, 0.85, 0.85, true)
			GameTooltip:Show()
		end)
		CuratorOctoFull.HookScript(handle, "OnLeave", function()
			GameTooltip:Hide()
		end)
	end
end

-- The interface of the game hidden by another addon while the NPC talks: shown again, out of a fight.
function G:ShowInterface()
	local ui = rawget(_G, "UIParent")
	if not (ui and ui.IsShown) or ui:IsShown() then
		return
	end
	if InCombatLockdown and InCombatLockdown() then
		return
	end
	if SetUIVisibility then
		pcall(SetUIVisibility, true)
	end
end

local function PlaceInnCounter(gossip)
    local inns = ns.InnsUI
    local counter = inns and inns.panel
    if gossip.role == "inn" and counter and counter:IsShown() and counter.npc == gossip.npc then
        inns.Place(counter)
    end
end

function G:Fallback()
    if ns.TavernUI and ns.TavernUI:IsBetOpen() then
        if self.panel then self.panel:Hide() end
        return
    end
	local f = rawget(_G, "GossipFrame")
	local shown = f and f.IsVisible and f:IsVisible() and (self.hooked or (self.legacyShown and not self:Other()))
	local lines = (not shown) and self.role and self:Lines() or {}
	if CuratorOctoFull.Length(lines) == 0 then
		if self.panel and self.panel:IsShown() then
			self.panel:Hide()
			PlaceInnCounter(self)
		end
		return
	end
	-- (1.15.1, a player's word: « Gets a bit weird with the Dialogue UI addon when talking to innkeepers »: the window of
	-- the other addon comes a moment after the event of the NPC; shown at once where it would be without it, the lines of
	-- Curator jumped beside it a moment later: a few tenths of a second waited for it first)
	self.foreign = self:Other() ~= nil
	local placed = ns.db and type(ns.db.npcAt) == "table" and ns.db.npcAt.lines
	if not self:Other() and not placed and not (self.panel and self.panel:IsShown()) and (self.waits or 0) < 3
		and CuratorOctoFull.Timer and CuratorOctoFull.Timer.After then
		self.waits = (self.waits or 0) + 1
		CuratorOctoFull.Timer.After(0.1, function()
			if G.open and G.role then
				G:Fallback()
			end
		end)
		return
	end
	local p = self.panel
	if not p then
		-- (1.14.3: no parent, so that it stays when another addon hides the interface; its scale set as it shows)
		p = CreateFrame("Frame", "CuratorGossip", nil, CuratorOctoFull.BackdropTemplate())
		p:SetFrameStrata("DIALOG")
		p:SetWidth(300)
		CuratorOctoFull.SetClampedToScreen(p, true)
		if p.SetBackdrop then
			p:SetBackdrop({
				edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
				tile = true, tileSize = 32, edgeSize = 24,
				insets = { left = 6, right = 6, top = 6, bottom = 6 },
			})
		end
		local background = p:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", p, "TOPLEFT", 6, -6)
        background:SetPoint("BOTTOMRIGHT", p, "BOTTOMRIGHT", -6, 6)
        CuratorOctoFull.ColorTexture(background, 0.025, 0.027, 0.035, 1)
		p.title = p:CreateFontString(nil, "OVERLAY")
		ns.SetFont(p.title, 13, "")
		p.title:SetPoint("TOPLEFT", 16, -14)
		p.title:SetPoint("RIGHT", -16, 0)
		p.title:SetJustifyH("LEFT")
		p.title:SetTextColor(1, 0.82, 0)
		p.say = p:CreateFontString(nil, "OVERLAY")
		ns.SetFont(p.say, 12, "")
		p.say:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -6)
		p.say:SetPoint("RIGHT", -16, 0)
		p.say:SetJustifyH("LEFT")
		p.say:SetTextColor(0.95, 0.9, 0.78)
		p.rows = {}
		self.panel = p
		-- (1.15.0, his word, the players: dragged, it stays where it is left; a right click on it, its place beside the
		-- window of the NPC again)
		self:Movable(p, "lines", nil, function()
			G:Fallback()
		end)
	end
	p.title:SetText(self.name or "Curator")
	p.say:SetText(self.say or "")
	local top = 14 + 18 + (self.say and (CuratorOctoFull.GetStringHeight(p.say) + 8) or 0)
	for i, line in ipairs(lines) do
		local i, line = i, line; local r = p.rows[i]
		if not r then
			r = CreateFrame("Button", nil, p)
			r:SetHeight(ROW)
			r.icon = r:CreateTexture(nil, "ARTWORK")
			CuratorOctoFull.SetSize(r.icon, 16, 16)
			r.icon:SetPoint("LEFT", 0, 0)
			r.text = r:CreateFontString(nil, "OVERLAY")
			ns.SetFont(r.text, 12, "")
			r.text:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
			r.text:SetPoint("RIGHT")
			r.text:SetJustifyH("LEFT")
			r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
			p.rows[i] = r
		end
		r:ClearAllPoints()
		r:SetPoint("TOPLEFT", 16, -top - (i - 1) * ROW)
		r:SetPoint("RIGHT", -16, 0)
		r.icon:SetTexture(line.icon or self.ICON)
		r.text:SetText(line.text)
		r.text:SetTextColor(1, 1, 1)
		CuratorOctoFull.SetScript(r, "OnClick", function()
			-- (1.14.3: the interface back first, what the line opens seen: G:ShowInterface)
			G:ShowInterface()
			G:Click(line)
		end)
		r:Show()
	end
	for i = CuratorOctoFull.Length(lines) + 1, CuratorOctoFull.Length(p.rows) do
		p.rows[i]:Hide()
	end
	p:SetHeight(top + CuratorOctoFull.Length(lines) * ROW + 16)
	-- (1.14.3) the scale of the interface; beside the window of another addon (Dialogue UI: on its left), else where it was
	local ui = rawget(_G, "UIParent")
	local other = self:Other()
	if ui and ui.GetEffectiveScale then
		local s = CuratorOctoFull.GetEffectiveScale(ui)
		-- (1.15.0, a player's ticket of November 11: « Si dialogueui est activé les options avec les aubergistes bugs »,
		-- the lines of Curator tiny beside its window, over the name of the NPC) beside the window of another addon, as
		-- large as its own words: about half as wide as its window, at most two and a half times the interface
		local ol, orr = Edges(other)
		if ol and orr > ol then
			s = math.max(s, math.min(s * 2.5, 0.55 * (orr - ol) / 300))
		end
		p:SetScale(s)
	end
	p:ClearAllPoints()
	if self:Kept(p, "lines") then
		-- (1.15.0: where the player moved it)
		other = other or true
	elseif other then
		-- (on its side toward the middle of the screen: Dialogue UI puts its own on the right, or on the left; 1.15.0:
		-- level with its bottom, away from the name of the NPC over his head)
		local ox = other.GetCenter and other:GetCenter()
		local mid = ui and ui.GetWidth and ui:GetWidth() * CuratorOctoFull.GetEffectiveScale(ui) / 2
		if ox and mid and ox * CuratorOctoFull.GetEffectiveScale(other) < mid then
			p:SetPoint("BOTTOMLEFT", other, "BOTTOMRIGHT", 12, 0)
		else
			p:SetPoint("BOTTOMRIGHT", other, "BOTTOMLEFT", -12, 0)
		end
	elseif ui then
		p:SetPoint("LEFT", ui, "LEFT", 380, 80)
	else
		p:SetPoint("LEFT", 380, 80)
	end
	p:Show()
	p:Raise()
    PlaceInnCounter(self)
	-- (the window of the other addon may come just after this one, on the same event: placed beside it then)
	if not other and CuratorOctoFull.Timer and CuratorOctoFull.Timer.After then
		CuratorOctoFull.Timer.After(0.2, function()
			if G.open and G.panel and G.panel:IsShown() and G:Other() then
				G:Fallback()
			end
		end)
	end
end

-------------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
CuratorOctoFull.SetScript(events, "OnEvent", function(self, event)
	if event == "PLAYER_LOGIN" then
		G:Hook()
		for _, e in ipairs({ "GOSSIP_SHOW", "GOSSIP_CLOSED" }) do
			pcall(self.RegisterEvent, self, e)
		end
	elseif event == "GOSSIP_SHOW" then
		-- (the window of the game builds its list on this event too: Curator's lines come in its build,
		-- or in a build of their own once the NPC is known)
		G:Open()
	elseif event == "GOSSIP_CLOSED" then
		G:Close()
	end
end)

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 20: « Les forgés par la foudre ne sont plus dropable nul part », and « en excuse on va
-- dire qu'il y a des trouble élémentaire ... (trouve une bonne excuse haha) ») At a master of the shamans (Data/Trainers.lua,
-- those of the Alliance too): why the thunderforged cards come no more. Its story under the greeting, a roll of thunder
-- of the game with it.
-------------------------------------------------------------------------------
G.STORM_ASK = "I can't find any thunderforged cards anymore. Why?"
G.STORM_STORY = "Ah, you felt it too. The spirits of the air have gone mad. In Silithus, the Twilight's Hammer keeps tormenting the elementals of the wind, and Prince Thunderaan is so angry that he has called back every bolt of his storms. The lightning still strikes the trees, the murlocs and the same poor gnome three times a week, but never a card any more. Keep your thunderforged cards safe: no more will come while the winds are angry. The titans, though, answer to no elemental: their cards come to you twice as often now."
G:Provide("storm", function()
	return { { text = L[G.STORM_ASK], icon = G.ICON, click = function()
		if ns.Play and ns.SND and ns.SND.thunderRoll then
			ns.Play(ns.SND.thunderRoll)
		end
		G:Say(L[G.STORM_STORY])
	end } }
end)
