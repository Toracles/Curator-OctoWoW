-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local S = ns.Skin
local A = ns.Album

-------------------------------------------------------------------------------
-- (1.14.0, after the test of the cases, his word) The page of the discovery of the Paladin Collection Case No. 1 (a tab
-- of the album, while it lasts: Discovery.lua), in the place of the one of Hallow's End: the banner of the paladins
-- (the room of its case), the light that drifts in it; the time it still lasts; its quests of the day and of the week
-- (Quests.lua: palDaily, palWeekly), a case of the collection each; its cases, its keys, its collection; its
-- achievements.
-------------------------------------------------------------------------------
local GOLD = { 1, 0.84, 0.42 }
local PALE = { 1, 0.95, 0.84 }
local GREY = { 0.74, 0.74, 0.78 }
local HOLY = "Interface\\Icons\\Spell_Holy_HolyBolt"
local ROUND = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local LEFT_W, RIGHT_W = 452, 252
local ROW_H, ROW_GAP = 48, 4
local SIDE_COL = 118 -- (the rewards of a quest, on the right of its row, and its button)
local DAY_ROWS, WEEK_ROWS = 4, 2
local MOTES = 16
local ARM = 3
-- (the room of the case: the banner of the paladins, 16:9 on its texture; the medallion of the case on its front)
local ROOM_ASPECT = 16 / 9
local MEDAL = { 0.4014, 0.5986, 0.0996, 0.4941 }
-- (the case of the quests, on a line of text: the top of its lid, as the alert of a case shows it)
local CASE_TEX = "|T%s:%d:%d:0:0:1024:1024:214:810:0:596|t"
-- its achievements, along the foot of the page (Achievements.lua): its quests, the first case opened, the priceless
-- card, the whole collection, the culling (a secret one: its question mark until it is earned)
A.DISCOVERY_ACH = { "qdisc:1", "qdisc:10", "qdisc:25", "qdisc:50", "qdisc:100", "copen:1", "crank5", "ccollall", "sCulling" }
-- (1.15.1, his words of November 18, 22 h 12) those of the discovery of the Weapon Case Classic (Achievements.lua: AC.ARMS):
-- its quests, its cases opened, its collection, its covert card; a case of it each
A.ARMS_ACH = { "qarms:1", "qarms:10", "qarms:25", "qarms:50", "qarms:100", "aopen:1", "aopen:10", "aopen:50", "acoll:10",
	"acoll:25", "acollall", "acovert" }

-- (1.15.1, his words of November 18, 22 h 12: « Pour la caisse d'arme : créer un onglet, avec des quêtes, haut fait, etc »)
-- The discoveries of the page, each in its own room: that of the Paladin Collection Case No. 1 (Discovery.lua:
-- ns.Discovery), the banner of the paladins, its medallion, its light; that of the Weapon Case Classic (ns.ArmsDiscovery),
-- the armoury, the sticker of its case, its sparks. Its boards of quests (Quests.lua), the quests that count for its
-- achievements (Achievements.lua: q_<section>), its tab (UI/Album.lua: its name, its icon). The page shows the one that
-- lasts (A:DiscoveryOf).
A.DISCOVERIES = {
	paladin = { key = "paladin", of = "Discovery", event = "paladin", day = "palDaily", week = "palWeekly",
		label = "Paladin Collection Case No. 1", icon = HOLY, room = "CrateRoomPal1", dim = { 0.5, 0.5, 0.56 },
		front = "CratePal1Front", medal = MEDAL, top = "CratePal1Top", mote = { 1, 0.9, 0.62 }, glow = { 1, 0.82, 0.4 },
		panel = { 0.02, 0.03, 0.07, 0.78 }, ach = A.DISCOVERY_ACH,
		note = "Each quest of the discovery gives a case of its collection; a key of %s opens one." },
	arms = { key = "arms", of = "ArmsDiscovery", event = "arms", day = "armsDaily", week = "armsWeekly",
		label = "Weapon Case Classic", icon = "Interface\\Icons\\INV_Sword_27", room = "CrateRoomArms1", dim = { 0.66, 0.62, 0.58 },
		front = "CrateArms1Front", medal = { 0.06836, 0.22461, 0.13672, 0.44922 }, top = "CrateArms1Top", mote = { 1, 0.62, 0.26 },
		glow = { 1, 0.66, 0.3 }, panel = { 0.06, 0.04, 0.025, 0.8 }, ach = A.ARMS_ACH,
		note = "Each quest and achievement: a case of its collection; a key of %s opens one." },
}
A.DISCOVERY_ORDER = { "arms", "paladin" }
-- (1.15.2, his words of November 20: the discovery of the Paladin Collection back until December 1, while that of the
-- Weapon Case Classic lasts) The one the player chose to see when two last at once (nil: the newest), by its own tab on
-- the edge of the album (UI/Album.lua: the tab of the second discovery).
A.discoveryPick = nil

-- The discoveries that last now, the newest first.
function A:DiscoveriesOn()
	local Q = ns.Quests
	local out = {}
	for _, key in ipairs(A.DISCOVERY_ORDER) do
		if Q and Q.EventOn and Q:EventOn(key) then
			out[CuratorOctoFull.Length(out) + 1] = A.DISCOVERIES[key]
		end
	end
	return out
end

-- The discovery the page shows: the one chosen, while it lasts; else the one that lasts (the newest first); none lasting,
-- the newest begun, else the first.
function A:DiscoveryOf()
	local Q = ns.Quests
	local pick = A.discoveryPick and A.DISCOVERIES[A.discoveryPick]
	if pick and Q and Q.EventOn and Q:EventOn(pick.key) then
		return pick
	end
	for _, key in ipairs(A.DISCOVERY_ORDER) do
		if Q and Q.EventOn and Q:EventOn(key) then
			return A.DISCOVERIES[key]
		end
	end
	local W = ns.ArmsDiscovery
	if W and W.Begun and W:Begun() then
		return A.DISCOVERIES.arms
	end
	return A.DISCOVERIES.paladin
end

-- Its event (Discovery.lua: ns.Discovery, ns.ArmsDiscovery), its case.
local function Of(d)
	d = d or A:DiscoveryOf()
	return ns[d.of], d
end

-- the languages whose letters the font of the titles has
local FANCY = { enUS = true, enGB = true, frFR = true, deDE = true, esES = true, esMX = true, ptBR = true, itIT = true }
local function Fancy(fs, size, flags)
	local loc = ns.locale or (GetLocale and GetLocale()) or "enUS"
	if FANCY[loc] then
		fs:SetFont("Fonts\\MORPHEUS.TTF", size, flags or "")
	else
		ns.SetFont(fs, size, flags)
	end
end

local function Text(parent, size, color, justify, flags)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	ns.SetFont(fs, size, flags)
	if not flags or flags == "" then
		fs:SetShadowOffset(1, -1)
		fs:SetShadowColor(0, 0, 0, 1)
	end
	if color then
		fs:SetTextColor(color[1], color[2], color[3])
	end
	fs:SetJustifyH(justify or "LEFT")
	return fs
end

-- A panel of the cathedral: dark blue, a line of gold around it.
local function Panel(parent, w, h)
	local p = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(p, w, h)
	p.bg = p:CreateTexture(nil, "BACKGROUND")
	p.bg:SetAllPoints()
	S.Solid(p.bg, 0.02, 0.03, 0.07, 0.86)
	p.edge = {}
	for _, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", "h" }, { "BOTTOMLEFT", "BOTTOMRIGHT", "h" }, { "TOPLEFT", "BOTTOMLEFT", "v" }, { "TOPRIGHT", "BOTTOMRIGHT", "v" } }) do
		local t = p:CreateTexture(nil, "BORDER")
		t:SetPoint(pt[1])
		t:SetPoint(pt[2])
		if pt[3] == "h" then
			t:SetHeight(1)
		else
			t:SetWidth(1)
		end
		CuratorOctoFull.ColorTexture(t, GOLD[1], GOLD[2], GOLD[3], 0.4)
		p.edge[CuratorOctoFull.Length(p.edge) + 1] = t
	end
	return p
end

-- A round icon of the game (its border cut off).
local function RoundIcon(parent, size, file, layer)
	local t = parent:CreateTexture(nil, layer or "ARTWORK")
	CuratorOctoFull.SetSize(t, size, size)
	t:SetTexture(file)
	t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	local m = CuratorOctoFull.CreateMaskTexture(parent)
	m:SetTexture(ROUND, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	m:SetAllPoints(t)
	CuratorOctoFull.AddMaskTexture(t, m)
	return t
end

-- The medallion of the case (a coin of gold and blue; 1.15.1: the sticker of the Weapon Case Classic, A.DISCOVERIES).
local function Medal(parent, size, layer)
	local t = parent:CreateTexture(nil, layer or "ARTWORK")
	CuratorOctoFull.SetSize(t, size, size)
	t:SetTexture(MEDIA .. ns.CaseTexture("CratePal1Front"))
	t:SetTexCoord(MEDAL[1], MEDAL[2], MEDAL[3], MEDAL[4])
	local m = CuratorOctoFull.CreateMaskTexture(parent)
	m:SetTexture(ROUND, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	m:SetAllPoints(t)
	CuratorOctoFull.AddMaskTexture(t, m)
	return t
end

local function CaseText(size, top)
	-- (1.14.0: the lid in the language of the game, Core.lua: ns.CaseTexture; 1.15.1: that of the discovery shown)
	return string.format(CASE_TEX, MEDIA .. ns.CaseTexture(top or "CratePal1Top"), size, size)
end
A.DiscoveryCaseText = CaseText

local function Armed(b)
	return b.armed ~= nil and GetTime() - b.armed < ARM
end

-------------------------------------------------------------------------------
-- Building
-------------------------------------------------------------------------------
local function NewQuestRow(parent, w)
	local r = Panel(parent, w, ROW_H)
	r.icon = RoundIcon(r, 34, HOLY)
	r.icon:SetPoint("LEFT", 8, 0)
	r.ring = r:CreateTexture(nil, "OVERLAY")
	r.ring:SetTexture(MEDIA .. "Glow")
	r.ring:SetBlendMode("ADD")
	r.ring:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
	CuratorOctoFull.SetSize(r.ring, 54, 54)
	r.ring:SetPoint("CENTER", r.icon, "CENTER")
	r.ring:SetAlpha(0.3)
	-- (what to do, two lines at most; under it, how far, on its bar)
	local mid = w - 52 - SIDE_COL
	r.text = Text(r, 11, PALE)
	r.text:SetPoint("TOPLEFT", 50, -4)
	r.text:SetWidth(mid)
	r.text:SetHeight(26)
	r.text:SetJustifyV("TOP")
	CuratorOctoFull.SetWordWrap(r.text, true)
	r.bar = S.ThinBar(r, mid - 4, 9, GOLD)
	r.bar:SetPoint("BOTTOMLEFT", 52, 5)
	r.count = Text(r.bar, 9, { 1, 1, 1 }, "CENTER", "OUTLINE")
	r.count:SetDrawLayer("OVERLAY", 7)
	r.count:SetPoint("CENTER", r.bar, "CENTER", 0, 0)
	-- (its rewards, on the right: the experience; its case and its rubies, or its button once it is done)
	r.xp = Text(r, 11, { 1, 0.82, 0.25 }, "RIGHT")
	r.xp:SetPoint("TOPRIGHT", -10, -6)
	r.gift = Text(r, 11, { 1, 0.92, 0.75 }, "RIGHT")
	r.gift:SetPoint("BOTTOMRIGHT", -10, 7)
	r.claim = S.Button(r, L["Claim"], SIDE_COL - 20, 20)
	r.claim:SetPoint("BOTTOMRIGHT", -9, 5)
	r.done = r:CreateTexture(nil, "OVERLAY")
	r.done:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
	CuratorOctoFull.SetSize(r.done, 18, 18)
	r.done:SetPoint("BOTTOMRIGHT", -10, 6)
	r.doneText = Text(r, 11, { 0.45, 0.9, 0.45 }, "RIGHT")
	r.doneText:SetPoint("RIGHT", r.done, "LEFT", -4, 0)
	r.doneText:SetText(L["Claimed"])
	CuratorOctoFull.SetScript(r.claim, "OnClick", function()
		A:DiscoveryClaim(r)
	end)
	r:EnableMouse(true)
	CuratorOctoFull.SetScript(r, "OnEnter", function(self)
		A:DiscoveryQuestTooltip(self)
	end)
	CuratorOctoFull.SetScript(r, "OnLeave", function()
		GameTooltip:Hide()
	end)
	return r
end

local function Head(page, text, x, y)
	local h = page:CreateFontString(nil, "OVERLAY")
	Fancy(h, 18, "OUTLINE")
	h:SetPoint("TOPLEFT", x, y)
	h:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	h:SetText(text)
	return h
end

function A:BuildDiscovery()
	local f = self.frame
	if f.discovery then
		return
	end
	local page = CreateFrame("Frame", nil, f.body)
	page:SetPoint("TOPLEFT", 6, -4)
	page:SetPoint("BOTTOMRIGHT", -6, 4)
	page:SetFrameLevel(f.body:GetFrameLevel() + 20)
	CuratorOctoFull.SetClipsChildren(page, true)
	page:Hide()
	f.discovery = page
	-- the banner of the paladins, the room of the case, as wide as the page (its sides cut), dimmed
	page.bg = page:CreateTexture(nil, "BACKGROUND", nil, -2)
	page.bg:SetAllPoints()
	page.bg:SetTexture(MEDIA .. "CrateRoomPal1")
	page.bg:SetVertexColor(0.5, 0.5, 0.56)
	page.shade = page:CreateTexture(nil, "BACKGROUND", nil, -1)
	page.shade:SetAllPoints()
	page.shade:SetTexture(MEDIA .. "Vignette")
	page.shade:SetVertexColor(0, 0, 0, 1)
	-- the motes of light that drift up in the room
	page.motes = {}
	for i = 1, MOTES do
		local m = page:CreateTexture(nil, "BORDER", nil, 1)
		m:SetTexture(MEDIA .. "Glow")
		m:SetBlendMode("ADD")
		m:SetVertexColor(1, 0.9, 0.62)
		m:SetAlpha(0)
		page.motes[i] = m
	end
	-- the banner of the page: its name in the letters of the titles, the medallion of the case on each side, its time
	page.title = page:CreateFontString(nil, "OVERLAY")
	Fancy(page.title, 24, "OUTLINE")
	page.title:SetPoint("TOP", 0, -14)
	page.title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	page.title:SetShadowOffset(2, -2)
	page.title:SetShadowColor(0, 0, 0, 1)
	CuratorOctoFull.SetWordWrap(page.title, false)
	page.titleGlow = page:CreateTexture(nil, "ARTWORK")
	page.titleGlow:SetTexture(MEDIA .. "Glow")
	page.titleGlow:SetBlendMode("ADD")
	page.titleGlow:SetVertexColor(1, 0.82, 0.4)
	CuratorOctoFull.SetSize(page.titleGlow, 520, 100)
	page.titleGlow:SetPoint("CENTER", page.title, "CENTER", 0, -2)
	page.titleGlow:SetAlpha(0.3)
	page.medals = {}
	for i, side in ipairs({ -1, 1 }) do
		local glow = page:CreateTexture(nil, "ARTWORK")
		glow:SetTexture(MEDIA .. "Glow")
		glow:SetBlendMode("ADD")
		glow:SetVertexColor(1, 0.84, 0.45)
		CuratorOctoFull.SetSize(glow, 96, 96)
		local m = Medal(page, 40, "OVERLAY")
		m.side = side
		glow:SetPoint("CENTER", m, "CENTER")
		m.glow = glow
		page.medals[i] = m
	end
	page.sub = Text(page, 12, { 1, 1, 1 }, "CENTER")
	page.sub:SetPoint("TOP", page.title, "BOTTOM", 0, -6)
	-- the quests: four of the day, two of the week
	local top = -70
	page.dayHead = Head(page, L["Quests of the day"], 16, top)
	page.dayLeft = Text(page, 11, GREY, "RIGHT")
	page.dayLeft:SetPoint("BOTTOMRIGHT", page, "TOPLEFT", 16 + LEFT_W, top - 20)
	page.rows = {}
	for i = 1, DAY_ROWS do
		local r = NewQuestRow(page, LEFT_W)
		r:SetPoint("TOPLEFT", 16, top - 26 - (i - 1) * (ROW_H + ROW_GAP))
		r.board = "palDaily"
		r.i = i
		page.rows[CuratorOctoFull.Length(page.rows) + 1] = r
	end
	local wtop = top - 26 - DAY_ROWS * (ROW_H + ROW_GAP) - 6
	page.weekHead = Head(page, L["Quests of the week"], 16, wtop)
	page.weekLeft = Text(page, 11, GREY, "RIGHT")
	page.weekLeft:SetPoint("BOTTOMRIGHT", page, "TOPLEFT", 16 + LEFT_W, wtop - 20)
	for i = 1, WEEK_ROWS do
		local r = NewQuestRow(page, LEFT_W)
		r:SetPoint("TOPLEFT", 16, wtop - 26 - (i - 1) * (ROW_H + ROW_GAP))
		r.board = "palWeekly"
		r.i = i
		page.rows[CuratorOctoFull.Length(page.rows) + 1] = r
	end
	local bottom = wtop - 26 - WEEK_ROWS * (ROW_H + ROW_GAP) + ROW_GAP
	-- the cases: the case turning, how many to open, the keys, the collection
	local side = Panel(page, RIGHT_W, top - bottom)
	side:SetPoint("TOPRIGHT", -16, top)
	page.side = side
	side.head = side:CreateFontString(nil, "OVERLAY")
	Fancy(side.head, 17, "OUTLINE")
	side.head:SetPoint("TOP", 0, -10)
	side.head:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	side.head:SetText(L["Your cases"])
	side.boxAt = CreateFrame("Frame", nil, side)
	CuratorOctoFull.SetSize(side.boxAt, RIGHT_W - 40, 124)
	side.boxAt:SetPoint("TOP", 0, -32)
	side.spot = side:CreateTexture(nil, "BORDER")
	side.spot:SetTexture(MEDIA .. "Spotlight")
	side.spot:SetBlendMode("ADD")
	side.spot:SetPoint("TOP", 0, -26)
	CuratorOctoFull.SetSize(side.spot, RIGHT_W - 20, 150)
	side.spot:SetVertexColor(1, 0.88, 0.6, 0.2)
	side.count = Text(side, 15, GOLD, "CENTER")
	side.count:SetPoint("TOP", side.boxAt, "BOTTOM", 0, -4)
	side.keys = Text(side, 12, { 1, 1, 1 }, "CENTER")
	side.keys:SetPoint("TOP", side.count, "BOTTOM", 0, -4)
	side.cards = Text(side, 11, GREY, "CENTER")
	side.cards:SetPoint("TOP", side.keys, "BOTTOM", 0, -4)
	side.cards:SetWidth(RIGHT_W - 20)
	side.note = Text(side, 11, { 0.86, 0.82, 0.7 }, "CENTER")
	side.note:SetPoint("TOP", side.cards, "BOTTOM", 0, -10)
	side.note:SetWidth(RIGHT_W - 30)
	CuratorOctoFull.SetWordWrap(side.note, true)
	side.album = S.Button(side, L["See the collection"], RIGHT_W - 40, 22)
	side.album:SetPoint("BOTTOM", 0, 12)
	CuratorOctoFull.SetScript(side.album, "OnClick", function()
		ns.Play(ns.SND.page)
		local D = Of()
		if A.ShowCases and D then
			A:ShowCases(D.CASE, "collection")
		end
	end)
	side.buy = S.Button(side, "", RIGHT_W - 40, 22)
	side.buy:SetPoint("BOTTOM", side.album, "TOP", 0, 6)
	CuratorOctoFull.SetScript(side.buy, "OnClick", function(b)
		A:DiscoveryBuyKey(b)
	end)
	CuratorOctoFull.SetScript(side.buy, "OnEnter", function(b)
		A:DiscoveryKeyTooltip(b)
	end)
	CuratorOctoFull.SetScript(side.buy, "OnLeave", function()
		GameTooltip:Hide()
	end)
	side.open = S.Button(side, "", RIGHT_W - 40, 26)
	side.open:SetPoint("BOTTOM", side.buy, "TOP", 0, 6)
	CuratorOctoFull.SetScript(side.open, "OnClick", function()
		local D = Of()
		if D and ns.CrateUI then
			ns.Play(ns.SND.click)
			ns.CrateUI:Show(D.CASE)
		end
	end)
	-- (1.15.1: its panels, tinted to the room of the discovery shown)
	page.panels = { side }
	for _, r in ipairs(page.rows) do
		page.panels[CuratorOctoFull.Length(page.panels) + 1] = r
	end
	-- its achievements, along the foot of the page
	page.achHead = page:CreateFontString(nil, "OVERLAY")
	Fancy(page.achHead, 16, "OUTLINE")
	page.achHead:SetPoint("BOTTOMLEFT", 16, 52)
	page.achHead:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	page.achHead:SetText(L["Achievements of the discovery"])
	page.ach = {}
	CuratorOctoFull.SetScript(page, "OnUpdate", function(_, elapsed)
		A:DiscoveryTick(elapsed)
	end)
	CuratorOctoFull.SetScript(page, "OnHide", function(p)
		if p.side.box then
			p.side.box:SetIdle(false)
		end
	end)
end

-- The buttons of its achievements (made once they are known: Achievements.lua; 1.15.1: those of the discovery shown).
function A:DiscoveryAchButtons(page, ids)
	ids = ids or A.DISCOVERY_ACH
	for i, id in ipairs(ids) do
		local i, id = i, id; local b = page.ach[i]
		if not b then
			b = CreateFrame("Button", nil, page)
			CuratorOctoFull.SetSize(b, 38, 38)
			b:SetPoint("BOTTOMLEFT", 16 + (i - 1) * 46, 10)
			b.icon = RoundIcon(b, 34, HOLY)
			b.icon:SetPoint("CENTER")
			b.ring = b:CreateTexture(nil, "OVERLAY")
			b.ring:SetTexture(MEDIA .. "Glow")
			b.ring:SetBlendMode("ADD")
			CuratorOctoFull.SetSize(b.ring, 54, 54)
			b.ring:SetPoint("CENTER")
			b.ring:SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
			b.check = b:CreateTexture(nil, "OVERLAY", nil, 2)
			b.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
			CuratorOctoFull.SetSize(b.check, 15, 15)
			b.check:SetPoint("BOTTOMRIGHT", 2, -2)
			CuratorOctoFull.SetScript(b, "OnEnter", function(self)
				A:DiscoveryAchTooltip(self)
			end)
			CuratorOctoFull.SetScript(b, "OnLeave", function()
				GameTooltip:Hide()
			end)
			CuratorOctoFull.SetScript(b, "OnClick", function(self)
				local a = ns.Achievements and ns.Achievements.byId[self.id]
				if a and A.ShowAchievement then
					A:ShowAchievement(a)
				end
			end)
			page.ach[i] = b
		end
		b.id = id
	end
	for i = CuratorOctoFull.Length(ids) + 1, CuratorOctoFull.Length(page.ach) do
		page.ach[i]:Hide()
	end
end

function A:ShowDiscoveryPage(shown)
	local f = self.frame
	if shown then
		self:BuildDiscovery()
	end
	if f.discovery then
		CuratorOctoFull.SetShown(f.discovery, shown)
	end
end

-- The album opened on the page of the discovery.
function A:ShowDiscovery()
	if not self.frame then
		self:Build()
	end
	if not self.frame:IsShown() then
		self:Show()
	end
	self:SetMode("discovery")
end

-------------------------------------------------------------------------------
-- Painting
-------------------------------------------------------------------------------
-- (the quest each row shows, and its board: kept here, not on the row, which another addon reaches)
local SHOWS = setmetatable({}, { __mode = "k" })

local function SetIcon(tex, kind)
	local icon = ns.Quests.Icon and ns.Quests.Icon(kind) or { HOLY }
	ns.SetIcon(tex, icon)
	tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
end

function A:PaintDiscoveryRow(r, board, q)
	local Q = ns.Quests
	SHOWS[r] = q and { q = q, board = board } or nil
	if not q then
		r:Hide()
		return
	end
	r:Show()
	SetIcon(r.icon, q.k)
	r.text:SetText(Q:Text(q))
	local got, n = math.min(q.got or 0, q.n or 1), q.n or 1
	r.bar:SetValue(got / math.max(1, n))
	r.count:SetText(string.format(("%s / %s"), ns.Num(got), ns.Num(n)))
	r.xp:SetText(string.format(L["+%s XP"], ns.Num(Q:XP(q))))
	local gift = {}
	local cases = Q.Cases and Q:Cases(board, q) or (tonumber(q.c) or 0)
	if cases > 0 then
		-- (1.15.1: the lid of the case of its board)
		local def = ns.Crates and board and board.case and ns.Crates[board.case]
		local box = def and def.art and def.art.box
		gift[CuratorOctoFull.Length(gift) + 1] = CaseText(16, box and (box .. "Top") or nil) .. " x" .. cases
	end
	local rubies = Q:Rubies(board, q)
	if rubies > 0 and ns.Rubies and ns.Rubies.Gem then
		gift[CuratorOctoFull.Length(gift) + 1] = ns.Rubies.Text(rubies, 12)
	end
	r.gift:SetText(table.concat(gift, "   "))
	local ready = q.done and not q.claimed
	-- (a reroll claims none, Reroll.lua: RR:Blocks)
	local rr = ns.Reroll ~= nil and ns.Reroll:Blocks("quests")
	CuratorOctoFull.SetShown(r.claim, ready and true or false)
	CuratorOctoFull.SetEnabled(r.claim, (ready and not rr) and true or false)
	CuratorOctoFull.SetShown(r.gift, not ready and not q.claimed)
	CuratorOctoFull.SetShown(r.done, q.claimed ~= nil)
	CuratorOctoFull.SetShown(r.doneText, q.claimed ~= nil)
	r.ring:SetAlpha(ready and 0.75 or (q.claimed and 0.12 or 0.3))
	for _, e in ipairs(r.edge) do
		e:SetAlpha(ready and 1 or 0.4)
	end
	local c = q.claimed and 0.6 or nil
	r.text:SetTextColor(c or PALE[1], c or PALE[2], c or PALE[3])
end

function A:RefreshDiscovery()
	local f = self.frame
	local page = f.discovery
	for _, c in ipairs(f.slots) do
		c:Hide()
		c.sig = nil
	end
	f.toc:Hide()
	f.list:Hide()
	self:ShowPager(false)
	self:RefreshFooter(false)
	local D, d = Of()
	local Q, CS = ns.Quests, ns.Cases
	if not (D and Q and page) then
		return
	end
	-- (1.15.1: the room of the discovery shown)
	self:DiscoveryTheme(page, d)
	local case = D.CASE
	local def = ns.Crates and ns.Crates[case]
	local title = L[(def and def.title) or d.label]
	local on = D:On()
	local left = on and string.format(L["The discovery lasts %s more"], ns.Duration(D:Left())) or L["The discovery is over."]
	local cases = CS and CS:Count(case) or 0
	local keys = CS and CS:Keys(case) or 0
	self:SetTitle(title, string.format(L["Cases to open: %d  ·  Keys: %d"], cases, keys))
	-- (the bar of the head: the cards of its collection)
	if CS and CS.Progress then
		local got, all = CS:Progress(case)
		got, all = tonumber(got) or 0, tonumber(all) or 0
		self:SetBar(got, math.max(1, all), string.format(L["%d / %d cards"], got, all))
	end
	-- (the room cut to the shape of the page)
	local w, h = page:GetWidth() or 756, page:GetHeight() or 549
	local keep = math.min(1, (w / math.max(1, h)) / ROOM_ASPECT)
	page.bg:SetTexCoord((1 - keep) / 2, 1 - (1 - keep) / 2, 0, 1)
	-- (its name as large as the page lets it be; the medallions on each side of it)
	page.title:SetText(string.format(L["Discovery of the %s"], title))
	local room = w - 150
	for _, size in ipairs({ 24, 21, 18, 16 }) do
		Fancy(page.title, size, "OUTLINE")
		if (page.title:GetStringWidth() or 0) <= room then
			break
		end
	end
	local tw = math.min(room, page.title:GetStringWidth() or room)
	for _, m in ipairs(page.medals) do
		m:ClearAllPoints()
		m:SetPoint("CENTER", page.title, "CENTER", m.side * (tw / 2 + 32), 0)
	end
	page.sub:SetText(left)
	-- the quests
	Q:Check()
	local day = Q:List(d.day)
	local week = Q:List(d.week)
	for i = 1, DAY_ROWS do
		self:PaintDiscoveryRow(page.rows[i], Q.byKey[d.day], day[i])
	end
	for i = 1, WEEK_ROWS do
		self:PaintDiscoveryRow(page.rows[DAY_ROWS + i], Q.byKey[d.week], week[i])
	end
	local moreDay = Q:ChainLeft(d.day)
	local moreWeek = Q:ChainLeft(d.week)
	page.dayLeft:SetText(moreDay > 0 and string.format(L["+%d to come · new ones in %s"], moreDay, ns.Duration(Q:ResetLeft("day")))
		or string.format(L["New ones in %s"], ns.Duration(Q:ResetLeft("day"))))
	page.weekLeft:SetText(moreWeek > 0 and string.format(L["+%d to come · new ones in %s"], moreWeek, ns.Duration(Q:ResetLeft("week")))
		or string.format(L["New ones in %s"], ns.Duration(Q:ResetLeft("week"))))
	-- the cases
	local side = page.side
	if not side.box and ns.CrateBox then
		side.box = ns.CrateBox.New(side.boxAt, 170)
		side.box:SetPoint("CENTER", side.boxAt, "CENTER", 0, -4)
		side.box:SetFrameLevel(side:GetFrameLevel() + 2)
		side.box:Paint()
	end
	if side.box then
		side.box:SetArt(def and def.art and def.art.box or nil)
		side.box:SetGhost(cases <= 0)
		side.box:SetAlpha(cases > 0 and 1 or 0.5)
		side.box:Show()
		side.box:SetIdle(true)
	end
	side.count:SetText(string.format(L["Cases to open: %d"], cases))
	side.count:SetTextColor(cases > 0 and GOLD[1] or 0.6, cases > 0 and GOLD[2] or 0.6, cases > 0 and GOLD[3] or 0.62)
	side.keys:SetText(string.format(L["Keys: %d"], keys))
	if CS and CS.Progress then
		local got, all = CS:Progress(case)
		side.cards:SetText(string.format(L["Cards of the collection: %d / %d"], tonumber(got) or 0, tonumber(all) or 0))
	end
	side.note:SetText(string.format(L[d.note], (ns.Rubies and CS) and ns.Rubies.Text(CS:KeyPrice(case), 11) or "1500"))
	side.open:SetText(cases > 0 and L["Open the case"] or L["See the case"])
	local RB = ns.Rubies
	if Armed(side.buy) then
		side.buy:SetText(L["Confirm"])
	else
		side.buy:SetText(L["Buy a key"] .. "  " .. ((RB and CS) and RB.Text(CS:KeyPrice(case), 12) or ""))
	end
	-- its achievements
	self:DiscoveryAchButtons(page, d.ach)
	local AC = ns.Achievements
	local earned = AC and AC:Earned() or {}
	local anyAch = false
	for i, b in ipairs(page.ach) do
		local a = AC and AC.byId[b.id]
		local shown = a ~= nil and i <= CuratorOctoFull.Length(d.ach)
		CuratorOctoFull.SetShown(b, shown)
		if shown then
			anyAch = true
			local icon = a.icon
			if type(icon) == "table" then
				ns.SetIcon(b.icon, icon)
			else
				b.icon:SetTexture(icon or d.icon)
			end
			b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			-- (a secret one, not earned: its question mark, Achievements.lua)
			if a.secret and not earned[a.id] then
				b.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
			end
			local got = earned[a.id] ~= nil
			CuratorOctoFull.SetDesaturated(b.icon, not got)
			b.icon:SetVertexColor(got and 1 or 0.55, got and 1 or 0.55, got and 1 or 0.55)
			CuratorOctoFull.SetShown(b.check, got)
			b.ring:SetAlpha(got and 0.6 or 0.15)
		end
	end
	CuratorOctoFull.SetShown(page.achHead, anyAch)
end

-- Every frame: the motes of light drift up, the title and the medallions glow; once a second, the time it lasts.
function A:DiscoveryTick(elapsed)
	local page = self.frame and self.frame.discovery
	if not page then
		return
	end
	page.t = (page.t or 0) + elapsed
	local t = page.t
	page.titleGlow:SetAlpha(0.24 + 0.08 * math.sin(t * 1.5) + (page.burst or 0) * 0.5)
	for i, m in ipairs(page.medals) do
		m.glow:SetAlpha(0.3 + 0.18 * math.sin(t * 1.9 + i * 2.2) + (page.burst or 0) * 0.6)
	end
	if page.burst then
		page.burst = page.burst - elapsed * 1.2
		if page.burst <= 0 then
			page.burst = nil
		end
	end
	local w, h = page:GetWidth() or 756, page:GetHeight() or 549
	for i, m in ipairs(page.motes) do
		if not m.life or t >= m.t0 + m.life then
			-- (a new one, low in the room, now and then; all of them at once in a burst)
			local r = math.random()
			m.t0 = t + ((m.life and not page.burstNow) and r * 2.5 or 0)
			m.life = 5 + r * 5
			m.x0 = 0.05 + 0.9 * math.random()
			m.y0 = 0.55 + 0.45 * math.random()
			m.size = 8 + 14 * math.random()
			m.sway = 0.01 + 0.02 * math.random()
			CuratorOctoFull.SetSize(m, m.size, m.size)
		end
		local u = (t - m.t0) / m.life
		if u < 0 then
			m:SetAlpha(0)
		else
			local x = m.x0 + m.sway * math.sin(u * 6.28 + i)
			local y = m.y0 - 0.5 * u
			m:ClearAllPoints()
			m:SetPoint("CENTER", page, "TOPLEFT", w * x, -h * y)
			m:SetAlpha(0.55 * math.sin(math.min(1, u) * math.pi) * (page.burst and 1.6 or 1))
		end
	end
	page.burstNow = nil
	page.tickT = (page.tickT or 0) + elapsed
	if page.tickT >= 1 then
		page.tickT = 0
		local D = Of()
		if D and D:On() then
			page.sub:SetText(string.format(L["The discovery lasts %s more"], ns.Duration(D:Left())))
		end
		-- (the key armed for a few seconds: asked again once it is no more)
		local b = page.side and page.side.buy
		if b and b.armed and not Armed(b) then
			b.armed = nil
			A:RefreshDiscovery()
		end
	end
end

-- A burst of light: a quest claimed.
function A:DiscoveryBurst()
	local page = self.frame and self.frame.discovery
	if not page then
		return
	end
	page.burst = 1
	page.burstNow = true
	for _, m in ipairs(page.motes) do
		m.life = nil
	end
end

-------------------------------------------------------------------------------
-- Claims, keys, tooltips
-------------------------------------------------------------------------------
function A:DiscoveryClaim(r)
	local Q = ns.Quests
	local x = SHOWS[r]
	local board, q = x and x.board, x and x.q
	if not (board and q and q.done and not q.claimed) then
		return
	end
	if ns.Reroll and ns.Reroll:Blocks("quests") then
		ns.Reroll:SayNot("quests")
		return
	end
	Q:Claim(board, q)
	ns.Play(ns.SND.claim)
	-- (1.15.0: a quest of the Winter Veil, on its page)
	if r.veil then
		self:RefreshVeil()
		self:PaintBadges()
		return
	end
	self:DiscoveryBurst()
	self:RefreshDiscovery()
	self:PaintBadges()
end

-- A key bought from the page: a first click arms the button, a second within its seconds pays.
function A:DiscoveryBuyKey(b)
	local CS, D = ns.Cases, Of()
	if not (CS and D) then
		return
	end
	if not Armed(b) then
		b.armed = GetTime()
		ns.Play(ns.SND.click)
		self:RefreshDiscovery()
		self:DiscoveryKeyTooltip(b)
		return
	end
	b.armed = nil
	GameTooltip:Hide()
	local ok, why = CS:BuyKey(D.CASE, 1)
	if not ok then
		ns.Play(ns.SND.close)
		local text = (why == "rubies" and L["Not enough rubies."]) or (why == "guard" and ns.Guard and L[ns.Guard.SHORT])
			or L["Curator is closed: no case can be opened."]
		ns.Print("|cffff6060" .. text .. "|r")
		self:RefreshDiscovery()
		return
	end
	ns.Play(ns.SND.coins)
	ns.Play(ns.SND.claim)
	local def = ns.Crates and ns.Crates[D.CASE]
	ns.Print(L["A key of the %s, for %s."], L[(def and def.title) or "Paladin Collection Case No. 1"], ns.Rubies.Text(CS:KeyPrice(D.CASE)))
	self:RefreshDiscovery()
end

-- (1.15.1) The room of a discovery on its page: its banner, its light, its medallions, its panels (A.DISCOVERIES).
function A:DiscoveryTheme(page, d)
	if not (page and d) or page.theme == d.key then
		return
	end
	page.theme = d.key
	page.bg:SetTexture(MEDIA .. d.room)
	page.bg:SetVertexColor(d.dim[1], d.dim[2], d.dim[3])
	for _, m in ipairs(page.motes or {}) do
		m:SetVertexColor(d.mote[1], d.mote[2], d.mote[3])
	end
	page.titleGlow:SetVertexColor(d.glow[1], d.glow[2], d.glow[3])
	for _, m in ipairs(page.medals or {}) do
		m:SetTexture(MEDIA .. ns.CaseTexture(d.front))
		m:SetTexCoord(d.medal[1], d.medal[2], d.medal[3], d.medal[4])
		if m.glow then
			m.glow:SetVertexColor(d.glow[1], d.glow[2], d.glow[3])
		end
	end
	for _, p in ipairs(page.panels or {}) do
		if p.bg then
			CuratorOctoFull.ColorTexture(p.bg, d.panel[1], d.panel[2], d.panel[3], d.panel[4])
		end
	end
	-- (the buttons of its achievements, those of the other one before)
	for _, b in ipairs(page.ach or {}) do
		b.id = nil
	end
end

function A:DiscoveryKeyTooltip(b)
	local CS, D, RB = ns.Cases, Of(), ns.Rubies
	if not (CS and D and RB) then
		return
	end
	local def = ns.Crates and ns.Crates[D.CASE]
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	GameTooltip:AddLine(string.format(L["A key of the %s"], L[(def and def.title) or "Paladin Collection Case No. 1"]), 1, 0.84, 0.26)
	GameTooltip:AddLine(string.format(L["Price: %s"], RB.Text(CS:KeyPrice(D.CASE), 13)), 1, 0.82, 0.25)
	GameTooltip:AddLine(string.format(L["Your rubies: %s"], RB.Purse(13)), 0.85, 0.85, 0.88)
	GameTooltip:AddLine(Armed(b) and L["Click again to confirm."] or L["Click, then click again to confirm."], 0.3, 1, 0.3)
	GameTooltip:Show()
end

function A:DiscoveryQuestTooltip(r)
	local x = SHOWS[r]
	local q, board = x and x.q, x and x.board
	if not q then
		return
	end
	local Q = ns.Quests
	GameTooltip:SetOwner(r, "ANCHOR_RIGHT")
	GameTooltip:AddLine(Q:Text(q), PALE[1], PALE[2], PALE[3], true)
	GameTooltip:AddLine(A:RewardLine(board, q), 1, 0.82, 0.25, true)
	local rr = ns.Reroll ~= nil and ns.Reroll:Blocks("quests")
	if q.claimed then
		GameTooltip:AddLine(L["Claimed"], 0.4, 1, 0.4)
	elseif q.done and not rr then
		GameTooltip:AddLine(L["Done: claim its rewards"], 0.4, 1, 0.4)
	end
	local k = Q.KINDS[q.k]
	if k and (k.spells or k.pal) and q.k ~= "rez" then
		GameTooltip:AddLine(k.spells and L["A spell of the paladins: any paladin of your account counts."]
			or L["Played with a paladin of your account."], 0.7, 0.7, 0.7, true)
	elseif r.veil then
		GameTooltip:AddLine(L["Every character of your account counts, while the Winter Veil lasts."], 0.7, 0.7, 0.7, true)
	else
		GameTooltip:AddLine(L["Every character of your account counts, while the discovery lasts."], 0.7, 0.7, 0.7, true)
	end
	if rr then
		GameTooltip:AddLine(ns.Reroll:WhyNot("quests"), 1, 0.62, 0.45, true)
	end
	GameTooltip:Show()
end

function A:DiscoveryAchTooltip(b)
	local AC = ns.Achievements
	local a = AC and AC.byId[b.id]
	if not a then
		return
	end
	local sn = AC:Snapshot()
	local goal = AC:Goal(a, sn)
	local v = math.min(goal, a.value(sn, ns.db))
	local got = AC:Earned()[a.id] ~= nil
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	GameTooltip:AddLine(AC:Name(a), got and 1 or 0.85, got and 0.82 or 0.85, got and 0 or 0.85)
	GameTooltip:AddLine(AC:Desc(a, sn), 1, 1, 1, true)
	GameTooltip:AddDoubleLine(string.format(L["%d points"], a.pts), got and L["Earned"] or string.format(("%s / %s"), ns.Num(v), ns.Num(goal)), 1, 0.82, 0, 1, 1, 1)
	GameTooltip:Show()
end

-- The badge on its tab: its rewards waiting (as the save has them: the quests are looked at again elsewhere).
-- (1.15.1, his word of November 19: a « 3 » on its tab) Only those of the discovery that lasts, the one its page shows
-- (an event over: its quests claimed by themselves, Quests.lua: Q:EventOver).
-- (1.15.2: only, the key of one discovery: its quests alone, for its own tab)
function A:DiscoveryWaiting(only)
	local n = 0
	local quests = ns.db and ns.db.quests or {}
	local Q = ns.Quests
	for key, event in pairs({ palDaily = "paladin", palWeekly = "paladin", armsDaily = "arms", armsWeekly = "arms" }) do
		local entry = quests[key]
		if (only == nil or only == event) and (not (Q and Q.EventOn) or Q:EventOn(event)) then
			for _, q in ipairs((type(entry) == "table" and type(entry.list) == "table" and entry.list) or {}) do
				if type(q) == "table" and q.done and not q.claimed then
					n = n + 1
				end
			end
		end
	end
	return n
end

for _, e in ipairs({ "QUESTS_CHANGED", "CASES_CHANGED", "RUBIES_CHANGED", "ARMS_CHANGED" }) do
	local _, e = _, e; ns.On(e, function()
		local f = A.frame
		if f and f.discovery and f.discovery:IsShown() and A.mode == "discovery" then
			A:RefreshDiscovery()
		end
	end)
end

-------------------------------------------------------------------------------
-- (1.15.0, his words of November 12, 0 h 46 and 0 h 57: « Ok gros chantier », « je veux une V1 testable à 100 % à mon
-- réveil ») The page of the Winter Veil (Discovery.lua: ns.Veil), a tab of the album while it lasts: its home (its cases,
-- its quests of the day and of the week), its shop (a gift prepared, its wrapping, its effects, its aura, what it holds,
-- its friend; the trees and what decorates them), its tree (decorated, its gifts under it, opened from December 25),
-- its achievements. The effects of the opening of a gift and the auras of the parcels: the spells of the game, drawn by
-- the game in its model scenes (the 3D, at the end of this file); on a client without them, particles of the textures of
-- Curator and of the Winter Veil (make_veil_shop.py). The sounds of the game only.
-------------------------------------------------------------------------------
local VFX = {}
A.VeilFx = VFX
local VHOSTS = {}
local VPI = math.pi
local vrand = math.random

-- (the files of the game by their number, a sound kit of the game after them, in case: Sound\Spells, Sound\Doodad,
-- Sound\Interface, the laughs of the characters)
local function VSound(list)
	local CR = ns.CrateUI
	if CR and CR.PlayAny then
		return CR.PlayAny(list)
	end
	return false
end
VFX.Sound = VSound
local VS = {
	frost = { { file = 569018 }, 197 }, blizzard = { { file = 538984 }, { file = 568843 } }, nova = { { file = 569378 }, 209 },
	holy = { { file = 569771 }, 1642 }, star = { { file = 568008 }, 1642 }, firework = { { file = 566373 }, { file = 565731 } },
	launch = { { file = 566643 }, { file = 565761 } }, bell = { 6595, 6594 }, arcane = { { file = 569631 } },
	portal = { { file = 568678 } }, void = { { file = 563790 } }, voidOut = { { file = 563791 } }, lava = { { file = 568461 } },
	flame = { { file = 568641 } }, water = { { file = 540232 } }, wings = { { file = 547631 } }, shimmer = { 1642 },
	fireflies = { { file = 537320 } }, moon = { { file = 569023 } }, sun = { { file = 569402 } }, bolt = { { file = 566735 } },
	thunder = { { file = 569222 } }, cloth = { { file = 567565 } }, trumpetA = { 8455, 888 }, trumpetH = { 8454, 888 },
	drums = { { file = 567027 } }, coins = { { file = 567413 }, 120 }, curtain = { { file = 567571 } }, spring = { { file = 566020 } },
	snow = { { file = 538989 } }, seal = { { file = 569086 }, { file = 569769 } }, goblin = { { file = 540267 } },
	santa = { { file = 539883 } }, tollA = { { file = 566564 }, 6595 }, tollH = { { file = 565853 }, 6595 },
	chest = { { file = 566020 }, { file = 567125 } }, shatter = { { file = 569310 }, { file = 569086 } },
	tollFar = { { file = 566558 }, 6594 }, fire = { { file = 568461 } },
}
VFX.S = VS

local function Horde()
	local f = UnitFactionGroup and UnitFactionGroup("player")
	return f == "Horde"
end

-- (a sound that plays on: stopped after so many seconds)
local function VSoundFor(list, secs)
	local ok, handle = VSound(list)
	if ok and handle and StopSound and ns.Delay then
		ns.Delay(secs, function()
			StopSound(handle, 600)
		end, VFX)
	end
end

-- The textures of the particles: Curator's (Media), the cells of the atlas of the Winter Veil (VeilFx: 4 x 4).
local FXCELL = { petal = 1, feather = 2, note = 3, bell = 4, moon = 5, curtain = 6, tentacle = 7, seal = 8, flame = 9, wave = 10,
	star5 = 11, confetti = 12, holly = 13, coin = 14, cloud = 15, rune = 16 }
local function CellOf(n, cols, rows)
	local c, r = CuratorOctoFull.Mod((n - 1) , cols), math.floor((n - 1) / cols)
	return c / cols, (c + 1) / cols, r / rows, (r + 1) / rows
end
VFX.CellOf = CellOf

-- A host of particles: a frame (its middle: 0, 0), its pool of textures.
function VFX.Host(frame, level)
	if frame.vfx then
		return frame.vfx
	end
	local h = CreateFrame("Frame", nil, frame)
	h:SetAllPoints(frame)
	h:SetFrameLevel(frame:GetFrameLevel() + (level or 6))
	local x = { frame = h, pool = {}, live = {}, streams = {}, shake = 0 }
	frame.vfx = x
	VHOSTS[x] = true
	return x
end

local function Part(x)
	local t = CuratorOctoFull.Remove(x.pool)
	if not t then
		t = x.frame:CreateTexture(nil, "OVERLAY")
	end
	t:Show()
	return t
end

-- A particle: p = { tex, cell (of VeilFx), tc, blend, c = { r, g, b }, a, x, y, vx, vy, ay (gravity), drag, life, size,
-- size2 (at its end), w, h (a stretched one), rot, spin, fin (fade in), fout (share of its life fading out), sway, layer }
function VFX.Spawn(x, p)
	local t = Part(x)
	if p.file then
		t:SetTexture(p.file)
		t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	elseif p.cell then
		t:SetTexture(MEDIA .. "VeilFx")
		t:SetTexCoord(CellOf(FXCELL[p.cell] or 1, 4, 4))
	else
		t:SetTexture(MEDIA .. (p.tex or "Glow"))
		if p.tc then
			t:SetTexCoord(p.tc[1], p.tc[2], p.tc[3], p.tc[4])
		else
			t:SetTexCoord(0, 1, 0, 1)
		end
	end
	t:SetBlendMode(p.blend or "ADD")
	local c = p.c or { 1, 1, 1 }
	t:SetVertexColor(c[1], c[2], c[3])
	t:SetDrawLayer("OVERLAY", p.layer or 2)
	if t.SetRotation then
		CuratorOctoFull.SetRotation(t, p.rot or 0)
	end
	t:SetAlpha(0)
	local q = { t = t, x = p.x or 0, y = p.y or 0, vx = p.vx or 0, vy = p.vy or 0, ay = p.ay or 0, drag = p.drag or 0,
		life = p.life or 1, age = -(p.delay or 0), size = p.size or 16, size2 = p.size2, w = p.w, h = p.h, rot = p.rot or 0,
		spin = p.spin or 0, a = p.a or 1, fin = p.fin or 0.1, fout = p.fout or 0.4, sway = p.sway, ph = vrand() * 6.28,
		pulse = p.pulse }
	x.live[CuratorOctoFull.Length(x.live) + 1] = q
	return q
end

-- Many at once, scattered by the function given (i, n) -> particle.
function VFX.Burst(x, n, fn)
	for i = 1, n do
		VFX.Spawn(x, fn(i, n))
	end
end

-- A stream: so many a second for so many seconds (nil: until stopped), each made by the function given.
function VFX.Stream(x, rate, secs, fn, key)
	local s = { rate = rate, left = secs, fn = fn, acc = 0, key = key }
	x.streams[CuratorOctoFull.Length(x.streams) + 1] = s
	return s
end

function VFX.Stop(x, key)
	for i = CuratorOctoFull.Length(x.streams), 1, -1 do
		local s = x.streams[i]
		if key == nil or s.key == key then
			CuratorOctoFull.Remove(x.streams, i)
		end
	end
end

function VFX.Clear(x)
	VFX.Stop(x)
	for i = CuratorOctoFull.Length(x.live), 1, -1 do
		local q = x.live[i]
		q.t:Hide()
		x.pool[CuratorOctoFull.Length(x.pool) + 1] = q.t
		x.live[i] = nil
	end
	x.shake = 0
end

local function Step(x, e)
	for _, s in ipairs(x.streams) do
		s.acc = s.acc + e * s.rate
		while s.acc >= 1 do
			s.acc = s.acc - 1
			VFX.Spawn(x, s.fn())
		end
		if s.left then
			s.left = s.left - e
		end
	end
	for i = CuratorOctoFull.Length(x.streams), 1, -1 do
		local s = x.streams[i]
		if s.left and s.left <= 0 then
			CuratorOctoFull.Remove(x.streams, i)
		end
	end
	local live = x.live
	local i = 1
	while i <= CuratorOctoFull.Length(live) do
		local q = live[i]
		q.age = q.age + e
		if q.age >= q.life then
			q.t:Hide()
			x.pool[CuratorOctoFull.Length(x.pool) + 1] = q.t
			live[i] = live[CuratorOctoFull.Length(live)]
			live[CuratorOctoFull.Length(live)] = nil
		else
			if q.age >= 0 then
				local u = q.age / q.life
				q.vy = q.vy + q.ay * e
				if q.drag > 0 then
					local k = math.max(0, 1 - q.drag * e)
					q.vx, q.vy = q.vx * k, q.vy * k
				end
				q.x = q.x + q.vx * e
				q.y = q.y + q.vy * e
				local sx = q.sway and math.sin(q.age * 2.2 + q.ph) * q.sway or 0
				local size = q.size2 and (q.size + (q.size2 - q.size) * u) or q.size
				local t = q.t
				t:ClearAllPoints()
				t:SetPoint("CENTER", x.frame, "CENTER", q.x + sx, q.y)
				if q.w then
					CuratorOctoFull.SetSize(t, q.w * (size / q.size), q.h * (size / q.size))
				else
					CuratorOctoFull.SetSize(t, size, size)
				end
				if q.spin ~= 0 and t.SetRotation then
					q.rot = q.rot + q.spin * e
					CuratorOctoFull.SetRotation(t, q.rot)
				end
				local a = q.a
				if u < q.fin then
					a = a * (u / q.fin)
				elseif u > 1 - q.fout then
					a = a * math.max(0, (1 - u) / q.fout)
				end
				if q.pulse then
					a = a * (0.6 + 0.4 * math.sin(q.age * q.pulse + q.ph))
				end
				t:SetAlpha(a)
			end
			i = i + 1
		end
	end
	if x.shake > 0 then
		x.shake = math.max(0, x.shake - e)
	end
end

local vticker = CreateFrame("Frame")
CuratorOctoFull.SetScript(vticker, "OnUpdate", function(_, e)
	e = math.min(e, 0.1)
	for x in pairs(VHOSTS) do
		if x.frame:IsVisible() then
			Step(x, e)
		end
	end
end)

-------------------------------------------------------------------------------
-- The particles of the effects: a few makers
-------------------------------------------------------------------------------
local function Rand(a, b)
	return a + (b - a) * vrand()
end
local function Dir(speed, a0, a1)
	local a = Rand(a0 or 0, a1 or 2 * VPI)
	return math.cos(a) * speed, math.sin(a) * speed
end

-- (bursting out of the middle)
local function Out(x, n, s, spec)
	VFX.Burst(x, n, function()
		local vx, vy = Dir(Rand(spec.v1 or 80, spec.v2 or 260) * s, spec.a0, spec.a1)
		return { tex = spec.tex, cell = spec.cell, tc = spec.tc, c = spec.c and spec.c[vrand(CuratorOctoFull.Length(spec.c))] or nil, blend = spec.blend,
			x = Rand(-8, 8) * s, y = (spec.y or 0) * s, vx = vx, vy = vy + (spec.up or 0) * s, ay = (spec.g or 0) * s, drag = spec.drag or 1.2,
			life = Rand(spec.l1 or 0.7, spec.l2 or 1.4), size = Rand(spec.s1 or 8, spec.s2 or 18) * s, size2 = spec.grow and spec.grow * s or nil,
			rot = Rand(0, 6.28), spin = Rand(-(spec.spin or 0), spec.spin or 0), a = spec.a or 1, delay = Rand(0, spec.delay or 0),
			fout = spec.fout, layer = spec.layer, sway = spec.sway and spec.sway * s or nil }
	end)
end

-- (falling from above, over the width)
local function Rain(x, n, s, spec)
	VFX.Burst(x, n, function()
		local w = (spec.w or 260) * s
		return { tex = spec.tex, cell = spec.cell, tc = spec.tc, c = spec.c and spec.c[vrand(CuratorOctoFull.Length(spec.c))] or nil, blend = spec.blend,
			x = Rand(-w / 2, w / 2), y = (spec.top or 170) * s + Rand(0, 60) * s, vx = Rand(-(spec.vx or 20), spec.vx or 20) * s,
			vy = -Rand(spec.v1 or 60, spec.v2 or 140) * s, ay = -(spec.g or 0) * s, life = Rand(spec.l1 or 1.6, spec.l2 or 2.6),
			size = Rand(spec.s1 or 8, spec.s2 or 16) * s, rot = Rand(0, 6.28), spin = Rand(-(spec.spin or 1), spec.spin or 1),
			sway = (spec.sway or 12) * s, a = spec.a or 1, delay = Rand(0, spec.delay or 0.8), layer = spec.layer }
	end)
end

-- (rising from below)
local function Rise(x, n, s, spec)
	VFX.Burst(x, n, function()
		local w = (spec.w or 160) * s
		return { tex = spec.tex, cell = spec.cell, c = spec.c and spec.c[vrand(CuratorOctoFull.Length(spec.c))] or nil, blend = spec.blend,
			x = Rand(-w / 2, w / 2), y = (spec.from or -60) * s, vx = Rand(-15, 15) * s, vy = Rand(spec.v1 or 40, spec.v2 or 110) * s,
			life = Rand(spec.l1 or 1.2, spec.l2 or 2.4), size = Rand(spec.s1 or 6, spec.s2 or 14) * s, size2 = spec.grow and spec.grow * s or nil,
			sway = (spec.sway or 10) * s, a = spec.a or 1, delay = Rand(0, spec.delay or 0.6), spin = Rand(-(spec.spin or 0), spec.spin or 0),
			layer = spec.layer, pulse = spec.pulse }
	end)
end

-- (one, still, growing or not: a flash, a ring, a pillar)
local function One(x, s, spec)
	return VFX.Spawn(x, { tex = spec.tex, cell = spec.cell, tc = spec.tc, c = spec.c and spec.c[1] or nil, blend = spec.blend,
		x = (spec.x or 0) * s, y = (spec.y or 0) * s, life = spec.life or 0.8, size = (spec.size or 100) * s,
		size2 = spec.size2 and spec.size2 * s or nil, w = spec.w and spec.w * s or nil, h = spec.h and spec.h * s or nil,
		a = spec.a or 1, fin = spec.fin or 0.1, fout = spec.fout or 0.6, rot = spec.rot or 0, spin = spec.spin or 0,
		delay = spec.delay, vy = spec.vy and spec.vy * s or 0, layer = spec.layer, pulse = spec.pulse })
end

local ICE_C = { { 0.75, 0.92, 1 }, { 0.6, 0.85, 1 }, { 1, 1, 1 } }
local GOLD_C = { { 1, 0.84, 0.35 }, { 1, 0.95, 0.6 }, { 1, 0.75, 0.2 } }
local FIRE_C = { { 1, 0.55, 0.15 }, { 1, 0.35, 0.08 }, { 1, 0.8, 0.3 } }
local VOID_C = { { 0.55, 0.25, 0.9 }, { 0.35, 0.12, 0.6 }, { 0.75, 0.45, 1 } }
local ARC_C = { { 0.85, 0.45, 1 }, { 0.6, 0.55, 1 }, { 1, 0.7, 1 } }
local CONF_C = { { 1, 0.3, 0.3 }, { 0.3, 0.8, 1 }, { 1, 0.85, 0.2 }, { 0.4, 1, 0.45 }, { 1, 0.45, 0.9 }, { 1, 1, 1 } }
local PETAL_C = { { 1, 0.6, 0.75 }, { 1, 0.78, 0.85 }, { 1, 0.95, 0.95 } }

-- The effects of the opening (x: its host; s: its scale): each its particles, its sound of the game.
VFX.OPEN = {
	x1 = function(x, s)
		Out(x, 26, s, { tex = "Shard", c = ICE_C, v1 = 120, v2 = 340, s1 = 10, s2 = 22, spin = 6 })
		One(x, s, { tex = "VeilFrostRing", c = { { 0.8, 0.95, 1 } }, size = 40, size2 = 320, life = 0.7 })
		VSound(VS.frost)
	end,
	x2 = function(x, s)
		VFX.Stream(x, 90, 2.4, function()
			return { tex = "VeilFlake", c = { 1, 1, 1 }, x = Rand(-220, 220) * s, y = Rand(-60, 200) * s, vx = -Rand(180, 320) * s,
				vy = -Rand(30, 90) * s, life = Rand(0.8, 1.4), size = Rand(6, 14) * s, spin = Rand(-4, 4), a = 0.9 }
		end)
		VSoundFor(VS.blizzard, 2.6)
	end,
	x3 = function(x, s)
		One(x, s, { tex = "VeilFrostRing", c = { { 0.7, 0.9, 1 } }, size = 30, size2 = 420, life = 0.9, a = 0.9 })
		One(x, s, { tex = "Shock", c = { { 0.6, 0.85, 1 } }, size = 40, size2 = 360, life = 0.6 })
		Out(x, 18, s, { tex = "VeilShards", tc = { 0, 0.5, 0, 0.5 }, blend = "BLEND", c = ICE_C, v1 = 200, v2 = 380, s1 = 10, s2 = 20, spin = 5, g = -300 })
		VSound(VS.nova)
	end,
	x4 = function(x, s)
		One(x, s, { tex = "Beam", c = { { 1, 0.92, 0.6 } }, w = 90, h = 600, size = 100, size2 = 120, life = 1.6, y = 120, fout = 0.5 })
		One(x, s, { tex = "Glow", c = { { 1, 0.9, 0.5 } }, size = 80, size2 = 260, life = 1.2 })
		Rise(x, 20, s, { tex = "Spark", c = GOLD_C, w = 60, v1 = 120, v2 = 260 })
		VSound(VS.holy)
	end,
	x5 = function(x, s)
		Rain(x, 34, s, { tex = "Twinkle", c = GOLD_C, s1 = 10, s2 = 20, v1 = 90, v2 = 170, spin = 3 })
		VSound(VS.star)
	end,
	x6 = function(x, s)
		for k = 1, 4 do
			local k = k; local fx, fy = Rand(-160, 160), Rand(40, 170)
			ns.Delay((k - 1) * 0.35, function()
				VFX.Burst(x, 28, function()
					local vx, vy = Dir(Rand(80, 200) * s)
					local c = CONF_C[vrand(5)]
					return { tex = "Spark", c = c, x = fx * s, y = fy * s, vx = vx, vy = vy, ay = -90 * s, drag = 1.1, life = Rand(0.9, 1.4), size = Rand(6, 12) * s }
				end)
				VSound(VS.firework)
			end, x)
		end
		VSound(VS.launch)
	end,
	x7 = function(x, s)
		VFX.Burst(x, 60, function()
			local vx, vy = Dir(Rand(160, 380) * s, 0.3, VPI - 0.3)
			return { cell = "confetti", blend = "BLEND", c = CONF_C[vrand(CuratorOctoFull.Length(CONF_C))], x = Rand(-20, 20) * s, y = -10 * s, vx = vx, vy = vy,
				ay = -260 * s, drag = 1.4, life = Rand(1.6, 2.6), size = Rand(8, 14) * s, spin = Rand(-9, 9), sway = 10 * s }
		end)
		VSound(VS.launch)
	end,
	x8 = function(x, s)
		Rain(x, 16, s, { cell = "bell", blend = "BLEND", c = GOLD_C, s1 = 16, s2 = 26, v1 = 70, v2 = 140, spin = 2 })
		VSound(VS.bell)
	end,
	x9 = function(x, s)
		for k = 1, 3 do
			One(x, s, { tex = "Lightning", c = ARC_C[k], w = 60, h = 300, size = 100, x = Rand(-120, 120), y = 80, life = 0.35, delay = (k - 1) * 0.2 })
		end
		Out(x, 20, s, { tex = "Spark", c = ARC_C, v1 = 140, v2 = 300 })
		VSound(VS.arcane)
	end,
	x10 = function(x, s)
		One(x, s, { tex = "VeilSigil", c = { { 0.8, 0.5, 1 } }, size = 60, size2 = 260, life = 1.8, spin = 2.5, fout = 0.35 })
		One(x, s, { tex = "Glow", c = { { 0.75, 0.4, 1 } }, size = 80, size2 = 200, life = 1.6 })
		Rise(x, 16, s, { tex = "Spark", c = ARC_C, w = 120 })
		VSound(VS.portal)
	end,
	x11 = function(x, s)
		One(x, s, { tex = "Streak", c = { { 0.5, 0.2, 0.85 } }, w = 30, h = 260, size = 100, size2 = 140, life = 1.5, rot = 0.3 })
		Out(x, 22, s, { tex = "Puff", blend = "BLEND", c = VOID_C, v1 = 30, v2 = 90, s1 = 30, s2 = 60, grow = 90, a = 0.7 })
		VSound(VS.void)
	end,
	x12 = function(x, s)
		for k = 1, 6 do
			local a = (k / 6) * 2 * VPI
			VFX.Spawn(x, { cell = "tentacle", blend = "BLEND", c = VOID_C[1 + CuratorOctoFull.Mod(k , 3)], x = math.cos(a) * 60 * s, y = math.sin(a) * 60 * s,
				vx = math.cos(a) * 160 * s, vy = math.sin(a) * 160 * s, drag = 2, life = 1.3, size = 110 * s, size2 = 20 * s,
				rot = a - VPI / 2, a = 0.95 })
		end
		VSound(VS.voidOut)
	end,
	x13 = function(x, s)
		Out(x, 30, s, { tex = "Spark", c = FIRE_C, v1 = 180, v2 = 380, up = 140, g = -420, s1 = 8, s2 = 16 })
		Out(x, 10, s, { tex = "Puff", blend = "BLEND", c = { { 0.35, 0.15, 0.1 } }, v1 = 30, v2 = 80, s1 = 30, s2 = 50, grow = 110, a = 0.6 })
		VSound(VS.lava)
	end,
	x14 = function(x, s)
		Rise(x, 30, s, { cell = "flame", blend = "ADD", c = FIRE_C, w = 140, v1 = 120, v2 = 240, s1 = 26, s2 = 46, l1 = 0.6, l2 = 1.1, from = -40 })
		VSound(VS.flame)
	end,
	x15 = function(x, s)
		Rain(x, 40, s, { tex = "Dot", blend = "BLEND", c = { { 0.45, 0.45, 0.45 }, { 0.3, 0.3, 0.3 }, { 0.6, 0.55, 0.5 } }, s1 = 3, s2 = 7, v1 = 30, v2 = 70, a = 0.8 })
	end,
	x16 = function(x, s)
		One(x, s, { cell = "wave", blend = "ADD", c = { { 0.4, 0.75, 1 } }, w = 520, h = 200, size = 100, x = -300, y = -40, life = 1.4, fout = 0.4 }).vx = 420 * s
		Out(x, 26, s, { tex = "Dot", c = { { 0.6, 0.85, 1 } }, v1 = 120, v2 = 260, up = 120, g = -380, s1 = 4, s2 = 8 })
		VSound(VS.water)
	end,
	x17 = function(x, s)
		Out(x, 22, s, { cell = "feather", blend = "BLEND", c = { { 1, 1, 1 }, { 0.92, 0.92, 0.95 } }, v1 = 120, v2 = 260, up = 80, g = -60, drag = 1.6,
			s1 = 16, s2 = 26, spin = 2, l1 = 1.8, l2 = 2.8, sway = 18 })
		VSound(VS.wings)
	end,
	x18 = function(x, s)
		Rain(x, 34, s, { cell = "petal", blend = "BLEND", c = PETAL_C, s1 = 10, s2 = 18, v1 = 40, v2 = 90, spin = 3, sway = 20 })
		VSound(VS.shimmer)
	end,
	x19 = function(x, s)
		Rise(x, 26, s, { tex = "Glow", c = { { 0.85, 1, 0.45 }, { 1, 1, 0.55 } }, w = 300, v1 = 15, v2 = 40, s1 = 6, s2 = 12, l1 = 2.4, l2 = 3.4, sway = 22, pulse = 7, from = -80 })
		VSoundFor(VS.fireflies, 3)
	end,
	x20 = function(x, s)
		for k = 1, 3 do
			One(x, s, { tex = "Beam", c = { { 0.7, 0.8, 1 } }, w = 40, h = 520, size = 100, x = -80 + 80 * (k - 1), y = 140, rot = 0.25 - 0.12 * k, life = 2, a = 0.6, delay = k * 0.15 })
		end
		One(x, s, { cell = "moon", blend = "BLEND", c = { { 0.92, 0.94, 1 } }, size = 70, x = 150, y = 170, life = 2.2 })
		VSound(VS.moon)
	end,
	x21 = function(x, s)
		One(x, s, { tex = "Rays", c = { { 1, 0.88, 0.5 } }, size = 120, size2 = 420, life = 1.8, spin = 0.6, a = 0.75 })
		One(x, s, { tex = "Glow", c = { { 1, 0.9, 0.55 } }, size = 100, size2 = 240, life = 1.4 })
		VSound(VS.sun)
	end,
	x22 = function(x, s)
		for k = 1, 4 do
			One(x, s, { tex = "StrikeBolt", c = { { 0.75, 0.88, 1 } }, w = 70, h = 360, size = 100, x = Rand(-140, 140), y = 110, life = 0.3, delay = (k - 1) * 0.18 })
		end
		One(x, s, { tex = "Glow", c = { { 0.8, 0.9, 1 } }, size = 400, life = 0.25, a = 0.5 })
		VSound(VS.bolt)
	end,
	x23 = function(x, s)
		x.shake = 0.6
		One(x, s, { tex = "Glow", c = { { 0.9, 0.95, 1 } }, size = 520, life = 0.35, a = 0.45 })
		VSound(VS.thunder)
	end,
	x24 = function(x, s)
		local file = Horde() and "Interface\\Icons\\INV_BannerPVP_01" or "Interface\\Icons\\INV_BannerPVP_02"
		VFX.Spawn(x, { file = file, blend = "BLEND", c = { 1, 1, 1 }, x = 0, y = 150 * s, vy = -30 * s, size = 40 * s, size2 = 130 * s, life = 2.4, fin = 0.05, fout = 0.25, layer = 5 })
		One(x, s, { tex = "Glow", c = { { 1, 0.9, 0.6 } }, size = 60, size2 = 220, y = 120, life = 1.4, a = 0.6 })
		VSound(VS.cloth)
	end,
	x25 = function(x, s)
		Out(x, 10, s, { cell = "note", blend = "BLEND", c = GOLD_C, v1 = 80, v2 = 180, up = 60, s1 = 16, s2 = 26, l1 = 1.6, l2 = 2.2 })
		VSound(Horde() and VS.trumpetH or VS.trumpetA)
	end,
	x26 = function(x, s)
		x.shake = 0.3
		VSoundFor(VS.drums, 2.4)
	end,
	x27 = function(x, s)
		Out(x, 34, s, { cell = "coin", blend = "BLEND", c = { { 1, 0.92, 0.55 } }, v1 = 160, v2 = 340, up = 160, g = -520, s1 = 12, s2 = 20, spin = 8 })
		VSound(VS.coins)
	end,
	x28 = function(x, s)
		for side = -1, 1, 2 do
			local q = VFX.Spawn(x, { cell = "curtain", blend = "BLEND", c = { 0.85, 0.12, 0.14 }, x = side * 70 * s, y = 0, w = 150 * s, h = 380 * s, size = 100,
				life = 1.6, fin = 0.01, fout = 0.3, layer = 6 })
			q.vx = side * 170 * s
			q.t:SetTexCoord(side < 0 and 0.25 or 0.5, side < 0 and 0.5 or 0.25, 0.25, 0.5)
		end
		VSound(VS.curtain)
	end,
	x29 = function(x, s)
		x.jump = 0.7
		VSound(VS.spring)
	end,
	x30 = function(x, s)
		VFX.Stream(x, 40, 3.2, function()
			return { tex = "VeilFlake", c = { 1, 1, 1 }, x = Rand(-260, 260) * s, y = 220 * s, vx = Rand(-10, 10) * s, vy = -Rand(40, 80) * s,
				life = Rand(3, 4.5), size = Rand(6, 13) * s, spin = Rand(-1, 1), sway = 14 * s, a = 0.9 }
		end)
		VSoundFor(VS.snow, 3)
	end,
	x31 = function(x, s)
		for k = 1, 3 do
			One(x, s, { cell = "wave", blend = "ADD", c = ({ { 0.3, 1, 0.6 }, { 0.4, 0.7, 1 }, { 0.75, 0.45, 1 } })[k], w = 560, h = 150, size = 100,
				y = 120 + k * 22, life = 2.6, a = 0.55, fin = 0.3, fout = 0.4, delay = k * 0.2 })
		end
		VSound(VS.shimmer)
	end,
	x32 = function(x, s)
		local pts = {}
		for k = 1, 7 do
			pts[k] = { Rand(-170, 170), Rand(60, 190) }
			One(x, s, { tex = "Twinkle", c = { { 1, 1, 0.9 } }, size = 16, x = pts[k][1], y = pts[k][2], life = 2.6, delay = k * 0.18, pulse = 6 })
		end
		VFX.Lines(x, pts, s, 2.6)
		VSound(VS.star)
	end,
	x33 = function(x, s)
		One(x, s, { cell = "seal", blend = "BLEND", c = { { 1, 0.85, 0.5 } }, size = 110, size2 = 150, life = 0.7, fout = 0.3 })
		ns.Delay(0.5, function()
			Out(x, 16, s, { cell = "seal", blend = "BLEND", c = { { 1, 0.8, 0.45 } }, v1 = 120, v2 = 240, s1 = 14, s2 = 26, spin = 6, g = -300 })
			One(x, s, { tex = "Glow", c = { { 1, 0.95, 0.75 } }, size = 60, size2 = 340, life = 0.9 })
		end, x)
		VSound(VS.seal)
	end,
	x34 = function(x, s)
		Out(x, 50, s, { tex = "Twinkle", c = { { 1, 1, 1 }, { 0.8, 0.9, 1 }, { 1, 0.95, 0.75 } }, v1 = 20, v2 = 120, s1 = 4, s2 = 10, l1 = 1.4, l2 = 2.6, drag = 0.8 })
		VSound(VS.shimmer)
	end,
	x35 = function(x, s)
		Rise(x, 12, s, { tex = "VeilMist", blend = "BLEND", c = { { 0.85, 0.92, 1 } }, w = 300, v1 = 20, v2 = 50, s1 = 120, s2 = 200, a = 0.35, l1 = 2.4, l2 = 3.2, from = -120 })
		VSound(VS.shimmer)
	end,
	x36 = function(x, s)
		VSound(VS.goblin)
		Out(x, 8, s, { tex = "Twinkle", c = { { 0.5, 1, 0.4 } }, v1 = 60, v2 = 140, s1 = 8, s2 = 14 })
	end,
	x37 = function(x, s)
		VSound(VS.santa)
		Rain(x, 14, s, { cell = "holly", blend = "BLEND", c = { { 1, 1, 1 } }, s1 = 14, s2 = 22, v1 = 50, v2 = 100, spin = 2 })
	end,
	x38 = function(x, s)
		One(x, s, { cell = "bell", blend = "BLEND", c = { { 1, 0.85, 0.4 } }, size = 120, size2 = 140, life = 2, y = 120, fout = 0.4 })
		One(x, s, { tex = "Ring", c = { { 1, 0.85, 0.45 } }, size = 60, size2 = 420, life = 1.6, y = 120, a = 0.6 })
		VSound(Horde() and VS.tollH or VS.tollA)
	end,
}

-- (1.15.3, his words of November 23, 14 h 02: « Améliore aussi les effets du déballage des cadeaux ») The burst of a gift
-- opened, over what the game draws: a ring of light going out, the frost ring, a flare; its confetti in the colours of the
-- Winter Veil thrown up and falling as paper falls, holly leaves and stars among them, sparkles. s its size, cx, cy its middle.
local CONFETTI_C = { { 1, 0.28, 0.25 }, { 0.32, 0.95, 0.42 }, { 1, 0.84, 0.3 }, { 1, 1, 1 }, { 0.45, 0.72, 1 } }
VFX.CONFETTI_C = CONFETTI_C
function VFX.Celebrate(x, s, cx, cy)
	s, cx, cy = s or 1, cx or 0, cy or 0
	local r = vrand
	VFX.Spawn(x, { tex = "Ring", c = { 1, 0.92, 0.75 }, x = cx, y = cy, size = 40 * s, size2 = 760 * s, life = 0.75, a = 0.85, fin = 0.02,
		fout = 0.7, layer = 6 })
	VFX.Spawn(x, { tex = "VeilFrostRing", c = { 0.75, 0.92, 1 }, x = cx, y = cy, size = 30 * s, size2 = 520 * s, life = 0.9, a = 0.7,
		fin = 0.02, fout = 0.6, spin = 0.6, layer = 6 })
	VFX.Spawn(x, { tex = "Flare", c = { 1, 0.95, 0.8 }, x = cx, y = cy, size = 120 * s, size2 = 420 * s, life = 0.6, a = 0.9, fin = 0.02,
		fout = 0.8, layer = 7 })
	for _ = 1, 110 do
		local ang = r() * VPI * 2
		local sp = (160 + r() * 420) * s
		VFX.Spawn(x, { cell = "confetti", blend = "BLEND", c = CONFETTI_C[r(CuratorOctoFull.Length(CONFETTI_C))], x = cx + math.cos(ang) * 10 * s,
			y = cy + math.sin(ang) * 10 * s, vx = math.cos(ang) * sp, vy = math.sin(ang) * sp + 160 * s, ay = -420 * s, drag = 1.1,
			life = 2.2 + r() * 1.6, size = (8 + r() * 8) * s, rot = r() * 6.28, spin = (r() - 0.5) * 14, sway = 14 * s, fin = 0.02,
			fout = 0.35, a = 1, layer = 4 })
	end
	for i = 1, 18 do
		local ang = r() * VPI * 2
		local sp = (140 + r() * 260) * s
		local holly = CuratorOctoFull.Mod(i , 2) == 0
		VFX.Spawn(x, { cell = holly and "holly" or "star5", blend = holly and "BLEND" or "ADD", c = holly and { 1, 1, 1 } or { 1, 0.85, 0.4 },
			x = cx, y = cy, vx = math.cos(ang) * sp, vy = math.sin(ang) * sp + 120 * s, ay = -300 * s, drag = 0.9, life = 2 + r(),
			size = (14 + r() * 10) * s, rot = r() * 6.28, spin = (r() - 0.5) * 6, fout = 0.4, layer = 4 })
	end
	for _ = 1, 24 do
		local ang = r() * VPI * 2
		local d = (40 + r() * 220) * s
		VFX.Spawn(x, { tex = "Twinkle", c = { 1, 0.95, 0.8 }, x = cx + math.cos(ang) * d, y = cy + math.sin(ang) * d, size = 6 * s,
			size2 = 26 * s, life = 0.5 + r() * 0.7, delay = r() * 0.5, spin = 3, fin = 0.3, fout = 0.6, layer = 5 })
	end
end

-- (sparkles gathering into a gift about to burst, for so many seconds; where: cx, cy, or a function telling it as it goes)
function VFX.Gather(x, s, cx, cy, secs)
	s = s or 1
	VFX.Stream(x, 34, secs or 1.7, function()
		local px, py = cx, cy
		if type(cx) == "function" then
			px, py = cx()
		end
		px, py = px or 0, py or 0
		local ang = vrand() * VPI * 2
		local d = (180 + vrand() * 160) * s
		local life = 0.55 + vrand() * 0.25
		return { tex = "Twinkle", c = { 1, 0.9, 0.65 }, x = px + math.cos(ang) * d, y = py + math.sin(ang) * d,
			vx = -math.cos(ang) * d / life, vy = -math.sin(ang) * d / life, life = life, size = (10 + vrand() * 8) * s, size2 = 4 * s,
			spin = 4, fin = 0.25, fout = 0.2, a = 0.95, layer = 3 }
	end, "gather")
end

-- (snow falling softly, until stopped: over a place w wide and h high, so many flakes a second)
function VFX.Snow(x, w, h, rate)
	VFX.Stream(x, rate or 6, nil, function()
		return { tex = "Glow", c = { 0.85, 0.93, 1 }, x = (vrand() - 0.5) * w, y = h / 2 + 8, vx = (vrand() - 0.5) * 10,
			vy = -(24 + vrand() * 30), life = h / 26, size = 4 + vrand() * 6, sway = 16, fin = 0.04, fout = 0.12,
			a = 0.35 + vrand() * 0.3, layer = 1 }
	end, "snow")
end

-- (a few sparkles and a ring of light where a thing has just come, in its colour)
function VFX.Landed(x, cx, cy, w, c)
	c = c or { 1, 0.9, 0.6 }
	VFX.Spawn(x, { tex = "Ring", c = c, x = cx, y = cy, size = w * 0.5, size2 = w * 2, life = 0.55, a = 0.7, fin = 0.02, fout = 0.7,
		layer = 5 })
	for _ = 1, 12 do
		local ang = vrand() * VPI * 2
		local sp = 50 + vrand() * 110
		VFX.Spawn(x, { tex = "Twinkle", c = { 1, 0.95, 0.8 }, x = cx + math.cos(ang) * w * 0.45, y = cy + math.sin(ang) * w * 0.6,
			vx = math.cos(ang) * sp, vy = math.sin(ang) * sp, drag = 2.2, life = 0.5 + vrand() * 0.5, size = 12 + vrand() * 10,
			size2 = 3, spin = 3, fin = 0.15, fout = 0.6, layer = 6 })
	end
end

-- (confetti falling softly from the top afterwards, for so many seconds, over a place w wide and h high)
function VFX.Confetti(x, w, h, secs)
	VFX.Stream(x, 16, secs or 5, function()
		return { cell = "confetti", blend = "BLEND", c = CONFETTI_C[vrand(CuratorOctoFull.Length(CONFETTI_C))], x = (vrand() - 0.5) * w, y = h / 2 + 10,
			vy = -(60 + vrand() * 60), life = h / 70, size = 7 + vrand() * 6, rot = vrand() * 6.28, spin = (vrand() - 0.5) * 6, sway = 20,
			fout = 0.15, a = 0.95, layer = 4 }
	end, "confetti")
end


-- A constellation: the lines between its stars (lines of the game, drawn as the stars come).
function VFX.Lines(x, pts, s, life)
	x.lines = x.lines or {}
	for k = 1, CuratorOctoFull.Length(pts) - 1 do
		local ln = x.lines[k]
		if not ln then
			ln = x.frame:CreateLine(nil, "OVERLAY")
			ln:SetTexture(MEDIA .. "Glow")
			ln:SetBlendMode("ADD")
			ln:SetThickness(2)
			x.lines[k] = ln
		end
		ln:SetStartPoint("CENTER", x.frame, pts[k][1] * s, pts[k][2] * s)
		ln:SetEndPoint("CENTER", x.frame, pts[k + 1][1] * s, pts[k + 1][2] * s)
		ln:SetVertexColor(0.8, 0.9, 1)
		ln:SetAlpha(0)
		ln:Show()
		ns.Delay(0.2 + k * 0.18, function()
			ln:SetAlpha(0.7)
		end, x)
		ns.Delay(life, function()
			ln:Hide()
		end, x)
	end
end

-- The auras of a parcel (x, y: its middle; w: its width; s: its scale): continuous, each its key, stopped with it.
VFX.AURA = {
	a1 = { 6, function(s, w) return { tex = "VeilFlake", c = { 1, 1, 1 }, x = Rand(-w, w), y = w * 1.2, vy = -Rand(18, 34) * s, life = 2.6, size = Rand(4, 8) * s, sway = 6 * s, spin = Rand(-1, 1) } end },
	a2 = { 8, function(s, w) local a = Rand(0, 6.28) return { tex = "VeilFlake", c = { 1, 1, 1 }, x = math.cos(a) * w, y = math.sin(a) * w * 0.6, vx = -math.sin(a) * 40 * s, vy = math.cos(a) * 24 * s, life = 1.6, size = Rand(4, 8) * s, spin = 3 } end },
	a3 = { 7, function(s, w) return { tex = "Spark", c = { 1, 0.85, 0.35 }, x = Rand(-w, w), y = Rand(-w * 0.5, w * 0.8), vy = Rand(8, 24) * s, life = 1.2, size = Rand(5, 9) * s } end },
	a4 = { 7, function(s, w) return { tex = "Spark", c = { 1, 0.3, 0.25 }, x = Rand(-w, w), y = Rand(-w * 0.5, w * 0.8), vy = Rand(8, 24) * s, life = 1.2, size = Rand(5, 9) * s } end },
	a5 = { 7, function(s, w) return { tex = "Spark", c = { 0.4, 0.7, 1 }, x = Rand(-w, w), y = Rand(-w * 0.5, w * 0.8), vy = Rand(8, 24) * s, life = 1.2, size = Rand(5, 9) * s } end },
	a6 = { 2, function(s, w) return { tex = "VeilMist", blend = "BLEND", c = { 0.9, 0.92, 1 }, x = Rand(-w * 0.6, w * 0.6), y = -w * 0.55, vx = Rand(-8, 8) * s, life = 3.2, size = w * 1.6, a = 0.28, fin = 0.3 } end },
	a7 = { 2, function(s, w) return { tex = "VeilMist", blend = "ADD", c = { 0.55, 0.8, 1 }, x = Rand(-w * 0.6, w * 0.6), y = -w * 0.55, vx = Rand(-8, 8) * s, life = 3.2, size = w * 1.6, a = 0.32, fin = 0.3 } end },
	a8 = { 2, function(s, w) return { tex = "Puff", blend = "BLEND", c = { 0.35, 0.12, 0.55 }, x = Rand(-w * 0.6, w * 0.6), y = -w * 0.5, vy = 6 * s, life = 3, size = w * 1.1, a = 0.4, fin = 0.3 } end },
	a9 = { 6, function(s, w) return { tex = "Spark", c = { 1, 0.5, 0.15 }, x = Rand(-w * 0.8, w * 0.8), y = -w * 0.4, vy = Rand(20, 45) * s, life = 1.8, size = Rand(4, 7) * s, sway = 4 * s } end },
	a10 = { 5, function(s, w) return { tex = "Dot", blend = "BLEND", c = { 0.4, 0.4, 0.4 }, x = Rand(-w, w), y = w, vy = -Rand(10, 22) * s, life = 2.6, size = Rand(2, 4) * s, sway = 5 * s, a = 0.7 } end },
	a11 = { 3, function(s, w) return { tex = "Glow", c = { 0.85, 1, 0.45 }, x = Rand(-w, w), y = Rand(-w * 0.4, w), vx = Rand(-6, 6) * s, vy = Rand(-6, 6) * s, life = 2.4, size = Rand(5, 8) * s, pulse = 8 } end },
	a12 = { 1.2, function(s, w) return { tex = "Glow", c = { 1, 0.9, 0.55 }, x = 0, y = 0, life = 2.4, size = w * 2.4, a = 0.45, fin = 0.4, fout = 0.5 } end },
	a13 = { 1.2, function(s, w) return { tex = "Glow", c = { 0.75, 0.45, 1 }, x = 0, y = 0, life = 2.4, size = w * 2.4, a = 0.45, fin = 0.4, fout = 0.5 } end },
	a14 = { 1.2, function(s, w) return { tex = "Glow", c = { 1, 0.5, 0.15 }, x = 0, y = 0, life = 2.4, size = w * 2.4, a = 0.45, fin = 0.4, fout = 0.5 } end },
	a15 = { 1.2, function(s, w) return { tex = "Glow", c = { 0.4, 1, 0.5 }, x = 0, y = 0, life = 2.4, size = w * 2.4, a = 0.45, fin = 0.4, fout = 0.5 } end },
	a16 = { 3, function(s, w) return { cell = "petal", blend = "BLEND", c = { 1, 0.7, 0.8 }, x = Rand(-w, w), y = w * 1.1, vy = -Rand(14, 26) * s, life = 2.6, size = Rand(6, 10) * s, sway = 8 * s, spin = 2 } end },
	a17 = { 2, function(s, w) return { tex = "Lightning", c = { 0.7, 0.85, 1 }, x = Rand(-w, w), y = Rand(-w * 0.2, w * 0.6), life = 0.25, w = 10 * s, h = 34 * s, size = 10, rot = Rand(-0.6, 0.6) } end },
	a18 = { 2, function(s, w) return { tex = "PrismShard", c = { 0.75, 0.92, 1 }, x = Rand(-w, w), y = Rand(-w * 0.3, w * 0.7), vy = Rand(4, 10) * s, life = 2.4, size = Rand(6, 11) * s, spin = 1.5, sway = 4 * s } end },
	a19 = { 2.5, function(s, w) return { cell = "note", blend = "BLEND", c = { 1, 0.9, 0.6 }, x = Rand(-w * 0.8, w * 0.8), y = 0, vy = Rand(14, 26) * s, life = 2.2, size = Rand(8, 12) * s, sway = 8 * s } end },
	a20 = { 6, function(s, w) return { tex = "Twinkle", c = { 1, 1, 1 }, x = Rand(-w, w), y = Rand(-w * 0.5, w), life = 1.2, size = Rand(4, 8) * s, pulse = 9 } end },
	a21 = { 0.8, function(s, w) return { cell = "wave", blend = "ADD", c = ({ { 0.3, 1, 0.6 }, { 0.45, 0.7, 1 } })[vrand(2)], x = 0, y = w * 0.8, w = w * 3, h = w, size = 10, life = 3, a = 0.4, fin = 0.4 } end },
	a22 = { 0.6, function(s, w) return { tex = "Ring", c = { 1, 0.85, 0.4 }, x = 0, y = w * 0.75, w = w * 1.4, h = w * 0.4, size = 10, life = 3.4, a = 0.7, fin = 0.3, fout = 0.3 } end },
	a23 = { 0.7, function(s, w) return { tex = "TitanRing", c = { 1, 0.9, 0.6 }, x = 0, y = 0, size = w * 2, life = 3, spin = 1.2, a = 0.55, fin = 0.3, fout = 0.3 } end },
	a24 = { 0.7, function(s, w) return { tex = "StrikeRunes", c = { 0.6, 0.85, 1 }, x = 0, y = 0, size = w * 2.2, life = 3, spin = -0.9, a = 0.55, fin = 0.3, fout = 0.3 } end },
	a25 = { 1.5, function(s, w) return { tex = "VeilFlake", c = { 0.9, 0.97, 1 }, x = Rand(-w, w), y = Rand(-w * 0.3, w), life = 2.6, size = Rand(14, 22) * s, spin = Rand(-1.2, 1.2), a = 0.8, fin = 0.3 } end },
	a26 = { 4, function(s, w) return { tex = "VeilFlake", c = { 1, 1, 1 }, x = Rand(-w * 0.6, w * 0.6), y = w * 1.15, vy = -Rand(20, 36) * s, life = 1.4, size = Rand(3, 6) * s, sway = 3 * s } end, cloud = true },
	a27 = { 4, function(s, w) return { tex = "Twinkle", c = { 0.75, 0.92, 1 }, x = Rand(-w * 0.8, w * 0.8), y = Rand(-w * 0.6, w * 0.6), life = 0.9, size = Rand(5, 10) * s } end },
	a28 = { 0, nil, pulse = true },
	a29 = { 0, nil, tremor = true },
	a30 = { 3, function(s, w) return { cell = "flame", blend = "ADD", c = { 1, 0.75, 0.35 }, x = Rand(-w * 0.9, w * 0.9), y = -w * 0.35, vy = Rand(6, 14) * s, life = 1, size = Rand(7, 11) * s, pulse = 14 } end },
}

-- The auras of a parcel on: their streams on its host (keyed by the parcel), its breath, its tremor. (1.15.0, his words of
-- November 12, 8 h 35: the auras are spells of the game, drawn by the game in its model scenes; on a client without
-- them, each its drawing of before: Discovery.lua, its d2.)
function VFX.Auras(x, key, list, ox, oy, w, s)
	VFX.Stop(x, key)
	local breath, tremor = false, false
	for _, id in ipairs(list or {}) do
		local it = ns.Veil and ns.Veil.Item(id)
		local d = VFX.AURA[it and it.d2 or id]
		if d and d.pulse then
			breath = true
		elseif d and d.tremor then
			tremor = true
		elseif d and d[2] then
			local fn = d[2]
			VFX.Stream(x, d[1], nil, function()
				local p = fn(s, w)
				p.x, p.y = (p.x or 0) + ox, (p.y or 0) + oy
				return p
			end, key)
			if d.cloud then
				VFX.Stream(x, 0.5, nil, function()
					return { cell = "cloud", blend = "BLEND", c = { 0.92, 0.95, 1 }, x = ox, y = oy + w * 1.25, life = 2.2, size = w * 1.3, a = 0.85, fin = 0.4, fout = 0.4 }
				end, key)
			end
		end
	end
	return breath, tremor
end

-------------------------------------------------------------------------------
-- The page: its head (its name, its time, its rubies, its four tabs), its home, its achievements
-------------------------------------------------------------------------------
local VFROST, VICE, VBERRY, VWHITE = { 0.84, 0.95, 1 }, { 0.55, 0.82, 1 }, { 0.95, 0.3, 0.28 }, { 1, 1, 1 }
local VGREY = { 0.7, 0.74, 0.8 }
local VHEAD = 66
local VTABS = { { "home", "Home" }, { "shop", "Shop" }, { "tree", "My tree" }, { "ach", "Achievements" } }
-- (1.15.3) The garland of the head: its height on the page; its lights on one length of it (make_veil_night.py: a share of
-- its length, a share of its height), their colours in turn.
local VGARLAND = { h = 20, lights = { { 0.0275, 0.522 }, { 0.05, 0.5837 }, { 0.075, 0.5837 }, { 0.0975, 0.522 }, { 0.1525, 0.522 },
	{ 0.175, 0.5837 }, { 0.2, 0.5837 }, { 0.2225, 0.522 }, { 0.2775, 0.522 }, { 0.3, 0.5837 }, { 0.325, 0.5837 }, { 0.3475, 0.522 },
	{ 0.4025, 0.522 }, { 0.425, 0.5837 }, { 0.45, 0.5837 }, { 0.4725, 0.522 }, { 0.5275, 0.522 }, { 0.55, 0.5837 }, { 0.575, 0.5837 },
	{ 0.5975, 0.522 }, { 0.6525, 0.522 }, { 0.675, 0.5837 }, { 0.7, 0.5837 }, { 0.7225, 0.522 }, { 0.7775, 0.522 }, { 0.8, 0.5837 },
	{ 0.825, 0.5837 }, { 0.8475, 0.522 }, { 0.9025, 0.522 }, { 0.925, 0.5837 }, { 0.95, 0.5837 }, { 0.9725, 0.522 } },
	colors = { { 1, 0.3, 0.25 }, { 1, 0.82, 0.3 }, { 0.35, 1, 0.45 }, { 0.4, 0.7, 1 } } }
local VEIL_PRESENT = "Interface\\Icons\\INV_Holiday_Christmas_Present_01"
-- (a letter of the game: its icon)
local VLETTER = "Interface\\Icons\\INV_Misc_Note_01"
A.VEIL_COLORS = { frost = VFROST, ice = VICE, berry = VBERRY }

-- An icon of the game, or the one before it when the game has it not.
local function VIcon(path, fallback)
	if GetFileIDFromPath and type(path) == "string" and string.find(path, "^Interface") and not GetFileIDFromPath(path) then
		return fallback or VEIL_PRESENT
	end
	return path
end

-- The picture of a thing of the shop, on a texture. (1.15.0, his words of November 12, 8 h 35: the effects and the auras are
-- spells of the game, their icons the game's; a parcel of the Winter Veil, the icon of a present of the game; a chest, its
-- drawing of make_veil_shop.py, seen on a client without model scenes only.)
local PARCEL_ICON = { "INV_Holiday_Christmas_Present_01", "INV_Holiday_Christmas_Present_02", "INV_Holiday_Christmas_Present_03" }
local CHEST_CELL = { 1, 2, 3, 5, 7, 8, 4 }

local function VCell(t, file, n, cols, rows)
	t:SetTexture(MEDIA .. file)
	local c, r = CuratorOctoFull.Mod((n - 1) , cols), math.floor((n - 1) / cols)
	t:SetTexCoord(c / cols, (c + 1) / cols, r / rows, (r + 1) / rows)
end

-- (the drawing of a tree, on a client without scenes of models: the nearest of make_veil_shop.py; the Winter Veil Tree,
-- the Horde's for a player of the Horde, the Alliance's else; the tree of the other side, the other one)
local TREE_ART = { 1, 1, 2, 1, 1, 2, 3, 5, 9, 0, 4, 15, 16 }
function A.VeilTreeFile(it)
	local horde = UnitFactionGroup and UnitFactionGroup("player") == "Horde"
	local id = it and it.id or "t1"
	if id == "t1" then
		return "VeilTree" .. (horde and 16 or 15)
	elseif id == "t10" then
		return "VeilTree" .. (horde and 15 or 16)
	end
	return "VeilTree" .. (TREE_ART[it and it.index or 1] or 1)
end

local function VArt(t, it)
	if not (t and it) then
		return
	end
	t:SetVertexColor(1, 1, 1)
	local i = it.index or 1
	if it.cat == "chest" then
		VCell(t, "VeilWraps", CHEST_CELL[i] or 1, 4, 4)
	elseif it.cat == "parcel" then
		t:SetTexture(VIcon("Interface\\Icons\\" .. PARCEL_ICON[CuratorOctoFull.Mod((i - 1) , CuratorOctoFull.Length(PARCEL_ICON)) + 1]))
		t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	elseif it.cat == "tree" then
		t:SetTexture(MEDIA .. A.VeilTreeFile(it))
		t:SetTexCoord(0.05, 0.95, 0.02, 0.98)
	elseif it.cat == "fx" or it.cat == "aura" then
		t:SetTexture(VIcon("Interface\\Icons\\" .. (it.icon or "INV_Misc_QuestionMark")))
		t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	end
end
A.VeilArt = VArt

local function VText(parent, size, color, justify, flags)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	ns.SetFont(fs, size, flags)
	if not flags or flags == "" then
		fs:SetShadowOffset(1, -1)
		fs:SetShadowColor(0, 0, 0, 1)
	end
	if color then
		fs:SetTextColor(color[1], color[2], color[3])
	end
	fs:SetJustifyH(justify or "LEFT")
	return fs
end
A.VeilText = VText

-- (1.15.0, his words of November 12, 9 h 55: « est-ce possible que le joueur puisse écrit une lettre qui s'intègre au
-- cadeau puis il voit une lettre et peut la lire. ? ») The paper of a letter: the stationery of the Winter Veil of the
-- game's mail (Interface\Stationery: its snowflake, its holly; two pieces, 256 and 64 of its 320 points), the plain paper
-- of the mail when the client has it not; v1: the share of its height shown, from its top. Its ink; its letters (the font
-- of the books of the game where it has them, Curator's else).
local PAPER = { "Interface\\Stationery\\Stationery_Chr1", "Interface\\Stationery\\Stationery_Chr2" }
local PAPER0 = { "Interface\\Stationery\\StationeryTest1", "Interface\\Stationery\\StationeryTest2" }
local VINK = { 0.24, 0.15, 0.08 }
local function VPaper(parent, w, h, v1)
	local f = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(f, w, h)
	local files = PAPER
	if GetFileIDFromPath and not GetFileIDFromPath(PAPER[1]) then
		files = PAPER0
	end
	f.shadow = f:CreateTexture(nil, "BACKGROUND", nil, -1)
	f.shadow:SetTexture(MEDIA .. "Shadow")
	f.shadow:SetPoint("TOPLEFT", -w * 0.1, h * 0.08)
	f.shadow:SetPoint("BOTTOMRIGHT", w * 0.12, -h * 0.14)
	f.shadow:SetAlpha(0.8)
	f.left = f:CreateTexture(nil, "BACKGROUND")
	f.left:SetTexture(files[1])
	f.left:SetPoint("TOPLEFT")
	f.left:SetPoint("BOTTOMLEFT")
	f.left:SetWidth(w * 256 / 320)
	f.right = f:CreateTexture(nil, "BACKGROUND")
	f.right:SetTexture(files[2])
	f.right:SetPoint("TOPRIGHT")
	f.right:SetPoint("BOTTOMRIGHT")
	f.right:SetWidth(w * 64 / 320)
	f.left:SetTexCoord(0, 1, 0, v1 or 1)
	f.right:SetTexCoord(0, 1, 0, v1 or 1)
	return f
end
A.VeilPaper = VPaper
A.VEIL_INK = VINK

local function VLetterFont(fs, size)
	local loc = ns.locale or (GetLocale and GetLocale()) or "enUS"
	if FANCY[loc] then
		fs:SetFont("Fonts\\MORPHEUS.TTF", size, "")
	else
		ns.SetFont(fs, size)
	end
	fs:SetShadowOffset(0, 0)
	fs:SetTextColor(VINK[1], VINK[2], VINK[3])
end
A.VeilLetterFont = VLetterFont

-- Its words as they show: never a link nor a picture (each | doubled; a box of the game gives a | typed as two).
local function VWords(s)
	return ((string.gsub(string.gsub(tostring(s or ""), "||", "|"), "|", "||")))
end
A.VeilWords = VWords

-- A letter read: the paper of the Winter Veil, large, over all; who wrote it, its words as they were written. A click
-- or Escape puts it away.
function A:VeilReadLetter(text, from)
	local V = ns.Veil
	text = V and V.Letter(text)
	if not text then
		return
	end
	local f = self.veilLetter
	if not f then
		f = CreateFrame("Button", "CuratorVeilLetter", UIParent)
		f:SetAllPoints(UIParent)
		f:SetFrameStrata("FULLSCREEN_DIALOG")
		f:SetFrameLevel(120)
		f:EnableMouse(true)
		f.dim = f:CreateTexture(nil, "BACKGROUND", nil, -8)
		f.dim:SetAllPoints()
		CuratorOctoFull.ColorTexture(f.dim, 0, 0.01, 0.03, 0.6)
		f.paper = VPaper(f, 560, 448)
		f.paper:SetPoint("CENTER", 0, 16)
		f.from = f.paper:CreateFontString(nil, "OVERLAY")
		Fancy(f.from, 22)
		f.from:SetTextColor(0.55, 0.12, 0.1)
		f.from:SetShadowOffset(0, 0)
		f.from:SetPoint("TOPLEFT", 46, -38)
		f.from:SetPoint("TOPRIGHT", -62, -38)
		f.from:SetJustifyH("LEFT")
		f.text = f.paper:CreateFontString(nil, "OVERLAY")
		VLetterFont(f.text, 15)
		f.text:SetPoint("TOPLEFT", 50, -82)
		f.text:SetWidth(560 - 112)
		f.text:SetJustifyH("LEFT")
		f.text:SetJustifyV("TOP")
		CuratorOctoFull.SetWordWrap(f.text, true)
		f.text:SetSpacing(3)
		f.close = S.Button(f, L["Close"], 150, 24)
		f.close:SetPoint("TOP", f.paper, "BOTTOM", 0, -14)
		CuratorOctoFull.SetScript(f.close, "OnClick", function()
			f:Hide()
		end)
		CuratorOctoFull.SetScript(f, "OnClick", function(self)
			self:Hide()
		end)
		CuratorOctoFull.SetScript(f, "OnHide", function()
			ns.Play(ns.SND.close)
		end)
		-- (Escape puts the letter away, and it alone: the opening of the gift stays behind it, when the client lets the key
		-- stop there; in a fight, the windows of the game close as Escape closes them)
		CuratorOctoFull.SetScript(f, "OnKeyDown", function(self, key)
			local mine = key == "ESCAPE"
			if not (InCombatLockdown and InCombatLockdown()) and self.SetPropagateKeyboardInput then
				pcall(self.SetPropagateKeyboardInput, self, not mine)
			end
			if mine then
				self:Hide()
			end
		end)
		f:Hide()
		if UISpecialFrames then
			CuratorOctoFull.Insert(UISpecialFrames, "CuratorVeilLetter")
		end
		self.veilLetter = f
	end
	f.from:SetText(string.format(L["A letter from %s"], V.Show(from) or "?"))
	f.text:SetText(VWords(text))
	f.shown = text
	local fight = InCombatLockdown and InCombatLockdown()
	pcall(f.EnableKeyboard, f, not fight)
	if not fight and f.SetPropagateKeyboardInput then
		pcall(f.SetPropagateKeyboardInput, f, true)
	end
	f:Show()
	ns.Play(ns.SND.page)
end

-- A panel of ice: dark blue, a line of frost around it. (1.15.3, his words of November 23, 14 h 02: « Améliore de façon
-- significativement l'UI du voile d'Hiver ») The frost lighter at its top, a brighter line on its upper edge; its four
-- corners frosted (a snowflake and its ice, Media/VeilCorner) when it is large enough to carry them.
local function VPanel(parent, w, h, a)
	local p = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(p, w, h)
	p.bg = p:CreateTexture(nil, "BACKGROUND")
	p.bg:SetAllPoints()
	S.Solid(p.bg, 0.02, 0.05, 0.1, a or 0.86)
	p.sheen = p:CreateTexture(nil, "BACKGROUND", nil, 1)
	p.sheen:SetPoint("TOPLEFT", 1, -1)
	p.sheen:SetPoint("TOPRIGHT", -1, -1)
	p.sheen:SetHeight(math.max(8, math.min(h * 0.55, 110)))
	CuratorOctoFull.ColorTexture(p.sheen, 1, 1, 1, 1)
	p.sheen:Hide() -- Modern gradient shims render opaque rectangles on Vanilla.

	p.rim = p:CreateTexture(nil, "BORDER", nil, 1)
	p.rim:SetPoint("TOPLEFT", 1, -1)
	p.rim:SetPoint("TOPRIGHT", -1, -1)
	p.rim:SetHeight(1)
	CuratorOctoFull.ColorTexture(p.rim, 0.85, 0.95, 1, 0.35)
	if w >= 150 and h >= 100 then
		p.corners = {}
		for i, c in ipairs({ { "TOPLEFT", 0, 1, 0, 1 }, { "TOPRIGHT", 1, 0, 0, 1 }, { "BOTTOMLEFT", 0, 1, 1, 0 }, { "BOTTOMRIGHT", 1, 0, 1, 0 } }) do
			local t = p:CreateTexture(nil, "ARTWORK", nil, 7)
			t:SetTexture(MEDIA .. "VeilCorner")
			t:SetTexCoord(c[2], c[3], c[4], c[5])
			CuratorOctoFull.SetSize(t, 22, 22)
			t:SetPoint(c[1], 0, 0)
			t:SetVertexColor(0.85, 0.95, 1, 0.8)
			p.corners[i] = t
		end
	end
	p.edge = {}
	for _, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", "h" }, { "BOTTOMLEFT", "BOTTOMRIGHT", "h" }, { "TOPLEFT", "BOTTOMLEFT", "v" }, { "TOPRIGHT", "BOTTOMRIGHT", "v" } }) do
		local t = p:CreateTexture(nil, "BORDER")
		t:SetPoint(pt[1])
		t:SetPoint(pt[2])
		if pt[3] == "h" then
			t:SetHeight(1)
		else
			t:SetWidth(1)
		end
		CuratorOctoFull.ColorTexture(t, VICE[1], VICE[2], VICE[3], 0.45)
		p.edge[CuratorOctoFull.Length(p.edge) + 1] = t
	end
	return p
end
A.VeilPanel = VPanel

local function VHead(parent, text, size)
	local h = parent:CreateFontString(nil, "OVERLAY")
	Fancy(h, size or 17, "OUTLINE")
	h:SetTextColor(VFROST[1], VFROST[2], VFROST[3])
	h:SetText(text or "")
	return h
end
A.VeilHead = VHead

local function VArmed(b)
	return b.armed ~= nil and GetTime() - b.armed < ARM
end
A.VeilArmed = VArmed

function A:BuildVeil()
	local f = self.frame
	if f.veil then
		return
	end
	local page = CreateFrame("Frame", nil, f.body)
	page:SetPoint("TOPLEFT", 6, -4)
	page:SetPoint("BOTTOMRIGHT", -6, 4)
	page:SetFrameLevel(f.body:GetFrameLevel() + 20)
	CuratorOctoFull.SetClipsChildren(page, true)
	page:Hide()
	f.veil = page
	page.tab = "home"
	-- its room: the frozen hall of the Winter Veil, dimmed, its snow falling
	page.bg = page:CreateTexture(nil, "BACKGROUND", nil, -3)
	page.bg:SetAllPoints()
	page.bg:SetTexture(MEDIA .. "CrateRoomVeil1")
	page.bg:SetVertexColor(0.42, 0.48, 0.58)
	page.shade = page:CreateTexture(nil, "BACKGROUND", nil, -2)
	page.shade:SetAllPoints()
	page.shade:SetTexture(MEDIA .. "Vignette")
	page.shade:SetVertexColor(0, 0, 0, 1)
	page.snow = VFX.Host(page, 1)
	VFX.Stream(page.snow, 7, nil, function()
		local w, h = page:GetWidth() or 744, page:GetHeight() or 541
		return { tex = "VeilFlake", c = { 1, 1, 1 }, x = (math.random() - 0.5) * w, y = h / 2 + 10, vy = -(18 + math.random() * 26),
			life = 14, size = 4 + math.random() * 7, sway = 10, spin = (math.random() - 0.5) * 2, a = 0.55, fin = 0.05, fout = 0.15, layer = 0 }
	end, "snow")
	-- its head
	page.head = CreateFrame("Frame", nil, page)
	page.head:SetPoint("TOPLEFT")
	page.head:SetPoint("TOPRIGHT")
	page.head:SetHeight(VHEAD)
	page.headBg = page.head:CreateTexture(nil, "BACKGROUND")
	page.headBg:SetAllPoints()
	S.Solid(page.headBg, 0.01, 0.03, 0.07, 0.88)
	page.title = page.head:CreateFontString(nil, "OVERLAY")
	Fancy(page.title, 24, "OUTLINE")
	page.title:SetPoint("TOPLEFT", 54, -10)
	page.title:SetTextColor(VFROST[1], VFROST[2], VFROST[3])
	page.title:SetShadowOffset(2, -2)
	page.title:SetShadowColor(0, 0, 0, 1)
	page.icon = page.head:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(page.icon, 38, 38)
	page.icon:SetPoint("TOPLEFT", 10, -12)
	page.icon:SetTexture(MEDIA .. "VeilTreeIcon")
	page.iconGlow = page.head:CreateTexture(nil, "BORDER")
	page.iconGlow:SetTexture(MEDIA .. "Glow")
	page.iconGlow:SetBlendMode("ADD")
	page.iconGlow:SetVertexColor(0.6, 0.85, 1)
	CuratorOctoFull.SetSize(page.iconGlow, 80, 80)
	page.iconGlow:SetPoint("CENTER", page.icon, "CENTER")
	page.sub = VText(page.head, 11, VGREY)
	page.sub:SetPoint("TOPLEFT", 56, -37)
	page.rubies = VText(page.head, 12, { 1, 0.9, 0.7 }, "RIGHT")
	page.rubies:SetPoint("TOPRIGHT", -14, -37)
	-- (1.15.3, his words of November 23, 14 h 02: « Améliore de façon significativement l'UI du voile d'Hiver ») A garland of fir
	-- along the foot of its head, its red bows, its lights twinkling (Media/VeilGarland; their places on it: VGARLAND)
	page.garland = page.head:CreateTexture(nil, "ARTWORK", nil, 2)
	page.garland:SetTexture(MEDIA .. "VeilGarland", "REPEAT", "CLAMP")
	page.garland:SetPoint("BOTTOMLEFT", page.head, "BOTTOMLEFT", 0, -5)
	page.garland:SetPoint("BOTTOMRIGHT", page.head, "BOTTOMRIGHT", 0, -5)
	page.garland:SetHeight(VGARLAND.h)
	page.lights = {}
	page.tabs = {}
	local x = -12
	for i = CuratorOctoFull.Length(VTABS), 1, -1 do
		local i = i; local t = VTABS[i]
		local b = S.Button(page.head, L[t[2]], 112, 24)
		b:SetPoint("TOPRIGHT", x, -12)
		x = x - 116
		b.key = t[1]
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.page)
			A:VeilTab(t[1])
		end)
		b.lit = b:CreateTexture(nil, "OVERLAY")
		b.lit:SetTexture(MEDIA .. "Glow")
		b.lit:SetBlendMode("ADD")
		b.lit:SetVertexColor(0.55, 0.85, 1)
		b.lit:SetPoint("TOPLEFT", -10, 8)
		b.lit:SetPoint("BOTTOMRIGHT", 10, -8)
		b.badge = VText(b, 11, VBERRY, "CENTER", "OUTLINE")
		b.badge:SetPoint("TOPRIGHT", 4, 6)
		page.tabs[t[1]] = b
	end
	-- its four pages, under its head
	page.views = {}
	for _, t in ipairs(VTABS) do
		local v = CreateFrame("Frame", nil, page)
		v:SetPoint("TOPLEFT", 0, -VHEAD)
		v:SetPoint("BOTTOMRIGHT", 0, 0)
		v:Hide()
		page.views[t[1]] = v
	end
	self:BuildVeilHome(page.views.home)
	self:BuildVeilAch(page.views.ach)
	CuratorOctoFull.SetScript(page, "OnUpdate", function(_, e)
		A:VeilTick(e)
	end)
	CuratorOctoFull.SetScript(page, "OnHide", function(p)
		if p.home and p.home.box then
			p.home.box:SetIdle(false)
		end
	end)
end

function A:ShowVeilPage(shown)
	local f = self.frame
	if shown then
		self:BuildVeil()
	end
	if f.veil then
		CuratorOctoFull.SetShown(f.veil, shown)
	end
end

-- The album opened on the page of the Winter Veil (tab: "home", "shop", "tree", "ach").
function A:ShowVeil(tab)
	if not self.frame then
		self:Build()
	end
	if not self.frame:IsShown() then
		self:Show()
	end
	self:BuildVeil()
	if tab then
		self.frame.veil.tab = tab
	end
	self:SetMode("veil")
end

function A:VeilTab(tab)
	local page = self.frame and self.frame.veil
	if not page then
		return
	end
	page.tab = tab
	self:RefreshVeil()
end

function A:RefreshVeil()
	local f = self.frame
	local page = f.veil
	for _, c in ipairs(f.slots) do
		c:Hide()
		c.sig = nil
	end
	f.toc:Hide()
	f.list:Hide()
	self:ShowPager(false)
	self:RefreshFooter(false)
	local V = ns.Veil
	if not (V and page) then
		return
	end
	local RB = ns.Rubies
	self:SetTitle(L["Winter Veil"], L["The first edition"])
	f.bar:Hide()
	-- (the room cut to the shape of the page)
	local w, h = page:GetWidth() or 744, page:GetHeight() or 541
	local keep = math.min(1, (w / math.max(1, h)) / (16 / 9))
	page.bg:SetTexCoord((1 - keep) / 2, 1 - (1 - keep) / 2, 0, 1)
	page.title:SetText(L["Winter Veil"])
	page.sub:SetText(self:VeilSubText())
	page.rubies:SetText(string.format(L["Your rubies: %s"], RB and RB.Purse(13) or "0"))
	self:VeilGarlandLay(page)
	for key, b in pairs(page.tabs) do
		b.lit:SetAlpha(page.tab == key and 0.55 or 0)
	end
	local qn = self:VeilWaiting()
	page.tabs.home.badge:SetText(qn > 0 and tostring(qn) or "")
	local gn = self:VeilGiftsReady()
	page.tabs.tree.badge:SetText(gn > 0 and tostring(gn) or "")
	for key, v in pairs(page.views) do
		CuratorOctoFull.SetShown(v, key == page.tab)
	end
	if page.tab == "home" then
		self:RefreshVeilHome(page.views.home)
	elseif page.tab == "shop" then
		self:BuildVeilShop(page.views.shop)
		self:RefreshVeilShop(page.views.shop)
	elseif page.tab == "tree" then
		self:BuildVeilTree(page.views.tree)
		self:RefreshVeilTree(page.views.tree)
	elseif page.tab == "ach" then
		self:RefreshVeilAch(page.views.ach)
	end
end

-- (1.15.3) The garland as long as its head: its pattern repeated (a length sixteen times its height), a light at each of
-- its places, their colours in turn.
function A:VeilGarlandLay(page)
	local w = page.head:GetWidth() or 744
	if w < 10 or page.garlandW == w then
		return
	end
	page.garlandW = w
	local h = VGARLAND.h
	local len = h * 16
	page.garland:SetTexCoord(0, w / len, 0, 1)
	local n, k = 0, 0
	while k * len < w do
		for _, pt in ipairs(VGARLAND.lights) do
			local x = (k + pt[1]) * len
			if x < w - 3 then
				n = n + 1
				local t = page.lights[n]
				if not t then
					t = page.head:CreateTexture(nil, "ARTWORK", nil, 3)
					t:SetTexture(MEDIA .. "Glow")
					t:SetBlendMode("ADD")
					page.lights[n] = t
				end
				local c = VGARLAND.colors[CuratorOctoFull.Mod((n - 1) , CuratorOctoFull.Length(VGARLAND.colors)) + 1]
				t:SetVertexColor(c[1], c[2], c[3])
				CuratorOctoFull.SetSize(t, 12, 12)
				t:ClearAllPoints()
				t:SetPoint("CENTER", page.garland, "TOPLEFT", x, -pt[2] * h)
				t.ph = n * 0.9
				t:Show()
			end
		end
		k = k + 1
	end
	for i = n + 1, CuratorOctoFull.Length(page.lights) do
		page.lights[i]:Hide()
	end
end

-- (the line under its name: its time, the test)
function A:VeilSubText()
	local V = ns.Veil
	local parts = {}
	if V.test then
		parts[CuratorOctoFull.Length(parts) + 1] = "|cff7fd8ff" .. L["Test: a copy of your collection, nothing is kept."] .. "|r"
	elseif V:On() then
		parts[CuratorOctoFull.Length(parts) + 1] = string.format(L["The Winter Veil lasts %s more"], ns.Duration(V:Left()))
	elseif V.Soon and V:Soon() then
		-- (1.15.1, his words of November 18: its tab before it begins, the time until then)
		parts[CuratorOctoFull.Length(parts) + 1] = "|cffffd27f" .. string.format(L["The Winter Veil begins in %s"], ns.Duration(V:UntilStart())) .. "|r"
	end
	if V:Christmas() then
		parts[CuratorOctoFull.Length(parts) + 1] = "|cffffd27f" .. L["Merry Winter Veil: the gifts open!"] .. "|r"
	else
		parts[CuratorOctoFull.Length(parts) + 1] = string.format(L["The gifts open in %s"], ns.Duration(V:UntilChristmas()))
	end
	return table.concat(parts, "   ·   ")
end

-------------------------------------------------------------------------------
-- Its home: its quests of the day and of the week, its cases, its Christmas
-------------------------------------------------------------------------------
function A:BuildVeilHome(v)
	local page = self.frame.veil
	page.home = v
	local top = -10
	v.dayHead = VHead(v, L["Quests of the day"])
	v.dayHead:SetPoint("TOPLEFT", 16, top)
	v.dayLeft = VText(v, 11, VGREY, "RIGHT")
	v.dayLeft:SetPoint("BOTTOMRIGHT", v, "TOPLEFT", 16 + LEFT_W, top - 20)
	v.rows = {}
	for i = 1, DAY_ROWS do
		local r = NewQuestRow(v, LEFT_W)
		r:SetPoint("TOPLEFT", 16, top - 26 - (i - 1) * (ROW_H + ROW_GAP))
		r.board = "veilDaily"
		r.veil = true
		v.rows[CuratorOctoFull.Length(v.rows) + 1] = r
	end
	local wtop = top - 26 - DAY_ROWS * (ROW_H + ROW_GAP) - 6
	v.weekHead = VHead(v, L["Quests of the week"])
	v.weekHead:SetPoint("TOPLEFT", 16, wtop)
	v.weekLeft = VText(v, 11, VGREY, "RIGHT")
	v.weekLeft:SetPoint("BOTTOMRIGHT", v, "TOPLEFT", 16 + LEFT_W, wtop - 20)
	for i = 1, WEEK_ROWS do
		local r = NewQuestRow(v, LEFT_W)
		r:SetPoint("TOPLEFT", 16, wtop - 26 - (i - 1) * (ROW_H + ROW_GAP))
		r.board = "veilWeekly"
		r.veil = true
		v.rows[CuratorOctoFull.Length(v.rows) + 1] = r
	end
	for _, r in ipairs(v.rows) do
		r.ring:SetVertexColor(VICE[1], VICE[2], VICE[3])
		r.bar:SetStatusBarColor(VICE[1], VICE[2], VICE[3])
		for _, e in ipairs(r.edge) do
			CuratorOctoFull.ColorTexture(e, VICE[1], VICE[2], VICE[3], 0.4)
		end
	end
	-- (1.15.1, his words of November 18: before it begins, in the place of its quests, when they come and where its cases
	-- come from already)
	v.soon = VPanel(v, LEFT_W, 2 * 26 + (DAY_ROWS + WEEK_ROWS) * (ROW_H + ROW_GAP) + 6, 0.7)
	v.soon:SetPoint("TOPLEFT", 16, top)
	v.soon.icon = v.soon:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(v.soon.icon, 56, 56)
	v.soon.icon:SetPoint("TOP", 0, -26)
	v.soon.icon:SetTexture("Interface\\Icons\\INV_Holiday_Christmas_Present_01")
	v.soon.when = VText(v.soon, 15, { 1, 0.9, 0.7 }, "CENTER")
	v.soon.when:SetPoint("TOP", v.soon.icon, "BOTTOM", 0, -12)
	v.soon.when:SetWidth(LEFT_W - 40)
	v.soon.text = VText(v.soon, 12, VWHITE, "CENTER")
	v.soon.text:SetPoint("TOP", v.soon.when, "BOTTOM", 0, -12)
	v.soon.text:SetWidth(LEFT_W - 40)
	v.soon.text:SetSpacing(3)
	v.soon.drops = VText(v.soon, 11, VFROST, "CENTER")
	v.soon.drops:SetPoint("TOP", v.soon.text, "BOTTOM", 0, -12)
	v.soon.drops:SetWidth(LEFT_W - 40)
	v.soon.drops:SetSpacing(2)
	v.soon:Hide()
	-- its cases
	local side = VPanel(v, RIGHT_W, 250)
	side:SetPoint("TOPRIGHT", -16, top)
	v.side = side
	side.head = VHead(side, L["Your cases"])
	side.head:SetPoint("TOP", 0, -8)
	side.boxAt = CreateFrame("Frame", nil, side)
	CuratorOctoFull.SetSize(side.boxAt, RIGHT_W - 40, 84)
	side.boxAt:SetPoint("TOP", 0, -28)
	side.count = VText(side, 14, VFROST, "CENTER")
	side.count:SetPoint("TOP", side.boxAt, "BOTTOM", 0, -2)
	side.keys = VText(side, 11, VWHITE, "CENTER")
	side.keys:SetPoint("TOP", side.count, "BOTTOM", 0, -3)
	side.cards = VText(side, 11, VGREY, "CENTER")
	side.cards:SetPoint("TOP", side.keys, "BOTTOM", 0, -3)
	side.album = S.Button(side, L["See the collection"], RIGHT_W - 40, 20)
	side.album:SetPoint("BOTTOM", 0, 8)
	CuratorOctoFull.SetScript(side.album, "OnClick", function()
		ns.Play(ns.SND.page)
		if A.ShowCases then
			A:ShowCases(ns.Veil.CASE, "collection")
		end
	end)
	side.buy = S.Button(side, "", RIGHT_W - 40, 20)
	side.buy:SetPoint("BOTTOM", side.album, "TOP", 0, 4)
	CuratorOctoFull.SetScript(side.buy, "OnClick", function(b)
		A:VeilBuyKey(b)
	end)
	side.open = S.Button(side, "", RIGHT_W - 40, 24)
	side.open:SetPoint("BOTTOM", side.buy, "TOP", 0, 4)
	CuratorOctoFull.SetScript(side.open, "OnClick", function()
		if ns.CrateUI then
			ns.Play(ns.SND.click)
			ns.CrateUI:Show(ns.Veil.CASE)
		end
	end)
	-- its Christmas: the time until its gifts open, those waiting under the tree
	local xm = VPanel(v, RIGHT_W, 186)
	xm:SetPoint("TOPRIGHT", side, "BOTTOMRIGHT", 0, -8)
	v.xmas = xm
	xm.head = VHead(xm, L["Christmas"])
	xm.head:SetPoint("TOP", 0, -8)
	xm.gift = xm:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(xm.gift, 52, 52)
	xm.gift:SetPoint("TOP", 0, -30)
	VCell(xm.gift, "VeilWraps", 15, 4, 4)
	xm.glow = xm:CreateTexture(nil, "BORDER")
	xm.glow:SetTexture(MEDIA .. "Glow")
	xm.glow:SetBlendMode("ADD")
	xm.glow:SetVertexColor(1, 0.85, 0.5)
	CuratorOctoFull.SetSize(xm.glow, 110, 110)
	xm.glow:SetPoint("CENTER", xm.gift, "CENTER")
	xm.when = VText(xm, 12, { 1, 0.9, 0.7 }, "CENTER")
	xm.when:SetPoint("TOP", xm.gift, "BOTTOM", 0, -4)
	xm.when:SetWidth(RIGHT_W - 20)
	xm.waiting = VText(xm, 11, VWHITE, "CENTER")
	xm.waiting:SetPoint("TOP", xm.when, "BOTTOM", 0, -4)
	xm.waiting:SetWidth(RIGHT_W - 20)
	xm.go = S.Button(xm, L["My tree"], 88, 22)
	xm.go:SetPoint("BOTTOMLEFT", 14, 10)
	CuratorOctoFull.SetScript(xm.go, "OnClick", function()
		ns.Play(ns.SND.page)
		A:VeilTab("tree")
	end)
	xm.send = S.Button(xm, L["Give a gift"], RIGHT_W - 28 - 88 - 8, 22)
	xm.send:SetPoint("BOTTOMRIGHT", -14, 10)
	CuratorOctoFull.SetScript(xm.send, "OnClick", function()
		ns.Play(ns.SND.page)
		local p = A.frame.veil
		p.shopCat = "wrap"
		A:VeilTab("shop")
	end)
end

function A:RefreshVeilHome(v)
	local Q, CS, V, RB = ns.Quests, ns.Cases, ns.Veil, ns.Rubies
	-- (1.15.1, his words of November 18: before it begins, no quest yet: when they come, where its cases come from)
	local soon = V.Soon ~= nil and V:Soon()
	CuratorOctoFull.SetShown(v.soon, soon)
	CuratorOctoFull.SetShown(v.dayHead, not soon)
	CuratorOctoFull.SetShown(v.weekHead, not soon)
	CuratorOctoFull.SetShown(v.dayLeft, not soon)
	CuratorOctoFull.SetShown(v.weekLeft, not soon)
	for _, r in ipairs(v.rows) do
		CuratorOctoFull.SetShown(r, not soon)
	end
	if soon then
		v.soon.when:SetText(L["The Winter Veil begins on December 1"] .. "\n|cffd8c8a8" .. string.format(L["in %s"], ns.Duration(V:UntilStart())) .. "|r")
		v.soon.text:SetText(ns.locale == "frFR" and "Les quêtes, hauts faits, clés, boutique et cadeaux du Voile d’hiver arrivent avec l’événement. Les caisses s’obtiennent à partir du 1er décembre ; les stocks déjà possédés sont conservés." or "Winter Veil quests, achievements, keys, shop and gifts arrive with the event. Cases can be earned from December 1; existing stock is kept.")
		v.soon.drops:SetText(CS and CS.WhereFrom and CS:WhereFrom(V.CASE) or "")
	end
	if Q and not soon then
		Q:Check()
		local day, week = Q:List("veilDaily"), Q:List("veilWeekly")
		for i = 1, DAY_ROWS do
			self:PaintDiscoveryRow(v.rows[i], Q.byKey.veilDaily, day[i])
		end
		for i = 1, WEEK_ROWS do
			self:PaintDiscoveryRow(v.rows[DAY_ROWS + i], Q.byKey.veilWeekly, week[i])
		end
		local moreDay, moreWeek = Q:ChainLeft("veilDaily"), Q:ChainLeft("veilWeekly")
		v.dayLeft:SetText(moreDay > 0 and string.format(L["+%d to come · new ones in %s"], moreDay, ns.Duration(Q:ResetLeft("day")))
			or string.format(L["New ones in %s"], ns.Duration(Q:ResetLeft("day"))))
		v.weekLeft:SetText(moreWeek > 0 and string.format(L["+%d to come · new ones in %s"], moreWeek, ns.Duration(Q:ResetLeft("week")))
			or string.format(L["New ones in %s"], ns.Duration(Q:ResetLeft("week"))))
		-- (the case of a quest: the one of the Winter Veil)
		for _, r in ipairs(v.rows) do
			local x = SHOWS[r]
			local cases = (x and x.q) and (Q.Cases and Q:Cases(x.board, x.q) or (tonumber(x.q.c) or 0)) or 0
			if cases > 0 then
				local gift = {}
				gift[CuratorOctoFull.Length(gift) + 1] = string.format(("|T%s:16:16:0:0:1024:1024:214:810:0:596|t x%d"), MEDIA .. ns.CaseTexture("CrateVeil1Top"), cases)
				local rubies = Q:Rubies(x.board, x.q)
				if rubies > 0 and RB and RB.Gem then
					gift[CuratorOctoFull.Length(gift) + 1] = RB.Text(rubies, 12)
				end
				r.gift:SetText(table.concat(gift, "   "))
			end
		end
	end
	local side = v.side
	local case = V.CASE
	local def = ns.Crates and ns.Crates[case]
	local cases = CS and CS:Count(case) or 0
	local keys = CS and CS:Keys(case) or 0
	if not side.box and ns.CrateBox then
		side.box = ns.CrateBox.New(side.boxAt, 128)
		side.box:SetPoint("CENTER", side.boxAt, "CENTER", 0, -2)
		side.box:SetFrameLevel(side:GetFrameLevel() + 2)
		side.box:Paint()
	end
	if side.box then
		side.box:SetArt(def and def.art and def.art.box or nil)
		side.box:SetGhost(cases <= 0)
		side.box:SetAlpha(cases > 0 and 1 or 0.5)
		side.box:Show()
		side.box:SetIdle(true)
	end
	side.count:SetText(string.format(L["Cases to open: %d"], cases))
	side.keys:SetText(string.format(L["Keys: %d"], keys))
	if CS and CS.Progress then
		local got, all = CS:Progress(case)
		side.cards:SetText(string.format(L["Cards of the collection: %d / %d"], tonumber(got) or 0, tonumber(all) or 0))
	end
	-- (1.15.1: before it begins, its case seen, its keys from December 1)
	side.open:SetText((cases > 0 and not soon) and L["Open the case"] or L["See the case"])
	local onSale = not (CS and CS.KeyOnSale) or CS:KeyOnSale(case)
	if not onSale then
		side.buy.armed = nil
		side.buy:SetText(soon and L["Keys from December 1"] or L["Buy a key"])
	elseif VArmed(side.buy) then
		side.buy:SetText(L["Confirm"])
	else
		side.buy:SetText(L["Buy a key"] .. "  " .. ((RB and CS) and RB.Text(CS:KeyPrice(case), 12) or ""))
	end
	CuratorOctoFull.SetEnabled(side.buy, onSale)
	local xm = v.xmas
	if V:Christmas() then
		xm.when:SetText(L["Merry Winter Veil: the gifts open!"])
	else
		xm.when:SetText(string.format(L["The gifts open in %s"], ns.Duration(V:UntilChristmas())))
	end
	local waiting = V:Waiting()
	xm.waiting:SetText(waiting > 0 and string.format(L["Gifts under your tree: %d"], waiting) or L["No gift under your tree yet."])
	-- (1.15.1: « acheter des cadeaux et envoyer des cadeaux » from December 1)
	CuratorOctoFull.SetEnabled(xm.send, not soon)
	xm.send:SetText(soon and L["Gifts from December 1"] or L["Give a gift"])
end

function A:VeilBuyKey(b)
	local CS, V = ns.Cases, ns.Veil
	if not (CS and V) then
		return
	end
	if not VArmed(b) then
		b.armed = GetTime()
		ns.Play(ns.SND.click)
		self:RefreshVeil()
		return
	end
	b.armed = nil
	local ok, why = CS:BuyKey(V.CASE, 1)
	if not ok then
		ns.Play(ns.SND.close)
		ns.Print("|cffff6060" .. ((why == "rubies" and L["Not enough rubies."]) or L["Curator is closed: no case can be opened."]) .. "|r")
		self:RefreshVeil()
		return
	end
	ns.Play(ns.SND.coins)
	self:RefreshVeil()
end

-- (its quests waiting to be claimed; its gifts that open now)
function A:VeilWaiting()
	local n = 0
	local quests = ns.db and ns.db.quests or {}
	-- (1.15.1: only while it lasts, as the discoveries)
	local Q = ns.Quests
	if Q and Q.EventOn and not Q:EventOn("veil") then
		return 0
	end
	for _, key in ipairs({ "veilDaily", "veilWeekly" }) do
		local entry = quests[key]
		for _, q in ipairs((type(entry) == "table" and type(entry.list) == "table" and entry.list) or {}) do
			if type(q) == "table" and q.done and not q.claimed then
				n = n + 1
			end
		end
	end
	return n
end

function A:VeilGiftsReady()
	local V = ns.Veil
	if not (V and V:Christmas()) then
		return 0
	end
	-- (1.15.0: those come in the game waiting for their go, not yet: Discovery.lua, V:Pending)
	local n = 0
	for gid, g in pairs((V:Db() or {}).inbox or {}) do
		if type(g) == "table" and not g.o and not V:Pending(gid) then
			n = n + 1
		end
	end
	return n
end

-------------------------------------------------------------------------------
-- Its achievements: those of the Winter Veil (Achievements.lua: AC.VEIL). (1.15.3, his words of November 23, 14 h 02:
-- « Améliore aussi les hauts fait ») Above them, how far one is: a bar of gold, the points, the one closest to be earned;
-- the case each gives, the rewards waiting, claimed here. Their families (the gifts sent, received, the trees, the cases
-- and the quests, the secret ones), each its bar. A card each, its steps in one card (their medals); one earned in gold,
-- its day; its reward waiting, a click claims it; another click, among all the achievements.
-------------------------------------------------------------------------------
local ACH_ROWS, ACH_COLS = 5, 2
local ACH_W, ACH_H = 348, 60
local ACH_GOLD = { 1, 0.82, 0.3 }
local ACH_CASE_ICON = { "CrateVeil1Top", { 0.209, 0.791, 0, 0.582 } }
local ACH_CATS = { { "all", "All" }, { "given", "Gifts sent" }, { "got", "Gifts received" }, { "tree", "Trees" },
	{ "cases", "Cases and quests" }, { "secret", "Secret" } }
local ACH_OF = { wvsent = "given", wvfriends = "given", wvfull = "given", wvlegend = "given", wvfx10 = "given", wvletter = "given",
	wvgoods = "given", wvpallet = "given", wvbuffs = "given", wvgiven = "given", wvgot = "got", wvxmas = "got", wvopened = "got",
	wvbuffused = "got", wvtree = "tree", wvkings = "tree", wvtrees = "tree", wvopen = "cases", wvfrost = "cases", wvall = "cases",
	wvquest = "cases" }

-- (its family)
local function AchCat(a)
	if a.secret then
		return "secret"
	end
	return ACH_OF[CuratorOctoFull.Match((a.id or ""), "^([^:]+)") or ""] or "given"
end
A.VeilAchCat = AchCat

-- (where it is: its value, its goal)
local function AchAt(AC, a, sn)
	local goal = math.max(1, tonumber(AC:Goal(a, sn)) or 1)
	local ok, val = pcall(a.value, sn, ns.db)
	return math.min(goal, tonumber(ok and val) or 0), goal
end

-- Its cards, in their order: an achievement alone, or the steps of one (the step to earn now; its last, all earned).
function A.VeilAchEntries(list, earned, cat)
	local out, seen = {}, {}
	for _, a in ipairs(list) do
		local e
		local g = a.group
		if g then
			if not seen[g] then
				seen[g] = true
				local tiers = {}
				for _, x in ipairs(g.list) do
					if x.veil then
						tiers[CuratorOctoFull.Length(tiers) + 1] = x
					end
				end
				local cur = tiers[CuratorOctoFull.Length(tiers)]
				for _, x in ipairs(tiers) do
					if not earned[x.id] then
						cur = x
						break
					end
				end
				e = { a = cur, tiers = tiers, group = g }
			end
		else
			e = { a = a }
		end
		if e then
			e.cat = AchCat(e.a)
			if not cat or cat == "all" or e.cat == cat then
				out[CuratorOctoFull.Length(out) + 1] = e
			end
		end
	end
	return out
end

local function AchDate(t)
	if type(t) ~= "number" or t <= 0 then
		return nil
	end
	local ok, s = pcall(date, "%d/%m/%Y", t)
	return ok and s or nil
end

function A:BuildVeilAch(v)
	local page = self.frame.veil
	page.ach = v
	v.head = VHead(v, L["Achievements of the Winter Veil"])
	v.head:SetPoint("TOPLEFT", 16, -8)
	-- how far: a bar of gold, the points, the closest
	v.bar = S.ThinBar(v, 330, 10, ACH_GOLD)
	v.bar:SetPoint("TOPLEFT", 20, -38)
	v.barGlow = v:CreateTexture(nil, "ARTWORK")
	v.barGlow:SetTexture(MEDIA .. "Glow")
	v.barGlow:SetBlendMode("ADD")
	v.barGlow:SetVertexColor(1, 0.8, 0.35, 0.6)
	CuratorOctoFull.SetSize(v.barGlow, 40, 28)
	v.total = VText(v, 11, VFROST)
	v.total:SetPoint("TOPLEFT", 20, -54)
	v.closest = VText(v, 10, VGREY)
	v.closest:SetPoint("TOPLEFT", 20, -69)
	v.closest:SetWidth(420)
	CuratorOctoFull.SetWordWrap(v.closest, false)
	-- its reward: a case of the Winter Veil each; those waiting, claimed here
	v.prize = VPanel(v, 318, 62, 0.6)
	v.prize:SetPoint("TOPRIGHT", -16, -8)
	v.prize.icon = v.prize:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(v.prize.icon, 46, 46)
	v.prize.icon:SetPoint("LEFT", 8, 0)
	ns.SetIcon(v.prize.icon, ACH_CASE_ICON)
	v.prize.glow = v.prize:CreateTexture(nil, "BORDER")
	v.prize.glow:SetTexture(MEDIA .. "Glow")
	v.prize.glow:SetBlendMode("ADD")
	v.prize.glow:SetVertexColor(1, 0.75, 0.35, 0.5)
	CuratorOctoFull.SetSize(v.prize.glow, 90, 90)
	v.prize.glow:SetPoint("CENTER", v.prize.icon, "CENTER")
	-- (1.15.1, his words of November 18: « avec les haut fait de la voile d'hiver », a case each; earned from December 1)
	v.note = VText(v.prize, 10, { 1, 0.9, 0.7 })
	v.note:SetPoint("TOPLEFT", 62, -8)
	v.note:SetWidth(246)
	CuratorOctoFull.SetWordWrap(v.note, true)
	v.claim = S.Button(v.prize, L["Claim all"], 170, 20)
	v.claim:SetPoint("BOTTOMLEFT", 62, 6)
	CuratorOctoFull.SetScript(v.claim, "OnClick", function()
		A:VeilClaimAch()
	end)
	CuratorOctoFull.SetScript(v.claim, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		local AC = ns.Achievements
		GameTooltip:AddLine(string.format(L["Rewards waiting: %d"], CuratorOctoFull.Length((v.waiting or {}))), 0.6, 1, 0.6)
		for i, a in ipairs(v.waiting or {}) do
			if i > 10 then
				GameTooltip:AddLine("...", 0.7, 0.7, 0.7)
				break
			end
			GameTooltip:AddLine(AC and AC:Name(a) or "?", 1, 0.84, 0.4)
		end
		local def = ns.Crates and ns.Crates.veil1
		GameTooltip:AddLine("+ " .. string.format(L["A case: %s"], L[(def and def.title) or "Test case"]), 1, 0.82, 0.25)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(v.claim, "OnLeave", function()
		GameTooltip:Hide()
	end)
	-- its families, each its bar
	v.chips = {}
	for i, c in ipairs(ACH_CATS) do
		local i, c = i, c; local b = VPanel(v, 114, 22, 0.85)
		b:SetPoint("TOPLEFT", 16 + (i - 1) * 120, -86)
		b.cat = c[1]
		b.label = VText(b, 11, VFROST, "CENTER")
		b.label:SetPoint("CENTER", 0, 0)
		S.Fit(b.label, L[c[2]], 104, 11, 7.5)
		b:EnableMouse(true)
		CuratorOctoFull.SetScript(b, "OnMouseUp", function(self)
			ns.Play(ns.SND.click)
			v.cat, v.pageN = self.cat, 1
			A:RefreshVeilAch(v)
		end)
		b.hl = b:CreateTexture(nil, "ARTWORK")
		b.hl:SetAllPoints()
		CuratorOctoFull.ColorTexture(b.hl, 0.55, 0.82, 1, 0.12)
		b.hl:Hide()
		CuratorOctoFull.SetScript(b, "OnEnter", function(self)
			self.hl:Show()
		end)
		CuratorOctoFull.SetScript(b, "OnLeave", function(self)
			self.hl:Hide()
		end)
		b.lit = b:CreateTexture(nil, "BACKGROUND", nil, 2)
		b.lit:SetTexture(MEDIA .. "Glow")
		b.lit:SetBlendMode("ADD")
		b.lit:SetVertexColor(1, 0.8, 0.4)
		b.lit:SetPoint("TOPLEFT", -6, 8)
		b.lit:SetPoint("BOTTOMRIGHT", 6, -8)
		b.track = b:CreateTexture(nil, "OVERLAY", nil, 1)
		CuratorOctoFull.ColorTexture(b.track, 0, 0, 0, 0.6)
		b.track:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 4, -2)
		b.track:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", -4, -2)
		b.track:SetHeight(3)
		b.fill = b:CreateTexture(nil, "OVERLAY", nil, 2)
		CuratorOctoFull.ColorTexture(b.fill, ACH_GOLD[1], ACH_GOLD[2], ACH_GOLD[3], 0.95)
		b.fill:SetPoint("TOPLEFT", b.track, "TOPLEFT")
		b.fill:SetHeight(3)
		v.chips[i] = b
	end
	v.fx = VFX.Host(v, 12)
	-- its cards
	v.rows = {}
	for i = 1, ACH_ROWS * ACH_COLS do
		local i = i; local col, row = CuratorOctoFull.Mod((i - 1) , ACH_COLS), math.floor((i - 1) / ACH_COLS)
		local r = VPanel(v, ACH_W, ACH_H, 0.7)
		r:SetPoint("TOPLEFT", 16 + col * (ACH_W + 16), -118 - row * (ACH_H + 4))
		r.gold = r:CreateTexture(nil, "BACKGROUND", nil, 2)
		r.gold:SetTexture(MEDIA .. "Glow")
		r.gold:SetBlendMode("ADD")
		r.gold:SetVertexColor(1, 0.72, 0.25, 0.45)
		CuratorOctoFull.SetSize(r.gold, 130, 100)
		r.gold:SetPoint("CENTER", r, "LEFT", 30, 0)
		r.icon = RoundIcon(r, 38, VEIL_PRESENT)
		r.icon:SetPoint("LEFT", 10, 0)
		r.ring = r:CreateTexture(nil, "OVERLAY", nil, 1)
		r.ring:SetTexture(MEDIA .. "Ring")
		r.ring:SetBlendMode("ADD")
		CuratorOctoFull.SetSize(r.ring, 52, 52)
		r.ring:SetPoint("CENTER", r.icon, "CENTER")
		r.check = r:CreateTexture(nil, "OVERLAY", nil, 2)
		r.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
		CuratorOctoFull.SetSize(r.check, 16, 16)
		r.check:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMRIGHT", 4, -4)
		r.name = VText(r, 12, VFROST)
		r.name:SetPoint("TOPLEFT", 58, -6)
		r.name:SetWidth(ACH_W - 130)
		CuratorOctoFull.SetWordWrap(r.name, false)
		r.desc = VText(r, 10, VWHITE)
		r.desc:SetPoint("TOPLEFT", 58, -22)
		r.desc:SetWidth(ACH_W - 68)
		CuratorOctoFull.SetWordWrap(r.desc, false)
		r.pts = VText(r, 11, ACH_GOLD, "RIGHT")
		r.pts:SetPoint("TOPRIGHT", -8, -6)
		-- (its reward waiting: a parcel, shining)
		r.gift = r:CreateTexture(nil, "OVERLAY", nil, 3)
		r.gift:SetTexture(VEIL_PRESENT)
		r.gift:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		CuratorOctoFull.SetSize(r.gift, 18, 18)
		r.gift:SetPoint("RIGHT", r.pts, "LEFT", -6, 0)
		r.giftGlow = r:CreateTexture(nil, "OVERLAY", nil, 2)
		r.giftGlow:SetTexture(MEDIA .. "Glow")
		r.giftGlow:SetBlendMode("ADD")
		r.giftGlow:SetVertexColor(1, 0.85, 0.4)
		CuratorOctoFull.SetSize(r.giftGlow, 44, 44)
		r.giftGlow:SetPoint("CENTER", r.gift, "CENTER")
		r.bar = S.ThinBar(r, 140, 6, VICE)
		r.bar:SetPoint("BOTTOMLEFT", 58, 9)
		r.count = VText(r, 9, VGREY)
		r.medals = {}
		for k = 1, 3 do
			local m = r:CreateTexture(nil, "OVERLAY", nil, 1)
			m:SetTexture(MEDIA .. "VeilFx")
			m:SetTexCoord(VFX.CellOf(11, 4, 4))
			CuratorOctoFull.SetSize(m, 15, 15)
			m:SetPoint("BOTTOMRIGHT", -9 - (3 - k) * 17, 5)
			r.medals[k] = m
		end
		r:EnableMouse(true)
		CuratorOctoFull.SetScript(r, "OnMouseUp", function(self)
			A:VeilAchClick(self)
		end)
		CuratorOctoFull.SetScript(r, "OnEnter", function(self)
			A:VeilAchTip(self)
		end)
		CuratorOctoFull.SetScript(r, "OnLeave", function()
			GameTooltip:Hide()
		end)
		v.rows[i] = r
	end
	v.prev = S.Arrow(v, -1, 24)
	v.prev:SetPoint("BOTTOMLEFT", 16, 8)
	CuratorOctoFull.SetScript(v.prev, "OnClick", function()
		v.pageN = math.max(1, (v.pageN or 1) - 1)
		A:RefreshVeilAch(v)
	end)
	v.next = S.Arrow(v, 1, 24)
	v.next:SetPoint("BOTTOMRIGHT", -16, 8)
	CuratorOctoFull.SetScript(v.next, "OnClick", function()
		v.pageN = (v.pageN or 1) + 1
		A:RefreshVeilAch(v)
	end)
	v.pageText = VText(v, 11, VGREY, "CENTER")
	v.pageText:SetPoint("BOTTOM", 0, 14)
end

-- (a medal of a step: gold earned, its reward claimed or not; grey to earn)
local function AchMedal(m, has)
	m:SetBlendMode("BLEND")
	if has then
		m:SetVertexColor(1, 0.8, 0.28, 1)
	else
		m:SetVertexColor(0.3, 0.36, 0.45, 0.9)
	end
end

function A:RefreshVeilAch(v)
	local AC = ns.Achievements
	if not AC then
		return
	end
	AC:Build()
	local list = AC.VEIL or {}
	local earned = AC:Earned() or {}
	local sn = AC:Snapshot()
	v.cat = v.cat or "all"
	-- how far, all of them
	local got, pts, allPts = 0, 0, 0
	local closest, best = nil, -1
	local byCat = {}
	for _, a in ipairs(list) do
		local has = earned[a.id] ~= nil
		local c = AchCat(a)
		byCat[c] = byCat[c] or { 0, 0 }
		byCat[c][2] = byCat[c][2] + 1
		allPts = allPts + (a.pts or 0)
		if has then
			got = got + 1
			pts = pts + (a.pts or 0)
			byCat[c][1] = byCat[c][1] + 1
		elseif not a.secret and (not a.group or A.VeilAchEntries({ a }, earned)[1].a == a) then
			local val, goal = AchAt(AC, a, sn)
			if val > 0 and val / goal > best then
				closest, best = a, val / goal
			end
		end
	end
	byCat.all = { got, CuratorOctoFull.Length(list) }
	local share = CuratorOctoFull.Length(list) > 0 and got / CuratorOctoFull.Length(list) or 0
	v.bar:SetValue(share)
	v.barGlow:ClearAllPoints()
	v.barGlow:SetPoint("CENTER", v.bar, "LEFT", 330 * share, 0)
	CuratorOctoFull.SetShown(v.barGlow, share > 0 and share < 1)
	v.total:SetText(string.format(L["%d / %d earned  ·  %d points"], got, CuratorOctoFull.Length(list), pts))
	if closest then
		local val, goal = AchAt(AC, closest, sn)
		v.closest:SetText(string.format(L["The closest: %s (%s)"], AC:Name(closest), ns.Num(val) .. " / " .. ns.Num(goal)))
	else
		v.closest:SetText("")
	end
	local V = ns.Veil
	v.note:SetText((V and V.Soon and V:Soon()) and L["Earned from December 1, each with a case of the Winter Veil."]
		or L["Each achievement of the Winter Veil gives a case of the Winter Veil."])
	-- the rewards waiting
	local waiting = {}
	for _, a in ipairs(list) do
		if AC:Waiting(a) then
			waiting[CuratorOctoFull.Length(waiting) + 1] = a
		end
	end
	v.waiting = waiting
	CuratorOctoFull.SetShown(v.claim, CuratorOctoFull.Length(waiting) > 0)
	v.claim:SetText(L["Claim all"] .. string.format((" (%d)"), CuratorOctoFull.Length(waiting)))
	-- its families
	for _, b in ipairs(v.chips) do
		local c = byCat[b.cat] or { 0, 0 }
		local on = b.cat == v.cat
		CuratorOctoFull.SetShown(b.lit, on)
		b.lit:SetAlpha(0.22)
		CuratorOctoFull.ColorTexture(b.bg, on and 0.12 or 0.02, on and 0.2 or 0.05, on and 0.34 or 0.1, 0.85)
		b.label:SetTextColor(on and ACH_GOLD[1] or VFROST[1], on and ACH_GOLD[2] or VFROST[2], on and ACH_GOLD[3] or VFROST[3])
		local w = math.max(1, (b:GetWidth() or 114) - 8)
		b.fill:SetWidth(math.max(0.01, w * (c[2] > 0 and c[1] / c[2] or 0)))
		CuratorOctoFull.SetShown(b.fill, c[1] > 0)
	end
	-- its cards
	local entries = A.VeilAchEntries(list, earned, v.cat)
	local per = ACH_ROWS * ACH_COLS
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(entries) / per))
	v.pageN = math.min(math.max(1, v.pageN or 1), pages)
	for i, r in ipairs(v.rows) do
		local e = entries[(v.pageN - 1) * per + i]
		r.e, r.a = e, e and e.a
		CuratorOctoFull.SetShown(r, e ~= nil)
		if e then
			local a = e.a
			local has = earned[a.id] ~= nil
			local secret = a.secret and not has
			if secret then
				r.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
				r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
				r.icon:SetVertexColor(1, 1, 1)
			elseif type(a.icon) == "table" then
				ns.SetIcon(r.icon, a.icon)
			else
				r.icon:SetTexture(a.icon or VEIL_PRESENT)
				r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
				r.icon:SetVertexColor(1, 1, 1)
			end
			CuratorOctoFull.SetDesaturated(r.icon, not has)
			CuratorOctoFull.SetShown(r.check, has)
			CuratorOctoFull.SetShown(r.gold, has)
			r.ring:SetVertexColor(has and 1 or 0.55, has and 0.8 or 0.8, has and 0.35 or 1, has and 0.9 or 0.35)
			for _, t in ipairs(r.edge) do
				if has then
					CuratorOctoFull.ColorTexture(t, 1, 0.78, 0.3, 0.75)
				else
					CuratorOctoFull.ColorTexture(t, VICE[1], VICE[2], VICE[3], 0.45)
				end
			end
			CuratorOctoFull.ColorTexture(r.rim, has and 1 or 0.85, has and 0.85 or 0.95, has and 0.5 or 1, has and 0.6 or 0.35)
			r.name:SetText(secret and L["Secret achievement"] or AC:Name(a))
			r.name:SetTextColor(has and 1 or VFROST[1], has and 0.84 or VFROST[2], has and 0.3 or VFROST[3])
			r.desc:SetText(secret and (L[a.hint or ""] or "") or AC:Desc(a, sn))
			r.desc:SetTextColor(secret and VGREY[1] or 1, secret and VGREY[2] or 1, secret and VGREY[3] or 1)
			r.pts:SetText(string.format(L["%d points"], a.pts or 0))
			local wait = false
			for _, x in ipairs(e.tiers or { a }) do
				wait = wait or AC:Waiting(x)
			end
			r.waiting = wait
			CuratorOctoFull.SetShown(r.gift, wait)
			CuratorOctoFull.SetShown(r.giftGlow, wait)
			local val, goal = AchAt(AC, a, sn)
			-- (earned: its day where its bar was; else its bar, how far)
			CuratorOctoFull.SetShown(r.bar, not secret and not has)
			r.count:ClearAllPoints()
			if has then
				r.count:SetPoint("BOTTOMLEFT", 58, 7)
				local day = AchDate(earned[a.id])
				r.count:SetText(day and string.format(L["Earned on %s"], day) or L["Earned"])
				r.count:SetTextColor(0.62, 0.92, 0.52)
			else
				r.count:SetPoint("LEFT", r.bar, "RIGHT", 10, 0)
				r.bar:SetValue(val / goal)
				r.bar:SetStatusBarColor(VICE[1], VICE[2], VICE[3])
				r.count:SetText(secret and "" or (ns.Num(val) .. " / " .. ns.Num(goal)))
				r.count:SetTextColor(VGREY[1], VGREY[2], VGREY[3])
			end
			local tiers = e.tiers
			for k, m in ipairs(r.medals) do
				local x = tiers and tiers[CuratorOctoFull.Length(tiers) - CuratorOctoFull.Length(r.medals) + k]
				CuratorOctoFull.SetShown(m, x ~= nil)
				if x then
					AchMedal(m, earned[x.id] ~= nil)
				end
			end
		end
	end
	CuratorOctoFull.SetEnabled(v.prev, v.pageN > 1)
	CuratorOctoFull.SetEnabled(v.next, v.pageN < pages)
	CuratorOctoFull.SetShown(v.prev, pages > 1)
	CuratorOctoFull.SetShown(v.next, pages > 1)
	v.pageText:SetText(pages > 1 and string.format(("%d / %d"), v.pageN, pages) or "")
end

-- Its words: the steps of a family (each earned or not, claimed or not), what it gives, its day; what a click does.
function A:VeilAchTip(r)
	local AC = ns.Achievements
	local e = r.e
	if not (AC and e) then
		return
	end
	local earned = AC:Earned() or {}
	local sn = AC:Snapshot()
	local a = e.a
	local has = earned[a.id] ~= nil
	local secret = a.secret and not has
	GameTooltip:SetOwner(r, "ANCHOR_RIGHT")
	if e.group then
		GameTooltip:AddLine(L[e.group.title or ""] or AC:Name(a), 1, 0.84, 0.48)
		for _, x in ipairs(e.tiers) do
			local got = earned[x.id]
			local mark = got and (AC:Claimed(x) and "|cff8cf273" or "|cffffd040") or "|cff888888"
			GameTooltip:AddDoubleLine(mark .. AC:Name(x) .. "|r", string.format(L["%d points"], x.pts or 0), 1, 1, 1, 1, 0.82, 0.25)
		end
		GameTooltip:AddLine(AC:Desc(a, sn), 0.85, 0.85, 0.85, true)
	else
		GameTooltip:AddLine(secret and L["Secret achievement"] or AC:Name(a), has and 1 or 0.84, has and 0.84 or 0.95, has and 0.4 or 1)
		GameTooltip:AddLine(secret and (L[a.hint or ""] or "") or AC:Desc(a, sn), 0.85, 0.85, 0.85, true)
		GameTooltip:AddLine(string.format(L["%d points"], a.pts or 0), 1, 0.82, 0.25)
	end
	local case = AC.CaseOf and AC:CaseOf(a)
	if case then
		local def = ns.Crates and ns.Crates[case]
		GameTooltip:AddLine("+ " .. string.format(L["A case: %s"], L[(def and def.title) or "Test case"]), 1, 0.82, 0.25)
	end
	local day = has and AchDate(earned[a.id])
	if day then
		GameTooltip:AddLine(string.format(L["Earned on %s"], day), 0.6, 0.9, 0.5)
	end
	if r.waiting then
		if ns.Reroll and ns.Reroll:Blocks("achievements") then
			GameTooltip:AddLine(ns.Reroll:WhyNot("achievements"), 1, 0.62, 0.45, true)
		else
			GameTooltip:AddLine(L["Click to claim"], 0.4, 1, 0.4)
		end
	end
	GameTooltip:Show()
end

-- A click: its reward waiting, claimed here; else the achievement among all the others.
function A:VeilAchClick(r)
	local AC = ns.Achievements
	local e = r.e
	if not (AC and e) then
		return
	end
	if r.waiting then
		local list = {}
		for _, x in ipairs(e.tiers or { e.a }) do
			if AC:Waiting(x) then
				list[CuratorOctoFull.Length(list) + 1] = x
			end
		end
		self:VeilClaimAch(list, r)
		return
	end
	if A.ShowAchievement then
		A:ShowAchievement(e.a)
	end
end

-- Their rewards claimed (nil: all those of the Winter Veil waiting): their experience, their rubies, a case each; a
-- shower of gold where they were.
function A:VeilClaimAch(list, from)
	local AC = ns.Achievements
	local page = self.frame and self.frame.veil
	local v = page and page.ach
	if not (AC and v) then
		return 0
	end
	if ns.Reroll and ns.Reroll:Blocks("achievements") then
		ns.Reroll:SayNot("achievements")
		return 0
	end
	list = list or v.waiting or {}
	if CuratorOctoFull.Length(list) == 0 then
		return 0
	end
	local _, done = AC:Claim(list)
	if CuratorOctoFull.Length(done) == 0 then
		return 0
	end
	ns.Play(ns.SND.claim)
	VSound(VS.coins)
	local vx, vy = v:GetCenter()
	local rows = from and { from } or v.rows
	for _, r in ipairs(rows) do
		if r:IsShown() and (from or r.waiting) then
			local cx, cy = r.icon:GetCenter()
			if vx and cx then
				local k = (CuratorOctoFull.GetEffectiveScale(r) or 1) / (CuratorOctoFull.GetEffectiveScale(v) or 1)
				VFX.Landed(v.fx, cx * k - vx, cy * k - vy, 70, ACH_GOLD)
			end
		end
	end
	self:RefreshVeil()
	if self.PaintBadges then
		self:PaintBadges()
	end
	return CuratorOctoFull.Length(done)
end

-------------------------------------------------------------------------------
-- Its shop: its pages on the left; the things of a page, four by three, bought with a click and a second to confirm; the
-- gift prepared in five steps (its wrapping, its effects, its aura, what it holds, its friend), its parcel seen on the right
-------------------------------------------------------------------------------
local SHOP_COLS, SHOP_ROWS = 4, 3
local CARD_W, CARD_H = 124, 126
local STEPS = { { "wrap", "Wrapping" }, { "fx", "Effects" }, { "aura", "Aura" }, { "items", "Contents" }, { "send", "Send" } }
local ITEM_ROWS = 8

local function VPrice(n, size)
	local RB = ns.Rubies
	if (tonumber(n) or 0) <= 0 then
		return L["Free"]
	end
	return RB and RB.Text(n, size or 11) or ns.Num(n)
end

local function Line(it, extra)
	return L[it.name] .. (extra or "")
end

function A:BuildVeilShop(v)
	if v.built then
		return
	end
	v.built = true
	local page = self.frame.veil
	page.shop = v
	local V = ns.Veil
	v.cats = {}
	for i, key in ipairs(V.SHOP) do
		local i, key = i, key; local b = S.Button(v, L[V.SHOP_LABEL[key]], 172, 26)
		b:SetPoint("TOPLEFT", 14, -8 - (i - 1) * 31)
		b.key = key
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.page)
			page.shopCat = key
			v.pageN = 1
			A:RefreshVeilShop(v)
		end)
		b.lit = b:CreateTexture(nil, "OVERLAY")
		b.lit:SetTexture(MEDIA .. "Glow")
		b.lit:SetBlendMode("ADD")
		b.lit:SetVertexColor(0.55, 0.85, 1)
		b.lit:SetPoint("TOPLEFT", -10, 8)
		b.lit:SetPoint("BOTTOMRIGHT", 10, -8)
		v.cats[i] = b
	end
	-- (1.15.3, his words of November 23, 12 h 35: « il faut que ça soit un merveilleux marché de noel ») the stalls of the
	-- Christmas Market, under its page while it is open (Discovery.lua: V.STALLS)
	v.stalls = {}
	for i, key in ipairs(V.STALLS or {}) do
		local i, key = i, key; local b = S.Button(v, L[V.STALL_LABEL[key]], 150, 20)
		b.stall = key
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.click)
			page.shopStall = key
			v.pageN = 1
			A:RefreshVeilShop(v)
		end)
		b.lit = b:CreateTexture(nil, "OVERLAY")
		b.lit:SetTexture(MEDIA .. "Glow")
		b.lit:SetBlendMode("ADD")
		b.lit:SetVertexColor(1, 0.82, 0.4)
		b.lit:SetPoint("TOPLEFT", -8, 6)
		b.lit:SetPoint("BOTTOMRIGHT", 8, -6)
		b:Hide()
		v.stalls[i] = b
	end
	-- (the gift the goods go in: a click, its contents)
	v.toGift = S.Button(v, L["My gift"], 172, 22)
	CuratorOctoFull.SetScript(v.toGift, "OnClick", function()
		ns.Play(ns.SND.page)
		page.shopCat = "wrap"
		if v.gift then
			v.gift.step = "items"
		end
		A:RefreshVeilShop(v)
	end)
	v.toGift:Hide()
	v.note = VText(v, 10, VGREY)
	v.note:SetPoint("TOPLEFT", 16, -8 - CuratorOctoFull.Length(V.SHOP) * 31 - 6)
	v.note:SetWidth(170)
	v.note:SetJustifyV("TOP")
	CuratorOctoFull.SetWordWrap(v.note, true)
	-- the things of a page
	local grid = CreateFrame("Frame", nil, v)
	grid:SetPoint("TOPLEFT", 200, -6)
	CuratorOctoFull.SetSize(grid, SHOP_COLS * (CARD_W + 8), SHOP_ROWS * (CARD_H + 8))
	v.grid = grid
	v.cards = {}
	for i = 1, SHOP_COLS * SHOP_ROWS do
		local i = i; local col, row = CuratorOctoFull.Mod((i - 1) , SHOP_COLS), math.floor((i - 1) / SHOP_COLS)
		local c = VPanel(grid, CARD_W, CARD_H, 0.75)
		c:SetPoint("TOPLEFT", col * (CARD_W + 8), -row * (CARD_H + 8))
		c.glow = c:CreateTexture(nil, "BORDER")
		c.glow:SetTexture(MEDIA .. "Glow")
		c.glow:SetBlendMode("ADD")
		c.glow:SetVertexColor(0.55, 0.8, 1)
		CuratorOctoFull.SetSize(c.glow, 100, 80)
		c.glow:SetPoint("TOP", 0, -4)
		c.glow:SetAlpha(0.35)
		c.art = c:CreateTexture(nil, "ARTWORK")
		c.art:SetPoint("TOP", 0, -6)
		CuratorOctoFull.SetSize(c.art, 60, 60)
		c.name = VText(c, 10, VFROST, "CENTER")
		c.name:SetPoint("TOP", 0, -68)
		c.name:SetWidth(CARD_W - 8)
		c.name:SetHeight(24)
		c.name:SetJustifyV("TOP")
		CuratorOctoFull.SetWordWrap(c.name, true)
		c.price = VText(c, 11, { 1, 0.9, 0.7 }, "CENTER")
		c.price:SetPoint("TOP", 0, -92)
		c.own = VText(c, 9, { 0.6, 1, 0.6 }, "RIGHT")
		c.own:SetPoint("TOPRIGHT", -5, -5)
		c.buy = S.Button(c, L["Buy"], CARD_W - 16, 18)
		c.buy:SetPoint("BOTTOM", 0, 5)
		CuratorOctoFull.SetScript(c.buy, "OnClick", function(b)
			-- (1.15.3: a good of the Christmas Market goes in the gift; a thing of the shop is bought)
			if c.good then
				A:VeilMarketAdd(c, b)
			else
				A:VeilBuy(c, b)
			end
		end)
		c:EnableMouse(true)
		CuratorOctoFull.SetScript(c, "OnEnter", function(self)
			if self.good then
				A:VeilGoodTooltip(self, self.good)
			else
				A:VeilItemTooltip(self, self.it)
			end
		end)
		CuratorOctoFull.SetScript(c, "OnLeave", function(self)
			GameTooltip:Hide()
			if ns.PalletUI and ns.PalletUI.HidePreview then
				ns.PalletUI:HidePreview()
			end
		end)
		v.cards[i] = c
	end
	v.prev = S.Arrow(v, -1, 24)
	v.prev:SetPoint("BOTTOMLEFT", 200, 6)
	CuratorOctoFull.SetScript(v.prev, "OnClick", function()
		v.pageN = math.max(1, (v.pageN or 1) - 1)
		A:RefreshVeilShop(v)
	end)
	v.next = S.Arrow(v, 1, 24)
	v.next:SetPoint("BOTTOMLEFT", 200 + SHOP_COLS * (CARD_W + 8) - 30, 6)
	CuratorOctoFull.SetScript(v.next, "OnClick", function()
		v.pageN = (v.pageN or 1) + 1
		A:RefreshVeilShop(v)
	end)
	v.pageText = VText(v, 11, VGREY, "CENTER")
	v.pageText:SetPoint("BOTTOMLEFT", 200 + SHOP_COLS * (CARD_W + 8) / 2 - 20, 12)
	self:BuildVeilGift(v)
end

-- The things of a page of the shop.
function A:VeilShopList(cat)
	local V = ns.Veil
	if cat == "wrap" then
		return {}
	end
	return V.CATS[cat] or {}
end

-- (1.15.3) What each stall of the Christmas Market sells, said under it.
local STALL_NOTE = {
	booster = "The boosters of the albums you have unlocked (a booster of it won by playing).",
	golden = "The golden boosters of the zones you have unlocked: five cards, epic or better.",
	display = "The displays of the albums you have unlocked: sixteen boosters in their box.",
	case = "The cases of the editions out: a key of its edition opens each.",
	pallet = "The pallets of sixteen cases of each edition, tied with the ribbon of the Winter Veil.",
	key = "The keys of the editions on sale, one or five at a time.",
	buff = "Buffs for a time of play: experience, rubies, luck in the boosters and the cases.",
}
-- (a card of a good: only the object it shows)
local function CardObjs(c, want)
	for k, o in pairs(c.objs or {}) do
		CuratorOctoFull.SetShown(o, k == want)
	end
	CuratorOctoFull.SetShown(c.art, want == nil)
end

function A:RefreshVeilShop(v)
	local V = ns.Veil
	local page = self.frame.veil
	local cat = page.shopCat or "wrap"
	local market = cat == "market"
	local stall = page.shopStall or (V.STALLS and V.STALLS[1]) or "booster"
	-- (its pages on the left; 1.15.3, the stalls of the Christmas Market under its own while it is open)
	local y = -8
	for _, b in ipairs(v.cats) do
		b.lit:SetAlpha(b.key == cat and 0.55 or 0)
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", 14, y)
		y = y - 31
		if b.key == "market" then
			for _, s in ipairs(v.stalls or {}) do
				CuratorOctoFull.SetShown(s, market)
				if market then
					s:ClearAllPoints()
					s:SetPoint("TOPLEFT", 36, y + 2)
					s.lit:SetAlpha(s.stall == stall and 0.6 or 0)
					y = y - 23
				end
			end
			if market then
				y = y - 6
			end
		end
	end
	v.note:ClearAllPoints()
	v.note:SetPoint("TOPLEFT", 16, y - 6)
	local gift = cat == "wrap"
	CuratorOctoFull.SetShown(v.grid, not gift)
	CuratorOctoFull.SetShown(v.prev, not gift)
	CuratorOctoFull.SetShown(v.next, not gift)
	CuratorOctoFull.SetShown(v.pageText, not gift)
	CuratorOctoFull.SetShown(v.gift, gift)
	if v.marketEmpty then
		v.marketEmpty:Hide()
	end
	local notes = {
		wrap = "Prepare a gift in five steps, then send it to a friend: it waits under the tree of your friend and opens on December 25.",
		tree = "The trees of the game: a tree bought is put up at once; the Winter Veil Tree is yours.",
	}
	v.note:SetText(L[notes[cat] or ""])
	if market then
		v.note:SetText(L[STALL_NOTE[stall] or ""] .. "\n\n|cffffd27f" .. L["Everything here is bought only to be given: it goes in your gift, paid when the gift is sealed."] .. "|r\n\n|cffff9a70"
			.. L["Christmas prices: everything at half price (the buffs of rubies as they are)."] .. "|r")
	end
	-- (1.15.1, his words of November 18: nothing bought, no gift sent before it begins)
	if V.Soon and V:Soon() then
		v.note:SetText("|cffffd27f" .. L["The shop of the Winter Veil opens on December 1: until then, look at what it sells."] .. "|r")
	end
	-- (the gift its goods go in, at the foot of the stalls)
	if v.toGift then
		CuratorOctoFull.SetShown(v.toGift, market)
		v.toGift:ClearAllPoints()
		v.toGift:SetPoint("BOTTOMLEFT", 14, 8)
		local sp = page.spec
		v.toGift:SetText(string.format(L["My gift: %d / %d"], sp and V.Things(sp) or 0, V.MAX_ITEMS))
	end
	if gift then
		self:RefreshVeilGift(v.gift)
		return
	end
	if market then
		return self:RefreshVeilMarket(v, stall)
	end
	local list = self:VeilShopList(cat)
	local per = SHOP_COLS * SHOP_ROWS
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(list) / per))
	v.pageN = math.min(math.max(1, v.pageN or 1), pages)
	for i, c in ipairs(v.cards) do
		local it = list[(v.pageN - 1) * per + i]
		c.it, c.good = it, nil
		CuratorOctoFull.SetShown(c, it ~= nil)
		if it then
			CardObjs(c, nil)
			VArt(c.art, it)
			c.art:Show()
			CuratorOctoFull.SetSize(c.art, 64, 64)
			c.glow:SetVertexColor(0.55, 0.8, 1)
			-- (as it was made: the market lays its cards out a little otherwise, RefreshVeilMarket)
			c.name:ClearAllPoints()
			c.name:SetPoint("TOP", 0, -68)
			c.name:SetHeight(24)
			c.price:ClearAllPoints()
			c.price:SetPoint("TOP", 0, -92)
			c.name:SetTextColor(VFROST[1], VFROST[2], VFROST[3])
			if c.sale then
				c.sale:SetText("")
			end
			c.name:SetText(L[it.name])
			c.price:SetText(VPrice(it.price))
			local own = V:Owned(it.id)
			local ok, why = V:CanBuy(it.id, 1)
			c.own:SetText(own > 0 and L["Yours"] or "")
			local armed = VArmed(c.buy) and c.buy.id == it.id
			c.buy:SetText(armed and L["Confirm"] or ((why == "owned") and L["Yours"] or L["Buy"]))
			CuratorOctoFull.SetEnabled(c.buy, ok or false)
		end
	end
	CuratorOctoFull.SetEnabled(v.prev, v.pageN > 1)
	CuratorOctoFull.SetEnabled(v.next, v.pageN < pages)
	v.pageText:SetText(string.format(("%d / %d"), v.pageN, pages))
end

function A:VeilBuy(c, b)
	local V = ns.Veil
	local it = c.it
	if not it then
		return
	end
	if not (VArmed(b) and b.id == it.id) then
		b.armed, b.id = GetTime(), it.id
		ns.Play(ns.SND.click)
		self:RefreshVeil()
		return
	end
	b.armed = nil
	local ok, why = V:Buy(it.id, 1)
	if not ok then
		ns.Play(ns.SND.close)
		ns.Print("|cffff6060" .. self:VeilWhy(why) .. "|r")
	else
		ns.Play(ns.SND.coins)
		ns.Print(L["Winter Veil: %s bought, for %s."], L[it.name], VPrice(it.price, 12))
		if c.art and c:IsVisible() then
			local x = VFX.Host(c, 8)
			VFX.Burst(x, 14, function()
				local a = math.random() * 6.28
				return { tex = "Twinkle", c = { 0.8, 0.95, 1 }, x = 0, y = 30, vx = math.cos(a) * 90, vy = math.sin(a) * 90, drag = 2, life = 0.8, size = 10 }
			end)
		end
	end
	self:RefreshVeil()
end

-- Why it cannot be, in words.
function A:VeilWhy(why, w2)
	-- (his words of November 12, 10 h 43: on WoW Forever, a first name and a surname)
	if why == "friend" and ns.Veil and ns.Veil.Surnames() then
		return L["Write the first name and the surname of your friend."]
	end
	local t = {
		event = "The Winter Veil is over.", owned = "You have it already.", cond = "You may not have this one.",
		-- (1.15.1: before it begins)
		soon = "The Winter Veil begins on December 1.",
		rubies = "Not enough rubies.", closed = "Curator is closed.", guard = "Another addon changed your cards this session.",
		wrap = "Choose its wrapping.", fx = "Ten effects at most.", aura = "Three auras at most.", empty = "Put something in it.",
		many = "Five things at most.", thing = "One of its things cannot go any more.", friend = "Write the name of your friend.",
		-- (1.15.3, 13 h 44, his words: « on ne peut pas s'envoyer ses propres cadeaux, meme a ses reroll »)
		self = "A gift for yourself or one of your characters? Choose a friend.", early = "Not before December 25!", opened = "Opened already.",
		edited = "Your save was edited outside the game: no gift.", test = "Not in a collection of test.",
		arrived = "It is your friend's now: it can no longer be taken back.", gift = "This gift is not there any more.",
		-- (1.15.3: a good of the Christmas Market of an album its giver has not unlocked)
		locked = "Album locked: win one of its boosters by playing first.",
	}
	return L[t[why] or "It cannot be now."]
end

function A:VeilItemTooltip(owner, it)
	if not it then
		return
	end
	local V = ns.Veil
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	GameTooltip:AddLine(L[it.name], VFROST[1], VFROST[2], VFROST[3], true)
	if it.wrap then
		GameTooltip:AddLine(string.format(L["Wrapping: %s"], VPrice(it.price, 12)), 1, 0.82, 0.25)
	elseif it.cat == "fx" then
		GameTooltip:AddLine(string.format(L["An effect of its opening: %s"], VPrice(it.price, 12)), 1, 0.82, 0.25)
		GameTooltip:AddLine(L["The spell of the game, as the game draws it."], 0.7, 0.74, 0.8, true)
	elseif it.cat == "aura" then
		GameTooltip:AddLine(string.format(L["An aura of the parcel: %s"], VPrice(it.price, 12)), 1, 0.82, 0.25)
		GameTooltip:AddLine(L["The spell of the game, as the game draws it."], 0.7, 0.74, 0.8, true)
	else
		GameTooltip:AddLine(string.format(L["Price: %s"], VPrice(it.price, 12)), 1, 0.82, 0.25)
		if V:Owned(it.id) > 0 then
			GameTooltip:AddLine(L["Yours"], 0.4, 1, 0.4)
		end
		local RB = ns.Rubies
		if RB then
			GameTooltip:AddLine(string.format(L["Your rubies: %s"], RB.Purse(13)), 0.85, 0.85, 0.88)
		end
	end
	GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- (1.15.3, his words of November 23, 11 h 33: « dans la boutique de la voile d'hiver le fait de pouvoir acheter en cadeau
-- à donner uniquement des buffs! ») The buffs to give (Discovery.lua: V.BUFFS): their words, their colours, their tooltip
-------------------------------------------------------------------------------
-- (the colour of each kind: the experience blue, the rubies red, the luck green, the luck of both gold)
local BUFF_COLOR = { xp = { 0.55, 0.8, 1 }, ruby = { 1, 0.5, 0.5 }, pack = { 0.5, 1, 0.6 }, case = { 0.5, 1, 0.6 }, luck = { 1, 0.84, 0.3 } }

-- Its words: its bonus and its time of play (Gifts.lua: G:BoostLine).
function A.VeilBuffName(d)
	local G = ns.Gifts
	if not (d and G) then
		return "?"
	end
	return G:BoostLine(d.kind, d.p, d.sec)
end

function A.VeilBuffColor(d)
	return (d and BUFF_COLOR[d.kind]) or VWHITE
end

-- How many buffs a gift prepared holds.
function A.VeilBuffCount(sp)
	local n = 0
	for _, x in ipairs(sp and sp.items or {}) do
		if type(x) == "table" and x.k == "f" then
			n = n + 1
		end
	end
	return n
end

function A:VeilBuffTooltip(owner, d)
	local G = ns.Gifts
	if not (d and G) then
		return
	end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	local c = A.VeilBuffColor(d)
	GameTooltip:AddLine(L[G.BOOST_NAME[d.kind]], c[1], c[2], c[3])
	GameTooltip:AddLine(A.VeilBuffName(d), 1, 1, 1, true)
	if d.cap then
		GameTooltip:AddLine(string.format(L["Up to %s more rubies, then it is over."], VPrice(d.cap, 12)), 1, 0.6, 0.6, true)
	end
	-- (12 h 05: a buff of luck, on so many boosters or cases at most)
	if d.n and G.OPENS_MAX and G.OPENS_MAX[d.kind] then
		GameTooltip:AddLine(string.format(L[G.OPENS_MAX[d.kind]], d.n), 0.6, 1, 0.68, true)
	end
	-- (13 h 09, his words: never on the golden boosters)
	if d.kind == "pack" or d.kind == "luck" then
		GameTooltip:AddLine(L["Never on the golden boosters."], 0.85, 0.85, 0.88, true)
	end
	GameTooltip:AddLine(string.format(L["Price: %s"], VPrice(d.price, 12)), 1, 0.82, 0.25)
	-- (13 h 09: at half price, the buffs of rubies as they are)
	if d.base and d.base > d.price then
		GameTooltip:AddLine(string.format(L["Usual price: %s"], VPrice(d.base, 12)), 0.6, 0.6, 0.62)
	end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(L["Only to give: it goes in a gift for a friend, paid as the gift leaves."], 0.85, 0.85, 0.88, true)
	-- (13 h 09, his words: « Il faut que ca soit de trucs dans l'inventaire a activer comme un objet »)
	GameTooltip:AddLine(L["In the inventory of your friend once they open the gift (from December 25): they use it when they want, its time goes by only while they play."], 0.7, 0.74, 0.8, true)
	-- (1.15.6, his words of November 24, 22 h 07: « quand j'ai déjà un bonus il faut que le nouveau soit en file d'attente
	-- avant que l'autre s'expire », Gifts.lua: G:AddBoost)
	GameTooltip:AddLine(L["One buff at a time: the next waits its turn, whatever its kind."], 0.7, 0.74, 0.8, true)
	local RB = ns.Rubies
	if RB then
		GameTooltip:AddLine(string.format(L["Your rubies: %s"], RB.Purse(13)), 0.85, 0.85, 0.88)
	end
	GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- A gift prepared: its five steps, its parcel on the right
-------------------------------------------------------------------------------
local function Spec()
	local page = A.frame.veil
	if not page.spec then
		page.spec = { kind = "parcel", w = ns.Veil.WRAP0, fx = {}, au = {}, items = {}, r = 0, to = "" }
	end
	return page.spec
end
A.VeilSpec = Spec

local function Has(list, id)
	for i, x in ipairs(list) do
		if x == id then
			return i
		end
	end
	return nil
end

-- (1.15.0, his words of November 13, 0 h 45: « Peut etre rendre ça (les cadeaux) plus ergonomique et facile a
-- comprendre ? ») How many times a thing of the collection is in the gift already: a copy of a card, a card of a case
-- once at most; a booster, a display, a case, a golden booster as many times as there are of them.
local function InGift(sp, e)
	local s, n = e and e.src or {}, 0
	for _, x in ipairs(sp.items or {}) do
		if x.k == s.k and x.id == s.id and x.key == s.key and x.series == s.series and x.edition == s.edition and x.buff == s.buff
			and (x.cased and true or false) == (s.cased and true or false) then
			n = n + 1
		end
	end
	return n
end

-- The colours of the steps: the one open, one still to do, one done; the ticks of the game (ready, waiting).
local VGOLD, VTODO, VOK = { 1, 0.8, 0.3 }, { 1, 0.62, 0.25 }, { 0.62, 1, 0.62 }
local VTICK, VWAIT = "Interface\\RaidFrame\\ReadyCheck-Ready", "Interface\\RaidFrame\\ReadyCheck-Waiting"

-- Four lines around a frame, of a colour: shown together.
local function VLines(f, c, a, size, layer)
	local t = {}
	for _, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
		local x = f:CreateTexture(nil, layer or "OVERLAY")
		x:SetPoint(pt[1])
		x:SetPoint(pt[2])
		if pt[3] then
			x:SetHeight(size or 1)
		else
			x:SetWidth(size or 1)
		end
		CuratorOctoFull.ColorTexture(x, c[1], c[2], c[3], a or 1)
		t[CuratorOctoFull.Length(t) + 1] = x
	end
	return t
end

local function VLinesShown(t, on)
	for _, x in ipairs(t) do
		CuratorOctoFull.SetShown(x, on)
	end
end

local function VNow()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end

-- (1.15.0, his words of November 13, 1 h 20: « Cartes de caisses sont pas belles dans l'aperçu! ») The picture of a thing
-- of the collection, as the inventory draws it: the portrait of its creature (a card; a figure of a case, else the part of
-- its picture the tiles of its case show), the icon of its spell, of its set, of its weapon; the front of a booster (as the
-- booster bar shows it), a display; the medallion of the edition of a case (the middle of its lid). { file, coords,
-- display }.
local PACK_FRONT = { 30 / 256, 226 / 256, 110 / 512, 306 / 512 }
local CASE_MEDAL = { 0.369, 0.631, 0.125, 0.387 }
local function VThingPic(e)
	local it = e and e.it
	local k = (e and e.src and e.src.k) or (it and it.k)
	local MUI = ns.MarketUI
	if k == "g" then
		return { file = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01" }
	elseif k == "f" then
		-- (1.15.3: a buff to give, the icon of its kind as the bar of the boosters shows it)
		local d = ns.Veil and ns.Veil.BUFF[(e.src and e.src.buff) or (it and it.buff)]
		local G = ns.Gifts
		return { file = (d and G and G.BOOST_ICON[d.kind]) or VEIL_PRESENT }
	elseif not it then
		return { file = VEIL_PRESENT }
	elseif k == "c" then
		local card = e.card or (MUI and MUI.Card(it))
		return { display = card and card.display, file = MEDIA .. "Gem" .. ((card and card.rarity) or 1), coords = { 0, 1, 0, 1 } }
	elseif k == "w" then
		local CI, CC = ns.CrateItems, ns.CrateCard
		if it.weapon then
			local icon = CC and CC.WeaponIcon and CC.WeaponIcon({ id = it.weapon.item })
			return { file = icon or "Interface\\Icons\\INV_Misc_QuestionMark" }
		end
		local en = it.entry and MUI and MUI.Entry and MUI.Entry(it.edition, it.entry)
		if en and en.kind == "npc" then
			local art = CI and CI:Pic(en)
			return { display = en.display, file = art or "Interface\\Icons\\Spell_Holy_HolyBolt", coords = art and { CI.TileCoords(en.tile, 1, 1, false) } or nil }
		end
		local icon = en and CI and CI:Icon(en)
		return { file = icon or "Interface\\Icons\\INV_Misc_QuestionMark" }
	elseif k == "b" then
		local s = ns.SeriesByKey(it.series)
		if s and s.pack then
			return { file = MEDIA .. s.pack .. "Bottom", coords = PACK_FRONT }
		end
	elseif k == "d" then
		return { file = MEDIA .. "DisplayIcon", coords = { 0, 1, 0, 1 } }
	elseif k == "x" then
		local def = ns.Crates and ns.Crates[it.edition]
		local art = def and def.art and def.art.box
		if art then
			-- (1.15.1: the medallion of a lid of its own, Data/CrateWeapon.lua: art.lidMedal)
			return { file = MEDIA .. ns.CaseTexture(art .. "Top"), coords = def.art.lidMedal or CASE_MEDAL }
		end
		return { file = MEDIA .. "CaseIcon", coords = { 0, 1, 0, 1 } }
	end
	return { file = (MUI and MUI.Icon(it)) or VEIL_PRESENT }
end

local function VPaintPic(tex, pic)
	pic = pic or {}
	if pic.display and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, tex, pic.display) then
		tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		return
	end
	tex:SetTexture(pic.file or VEIL_PRESENT)
	local c = pic.coords or { 0.07, 0.93, 0.07, 0.93 }
	tex:SetTexCoord(c[1], c[2], c[3], c[4])
end

-- A step before or after the one open.
local function VStepGo(g, d)
	for i, st in ipairs(STEPS) do
		if st[1] == g.step and STEPS[i + d] then
			ns.Play(ns.SND.click)
			g.step = STEPS[i + d][1]
			A:RefreshVeilGift(g)
			return
		end
	end
end

-- (1.15.0, his words of November 13, 0 h 45) The gift in five steps, as a path over the whole of it: each its number in a
-- round (a tick once it holds what it should), its name, what it holds (or whether it may stay as it is), the one open in
-- gold, a click on any goes there; under them, in a sentence, what the step open is for. On the left the step open, its
-- way back and its way on at the bottom; on the right its parcel, and its summary: what it costs, line by line, then what
-- it still needs (a tick once it is there).
local GIFT_W, GIFT_SIDE, GIFT_TOP, GIFT_BODY_H = 340, 170, -92, 349
local SEG_W = 106

-- (1.15.3, his words of November 23, 14 h 02: « fait en sorte que créer son cadeau soit agréable et facile à faire ») The
-- friends one may mean as their name is typed: those given to before (the latest first), the players met with Curator (the
-- latest seen first), the guild, the friends of the game; never one of mine. Each { the name as it is written to them (on WoW
-- Forever, « First Surname »), where it comes from }; six at most, those whose name starts as it is typed first.
function A:VeilFriendSuggestions(typed)
	local V = ns.Veil
	local G = ns.Guild
	local fold = (G and G.Fold) or string.lower
	local want = fold((string.gsub(string.gsub(string.gsub(tostring(typed or ""), "^%s+", ""), "%s+$", ""), "%-", " ")))
	local seen, starts, inside = {}, {}, {}
	local function Add(name, from)
		if type(name) ~= "string" or name == "" then
			return
		end
		local full = (G and G.Full and G:Full(name)) or name
		local show = V.Show(full) or full
		local id = V.Friend(show)
		if not id or seen[fold(id)] or V:Mine(id) then
			return
		end
		seen[fold(id)] = true
		local f = fold(show)
		if want == "" or string.sub(f, 1, CuratorOctoFull.Length(want)) == want then
			starts[CuratorOctoFull.Length(starts) + 1] = { show, from }
		elseif string.find(f, want, 1, true) then
			inside[CuratorOctoFull.Length(inside) + 1] = { show, from }
		end
	end
	-- (given to before: the latest first)
	local sent = {}
	for _, g in pairs((V:Db() or {}).out or {}) do
		if type(g) == "table" and (g.got or g.to) then
			sent[CuratorOctoFull.Length(sent) + 1] = g
		end
	end
	table.sort(sent, function(a, b)
		return (tonumber(a.t) or 0) > (tonumber(b.t) or 0)
	end)
	for _, g in ipairs(sent) do
		Add(g.got or g.to, "sent")
	end
	-- (the players met with Curator: the latest seen first)
	local met = {}
	for name, m in pairs((ns.db and type(ns.db.guild) == "table") and ns.db.guild or {}) do
		met[CuratorOctoFull.Length(met) + 1] = { name, type(m) == "table" and tonumber(m.t) or 0 }
	end
	table.sort(met, function(a, b)
		return a[2] > b[2]
	end)
	for _, x in ipairs(met) do
		Add(x[1], "curator")
	end
	-- (the guild, the friends of the game)
	if IsInGuild and IsInGuild() and GetNumGuildMembers and GetGuildRosterInfo then
		local ok, n = pcall(GetNumGuildMembers)
		for i = 1, (ok and tonumber(n) or 0) do
			local okI, name = pcall(GetGuildRosterInfo, i)
			if okI then
				Add(name, "guild")
			end
		end
	end
	local FL = C_FriendList
	if FL and FL.GetNumFriends and FL.GetFriendInfoByIndex then
		local ok, n = pcall(FL.GetNumFriends)
		for i = 1, (ok and tonumber(n) or 0) do
			local okI, info = pcall(FL.GetFriendInfoByIndex, i)
			if okI and type(info) == "table" then
				Add(info.name, "friend")
			end
		end
	end
	local out = {}
	for _, list in ipairs({ starts, inside }) do
		for _, x in ipairs(list) do
			if CuratorOctoFull.Length(out) < 6 then
				out[CuratorOctoFull.Length(out) + 1] = x
			end
		end
	end
	return out
end

local VFROM = { sent = "Already gifted", curator = "Plays Curator", guild = "Guild", friend = "Friend" }

-- The friends one may mean, under the box of the name while it is written (none when the name typed is whole already).
function A:VeilShowSuggestions(sb)
	local sg = sb.sugg
	if not (sg and sb.to and sb.to.eb:HasFocus()) then
		if sg then
			sg:Hide()
		end
		return
	end
	local typed = sb.to:Text() or ""
	local list = self:VeilFriendSuggestions(typed)
	local G = ns.Guild
	local fold = (G and G.Fold) or string.lower
	if CuratorOctoFull.Length(list) == 1 and fold(list[1][1]) == fold((string.gsub(typed, "%-", " "))) then
		list = {}
	end
	for i, r in ipairs(sg.rows) do
		local x = list[i]
		r.who = x and x[1] or nil
		CuratorOctoFull.SetShown(r, x ~= nil)
		if x then
			r.name:SetText(x[1])
			r.from:SetText(L[VFROM[x[2]] or ""])
		end
	end
	sg:SetHeight(4 + CuratorOctoFull.Length(list) * 20)
	CuratorOctoFull.SetShown(sg, CuratorOctoFull.Length(list) > 0)
end

function A:BuildVeilGift(v)
	local V = ns.Veil
	local g = CreateFrame("Frame", nil, v)
	g:SetPoint("TOPLEFT", 200, -4)
	g:SetPoint("BOTTOMRIGHT", -10, 4)
	g:Hide()
	v.gift = g
	g.step = "wrap"
	local W = GIFT_W
	-- its steps, on a line
	g.track = g:CreateTexture(nil, "BACKGROUND")
	CuratorOctoFull.ColorTexture(g.track, VICE[1], VICE[2], VICE[3], 0.35)
	g.track:SetHeight(2)
	g.track:SetPoint("TOPLEFT", SEG_W / 2, -10)
	g.track:SetPoint("TOPRIGHT", g, "TOPLEFT", SEG_W * (CuratorOctoFull.Length(STEPS) - 0.5), -10)
	g.steps = {}
	for i, st in ipairs(STEPS) do
		local i, st = i, st; local b = CreateFrame("Button", nil, g)
		CuratorOctoFull.SetSize(b, SEG_W, 48)
		b:SetPoint("TOPLEFT", (i - 1) * SEG_W, 0)
		b.key = st[1]
		b.glow = b:CreateTexture(nil, "BACKGROUND")
		b.glow:SetTexture(MEDIA .. "Glow")
		b.glow:SetBlendMode("ADD")
		b.glow:SetVertexColor(1, 0.75, 0.3)
		CuratorOctoFull.SetSize(b.glow, 72, 72)
		b.glow:SetPoint("CENTER", b, "TOP", 0, -11)
		b.disc = b:CreateTexture(nil, "ARTWORK")
		b.disc:SetTexture(MEDIA .. "CircleMask")
		CuratorOctoFull.SetSize(b.disc, 21, 21)
		b.disc:SetPoint("CENTER", b, "TOP", 0, -11)
		b.ring = b:CreateTexture(nil, "OVERLAY")
		b.ring:SetTexture(MEDIA .. "IconRing")
		CuratorOctoFull.SetSize(b.ring, 29, 29)
		b.ring:SetPoint("CENTER", b.disc, "CENTER")
		b.tick = b:CreateTexture(nil, "OVERLAY")
		b.tick:SetTexture(VTICK)
		CuratorOctoFull.SetSize(b.tick, 16, 16)
		b.tick:SetPoint("CENTER", b.disc, "CENTER")
		b.num = VText(b, 11, VWHITE, "CENTER")
		b.num:SetPoint("CENTER", b.disc, "CENTER", 0, 0)
		b.num:SetText(tostring(i))
		b.label = VText(b, 11, VFROST, "CENTER")
		b.label:SetPoint("TOP", 0, -24)
		b.label:SetWidth(SEG_W - 4)
		CuratorOctoFull.SetWordWrap(b.label, false)
		b.label:SetText(L[st[2]])
		b.sub = VText(b, 9, VGREY, "CENTER")
		b.sub:SetPoint("TOP", 0, -38)
		b.sub:SetWidth(SEG_W - 6)
		CuratorOctoFull.SetWordWrap(b.sub, false)
		b.hl = b:CreateTexture(nil, "HIGHLIGHT")
		b.hl:SetTexture(MEDIA .. "Glow")
		b.hl:SetBlendMode("ADD")
		b.hl:SetVertexColor(0.55, 0.85, 1)
		CuratorOctoFull.SetSize(b.hl, 54, 54)
		b.hl:SetPoint("CENTER", b.disc, "CENTER")
		b.hl:SetAlpha(0.4)
		CuratorOctoFull.SetScript(b, "OnClick", function()
			if g.step ~= st[1] then
				ns.Play(ns.SND.click)
				g.step = st[1]
				A:RefreshVeilGift(g)
			end
		end)
		g.steps[i] = b
	end
	-- what the step open is for, in a sentence
	g.help = VText(g, 10, VFROST)
	g.help:SetPoint("TOPLEFT", 0, -54)
	g.help:SetWidth(W)
	g.help:SetJustifyV("TOP")
	CuratorOctoFull.SetWordWrap(g.help, true)
	g.help:SetSpacing(2)
	-- (two lines at most: the step under it)
	if g.help.SetMaxLines then
		CuratorOctoFull.SetMaxLines(g.help, 2)
	end
	-- its parcel, on the right: its wrapping, its auras; its effects tried there
	local pv = VPanel(g, GIFT_SIDE, 190, 0.85)
	pv:SetPoint("TOPRIGHT", 0, -54)
	g.preview = pv
	pv.scene = CreateFrame("Frame", nil, pv)
	pv.scene:SetPoint("TOPLEFT", 4, -4)
	pv.scene:SetPoint("BOTTOMRIGHT", -4, 40)
	CuratorOctoFull.SetClipsChildren(pv.scene, true)
	pv.art = pv.scene:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(pv.art, 118, 118)
	pv.art:SetPoint("CENTER", 0, -6)
	pv.shadow = pv.scene:CreateTexture(nil, "BORDER")
	pv.shadow:SetTexture(MEDIA .. "Shadow")
	CuratorOctoFull.SetSize(pv.shadow, 130, 30)
	pv.shadow:SetPoint("CENTER", 0, -62)
	pv.fx = VFX.Host(pv.scene, 4)
	pv.name = VText(pv, 10, VFROST, "CENTER")
	pv.name:SetPoint("BOTTOM", 0, 22)
	pv.name:SetWidth(160)
	CuratorOctoFull.SetWordWrap(pv.name, false)
	pv.try = S.Button(pv, L["Try its effects"], 150, 18)
	pv.try:SetPoint("BOTTOM", 0, 3)
	CuratorOctoFull.SetScript(pv.try, "OnClick", function()
		A:VeilPlayOpen(pv.fx, Spec().fx, 0.45)
	end)
	-- its summary: what it costs, line by line, its total; then what it holds, its friend, its letter
	g.sum = VPanel(g, GIFT_SIDE, 213, 0.85)
	g.sum:SetPoint("TOPRIGHT", pv, "BOTTOMRIGHT", 0, -8)
	g.sumHead = VText(g.sum, 11, VFROST)
	g.sumHead:SetPoint("TOPLEFT", 8, -7)
	g.sumHead:SetText(L["Summary"])
	g.bill = {}
	-- (1.15.3: a line for its buffs, the fifth)
	for i = 1, 5 do
		local y = -25 - (i - 1) * 15
		local l = VText(g.sum, 10, VWHITE)
		l:SetPoint("TOPLEFT", 8, y)
		l:SetWidth(GIFT_SIDE - 66)
		CuratorOctoFull.SetWordWrap(l, false)
		local r = VText(g.sum, 10, { 1, 0.9, 0.7 }, "RIGHT")
		r:SetPoint("TOPRIGHT", -8, y)
		g.bill[i] = { l = l, r = r }
	end
	g.rule = g.sum:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.ColorTexture(g.rule, VICE[1], VICE[2], VICE[3], 0.45)
	g.rule:SetHeight(1)
	g.rule:SetPoint("TOPLEFT", 8, -102)
	g.rule:SetPoint("TOPRIGHT", -8, -102)
	g.totalLabel = VText(g.sum, 12, VWHITE)
	g.totalLabel:SetPoint("TOPLEFT", 8, -108)
	g.totalLabel:SetText(L["Total"])
	g.total = VText(g.sum, 12, { 1, 0.9, 0.7 }, "RIGHT")
	g.total:SetPoint("TOPRIGHT", -8, -108)
	g.sumText = VText(g.sum, 10, VWHITE)
	g.sumText:SetPoint("TOPLEFT", 8, -132)
	g.sumText:SetWidth(GIFT_SIDE - 14)
	g.sumText:SetJustifyV("TOP")
	CuratorOctoFull.SetWordWrap(g.sumText, true)
	g.sumText:SetSpacing(5)
	g.alert = VText(g.sum, 9, { 1, 0.45, 0.45 })
	g.alert:SetPoint("BOTTOMLEFT", 8, 7)
	g.alert:SetWidth(GIFT_SIDE - 16)
	CuratorOctoFull.SetWordWrap(g.alert, true)
	-- the steps: each its frame on the left
	g.body = {}
	for _, st in ipairs(STEPS) do
		local b = CreateFrame("Frame", nil, g)
		b:SetPoint("TOPLEFT", 0, GIFT_TOP)
		CuratorOctoFull.SetSize(b, W, GIFT_BODY_H)
		b:Hide()
		g.body[st[1]] = b
	end
	-- 1. its wrapping: a parcel of the Winter Veil or a chest of the game, then which one (each its whole price; the one
	-- chosen framed in gold, ticked)
	local wb = g.body.wrap
	wb.kinds = {}
	for i, kind in ipairs(V.WRAP_KINDS) do
		local i, kind = i, kind; local k = S.Button(wb, L[V.WRAPS[kind].label], 166, 22)
		k:SetPoint("TOPLEFT", (i - 1) * 174, 0)
		k.kind = kind
		CuratorOctoFull.SetScript(k, "OnClick", function()
			local sp = Spec()
			if sp.kind ~= kind then
				ns.Play(ns.SND.click)
				sp.kind = kind
				sp.w = V.CATS[kind][1].id
				A:RefreshVeilGift(g)
			end
		end)
		k.lit = k:CreateTexture(nil, "OVERLAY")
		k.lit:SetTexture(MEDIA .. "Glow")
		k.lit:SetBlendMode("ADD")
		k.lit:SetVertexColor(1, 0.85, 0.5)
		k.lit:SetPoint("TOPLEFT", -8, 6)
		k.lit:SetPoint("BOTTOMRIGHT", 8, -6)
		wb.kinds[i] = k
	end
	wb.cells = {}
	local most = 0
	for _, kind in ipairs(V.WRAP_KINDS) do
		most = math.max(most, CuratorOctoFull.Length(V.CATS[kind]))
	end
	local CW, CH = 80, 108
	for i = 1, most do
		local i = i; local col, row = CuratorOctoFull.Mod((i - 1) , 4), math.floor((i - 1) / 4)
		local c = CreateFrame("Button", nil, wb)
		CuratorOctoFull.SetSize(c, CW, CH)
		c:SetPoint("TOPLEFT", col * (CW + 6), -30 - row * (CH + 6))
		-- (its scene in 3D, at its top: the end of this file)
		c.sceneH = 66
		c.bg = c:CreateTexture(nil, "BACKGROUND")
		c.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(c.bg, 0.03, 0.07, 0.14, 0.75)
		c.lit = c:CreateTexture(nil, "BORDER")
		c.lit:SetTexture(MEDIA .. "Glow")
		c.lit:SetBlendMode("ADD")
		c.lit:SetVertexColor(1, 0.85, 0.5)
		c.lit:SetPoint("TOPLEFT", -8, 8)
		c.lit:SetPoint("BOTTOMRIGHT", 8, -8)
		c.hl = c:CreateTexture(nil, "HIGHLIGHT")
		c.hl:SetAllPoints()
		CuratorOctoFull.ColorTexture(c.hl, VICE[1], VICE[2], VICE[3], 0.12)
		c.art = c:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(c.art, 60, 60)
		c.art:SetPoint("TOP", 0, -4)
		-- (its frame, its tick, its words over its scene)
		c.over = CreateFrame("Frame", nil, c)
		c.over:SetAllPoints()
		c.over:SetFrameLevel(c:GetFrameLevel() + 6)
		c.edge = VLines(c.over, VGOLD, 1, 2)
		c.tick = c.over:CreateTexture(nil, "OVERLAY")
		c.tick:SetTexture(VTICK)
		CuratorOctoFull.SetSize(c.tick, 18, 18)
		c.tick:SetPoint("TOPRIGHT", -3, -3)
		c.price = VText(c.over, 10, { 1, 0.9, 0.7 }, "CENTER")
		c.price:SetPoint("TOP", 0, -71)
		c.name = VText(c.over, 9, VFROST, "CENTER")
		c.name:SetPoint("TOP", 0, -85)
		c.name:SetWidth(CW - 4)
		c.name:SetHeight(22)
		c.name:SetJustifyV("TOP")
		CuratorOctoFull.SetWordWrap(c.name, true)
		CuratorOctoFull.SetScript(c, "OnClick", function(self)
			if self.it and Spec().w ~= self.it.id then
				ns.Play(ns.SND.click)
				Spec().w = self.it.id
				A:RefreshVeilGift(g)
			end
		end)
		CuratorOctoFull.SetScript(c, "OnEnter", function(self)
			A:VeilItemTooltip(self, self.it)
		end)
		CuratorOctoFull.SetScript(c, "OnLeave", function()
			GameTooltip:Hide()
		end)
		wb.cells[i] = c
	end
	-- 2. and 3. its effects, its auras: a line each, a click ticks it or not (an effect ticked plays on its parcel); all
	-- taken off at once
	for _, key in ipairs({ "fx", "aura" }) do
		local _, key = _, key; local b = g.body[key]
		b.head = VText(b, 11, VFROST)
		b.head:SetPoint("TOPLEFT", 0, -4)
		b.head:SetWidth(W - 112)
		b.clear = S.Button(b, L["Remove all"], 106, 20)
		b.clear:SetPoint("TOPLEFT", W - 106, 0)
		CuratorOctoFull.SetScript(b.clear, "OnClick", function()
			local sp = Spec()
			local list = key == "fx" and sp.fx or sp.au
			for i = CuratorOctoFull.Length(list), 1, -1 do
				list[i] = nil
			end
			ns.Play(ns.SND.click)
			A:RefreshVeilGift(g)
		end)
		b.rows = {}
		local n = key == "fx" and CuratorOctoFull.Length(V.FX) or CuratorOctoFull.Length(V.AURAS)
		local per = math.ceil(n / 2)
		for i = 1, n do
			local i = i; local col, row = math.floor((i - 1) / per), CuratorOctoFull.Mod((i - 1) , per)
			local r = CreateFrame("Button", nil, b)
			CuratorOctoFull.SetSize(r, 168, 23)
			r:SetPoint("TOPLEFT", col * 172, -26 - row * 25)
			r.bg = r:CreateTexture(nil, "BACKGROUND")
			r.bg:SetAllPoints()
			r.hl = r:CreateTexture(nil, "HIGHLIGHT")
			r.hl:SetAllPoints()
			CuratorOctoFull.ColorTexture(r.hl, VICE[1], VICE[2], VICE[3], 0.14)
			r.bar = r:CreateTexture(nil, "BORDER")
			r.bar:SetPoint("TOPLEFT")
			r.bar:SetPoint("BOTTOMLEFT")
			r.bar:SetWidth(3)
			CuratorOctoFull.ColorTexture(r.bar, VGOLD[1], VGOLD[2], VGOLD[3], 1)
			r.box = r:CreateTexture(nil, "ARTWORK")
			CuratorOctoFull.SetSize(r.box, 17, 17)
			r.box:SetPoint("LEFT", 5, 0)
			r.box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
			r.tick = r:CreateTexture(nil, "OVERLAY")
			CuratorOctoFull.SetSize(r.tick, 19, 19)
			r.tick:SetPoint("CENTER", r.box, "CENTER")
			r.tick:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
			r.icon = r:CreateTexture(nil, "ARTWORK")
			CuratorOctoFull.SetSize(r.icon, 18, 18)
			r.icon:SetPoint("LEFT", r.box, "RIGHT", 3, 0)
			r.name = VText(r, 10, VWHITE)
			r.name:SetPoint("LEFT", r.icon, "RIGHT", 4, 0)
			r.nameW = 168 - 5 - 17 - 3 - 18 - 4 - 3
			r.name:SetWidth(r.nameW)
			CuratorOctoFull.SetWordWrap(r.name, false)
			r.id = (key == "fx" and "x" or "a") .. i
			CuratorOctoFull.SetScript(r, "OnClick", function(self)
				A:VeilToggleFx(g, key, self.id)
			end)
			CuratorOctoFull.SetScript(r, "OnEnter", function(self)
				A:VeilItemTooltip(self, V.Item(self.id))
			end)
			CuratorOctoFull.SetScript(r, "OnLeave", function()
				GameTooltip:Hide()
			end)
			b.rows[i] = r
		end
	end
	-- 4. what it holds: its five places (a click takes a thing out), the rubies given; under them the things of the
	-- collection (their kinds, a search), a click puts one in
	local ib = g.body.items
	ib.head = VText(ib, 11, VFROST)
	ib.head:SetPoint("TOPLEFT", 0, 0)
	ib.head:SetWidth(W)
	ib.slots = {}
	for i = 1, V.MAX_ITEMS do
		local i = i; local s = CreateFrame("Button", nil, ib)
		CuratorOctoFull.SetSize(s, 64, 54)
		s:SetPoint("TOPLEFT", (i - 1) * 69, -16)
		s.bg = s:CreateTexture(nil, "BACKGROUND")
		s.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(s.bg, 0.02, 0.05, 0.1, 0.8)
		s.edge = VLines(s, VICE, 0.4, 1, "BORDER")
		s.hl = s:CreateTexture(nil, "HIGHLIGHT")
		s.hl:SetAllPoints()
		CuratorOctoFull.ColorTexture(s.hl, VBERRY[1], VBERRY[2], VBERRY[3], 0.2)
		s.ghost = s:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(s.ghost, 24, 24)
		s.ghost:SetPoint("CENTER", 0, 0)
		s.ghost:SetTexture(VEIL_PRESENT)
		s.ghost:SetTexCoord(0.07, 0.93, 0.07, 0.93)
		CuratorOctoFull.SetDesaturated(s.ghost, true)
		s.ghost:SetAlpha(0.18)
		s.icon = s:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(s.icon, 28, 28)
		s.icon:SetPoint("TOP", 0, -4)
		s.name = VText(s, 8, { 1, 0.92, 0.75 }, "CENTER")
		s.name:SetPoint("TOP", 0, -34)
		s.name:SetWidth(60)
		s.name:SetHeight(18)
		s.name:SetJustifyV("TOP")
		CuratorOctoFull.SetWordWrap(s.name, true)
		s.x = VText(s, 10, VBERRY, "CENTER", "OUTLINE")
		s.x:SetPoint("TOPRIGHT", -3, -1)
		s.x:SetText("x")
		CuratorOctoFull.SetScript(s, "OnClick", function(self)
			if self.i then
				A:VeilTakeThing(g, self.i)
			end
		end)
		CuratorOctoFull.SetScript(s, "OnEnter", function(self)
			if self.i then
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine(self.full or "?", 1, 0.92, 0.75, true)
				GameTooltip:AddLine(L["Click: take it out of the gift"], 0.7, 0.74, 0.8, true)
				GameTooltip:Show()
			end
		end)
		CuratorOctoFull.SetScript(s, "OnLeave", function()
			GameTooltip:Hide()
		end)
		ib.slots[i] = s
	end
	ib.rubyLabel = VText(ib, 10, VWHITE)
	ib.rubyLabel:SetPoint("TOPLEFT", 0, -80)
	ib.rubyLabel:SetText(L["Rubies to give:"])
	local EditBox = ns.MarketUI and ns.MarketUI.EditBox
	if EditBox then
		-- (the rubies given as they are typed)
		ib.ruby = EditBox(ib, 100, true, 8, "0", function(box, user)
			if user then
				Spec().r = math.max(0, math.floor(box:Get() or 0))
				A:RefreshVeilGift(g, true)
			end
		end)
		ib.ruby:SetPoint("LEFT", ib.rubyLabel, "RIGHT", 8, 0)
	end
	ib.addRuby = S.Button(ib, L["Put in"], 60, 20)
	ib.addRuby:SetPoint("LEFT", ib.ruby or ib.rubyLabel, "RIGHT", ib.ruby and 4 or 8, 0)
	CuratorOctoFull.SetScript(ib.addRuby, "OnClick", function()
		local n = ib.ruby and ib.ruby:Get() or 0
		local sp = Spec()
		sp.r = math.max(0, math.floor(n or 0))
		ns.Play(ns.SND.click)
		if ib.ruby and ib.ruby.eb then
			ib.ruby.eb:ClearFocus()
		end
		A:RefreshVeilGift(g)
	end)
	ib.rule = ib:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.ColorTexture(ib.rule, VICE[1], VICE[2], VICE[3], 0.3)
	ib.rule:SetHeight(1)
	ib.rule:SetPoint("TOPLEFT", 0, -104)
	ib.rule:SetPoint("TOPRIGHT", ib, "TOPLEFT", W, -104)
	ib.fromHead = VText(ib, 11, VFROST)
	ib.fromHead:SetPoint("TOPLEFT", 0, -114)
	ib.fromHead:SetWidth(W - 140)
	CuratorOctoFull.SetWordWrap(ib.fromHead, false)
	ib.fromHead:SetText(L["From your collection:"])
	if EditBox then
		ib.search = EditBox(ib, 130, false, 30, L["Search"], function()
			ib.pageN = 1
			A:RefreshVeilGift(g)
		end)
		ib.search:SetPoint("TOPLEFT", W - 130, -109)
	end
	-- (1.15.0, his words of November 13, 1 h 20: « Je ne trouve aucun booster ni de caisse ») its kinds as the Bourse names
	-- them: the copies of the cards, the cards of the cases, the boosters (the golden ones and the displays with them), the
	-- cases; each as wide as its word, the row filled
	ib.kinds = {}
	-- (1.15.3, his words of November 23, 11 h 33: buffs bought only to be given, Discovery.lua: V.BUFFS)
	local KINDS = { { "c", "Cards" }, { "w", "Cards of the cases" }, { "b", "Boosters" }, { "x", "Cases" }, { "f", "Buffs" } }
	local widths, sum = {}, 0
	for i, k in ipairs(KINDS) do
		local i, k = i, k; local b = S.Button(ib, L[k[2]], 60, 18)
		widths[i] = S.Width(b:GetFontString(), 40) + 22
		sum = sum + widths[i]
		b.kind = k[1]
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.click)
			ib.kind = k[1]
			ib.pageN = 1
			A:RefreshVeilGift(g)
		end)
		b.lit = b:CreateTexture(nil, "OVERLAY")
		b.lit:SetTexture(MEDIA .. "Glow")
		b.lit:SetBlendMode("ADD")
		b.lit:SetVertexColor(0.55, 0.85, 1)
		b.lit:SetPoint("TOPLEFT", -6, 5)
		b.lit:SetPoint("BOTTOMRIGHT", 6, -5)
		ib.kinds[i] = b
	end
	local room = W - (CuratorOctoFull.Length(KINDS) - 1) * 4
	local kx = 0
	for i, b in ipairs(ib.kinds) do
		local kw = math.floor(sum > room and widths[i] * room / sum or widths[i] + (room - sum) / CuratorOctoFull.Length(KINDS))
		b:SetWidth(kw)
		b:SetPoint("TOPLEFT", kx, -136)
		kx = kx + kw + 4
		if sum > room then
			S.Fit(b:GetFontString(), L[KINDS[i][2]], kw - 10, 12, 8)
		end
	end
	ib.rows = {}
	for i = 1, ITEM_ROWS do
		local i = i; local r = CreateFrame("Button", nil, ib)
		CuratorOctoFull.SetSize(r, W, 20)
		r:SetPoint("TOPLEFT", 0, -158 - (i - 1) * 21)
		r.bg = r:CreateTexture(nil, "BACKGROUND")
		r.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(r.bg, 0.03, 0.07, 0.14, CuratorOctoFull.Mod(i , 2) == 0 and 0.55 or 0.35)
		r.hl = r:CreateTexture(nil, "HIGHLIGHT")
		r.hl:SetAllPoints()
		CuratorOctoFull.ColorTexture(r.hl, VICE[1], VICE[2], VICE[3], 0.16)
		r.icon = r:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(r.icon, 18, 18)
		r.icon:SetPoint("LEFT", 2, 0)
		r.name = VText(r, 10, VWHITE)
		r.name:SetPoint("LEFT", 24, 0)
		r.name:SetWidth(W - 100)
		CuratorOctoFull.SetWordWrap(r.name, false)
		r.add = VText(r, 10, VOK, "RIGHT")
		r.add:SetPoint("RIGHT", -6, 0)
		CuratorOctoFull.SetScript(r, "OnClick", function(self)
			A:VeilAddThing(g, self.e)
		end)
		CuratorOctoFull.SetScript(r, "OnEnter", function(self)
			A:VeilThingTooltip(self, self.e)
		end)
		CuratorOctoFull.SetScript(r, "OnLeave", function()
			GameTooltip:Hide()
		end)
		ib.rows[i] = r
	end
	-- (nothing of the kind; those of the kind that came lately and wait)
	ib.empty = VText(ib, 10, VGREY, "CENTER")
	ib.empty:SetPoint("TOP", ib, "TOPLEFT", W / 2, -172)
	ib.empty:SetWidth(W - 20)
	CuratorOctoFull.SetWordWrap(ib.empty, true)
	local below = -158 - ITEM_ROWS * 21 - 2
	ib.prev = S.Arrow(ib, -1, 20)
	ib.prev:SetPoint("TOPLEFT", 0, below)
	CuratorOctoFull.SetScript(ib.prev, "OnClick", function()
		ib.pageN = math.max(1, (ib.pageN or 1) - 1)
		A:RefreshVeilGift(g)
	end)
	ib.next = S.Arrow(ib, 1, 20)
	ib.next:SetPoint("TOPLEFT", 60, below)
	CuratorOctoFull.SetScript(ib.next, "OnClick", function()
		ib.pageN = (ib.pageN or 1) + 1
		A:RefreshVeilGift(g)
	end)
	ib.pageText = VText(ib, 10, VGREY)
	ib.pageText:SetPoint("LEFT", ib.prev, "RIGHT", 4, 0)
	ib.wait = VText(ib, 9, VTODO, "RIGHT")
	ib.wait:SetPoint("TOPRIGHT", ib, "TOPLEFT", W, below + 1)
	ib.wait:SetWidth(W - 96)
	ib.wait:SetJustifyV("TOP")
	CuratorOctoFull.SetWordWrap(ib.wait, true)
	-- 5. its friend, its letter, its seal
	local sb = g.body.send
	sb.head = VText(sb, 11, VFROST)
	sb.head:SetPoint("TOPLEFT", 0, 0)
	sb.head:SetWidth(W)
	sb.head:SetText(L["The name of your friend (and its realm after a dash, when it plays on another one):"])
	CuratorOctoFull.SetWordWrap(sb.head, true)
	if EditBox then
		sb.to = EditBox(sb, 220, false, V.NAME_MAX, L["Name or Name-Realm"], function(box)
			local text = box:Text() or ""
			Spec().to = text
			A:RefreshVeilGift(g, true)
			-- (1.15.0, his words of November 13: the gift goes in the game; a moment after the last letter, its friend asked
			-- whether he is online with Curator: Discovery.lua, V:Online)
			ns.Delay(1.2, function()
				if (Spec().to or "") == text and V.Friend(text) then
					V:Online(text, true)
					A:RefreshVeilGift(g, true)
					ns.Delay(4.5, function()
						A:RefreshVeilGift(g, true)
					end, A)
				end
			end, A)
		end)
		sb.to:SetPoint("TOPLEFT", 0, -30)
	end
	sb.online = VText(sb, 10, VGREY)
	sb.online:SetPoint("LEFT", sb.to or sb.head, "RIGHT", 10, 0)
	sb.online:SetWidth(W - 232)
	CuratorOctoFull.SetWordWrap(sb.online, true)
	-- (1.15.3, his words of November 23, 14 h 02: « fait en sorte que créer son cadeau soit agréable et facile à faire ») Under
	-- its name, as it is typed (or as soon as one clicks in it): the friends one may mean, a click writes the name whole
	-- (A:VeilFriendSuggestions)
	if sb.to then
		local sg = CreateFrame("Frame", nil, sb)
		sg:SetPoint("TOPLEFT", sb.to, "BOTTOMLEFT", 0, -2)
		CuratorOctoFull.SetSize(sg, 300, 10)
		sg:SetFrameLevel(sb:GetFrameLevel() + 30)
		sg.bg = sg:CreateTexture(nil, "BACKGROUND")
		sg.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(sg.bg, 0.02, 0.05, 0.1, 0.96)
		sg.edge = VLines(sg, VICE, 0.6)
		sg.rows = {}
		for i = 1, 6 do
			local i = i; local r = CreateFrame("Button", nil, sg)
			CuratorOctoFull.SetSize(r, 296, 20)
			r:SetPoint("TOPLEFT", 2, -2 - (i - 1) * 20)
			r.hl = r:CreateTexture(nil, "HIGHLIGHT")
			r.hl:SetAllPoints()
			CuratorOctoFull.ColorTexture(r.hl, 0.55, 0.82, 1, 0.18)
			r.name = VText(r, 11, VWHITE)
			r.name:SetPoint("LEFT", 8, 0)
			r.name:SetWidth(190)
			CuratorOctoFull.SetWordWrap(r.name, false)
			r.from = VText(r, 9, VGREY, "RIGHT")
			r.from:SetPoint("RIGHT", -8, 0)
			CuratorOctoFull.SetScript(r, "OnClick", function(self)
				if self.who then
					ns.Play(ns.SND.click)
					sb.to:Set(self.who)
					Spec().to = self.who
					sb.to.eb:ClearFocus()
					sg:Hide()
					A:RefreshVeilGift(g, true)
					V:Online(self.who, true)
					ns.Delay(4.5, function()
						A:RefreshVeilGift(g, true)
					end, A)
				end
			end)
			sg.rows[i] = r
		end
		sg:Hide()
		sb.sugg = sg
		local function Suggest()
			A:VeilShowSuggestions(sb)
		end
		CuratorOctoFull.HookScript(sb.to.eb, "OnEditFocusGained", Suggest)
		CuratorOctoFull.HookScript(sb.to.eb, "OnTextChanged", Suggest)
		CuratorOctoFull.HookScript(sb.to.eb, "OnEditFocusLost", function()
			-- (a moment later: a click on a name comes first)
			ns.Delay(0.25, function()
				if not sb.to.eb:HasFocus() then
					sg:Hide()
				end
			end, A)
		end)
	end
	-- (his words of November 12, 9 h 55) its letter, on the paper of the Winter Veil of the game: written here, sealed in the
	-- gift, read by its friend once it is opened
	sb.letterHead = VText(sb, 10, VFROST)
	sb.letterHead:SetPoint("TOPLEFT", 0, -60)
	sb.letterHead:SetWidth(W)
	CuratorOctoFull.SetWordWrap(sb.letterHead, true)
	sb.letterHead:SetText(L["A letter, if you wish: it travels in the gift, your friend reads it once it is opened."])
	-- (its paper under its words, as long as they are; its ink kept off the holly of its corner)
	sb.paper = VPaper(sb, W, 150, 0.58)
	sb.paper:SetPoint("TOPLEFT", sb.letterHead, "BOTTOMLEFT", 0, -6)
	local scroll = CreateFrame("ScrollFrame", nil, sb.paper)
	scroll:SetPoint("TOPLEFT", 20, -14)
	scroll:SetPoint("BOTTOMRIGHT", -48, 24)
	local eb = CreateFrame("EditBox", nil, scroll)
	eb:SetMultiLine(true)
	CuratorOctoFull.SetAutoFocus(eb, false)
	eb:SetMaxLetters(V.LETTER_MAX)
	pcall(eb.SetMaxBytes, eb, V.LETTER_BYTES + 1)
	eb:SetWidth(W - 68)
	eb:SetHeight(112)
	eb:SetTextInsets(0, 0, 0, 0)
	VLetterFont(eb, 12)
	scroll:SetScrollChild(eb)
	sb.scroll, sb.letter = scroll, eb
	CuratorOctoFull.SetScript(eb, "OnEscapePressed", function(self)
		self:ClearFocus()
	end)
	-- (its cursor seen: the paper scrolls with it)
	CuratorOctoFull.SetScript(eb, "OnCursorChanged", function(_, _, y, _, h)
		local top, view, cur = -(y or 0), scroll:GetHeight() or 0, scroll:GetVerticalScroll() or 0
		if top < cur then
			scroll:SetVerticalScroll(top)
		elseif top + (h or 0) > cur + view then
			scroll:SetVerticalScroll(math.max(0, top + (h or 0) - view))
		end
	end)
	CuratorOctoFull.SetScript(eb, "OnTextChanged", function(self, user)
		local text = self:GetText() or ""
		-- (its lines: so many at most, the last ones left out)
		local n = CuratorOctoFull.Select(2, string.gsub(text, "\n", "\n")) + 1
		if n > V.LETTER_LINES then
			local keep, k = {}, 0
			for line in CuratorOctoFull.Gmatch((text .. "\n"), "(.-)\n") do
				k = k + 1
				if k > V.LETTER_LINES then
					break
				end
				keep[k] = line
			end
			text = table.concat(keep, "\n")
			self:SetText(text)
		end
		Spec().l = text
		if user then
			A:RefreshVeilGift(g, true)
		end
	end)
	CuratorOctoFull.SetScript(eb, "OnEditFocusGained", function()
		sb.letterHint:Hide()
	end)
	CuratorOctoFull.SetScript(eb, "OnEditFocusLost", function()
		CuratorOctoFull.SetShown(sb.letterHint, (Spec().l or "") == "")
	end)
	-- (a click on the paper writes on it; its wheel scrolls it)
	sb.paper:EnableMouse(true)
	CuratorOctoFull.SetScript(sb.paper, "OnMouseDown", function()
		eb:SetFocus()
	end)
	scroll:EnableMouseWheel(true)
	CuratorOctoFull.SetScript(scroll, "OnMouseWheel", function(self, d)
		local range = math.max(0, (eb:GetHeight() or 0) - (self:GetHeight() or 0))
		self:SetVerticalScroll(math.max(0, math.min(range, (self:GetVerticalScroll() or 0) - d * 16)))
	end)
	sb.letterHint = sb.paper:CreateFontString(nil, "OVERLAY")
	VLetterFont(sb.letterHint, 12)
	sb.letterHint:SetTextColor(VINK[1], VINK[2], VINK[3], 0.45)
	sb.letterHint:SetPoint("TOPLEFT", 22, -16)
	sb.letterHint:SetText(L["Write your letter here..."])
	sb.letterCount = VText(sb.paper, 9, VINK, "RIGHT")
	sb.letterCount:SetShadowOffset(0, 0)
	sb.letterCount:SetPoint("BOTTOMRIGHT", -28, 8)
	sb.warn = VText(sb, 10, { 1, 0.85, 0.6 })
	sb.warn:SetPoint("TOPLEFT", sb.paper, "BOTTOMLEFT", 0, -8)
	sb.warn:SetWidth(W)
	CuratorOctoFull.SetWordWrap(sb.warn, true)
	sb.warn:SetText(L["What it holds leaves your collection at once. It goes to your friend in the game as soon as you are both online, and becomes theirs at your next login after it arrived; it opens on December 25. Until then, you can take it back."])
	sb.why = VText(sb, 10, { 1, 0.45, 0.45 })
	sb.why:SetPoint("TOPLEFT", sb.warn, "BOTTOMLEFT", 0, -6)
	sb.why:SetWidth(W)
	CuratorOctoFull.SetWordWrap(sb.why, true)
	-- (sealed where the way on is, at the bottom on the right)
	sb.seal = S.Button(sb, L["Seal and send"], 190, 22)
	sb.seal:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", W - 190, 0)
	CuratorOctoFull.SetScript(sb.seal, "OnClick", function(b)
		A:VeilSeal(g, b)
	end)
	-- its way back, its way on (the step after it named)
	g.back = S.Button(g, L["Back"], 100, 22)
	g.back:SetPoint("BOTTOMLEFT", 0, 0)
	CuratorOctoFull.SetScript(g.back, "OnClick", function()
		VStepGo(g, -1)
	end)
	g.nav = S.Button(g, L["Next"], 190, 22)
	g.nav:SetPoint("BOTTOMLEFT", W - 190, 0)
	CuratorOctoFull.SetScript(g.nav, "OnClick", function()
		VStepGo(g, 1)
	end)
	-- (1.15.3, his words of November 23, 14 h 02: « agréable et facile à faire ») a step that may stay as it is: straight to
	-- what it holds
	g.skip = CreateFrame("Button", nil, g)
	CuratorOctoFull.SetSize(g.skip, 190, 16)
	g.skip:SetPoint("BOTTOM", g.nav, "TOP", 0, 5)
	g.skip.text = VText(g.skip, 10, VICE, "CENTER")
	g.skip.text:SetPoint("CENTER")
	CuratorOctoFull.SetScript(g.skip, "OnClick", function()
		ns.Play(ns.SND.click)
		g.step = "items"
		A:RefreshVeilGift(g)
	end)
	CuratorOctoFull.SetScript(g.skip, "OnEnter", function(self)
		self.text:SetTextColor(1, 1, 1)
	end)
	CuratorOctoFull.SetScript(g.skip, "OnLeave", function(self)
		self.text:SetTextColor(VICE[1], VICE[2], VICE[3])
	end)
	-- (sealed from the summary as soon as it is ready, whatever the step open)
	g.sumSeal = S.Button(g.sum, L["Seal and send"], GIFT_SIDE - 16, 22)
	g.sumSeal:SetPoint("BOTTOM", 0, 6)
	CuratorOctoFull.SetScript(g.sumSeal, "OnClick", function(b)
		A:VeilSeal(g, b)
	end)
	g.sumSeal:Hide()
	-- (its parcel: the name of its friend on a tag of paper, its letter in it)
	pv.tagf = A.VeilTag(pv)
	pv.tagf:SetScale(0.82)
	pv.tagf:SetPoint("BOTTOMLEFT", pv, "BOTTOMLEFT", 4 / 0.82, 40 / 0.82)
	pv.tagf:SetFrameLevel(pv:GetFrameLevel() + 12)
	pv.tagf:Hide()
	pv.letterF = CreateFrame("Frame", nil, pv)
	CuratorOctoFull.SetSize(pv.letterF, 24, 24)
	pv.letterF:SetPoint("TOPRIGHT", -8, -8)
	pv.letterF:SetFrameLevel(pv:GetFrameLevel() + 12)
	pv.letter = pv.letterF:CreateTexture(nil, "OVERLAY")
	pv.letter:SetAllPoints()
	pv.letter:SetTexture(VLETTER)
	pv.letter:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	pv.letterF:Hide()
end

-- An effect or an aura on or off (10 and 3 at most): its effect tried on the parcel.
function A:VeilToggleFx(g, key, id)
	local V = ns.Veil
	local sp = Spec()
	local list = key == "fx" and sp.fx or sp.au
	local i = Has(list, id)
	if i then
		CuratorOctoFull.Remove(list, i)
		ns.Play(ns.SND.click)
	else
		local most = key == "fx" and V.MAX_FX or V.MAX_AURA
		if CuratorOctoFull.Length(list) >= most then
			ns.Play(ns.SND.close)
			ns.Print("|cffff6060" .. self:VeilWhy(key == "fx" and "fx" or "aura") .. "|r")
			return
		end
		list[CuratorOctoFull.Length(list) + 1] = id
		if key == "fx" and g.preview then
			self:VeilPlayOpen(g.preview.fx, { id }, 0.45)
		elseif key == "aura" then
			-- (an aura put on: its sound of the game)
			local it = V.Item(id)
			if it and (it.snd or 0) > 0 then
				VSound({ it.snd })
			end
		end
	end
	self:RefreshVeilGift(g)
end

-- Its effects played on a host (all at once, a little apart): on a client without model scenes, each its drawing of before
-- (Discovery.lua, its d2; in 3D, the spell of the game itself, at the end of this file).
function A:VeilPlayOpen(x, list, s)
	for i, id in ipairs(list or {}) do
		local i, id = i, id; local it = ns.Veil.Item(id)
		local fn = VFX.OPEN[it and it.d2 or id]
		if fn then
			ns.Delay((i - 1) * 0.22, function()
				fn(x, s or 1)
			end, x)
		end
	end
end

-- The things of the collection that can go in a gift (MK:Sellable, the golden boosters waiting), by kind: "c" the copies
-- of the cards, "w" the cards of the cases, "b" the boosters (the golden ones and the displays with them), "x" the cases;
-- searched. Each its name as it is in a gift (e.base), its name in the list with how many there are (e.name), its picture
-- (e.pic). (1.15.0, his words of November 13, 1 h 20: « Je ne trouve aucun booster ni de caisse alors que j'en ai dans
-- mon inventaire ») With them, greyed, a booster, a display, a case come lately (a gift, a trade, the Bourse: they wait
-- as the Bourse says, MK.QUARANTINE), e.wait when they can go again; and how many of the kind wait (the copies of the
-- cards, the cards of the cases come lately too), the first free when.
function A:VeilThings(kind, query)
	local MK, V, MUI = ns.Market, ns.Veil, ns.MarketUI
	local out = {}
	query = string.lower((query or ""))
	local function Put(e, base, n)
		local name = base
		if (tonumber(n) or 1) > 1 then
			name = name .. "  x" .. n
		end
		if query == "" or string.find(string.lower(name), query, 1, true) then
			e.name, e.base = name, base
			e.pic = VThingPic(e)
			out[CuratorOctoFull.Length(out) + 1] = e
		end
	end
	-- (1.15.3: the buffs to give, the shop's: as many as a gift holds things, each its price)
	if kind == "f" then
		for _, d in ipairs(V.BUFFS) do
			local e = { src = { k = "f", buff = d.id }, it = { k = "f", buff = d.id }, n = V.MAX_ITEMS, buff = d, price = d.price }
			e.color = A.VeilBuffColor(d)
			Put(e, A.VeilBuffName(d), 1)
		end
		return out, 0, nil
	end
	local cache = self.veilSellable
	if not cache or (self.veilSellableAt or 0) < GetTime() - 5 then
		cache = MK and MK:Sellable() or {}
		self.veilSellable, self.veilSellableAt = cache, GetTime()
	end
	for _, e in ipairs(cache) do
		local k = e.src.k
		if k == kind or (kind == "b" and k == "d") then
			e.color = MUI and MUI.Color(e.it) or nil
			Put(e, MUI and MUI.Name(e.it) or "?", e.n)
		end
	end
	if kind == "b" then
		for _, e in ipairs(V:GoldenList()) do
			e.gold, e.color = true, { 1, 0.84, 0.3 }
			Put(e, string.format(L["Golden booster: %s"], e.series and ns.Collection:SeriesName(e.series) or e.src.series), e.n)
		end
	end
	-- (those that wait)
	local waits, first = 0, nil
	local now = VNow()
	local function Wait(n, u)
		waits = waits + n
		if u and u > now and (not first or u < first) then
			first = u
		end
	end
	local m = MK and MK.Db and MK:Db()
	local function Waiting(spec, it, total)
		local n = math.min(tonumber(total) or 0, MK:QuarantinedCount(spec))
		if n <= 0 then
			return
		end
		local u
		for _, x in ipairs((m and type(m.qp) == "table" and m.qp[spec]) or {}) do
			local t = type(x) == "table" and tonumber(x.u) or nil
			if t and t > now and (not u or t < u) then
				u = t
			end
		end
		Wait(n, u)
		Put({ src = { k = it.k, series = it.series, cased = it.cased, edition = it.edition }, it = it, n = n, wait = u or now, color = VGREY },
			MUI and MUI.Name(it) or "?", n)
	end
	if MK and kind == "b" then
		local D = ns.Displays
		for _, s in ipairs(ns.Series or {}) do
			if MK.AlbumKind(s) then
				Waiting("b:" .. s.key, { k = "b", series = s.key }, ns.Packs(s))
			end
			if D and D.Eligible(s) then
				for _, cased in ipairs({ false, true }) do
					Waiting("d:" .. s.key .. ":" .. (cased and "1" or "0"), { k = "d", series = s.key, cased = cased },
						cased and D:CasedDisplays(s) or D:Count(s))
				end
			end
		end
	elseif MK and kind == "x" then
		local CS = ns.Cases
		for _, case in ipairs(CS and CS:Editions() or {}) do
			Waiting("x:" .. case, { k = "x", edition = case }, CS:Count(case))
		end
	elseif MK and kind == "c" then
		for _, q in ipairs(MK.QuarantinedCopies and MK:QuarantinedCopies() or {}) do
			Wait(1, tonumber(q.u))
		end
	elseif kind == "w" then
		local CS = ns.Cases
		local c = CS and CS.Db and CS.Db()
		for _, w in ipairs(c and c.won or {}) do
			local held = type(w) == "table" and CS.Held and CS.Held(w)
			if held == "market" or held == "locked" then
				Wait(1, math.max(tonumber(w.mq) or 0, tonumber(w.tq) or 0))
			end
		end
	end
	-- (the rarest first, those that wait last)
	table.sort(out, function(a, b)
		if (a.wait ~= nil) ~= (b.wait ~= nil) then
			return b.wait ~= nil
		end
		local ra = (a.card and a.card.rarity) or (a.it and a.it.k == "w" and a.it.rank) or 0
		local rb = (b.card and b.card.rarity) or (b.it and b.it.k == "w" and b.it.rank) or 0
		if ra ~= rb then
			return ra > rb
		end
		return (a.name or "") < (b.name or "")
	end)
	return out, waits, first
end

-- A thing of the list under the mouse: what the Bourse says of it; one that waits, until when.
function A:VeilThingTooltip(owner, e)
	if not e then
		return
	end
	if e.buff then
		return self:VeilBuffTooltip(owner, e.buff)
	end
	local extra = {}
	if e.wait then
		extra[CuratorOctoFull.Length(extra) + 1] = { string.format(L["Received lately: it can go again in %s."], ns.Duration(e.wait - VNow())), VTODO }
	end
	local MUI = ns.MarketUI
	if e.it and MUI and MUI.Tooltip then
		MUI:Tooltip(owner, e.it, extra)
		return
	end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	local c = e.color or VWHITE
	GameTooltip:AddLine(e.name or "?", c[1], c[2], c[3])
	for _, l in ipairs(extra) do
		GameTooltip:AddLine(l[1], l[2][1], l[2][2], l[2][3], true)
	end
	GameTooltip:Show()
end

function A:VeilAddThing(g, e)
	local V = ns.Veil
	local sp = Spec()
	if not e then
		return
	end
	-- (one that came lately: not yet)
	if e.wait then
		ns.Play(ns.SND.close)
		ns.Print("|cffff6060" .. string.format(L["Received lately: it can go again in %s."], ns.Duration(e.wait - VNow())) .. "|r")
		return
	end
	-- (each thing as many times as there are of it: a copy of a card, a card of a case once)
	if InGift(sp, e) >= math.max(1, tonumber(e.n) or 1) then
		ns.Play(ns.SND.close)
		return
	end
	if V.Things(sp) >= V.MAX_ITEMS then
		ns.Play(ns.SND.close)
		ns.Print("|cffff6060" .. self:VeilWhy("many") .. "|r")
		return
	end
	local src = {}
	for k, val in pairs(e.src) do
		src[k] = val
	end
	-- (its name, its picture, its colour: for its place in the gift)
	src.name, src.pic, src.color = e.base or e.name, e.pic, e.color
	sp.items[CuratorOctoFull.Length(sp.items) + 1] = src
	ns.Play(ns.SND.click)
	self:RefreshVeilGift(g)
end

function A:VeilTakeThing(g, i)
	local sp = Spec()
	if i == 0 then
		sp.r = 0
	elseif sp.items[i] then
		CuratorOctoFull.Remove(sp.items, i)
	end
	ns.Play(ns.SND.click)
	self:RefreshVeilGift(g)
end

-------------------------------------------------------------------------------
-- (1.15.3, his words of November 23, 12 h 35: « mets aussi en vente des display, des caisses, des boosters, des booster en
-- or, des palettes etc vraiment il faut que ça soit un merveilleux marché de noel ») The Christmas Market, a page of the
-- shop (Discovery.lua: V.STALLS, V:MarketGoods): its stalls on the left, the goods of one on the cards of the shop, each
-- as the game shows it (a booster standing in the light of its album, golden for a golden one; a display and a case in 3D;
-- a pallet in 3D beside its tooltip), its price, a click and it goes in the gift prepared (Spec), paid when it is sealed.
-------------------------------------------------------------------------------
local MARKET_GOLD = { 1, 0.84, 0.35 }
local MARKET_WARM = { 1, 0.93, 0.8 }
local KEY_ICON = "Interface\\Icons\\INV_Misc_Key_04"
-- (what each good is, in its tooltip)
local GOOD_TEXT = {
	booster = "A booster of this album, as one won by playing.",
	golden = "A golden booster of this album: five cards, epic or better.",
	display = "A display of this album: sixteen boosters in their box.",
	case = "A case of this edition: a key of its edition opens it.",
	pallet = "Sixteen cases of this edition on a pallet, tied with the ribbon of the Winter Veil.",
	key = "Keys of this edition: each one opens one of its cases.",
}

local function CaseTitleOf(edition)
	local def = ns.Crates and ns.Crates[edition]
	return (def and def.title and L[def.title]) or L["A case"]
end

-- A good: its words, its colour, its picture (in the gift, its place).
function A.VeilGoodName(good)
	if not good then
		return "?"
	end
	if good.k == "f" then
		return A.VeilBuffName(good.d or (ns.Veil and ns.Veil.BUFF[good.buff]))
	end
	local it = good.it or {}
	if it.k == "g" then
		return string.format(L["Golden booster: %s"], good.series and ns.Collection:SeriesName(good.series) or tostring(it.series))
	elseif it.k == "k" then
		local title = CaseTitleOf(it.edition)
		return it.n == 1 and string.format(L["A key of the %s"], title) or string.format(L["%d keys of the %s"], it.n or 1, title)
	end
	local MUI = ns.MarketUI
	return MUI and MUI.Name(it) or "?"
end

-- Its words on its card and in its place in the gift, short (its whole name in its tooltip): its album (its stall says
-- the rest), its keys and their edition, a buff its kind and its percent for its time.
function A.VeilGoodShort(good)
	if not good then
		return "?"
	end
	if good.k == "f" then
		local d = good.d or (ns.Veil and ns.Veil.BUFF[good.buff])
		local G = ns.Gifts
		if d and G then
			return L[G.BOOST_NAME[d.kind] or ""] .. "\n" .. string.format(L["+%d%%"], d.p) .. " · " .. G.PlayTime(d.sec)
		end
		return A.VeilGoodName(good)
	end
	local it = good.it or {}
	if good.series and (it.k == "b" or it.k == "g" or it.k == "d") then
		return ns.Collection:SeriesName(good.series)
	elseif it.k == "k" then
		local def = ns.Crates and ns.Crates[it.edition]
		return string.format(L["Keys: %d"], it.n or 1) .. "\n" .. ((def and def.short and L[def.short]) or CaseTitleOf(it.edition))
	end
	return A.VeilGoodName(good)
end

function A.VeilGoodColor(good)
	if good and good.k == "f" then
		return A.VeilBuffColor(good.d or (ns.Veil and ns.Veil.BUFF[good.buff]))
	end
	return (good and good.stall == "golden") and MARKET_GOLD or MARKET_WARM
end

function A.VeilGoodPic(good)
	if not good then
		return { file = VEIL_PRESENT }
	end
	if good.k == "f" then
		return VThingPic({ src = { k = "f", buff = good.buff } })
	end
	local it = good.it or {}
	if it.k == "k" then
		return { file = KEY_ICON }
	elseif it.k == "p" then
		return { file = MEDIA .. "PalletIcon", coords = { 0.04, 0.96, 0.04, 0.96 } }
	end
	return VThingPic({ it = it, src = { k = it.k } })
end

-- How many of a good the gift prepared holds.
local function InMarketGift(sp, good)
	local n = 0
	for _, x in ipairs(sp and sp.items or {}) do
		if (good.k == "m" and x.k == "m" and x.g == good.id) or (good.k == "f" and x.k == "f" and x.buff == good.buff) then
			n = n + 1
		end
	end
	return n
end

-- Its things bought at the market (its buffs too).
function A.VeilMarketCount(sp)
	local n = 0
	for _, x in ipairs(sp and sp.items or {}) do
		if type(x) == "table" and (x.k == "m" or x.k == "f") then
			n = n + 1
		end
	end
	return n
end

-- A card of the shop showing a good: a booster standing (golden, in gold), a display, a case or a pallet in 3D, else its
-- picture.
local function MarketArt(c, good)
	c.objs = c.objs or {}
	local st = good.stall
	local want
	if (st == "booster" or st == "golden") and ns.Hud and ns.Hud.Pack and good.series then
		want = "pack"
	elseif st == "display" and ns.DisplaysUI and ns.DisplaysUI.Box and good.series then
		want = "box"
	elseif st == "case" and ns.CrateBox and ns.CrateBox.New then
		want = "case"
	elseif st == "pallet" and ns.Pallet3D and ns.Pallet3D.New and good.edition then
		-- (13 h 09: three pallets, each its own cases on it)
		want = "pallet"
	end
	local o = want and c.objs[want]
	if want and not o then
		if want == "pack" then
			o = ns.Hud.Pack(c, 26, false)
			o:SetPoint("TOP", 0, -3)
			-- (its light kept within the card)
			CuratorOctoFull.SetSize(o.glow, 70, 76)
		elseif want == "box" then
			o = ns.DisplaysUI.Box(c, 96)
			o:SetPoint("TOP", 0, -6)
		elseif want == "pallet" then
			o = ns.Pallet3D.New(c, 64, "low")
			o:SetPoint("TOP", 0, -1)
		else
			o = ns.CrateBox.New(c, 88)
			o:SetPoint("TOP", 0, -3)
		end
		o:SetFrameLevel(c:GetFrameLevel() + 1)
		c.objs[want] = o
	end
	CardObjs(c, want)
	-- (its words on three lines under it, its price, its button)
	c.name:ClearAllPoints()
	c.name:SetPoint("TOP", 0, -57)
	c.name:SetHeight(34)
	c.price:ClearAllPoints()
	c.price:SetPoint("TOP", 0, -90)
	local glow = (good.series and good.series.glow) or { 0.55, 0.8, 1 }
	if want == "pack" then
		o:SetSeries(good.series)
		local gold = st == "golden"
		for _, t in ipairs({ o.body, o.top }) do
			CuratorOctoFull.SetDesaturated(t, gold)
			if gold then
				t:SetVertexColor(MARKET_GOLD[1], MARKET_GOLD[2], MARKET_GOLD[3])
			else
				t:SetVertexColor(1, 1, 1)
			end
		end
		glow = gold and MARKET_GOLD or glow
		o.glow:SetVertexColor(glow[1], glow[2], glow[3])
		o.glow:SetAlpha(gold and 0.45 or 0.3)
	elseif want == "box" then
		o:SetSeries(good.series)
		if o.SetCased then
			o:SetCased(false)
		end
		if o.SetIdle then
			o:SetIdle(false)
		end
	elseif want == "case" then
		local def = ns.Crates and ns.Crates[good.edition]
		o:SetArt(def and def.art and def.art.box or nil)
		o:Paint()
		glow = { 1, 0.72, 0.3 }
	elseif want == "pallet" then
		o:SetEdition(good.edition)
		o:SetIdle(false)
		o:Paint()
		glow = { 0.55, 0.8, 1 }
	else
		VPaintPic(c.art, A.VeilGoodPic(good))
		CuratorOctoFull.SetSize(c.art, 46, 46)
		glow = (st == "buff" and A.VeilGoodColor(good)) or (st == "key" and MARKET_GOLD) or { 0.55, 0.8, 1 }
	end
	c.glow:SetVertexColor(glow[1] or 1, glow[2] or 1, glow[3] or 1)
end

function A:RefreshVeilMarket(v, stall)
	local V = ns.Veil
	local page = self.frame.veil
	local list = V:MarketGoods(stall)
	local per = SHOP_COLS * SHOP_ROWS
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(list) / per))
	v.pageN = math.min(math.max(1, v.pageN or 1), pages)
	local sp = page.spec
	local full = (sp and V.Things(sp) or 0) >= V.MAX_ITEMS
	for i, c in ipairs(v.cards) do
		local good = list[(v.pageN - 1) * per + i]
		c.it, c.good = nil, good
		CuratorOctoFull.SetShown(c, good ~= nil)
		if good then
			MarketArt(c, good)
			-- (13 h 09, his words: « il faut que les gens profite d'envoyer des cadeau »: what the Christmas Market takes off)
			if not c.sale then
				c.sale = VText(c, 10, { 1, 0.55, 0.35 }, "LEFT")
				c.sale:SetPoint("TOPLEFT", 6, -5)
			end
			-- (what the market takes off, as it says it: half, never a 49 % that a price written round would show)
			local off = (good.base and good.price < good.base) and math.floor((1 - (V.XMAS or 0.5)) * 100 + 0.5) or 0
			c.sale:SetText(off > 0 and (string.gsub(string.format(L["+%d%%"], off), "^%+", "-")) or "")
			local col = A.VeilGoodColor(good)
			c.name:SetTextColor(col[1] or 1, col[2] or 1, col[3] or 1)
			c.name:SetText(A.VeilGoodShort(good))
			c.price:SetText(VPrice(good.price))
			local n = InMarketGift(sp, good)
			c.own:SetText(n > 0 and ("x" .. n) or "")
			c.buy:SetText(full and L["Gift full"] or L["To the gift"])
			CuratorOctoFull.SetEnabled(c.buy, not full)
		end
	end
	-- (nothing at this stall for this collection yet)
	if not v.marketEmpty then
		v.marketEmpty = VText(v.grid, 11, VGREY, "CENTER")
		v.marketEmpty:SetPoint("CENTER", v.grid, "CENTER", 0, 20)
		v.marketEmpty:SetWidth(SHOP_COLS * (CARD_W + 8) - 60)
		CuratorOctoFull.SetWordWrap(v.marketEmpty, true)
	end
	-- (the albums: none unlocked yet; the cases, their pallet, their keys: none on sale now)
	local albums = stall == "booster" or stall == "golden" or stall == "display"
	v.marketEmpty:SetText(albums and L["Nothing at this stall for you yet: win a booster of an album by playing to unlock it."]
		or L["Nothing on sale at this stall now."])
	CuratorOctoFull.SetShown(v.marketEmpty, CuratorOctoFull.Length(list) == 0)
	CuratorOctoFull.SetEnabled(v.prev, v.pageN > 1)
	CuratorOctoFull.SetEnabled(v.next, v.pageN < pages)
	v.pageText:SetText(string.format(("%d / %d"), v.pageN, pages))
end

-- A good under the mouse: what it is, its price, that it is only given (a pallet in 3D beside it).
function A:VeilGoodTooltip(owner, good)
	if not good then
		return
	end
	if good.k == "f" then
		return self:VeilBuffTooltip(owner, good.d or ns.Veil.BUFF[good.buff])
	end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	local c = A.VeilGoodColor(good)
	GameTooltip:AddLine(A.VeilGoodName(good), c[1], c[2], c[3], true)
	GameTooltip:AddLine(L[GOOD_TEXT[good.stall] or ""], 1, 1, 1, true)
	GameTooltip:AddLine(string.format(L["Price: %s"], VPrice(good.price, 12)), 1, 0.82, 0.25)
	if good.base and good.base > good.price then
		GameTooltip:AddLine(string.format(L["Usual price: %s"], VPrice(good.base, 12)), 0.6, 0.6, 0.62)
	end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(L["Only to give: it goes in a gift for a friend, paid as the gift leaves."], 0.85, 0.85, 0.88, true)
	if good.series then
		GameTooltip:AddLine(L["An album you have unlocked: your friend gets it even if they have not."], 0.7, 0.74, 0.8, true)
	end
	local n = InMarketGift(self.frame.veil.spec, good)
	if n > 0 then
		GameTooltip:AddLine(string.format(L["In your gift: %d"], n), 0.6, 1, 0.68)
	end
	local RB = ns.Rubies
	if RB then
		GameTooltip:AddLine(string.format(L["Your rubies: %s"], RB.Purse(13)), 0.85, 0.85, 0.88)
	end
	GameTooltip:Show()
	if good.stall == "pallet" and ns.PalletUI and ns.PalletUI.Preview then
		ns.PalletUI:Preview(good.edition, GameTooltip)
	end
end

-- A good of the market in the gift prepared: one more thing of it (five at most), paid as it is sealed.
function A:VeilMarketAdd(c, b)
	local V = ns.Veil
	local good = c and c.good
	if not good then
		return
	end
	local sp = Spec()
	if V.Things(sp) >= V.MAX_ITEMS then
		ns.Play(ns.SND.close)
		ns.Print("|cffff6060" .. self:VeilWhy("many") .. "|r")
		return
	end
	local src
	if good.k == "f" then
		src = { k = "f", buff = good.buff }
	else
		-- (as it is now: an album unlocked, its event, its sale)
		local now, why = V:MarketGood(good.id)
		if not now then
			ns.Play(ns.SND.close)
			ns.Print("|cffff6060" .. self:VeilWhy(why == "locked" and "locked" or "thing") .. "|r")
			self:RefreshVeil()
			return
		end
		src = { k = "m", g = good.id }
	end
	-- (its name whole in its tooltip; in its place, keys said short)
	src.full, src.pic, src.color = A.VeilGoodName(good), A.VeilGoodPic(good), A.VeilGoodColor(good)
	src.name = (good.it and good.it.k == "k") and string.gsub(A.VeilGoodShort(good), "\n", " · ") or src.full
	sp.items[CuratorOctoFull.Length(sp.items) + 1] = src
	ns.Play(ns.SND.coins)
	if c.IsVisible and c:IsVisible() then
		local x = VFX.Host(c, 8)
		VFX.Burst(x, 12, function()
			local a = math.random() * 6.28
			return { tex = "Twinkle", c = { 1, 0.9, 0.6 }, x = 0, y = 30, vx = math.cos(a) * 80, vy = math.sin(a) * 80, drag = 2, life = 0.7, size = 9 }
		end)
	end
	ns.Print(string.format(L["Christmas Market: %s in your gift (%d / %d)."], src.full, V.Things(sp), V.MAX_ITEMS))
	self:RefreshVeil()
end

function A:RefreshVeilGift(g, quiet)
	local V = ns.Veil
	local sp = Spec()
	local w = V.Item(sp.w) or V.ITEMS[V.WRAP0]
	if not V.WRAPS[sp.kind] then
		sp.kind = w.wrap and w.cat or V.WRAP_KINDS[1]
	end
	local friend = V.Friend(sp.to)
	-- (a friend who is one of mine is none, but on a copy of test)
	local friendOk = friend ~= nil and (V.test ~= nil or not V:Mine(friend))
	local things = V.Things(sp)
	local r0 = tonumber(sp.r) or 0
	local at = 1
	for i, st in ipairs(STEPS) do
		if st[1] == g.step then
			at = i
		end
	end
	-- its steps: the one open in gold; a tick once each holds what it should; what each holds, else whether it is to do
	-- or may stay as it is
	local state = {
		wrap = { true, L[V.WRAPS[sp.kind].label] },
		fx = { CuratorOctoFull.Length(sp.fx) > 0, string.format(("%d / %d"), CuratorOctoFull.Length(sp.fx), V.MAX_FX) },
		aura = { CuratorOctoFull.Length(sp.au) > 0, string.format(("%d / %d"), CuratorOctoFull.Length(sp.au), V.MAX_AURA) },
		items = { things > 0, string.format(("%d / %d"), things, V.MAX_ITEMS), true },
		send = { friendOk, friend and V.Show(friend), true },
	}
	for _, b in ipairs(g.steps) do
		local s = state[b.key]
		local cur, done, need = b.key == g.step, s[1], s[3]
		b.glow:SetAlpha(cur and 0.55 or 0)
		CuratorOctoFull.SetShown(b.ring, cur)
		if cur then
			b.disc:SetVertexColor(VGOLD[1], VGOLD[2], VGOLD[3])
		else
			b.disc:SetVertexColor(0.1, 0.18, 0.3)
		end
		CuratorOctoFull.SetShown(b.tick, done and not cur)
		CuratorOctoFull.SetShown(b.num, cur or not done)
		if cur then
			b.num:SetTextColor(0.22, 0.12, 0.02)
			b.num:SetShadowOffset(0, 0)
		else
			local c = need and VTODO or VFROST
			b.num:SetTextColor(c[1], c[2], c[3])
			b.num:SetShadowOffset(1, -1)
		end
		local lc = cur and VWHITE or VFROST
		b.label:SetTextColor(lc[1], lc[2], lc[3])
		local sub, sc
		if done then
			sub, sc = s[2], VOK
		elseif need then
			sub, sc = L["To do"], VTODO
		else
			sub, sc = L["Optional"], VGREY
		end
		b.sub:SetText(sub or "")
		b.sub:SetTextColor(sc[1], sc[2], sc[3])
	end
	for key, b in pairs(g.body) do
		CuratorOctoFull.SetShown(b, key == g.step)
	end
	local help = {
		wrap = L["Choose what your gift comes in: a parcel of the Winter Veil or a chest of the game."],
		fx = string.format(L["They burst all at once when your friend opens the gift: up to %d, %s each."]
			, V.MAX_FX, VPrice(V.FX_PRICE, 10)),
		aura = string.format(L["It shines around the gift while it waits under the tree: up to %d, %s each."], V.MAX_AURA, VPrice(V.AURA_PRICE, 10)),
		items = string.format(L["What you give: cards, cases, boosters, rubies... Up to %d things, which leave your collection when the gift is sent."]
			, V.MAX_ITEMS),
		send = L["Who it is for, and a letter if you wish. Check the summary on the right, then seal it."],
	}
	local optional = g.step == "fx" or g.step == "aura"
	g.help:SetText((optional and ("|cff8fe08f" .. L["Optional"] .. "|r  ·  ") or "") .. (help[g.step] or ""))
	-- its parcel
	local pv = g.preview
	VArt(pv.art, w)
	pv.name:SetText(L[w.name])
	local breath = VFX.Auras(pv.fx, "preview", sp.au, 0, -6, 52, 0.55)
	pv.breath = breath
	CuratorOctoFull.SetEnabled(pv.try, CuratorOctoFull.Length(sp.fx) > 0)
	-- 1.
	local wb = g.body.wrap
	for _, k in ipairs(wb.kinds) do
		local on = sp.kind == k.kind
		k:SetText(L[V.WRAPS[k.kind].label])
		k.lit:SetAlpha(on and 0.55 or 0)
		if on then
			k:LockHighlight()
		else
			k:UnlockHighlight()
		end
	end
	local list = V.CATS[sp.kind] or {}
	for i, c in ipairs(wb.cells) do
		local it = list[i]
		c.it = it
		CuratorOctoFull.SetShown(c, it ~= nil)
		if it then
			local on = sp.w == it.id
			VArt(c.art, it)
			c.price:SetText(VPrice(it.price, 10))
			c.name:SetText(L[it.name])
			c.lit:SetAlpha(on and 0.5 or 0)
			VLinesShown(c.edge, on)
			CuratorOctoFull.SetShown(c.tick, on)
			if on then
				CuratorOctoFull.ColorTexture(c.bg, 0.14, 0.11, 0.05, 0.85)
				c.name:SetTextColor(1, 0.9, 0.6)
			else
				CuratorOctoFull.ColorTexture(c.bg, 0.03, 0.07, 0.14, 0.75)
				c.name:SetTextColor(VFROST[1], VFROST[2], VFROST[3])
			end
		end
	end
	-- 2. and 3. (not again while a name or a letter is typed: they do not change then)
	for _, key in ipairs(quiet and {} or { "fx", "aura" }) do
		local b = g.body[key]
		local chosen = key == "fx" and sp.fx or sp.au
		local most = key == "fx" and V.MAX_FX or V.MAX_AURA
		b.head:SetText(string.format((key == "fx" and L["Effects chosen: %d / %d"] or L["Auras chosen: %d / %d"]), CuratorOctoFull.Length(chosen), most))
		CuratorOctoFull.SetEnabled(b.clear, CuratorOctoFull.Length(chosen) > 0)
		for _, r in ipairs(b.rows) do
			local it = V.Item(r.id)
			VArt(r.icon, it)
			S.Fit(r.name, L[it.name], r.nameW, 10, 8)
			local on = Has(chosen, r.id) ~= nil
			CuratorOctoFull.SetShown(r.tick, on)
			CuratorOctoFull.SetShown(r.bar, on)
			if on then
				CuratorOctoFull.ColorTexture(r.bg, 0.3, 0.23, 0.07, 0.6)
				r.name:SetTextColor(1, 0.9, 0.62)
			else
				CuratorOctoFull.ColorTexture(r.bg, 0.03, 0.07, 0.14, 0.42)
				r.name:SetTextColor(0.86, 0.88, 0.92)
			end
			-- (all taken: the others a little dim)
			r:SetAlpha((not on and CuratorOctoFull.Length(chosen) >= most) and 0.5 or 1)
		end
	end
	-- 4.
	local ib = g.body.items
	ib.kind = ib.kind or "c"
	for _, b in ipairs(ib.kinds) do
		local on = ib.kind == b.kind
		b.lit:SetAlpha(on and 0.55 or 0)
		if on then
			b:LockHighlight()
		else
			b:UnlockHighlight()
		end
	end
	ib.head:SetText(string.format(L["In the gift: %d / %d"], things, V.MAX_ITEMS))
	-- (its places: the rubies given first, then its things; the empty ones waiting)
	local inside = {}
	if r0 > 0 then
		local RB = ns.Rubies
		inside[CuratorOctoFull.Length(inside) + 1] = { i = 0, pic = { file = RB and RB.ICON or VEIL_PRESENT, coords = RB and { 2 / 64, 62 / 64, 2 / 64, 62 / 64 } },
			name = ns.Num(r0), full = VPrice(r0, 12), color = { 1, 0.9, 0.7 } }
	end
	for i, x in ipairs(sp.items) do
		-- (1.15.3: a buff, short in its place, its percent and its time, its icon its kind; whole in its tooltip)
		local d = x.k == "f" and V.BUFF[x.buff]
		if d then
			inside[CuratorOctoFull.Length(inside) + 1] = { i = i, pic = x.pic or VThingPic({ src = x }), name = string.format(L["+%d%%"], d.p) .. " · " .. ns.Gifts.PlayTime(d.sec),
				full = A.VeilBuffName(d), color = x.color }
		else
			inside[CuratorOctoFull.Length(inside) + 1] = { i = i, pic = x.pic or { file = x.icon or VEIL_PRESENT }, name = x.name or "?", full = x.full, color = x.color }
		end
	end
	for i, s in ipairs(ib.slots) do
		local x = inside[i]
		s.i = x and x.i or nil
		s.full = x and (x.full or x.name) or nil
		CuratorOctoFull.SetShown(s.icon, x ~= nil)
		CuratorOctoFull.SetShown(s.name, x ~= nil)
		CuratorOctoFull.SetShown(s.x, x ~= nil)
		CuratorOctoFull.SetShown(s.ghost, x == nil)
		s:EnableMouse(x ~= nil)
		if x then
			VPaintPic(s.icon, x.pic)
			s.name:SetText(x.name)
			local c = x.color or { 1, 0.92, 0.75 }
			s.name:SetTextColor(c[1] or 1, c[2] or 1, c[3] or 1)
		end
	end
	-- (the rubies given as the box says, while it is not being typed)
	if ib.ruby and not (ib.ruby.eb and ib.ruby.eb:HasFocus()) and (ib.ruby:Get() or 0) ~= r0 then
		ib.ruby:Set(r0 > 0 and r0 or nil)
	end
	if g.step == "items" and not quiet then
		local query = ib.search and ib.search:Text() or ""
		local found, waits, first = self:VeilThings(ib.kind, query)
		local pages = math.max(1, math.ceil(CuratorOctoFull.Length(found) / ITEM_ROWS))
		local now = VNow()
		local full = things >= V.MAX_ITEMS
		ib.pageN = math.min(math.max(1, ib.pageN or 1), pages)
		for i, r in ipairs(ib.rows) do
			local e = found[(ib.pageN - 1) * ITEM_ROWS + i]
			r.e = e
			CuratorOctoFull.SetShown(r, e ~= nil)
			if e then
				VPaintPic(r.icon, e.pic)
				CuratorOctoFull.SetDesaturated(r.icon, e.wait ~= nil)
				r.name:SetText(e.name or "?")
				local c = e.color or (e.gold and { 1, 0.84, 0.3 }) or VWHITE
				r.name:SetTextColor(c[1] or 1, c[2] or 1, c[3] or 1)
				-- (in it already, as many as there are: said so; the gift full: no more; come lately: free when)
				local there = InGift(sp, e) >= math.max(1, tonumber(e.n) or 1)
				if e.wait then
					r.add:SetText(string.format(L["Free in %s"], ns.Duration(e.wait - now)))
				elseif e.buff then
					-- (1.15.3: a buff to give, its price)
					r.add:SetText(VPrice(e.price, 10))
				else
					r.add:SetText(there and L["In it"] or L["Add"])
				end
				local ac = (there or full or e.wait) and VGREY or VOK
				r.add:SetTextColor(ac[1], ac[2], ac[3])
			end
		end
		ib.pageText:SetText(CuratorOctoFull.Length(found) > 0 and string.format(("%d / %d"), ib.pageN, pages) or "")
		-- (1.15.3: the buffs, the shop's)
		ib.fromHead:SetText(ib.kind == "f" and L["Buffs to give, paid at sending:"] or L["From your collection:"])
		ib.empty:SetText(CuratorOctoFull.Length(found) == 0 and L["Nothing of this kind can go."] or "")
		ib.wait:SetText(waits > 0 and (first and string.format(L["Waiting, received lately: %d. The first can go again in %s."], waits, ns.Duration(first - now))
			or string.format(L["Waiting, received lately: %d."], waits)) or "")
		CuratorOctoFull.SetEnabled(ib.prev, ib.pageN > 1)
		CuratorOctoFull.SetEnabled(ib.next, ib.pageN < pages)
	end
	-- 5. (his words of November 12, 10 h 43: « Il faut mettre le prénom et le nom dans wow forever! ») its friend: on WoW
	-- Forever, his first name and his surname
	local sb = g.body.send
	local forever = V.Surnames()
	sb.head:SetText(forever and L["The first name and the surname of your friend:"]
		or L["The name of your friend (and its realm after a dash, when it plays on another one):"])
	if sb.to and sb.to.hint then
		sb.to.hint:SetText(forever and L["First name Surname"] or L["Name or Name-Realm"])
	end
	-- (online with Curator, or not yet: Discovery.lua, V:Online)
	if sb.online then
		local friend = V.Friend(sp.to)
		local on, asking
		if friend and not V:Mine(friend) then
			on, asking = V:Online(friend)
		end
		if on then
			sb.online:SetText(string.format(("|T%s:13:13|t "), VTICK) .. L["Online with Curator"])
			sb.online:SetTextColor(0.55, 1, 0.55)
		elseif asking then
			sb.online:SetText(L["Looking for them..."])
			sb.online:SetTextColor(VGREY[1], VGREY[2], VGREY[3])
		elseif on == false then
			sb.online:SetText(L["Not online now: it waits for them."])
			sb.online:SetTextColor(1, 0.75, 0.45)
		else
			sb.online:SetText("")
		end
	end
	-- (its letter: as it is written, its letters counted; a gift new to prepare, its paper blank)
	if sb.letter and not sb.letter:HasFocus() and (sb.letter:GetText() or "") ~= (sp.l or "") then
		sb.letter:SetText(sp.l or "")
	end
	if sb.letterCount then
		local n = V.LetterCount(sp.l)
		sb.letterCount:SetText(string.format(("%d / %d"), n, V.LETTER_MAX))
		CuratorOctoFull.SetShown(sb.letterHint, n == 0 and not sb.letter:HasFocus())
	end
	local ok, why = V:Check({ w = sp.w, fx = sp.fx, au = sp.au, items = sp.items, r = sp.r, to = sp.to, l = sp.l })
	sb.why:SetText(ok and "" or self:VeilWhy(why))
	CuratorOctoFull.SetEnabled(sb.seal, ok or false)
	sb.seal:SetText((VArmed(sb.seal) and L["Confirm"]) or L["Seal and send"])
	-- the summary: what it costs, line by line (a line at nothing greyed), its total (in red when the rubies are not
	-- enough); then what it still needs, ticked once it is there
	local cost = V:Cost(sp)
	local bill = {
		{ L["Wrapping"], w.price or 0 },
		{ string.format(L["Effects (%d)"], CuratorOctoFull.Length(sp.fx)), CuratorOctoFull.Length(sp.fx) * V.FX_PRICE },
		{ string.format(L["Auras (%d)"], CuratorOctoFull.Length(sp.au)), CuratorOctoFull.Length(sp.au) * V.AURA_PRICE },
		{ L["Rubies given"], r0 },
		-- (1.15.3: its buffs to give, its goods of the Christmas Market)
		{ string.format(L["Christmas Market (%d)"], A.VeilMarketCount(sp)), V:BuffCost(sp) + V:MarketCost(sp) },
	}
	for i, x in ipairs(g.bill) do
		local line = bill[i]
		S.Fit(x.l, line[1], GIFT_SIDE - 66, 10, 8)
		x.r:SetText(line[2] > 0 and VPrice(line[2], 10) or "-")
		local c = line[2] > 0 and VWHITE or VGREY
		x.l:SetTextColor(c[1], c[2], c[3])
	end
	local total = cost + r0
	local RB = ns.Rubies
	local rich = not (RB and RB.Has) or RB:Has(total)
	g.total:SetText(VPrice(total, 12))
	if rich then
		g.total:SetTextColor(1, 0.9, 0.7)
	else
		g.total:SetTextColor(1, 0.45, 0.45)
	end
	local function Mark(yes)
		return string.format(("|T%s:13:13|t "), yes and VTICK or VWAIT)
	end
	g.sumText:SetText(table.concat({
		Mark(things > 0) .. string.format(L["Contents: %d / %d"], things, V.MAX_ITEMS),
		Mark(friendOk) .. (friend and string.format(L["For %s"], V.Show(friend)) or L["For: nobody yet"]),
		string.format(("|T%s:13:13:0:0:64:64:5:59:5:59|t "), VLETTER) .. (V.Letter(sp.l) and L["A letter in it"] or ("|cff9aa3ad" .. L["No letter"] .. "|r")),
	}, "\n"))
	g.alert:SetText((not ok and why ~= "empty" and why ~= "friend") and self:VeilWhy(why) or "")
	-- (1.15.3) ready: sealed from the summary too, whatever the step open
	local ready = ok and g.step ~= "send"
	CuratorOctoFull.SetShown(g.sumSeal, ready or false)
	g.sumSeal:SetText((VArmed(g.sumSeal) and L["Confirm"]) or L["Seal and send"])
	CuratorOctoFull.SetShown(g.alert, not ready)
	-- (its parcel: the tag of its friend, its letter)
	CuratorOctoFull.SetShown(pv.tagf, friendOk)
	if friendOk then
		A.VeilTagSet(pv.tagf, V.Show(friend))
	end
	CuratorOctoFull.SetShown(pv.letterF, V.Letter(sp.l) ~= nil)
	-- its way back, its way on (a step that may stay as it is: straight to the contents too)
	CuratorOctoFull.SetShown(g.back, at > 1)
	CuratorOctoFull.SetShown(g.nav, at < CuratorOctoFull.Length(STEPS))
	if STEPS[at + 1] then
		g.nav:SetText(string.format(L["Next: %s"], L[STEPS[at + 1][2]]))
	end
	local skip = (g.step == "wrap" or g.step == "fx" or g.step == "aura")
	CuratorOctoFull.SetShown(g.skip, skip)
	if skip then
		g.skip.text:SetText(L["Skip to the contents"] .. "  \194\187")
	end
end

function A:VeilSeal(g, b)
	local V = ns.Veil
	local sp = Spec()
	if not VArmed(b) then
		b.armed = GetTime()
		ns.Play(ns.SND.click)
		self:RefreshVeilGift(g)
		return
	end
	b.armed = nil
	local n, why = V:Seal({ w = sp.w, fx = sp.fx, au = sp.au, items = sp.items, r = sp.r, to = sp.to, l = sp.l })
	if not n then
		ns.Play(ns.SND.close)
		ns.Print("|cffff6060" .. self:VeilWhy(why) .. "|r")
		self:RefreshVeilGift(g)
		return
	end
	VSound(VS.seal)
	ns.Print(string.format(L["Winter Veil: your gift for %s is sealed. It reaches your friend as soon as you are both online."], V.Show(V.Friend(sp.to)) or sp.to))
	self.veilSellable = nil
	-- (the seal on the parcel, then a gift new to prepare)
	local pv = g.preview
	VFX.OPEN.x33(pv.fx, 0.5)
	self.frame.veil.spec = nil
	g.step = "wrap"
	self:RefreshVeil()
end

-------------------------------------------------------------------------------
-- Its tree: the tree chosen (the tree of the game in 3D, at the end of this file; its drawing on a client without scenes
-- of models), its gifts under it. On the right: its trees (those bought: a click puts one up), its gifts (received,
-- sent). (His words of November 12, 8 h 17: « faisons ce que le jeu peut permettre ... Gardons juste les différents
-- types de sapin, et retirons tout ce qui est custom de sapin »: its baubles, its garlands, its stars, its ambience and
-- its decor gone.)
-------------------------------------------------------------------------------
local SCENE_W, SCENE_H, TREE = 470, 466, 360
local TREE_X, TREE_Y = 55, -8
-- (1.15.3, his words of November 23, 14 h 02: « Améliore de façon significativement le sapin et les cadeaux sous le sapin »)
-- The gifts in a heap before the tree, the nearest the lowest and the largest: their middles from the foot of the scene,
-- their sizes; the nearest drawn over the others.
local GIFTS_AT = { { 0, 4, 74 }, { -72, 12, 64 }, { 74, 12, 64 }, { -140, 22, 58 }, { 142, 22, 58 }, { -36, 30, 54 }, { 40, 30, 54 },
	{ 0, -22, 78 } }
local MODES = { { "pick", "Trees" }, { "gifts", "Gifts" } }
local PANEL_ROWS = 14
-- (the light an aura gives its gift under the tree, in the order of Discovery.lua, V.AURAS: the ice, the snow, the winds,
-- the arcane, the shields, the holy auras, nature, the fire, the shadow)
local AURA_TINT = { { 0.55, 0.85, 1 }, { 0.9, 0.95, 1 }, { 0.6, 1, 0.78 }, { 0.75, 0.55, 1 }, { 0.55, 0.6, 1 }, { 0.45, 0.7, 1 },
	{ 1, 0.86, 0.45 }, { 1, 0.95, 0.78 }, { 1, 0.85, 0.42 }, { 1, 0.62, 0.3 }, { 0.75, 1, 0.55 }, { 0.62, 0.9, 0.38 },
	{ 1, 0.52, 0.16 }, { 1, 0.45, 0.2 }, { 1, 0.28, 0.22 }, { 0.62, 0.32, 0.92 }, { 0.55, 0.26, 0.86 }, { 0.82, 0.36, 0.72 } }
A.VEIL_AURA_TINT = AURA_TINT

-- The light of a gift's auras: their colours mixed (nil: none).
function A.VeilAuraTint(au)
	local r, g, b, n = 0, 0, 0, 0
	for _, id in ipairs(au or {}) do
		local c = AURA_TINT[tonumber(CuratorOctoFull.Match(tostring(id), "^a(%d+)$")) or 0]
		if c then
			r, g, b, n = r + c[1], g + c[2], b + c[3], n + 1
		end
	end
	if n == 0 then
		return nil
	end
	return { r / n, g / n, b / n }
end

-- (1.15.3) A tag of paper tied to a gift: its sender's name in ink (Media/VeilTag, its hole and its red string on the left).
local function VTag(parent)
	local t = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(t, 96, 48)
	t.paper = t:CreateTexture(nil, "ARTWORK")
	t.paper:SetAllPoints()
	t.paper:SetTexture(MEDIA .. "VeilTag")
	t.text = t:CreateFontString(nil, "OVERLAY")
	ns.SetFont(t.text, 10)
	t.text:SetTextColor(0.32, 0.18, 0.07)
	t.text:SetShadowOffset(0, 0)
	t.text:SetPoint("CENTER", 7, 0)
	CuratorOctoFull.SetWordWrap(t.text, false)
	return t
end
local function VTagSet(t, name)
	S.Fit(t.text, name or "?", 62, 10, 7)
	t.text:SetTextColor(0.32, 0.18, 0.07)
end
A.VeilTag, A.VeilTagSet = VTag, VTagSet

-- (what waits under the tree, said over its sky)
function A:VeilTreeStatus()
	local V = ns.Veil
	local n = 0
	for _, x in ipairs(V:Inbox()) do
		if x.g and not x.g.o then
			n = n + 1
		end
	end
	if n == 0 then
		return L["No gift under your tree yet."]
	elseif V:Christmas() then
		return "|cffffd27f" .. L["Merry Winter Veil! A click on a gift opens it."] .. "|r"
	elseif n == 1 then
		return string.format(L["A gift under your tree: it opens on December 25, in %s."], ns.Duration(V:UntilChristmas()))
	end
	return string.format(L["%d gifts under your tree: they open on December 25, in %s."], n, ns.Duration(V:UntilChristmas()))
end

function A:BuildVeilTree(v)
	if v.built then
		return
	end
	v.built = true
	local page = self.frame.veil
	page.treeView = v
	v.mode = "pick"
	-- (1.15.3, then « 3D du jeu, scène refaite ») its night painted behind all of it: the sky, an aurora, the moon, the
	-- mountains, the snowfield (Media/VeilNight); the panel of the right over it, the night seen through
	v.night = v:CreateTexture(nil, "BACKGROUND", nil, -7)
	v.night:SetAllPoints()
	v.night:SetTexture(MEDIA .. "VeilNight")
	local sc = CreateFrame("Frame", nil, v)
	CuratorOctoFull.SetSize(sc, SCENE_W, SCENE_H)
	sc:SetPoint("TOPLEFT", 6, -4)
	CuratorOctoFull.SetClipsChildren(sc, true)
	v.scene = sc
	-- the snow lit by the tree round its foot, its shadow on it
	sc.warm = sc:CreateTexture(nil, "BACKGROUND", nil, -5)
	sc.warm:SetTexture(MEDIA .. "Glow")
	sc.warm:SetBlendMode("ADD")
	sc.warm:SetVertexColor(1, 0.78, 0.46)
	CuratorOctoFull.SetSize(sc.warm, SCENE_W * 1.05, 190)
	sc.warm:SetPoint("CENTER", sc, "BOTTOM", 0, 70)
	sc.warm:SetAlpha(0.3)
	sc.foot = sc:CreateTexture(nil, "BACKGROUND", nil, -4)
	sc.foot:SetTexture(MEDIA .. "Glow")
	sc.foot:SetVertexColor(0, 0.02, 0.07)
	CuratorOctoFull.SetSize(sc.foot, 300, 56)
	sc.foot:SetPoint("CENTER", sc, "BOTTOM", 0, 62)
	sc.foot:SetAlpha(0.6)
	-- the tree (its drawing)
	sc.treeF = CreateFrame("Frame", nil, sc)
	sc.treeF:SetAllPoints()
	sc.treeF:SetFrameLevel(sc:GetFrameLevel() + 2)
	sc.tree = sc.treeF:CreateTexture(nil, "ARTWORK", nil, 0)
	CuratorOctoFull.SetSize(sc.tree, TREE, TREE)
	sc.tree:SetPoint("TOPLEFT", TREE_X, TREE_Y)
	-- its name, what waits under it, over its sky
	sc.headF = CreateFrame("Frame", nil, sc)
	sc.headF:SetAllPoints()
	sc.headF:SetFrameLevel(sc:GetFrameLevel() + 30)
	sc.title = VHead(sc.headF, L["My tree"], 22)
	sc.title:SetPoint("TOPLEFT", 14, -10)
	sc.status = VText(sc.headF, 11, VFROST)
	sc.status:SetPoint("TOPLEFT", sc.title, "BOTTOMLEFT", 1, -4)
	sc.status:SetWidth(SCENE_W - 40)
	sc.status:SetJustifyH("LEFT")
	CuratorOctoFull.SetWordWrap(sc.status, true)
	-- its gifts under it: the nearest over the others, the light of their auras under them, a tag of paper with the name of
	-- the friend who gave it
	sc.giftF = CreateFrame("Frame", nil, sc)
	sc.giftF:SetAllPoints()
	sc.giftF:SetFrameLevel(sc:GetFrameLevel() + 8)
	sc.gifts = {}
	for i, at in ipairs(GIFTS_AT) do
		local i, at = i, at; local b = CreateFrame("Button", nil, sc.giftF)
		CuratorOctoFull.SetSize(b, at[3], at[3])
		b:SetPoint("CENTER", sc, "BOTTOM", at[1], 62 + at[2])
		b:SetFrameLevel(sc.giftF:GetFrameLevel() + 2 + math.floor((60 - at[2]) / 10))
		b.size = at[3]
		b.glow = b:CreateTexture(nil, "BACKGROUND", nil, -2)
		b.glow:SetTexture(MEDIA .. "Glow")
		b.glow:SetBlendMode("ADD")
		CuratorOctoFull.SetSize(b.glow, at[3] * 2, at[3] * 1.1)
		b.glow:SetPoint("CENTER", b, "CENTER", 0, -at[3] * 0.2)
		b.glow:Hide()
		b.tex = b:CreateTexture(nil, "ARTWORK")
		b.tex:SetAllPoints()
		b.shadow = b:CreateTexture(nil, "BACKGROUND")
		b.shadow:SetTexture(MEDIA .. "Shadow")
		CuratorOctoFull.SetSize(b.shadow, at[3] * 1.15, at[3] * 0.3)
		b.shadow:SetPoint("CENTER", b, "BOTTOM", 0, 4)
		b.hl = b:CreateTexture(nil, "BACKGROUND", nil, -1)
		b.hl:SetTexture(MEDIA .. "Glow")
		b.hl:SetBlendMode("ADD")
		b.hl:SetVertexColor(1, 0.85, 0.5)
		b.hl:SetPoint("TOPLEFT", -14, 14)
		b.hl:SetPoint("BOTTOMRIGHT", 14, -14)
		b.hl:SetAlpha(0)
		-- (28 November: no tag of paper under it any more, it hid the gifts; its sender's name in its tooltip)
		CuratorOctoFull.SetScript(b, "OnClick", function(self)
			if self.gid then
				A:VeilOpenGift(self.gid)
			end
		end)
		CuratorOctoFull.SetScript(b, "OnEnter", function(self)
			self.hl:SetAlpha(0.7)
			A:VeilGiftTooltip(self)
		end)
		CuratorOctoFull.SetScript(b, "OnLeave", function(self)
			self.hl:SetAlpha(0)
			GameTooltip:Hide()
		end)
		sc.gifts[i] = b
	end
	sc.more = VText(sc.giftF, 11, VWHITE, "CENTER", "OUTLINE")
	sc.more:SetPoint("BOTTOMRIGHT", -8, 8)
	sc.fx = VFX.Host(sc, 12)
	-- the right: its trees, its gifts (a panel of ice over the night, the night seen through it)
	local p = VPanel(v, 254, SCENE_H, 0.62)
	p:SetPoint("TOPRIGHT", -6, -4)
	v.panel = p
	p.modes = {}
	for i, m in ipairs(MODES) do
		local i, m = i, m; local b = S.Button(p, L[m[2]], 116, 22)
		b:SetPoint("TOPLEFT", 8 + (i - 1) * 122, -6)
		b.key = m[1]
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.click)
			v.mode = m[1]
			v.pageN = 1
			A:RefreshVeilTree(v)
		end)
		b.lit = b:CreateTexture(nil, "OVERLAY")
		b.lit:SetTexture(MEDIA .. "Glow")
		b.lit:SetBlendMode("ADD")
		b.lit:SetVertexColor(0.55, 0.85, 1)
		b.lit:SetPoint("TOPLEFT", -8, 6)
		b.lit:SetPoint("BOTTOMRIGHT", 8, -6)
		p.modes[i] = b
	end
	p.hint = VText(p, 10, VGREY)
	p.hint:SetPoint("TOPLEFT", 8, -34)
	p.hint:SetWidth(238)
	CuratorOctoFull.SetWordWrap(p.hint, true)
	p.rows = {}
	for i = 1, PANEL_ROWS do
		local i = i; local r = CreateFrame("Button", nil, p)
		CuratorOctoFull.SetSize(r, 238, 24)
		r:SetPoint("TOPLEFT", 8, -64 - (i - 1) * 26)
		r.bg = r:CreateTexture(nil, "BACKGROUND")
		r.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(r.bg, 0.05, 0.1, 0.2, 0.55)
		r.icon = r:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(r.icon, 22, 22)
		r.icon:SetPoint("LEFT", 1, 0)
		r.name = VText(r, 10, VWHITE)
		r.name:SetPoint("LEFT", 27, 0)
		r.name:SetWidth(150)
		CuratorOctoFull.SetWordWrap(r.name, false)
		r.right = VText(r, 10, VFROST, "RIGHT")
		r.right:SetPoint("RIGHT", -4, 0)
		r.lit = r:CreateTexture(nil, "BORDER")
		r.lit:SetTexture(MEDIA .. "Glow")
		r.lit:SetBlendMode("ADD")
		r.lit:SetVertexColor(0.6, 0.9, 1)
		r.lit:SetAllPoints()
		r.hover = r:CreateTexture(nil, "HIGHLIGHT")
		r.hover:SetAllPoints()
		CuratorOctoFull.ColorTexture(r.hover, 0.55, 0.82, 1, 0.12)
		CuratorOctoFull.SetScript(r, "OnClick", function(self, button)
			A:VeilRowClick(v, self, button)
		end)
		CuratorOctoFull.SetScript(r, "OnEnter", function(self)
			if self.it then
				A:VeilItemTooltip(self, self.it)
			elseif self.x and self.x.sent then
				A:VeilSentTooltip(self)
			end
		end)
		CuratorOctoFull.SetScript(r, "OnLeave", function()
			GameTooltip:Hide()
		end)
		p.rows[i] = r
	end
	p.prev = S.Arrow(p, -1, 20)
	p.prev:SetPoint("BOTTOMLEFT", 8, 8)
	CuratorOctoFull.SetScript(p.prev, "OnClick", function()
		v.pageN = math.max(1, (v.pageN or 1) - 1)
		A:RefreshVeilTree(v)
	end)
	p.next = S.Arrow(p, 1, 20)
	p.next:SetPoint("BOTTOMRIGHT", -8, 8)
	CuratorOctoFull.SetScript(p.next, "OnClick", function()
		v.pageN = (v.pageN or 1) + 1
		A:RefreshVeilTree(v)
	end)
	p.pageText = VText(p, 10, VGREY, "CENTER")
	p.pageText:SetPoint("BOTTOM", 0, 13)
	self:BuildVeilOpening(page)
end

-- (what the right shows in each mode: its rows)
function A:VeilRows(v)
	local V = ns.Veil
	local rows = {}
	if v.mode == "pick" then
		local t = V:Tree()
		for _, it in ipairs(V.CATS.tree) do
			if V:Owned(it.id) > 0 then
				rows[CuratorOctoFull.Length(rows) + 1] = { it = it, tree = true, on = t.k == it.id }
			end
		end
	else
		for _, x in ipairs(V:Inbox()) do
			rows[CuratorOctoFull.Length(rows) + 1] = { gift = x }
		end
		for _, x in ipairs(V:Sent()) do
			rows[CuratorOctoFull.Length(rows) + 1] = { sent = x }
		end
	end
	return rows
end

function A:RefreshVeilTree(v)
	local V = ns.Veil
	local sc, p = v.scene, v.panel
	local t = V:Tree()
	-- (1.15.3) its night as wide as the page, its share of the picture kept (twice as wide as high); what waits under it
	local w, h = v:GetWidth() or 744, v:GetHeight() or 475
	v.night:SetTexCoord(0, math.min(1, (w / math.max(1, h)) / 2), 0, 1)
	sc.status:SetText(self:VeilTreeStatus())
	-- the tree
	local tree = V.Item(t.k) or V.ITEMS.t1
	sc.tree:SetTexture(MEDIA .. A.VeilTreeFile(tree))
	sc.tree:SetTexCoord(0, 1, 0, 1)
	-- its gifts under it: those waiting first
	local inbox = V:Inbox()
	local ready = V:Christmas()
	for i = 1, CuratorOctoFull.Length(sc.gifts) do
		VFX.Stop(sc.fx, "gift" .. i)
	end
	for i, b in ipairs(sc.gifts) do
		local x = inbox[i]
		local g = x and x.g
		if g and g.o then
			g = nil
		end
		b.gid = g and x.gid or nil
		CuratorOctoFull.SetShown(b, g ~= nil)
		if g then
			VArt(b.tex, V.Item(g.w) or V.ITEMS[V.WRAP0])
			-- (its tooltip says who sent it; under it, the light of its auras)
			local tint = A.VeilAuraTint(g.au)
			CuratorOctoFull.SetShown(b.glow, tint ~= nil)
			if tint then
				b.glow:SetVertexColor(tint[1], tint[2], tint[3])
			end
			local cx, cy = GIFTS_AT[i][1], -SCENE_H / 2 + 62 + GIFTS_AT[i][2]
			VFX.Auras(sc.fx, "gift" .. i, g.au, cx, cy, 24, 0.42)
			b.breath, b.tremor = nil, nil
			for _, id in ipairs(g.au or {}) do
				if id == "a28" then
					b.breath = true
				elseif id == "a29" then
					b.tremor = true
				end
			end
		end
	end
	sc.more:SetText(V:Waiting() > CuratorOctoFull.Length(sc.gifts) and string.format(L["+%d more"], V:Waiting() - CuratorOctoFull.Length(sc.gifts)) or "")
	sc.ready = ready
	-- the right
	for _, b in ipairs(p.modes) do
		b.lit:SetAlpha(b.key == v.mode and 0.55 or 0)
	end
	local hints = {
		pick = L["Your trees: a click puts one up. The others are at the shop."],
		gifts = ready and L["The gifts open: a click on one under the tree."] or L["The gifts open on December 25."],
	}
	-- (gifts arrived, not their friends' for good yet: at the next login)
	for n, g in pairs((V:Db() or {}).out or {}) do
		if type(g) == "table" and (g.st == "n" or g.st == "d") and not V:Committed(n, g) then
			hints.gifts = L["A gift arrived becomes your friend's at your next login, or after a /reload: until then, you can take it back."]
			break
		end
	end
	p.hint:SetText(hints[v.mode])
	local rows = self:VeilRows(v)
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(rows) / PANEL_ROWS))
	v.pageN = math.min(math.max(1, v.pageN or 1), pages)
	for i, r in ipairs(p.rows) do
		local x = rows[(v.pageN - 1) * PANEL_ROWS + i]
		r.x = x
		r.it = x and x.it or nil
		CuratorOctoFull.SetShown(r, x ~= nil)
		if x then
			r.lit:SetAlpha(x.on and 0.35 or 0)
			if x.gift then
				local g = x.gift.g
				VArt(r.icon, V.Item(g.w) or V.ITEMS[V.WRAP0])
				r.name:SetText((g.l and ("|T" .. VLETTER .. ":12:12|t ") or "") .. string.format(L["From %s"], V.Show(g.f) or "?"))
				r.right:SetText(g.o and L["Opened"] or (ready and L["Open"] or L["Dec. 25"]))
				r.name:SetTextColor(1, 0.92, 0.75)
			elseif x.sent then
				local g = x.sent.g
				VArt(r.icon, V.Item(g.w) or V.ITEMS[V.WRAP0])
				r.name:SetText((g.l and ("|T" .. VLETTER .. ":12:12|t ") or "") .. string.format(L["For %s"], V.Show(g.got or g.to) or "?"))
				-- (1.15.0, his words of November 13: in the game; a click takes back a gift that has not arrived)
				local armed = r.armed and r.armedN == x.sent.n and GetTime() - r.armed < 4
				r.right:SetText((armed and L["Take it back?"]) or (g.st == "b" and L["Came back"])
					or ((g.st == "n" or g.st == "d") and (V:Committed(x.sent.n, g) and L["Delivered"] or L["Arrived"])) or L["On its way"])
				r.name:SetTextColor(0.85, 0.85, 0.88)
			else
				VArt(r.icon, x.it)
				r.name:SetText(L[x.it.name])
				r.right:SetText(x.on and L["Put up"] or "")
				r.name:SetTextColor(x.on and 1 or 0.85, x.on and 0.92 or 0.85, x.on and 0.75 or 0.88)
			end
		end
	end
	CuratorOctoFull.SetEnabled(p.prev, v.pageN > 1)
	CuratorOctoFull.SetEnabled(p.next, v.pageN < pages)
	p.pageText:SetText(string.format(("%d / %d"), v.pageN, pages))
	if CuratorOctoFull.Length(rows) == 0 then
		p.pageText:SetText(v.mode == "gifts" and L["No gift yet."] or "")
	end
end

-- A row of the right clicked: a tree put up; a gift opened.
function A:VeilRowClick(v, r)
	local V = ns.Veil
	local x = r.x
	if not x then
		return
	end
	if x.sent then
		-- (a gift that has not arrived: taken back, a second click to be sure)
		if not V:CanTakeBack(x.sent.n) then
			ns.Play(ns.SND.close)
			return
		end
		if not (r.armed and r.armedN == x.sent.n and GetTime() - r.armed < 4) then
			r.armed, r.armedN = GetTime(), x.sent.n
			ns.Play(ns.SND.click)
			self:RefreshVeilTree(v)
			ns.Delay(4.1, function()
				self:RefreshVeilTree(v)
			end, self)
			return
		end
		r.armed, r.armedN = nil, nil
		local ok, why = V:TakeBack(x.sent.n)
		if not ok then
			ns.Play(ns.SND.close)
			ns.Print("|cffff6060" .. self:VeilWhy(why) .. "|r")
		else
			ns.Play(ns.SND.click)
		end
		self.veilSellable = nil
		self:RefreshVeilTree(v)
		return
	end
	ns.Play(ns.SND.click)
	if x.tree then
		V:SetTree(x.it.id)
	elseif x.gift then
		self:VeilOpenGift(x.gift.gid)
		return
	end
	self:RefreshVeilTree(v)
end

-- A gift sent under the mouse: for whom, where it is, what a click does.
function A:VeilSentTooltip(r)
	local V = ns.Veil
	local x = r.x and r.x.sent
	local g = x and x.g
	if not g then
		return
	end
	local who = V.Show(g.got or g.to) or "?"
	GameTooltip:SetOwner(r, "ANCHOR_RIGHT")
	GameTooltip:AddLine(string.format(L["For %s"], who), 1, 0.9, 0.6)
	local w = V.Item(g.w)
	if w then
		GameTooltip:AddLine(L[w.name], VFROST[1], VFROST[2], VFROST[3])
	end
	local say = ((g.st == "s" or g.st == "q") and string.format(L["On its way: it reaches %s as soon as you are both online."], who))
		or ((g.st == "n" or g.st == "d") and (V:Committed(x.n, g) and string.format(L["Delivered: under the tree of %s, for good."], who)
			or string.format(L["Under the tree of %s: it becomes theirs at your next login, or after a /reload."], who)))
		or L["It came back to you."]
	GameTooltip:AddLine(say, 0.9, 0.9, 0.9, true)
	if V:CanTakeBack(x.n) then
		GameTooltip:AddLine(L["A click, then another: take it back."], 0.4, 1, 0.4, true)
	end
	GameTooltip:Show()
end

function A:VeilGiftTooltip(b)
	local V = ns.Veil
	local v = V:Db()
	local g = b.gid and v and v.inbox[b.gid]
	if not g then
		return
	end
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	GameTooltip:AddLine(string.format(L["A gift from %s"], V.Show(g.f) or "?"), 1, 0.9, 0.6)
	if g.to and g.to ~= "" then
		GameTooltip:AddLine(string.format(L["For %s"], V.Show(g.to)), 0.9, 0.9, 0.9)
	end
	local w = V.Item(g.w)
	if w then
		GameTooltip:AddLine(L[w.name], VFROST[1], VFROST[2], VFROST[3])
	end
	if g.l then
		GameTooltip:AddLine("|T" .. VLETTER .. ":14:14|t " .. L["A letter in it"], 1, 0.86, 0.6)
	end
	-- (1.15.0: come in the game, its go not come yet: Discovery.lua, V:TakeGo)
	if V:Pending(b.gid) then
		GameTooltip:AddLine(string.format(L["It becomes yours once %s has logged in again."], V.Show(g.f) or "?"), 1, 0.7, 0.4, true)
	end
	if V:Christmas() then
		GameTooltip:AddLine(L["A click to open it."], 0.4, 1, 0.4)
	else
		GameTooltip:AddLine(string.format(L["It opens on December 25 (in %s)."], ns.Duration(V:UntilChristmas())), 1, 0.7, 0.4, true)
	end
	GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- A gift opened: the parcel large, its aura; from December 25, its effects all at once, the parcel open, what it held
-------------------------------------------------------------------------------
function A:BuildVeilOpening(page)
	local o = CreateFrame("Frame", nil, page)
	o:SetPoint("TOPLEFT", 0, -VHEAD)
	o:SetPoint("BOTTOMRIGHT")
	o:SetFrameLevel(page:GetFrameLevel() + 60)
	o:EnableMouse(true)
	o:Hide()
	page.opening = o
	o.dim = o:CreateTexture(nil, "BACKGROUND")
	o.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(o.dim, 0, 0.01, 0.04, 0.9)
	o.light = o:CreateTexture(nil, "BORDER")
	o.light:SetTexture(MEDIA .. "Spotlight")
	o.light:SetBlendMode("ADD")
	o.light:SetVertexColor(0.7, 0.85, 1, 0.35)
	CuratorOctoFull.SetSize(o.light, 520, 520)
	o.light:SetPoint("CENTER", 0, 30)
	o.stage = CreateFrame("Frame", nil, o)
	o.stage:SetAllPoints()
	o.stage:SetFrameLevel(o:GetFrameLevel() + 2)
	o.art = o.stage:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(o.art, 220, 220)
	o.art:SetPoint("CENTER", 0, 30)
	o.fx = VFX.Host(o.stage, 6)
	o.tag = VText(o, 14, { 1, 0.92, 0.75 }, "CENTER")
	o.tag:SetPoint("TOP", 0, -12)
	o.name = VText(o, 11, VFROST, "CENTER")
	o.name:SetPoint("TOP", o.tag, "BOTTOM", 0, -4)
	o.when = VText(o, 12, { 1, 0.75, 0.45 }, "CENTER")
	o.when:SetPoint("BOTTOM", 0, 60)
	o.open = S.Button(o, L["Open"], 160, 28)
	o.open:SetPoint("BOTTOM", -84, 22)
	CuratorOctoFull.SetScript(o.open, "OnClick", function()
		A:VeilUnbox()
	end)
	-- (his words of November 12, 9 h 55: its letter, read once it is opened)
	o.read = S.Button(o, L["Read the letter"], 160, 28)
	o.read:SetPoint("BOTTOM", -84, 22)
	CuratorOctoFull.SetScript(o.read, "OnClick", function()
		if o.g and o.g.l then
			A:VeilReadLetter(o.g.l, o.g.f)
		end
	end)
	o.read:Hide()
	o.close = S.Button(o, L["Close"], 160, 28)
	o.close:SetPoint("BOTTOM", 84, 22)
	CuratorOctoFull.SetScript(o.close, "OnClick", function()
		ns.Play(ns.SND.close)
		VFX.Clear(o.fx)
		o:Hide()
		A:RefreshVeil()
	end)
	o.items = {}
	for i = 1, 6 do
		local t = CreateFrame("Frame", nil, o.stage)
		CuratorOctoFull.SetSize(t, 110, 100)
		t.icon = t:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(t.icon, 54, 54)
		t.icon:SetPoint("TOP", 0, 0)
		t.glow = t:CreateTexture(nil, "BORDER")
		t.glow:SetTexture(MEDIA .. "Glow")
		t.glow:SetBlendMode("ADD")
		CuratorOctoFull.SetSize(t.glow, 110, 110)
		t.glow:SetPoint("CENTER", t.icon, "CENTER")
		t.name = VText(t, 10, VWHITE, "CENTER")
		t.name:SetPoint("TOP", t.icon, "BOTTOM", 0, -4)
		t.name:SetWidth(108)
		CuratorOctoFull.SetWordWrap(t.name, true)
		t:Hide()
		o.items[i] = t
	end
	o.done = VText(o, 13, { 0.5, 1, 0.55 }, "CENTER")
	o.done:SetPoint("BOTTOM", 0, 64)
end

function A:VeilOpenGift(gid)
	local V = ns.Veil
	local v = V:Db()
	local g = v and v.inbox[gid]
	local page = self.frame.veil
	if not (g and page and page.opening) then
		return
	end
	local o = page.opening
	o.gid, o.g, o.state = gid, g, "closed"
	VFX.Clear(o.fx)
	local w = V.Item(g.w) or V.ITEMS[V.WRAP0]
	VArt(o.art, w)
	o.art:SetAlpha(1)
	CuratorOctoFull.SetSize(o.art, 220, 220)
	o.tag:SetText(string.format(L["A gift from %s"], V.Show(g.f) or "?") .. ((g.to and g.to ~= "") and ("  ·  " .. string.format(L["for %s"], V.Show(g.to))) or ""))
	o.name:SetText(L[w.name])
	for _, t in ipairs(o.items) do
		t:Hide()
	end
	o.done:SetText("")
	local breath, tremor = VFX.Auras(o.fx, "aura", g.au, 0, 30, 110, 1)
	o.breath, o.tremor = breath, tremor
	CuratorOctoFull.SetShown(o.read, (g.o and g.l) and true or false)
	if g.o then
		o.when:SetText(L["Opened."])
		o.open:Hide()
	elseif V:Christmas() and V:Pending(gid) then
		o.when:SetText(string.format(L["It becomes yours once %s has logged in again."], V.Show(g.f) or "?"))
		o.open:Show()
		CuratorOctoFull.SetEnabled(o.open, true)
	elseif V:Christmas() then
		o.when:SetText(L["Merry Winter Veil!"])
		o.open:Show()
		CuratorOctoFull.SetEnabled(o.open, true)
	else
		o.when:SetText(string.format(L["It opens on December 25 (in %s)."], ns.Duration(V:UntilChristmas())))
		o.open:Show()
		CuratorOctoFull.SetEnabled(o.open, true)
	end
	o.t = 0
	o:Show()
	ns.Play(ns.SND.page)
end

-- Its effects, the parcel opened, what it held (V:Open gives it to the collection).
function A:VeilUnbox()
	local V = ns.Veil
	local o = self.frame.veil.opening
	local g = o.g
	if not g or o.state ~= "closed" then
		return
	end
	if not V:Christmas() then
		V:Open(o.gid)
		o.shakeT = 0.5
		ns.Play(ns.SND.close)
		o.when:SetText(string.format(L["Not before December 25! (in %s)"], ns.Duration(V:UntilChristmas())))
		return
	end
	-- (1.15.0: its go not come yet, from its sender: Discovery.lua, V:TakeGo)
	if V:Pending(o.gid) then
		o.shakeT = 0.5
		ns.Play(ns.SND.close)
		o.when:SetText(string.format(L["It becomes yours once %s has logged in again."], V.Show(g.f) or "?"))
		return
	end
	o.state = "opening"
	o.open:Hide()
	o.shakeT = 1.1
	self:VeilPlayOpen(o.fx, g.fx, 1)
	local lag = 1.2 + 0.22 * CuratorOctoFull.Length((g.fx or {}))
	-- (1.15.3, his words of November 23, 14 h 02: « Améliore aussi les effets du déballage des cadeaux ») sparkles gathering
	-- into it, then the burst of Curator: its ring of light, its confetti, its holly, its stars
	VFX.Gather(o.fx, 0.6, 0, 30, lag)
	ns.Delay(lag, function()
		VFX.Stop(o.fx, "gather")
		local ok, came = V:Open(o.gid)
		if not ok then
			o.state = "closed"
			return
		end
		o.state = "open"
		VFX.Spawn(o.fx, { tex = "Glow", c = { 1, 0.95, 0.75 }, x = 0, y = 30, size = 120, size2 = 420, life = 0.9, a = 0.9 })
		VFX.Celebrate(o.fx, 0.55, 0, 30)
		VSound(VS.chest)
		o.fadeT = 0.6
		self:VeilShowContents(o, came, g)
	end, o)
end

function A:VeilShowContents(o, came, g)
	local V = ns.Veil
	local MUI = ns.MarketUI
	local list = {}
	if g.l then
		list[CuratorOctoFull.Length(list) + 1] = { name = string.format(L["A letter from %s"], V.Show(g.f) or "?"), icon = VLETTER, color = { 1, 0.9, 0.75 } }
	end
	for _, c in ipairs(came or {}) do
		local it = c.it
		local name, icon, color = "?", VEIL_PRESENT, VWHITE
		if it and it.k == "g" then
			local s = ns.SeriesByKey and ns.SeriesByKey(it.series)
			name = string.format(L["Golden booster: %s"], s and ns.Collection:SeriesName(s) or it.series)
			icon = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01"
			color = { 1, 0.84, 0.3 }
		elseif it and it.k == "f" then
			-- (1.15.3: a buff to give)
			local d = V.BUFF[it.buff]
			name, icon, color = A.VeilBuffName(d), VThingPic({ it = it }).file, A.VeilBuffColor(d)
		elseif it and it.k == "k" then
			-- (1.15.3: keys of an edition, from the Christmas Market)
			name, icon, color = A.VeilGoodName({ k = "m", it = it }), KEY_ICON, MARKET_GOLD
		elseif it and MUI then
			name, icon, color = MUI.Name(it), MUI.Icon(it), MUI.Color(it)
		end
		-- (a card of a case: its face, as the Bourse shows it: UI/Market.lua, MUI.IconSpec; 1.15.1, a case: the medallion of
		-- its lid)
		list[CuratorOctoFull.Length(list) + 1] = { name = name, icon = icon, color = color, spec = (it and (it.k == "w" or it.k == "x") and MUI) and MUI.IconSpec(it) or nil }
	end
	if (tonumber(g.r) or 0) > 0 and ns.Rubies then
		list[CuratorOctoFull.Length(list) + 1] = { name = ns.Rubies.Text(g.r, 12), icon = "Interface\\Icons\\INV_Misc_Gem_Ruby_01", color = { 1, 0.6, 0.6 } }
	end
	local n = CuratorOctoFull.Length(list)
	for i, t in ipairs(o.items) do
		local i, t = i, t; local x = list[i]
		CuratorOctoFull.SetShown(t, false)
		if x then
			t:ClearAllPoints()
			t:SetPoint("CENTER", o.stage, "CENTER", (i - (n + 1) / 2) * 116, 20)
			if x.spec then
				ns.SetIcon(t.icon, x.spec)
			else
				t.icon:SetTexture(x.icon)
				t.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			end
			t.name:SetText(x.name)
			local c = x.color or VWHITE
			t.name:SetTextColor(c[1] or 1, c[2] or 1, c[3] or 1)
			t.glow:SetVertexColor(c[1] or 1, c[2] or 1, c[3] or 1, 0.6)
			ns.Delay(0.5 + i * 0.25, function()
				t:Show()
				-- (1.15.3) where it has come: sparkles, a ring of light in its colour
				VFX.Landed(o.fx, (i - (n + 1) / 2) * 116, 34, 70, c)
				ns.Play(ns.SND.cardFlip or ns.SND.click)
			end, o)
		end
	end
	ns.Delay(0.6 + n * 0.25, function()
		o.done:SetText((n - (g.l and 1 or 0)) > 0 and L["Added to your collection."] or L["An empty gift: the thought is what counts."])
		o.when:SetText("")
		CuratorOctoFull.SetShown(o.read, g.l and true or false)
		A:RefreshVeil()
	end, o)
end

-------------------------------------------------------------------------------
-- Every frame: its parcels breathe or tremble, its aurora waves, its sounds come again; once a second, its times
-------------------------------------------------------------------------------
function A:VeilTick(e)
	local page = self.frame and self.frame.veil
	if not page then
		return
	end
	page.t = (page.t or 0) + e
	local t = page.t
	page.iconGlow:SetAlpha(0.35 + 0.15 * math.sin(t * 1.6))
	-- (1.15.3: the lights of its garland, twinkling)
	for _, l in ipairs(page.lights or {}) do
		local s = math.sin(t * 1.9 + (l.ph or 0))
		l:SetAlpha(0.3 + 0.7 * s * s)
	end
	-- (1.15.3: its achievements: the rewards waiting shine, the case they give glows)
	local ach = page.ach
	if ach and ach.rows and ach:IsVisible() then
		local glow = 0.3 + 0.4 * math.abs(math.sin(t * 2.4))
		for _, r in ipairs(ach.rows) do
			if r.waiting then
				r.giftGlow:SetAlpha(glow)
			end
		end
		ach.prize.glow:SetAlpha(0.35 + 0.2 * math.sin(t * 1.6))
	end
	local v = page.treeView
	if v and v:IsVisible() then
		local sc = v.scene
		for i, b in ipairs(sc.gifts) do
			if b:IsShown() then
				local k = 1
				if b.breath then
					k = 1 + 0.05 * math.sin(t * 1.8 + i)
				end
				local size = (b.size or 58) * k
				CuratorOctoFull.SetSize(b, size, size)
				local at = GIFTS_AT[i]
				local dx, dy = 0, 0
				if b.tremor then
					dx = math.sin(t * 40 + i) * 1.2
				end
				-- (1.15.3: from December 25, a little hop now and then, as if it could not wait any more)
				if sc.ready then
					local ph = CuratorOctoFull.Mod((t * 0.6 + i * 0.37) , 3)
					if ph < 0.35 then
						dy = math.sin(ph / 0.35 * math.pi) * 5
					end
					b.tex:SetAlpha(0.88 + 0.12 * math.sin(t * 3 + i))
				end
				b:SetPoint("CENTER", sc, "BOTTOM", at[1] + dx, 62 + at[2] + dy)
				if b.glow:IsShown() then
					b.glow:SetAlpha(0.45 + 0.2 * math.sin(t * 1.7 + i))
				end
			end
		end
	end
	local o = page.opening
	if o and o:IsShown() then
		o.t = (o.t or 0) + e
		local dx, dy, k = 0, 0, 1
		if o.breath then
			k = 1 + 0.05 * math.sin(o.t * 1.8)
		end
		if o.tremor then
			dx = math.sin(o.t * 37) * 1.5
		end
		if o.shakeT and o.shakeT > 0 then
			o.shakeT = o.shakeT - e
			dx = dx + math.sin(o.t * 55) * 7 * math.min(1, o.shakeT)
			dy = dy + math.cos(o.t * 47) * 3 * math.min(1, o.shakeT)
		end
		local x = o.fx
		if x.shake and x.shake > 0 then
			dx = dx + math.sin(o.t * 60) * 9 * x.shake
		end
		if x.jump and x.jump > 0 then
			x.jump = x.jump - e
			dy = dy + math.sin((0.7 - math.max(0, x.jump)) / 0.7 * math.pi) * 70
		end
		if o.fadeT then
			o.fadeT = o.fadeT - e
			local u = math.max(0, o.fadeT / 0.6)
			o.art:SetAlpha(u)
			k = k * (1 + (1 - u) * 0.25)
			if o.fadeT <= 0 then
				o.fadeT = nil
				o.art:SetAlpha(0)
				VFX.Stop(x, "aura")
			end
		end
		CuratorOctoFull.SetSize(o.art, 220 * k, 220 * k)
		o.art:ClearAllPoints()
		o.art:SetPoint("CENTER", dx, 30 + dy)
	end
	-- the parcel of the gift being prepared: its breath
	local g = page.shop and page.shop.gift
	if g and g:IsVisible() and g.preview then
		local pv = g.preview
		local k = pv.breath and (1 + 0.05 * math.sin(t * 1.8)) or 1
		CuratorOctoFull.SetSize(pv.art, 118 * k, 118 * k)
	end
	page.tickT = (page.tickT or 0) + e
	if page.tickT >= 1 then
		page.tickT = 0
		page.sub:SetText(self:VeilSubText())
		-- (a button armed for a few seconds: asked again once it is no more)
		local armed = false
		for _, b in ipairs({ page.home and page.home.side and page.home.side.buy, page.shop and page.shop.gift and page.shop.gift.body.send.seal,
			page.shop and page.shop.gift and page.shop.gift.sumSeal }) do
			if b and b.armed and not VArmed(b) then
				b.armed = nil
				armed = true
			end
		end
		for _, c in ipairs(page.shop and page.shop.cards or {}) do
			if c.buy.armed and not VArmed(c.buy) then
				c.buy.armed = nil
				armed = true
			end
		end
		if armed then
			self:RefreshVeil()
		end
	end
end

-- The page follows what changes.
for _, ev in ipairs({ "VEIL_CHANGED", "QUESTS_CHANGED", "CASES_CHANGED", "RUBIES_CHANGED" }) do
	ns.On(ev, function(what)
		local f = A.frame
		if f and f.veil and f.veil:IsShown() and A.mode == "veil" then
			-- (not while a gift opens: its contents first)
			local o = f.veil.opening
			if o and o:IsShown() and o.state == "opening" then
				return
			end
			A:RefreshVeil()
		end
		if A.PaintBadges and f and f:IsShown() then
			A:PaintBadges()
		end
	end)
end


-------------------------------------------------------------------------------
-- (1.15.0, his words of November 12, 4 h 32 and 4 h 43: « En fait tous les objets doivent être en 3D déjà ! Et pour
-- l'ouverture du cadeau il faut que ça en jette » ; « Fait tout en 3D stp ») The Winter Veil in 3D. Every thing of it is a
-- model of the game in a scene of the client (ModelScene): its trees (those of the Winter Veil of Ironforge and Orgrimmar,
-- the firs and pines of the snows: his words of 8 h 17, « faisons ce que le jeu peut permettre », the decorations of the
-- tree gone), the parcels of the Winter Veil and the chests of the game (his words of 8 h 35, « Idem pour les caisses »,
-- the block of ice gone); the effects and the auras of a gift are the spells of the game, drawn by the game itself (their
-- visual kits worn by the invisible creature of the game: V3.Kit). The shop, the gift prepared, the tree and the opening
-- of a gift (on the whole screen) are drawn with them. A client without model scenes keeps the drawings of before.
-------------------------------------------------------------------------------
A.V3 = A.V3 or {}
do
	local V3 = A.V3
	local cos, sin, sqrt, abs, max, min, random = math.cos, math.sin, math.sqrt, math.abs, math.max, math.min, math.random
	local FOV = 0.7
	V3.FOV = FOV
	V3.boxes = V3.boxes or {}
	V3.bad = V3.bad or {}
	V3.EMPTY = {}
	local EMPTY = V3.EMPTY
	local function Unit(x, y, z)
		local l = sqrt(x * x + y * y + z * z)
		return x / l, y / l, z / l
	end
	-- (the light of the cards of Curator, UI/Card.lua: from behind the camera, a little from above and from its left)
	local LX, LY, LZ = Unit(-1, 0.45, -0.55)
	V3.AMB, V3.DIF = { 0.74, 0.74, 0.8 }, { 0.8, 0.77, 0.7 }

	-- Whether this client has model scenes (asked once; ns.db.veil2d: the drawings of before).
	function V3.On()
		if ns.db and ns.db.veil2d then
			return false
		end
		if V3.has == nil then
			local ok, sc = pcall(CreateFrame, "ModelScene", nil, UIParent)
			V3.has = (ok and sc and sc.CreateActor and sc.SetCameraPosition) and true or false
			if ok and sc then
				sc:Hide()
			end
		end
		return V3.has
	end

	-- Its light: from behind a camera at that angle (around the scene), its colours.
	function V3.Light(sc, angle, amb, dif)
		local a = angle or sc.camA or 0
		local c, s = cos(a), sin(a)
		pcall(sc.SetLightVisible, sc, true)
		pcall(sc.SetLightType, sc, (Enum and Enum.ModelLightType and Enum.ModelLightType.Directional) or 0)
		pcall(sc.SetLightDirection, sc, LX * c - LY * s, LX * s + LY * c, LZ)
		amb, dif = amb or sc.amb or V3.AMB, dif or sc.dif or V3.DIF
		pcall(sc.SetLightAmbientColor, sc, amb[1], amb[2], amb[3])
		pcall(sc.SetLightDiffuseColor, sc, dif[1], dif[2], dif[3])
	end

	-- A scene (nil: none on this client), over its parent: its light, its camera, its actors kept to be used again.
	function V3.Scene(parent, level)
		if not V3.On() then
			return nil
		end
		local ok, sc = pcall(CreateFrame, "ModelScene", nil, parent)
		if not (ok and sc and sc.CreateActor) then
			return nil
		end
		sc:SetFrameLevel(level or (parent:GetFrameLevel() + 1))
		pcall(sc.SetCameraNearClip, sc, 0.05)
		pcall(sc.SetCameraFarClip, sc, 3000)
		pcall(sc.SetAllowOverlappedModels, sc, true)
		pcall(sc.SetCameraFieldOfView, sc, FOV)
		sc.fov, sc.pool, sc.t, sc.spinA = FOV, {}, 0, 0
		V3.Light(sc, 0)
		pcall(sc.EnableMouse, sc, false)
		CuratorOctoFull.SetScript(sc, "OnUpdate", V3.Update)
		return sc
	end

	local RESET = { "at", "yaw", "k", "g", "want", "wantH", "nat", "fx", "anchor", "alpha", "spins", "life", "age", "fin", "fout",
		"bob", "bobF", "ph", "pulse", "jit", "jx", "jy", "lift", "pitch", "role", "tag", "box", "pending", "shown", "alts", "ai",
		"born", "dirty", "faded", "kit", "once", "nobox", "after", "anim" }

	local function NewActor(sc)
		local ok, a = pcall(sc.CreateActor, sc, nil, "ModelSceneActorTemplate")
		if not (ok and a) then
			ok, a = pcall(sc.CreateActor, sc)
		end
		return (ok and a) or nil
	end

	-- (the spell of the game it wore, taken off)
	local function KitOff(a)
		if a.kitOn then
			a.kitOn = nil
			pcall(a.SetSpellVisualKit, a, 0, false)
		end
	end
	V3.KitOff = KitOff

	-- Its actors all put away.
	function V3.Clear(sc)
		for _, a in ipairs(sc.pool) do
			if a.busy then
				a.busy = false
				KitOff(a)
				pcall(a.Hide, a)
			end
		end
	end

	-- A free actor of the scene, what it did forgotten; one that shows that model already first (it comes back at once).
	function V3.Get(sc, key)
		local a
		if key then
			for _, x in ipairs(sc.pool) do
				if not x.busy and x.key == key then
					a = x
					break
				end
			end
		end
		if not a then
			for _, x in ipairs(sc.pool) do
				if not x.busy then
					a = x
					break
				end
			end
		end
		if not a then
			a = NewActor(sc)
			if not a then
				return nil
			end
			sc.pool[CuratorOctoFull.Length(sc.pool) + 1] = a
		end
		KitOff(a)
		for _, f in ipairs(RESET) do
			a[f] = nil
		end
		a.busy = true
		return a
	end

	function V3.Free(a)
		if a then
			a.busy = false
			KitOff(a)
			pcall(a.Hide, a)
		end
	end

	local function Key(m)
		if type(m) == "table" then
			return "d" .. tostring(m.display)
		end
		return "f" .. tostring(m)
	end
	V3.Key = Key

	-- Its model: a file of the game (a number) or a creature ({ display = n }).
	function V3.SetModel(a, m)
		local key = Key(m)
		if a.key == key then
			return
		end
		a.key = key
		pcall(a.ClearModel, a)
		if type(m) == "table" then
			if m.display then
				pcall(a.SetModelByCreatureDisplayID, a, m.display)
			end
		elseif type(m) == "number" then
			pcall(a.SetModelByFileID, a, m)
		end
		pcall(a.SetAnimation, a, 0)
	end

	-- Its box once the client has it: its two corners, as large as the model is (nil: not yet, or none).
	local GETTERS = { "GetActiveBoundingBox", "GetMaxBoundingBox" }
	local function BoxOf(a)
		for _, getter in ipairs(GETTERS) do
			local fn = a[getter]
			if fn then
				local ok, x1, y1, z1, x2, y2, z2 = pcall(fn, a)
				if ok and type(x1) == "table" and type(y1) == "table" then
					local lo, hi = x1, y1
					x1, y1, z1, x2, y2, z2 = lo.x, lo.y, lo.z, hi.x, hi.y, hi.z
				end
				if ok and type(x1) == "number" and type(y1) == "number" and type(z1) == "number" and type(x2) == "number"
					and type(y2) == "number" and type(z2) == "number" then
					local dx, dy, dz = x2 - x1, y2 - y1, z2 - z1
					local m = max(dx, dy, dz)
					if m > 0.03 and m < 3000 and dx >= 0 and dy >= 0 and dz >= 0 then
						return { x1, y1, z1, x2, y2, z2 }
					end
				end
			end
		end
	end
	V3.BoxOf = BoxOf

	-- An actor whose model came: its size (as it was asked: its radius, or its height), shown. false: not yet.
	function V3.Settle(sc, a)
		local okL, loaded = pcall(a.IsLoaded, a)
		loaded = okL and loaded
		local box
		if loaded then
			box = V3.boxes[a.key] or BoxOf(a)
			if box then
				V3.boxes[a.key] = box
			end
		end
		local age = sc.t - (a.born or sc.t)
		if not loaded then
			-- (the creature that wears a spell: its spell put on all the same after a moment)
			if age < (a.kit and 0.6 or 1.5) then
				return false
			end
			if not a.kit then
				-- (not loaded: the next model of its list)
				V3.bad[a.key] = true
				if a.alts and (a.ai or 1) < CuratorOctoFull.Length(a.alts) then
					a.ai = (a.ai or 1) + 1
					V3.SetModel(a, a.alts[a.ai])
					a.born = sc.t
					return false
				end
			end
		elseif not box and not a.fx and not a.kit and age < 0.6 then
			return false
		end
		local nat = a.nat or 1
		local r0
		if box then
			if a.wantH then
				r0 = box[6] - box[3]
			else
				r0 = max(box[4] - box[1], box[5] - box[2], box[6] - box[3]) / 2
			end
			-- (an effect: its box only when it is near what it should be; its particles are not in it)
			if a.fx then
				local guess = a.wantH and nat * 2 or nat
				local ratio = r0 / guess
				if ratio < 0.25 or ratio > 4 then
					r0, box = nil, nil
				end
			end
		end
		if a.want or a.wantH then
			local base = r0 or (a.wantH and nat * 2 or nat)
			a.k = min(400, max(0.003, (a.wantH or a.want) / max(0.01, base)))
		end
		a.box = box
		a.pending = nil
		a.shown = 0
		V3.Apply(sc, a)
		-- (its animation, once its model came: an aura as it stays, never as it forms)
		if a.anim then
			pcall(a.SetAnimation, a, a.anim)
		end
		-- (the spell of the game it wears: the game draws it now)
		if a.kit then
			a.kitOn = true
			pcall(a.SetSpellVisualKit, a, a.kit, a.once and true or false)
		end
		if sc.onSettle then
			sc.onSettle(sc, a)
		end
		-- (what waited for it to be measured)
		local after = a.after
		if after then
			a.after = nil
			after(sc, a)
		end
		return true
	end

	-- Where it is drawn: its point (its bottom, or its middle), turned, the scene turning, bobbing, trembling.
	function V3.Apply(sc, a)
		if a.pending or not a.at then
			return
		end
		local k = (a.k or 1) * (a.g or 1)
		if a.pulse then
			k = k * (1 + a.pulse * sin(sc.t * 1.8 + (a.ph or 0)))
		end
		local yaw = a.yaw or 0
		local x, y, z = a.at[1], a.at[2], a.at[3]
		local s0 = sc.spinA or 0
		if a.spins and s0 ~= 0 then
			local cx, cy = sc.spinX or 0, sc.spinY or 0
			local dx, dy = x - cx, y - cy
			local c2, s2 = cos(s0), sin(s0)
			x, y = cx + dx * c2 - dy * s2, cy + dx * s2 + dy * c2
			yaw = yaw + s0
		end
		local b = (not a.nobox) and a.box
		if b then
			local ox, oy = -(b[1] + b[4]) / 2 * k, -(b[2] + b[5]) / 2 * k
			local c, s = cos(yaw), sin(yaw)
			x, y = x + ox * c - oy * s, y + ox * s + oy * c
			if a.anchor == "center" then
				z = z - (b[3] + b[6]) / 2 * k
			else
				z = z - b[3] * k
			end
		end
		if a.bob then
			z = z + sin(sc.t * (a.bobF or 1.4) + (a.ph or 0)) * a.bob
		end
		x, y, z = x + (a.jx or 0), y + (a.jy or 0), z + (a.lift or 0)
		if x ~= x or y ~= y or z ~= z or k ~= k then
			return
		end
		pcall(a.SetPosition, a, x, y, z)
		pcall(a.SetYaw, a, yaw)
		if a.pitch then
			pcall(a.SetPitch, a, a.pitch)
		end
		pcall(a.SetScale, a, max(0.0005, k))
	end

	-- Every frame of a scene: its models settled when they come, faded in, their lives, their movements; then its own.
	function V3.Update(sc, e)
		e = min(e or 0, 0.1)
		sc.t = sc.t + e
		local spinning = sc.spin and sc.spin ~= 0
		if spinning then
			sc.spinA = (sc.spinA or 0) + e * sc.spin
		end
		for _, a in ipairs(sc.pool) do
			if a.busy then
				if a.pending then
					V3.Settle(sc, a)
				else
					if a.life then
						a.age = (a.age or 0) + e
						if a.age >= a.life then
							a.busy = false
							KitOff(a)
							pcall(a.Hide, a)
						else
							local fin, fout = a.fin or 0.15, a.fout or 0.6
							local al = min(1, a.age / fin, (a.life - a.age) / fout)
							pcall(a.SetAlpha, a, max(0, al) * (a.alpha or 1))
						end
					elseif a.faded then
						a.faded = a.faded - e
						if a.faded <= 0 then
							a.busy = false
							KitOff(a)
							pcall(a.Hide, a)
						else
							pcall(a.SetAlpha, a, (a.alpha or 1) * a.faded / 0.4)
						end
					elseif a.shown and a.shown < 1 then
						a.shown = min(1, a.shown + e / 0.25)
						pcall(a.SetAlpha, a, a.shown * (a.alpha or 1))
					end
					if a.busy and ((spinning and a.spins) or a.bob or a.jit or a.pulse or a.dirty) then
						if a.jit then
							a.jx, a.jy = (random() - 0.5) * a.jit, (random() - 0.5) * a.jit
						end
						a.dirty = nil
						V3.Apply(sc, a)
					end
				end
			end
		end
		if sc.tick then
			sc.tick(sc, e)
		end
		if not V3.cal and (sc.camStill or 0) >= 2 then
			V3.Calibrate(sc)
		end
	end

	-- A model in a scene: m a file, a creature, or a list of them (the first the client has); x, y, z its bottom (its
	-- middle: o.anchor "center"); size its radius (its height: o.h); o.fx an effect of the game (its size guessed when the
	-- client gives none: V3.NAT); o.k a scale as it is; o.nobox: its own origin at x, y, z (a spell model, worn where the
	-- creature would wear it); o.anim: its animation; o.life, o.spins, o.bob, o.pulse, o.jit, o.yaw, o.alpha.
	function V3.Put(sc, m, x, y, z, size, o)
		if not sc then
			return nil
		end
		o = o or EMPTY
		if type(m) == "function" then
			m = m()
		end
		local alts
		if type(m) == "table" and not m.display then
			alts = {}
			for _, x2 in ipairs(m) do
				if not V3.bad[Key(x2)] then
					alts[CuratorOctoFull.Length(alts) + 1] = x2
				end
			end
			if CuratorOctoFull.Length(alts) == 0 then
				alts = m
			end
		end
		local first = alts and alts[1] or m
		if first == nil then
			return nil
		end
		local a = V3.Get(sc, Key(first))
		if not a then
			return nil
		end
		a.alts, a.ai = alts, 1
		V3.SetModel(a, first)
		a.anim, a.nobox = o.anim, o.nobox
		if o.anim then
			pcall(a.SetAnimation, a, o.anim)
		end
		a.at = { x or 0, y or 0, z or 0 }
		a.yaw = o.yaw or 0
		a.anchor = o.anchor or "bottom"
		a.fx = o.fx
		a.nat = o.nat or (type(first) == "number" and V3.NAT and V3.NAT[first]) or 1
		if size then
			if o.h then
				a.wantH = size
			else
				a.want = size
			end
		end
		a.k = o.k
		a.alpha = o.alpha or 1
		a.spins = o.spins
		a.life, a.age, a.fin, a.fout = o.life, 0, o.fin, o.fout
		a.bob, a.bobF, a.ph, a.pulse, a.jit, a.pitch = o.bob, o.bobF, o.ph or random() * 6, o.pulse, o.jit, o.pitch
		a.role, a.tag = o.role, o.tag
		a.born = sc.t
		a.pending = true
		pcall(a.SetAlpha, a, 0)
		pcall(a.SetScale, a, 1)
		pcall(a.SetYaw, a, a.yaw)
		pcall(a.SetPosition, a, a.at[1], a.at[2], a.at[3])
		pcall(a.Show, a)
		-- (a model already seen: at once)
		if V3.boxes[a.key] then
			V3.Settle(sc, a)
		end
		return a
	end

	-- An actor gone softly.
	function V3.Fade(a)
		if a and a.busy and not a.faded then
			a.life = nil
			a.faded = 0.4
		end
	end

	-- (1.15.0, his words of November 12, 8 h 35: « il faut que ça soit utilisable par le jeu uniquement! ») A spell of the
	-- game drawn by the game: its visual kit worn by the invisible creature of the game (as the cinematics of Curator do,
	-- UI/Cinematic.lua), its feet at x, y, z, at that scale (a kit is made for a creature of about two yards and a half: its
	-- feet at 0, its chest at 1.88, its head at 2.53). o.once: played once (an effect, o.life its time on the screen); else
	-- worn for as long as it is there (an aura). o.spins, o.role, o.tag, o.yaw.
	local STALKER = { display = 11686 }
	V3.STALKER = STALKER
	function V3.Kit(sc, kit, x, y, z, s, o)
		if not (sc and type(kit) == "number" and kit > 0) then
			return nil
		end
		o = o or EMPTY
		local a = V3.Get(sc, Key(STALKER))
		if not a then
			return nil
		end
		V3.SetModel(a, STALKER)
		a.at = { x or 0, y or 0, z or 0 }
		a.yaw = o.yaw or 0
		a.k = max(0.02, s or 1)
		a.kit, a.once, a.nobox = kit, o.once and true or false, true
		a.alpha = o.alpha or 1
		a.spins = o.spins
		a.life, a.age, a.fin, a.fout = o.life, 0, o.fin or 0.08, o.fout or 0.6
		a.role, a.tag = o.role, o.tag
		a.born = sc.t
		a.pending = true
		pcall(a.SetAlpha, a, 0)
		pcall(a.SetScale, a, a.k)
		pcall(a.SetPosition, a, a.at[1], a.at[2], a.at[3])
		pcall(a.Show, a)
		if V3.boxes[a.key] then
			V3.Settle(sc, a)
		end
		return a
	end

	-- How high the middle of the parcel of the scene is above its feet (half its height, once it is measured; the last
	-- one measured when it is gone, opened; else half its radius r).
	function V3.Mid(sc, r)
		local p = sc and sc.parcel
		if p and p.busy and not p.pending and p.box and p.at then
			local k = (p.k or 1) * (p.g or 1)
			sc.lastMid = max(0.05, (p.box[6] - p.box[3]) * k / 2)
			return sc.lastMid
		end
		return (sc and sc.lastMid) or (r or 1) * 0.5
	end

	-- A spell of Discovery.lua (an effect or an aura: its kit, its scale k and where it goes on a parcel of radius r whose
	-- feet are at x, y, z: at 0 on the ground, 1 its middle, 2 its top; h: the height of the spell on the creature) in a
	-- scene. o.k: its size again (the small scenes).
	function V3.Spell(sc, def, x, y, z, r, o, mid)
		if not (def and def.kit) then
			return nil
		end
		o = o or EMPTY
		r = r or 1
		local s = (def.k or 1) * r * (o.k or 1)
		mid = mid or V3.Mid(sc, r)
		return V3.Kit(sc, def.kit, x, y, (z or 0) + (def.at or 0) * mid - (def.h or 0) * s, s, o)
	end

	-- (his words of November 12, 9 h 28: « Les sorts de barrière il faut mettre l'animation idle ») An aura of Discovery.lua
	-- worn by a parcel: the models of its spell (def.m), each where the creature would wear it, in its animation as it
	-- stays (Hold: the barrier standing, not forming again and again); a spell without them, its kit. Its actors.
	function V3.Aura(sc, def, x, y, z, r, o, mid)
		if not (def and def.m) then
			return { V3.Spell(sc, def, x, y, z, r, o, mid) }
		end
		o = o or EMPTY
		r = r or 1
		local s = (def.k or 1) * r * (o.k or 1)
		mid = mid or V3.Mid(sc, r)
		local feet = (z or 0) + (def.at or 0) * mid - (def.h or 0) * s
		local out = {}
		for _, part in ipairs(def.m) do
			local a = V3.Put(sc, part[1], x, y, feet + (part[2] or 0) * s, nil, { k = s, fx = true, nobox = true, anim = part[3] or 0,
				spins = o.spins, role = o.role, tag = o.tag, alpha = o.alpha, yaw = o.yaw, life = o.life, fin = o.fin, fout = o.fout })
			if a then
				out[CuratorOctoFull.Length(out) + 1] = a
			end
		end
		return out
	end

	-- The camera around a point: its distance on the ground, its height above the point, its angle; looking at the point
	-- (the light behind it: sc.lightFollow).
	function V3.Camera(sc, tx, ty, tz, dist, height, angle)
		local px, py, pz = tx + dist * cos(angle), ty + dist * sin(angle), tz + height
		local yaw = math.atan2(ty - py, tx - px)
		local pitch = math.atan2(height, dist)
		pcall(sc.SetCameraPosition, sc, px, py, pz)
		pcall(sc.SetCameraOrientationByYawPitchRoll, sc, yaw, pitch, 0)
		local fx, fy, fz = cos(-pitch) * cos(yaw), cos(-pitch) * sin(yaw), sin(-pitch)
		local rl = max(1e-6, sqrt(fx * fx + fy * fy))
		local rx, ry = fy / rl, -fx / rl
		sc.cam = { px, py, pz, fx, fy, fz, rx, ry, 0, ry * fz, -rx * fz, rx * fy - ry * fx }
		sc.camA = angle
		sc.camD = sqrt(dist * dist + height * height)
		-- (still since the frame before: the screen can be read)
		local last = sc.camLast
		if last and abs(last[1] - px) < 1e-4 and abs(last[2] - py) < 1e-4 and abs(last[3] - pz) < 1e-4 and abs(last[4] - yaw) < 1e-5
			and abs(last[5] - pitch) < 1e-5 then
			sc.camStill = (sc.camStill or 0) + 1
		else
			sc.camLast = { px, py, pz, yaw, pitch }
			sc.camStill = 0
		end
		if sc.lightFollow and abs((sc.lightA or 1e9) - angle) > 0.02 then
			sc.lightA = angle
			V3.Light(sc, angle)
		end
	end

	-- How large one unit is at a distance of one, in points of the scene (the rule of the game: its field of view spans
	-- the diagonal; corrected as the cards of Curator measured it on this screen: UI/Card.lua).
	function V3.K(sc)
		local w, h = sc:GetWidth() or 0, sc:GetHeight() or 0
		return sqrt(w * w + h * h) / (2 * math.tan((sc.fov or FOV) / 2)) * (V3.cal or (ns.Creatures and ns.Creatures.cal) or 1)
	end

	-- How the scenes of this client project, read once on the screen (as UI/Card.lua reads it): the point the camera looks
	-- at and two points above and below it, the camera still since the frame before. The answer may come from 0 to 1, from
	-- the middle in pixels, or from a corner in points or in pixels: the middle tells which. Kept when it is not far from
	-- the rule.
	function V3.Calibrate(sc)
		if V3.cal or (V3.calTries or 0) >= 8 or not (sc.cam and sc.camD and sc.Project3DPointTo2D) then
			return false
		end
		local w, h = sc:GetWidth() or 0, sc:GetHeight() or 0
		if w < 60 or h < 60 then
			return false
		end
		V3.calTries = (V3.calTries or 0) + 1
		local c, d = sc.cam, sc.camD
		local tx, ty, tz = c[1] + c[4] * d, c[2] + c[5] * d, c[3] + c[6] * d
		local sep = d * 0.05
		local function P(k)
			local ok, px, py = pcall(sc.Project3DPointTo2D, sc, tx + c[10] * sep * k, ty + c[11] * sep * k, tz + c[12] * sep * k)
			if ok and type(px) == "number" and type(py) == "number" and px == px and py == py then
				return px, py
			end
		end
		local xc, yc = P(0)
		local _, yt = P(1)
		local _, yb = P(-1)
		local unit
		if xc and yc and yt and yb then
			if xc > 0.4 and xc < 0.6 and yc > 0.4 and yc < 0.6 then
				unit = 1 / h
			elseif abs(xc) < 0.05 and abs(yc) < 0.05 then
				unit = CuratorOctoFull.GetEffectiveScale(sc)
			elseif xc > 0 and yc > 0 then
				local ux2, uy2 = xc / (w / 2), yc / (h / 2)
				if abs(ux2 - uy2) / uy2 < 0.06 then
					unit = uy2
				end
			end
		end
		if not unit then
			return false
		end
		local rule = sqrt(w * w + h * h) / (2 * math.tan((sc.fov or FOV) / 2))
		local K = abs(yt - yb) / unit * d / (2 * sep)
		if K > rule / 3 and K < rule * 3 then
			V3.cal = K / rule
			V3.calN = (V3.calN or 0) + 1
			return true
		end
		return false
	end

	-- A point of the scene on the screen: from the middle of the scene, in points; its depth (nil: behind the camera).
	function V3.Project(sc, x, y, z)
		local c = sc.cam
		if not c then
			return nil
		end
		local dx, dy, dz = x - c[1], y - c[2], z - c[3]
		local depth = dx * c[4] + dy * c[5] + dz * c[6]
		if depth <= 0.05 then
			return nil
		end
		local K = V3.K(sc)
		return (dx * c[7] + dy * c[8] + dz * c[9]) / depth * K, (dx * c[10] + dy * c[11] + dz * c[12]) / depth * K, depth
	end

	-- The distance at which a ball of radius r fills that share of the height (or of the width, if narrower) of the scene.
	function V3.Fit(sc, r, share)
		local h = min(sc:GetHeight() or 100, sc:GetWidth() or 100)
		return r * V3.K(sc) / max(1, h * (share or 0.8) / 2)
	end

	-- Its middle and its radius in the scene, once it is measured (else what it was asked).
	function V3.Bounds(a)
		if not a or not a.at then
			return 0, 0, 1, 1
		end
		local x, y, z = a.at[1], a.at[2], a.at[3]
		local k = (a.k or 1) * (a.g or 1)
		local b = (not a.pending) and a.box
		if b then
			local r = max(b[4] - b[1], b[5] - b[2], b[6] - b[3]) / 2 * k
			local hz = (b[6] - b[3]) * k
			if a.anchor == "center" then
				return x, y, z, r
			end
			return x, y, z + hz / 2, r
		end
		local r = a.want or (a.wantH and a.wantH / 2) or 1
		if a.anchor == "center" then
			return x, y, z, r
		end
		return x, y, z + r, r
	end
end

-------------------------------------------------------------------------------
-- The models of the game: their files (a list: the first the client has). (His words of November 12, 8 h 17 and 8 h 35:
-- the trees of the game, the parcels of the Winter Veil of the game, its chests; nothing put together by hand any more.)
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local F = {
		treeA = 199615, treeAW = 199616, treeH = 199617, treeMA = 199618, treeMH = 199619, treeS = 201146,
		pineDM = { 203255, 203256 }, firElwynn = { 189923, 189924 }, pineSilver = { 203977, 203979 }, snowDM = { 203285, 203286 },
		snowIF = { 203257, 203285 }, firWS = { 202857, 202858 }, firWS2 = { 202858, 202857 },
		-- (the parcels of the Winter Veil under the trees of the cities: xmasgift01 to 06)
		gift = { 199604, 199605, 199606, 199607, 199608, 199609 },
		-- (the chests: chest01, chest02, chest03, chest04, chest01b, chest01c, g_chestahnqiraj)
		chest = { 196976, 196979, 196982, 196987, 196988, 196989, 200952 },
		goldL = 200135, goldM = 200136, goldS = 200137,
	}
	V3.F = F
	local function Horde()
		return UnitFactionGroup and UnitFactionGroup("player") == "Horde"
	end
	V3.Horde = Horde
	-- (spells are not models any more: Discovery.lua, their kits; kept empty for what asks)
	V3.NAT, V3.IS_FX = {}, {}

	-- The things: m its model (a list: the first the client has); h sized by its height (a tree), else by its radius. The
	-- trees (ns.Veil.TREES, in its order): the Winter Veil Tree of the faction, the little one, the firs and pines of Dun
	-- Morogh, Elwynn, Silverpine and Winterspring, the tree of the other side, the great trees of the Winter Veil; the
	-- parcels of the Winter Veil, the chests of the game (ns.Veil.WRAPS).
	local ITEM = {
		t1 = { m = function() return Horde() and F.treeMH or F.treeMA end, h = true },
		t2 = { m = F.treeS, h = true }, t3 = { m = F.pineDM, h = true }, t4 = { m = F.firElwynn, h = true },
		t5 = { m = F.pineSilver, h = true }, t6 = { m = F.snowDM, h = true }, t7 = { m = F.snowIF, h = true },
		t8 = { m = F.firWS, h = true }, t9 = { m = F.firWS2, h = true },
		t10 = { m = function() return Horde() and F.treeMA or F.treeMH end, h = true },
		t11 = { m = F.treeAW, h = true }, t12 = { m = F.treeA, h = true }, t13 = { m = F.treeH, h = true },
	}
	for i, m in ipairs(F.gift) do
		ITEM["cp" .. i] = { m = m, wrap = "parcel" }
	end
	for i, m in ipairs(F.chest) do
		ITEM["ck" .. i] = { m = m, wrap = "chest" }
	end
	V3.ITEM = ITEM
	-- (the seal of a gift: the Holy Light of the game coming down on its parcel)
	V3.SEAL = { kit = 154, k = 0.6, at = 2, h = 2.53, snd = 1430 }
end

-------------------------------------------------------------------------------
-- A thing drawn: its model; a parcel with its auras; the effects of an opening (spells of the game: V3.Spell)
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local cos, sin, max, random = math.cos, math.sin, math.max, math.random

	-- (the branches of a tree: from low to top of its height, its radius at low; measured when the client gives its box)
	V3.PROFILE = { low = 0.1, top = 0.95, r0 = 0.38 }

	-- A point on the branches of a tree of height H standing at x, y, z: at that share of its height, at that angle.
	function V3.OnTree(prof, H, x, y, z, zf, angle, out)
		local p = prof or V3.PROFILE
		local u = (zf - p.low) / (p.top - p.low)
		local r = max(0, 1 - u) * p.r0 * H * (out or 1)
		return x + r * cos(angle), y + r * sin(angle), z + zf * H, r
	end

	-- A thing in a scene at x, y, z (its bottom), size (its radius, or its height), turned (yaw). o.spins: turning with the
	-- scene. Its actor, all of its actors.
	function V3.Thing(sc, id, x, y, z, size, yaw, o)
		local it = V3.ITEM[id]
		if not (sc and it) then
			return nil, {}
		end
		o = o or V3.EMPTY
		-- (1.15.3: a tree the client gives no size of, as tall as the trees of the game are, about 14 yards: never a giant)
		local a = V3.Put(sc, it.m, x, y, z, size, { spins = o.spins, yaw = yaw, h = it.h, anchor = it.c and "center" or nil,
			nat = it.h and 7 or nil })
		if a then
			a.role = o.role
		end
		return a, { a }
	end

	-- A parcel with its auras (its wrapping, its auras: their ids), at x, y, z, its radius r: its first actor, all of them
	-- (its auras added once the parcel is measured: worn at its middle), whether it breathes, whether it trembles (no
	-- aura does that any more: false, false). o.main: the parcel of the scene (its effects go where it is).
	function V3.Parcel(sc, w, au, x, y, z, r, o)
		o = o or V3.EMPTY
		local main, all = V3.Thing(sc, w, x, y, z, r, o.yaw or 0.4, o)
		if o.main ~= false then
			sc.parcel = main
		end
		local V = ns.Veil
		local defs = {}
		for _, id in ipairs(au or {}) do
			local d = V.Item(id)
			if d and d.cat == "aura" then
				defs[CuratorOctoFull.Length(defs) + 1] = d
			end
		end
		if CuratorOctoFull.Length(defs) > 0 then
			local function Wear(s, p)
				local mid = r * 0.5
				if p and p.box then
					mid = max(0.05, (p.box[6] - p.box[3]) * (p.k or 1) / 2)
				end
				for _, d in ipairs(defs) do
					for _, a in ipairs(V3.Aura(s, d, x, y, z, r, { spins = o.spins, role = "aura", tag = d.id }, mid)) do
						all[CuratorOctoFull.Length(all) + 1] = a
					end
				end
			end
			if main and main.pending then
				main.after = Wear
			else
				Wear(sc, main)
			end
		end
		return main, all, false, false
	end

	-- An effect of an opening (its number in V.FX) in a scene, on the parcel there (its feet at x, y, z, its radius r);
	-- on the screen so long. Its sound, the game's.
	function V3.Effect(sc, n, x, y, z, r, life, quiet, o)
		local d = ns.Veil.FX[n]
		if not (sc and d) then
			return nil
		end
		o = o or V3.EMPTY
		local a = V3.Spell(sc, d, x, y, z, r, { once = true, life = life or 4, k = o.k or sc.fxk, yaw = random() * 6.283, role = "fx", tag = d.id })
		if not quiet and d.snd and d.snd > 0 then
			A.VeilFx.Sound({ d.snd })
		end
		return a
	end

	-- Its effects one after the other (ids x1...), from now, step seconds apart; those still to come forgotten when the
	-- owner is (ns.CancelOwner).
	function V3.PlayFx(sc, list, x, y, z, r, step, owner)
		for i, id in ipairs(list or {}) do
			local i, id = i, id; local n = tonumber(CuratorOctoFull.Match(tostring(id), "%d+"))
			if n then
				ns.Delay((i - 1) * (step or 0.45), function()
					if sc:IsVisible() then
						V3.Effect(sc, n, x, y, z, r, 4)
					end
				end, owner or sc)
			end
		end
	end
end

-------------------------------------------------------------------------------
-- A small scene showing one thing turning (the shop, the wrappings, the parcel of the home)
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local F = V3.F

	local function ShowTick(sc)
		local _, _, cz, r = V3.Bounds(sc.main)
		local d = V3.Fit(sc, r * (sc.margin or 1.12), 0.92)
		V3.Camera(sc, 0, 0, cz, d, d * (sc.tilt or 0.3), sc.angle or 0.5)
	end

	-- The scene shows that thing (its id), turning.
	function V3.Show(sc, id, o)
		if not sc then
			return
		end
		o = o or V3.EMPTY
		local key = id .. (o.key or "")
		if sc.showing == key then
			return
		end
		sc.showing = key
		V3.Clear(sc)
		local def = V3.ITEM[id]
		sc.spin = o.spin or 0.6
		local size = (def and def.h) and 2 or 1
		sc.main = V3.Thing(sc, id, 0, 0, (def and def.c) and 1 or 0, size, 0, { spins = true })
		sc.tick = ShowTick
		sc.angle = o.angle or 0.5
		ShowTick(sc)
	end
end

-------------------------------------------------------------------------------
-- The shop: each thing in its scene, turning
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local Shop2D = A.RefreshVeilShop

	local function CardScene(c)
		if c.m3 == nil then
			c.m3 = V3.Scene(c, c:GetFrameLevel() + 2) or false
			if c.m3 then
				c.m3:SetPoint("TOPLEFT", 4, -3)
				c.m3:SetPoint("TOPRIGHT", -4, -3)
				c.m3:SetHeight(64)
			end
		end
		return c.m3
	end

	function A:RefreshVeilShop(v)
		Shop2D(self, v)
		if not (V3.On() and v and v.cards) then
			return
		end
		for _, c in ipairs(v.cards) do
			local it = c:IsShown() and c.it or nil
			local sc = it and CardScene(c)
			if sc then
				c.art:Hide()
				if c.model then
					c.model:Hide()
				end
				c.glow:SetAlpha(0.2)
				V3.Show(sc, it.id)
				sc:Show()
			elseif c.m3 then
				c.m3:Hide()
			end
		end
	end
end

-------------------------------------------------------------------------------
-- The gift prepared: its parcel on the right (its wrapping, its auras, its effects tried), its wrappings to choose
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local Gift2D, Play2D, Seal2D = A.RefreshVeilGift, A.VeilPlayOpen, A.VeilSeal

	local function PreviewTick(sc)
		local d = V3.Fit(sc, 1.75, 0.94)
		V3.Camera(sc, 0, 0, 1, d, d * 0.24, 0.45)
	end

	local function Preview(g)
		local pv = g.preview
		if pv.m3 == nil then
			pv.m3 = V3.Scene(pv.scene, pv.scene:GetFrameLevel() + 1) or false
			if pv.m3 then
				pv.m3:SetAllPoints(pv.scene)
				pv.m3.spin = 0.35
				pv.m3.tick = PreviewTick
				-- (the spells a little smaller in this small scene)
				pv.m3.fxk = 0.8
				PreviewTick(pv.m3)
			end
		end
		return pv.m3
	end

	function A:RefreshVeilGift(g, quiet)
		Gift2D(self, g, quiet)
		if not V3.On() then
			return
		end
		local sp = A.VeilSpec()
		local pv = g.preview
		local sc = Preview(g)
		if sc then
			pv.art:Hide()
			pv.shadow:Hide()
			A.VeilFx.Stop(pv.fx, "preview")
			pv.breath = nil
			local key = tostring(sp.w) .. "|" .. table.concat(sp.au or {}, ",")
			if sc.key ~= key then
				sc.key = key
				-- (the effects still playing kept: only the parcel and its auras again)
				for _, a in ipairs(sc.pool) do
					if a.busy and not a.life then
						V3.Free(a)
					end
				end
				V3.Parcel(sc, sp.w, sp.au, 0, 0, 0, 1, { spins = true })
			end
			sc:Show()
		end
		-- its wrappings, each turning
		local wb = g.body and g.body.wrap
		if wb and wb:IsShown() then
			for _, c in ipairs(wb.cells) do
				if c:IsShown() and c.it then
					if c.m3 == nil then
						c.m3 = V3.Scene(c, c:GetFrameLevel() + 1) or false
						if c.m3 then
							c.m3:SetPoint("TOPLEFT", 2, -1)
							c.m3:SetPoint("TOPRIGHT", -2, -1)
							c.m3:SetHeight(c.sceneH or 54)
						end
					end
					if c.m3 then
						c.art:Hide()
						V3.Show(c.m3, c.it.id, { spin = 0.5 })
						c.m3:Show()
					end
				elseif c.m3 then
					c.m3:Hide()
				end
			end
		end
	end

	-- (its effects played on the parcel of the gift prepared: in 3D)
	function A:VeilPlayOpen(x, list, s)
		local g = self.frame and self.frame.veil and self.frame.veil.shop and self.frame.veil.shop.gift
		local pv = g and g.preview
		if V3.On() and pv and x == pv.fx and pv.m3 and pv.m3:IsShown() then
			V3.PlayFx(pv.m3, list, 0, 0, 0, 1, 0.45, pv.m3)
			return
		end
		return Play2D(self, x, list, s)
	end

	-- (sealed: the seal breaking into light on its parcel, in 3D)
	function A:VeilSeal(g, b)
		local before = self.frame and self.frame.veil and self.frame.veil.spec
		Seal2D(self, g, b)
		local pv = g and g.preview
		if V3.On() and before and self.frame.veil.spec == nil and pv and pv.m3 then
			A.VeilFx.Clear(pv.fx)
			V3.Spell(pv.m3, V3.SEAL, 0, 0, 0, 1, { once = true, life = 3 })
		end
	end
end

-------------------------------------------------------------------------------
-- The home: its parcel of the Winter Veil, turning
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local Home2D = A.RefreshVeilHome

	function A:RefreshVeilHome(v)
		Home2D(self, v)
		local xm = v and v.xmas
		if not (xm and V3.On()) then
			return
		end
		if xm.m3 == nil then
			xm.m3 = V3.Scene(xm, xm:GetFrameLevel() + 2) or false
			if xm.m3 then
				CuratorOctoFull.SetSize(xm.m3, 86, 66)
				xm.m3:SetPoint("TOP", 0, -24)
			end
		end
		if xm.m3 then
			xm.gift:Hide()
			xm.glow:SetAlpha(0.45)
			V3.Show(xm.m3, ns.Veil.WRAP0, { spin = 0.5 })
			xm.m3:Show()
		end
	end
end

-------------------------------------------------------------------------------
-- The tree in 3D: the tree of the game chosen, its gifts under it. (His words of November 12, 8 h 17: its decorations
-- gone.) (1.15.3, his words of November 23, 14 h 02: « Améliore de façon significativement le sapin et les cadeaux sous le
-- sapin (car voir image c'est pas beau) », then his choice: « 3D du jeu, scène refaite ».) The tree of the game kept, the
-- scene redone round it: the night painted behind it (Media/VeilNight); the whole tree seen from a little above, never cut
-- by the frame (the camera follows the tree as the client measures it), turning slowly by itself (the mouse turns it too,
-- never closer nor lower); its gifts larger, in a heap before it, each a tag of paper with the name of its friend; the light
-- of their auras on the snow under them (their auras themselves when the gift opens); the warm light of the tree on the
-- snow round its foot, its shadow.
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local cos, sin, max, min, abs = math.cos, math.sin, math.max, math.min, math.abs
	local Build2D, Refresh2D = A.BuildVeilTree, A.RefreshVeilTree
	local H = 10
	-- (its gifts: across the front of the tree, then towards the camera, in shares of the radius of its foot; their size, a
	-- share of the height of the tree)
	-- (28 November, his words: « Pour le cadeau sous le sapin pour noel c'est pas beau regarde. Je veux que le cadeau soit
	-- VRAIMENT sous le sapin et que ça soit bien fait »: a chest far before the tree, by the edge of the scene, as large as a
	-- third of the tree, its tag beside it in the snow) Under the tree now: round its trunk, under its lowest branches (inside
	-- the radius of its foot), on the side of the camera; as large as presents are under a tree; a heap, the nearest a little
	-- smaller, none in another.
	local GIFT3 = { { 0.0, 0.66, 0.08 }, { -0.44, 0.52, 0.072 }, { 0.46, 0.5, 0.072 }, { -0.78, 0.26, 0.065 }, { 0.8, 0.24, 0.065 },
		{ -0.22, 0.92, 0.06 }, { 0.26, 0.94, 0.06 }, { -0.12, 0.28, 0.067 } }
	local NGIFT = CuratorOctoFull.Length(GIFT3)
	-- (where a gift stands on the snow: its place in the heap, the radius of the foot of the tree, the angle of the camera
	-- round it; the heap always on the side of the camera)
	local function Spot(at, R0, ang)
		local fx, fy = cos(ang), sin(ang)
		local rx, ry = -sin(ang), cos(ang)
		return (at[1] * rx + at[2] * fx) * R0, (at[1] * ry + at[2] * fy) * R0
	end
	-- (the camera at first: its angle round the tree; how far it sways by itself; from how high it looks, a share of its
	-- distance)
	local A0, SWAY, RISE = 0.3, 0.14, 0.13
	-- (the night and the warm light of the tree: their colours on the models)
	local AMB, DIF = { 0.56, 0.62, 0.78 }, { 1, 0.88, 0.68 }

	function A:BuildVeilTree(v)
		local was = v.built
		Build2D(self, v)
		if was or not V3.On() then
			return
		end
		local sc = v.scene
		local m3 = V3.Scene(sc, sc:GetFrameLevel() + 1)
		if not m3 then
			return
		end
		sc.m3 = m3
		m3:SetAllPoints(sc)
		m3.lightFollow = true
		m3.amb, m3.dif = AMB, DIF
		m3.prof = { low = V3.PROFILE.low, top = V3.PROFILE.top, r0 = V3.PROFILE.r0 }
		m3.profs = {}
		v.cam3 = { a = A0, t = 0 }
		-- (28 November, his words: « fait en sorte que l'arbre de noel on ne peut pas le bouger »: the mouse turns it no more;
		-- it sways a little by itself)
		-- its gifts: under the mouse where they stand, the light of their auras on the snow, their shadows on it (28 November,
		-- his words: « retirer les petits badge de nom ca peut cacher les cadeaux, de toute façon on a le tooltip »: no tag of
		-- paper any more, its friend's name in its tooltip)
		sc.gifts3 = {}
		sc.aura3 = {}
		sc.shade3 = {}
		for i = 1, NGIFT do
			local i = i; local b = CreateFrame("Button", nil, sc.giftF)
			CuratorOctoFull.SetSize(b, 40, 40)
			b:SetFrameLevel(sc.giftF:GetFrameLevel() + 2 + i)
			b.hl = b:CreateTexture(nil, "BACKGROUND")
			b.hl:SetTexture(MEDIA .. "Glow")
			b.hl:SetBlendMode("ADD")
			b.hl:SetVertexColor(1, 0.85, 0.5)
			b.hl:SetPoint("TOPLEFT", -12, 12)
			b.hl:SetPoint("BOTTOMRIGHT", 12, -12)
			b.hl:SetAlpha(0)
			CuratorOctoFull.SetScript(b, "OnClick", function(self)
				if self.gid then
					A:VeilOpenGift(self.gid)
				end
			end)
			CuratorOctoFull.SetScript(b, "OnEnter", function(self)
				self.hl:SetAlpha(0.5)
				local g = m3.gift3 and m3.gift3[self.i]
				if g and g.actor and g.actor.busy then
					g.actor.lift, g.actor.dirty = g.size * 0.35, true
				end
				A:VeilGiftTooltip(self)
			end)
			CuratorOctoFull.SetScript(b, "OnLeave", function(self)
				self.hl:SetAlpha(0)
				local g = m3.gift3 and m3.gift3[self.i]
				if g and g.actor and g.actor.busy then
					g.actor.lift, g.actor.dirty = 0, true
				end
				GameTooltip:Hide()
			end)
			b.i = i
			b:Hide()
			sc.gifts3[i] = b
			local gl = sc:CreateTexture(nil, "BACKGROUND", nil, -3)
			gl:SetTexture(MEDIA .. "Glow")
			gl:SetBlendMode("ADD")
			gl:Hide()
			sc.aura3[i] = gl
			-- (28 November: its shadow on the snow, under it: it stands on the ground)
			local sh = sc:CreateTexture(nil, "BACKGROUND", nil, -2)
			sh:SetTexture(MEDIA .. "Shadow")
			sh:Hide()
			sc.shade3[i] = sh
		end
		-- (the tree measured: how wide its foot is, its gifts put round it again; how tall it is, the camera on it)
		m3.onSettle = function(s, a)
			if a == s.treeActor and a.box then
				local b, k = a.box, a.k or 1
				s.treeH = max(1, (b[6] - b[3]) * k)
				if s.profs[a.key] == nil then
					local r0 = max(b[4] - b[1], b[5] - b[2]) / 2 * k / H * 0.94
					if r0 > 0.08 and r0 < 0.9 then
						s.profs[a.key] = r0
						if abs(r0 - s.prof.r0) > 0.02 then
							s.rebuild = true
						end
					else
						s.profs[a.key] = false
					end
				end
				s.moved = true
			end
		end
		m3.tick = function(_, e)
			A:VeilTree3DTick(v, e)
		end
	end

	-- (what the tree shows: when it changes, drawn again)
	local function Sig()
		local V = ns.Veil
		local t = V:Tree()
		local parts = { t.k or "", V3.Horde() and "H" or "A", V:Christmas() and "X" or "" }
		local n = 0
		for _, x in ipairs(V:Inbox()) do
			local g = x.g
			if g and not g.o and n < NGIFT then
				n = n + 1
				parts[CuratorOctoFull.Length(parts) + 1] = tostring(x.gid) .. ":" .. tostring(g.w) .. ":" .. table.concat(g.au or {}, ",")
			end
		end
		return table.concat(parts, "|")
	end

	-- The tree and its gifts in their scene.
	function A:VeilTree3DBuild(v)
		local V = ns.Veil
		local m3 = v.scene.m3
		local t = V:Tree()
		local prof = m3.prof
		-- (how wide this tree is, as it was measured)
		local tdef = V3.ITEM[t.k] or V3.ITEM.t1
		local tm = tdef.m
		if type(tm) == "function" then
			tm = tm()
		end
		if type(tm) == "table" then
			tm = tm[1]
		end
		prof.r0 = m3.profs[V3.Key(tm)] or V3.PROFILE.r0
		V3.Clear(m3)
		m3.gift3 = {}
		m3.treeH = nil
		local tree = V.Item(t.k) or V.ITEMS.t1
		local main = V3.Thing(m3, tree.id, 0, 0, 0, H, 0, { prof = prof })
		m3.treeActor = main
		if main and not main.pending and m3.onSettle then
			-- (measured already: at once)
			m3.onSettle(m3, main)
		end
		-- its gifts under it, in a heap round its trunk: across its front, then nearer the camera (28 November: inside the
		-- radius of its foot, under its lowest branches, on the side the camera looks from now)
		local R0 = prof.r0 * H
		m3.R0 = R0
		local ang = (v.cam3 and v.cam3.a) or A0
		-- (a slender tree, smaller presents: never one larger than its foot can take)
		local slim = min(1, max(0.7, prof.r0 / 0.47))
		local ready = V:Christmas()
		local n = 0
		for _, x in ipairs(V:Inbox()) do
			local g = x.g
			if g and not g.o and n < NGIFT then
				n = n + 1
				local at = GIFT3[n]
				local gx, gy = Spot(at, R0, ang)
				local w = V.Item(g.w) or V.ITEMS[V.WRAP0]
				if not w.wrap then
					w = V.ITEMS[V.WRAP0]
				end
				-- (a chest a little larger than a parcel of the Winter Veil)
				local size = at[3] * H * slim * ((w.cat == "parcel") and 1 or 1.08)
				-- (turned towards the camera, each a little its own way)
				local turn = (CuratorOctoFull.Mod((n * 0.61) , 1) - 0.5) * 1.1
				local main3 = V3.Thing(m3, w.id, gx, gy, 0, size, ang + math.pi * 0.5 + turn)
				if main3 and ready then
					main3.pulse = 0.035
				end
				m3.gift3[n] = { gx, gy, size, x.gid, V.Show(g.f), actor = main3, size = size, tint = A.VeilAuraTint(g.au), at = at,
					turn = turn }
			end
		end
	end

	-- (28 November) Its gifts on the side of the camera as it turns round the tree: the tree turns, its presents stay under it
	-- before the eye (never behind its trunk, their tags never over the tree).
	function A:VeilTree3DFollow(v, ang)
		local m3 = v.scene.m3
		local R0 = m3.R0
		if not (m3.gift3 and R0) then
			return
		end
		for _, g in ipairs(m3.gift3) do
			if g.at then
				local gx, gy = Spot(g.at, R0, ang)
				g[1], g[2] = gx, gy
				local a = g.actor
				if a and a.busy and a.at then
					a.at[1], a.at[2] = gx, gy
					a.yaw = ang + math.pi * 0.5 + (g.turn or 0)
					-- (at once, with the camera of this frame; one still coming is placed so when it comes)
					V3.Apply(m3, a)
				end
			end
		end
	end

	function A:RefreshVeilTree(v)
		Refresh2D(self, v)
		local sc = v and v.scene
		local m3 = sc and sc.m3
		if not m3 then
			return
		end
		-- (the drawings of before put away: the tree, its gifts)
		sc.tree:Hide()
		for i, b in ipairs(sc.gifts) do
			A.VeilFx.Stop(sc.fx, "gift" .. i)
			b:Hide()
		end
		m3:Show()
		local sig = Sig()
		if m3.sig ~= sig or m3.rebuild then
			m3.sig, m3.rebuild = sig, nil
			self:VeilTree3DBuild(v)
		end
		for i, b in ipairs(sc.gifts3) do
			local g = m3.gift3[i]
			b.gid = g and g[4] or nil
			CuratorOctoFull.SetShown(b, g ~= nil)
		end
		m3.moved = true
	end

	-- Every frame of the tree: it sways slowly by itself (the mouse moves it no more), the camera on the whole of it; its
	-- gifts under the mouse where they stand; from December 25, a gift that twinkles now and then.
	function A:VeilTree3DTick(v, e)
		local sc = v.scene
		local m3 = sc.m3
		if m3.rebuild then
			m3.rebuild = nil
			m3.sig = nil
			self:RefreshVeilTree(v)
			return
		end
		local c = v.cam3
		c.t = c.t + (e or 0)
		c.a = A0 + SWAY * sin(c.t * 0.16)
		local hz = m3.treeH or H
		local key = string.format(("%.3f %.2f %.1f %.1f %d"), c.a, hz, m3:GetWidth() or 0, m3:GetHeight() or 0, V3.calN or 0)
		if key ~= m3.camKey or m3.moved then
			m3.camKey, m3.moved = key, nil
			-- (the whole tree and the gifts before it, a little room above its top)
			local d = V3.Fit(m3, hz * 0.66, 0.96)
			V3.Camera(m3, 0, 0, hz * 0.38, d, d * RISE, c.a)
			self:VeilTree3DFollow(v, c.a)
			self:VeilTree3DPlace(v)
		end
		-- (from December 25: now and then a gift twinkles)
		if sc.ready and m3.gift3 and CuratorOctoFull.Length(m3.gift3) > 0 then
			c.tw = (c.tw or 0) - (e or 0)
			if c.tw <= 0 then
				c.tw = 0.5 + math.random() * 0.9
				local b = sc.gifts3[math.random(CuratorOctoFull.Length(m3.gift3))]
				if b and b:IsShown() then
					local cx, cy = b:GetCenter()
					local sx, sy = sc:GetCenter()
					if cx and sx then
						local s = b:GetWidth() or 40
						A.VeilFx.Spawn(sc.fx, { tex = "Twinkle", c = { 1, 0.92, 0.7 }, x = cx - sx + (math.random() - 0.5) * s * 0.6,
							y = cy - sy + s * (0.2 + math.random() * 0.3), size = 10, size2 = 26, life = 0.9, spin = 2, fin = 0.25, fout = 0.6, a = 0.9 })
					end
				end
			end
		end
	end

	-- Its gifts under the mouse, the light of their auras, the warm light round the foot of the tree: where they are on the
	-- screen now.
	function A:VeilTree3DPlace(v)
		local sc = v.scene
		local m3 = sc.m3
		local K = V3.K(m3)
		-- (the foot of the tree: its light, its shadow)
		local fx, fy, fd = V3.Project(m3, 0, 0, 0)
		if fx then
			local r = (m3.prof.r0 * H) * K / fd
			sc.warm:ClearAllPoints()
			sc.warm:SetPoint("CENTER", sc, "CENTER", fx, fy + r * 0.1)
			CuratorOctoFull.SetSize(sc.warm, max(120, r * 5.2), max(50, r * 1.7))
			sc.foot:ClearAllPoints()
			sc.foot:SetPoint("CENTER", sc, "CENTER", fx, fy)
			CuratorOctoFull.SetSize(sc.foot, max(80, r * 2.6), max(20, r * 0.6))
		end
		-- (28 November) Each gift: its middle under the mouse, its shadow on the snow under it, the light of its auras there;
		-- the nearest drawn over the others. No tag of paper: they hid the gifts, its tooltip says who sent it.
		local order = {}
		for i, b in ipairs(sc.gifts3) do
			local g = m3.gift3 and m3.gift3[i]
			local gl, sh = sc.aura3[i], sc.shade3 and sc.shade3[i]
			local x, y, depth, bx, by
			if g then
				-- (how tall it is, once the client measured it)
				local a = g.actor
				local hgt = g[3] * 1.6
				if a and a.box and not a.pending then
					hgt = max(0.05, (a.box[6] - a.box[3]) * (a.k or 1))
				end
				x, y, depth = V3.Project(m3, g[1], g[2], hgt * 0.5)
				bx, by = V3.Project(m3, g[1], g[2], 0)
			end
			if x and bx and b.gid then
				local size = max(22, min(110, g[3] * 2.1 * K / depth))
				b:ClearAllPoints()
				b:SetPoint("CENTER", sc, "CENTER", x, y)
				CuratorOctoFull.SetSize(b, size, size)
				b:Show()
				order[CuratorOctoFull.Length(order) + 1] = { b = b, d = depth }
				if sh then
					sh:ClearAllPoints()
					sh:SetPoint("CENTER", sc, "CENTER", bx, by)
					CuratorOctoFull.SetSize(sh, size * 1.35, size * 0.38)
					sh:SetAlpha(0.8)
					sh:Show()
				end
				if g.tint then
					gl:ClearAllPoints()
					gl:SetPoint("CENTER", sc, "CENTER", bx, by)
					CuratorOctoFull.SetSize(gl, size * 2.2, size * 0.9)
					gl:SetVertexColor(g.tint[1], g.tint[2], g.tint[3])
					gl:SetAlpha(0.55)
					gl:Show()
				else
					gl:Hide()
				end
			else
				b:Hide()
				gl:Hide()
				if sh then
					sh:Hide()
				end
			end
		end
		-- (the nearest over the others: its button, its tag)
		table.sort(order, function(p, q)
			return p.d > q.d
		end)
		local base = sc.giftF:GetFrameLevel() + 2
		for rank, o in ipairs(order) do
			if o.b.rank ~= rank then
				o.b.rank = rank
				o.b:SetFrameLevel(base + rank)
			end
		end
	end
end

-------------------------------------------------------------------------------
-- A gift opened, on the whole screen: the room darkens, the parcel comes close, turning in its auras; opened (from
-- December 25), it trembles, the cold or the light gathers, it bursts in a flash; the effects its sender chose, one after
-- the other; then what it held comes, its cards as they are in the collection; the gold of its rubies; fireworks.
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local F = V3.F
	local max, min, random = math.max, math.min, math.random
	local Open2D = A.VeilOpenGift
	local FIN = { s = "shiny", h = "holo", c = "corrupt" }
	local VS = A.VeilFx.S
	local Sound = A.VeilFx.Sound
	local cine
	-- (his words of November 12, 8 h 35: the spells of the game only) What gathers under the parcel (the frost a mage
	-- gathers for its Ice Barrier, the light of the Lightwell of the priests), its burst (the Frost Nova, the Holy Nova, the
	-- light of a level gained), the gold of its rubies (the Blessing of Wisdom): their kits (Discovery.lua: V.FX).
	local CHARGE = { { kit = 199, k = 1, at = 0, h = 0, m = { { 166378, 0, 0 } } }, { kit = 165, k = 0.6, at = 0, h = 0, m = { { 166338, 0, 0 } } } }
	local BURST = { { kit = 160, k = 0.3, at = 0, h = 0, life = 2.6 }, { kit = 3154, k = 0.45, at = 1, h = 0, life = 2.6 },
		{ kit = 6375, k = 0.6, at = 0, h = 0, life = 3.6 } }
	local GOLD = { kit = 4770, k = 0.3, at = 0, h = 0 }
	V3.CHARGE, V3.BURST, V3.GOLD = CHARGE, BURST, GOLD

	local function Ease(u)
		return 1 - (1 - u) ^ 3
	end
	local function Back(u)
		local c = 1.70158
		u = u - 1
		return 1 + (c + 1) * u * u * u + c * u * u
	end
	local function At(f, t, fn)
		local ev = f.ev
		local i = CuratorOctoFull.Length(ev) + 1
		for j, x in ipairs(ev) do
			if x[1] > t then
				i = j
				break
			end
		end
		CuratorOctoFull.Insert(ev, i, { t, fn })
	end

	local Unbox, Boom, Reveal
	local VFX = A.VeilFx

	-- (a texture drawn smooth, turned or made bigger)
	local function Smooth0(t)
		if t.SetSnapToPixelGrid then
			t:SetSnapToPixelGrid(false)
			t:SetTexelSnappingBias(0)
		end
		return t
	end

	local function Build()
		local f = CreateFrame("Frame", "CuratorVeilOpening", UIParent)
		f:SetAllPoints(UIParent)
		f:SetFrameStrata("FULLSCREEN_DIALOG")
		f:SetFrameLevel(40)
		f:EnableMouse(true)
		f:Hide()
		if UISpecialFrames then
			CuratorOctoFull.Insert(UISpecialFrames, "CuratorVeilOpening")
		end
		f.dim = f:CreateTexture(nil, "BACKGROUND", nil, -8)
		f.dim:SetAllPoints()
		CuratorOctoFull.ColorTexture(f.dim, 0, 0.01, 0.03, 1)
		f.room = f:CreateTexture(nil, "BACKGROUND", nil, -7)
		f.room:SetAllPoints()
		f.room:SetTexture(MEDIA .. "CrateRoomVeil1")
		f.room:SetVertexColor(0.3, 0.36, 0.46)
		f.vig = f:CreateTexture(nil, "BACKGROUND", nil, -6)
		f.vig:SetAllPoints()
		f.vig:SetTexture(MEDIA .. "Vignette")
		f.vig:SetVertexColor(0, 0, 0, 1)
		f.spot = f:CreateTexture(nil, "BACKGROUND", nil, -5)
		f.spot:SetTexture(MEDIA .. "Spotlight")
		f.spot:SetBlendMode("ADD")
		f.spot:SetVertexColor(0.6, 0.8, 1, 1)
		CuratorOctoFull.SetSize(f.spot, 1100, 1100)
		f.spot:SetPoint("CENTER", 0, 40)
		-- (1.15.3, his words of November 23, 14 h 02: « Améliore aussi les effets du déballage des cadeaux ») rays of light
		-- behind the parcel, turning slowly: brighter as it gathers, bursting with it
		f.rays = Smooth0(f:CreateTexture(nil, "BACKGROUND", nil, -4))
		f.rays:SetTexture(MEDIA .. "Rays")
		f.rays:SetBlendMode("ADD")
		f.rays:SetVertexColor(1, 0.86, 0.55, 1)
		f.rays:SetPoint("CENTER", 0, 20)
		CuratorOctoFull.SetSize(f.rays, 900, 900)
		f.rays:SetAlpha(0)
		f.sc = V3.Scene(f, f:GetFrameLevel() + 2)
		f.sc:SetAllPoints()
		f.sc.lightFollow = true
		-- (above the scene: the bars of a film, the flash, its words)
		f.top = CreateFrame("Frame", nil, f)
		f.top:SetAllPoints()
		f.top:SetFrameLevel(f:GetFrameLevel() + 10)
		f.barT = f.top:CreateTexture(nil, "BACKGROUND")
		CuratorOctoFull.ColorTexture(f.barT, 0, 0, 0, 1)
		f.barT:SetPoint("TOPLEFT")
		f.barT:SetPoint("TOPRIGHT")
		f.barB = f.top:CreateTexture(nil, "BACKGROUND")
		CuratorOctoFull.ColorTexture(f.barB, 0, 0, 0, 1)
		f.barB:SetPoint("BOTTOMLEFT")
		f.barB:SetPoint("BOTTOMRIGHT")
		f.flash = f.top:CreateTexture(nil, "OVERLAY")
		f.flash:SetAllPoints()
		CuratorOctoFull.ColorTexture(f.flash, 1, 1, 1, 1)
		f.flash:SetBlendMode("ADD")
		f.flash:SetAlpha(0)
		f.title = f.top:CreateFontString(nil, "OVERLAY")
		ns.SetFont(f.title, 30, "OUTLINE")
		f.title:SetTextColor(1, 0.92, 0.75)
		f.title:SetShadowOffset(2, -2)
		f.title:SetShadowColor(0, 0, 0, 1)
		f.title:SetPoint("TOP", 0, -84)
		f.name = A.VeilText(f.top, 16, { 0.84, 0.95, 1 }, "CENTER")
		f.name:SetPoint("TOP", f.title, "BOTTOM", 0, -8)
		f.when = A.VeilText(f.top, 18, { 1, 0.8, 0.5 }, "CENTER")
		f.when:SetPoint("BOTTOM", 0, 156)
		f.done = A.VeilText(f.top, 20, { 0.55, 1, 0.6 }, "CENTER")
		f.done:SetPoint("BOTTOM", 0, 156)
		-- (1.15.3) the particles of Curator over the scene (its sparkles, its confetti, its snow), under what it held
		f.fx = VFX.Host(f.top, 2)
		-- (1.15.3) at the burst: « Merry Winter Veil! » large, between two sprigs of holly
		f.banner = CreateFrame("Frame", nil, f.top)
		CuratorOctoFull.SetSize(f.banner, 10, 10)
		f.banner:SetFrameLevel(f.top:GetFrameLevel() + 6)
		f.banner.text = f.banner:CreateFontString(nil, "OVERLAY")
		ns.SetFont(f.banner.text, 42, "THICKOUTLINE")
		f.banner.text:SetTextColor(1, 0.86, 0.42)
		f.banner.text:SetShadowOffset(3, -3)
		f.banner.text:SetShadowColor(0, 0, 0, 0.9)
		f.banner.text:SetPoint("CENTER")
		local l, r, t, b = VFX.CellOf(13, 4, 4)
		f.banner.left = f.banner:CreateTexture(nil, "OVERLAY")
		f.banner.left:SetTexture(MEDIA .. "VeilFx")
		f.banner.left:SetTexCoord(l, r, t, b)
		CuratorOctoFull.SetSize(f.banner.left, 46, 46)
		f.banner.left:SetPoint("RIGHT", f.banner.text, "LEFT", -4, -2)
		f.banner.right = f.banner:CreateTexture(nil, "OVERLAY")
		f.banner.right:SetTexture(MEDIA .. "VeilFx")
		f.banner.right:SetTexCoord(r, l, t, b)
		CuratorOctoFull.SetSize(f.banner.right, 46, 46)
		f.banner.right:SetPoint("LEFT", f.banner.text, "RIGHT", 4, -2)
		f.banner.glow = f.banner:CreateTexture(nil, "BACKGROUND")
		f.banner.glow:SetTexture(MEDIA .. "Glow")
		f.banner.glow:SetBlendMode("ADD")
		f.banner.glow:SetVertexColor(1, 0.75, 0.35, 0.55)
		f.banner.glow:SetPoint("TOPLEFT", f.banner.left, "TOPLEFT", -30, 30)
		f.banner.glow:SetPoint("BOTTOMRIGHT", f.banner.right, "BOTTOMRIGHT", 30, -30)
		f.banner:Hide()
		-- (what it held: above all)
		f.cards = CreateFrame("Frame", nil, f)
		f.cards:SetAllPoints()
		f.cards:SetFrameLevel(f:GetFrameLevel() + 20)
		f.holders = {}
		f.ui = CreateFrame("Frame", nil, f)
		f.ui:SetAllPoints()
		f.ui:SetFrameLevel(f:GetFrameLevel() + 40)
		f.open = S.Button(f.ui, L["Open"], 240, 36)
		f.open:SetPoint("BOTTOM", 0, 100)
		CuratorOctoFull.SetScript(f.open, "OnClick", function()
			Unbox(f)
		end)
		-- (his words of November 12, 9 h 55: its letter, read once it is opened)
		f.read = S.Button(f.ui, L["Read the letter"], 240, 32)
		f.read:SetPoint("BOTTOM", 0, 100)
		CuratorOctoFull.SetScript(f.read, "OnClick", function()
			if f.g and f.g.l then
				A:VeilReadLetter(f.g.l, f.g.f)
			end
		end)
		f.read:Hide()
		f.close = S.Button(f.ui, L["Close"], 170, 26)
		f.close:SetPoint("BOTTOMRIGHT", -40, 44)
		CuratorOctoFull.SetScript(f.close, "OnClick", function()
			ns.Play(ns.SND.close)
			f:Hide()
		end)
		CuratorOctoFull.SetScript(f, "OnHide", function(self)
			ns.CancelOwner(self)
			self.ev = {}
			VFX.Clear(self.fx)
			self.banner:Hide()
			self.bannerT, self.boomAt = nil, nil
			V3.Clear(self.sc)
			for _, h in ipairs(self.holders) do
				h:Hide()
			end
			self.flash:SetAlpha(0)
			if A.frame and A.frame.veil and A.frame.veil:IsShown() then
				A:RefreshVeil()
			end
		end)
		CuratorOctoFull.SetScript(f, "OnUpdate", function(self, e)
			V3.CineTick(self, e)
		end)
		f.ev = {}
		return f
	end

	-- A place for one thing it held. (His words of November 12, 9 h 28: « il faut que les objets soit vraiment beau car la
	-- carte est belle ok mais pas les boosters et les autres ».) Each thing as Curator draws it everywhere else, never its
	-- icon: a card as it is in the collection, a card of a case (UI/CrateCard.lua), a booster standing (UI/Hud.lua: its
	-- body, its crimped top, the light of its album, its glint; a golden one in gold), a display of boosters in 3D (UI/
	-- Displays.lua), a case in 3D (UI/CrateBox.lua), its rubies as three gems (as the rewards of the levels show them,
	-- UI/Offers.lua); its name under it.
	local GOLDEN, RUBY = { 1, 0.84, 0.35 }, { 1, 0.32, 0.42 }

	local function Holder(f, i)
		local h = f.holders[i]
		if h then
			return h
		end
		h = CreateFrame("Frame", nil, f.cards)
		CuratorOctoFull.SetSize(h, 180, 252)
		h.rays = h:CreateTexture(nil, "BACKGROUND", nil, -2)
		h.rays:SetTexture(MEDIA .. "Rays")
		h.rays:SetBlendMode("ADD")
		h.rays:SetPoint("CENTER")
		h.glow = h:CreateTexture(nil, "BACKGROUND", nil, -1)
		h.glow:SetTexture(MEDIA .. "Glow")
		h.glow:SetBlendMode("ADD")
		h.glow:SetPoint("CENTER")
		h.icon = h:CreateTexture(nil, "ARTWORK")
		h.icon:SetPoint("CENTER", 0, 14)
		h.name = A.VeilText(h, 15, { 1, 1, 1 }, "CENTER", "OUTLINE")
		h.name:SetWidth(220)
		CuratorOctoFull.SetWordWrap(h.name, true)
		h.cards, h.crates, h.objs = {}, {}, {}
		h:Hide()
		f.holders[i] = h
		return h
	end

	-- (a texture drawn smooth: made bigger or turned, never in steps)
	local function Smooth(t)
		if t.SetSnapToPixelGrid then
			t:SetSnapToPixelGrid(false)
			t:SetTexelSnappingBias(0)
		end
		return t
	end

	-- (an object of a place, made once for each kind and size; shown)
	local function Obj(h, key, make)
		local o = h.objs[key]
		if not o then
			o = make()
			h.objs[key] = o
		end
		o:Show()
		return o
	end

	-- (its rubies: three gems of Curator, the biggest in front floating a little, its light twinkling, how many under them)
	local function RubyArt(h, W)
		local k = W / 170
		local o = CreateFrame("Frame", nil, h)
		CuratorOctoFull.SetSize(o, W, W)
		o:SetPoint("CENTER", 0, 14 * k)
		local function Gem(sub, size, x, y, rot)
			local t = Smooth(o:CreateTexture(nil, "ARTWORK", nil, sub))
			t:SetTexture(MEDIA .. "RubyBig")
			CuratorOctoFull.SetSize(t, size * k, size * k)
			t:SetPoint("CENTER", x * k, y * k)
			if rot and t.SetRotation then
				CuratorOctoFull.SetRotation(t, rot)
			end
			return t
		end
		o.back1 = Gem(0, 70, -46, -18, 0.35)
		o.back2 = Gem(0, 64, 48, -22, -0.4)
		o.gem = Gem(1, 118, 0, 8)
		o.shine = Smooth(o:CreateTexture(nil, "ARTWORK", nil, 2))
		o.shine:SetTexture(MEDIA .. "Twinkle")
		o.shine:SetBlendMode("ADD")
		CuratorOctoFull.SetSize(o.shine, 44 * k, 44 * k)
		o.shine:SetPoint("CENTER", -22 * k, 34 * k)
		o.amount = A.VeilText(o, math.max(14, math.floor(26 * k + 0.5)), { 1, 0.9, 0.9 }, "CENTER", "THICKOUTLINE")
		o.amount:SetPoint("CENTER", 0, -66 * k)
		o.t = 0
		CuratorOctoFull.SetScript(o, "OnUpdate", function(self, e)
			self.t = self.t + (e or 0)
			self.gem:SetPoint("CENTER", 0, (8 + math.sin(self.t * 1.6) * 3) * k)
			self.shine:SetAlpha(0.5 + 0.45 * math.sin(self.t * 3.1))
			if self.shine.SetRotation then
				CuratorOctoFull.SetRotation(self.shine, self.t * 0.8)
			end
		end)
		return o
	end

	-- (what a booster of an album is called on its pack: as when it opens, UI/Booster.lua)
	local function PackKind(sr)
		return (sr and (sr.event or sr.limited) and L["Limited edition"]) or (sr and sr.dungeon and L["Special collection"]) or L["Booster"]
	end

	-- (dressed as what it holds)
	local function Dress(h, x, size)
		local MUI = ns.MarketUI
		local W, Hc = unpack(ns.CARD_SIZES[size])
		CuratorOctoFull.SetSize(h, W, Hc)
		CuratorOctoFull.SetSize(h.rays, W * 2.6, W * 2.6)
		CuratorOctoFull.SetSize(h.glow, W * 1.9, Hc * 1.5)
		for _, c in pairs(h.cards) do
			c:Hide()
		end
		for _, c in pairs(h.crates) do
			c:Hide()
		end
		for _, o in pairs(h.objs) do
			if o.SetIdle then
				o:SetIdle(false)
			end
			o:Hide()
		end
		h.icon:Hide()
		h.name:SetText("")
		h.name:ClearAllPoints()
		h.name:SetPoint("TOP", h, "BOTTOM", 0, -6)
		-- (its name as wide as its place among the others, on two lines at most)
		ns.SetFont(h.name, (size == "big" and 15) or (size == "mid" and 13) or 12, "OUTLINE")
		h.name:SetWidth(W + 20)
		h.what = nil
		local it = x.it
		local color = { 1, 0.9, 0.6 }
		if it and it.k == "c" and MUI and MUI.Card(it) then
			local c = h.cards[size]
			if not c then
				c = ns.NewCard(h, size)
				c:SetPoint("CENTER")
				h.cards[size] = c
			end
			local opts = { owned = true, finish = FIN[it.f], corrupt = it.f == "c" and it.cor or nil, pattern = it.pt,
				wear = MUI.WearOf and MUI.WearOf(it) or nil }
			c:SetCard(MUI.Card(it), opts)
			if c.ShowSide then
				c:ShowSide("front")
			end
			if c.SetSlab and MUI.Slab then
				pcall(c.SetSlab, c, MUI.Slab(it))
			end
			c:Show()
			h.what = "card"
			color = MUI.Color(it) or color
		else
			local done = false
			if it and it.k == "w" and ns.CrateCard and ns.CaseDetail and MUI and MUI.CrateRecord then
				done = pcall(function()
					local CD = ns.CaseDetail
					local cc = h.crates[size]
					if not cc then
						cc = ns.CrateCard.New(h, W)
						cc:SetPoint("CENTER")
						h.crates[size] = cc
					end
					local rec = MUI.CrateRecord(it)
					local desc = CD.DescOf(rec)
					if not desc then
						error("no case card")
					end
					cc:Set(CD.PickOf(desc, rec), ns.CrateUI.RANKS)
					local def = ns.Crates and ns.Crates[rec.c]
					cc:SetBack(def and def.art and def.art.back or nil)
					cc:SetLive(true)
					cc:SlabAlpha(1)
					cc:Show()
				end)
				if done then
					h.what = "crate"
					color = MUI.Color(it) or color
				elseif h.crates[size] then
					h.crates[size]:Hide()
				end
			end
			if not done then
				done = pcall(function()
					if x.letter then
						-- its letter: on the paper of the Winter Veil of the game, its first words in ink; a click reads it
						local p = Obj(h, "letter" .. size, function()
							local pw = math.floor(W * 1.18 + 0.5)
							local ph = math.floor(pw * 0.8 + 0.5)
							local o = A.VeilPaper(h, pw, ph)
							o:SetPoint("CENTER", 0, Hc * 0.04)
							o.words = o:CreateFontString(nil, "OVERLAY")
							A.VeilLetterFont(o.words, math.max(9, math.floor(W / 14 + 0.5)))
							o.words:SetPoint("TOPLEFT", pw * 0.1, -ph * 0.11)
							o.words:SetWidth(pw * 0.76)
							o.words:SetJustifyH("LEFT")
							o.words:SetJustifyV("TOP")
							CuratorOctoFull.SetWordWrap(o.words, true)
							o.btn = CreateFrame("Button", nil, o)
							o.btn:SetAllPoints()
							CuratorOctoFull.SetScript(o.btn, "OnEnter", function(self)
								GameTooltip:SetOwner(self, "ANCHOR_TOP")
								GameTooltip:AddLine(L["A click to read it."], 1, 0.9, 0.75)
								GameTooltip:Show()
							end)
							CuratorOctoFull.SetScript(o.btn, "OnLeave", function()
								GameTooltip:Hide()
							end)
							return o
						end)
						local words = string.gsub(x.letter, "\n+", " ")
						if ns.Veil.LetterCount(words) > 90 then
							words = ns.Veil.Letter(string.sub(words, 1, 400)) or ""
							local cut, n = {}, 0
							for ch in CuratorOctoFull.Gmatch(words, "[%z\1-\127\194-\244][\128-\191]*") do
								n = n + 1
								if n > 86 then
									break
								end
								cut[n] = ch
							end
							words = string.gsub(table.concat(cut), "%s+%S*$", "") .. "..."
						end
						p.words:SetText(A.VeilWords(words))
						CuratorOctoFull.SetScript(p.btn, "OnClick", function()
							A:VeilReadLetter(x.letter, x.from)
						end)
						h.name:SetText(string.format(L["A letter from %s"], ns.Veil.Show(x.from) or "?"))
						h.what = "letter"
						color = { 1, 0.9, 0.75 }
					elseif x.rubies then
						-- its rubies
						local r = Obj(h, "rubies" .. size, function()
							return RubyArt(h, W)
						end)
						r.amount:SetText((ns.Rubies and ns.Rubies.Amount) and ns.Rubies.Amount(x.rubies, 14) or (ns.Num and ns.Num(x.rubies) or tostring(x.rubies)))
						h.name:SetText(L["Rubies"])
						h.what = "rubies"
						color = RUBY
					elseif it and (it.k == "b" or it.k == "g") then
						-- a booster standing, the light of its album behind it; a golden one in gold
						local sr = ns.SeriesByKey and ns.SeriesByKey(it.series)
						local p = Obj(h, "pack" .. size, function()
							-- (as tall as a card beside it)
							local o = ns.Hud.Pack(h, math.floor(Hc * 0.5 + 0.5), true)
							o:SetPoint("CENTER", 0, 0)
							o.bob, o.lift0 = 3, 0
							return o
						end)
						p:SetSeries(sr)
						local gold = it.k == "g"
						for _, t in ipairs({ p.body, p.top }) do
							CuratorOctoFull.SetDesaturated(t, gold)
							if gold then
								t:SetVertexColor(GOLDEN[1], GOLDEN[2], GOLDEN[3])
							else
								t:SetVertexColor(1, 1, 1)
							end
						end
						local g = (gold and GOLDEN) or (sr and sr.glow) or color
						p.glow:SetVertexColor(g[1], g[2], g[3])
						p.glow:SetAlpha(gold and 0.5 or 0.36)
						h.name:SetText(gold and L["Golden booster"] or PackKind(sr))
						h.what = gold and "golden" or "pack"
						color = g
					elseif it and it.k == "d" and ns.DisplaysUI then
						-- a display of boosters, in 3D, turning slowly
						local sr = ns.SeriesByKey and ns.SeriesByKey(it.series)
						local b = Obj(h, "display" .. size, function()
							local o = ns.DisplaysUI.Box(h, math.floor(W * 1.2 + 0.5))
							o:SetPoint("CENTER", 0, -Hc * 0.04)
							return o
						end)
						b:SetSeries(sr)
						b:SetCased(it.cased and true or false)
						b:SetIdle(true)
						h.name:SetText(MUI and MUI.Name(it) or "?")
						h.what = "display"
						color = (sr and sr.glow) or GOLDEN
					elseif it and it.k == "x" and ns.CrateBox then
						-- a case, in 3D, turning slowly
						local def = ns.Crates and ns.Crates[it.edition]
						local c = Obj(h, "case" .. size, function()
							local o = ns.CrateBox.New(h, math.floor(W * 1.2 + 0.5))
							o:SetPoint("CENTER", 0, -Hc * 0.04)
							o:SetFrameLevel(h:GetFrameLevel() + 1)
							return o
						end)
						c:SetArt(def and def.art and def.art.box or nil)
						c:Paint()
						c:SetIdle(true)
						h.name:SetText(MUI and MUI.Name(it) or "?")
						h.what = "case"
						color = { 1, 0.72, 0.3 }
					else
						error("nothing of these")
					end
				end)
			end
			if not done then
				-- (anything else: its picture, large, its name)
				for _, o in pairs(h.objs) do
					if o.SetIdle then
						o:SetIdle(false)
					end
					o:Hide()
				end
				local icon, name = "Interface\\Icons\\INV_Holiday_Christmas_Present_01", "?"
				if it and it.k == "f" then
					-- (1.15.3: a buff given: its words, the icon of its kind)
					local d = ns.Veil.BUFF[it.buff]
					name, icon, color = A.VeilBuffName(d), VThingPic({ it = it }).file, A.VeilBuffColor(d) or color
				elseif it and it.k == "k" then
					-- (1.15.3: keys of an edition, from the Christmas Market)
					name, icon, color = A.VeilGoodName({ k = "m", it = it }), KEY_ICON, MARKET_GOLD
				elseif it and MUI then
					name, icon, color = MUI.Name(it), MUI.Icon(it), MUI.Color(it) or color
				end
				-- (a card of a case: its face, as the Bourse shows it: UI/Market.lua, MUI.IconSpec; 1.15.1, a case: the
				-- medallion of its lid)
				if it and (it.k == "w" or it.k == "x") and MUI then
					ns.SetIcon(h.icon, MUI.IconSpec(it))
				else
					h.icon:SetTexture(icon)
					h.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
				end
				CuratorOctoFull.SetSize(h.icon, math.min(W, 128) * 0.8, math.min(W, 128) * 0.8)
				h.icon:Show()
				h.name:ClearAllPoints()
				h.name:SetPoint("TOP", h.icon, "BOTTOM", 0, -8)
				h.name:SetText(name)
				h.what = "icon"
			end
		end
		h.color = color
		h.name:SetTextColor(color[1] or 1, color[2] or 1, color[3] or 1)
		h.rays:SetVertexColor(color[1] or 1, color[2] or 1, color[3] or 1, 0.35)
		h.glow:SetVertexColor(color[1] or 1, color[2] or 1, color[3] or 1, 0.55)
	end

	-- The parcel on the whole screen, closed.
	function V3.CineShow(gid)
		local V = ns.Veil
		local v = V:Db()
		local g = v and v.inbox[gid]
		if not g then
			return
		end
		cine = cine or Build()
		local f = cine
		ns.CancelOwner(f)
		f.gid, f.g, f.state = gid, g, "closed"
		f.t, f.ev, f.flashA, f.shake, f.charge, f.came, f.nextFw, f.chargeLen = 0, {}, 0, 0, nil, nil, nil, nil
		f.boomAt, f.bannerT = nil, nil
		f.banner:Hide()
		VFX.Clear(f.fx)
		V3.Clear(f.sc)
		f.sc.spin, f.sc.spinA, f.sc.amb = 0.28, 0, nil
		for _, h in ipairs(f.holders) do
			h:Hide()
		end
		local w = V.Item(g.w)
		if not (w and w.wrap) then
			w = V.ITEMS[V.WRAP0]
		end
		f.title:SetText(string.format(L["A gift from %s"], V.Show(g.f) or "?"))
		f.name:SetText(L[w.name] .. ((g.to and g.to ~= "") and ("  ·  " .. string.format(L["for %s"], V.Show(g.to))) or ""))
		f.done:SetText("")
		-- the parcel, turning in its auras (the spells of the game its sender chose)
		f.sc.lastMid = nil
		local main, all = V3.Parcel(f.sc, w.id, g.au, 0, 0, 0, 1, { yaw = 0.5, spins = true })
		f.parcel, f.parts = main, all
		-- the camera comes close, around it
		local W, Hs = f:GetWidth() or 1024, f:GetHeight() or 768
		f.barH = Hs * 0.085
		f.cam = { d = V3.Fit(f.sc, 8, 0.9), dT = V3.Fit(f.sc, 2.4, 0.9), z = 2.4, zT = 1.05, a = 1.3, av = -0.5, h = 0.22, speed = 1.4 }
		At(f, 1.6, function()
			f.cam.av = -0.06
		end)
		CuratorOctoFull.SetShown(f.read, (g.o and g.l) and true or false)
		if g.o then
			f.when:SetText(L["Opened."])
			f.open:Hide()
		elseif V:Christmas() and V:Pending(gid) then
			f.when:SetText(string.format(L["It becomes yours once %s has logged in again."], V.Show(g.f) or "?"))
			f.open:Show()
			CuratorOctoFull.SetEnabled(f.open, true)
		elseif V:Christmas() then
			f.when:SetText(L["Merry Winter Veil!"])
			f.open:Show()
			CuratorOctoFull.SetEnabled(f.open, true)
		else
			f.when:SetText(string.format(L["It opens on December 25 (in %s)."], ns.Duration(V:UntilChristmas())))
			f.open:Show()
			CuratorOctoFull.SetEnabled(f.open, true)
		end
		f.close:Show()
		f:Show()
		-- (1.15.3) snow falling softly in the room, all along
		local W2, H2 = f:GetWidth() or 1024, f:GetHeight() or 768
		f.raysSize = min(W2, H2) * 1.25
		VFX.Snow(f.fx, W2, H2, 7)
		ns.Play(ns.SND.page)
		Sound(VS.snow)
	end

	-- (1.15.3: where the parcel is on the screen, from its middle)
	local function ParcelAt(f)
		local a = f.parcel
		local x, y, z = 0, 0, 0.6
		if a and a.busy then
			local bx, by, bz = V3.Bounds(a)
			x, y, z = bx, by, bz + (a.lift or 0)
		end
		local px, py = V3.Project(f.sc, x, y, z)
		return px or 0, py or 0
	end

	-- Opened: before December 25 it only trembles; then the charge (the effects its sender chose all through it), the burst.
	function Unbox(f)
		local V = ns.Veil
		local g = f.g
		if not g or f.state ~= "closed" then
			return
		end
		-- (1.15.0: its go not come yet, from its sender: Discovery.lua, V:TakeGo)
		if V:Christmas() and V:Pending(f.gid) then
			f.shake = 0.5
			ns.Play(ns.SND.close)
			f.when:SetText(string.format(L["It becomes yours once %s has logged in again."], V.Show(g.f) or "?"))
			return
		end
		if not V:Christmas() then
			V:Open(f.gid)
			f.shake = 0.5
			for _, a in ipairs(f.parts or {}) do
				if a.busy and a.role ~= "aura" then
					a.jit = 0.1
				end
			end
			At(f, f.t + 0.6, function()
				for _, a in ipairs(f.parts or {}) do
					if a.busy and a.role ~= "aura" then
						a.jit = nil
						a.jx, a.jy, a.dirty = 0, 0, true
					end
				end
			end)
			ns.Play(ns.SND.close)
			f.when:SetText(string.format(L["Not before December 25! (in %s)"], ns.Duration(V:UntilChristmas())))
			return
		end
		f.state = "opening"
		f.open:Hide()
		f.close:Hide()
		f.when:SetText("")
		f.charge = f.t
		f.sc.spin = 1.6
		f.cam.dT, f.cam.zT, f.cam.av, f.cam.speed = V3.Fit(f.sc, 1.85, 0.9), 1.1, 0.3, 1.1
		-- (his words of November 12, 11 h 08: « Les effets qu'on choisi jusqu'à 10 se lance APRES l'ouverture, moi je veux
		-- pendant que la caisse s'ouvre directe sinon ca fait vide ») the effects its sender chose: at once, on it as it
		-- opens, one after the other until it bursts; its charge the longer for many of them (1.7 s; 3 s for ten)
		local list = {}
		for _, id in ipairs(g.fx or {}) do
			local n = tonumber(CuratorOctoFull.Match(tostring(id), "%d+"))
			if n then
				list[CuratorOctoFull.Length(list) + 1] = n
			end
		end
		local len = 1.7 + max(0, CuratorOctoFull.Length(list) - 4) * 0.22
		f.chargeLen = len
		local step = (len - 0.35) / max(1, CuratorOctoFull.Length(list))
		for i, n in ipairs(list) do
			local i, n = i, n; At(f, f.t + (i - 1) * step, function()
				-- (where it is now: rising)
				local p = min(1, (f.t - (f.charge or f.t)) / len)
				V3.Effect(f.sc, n, 0, 0, 0.5 * Ease(p), 1, 3.4)
			end)
		end
		-- the cold and the light gathering under it (the spells of the game: the frost a mage gathers before its Ice Barrier,
		-- the light a priest gathers for its Lightwell), worn until it bursts
		for _, d in ipairs(CHARGE) do
			V3.Aura(f.sc, d, 0, 0, 0, 1, { life = len + 0.15, fin = 0.25, fout = 0.2, role = "charge" })
		end
		-- (1.15.3) sparkles gathering into it, wherever it is on the screen as the camera comes
		VFX.Gather(f.fx, (f:GetHeight() or 768) / 768, function()
			return ParcelAt(f)
		end, nil, len)
		Sound(VS.frost)
		Sound(VS.holy)
		f.sc.amb = { 0.42, 0.44, 0.55 }
		V3.Light(f.sc, f.cam.a)
		At(f, f.t + len, function()
			Boom(f)
		end)
	end

	function Boom(f)
		local V = ns.Veil
		f.charge = nil
		f.flashA = 1
		f.flash:SetAlpha(1)
		f.shake = 0.7
		f.sc.spin = 0
		for _, a in ipairs(f.parts or {}) do
			if a.busy then
				V3.Free(a)
			end
		end
		f.parts = {}
		-- the burst: the Frost Nova and the Holy Nova of the game, the light of a level gained
		for _, d in ipairs(BURST) do
			V3.Spell(f.sc, d, 0, 0, 0, 1, { once = true, life = d.life or 3, role = "burst" })
		end
		Sound(VS.chest)
		Sound(VS.nova)
		-- (1.15.3) the burst of Curator over it: a ring of light, its confetti, its holly, its stars; « Merry Winter Veil! »
		VFX.Stop(f.fx, "gather")
		local cx, cy = ParcelAt(f)
		VFX.Celebrate(f.fx, (f:GetHeight() or 768) / 768, cx, cy)
		f.boomAt = f.t
		f.sc.amb = nil
		V3.Light(f.sc, f.cam.a, { 1, 1, 1.05 }, { 1, 0.97, 0.9 })
		At(f, f.t + 0.6, function()
			V3.Light(f.sc, f.cam.a)
		end)
		f.cam.dT, f.cam.zT, f.cam.av, f.cam.speed = V3.Fit(f.sc, 4.8, 0.9), 1.7, 0.12, 1.4
		-- what it held: to the collection now
		local ok, came = V:Open(f.gid)
		if not ok then
			f.state = "closed"
			f.close:Show()
			return
		end
		f.came = came or {}
		f.state = "open"
		f.banner.text:SetText(L["Merry Winter Veil!"])
		f.bannerT = f.t + 0.12
		At(f, f.t + 0.3, function()
			Sound(VS.bell)
		end)
		if (tonumber(f.g.r) or 0) > 0 then
			At(f, f.t + 0.45, function()
				-- (its rubies: a pile of gold of the game, the Blessing of Wisdom of the game on it)
				V3.Put(f.sc, F.goldM, 0, 0, 0, 1.3, { yaw = 0.3 })
				V3.Spell(f.sc, GOLD, 0, 0, 0, 1, { once = true, life = 3 })
				Sound(VS.coins)
			end)
		end
		-- (the effects its sender chose played as it opened, still there: what it held at once)
		At(f, f.t + 1.1, function()
			Reveal(f)
		end)
	end

	function Reveal(f)
		local list = {}
		-- (its letter first: the words of its sender)
		if f.g.l then
			list[CuratorOctoFull.Length(list) + 1] = { letter = f.g.l, from = f.g.f }
		end
		for _, c in ipairs(f.came or {}) do
			list[CuratorOctoFull.Length(list) + 1] = { it = c.it }
		end
		if (tonumber(f.g.r) or 0) > 0 then
			list[CuratorOctoFull.Length(list) + 1] = { rubies = tonumber(f.g.r) }
		end
		local n = CuratorOctoFull.Length(list)
		local size = (n <= 3 and "big") or (n <= 4 and "mid") or "small"
		local W = ns.CARD_SIZES[size][1]
		local gap = W + 26
		for i, x in ipairs(list) do
			local i, x = i, x; local h = Holder(f, i)
			Dress(h, x, size)
			h.x0, h.y0 = 0, -70
			h.x1, h.y1 = (i - (n + 1) / 2) * gap, 24
			h:SetScale(0.25)
			h:SetAlpha(0)
			h:ClearAllPoints()
			h:SetPoint("CENTER", f.cards, "CENTER", 0, -70 / 0.25)
			h:Show()
			h.t0 = f.t + 0.2 + (i - 1) * 0.38
			At(f, h.t0, function()
				ns.Play(ns.SND.cardFlip or ns.SND.click)
				Sound(VS.star)
			end)
		end
		At(f, f.t + 0.8 + n * 0.38, function()
			f.state = "done"
			f.done:SetText((n - (f.g.l and 1 or 0)) > 0 and L["Added to your collection."] or L["An empty gift: the thought is what counts."])
			f.close:Show()
			CuratorOctoFull.SetShown(f.read, f.g.l and true or false)
			f.nextFw = f.t + 0.3
			-- (1.15.3) confetti falling a while
			VFX.Confetti(f.fx, f:GetWidth() or 1024, f:GetHeight() or 768, 6)
			if A.frame and A.frame.veil and A.frame.veil:IsShown() then
				A:RefreshVeil()
			end
		end)
	end

	-- Every frame: the room, the bars, the flash, its timeline, the camera, the parcel charging, the things flying in.
	function V3.CineTick(f, e)
		e = min(e or 0, 0.1)
		f.t = f.t + e
		local u = min(1, f.t / 0.6)
		f.dim:SetAlpha(0.9 * u)
		f.room:SetAlpha(0.5 * u)
		f.vig:SetAlpha(u)
		f.spot:SetAlpha(0.32 * u + (f.charge and min(0.4, (f.t - f.charge) * 0.25) or 0))
		f.barT:SetHeight(max(0.01, (f.barH or 60) * Ease(u)))
		f.barB:SetHeight(max(0.01, (f.barH or 60) * Ease(u)))
		f.title:SetAlpha(min(1, max(0, (f.t - 0.4) / 0.6)))
		f.name:SetAlpha(min(1, max(0, (f.t - 0.6) / 0.6)))
		-- (1.15.3) the rays behind the parcel: faint while it waits, brighter as it gathers, bursting with it
		do
			local k = (f.state == "closed" and 0.16) or 0.3
			if f.charge then
				k = k + 0.5 * min(1, (f.t - f.charge) / (f.chargeLen or 1.7))
			end
			local burst = 0
			if f.boomAt then
				burst = max(0, 1 - (f.t - f.boomAt) / 1.4)
				k = k + 0.6 * burst
			end
			f.rays:SetAlpha(min(1, k) * u)
			local size = (f.raysSize or 900) * (1 + 0.3 * burst)
			CuratorOctoFull.SetSize(f.rays, size, size)
			if f.rays.SetRotation then
				CuratorOctoFull.SetRotation(f.rays, f.t * 0.1)
			end
		end
		-- (1.15.3) « Merry Winter Veil! »: it pops, stays, rises away before what it held comes
		if f.bannerT then
			local p = f.t - f.bannerT
			if p >= 0 then
				if not f.banner:IsShown() then
					f.banner:Show()
				end
				local s = p < 0.45 and (0.35 + 0.65 * Back(p / 0.45)) or 1
				local a = min(1, p / 0.12)
				local rise = 0
				if p > 1.35 then
					a = max(0, 1 - (p - 1.35) / 0.4)
					rise = (p - 1.35) * 60
				end
				f.banner:SetScale(max(0.05, s))
				f.banner:SetAlpha(a)
				f.banner:ClearAllPoints()
				f.banner:SetPoint("CENTER", f.top, "CENTER", 0, ((f:GetHeight() or 768) * 0.2 + rise) / max(0.05, s))
				if p > 1.75 then
					f.banner:Hide()
					f.bannerT = nil
				end
			end
		end
		if f.flashA > 0 then
			f.flashA = max(0, f.flashA - e * 1.7)
			f.flash:SetAlpha(f.flashA)
		end
		while f.ev[1] and f.t >= f.ev[1][1] do
			local x = CuratorOctoFull.Remove(f.ev, 1)
			x[2]()
		end
		if not f:IsShown() then
			return
		end
		-- the camera
		local c = f.cam
		if c then
			local k = min(1, e * (c.speed or 1.5))
			c.d = c.d + (c.dT - c.d) * k
			c.z = c.z + (c.zT - c.z) * k
			c.a = c.a + (c.av or 0) * e
			local sx, sy, sz = 0, 0, 0
			if f.shake > 0 then
				f.shake = max(0, f.shake - e)
				local s = f.shake * 0.35
				sx, sy, sz = (random() - 0.5) * s, (random() - 0.5) * s, (random() - 0.5) * s
			end
			V3.Camera(f.sc, sx, sy, c.z + sz, c.d, c.d * c.h, c.a)
		end
		-- the parcel charging: trembling more and more, rising (its auras rising with it)
		if f.charge then
			local p = min(1, (f.t - f.charge) / (f.chargeLen or 1.7))
			for _, a in ipairs(f.parts or {}) do
				if a.busy then
					if a.role ~= "aura" then
						a.jit = 0.02 + 0.2 * p * p
					end
					a.lift = 0.5 * Ease(p)
					a.dirty = true
				end
			end
		end
		-- the things it held, flying in
		for _, h in ipairs(f.holders) do
			if h:IsShown() then
				if h.t0 then
					local p = min(1, max(0, (f.t - h.t0) / 0.5))
					local s = max(0.05, 0.25 + 0.75 * Back(p))
					local q = Ease(p)
					h:SetScale(s)
					h:SetAlpha(min(1, p * 2.5))
					h:ClearAllPoints()
					h:SetPoint("CENTER", f.cards, "CENTER", (h.x0 + (h.x1 - h.x0) * q) / s, (h.y0 + (h.y1 - h.y0) * q) / s)
					if p >= 1 then
						h.t0 = nil
						-- (1.15.3) where it has come: sparkles, a ring of light in its colour
						VFX.Landed(f.fx, h.x1, h.y1, h:GetWidth() or 180, h.color)
					end
				end
				if h.rays.SetRotation then
					CuratorOctoFull.SetRotation(h.rays, f.t * 0.35)
				end
				h.glow:SetAlpha(0.45 + 0.15 * math.sin(f.t * 2.2))
			end
		end
		-- then fireworks now and then (the red and the green of the game)
		if f.state == "done" and f.nextFw and f.t >= f.nextFw then
			f.nextFw = f.t + 2 + random() * 1.6
			V3.Effect(f.sc, random() < 0.5 and 1 or 2, (random() - 0.5) * 4, (random() - 0.5) * 6, 0, 1, 5)
		end
	end

	function A:VeilOpenGift(gid)
		if V3.On() then
			local V = ns.Veil
			local v = V:Db()
			if v and v.inbox[gid] then
				V3.CineShow(gid)
				return
			end
		end
		return Open2D(self, gid)
	end

	-- (the opening on the whole screen: for the tests)
	function V3.Cine()
		return cine
	end
	V3.CineUnbox = function()
		if cine then
			Unbox(cine)
		end
	end
end

-------------------------------------------------------------------------------
-- (/curator test 3d) The Winter Veil in 3D, page after page, each thing in its scene: the models of the game (the trees,
-- the parcels, the chests, the gold; their numbers, their size as the client gives it), then each aura worn by a parcel,
-- then each effect played on a parcel again and again (their names, their kits); on the right a parcel, the effect and the
-- aura chosen, with their sounds. For him to see what shows, and to say what does not. (His words of November 12, 8 h 35:
-- the spells of the game only.)
-------------------------------------------------------------------------------
do
	local V3 = A.V3
	local F = V3.F

	-- (all of it, in its order: the models, the auras, the effects)
	local function All()
		local V = ns.Veil
		local list, seen = {}, {}
		local function Model(name, m)
			if type(m) == "function" then
				m = m()
			end
			if type(m) == "table" and not m.display then
				m = m[1]
			end
			if m == nil then
				return
			end
			local key = V3.Key(m)
			if not seen[key] then
				seen[key] = true
				list[CuratorOctoFull.Length(list) + 1] = { kind = "model", name = name, m = m }
			end
		end
		for _, it in ipairs(V.CATS.tree or {}) do
			Model(it.id .. " " .. L[it.name], V3.ITEM[it.id] and V3.ITEM[it.id].m)
		end
		for _, kind in ipairs(V.WRAP_KINDS) do
			for _, it in ipairs(V.CATS[kind] or {}) do
				Model(it.id .. " " .. L[it.name], V3.ITEM[it.id] and V3.ITEM[it.id].m)
			end
		end
		Model("gold L", F.goldL)
		Model("gold M", F.goldM)
		Model("gold S", F.goldS)
		for _, it in ipairs(V.CATS.aura or {}) do
			list[CuratorOctoFull.Length(list) + 1] = { kind = "aura", id = it.id, def = it, name = it.id .. " " .. L[it.name] }
		end
		for i, it in ipairs(V.CATS.fx or {}) do
			list[CuratorOctoFull.Length(list) + 1] = { kind = "fx", n = i, id = it.id, def = it, name = it.id .. " " .. L[it.name] }
		end
		return list
	end

	-- (every wrapping, in its order)
	local function Wraps()
		local V = ns.Veil
		local out = {}
		for _, kind in ipairs(V.WRAP_KINDS) do
			for _, it in ipairs(V.CATS[kind] or {}) do
				out[CuratorOctoFull.Length(out) + 1] = it.id
			end
		end
		return out
	end

	local PER = 12

	local function CellTick(sc)
		local e = sc.entry
		if not e then
			return
		end
		if e.kind == "model" then
			local _, _, cz, r = V3.Bounds(sc.main)
			local d = V3.Fit(sc, r * 1.15, 0.9)
			V3.Camera(sc, 0, 0, cz, d, d * 0.3, 0.5)
		else
			-- (a parcel of radius 1, what it wears, what plays on it: quiet here)
			local d = V3.Fit(sc, 2.3, 0.92)
			V3.Camera(sc, 0, 0, 0.9, d, d * 0.25, 0.5)
			if e.kind == "fx" and sc.t >= (sc.again or 0) then
				sc.again = sc.t + 4.2
				V3.Effect(sc, e.n, 0, 0, 0, 1, 4, true)
			end
		end
		if sc.label and not sc.done then
			local text
			if e.kind == "model" then
				text = string.format(("%s  %s"), e.name, type(e.m) == "table" and ("d" .. tostring(e.m.display)) or tostring(e.m))
				local a = sc.main
				if a and not a.pending then
					local okL, loaded = pcall(a.IsLoaded, a)
					local b = V3.boxes[a.key]
					if b then
						text = text .. string.format(("\n%.2f x %.2f x %.2f"), b[4] - b[1], b[5] - b[2], b[6] - b[3])
					else
						text = text .. "\n" .. ((okL and loaded) and "no box" or "|cffff6060not loaded|r")
					end
					sc.done = true
				end
			elseif e.kind == "aura" and e.def.m then
				-- (an aura: the model of its spell, its animation)
				text = string.format(("%s\n%d (%d)"), e.name, e.def.m[1][1], e.def.m[1][3] or 0)
				sc.done = true
			else
				text = string.format(("%s\n%s %d"), e.name, e.kind == "fx" and L["Effects"] or L["Aura"], e.def.kit)
				sc.done = true
			end
			sc.label:SetText(text)
		end
	end

	function A:VeilDemo3D()
		if not V3.On() then
			ns.Print("Curator 3D: this client has no model scenes.")
			return
		end
		local f = self.veil3d
		if f then
			CuratorOctoFull.SetShown(f, not f:IsShown())
			return
		end
		f = CreateFrame("Frame", "CuratorVeil3D", UIParent)
		self.veil3d = f
		CuratorOctoFull.SetSize(f, 1000, 640)
		f:SetPoint("CENTER")
		f:SetFrameStrata("DIALOG")
		f:SetToplevel(true)
		f:EnableMouse(true)
		f:SetMovable(true)
		CuratorOctoFull.SetClampedToScreen(f, true)
		f:RegisterForDrag("LeftButton")
		CuratorOctoFull.SetScript(f, "OnDragStart", f.StartMoving)
		CuratorOctoFull.SetScript(f, "OnDragStop", f.StopMovingOrSizing)
		f.bg = f:CreateTexture(nil, "BACKGROUND")
		f.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(f.bg, 0.01, 0.02, 0.05, 0.97)
		f.title = A.VeilText(f, 14, { 0.84, 0.95, 1 }, "LEFT")
		f.title:SetPoint("TOPLEFT", 14, -12)
		f.title:SetText("Curator 3D: " .. L["Winter Veil"])
		f.x = S.CloseButton(f)
		f.x:SetPoint("TOPRIGHT", -4, -4)
		CuratorOctoFull.SetScript(f.x, "OnClick", function()
			f:Hide()
		end)
		-- its things, twelve at a time
		f.list = All()
		f.page = 1
		f.cells = {}
		for i = 1, PER do
			local col, row = CuratorOctoFull.Mod((i - 1) , 4), math.floor((i - 1) / 4)
			local sc = V3.Scene(f, f:GetFrameLevel() + 2)
			CuratorOctoFull.SetSize(sc, 150, 150)
			sc:SetPoint("TOPLEFT", 12 + col * 156, -40 - row * 190)
			sc.bgt = sc:CreateTexture(nil, "BACKGROUND")
			sc.bgt:SetAllPoints()
			CuratorOctoFull.ColorTexture(sc.bgt, 0.05, 0.08, 0.14, 1)
			sc.label = A.VeilText(f, 9, { 1, 1, 1 }, "CENTER")
			sc.label:SetPoint("TOP", sc, "BOTTOM", 0, -2)
			sc.label:SetWidth(154)
			sc.spin = 0.5
			sc.lightFollow = true
			sc.tick = CellTick
			f.cells[i] = sc
		end
		local KIND = { model = "Models", aura = "Aura", fx = "Effects" }
		local function Page()
			local pages = math.ceil(CuratorOctoFull.Length(f.list) / PER)
			for i, sc in ipairs(f.cells) do
				local e = f.list[(f.page - 1) * PER + i]
				V3.Clear(sc)
				sc.entry, sc.done, sc.main, sc.again, sc.parcel, sc.lastMid = e, nil, nil, 0, nil, nil
				sc.label:SetText("")
				if e then
					if e.kind == "model" then
						sc.main = V3.Put(sc, e.m, 0, 0, 0, 1, { spins = true })
					else
						sc.main = V3.Parcel(sc, ns.Veil.WRAP0, e.kind == "aura" and { e.id } or {}, 0, 0, 0, 1, { spins = true })
					end
					sc:Show()
				else
					sc:Hide()
				end
			end
			local first = f.list[(f.page - 1) * PER + 1]
			f.pageText:SetText(string.format(("%d / %d   %s"), f.page, pages, first and L[KIND[first.kind]] or ""))
		end
		f.prev = S.Button(f, "<", 40, 22)
		f.prev:SetPoint("BOTTOMLEFT", 12, 12)
		CuratorOctoFull.SetScript(f.prev, "OnClick", function()
			f.page = math.max(1, f.page - 1)
			Page()
		end)
		f.next = S.Button(f, ">", 40, 22)
		f.next:SetPoint("BOTTOMLEFT", 580, 12)
		CuratorOctoFull.SetScript(f.next, "OnClick", function()
			f.page = math.min(math.ceil(CuratorOctoFull.Length(f.list) / PER), f.page + 1)
			Page()
		end)
		f.pageText = A.VeilText(f, 11, { 0.8, 0.8, 0.8 }, "CENTER")
		f.pageText:SetPoint("BOTTOMLEFT", 260, 16)
		-- on the right: a wrapping, an effect, an aura chosen, with their sounds
		local st = V3.Scene(f, f:GetFrameLevel() + 2)
		CuratorOctoFull.SetSize(st, 360, 430)
		st:SetPoint("TOPRIGHT", -12, -40)
		st.bgt = st:CreateTexture(nil, "BACKGROUND")
		st.bgt:SetAllPoints()
		CuratorOctoFull.ColorTexture(st.bgt, 0.03, 0.04, 0.09, 1)
		st.lightFollow = true
		st.spin = 0.25
		st.fxN, st.auN, st.wN = 0, 0, 1
		f.stage = st
		st.tick = function(s, e)
			local d = V3.Fit(s, 4.2, 0.9)
			V3.Camera(s, 0, 0, 1.5, d, d * 0.2, 0.45)
			if s.fxN > 0 and s.t >= (s.again or 0) then
				s.again = s.t + 4.4
				V3.Effect(s, s.fxN, 0, 0, 0, 1, 4.2)
			end
		end
		local function Stage()
			local V = ns.Veil
			V3.Clear(st)
			st.parcel, st.lastMid = nil, nil
			local wraps = Wraps()
			st.wN = math.max(1, math.min(CuratorOctoFull.Length(wraps), st.wN))
			local w = wraps[st.wN]
			local au = st.auN > 0 and { "a" .. st.auN } or {}
			V3.Parcel(st, w, au, 0, 0, 0, 1, { yaw = 0.5, spins = true })
			st.again = 0
			local fx = st.fxN > 0 and V.FX[st.fxN] or nil
			local aura = st.auN > 0 and V.AURAS[st.auN] or nil
			local wi = V.Item(w)
			f.stageText:SetText(string.format(("%s\n%s\n%s"), wi and L[wi.name] or "-",
				fx and string.format(("%s (%d)"), L[fx.name], fx.kit) or "-",
				aura and string.format(("%s (%d, %d)"), L[aura.name], aura.m and aura.m[1][1] or aura.kit, aura.m and aura.m[1][3] or 0) or "-"))
			if aura and aura.snd and aura.snd > 0 then
				A.VeilFx.Sound({ aura.snd })
			end
		end
		f.stageText = A.VeilText(f, 11, { 1, 1, 1 }, "CENTER")
		f.stageText:SetPoint("TOP", st, "BOTTOM", 0, -6)
		f.stageText:SetWidth(360)
		local V = ns.Veil
		local function Btn(label, x, y, fn)
			local b = S.Button(f, label, 112, 22)
			b:SetPoint("TOP", st, "BOTTOM", x, y)
			CuratorOctoFull.SetScript(b, "OnClick", fn)
			return b
		end
		f.btn = {
			wrapPrev = Btn(L["Wrapping"] .. " <", -120, -52, function()
				st.wN = CuratorOctoFull.Mod((st.wN - 2) , CuratorOctoFull.Length(Wraps())) + 1
				Stage()
			end),
			wrapNext = Btn(L["Wrapping"] .. " >", -120, -78, function()
				st.wN = CuratorOctoFull.Mod(st.wN , CuratorOctoFull.Length(Wraps())) + 1
				Stage()
			end),
			fxPrev = Btn(L["Effects"] .. " <", 0, -52, function()
				st.fxN = CuratorOctoFull.Mod((st.fxN - 1) , (CuratorOctoFull.Length(V.FX) + 1))
				Stage()
			end),
			fxNext = Btn(L["Effects"] .. " >", 0, -78, function()
				st.fxN = CuratorOctoFull.Mod((st.fxN + 1) , (CuratorOctoFull.Length(V.FX) + 1))
				Stage()
			end),
			auPrev = Btn(L["Aura"] .. " <", 120, -52, function()
				st.auN = CuratorOctoFull.Mod((st.auN - 1) , (CuratorOctoFull.Length(V.AURAS) + 1))
				Stage()
			end),
			auNext = Btn(L["Aura"] .. " >", 120, -78, function()
				st.auN = CuratorOctoFull.Mod((st.auN + 1) , (CuratorOctoFull.Length(V.AURAS) + 1))
				Stage()
			end),
		}
		f:Show()
		Page()
		Stage()
		ns.Print("Curator 3D: the models of the Winter Veil (their numbers, their size as the game gives it), then its auras and its effects (the spells of the game, their kits); on the right, a gift as it is drawn.")
	end
end
