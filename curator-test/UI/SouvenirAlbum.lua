-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local S = ns.Skin
local Ease = ns.Ease
local A = ns.Album

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 23, 23 h 06: « Il faut créer une parti "Souvenir" (a côté de caisse) sans mettre le
-- nombre de carte dropable sinon ça tuerait l'envie d'avoir des souvenir ») The souvenirs in the album, as the cases are
-- (UI/CaseAlbum.lua):
-- * In the contents, the tab Souvenirs, next to the tab Cases: a tile for each month of the lives of Hudson (the newest
--   first), the souvenir case on its photo, the medal of the souvenirs on its corner, its month, the souvenirs of the
--   player from it, its packages to open. Never how many cards a package can give: no ring, no total, no rarity counted.
-- * A tile clicked: the souvenirs of that month (the mode "souvenirs" of the album), eighteen a page, the finest first;
--   the gems of the grades in the head, how many of each are his (a click shows that grade only); under the page, its
--   packages to open and the button that opens one (UI/CrateSouvenir.lua: the scene of the cases). The pages turn as the
--   pages of an album.
-- * A souvenir clicked: shown big as a card of an album is (its place in the dark, its light, its socle, held in the
--   hand), what there is to know of it beside it: its grade, its collection, its live, its pattern; Inspect, the card
--   alone on the screen (UI/Inspect.lua: ns.Viewer). The card of the streamer, lenticular, there too.
-------------------------------------------------------------------------------
local GOLD = S.GOLD
local COLS, ROWS = 6, 3
local PER_PAGE = COLS * ROWS
local CW, CH = unpack(ns.CARD_SIZES.small)
local GAP_X, GAP_Y, PAD, GRID_TOP = 12, 14, 18, 14
local TILE_W = 112
-- (the page of the album: UI/Album.lua, PAGE_W)
local PAGE_W = PAD * 2 + COLS * CW + (COLS - 1) * GAP_X
-- the gems of the grades (those of the ranks of the cases, UI/CaseAlbum.lua; the consumer one, the common gem)
local GEM = { { "Gem1" }, { "Gem3", { 0.62, 0.88, 1 } }, { "Gem3" }, { "Gem4" }, { "Gem4", { 1, 0.6, 0.86 } }, { "Gem6" } }
A.SOUV_GEM = GEM
-- (the rays behind a souvenir shown big, by its grade)
local RAYS = { 0.08, 0.14, 0.2, 0.3, 0.42, 0.5 }

local function SV()
	return ns.Souvenirs
end

local function SC()
	return ns.SouvenirCrate
end

local function Hex(c)
	return string.format(("%02x%02x%02x"), math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

-------------------------------------------------------------------------------
-- The months of the souvenirs: the tiles of the tab
-------------------------------------------------------------------------------
-- The months the player has packages or souvenirs of, the newest first: { month, packs, won }.
function A:SouvenirMonths()
	local sv = SV()
	if not sv then
		return {}
	end
	local by, out = {}, {}
	local function At(m)
		local x = by[m]
		if not x then
			x = { month = m, packs = 0, won = 0 }
			by[m] = x
			out[CuratorOctoFull.Length(out) + 1] = x
		end
		return x
	end
	for _, p in ipairs(sv:Packs()) do
		local x = At(sv.Month(p.d))
		x.packs = x.packs + 1
	end
	for _, w in ipairs(sv:Won()) do
		local x = At(sv.Month(w.d))
		x.won = x.won + 1
	end
	table.sort(out, function(a, b)
		return a.month > b.month
	end)
	return out
end

local function MonthOf(m)
	for _, x in ipairs(A:SouvenirMonths()) do
		if x.month == m then
			return x
		end
	end
	return { month = m, packs = 0, won = 0 }
end

-- The tile of a month: the souvenir case on its photo, the medal of the souvenirs on its corner, its month, the
-- souvenirs of the player from it, its packages to open; no ring of progress, no total.
function A:FillSouvenirTile(t, x)
	local sv = SV()
	t.series, t.pvp, t.isHere, t.caseKey, t.souvMonth = nil, nil, false, nil, x.month
	t.photo:SetTexture(MEDIA .. "SouvCasePhoto")
	t.photo:SetTexCoord(0, 1, 0, 1)
	t.set:Hide()
	if t.crate then
		t.crate:Hide()
	end
	if not t.svMedal then
		t.svMedal = t:CreateTexture(nil, "ARTWORK", nil, 3)
		CuratorOctoFull.SetSize(t.svMedal, 22, 22)
		t.svMedal:SetPoint("CENTER", t.setBg, "CENTER")
		t.svMedal:SetTexture(MEDIA .. "SouvMedal")
	end
	t.svMedal:Show()
	local name = sv.MonthText(x.month)
	S.SetFontObject(t.name, "GameFontNormal")
	t.name:SetText(name)
	if ns.TextWidth(t.name) > TILE_W - 14 then
		S.Fit(t.name, name, TILE_W - 14, 11.5, 8)
	end
	t.name:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	t.ring:Hide()
	t.ringBg:Hide()
	t.pct:Hide()
	t.seal:Hide()
	if t.glow then
		ns.Hud.Each(t.glow, "SetAlpha", 0)
	end
	t.complete = false
	t.count:SetText(x.won == 1 and L["1 souvenir"] or string.format(L["%d souvenirs"], x.won))
	t.count:SetTextColor(1, 1, 1)
	t.lv:SetText(x.packs > 0 and string.format(L["To open: %d"], x.packs) or "")
	ns.Hud.Each(t.here, "SetAlpha", 0)
	t.packB:Hide()
	t.packT:Hide()
	t.packs:SetText("")
	t.new:Hide()
	t:Show()
end

-- (the words of the tile of a month under the mouse)
do
	local contentsTooltip = A.ContentsTooltip
	function A:ContentsTooltip(row, ...)
		if not row.souvMonth then
			return contentsTooltip(self, row, unpack(arg, 1, arg.n))
		end
		local sv = SV()
		local x = MonthOf(row.souvMonth)
		GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
		GameTooltip:AddLine(sv.PackTitle({ d = x.month * 100 + 1 }), GOLD[1], GOLD[2], GOLD[3])
		GameTooltip:AddLine(string.format(L["Your souvenirs: %d"], x.won), 1, 1, 1)
		if x.packs > 0 then
			GameTooltip:AddLine(string.format(L["Packages to open: %d"], x.packs), 1, 0.84, 0.26)
		end
		GameTooltip:AddLine(L["The drops of the lives of Hudson on Twitch: a package of the month of the live, opened without a key. One card in it, titanforged, the date of its live on it."], 0.8, 0.8, 0.8, true)
		GameTooltip:AddLine(L["Click to open"], GOLD[1], GOLD[2], GOLD[3])
		GameTooltip:Show()
	end
end

-- The head of the tab of the souvenirs in the contents: never how many cards a package can give (his word); the
-- souvenirs of the player and his packages to open only.
function A:SouvenirsHead(list)
	local f = self.frame
	local sv = SV()
	local packs = sv and sv:Count() or 0
	local won = sv and CuratorOctoFull.Length(sv:Won()) or 0
	self:SetTitle(L["Souvenirs"], string.format(L["Your souvenirs: %d"], won) .. "  ·  " .. string.format(L["Packages to open: %d"], packs))
	f.bar:Hide()
	for _, b in ipairs(f.counts) do
		b:Hide()
	end
	if CuratorOctoFull.Length((list or {})) == 0 then
		f.toc.empty:SetText(L["No souvenir yet: the souvenir packages come with the drops of the lives of Hudson on Twitch."])
	end
end

-------------------------------------------------------------------------------
-- The souvenirs of a month: their page (the mode "souvenirs" of the album)
-------------------------------------------------------------------------------
-- The souvenirs of the month shown (a grade: that one only), the finest first: their grade, the card of the streamer
-- first among its grade, the newest.
function A:SouvenirCards()
	local sv = SV()
	local out = {}
	for _, w in ipairs(sv and sv:Won() or {}) do
		if sv.Month(w.d) == self.svMonth and (not self.svGrade or w.g == self.svGrade) then
			out[CuratorOctoFull.Length(out) + 1] = w
		end
	end
	table.sort(out, function(a, b)
		if a.g ~= b.g then
			return a.g > b.g
		end
		local ha, hb = a.s == sv.HUDSON, b.s == sv.HUDSON
		if ha ~= hb then
			return ha
		end
		return (a.i or 0) > (b.i or 0)
	end)
	return out
end

-- A gem of the head: its gem, its count; a glow and a line under it when it is the filter (UI/CaseAlbum.lua: the same).
local function NewChip(f, gem, tint, colour)
	local b = CreateFrame("Button", nil, f)
	CuratorOctoFull.SetSize(b, 40, 16)
	b.mark = b:CreateTexture(nil, "BACKGROUND")
	b.mark:SetTexture(MEDIA .. "Glow")
	b.mark:SetBlendMode("ADD")
	b.mark:SetPoint("TOPLEFT", -14, 9)
	b.mark:SetPoint("BOTTOMRIGHT", 14, -9)
	b.mark:SetVertexColor(colour[1], colour[2], colour[3])
	b.mark:SetAlpha(0.45)
	b.mark:Hide()
	b.gem = b:CreateTexture(nil, "ARTWORK")
	b.gem:SetTexture(MEDIA .. gem)
	if tint then
		b.gem:SetVertexColor(tint[1], tint[2], tint[3])
	end
	CuratorOctoFull.SetSize(b.gem, 15, 15)
	b.gem:SetPoint("LEFT")
	b.text = S.Text(b, "GameFontHighlightSmall", "LEFT")
	b.text:SetPoint("LEFT", b.gem, "RIGHT", 2, 0)
	b.line = b:CreateTexture(nil, "ARTWORK")
	b.line:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, 1)
	b.line:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", 0, 1)
	b.line:SetHeight(1)
	CuratorOctoFull.ColorTexture(b.line, colour[1], colour[2], colour[3], 0.9)
	b.line:Hide()
	CuratorOctoFull.SetScript(b, "OnLeave", function()
		GameTooltip:Hide()
	end)
	b:Hide()
	return b
end

-- A slot of the page: a card of the album (UI/Card.lua), as on the pages of an album.
local function NewSlot(parent, i)
	local c = ns.NewCard(parent, "small")
	local col, row = CuratorOctoFull.Mod((i - 1) , COLS), math.floor((i - 1) / COLS)
	c.bx, c.by = PAD + col * (CW + GAP_X), -GRID_TOP - row * (CH + GAP_Y)
	c.col = col
	c.lift, c.dx, c.dy = 1, 0, 0
	if c.shadow then
		c.shadow:SetAlpha(0.6)
	end
	if c.RegisterForClicks then
		c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	end
	CuratorOctoFull.SetScript(c, "OnEnter", function(self)
		A:SouvSlotEnter(self)
	end)
	CuratorOctoFull.SetScript(c, "OnLeave", function(self)
		A:SouvSlotLeave(self)
	end)
	CuratorOctoFull.SetScript(c, "OnClick", function(self, button)
		A:SouvSlotClick(self, button)
	end)
	A:PlaceSlot(c)
	c:Hide()
	return c
end

function A:BuildSouvenirs()
	local f = self.frame
	if f.souvA then
		return f.souvA
	end
	local page = CreateFrame("Frame", nil, f.body)
	page:SetAllPoints()
	page:SetFrameLevel(f.body:GetFrameLevel() + 1)
	page:Hide()
	f.souvA = page
	page.slots = {}
	for i = 1, PER_PAGE do
		page.slots[i] = NewSlot(page, i)
	end
	-- (their foil, their lights)
	CuratorOctoFull.SetScript(page, "OnUpdate", function()
		local t = A.t or 0
		for _, c in ipairs(page.slots) do
			if c:IsShown() and c.Tick then
				c:Tick(t)
			end
		end
	end)
	-- the gems of the grades, from Covert on the right
	page.grades = {}
	local sv = SV()
	for g = CuratorOctoFull.Length(GEM), 1, -1 do
		local g = g; local gm = GEM[g]
		local b = NewChip(f, gm[1], gm[2], sv.GradeColor(g))
		b.grade = g
		if g == CuratorOctoFull.Length(GEM) then
			b:SetPoint("RIGHT", f, "TOPRIGHT", -16, -61)
		else
			b:SetPoint("RIGHT", page.grades[g + 1], "LEFT", -8, 0)
		end
		CuratorOctoFull.SetScript(b, "OnClick", function()
			A:SetSouvGrade(g)
		end)
		CuratorOctoFull.SetScript(b, "OnEnter", function(self)
			A:SouvGradeTip(self)
		end)
		page.grades[g] = b
	end
	-- under the page: the packages of the month to open, the button that opens one
	local foot = CreateFrame("Frame", nil, f)
	foot:SetAllPoints()
	foot:SetFrameLevel(f:GetFrameLevel() + 6)
	foot:Hide()
	page.foot = foot
	foot.text = S.Text(foot, "GameFontNormal", "LEFT")
	foot.open = S.Button(foot, L["Open a package"], 190, 22)
	foot.open:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8, 4)
	CuratorOctoFull.SetScript(foot.open, "OnClick", function()
		ns.Play(ns.SND.click)
		local m = A.svMonth
		A:Hide()
		if ns.CrateUI and ns.CrateUI.ShowSouvenir then
			ns.CrateUI:ShowSouvenir(m)
		end
	end)
	CuratorOctoFull.SetScript(foot.open, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(string.format(L["Packages to open: %d"], CuratorOctoFull.Length(SC():Packs(A.svMonth))), 1, 1, 1)
		GameTooltip:AddLine(L["No key needed."], 0.8, 0.8, 0.8, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(foot.open, "OnLeave", function()
		GameTooltip:Hide()
	end)
	-- (the album hidden: its slots as they were, its cards come in again next time)
	CuratorOctoFull.HookScript(f, "OnHide", function()
		for _, c in ipairs(page.slots) do
			if c.slideTw then
				ns.CancelTween(c.slideTw)
				c.slideTw = nil
			end
			c.lift, c.dx, c.dy = 1, 0, 0
			c:SetAlpha(1)
			c.sig = nil
			A:PlaceSlot(c)
		end
		if A.svTurnTw then
			ns.CancelTween(A.svTurnTw)
			A.svTurnTw, A.svTurnTo, A.svTurnDir = nil, nil, nil
		end
		A.svView = nil
	end)
	return page
end

-- The souvenirs of a month (month: YYYYMM; nil, the one shown before, else the newest), opened from its tile.
function A:ShowSouvenirs(month)
	if not SV() then
		return
	end
	self:Build()
	if not month then
		month = self.svMonth or (self:SouvenirMonths()[1] or {}).month or SV().Month(SV().DayOf())
	end
	if month ~= self.svMonth then
		self.svPage, self.svGrade = 1, nil
	end
	self.svMonth = month
	-- (back from it: to the tab of the souvenirs of the contents)
	self.mode, self.member, self.memberEntries, self.returnMode, self.tocReturn = "souvenirs", nil, nil, nil, true
	self:HideDetail()
	self:Reveal()
end

function A:ShowSouvenirsPage(shown)
	local f = self.frame
	if shown then
		self:BuildSouvenirs()
	end
	local page = f.souvA
	if not page then
		return
	end
	CuratorOctoFull.SetShown(page, shown)
	CuratorOctoFull.SetShown(page.foot, shown)
	if not shown then
		for _, b in pairs(page.grades) do
			b:Hide()
		end
	end
end

-- The arrows of the pages (and the wheel of the mouse).
function A:SouvenirsPage(delta)
	local pages = self.svPages or 1
	local from = self.svTurnTo or self.svPage or 1
	local p = math.max(1, math.min(pages, from + delta))
	if p ~= from then
		self:HideDetail()
		self:SouvTurnPage(p, delta > 0 and 1 or -1)
	end
end

-- The page turns as the pages of an album do: its cards slide away, a light passes over it, the next ones slide in.
function A:SouvTurnPage(p, dir)
	local page = self.frame.souvA
	ns.Play(ns.SND.page)
	self.svTurnTo, self.svTurnDir = p, dir
	if self.svTurnTw then
		ns.CancelTween(self.svTurnTw)
	end
	local any = false
	for _, c in ipairs(page.slots) do
		local _, c = _, c; if c:IsShown() and c:GetAlpha() > 0.05 then
			any = true
			if c.slideTw then
				ns.CancelTween(c.slideTw)
			end
			local x0, a0 = c.dx or 0, c:GetAlpha()
			local order = dir > 0 and c.col or (COLS - 1 - c.col)
			c.slideTw = ns.Tween(0.13, function(e)
				c.dx = x0 - 34 * dir * e
				c:SetAlpha(a0 * (1 - e))
				A:PlaceSlot(c)
			end, nil, Ease.inQuad, self, order * 0.012)
		end
	end
	self:SweepPage(dir)
	local function go()
		A.svTurnTw, A.svTurnTo = nil, nil
		A.svPage = p
		A:Refresh()
	end
	if any then
		self.svTurnTw = ns.Delay(0.13 + (COLS - 1) * 0.012, go, self)
	else
		go()
	end
end

function A:SetSouvGrade(g)
	self.svGrade = (self.svGrade ~= g) and g or nil
	self.svPage = 1
	self:HideDetail()
	ns.Play(ns.SND.page)
	self:Refresh()
	local b = self.frame.souvA.grades[g]
	if b and b:IsMouseOver() then
		self:SouvGradeTip(b)
	end
end

function A:SouvGradeTip(b)
	local sv = SV()
	local col = sv.GradeColor(b.grade)
	GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
	GameTooltip:AddLine(sv.GradeName(b.grade), col[1], col[2], col[3])
	GameTooltip:AddLine(string.format(L["Your souvenirs: %d"], b.found or 0), 1, 1, 1)
	GameTooltip:AddLine(self.svGrade == b.grade and L["Click to show all the cards"] or L["Click to show only these cards"], GOLD[1], GOLD[2], GOLD[3])
	GameTooltip:Show()
end

-- (November 24, 3 h 27) What a tooltip says of a souvenir's expertise and its certificate of the mages.
function A.SouvTipLines(tip, w)
	local sv, E, MG = SV(), ns.Expertise, ns.Mages
	if E and sv.Appraised(w) then
		tip:AddLine(string.format(L["Appraised: %s"], E.Label(sv.Grade(w))), 1, 1, 1)
		local m = sv.Marks(w)
		if m then
			tip:AddLine(E.MarksText(m), 0.75, 0.75, 0.78)
		end
	else
		tip:AddLine(L["Not appraised"], 0.75, 0.75, 0.78)
	end
	local tc = sv.Cert(w)
	local tag = (tc and MG and w.pt) and MG.TagOf(w.pt, tc) or nil
	if tag then
		tip:AddLine(string.format(L["Certified by the mages: %s"], tag), 0.86, 0.92, 1)
	end
end

-- (a card set again only when it changes: setting it loads its creature again)
local function PaintSlot(c, w)
	c.w = w
	local sv = SV()
	-- (November 24, 3 h 27: its wear, its appraisal: the tab of its grade over its top, as a copy of the albums has it)
	local g = sv.Appraised(w) and sv.Grade(w) or nil
	local sig = tostring(w.i) .. ":" .. tostring(w.g) .. ":" .. tostring(w.pt) .. ":" .. tostring(g or sv.Grade(w))
	if c.sig ~= sig then
		c.sig = sig
		local card = sv:CardOf(w)
		if card then
			c:SetCard(card, SC().CardOpts(w))
		end
	end
	A:PaintGrade(c, g)
	c:Show()
end

function A:RefreshSouvenirs()
	local f = self.frame
	local page = self:BuildSouvenirs()
	local sv = SV()
	for _, c in ipairs(f.slots) do
		c:Hide()
		c.sig = nil
	end
	f.toc:Hide()
	f.list:Hide()
	self:ShowPager(true)
	self:RefreshFooter(false)
	local m = self.svMonth or sv.Month(sv.DayOf())
	self.svMonth = m
	local all = 0
	local found = { 0, 0, 0, 0, 0, 0 }
	for _, w in ipairs(sv:Won()) do
		if sv.Month(w.d) == m then
			all = all + 1
			found[w.g] = (found[w.g] or 0) + 1
		end
	end
	local cards = self:SouvenirCards()
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(cards) / PER_PAGE))
	self.svPages = pages
	self.svPage = math.max(1, math.min(pages, self.svPage or 1))
	-- the head: its month, the souvenir packages; never a total (his word)
	self:SetTitle(sv.MonthText(m), L["Souvenir Packages"] .. "  ·  " .. string.format(L["Your souvenirs: %d"], all))
	f.bar:Hide()
	for g, b in pairs(page.grades) do
		b.found = found[g] or 0
		b.text:SetText(tostring(b.found))
		b:SetWidth(17 + math.ceil(ns.TextWidth(b.text, 12)))
		local on = self.svGrade == g
		CuratorOctoFull.SetShown(b.mark, on)
		CuratorOctoFull.SetShown(b.line, on)
		b:SetAlpha((self.svGrade and not on) and 0.5 or 1)
		b:Show()
	end
	-- its cards: those of the page come in one after the other (from the side the page turns from)
	local view = table.concat({ m, self.svPage, self.svGrade or "-", all }, ":")
	local turned = view ~= self.svView
	self.svView = view
	for i, c in ipairs(page.slots) do
		local w = cards[(self.svPage - 1) * PER_PAGE + i]
		if w then
			PaintSlot(c, w)
			if turned then
				self:SlideIn(c, i, self.svTurnDir)
			end
		else
			c:Hide()
			c.w, c.sig = nil, nil
		end
	end
	self.svTurnDir = nil
	local label = string.format(L["Page %d / %d"], self.svPage, pages)
	if self.svGrade then
		label = "|cff" .. Hex(sv.GradeColor(self.svGrade)) .. sv.GradeName(self.svGrade) .. "|r  ·  " .. label
	end
	self:SetPager(self.svPage, pages, label)
	-- (no souvenir of it yet, or none of the grade of the filter: said on it)
	CuratorOctoFull.SetShown(f.wait, CuratorOctoFull.Length(cards) == 0)
	if CuratorOctoFull.Length(cards) == 0 then
		f.wait.text:SetText(self.svGrade and L["None of this grade."] or L["No souvenir of this month yet: open one of its packages."])
	end
	-- under the page: its packages to open, the button that opens one
	local foot = page.foot
	foot.text:ClearAllPoints()
	if f.back:IsShown() then
		foot.text:SetPoint("LEFT", f.back, "RIGHT", 12, 0)
	else
		foot.text:SetPoint("LEFT", f, "BOTTOMLEFT", 14, 15)
	end
	local n = CuratorOctoFull.Length(SC():Packs(m))
	foot.text:SetText(string.format(L["Packages to open: %d"], n))
	foot.open:SetLabel(n > 0 and string.format(L["Open a package (%d)"], n) or L["See the package"])
end

-------------------------------------------------------------------------------
-- Its souvenirs under the mouse, clicked
-------------------------------------------------------------------------------
function A:SouvSlotEnter(c)
	local w = c.w
	if not w then
		return
	end
	local sv = SV()
	local col = sv.GradeColor(w.g)
	GameTooltip:SetOwner(c, "ANCHOR_RIGHT")
	GameTooltip:AddLine(sv:Name(w), col[1], col[2], col[3])
	GameTooltip:AddLine(sv.GradeName(w.g) .. "  ·  " .. L["Titanforged"], 0.86, 0.84, 0.8)
	GameTooltip:AddLine(string.format(L["Collection: %s"], sv.CollectionName(w.s)), 0.8, 0.8, 0.8)
	GameTooltip:AddLine(string.format(L["Souvenir of the live of %s"], sv.DateText(w.d)), 1, 0.84, 0.42)
	GameTooltip:AddLine(string.format(L["Pattern No. %s"], w.pt or "?"), 0.7, 0.7, 0.74)
	-- (November 24, 3 h 27: its expertise, its certificate of the mages)
	A.SouvTipLines(GameTooltip, w)
	-- (1.15.4: one that came in a trade or from the Bourse: how, and how long it waits before it can go again, Souvenirs.lua:
	-- SV.Held)
	if w.o == "t" or w.o == "m" then
		GameTooltip:AddLine(w.o == "t" and L["From a trade"] or L["Bought at the Exchange"], 0.7, 0.72, 0.78)
	end
	local held = sv.Held and sv.Held(w)
	if held == "locked" then
		GameTooltip:AddLine(string.format(L["Came in a trade: it waits %s more before it can go into a contract, the Exchange, the reseller or another trade."]
			, ns.Duration(math.max(60, (tonumber(w.tq) or 0) - CuratorOctoFull.ServerTime()))), 1, 0.8, 0.45, true)
	elseif held == "market" then
		GameTooltip:AddLine(L["Bought at the Exchange not long ago: it waits for the end of its quarantine."], 1, 0.45, 0.4, true)
	end
	GameTooltip:AddLine(L["Click to view"], GOLD[1], GOLD[2], GOLD[3])
	-- (1.15.5: in the chat, a shift-click away)
	if ns.Links and ns.Links.InsertSouv then
		ns.Links:AddHint(GameTooltip, false)
	end
	GameTooltip:Show()
	self:LiftSlot(c, 1.07)
end

function A:SouvSlotLeave(c)
	GameTooltip:Hide()
	self:LiftSlot(c, 1)
end

function A:SouvSlotClick(c, button)
	local w = c.w
	if not w or button == "RightButton" then
		return
	end
	-- (1.15.5: shift-click, the card in the chat, UI/SouvenirAlbum.lua: K:InsertSouv)
	local K = ns.Links
	if K and K.InsertSouv and K:Modified() then
		K:InsertSouv(w)
		return
	end
	ns.Play(ns.SND.cardFlip)
	self:SouvSlotLeave(c)
	self:ShowSouvenirDetail(w)
end

-------------------------------------------------------------------------------
-- A souvenir shown big, as a card of an album is (UI/Album.lua: A:ShowDetail): its place in the dark, its light, its
-- socle, the card held in the hand; what there is to know of it beside it; Inspect, the card alone on the screen
-------------------------------------------------------------------------------
local CARD_Y = 26

function A:BuildSouvDetail()
	local f = self.frame
	if f.svd then
		return f.svd
	end
	local d = CreateFrame("Button", nil, f.body)
	d:SetPoint("TOPLEFT", 3, -3)
	d:SetPoint("BOTTOMRIGHT", -3, 3)
	d:SetFrameLevel(f.body:GetFrameLevel() + 30)
	d:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	if d.SetClipsChildren then
		CuratorOctoFull.SetClipsChildren(d, true)
	end
	d.bg = d:CreateTexture(nil, "BACKGROUND")
	d.bg:SetAllPoints()
	d.dim = d:CreateTexture(nil, "BACKGROUND", nil, 1)
	d.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(d.dim, 0.01, 0.01, 0.02, 0.62)
	d.vig = d:CreateTexture(nil, "BACKGROUND", nil, 2)
	d.vig:SetAllPoints()
	d.vig:SetTexture(MEDIA .. "Vignette")
	d:Hide()
	f.svd = d
	local x0 = 44
	local cw, ch = ns.CARD_SIZES.huge[1], ns.CARD_SIZES.huge[2]
	local cx = x0 + cw / 2
	d.rays = d:CreateTexture(nil, "BORDER")
	d.rays:SetTexture(MEDIA .. "Rays")
	d.rays:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(d.rays, 660, 660)
	d.rays:SetPoint("CENTER", d, "LEFT", cx, CARD_Y)
	-- (November 24, 3 h 27: the gold of a 10 at the expert's, as the album's, UI/Expertise.lua)
	d.rays2 = d:CreateTexture(nil, "BORDER", nil, 1)
	d.rays2:SetTexture(MEDIA .. "Rays")
	d.rays2:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(d.rays2, 880, 880)
	d.rays2:SetPoint("CENTER", d, "LEFT", cx, CARD_Y)
	d.rays2:SetVertexColor(1, 0.78, 0.36)
	d.rays2:SetAlpha(0)
	d.halo = d:CreateTexture(nil, "BORDER", nil, 2)
	d.halo:SetTexture(MEDIA .. "Glow")
	d.halo:SetBlendMode("ADD")
	d.halo:SetPoint("CENTER", d, "LEFT", cx, CARD_Y)
	CuratorOctoFull.SetSize(d.halo, 560, 640)
	d.spot = d:CreateTexture(nil, "BORDER", nil, 3)
	d.spot:SetTexture(MEDIA .. "Spotlight")
	d.spot:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(d.spot, 330, 520)
	d.spot:SetPoint("TOP", d, "TOPLEFT", cx, 30)
	d.spot:SetVertexColor(1, 0.95, 0.85)
	d.spot:SetAlpha(0.32)
	d.ped = d:CreateTexture(nil, "ARTWORK")
	d.ped:SetTexture(MEDIA .. "Pedestal")
	CuratorOctoFull.SetSize(d.ped, 340, 128)
	d.ped:SetPoint("CENTER", d, "LEFT", cx, CARD_Y - ch / 2 - 36)
	d.pedGlow = d:CreateTexture(nil, "ARTWORK", nil, 1)
	d.pedGlow:SetTexture(MEDIA .. "Glow")
	d.pedGlow:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(d.pedGlow, 330, 80)
	d.pedGlow:SetPoint("CENTER", d.ped, "CENTER", 0, 16)
	d.seat = CreateFrame("Frame", nil, d)
	CuratorOctoFull.SetSize(d.seat, 1, 1)
	d.seat:SetPoint("CENTER", d, "LEFT", cx, CARD_Y)
	d.holder = CreateFrame("Frame", nil, d)
	CuratorOctoFull.SetSize(d.holder, 1, 1)
	d.holder:SetPoint("CENTER", d.seat, "CENTER")
	local card = ns.NewCard(d.holder, "huge")
	card:SetPoint("CENTER", d.holder, "CENTER")
	ns.Inspect:Attach(card, d.holder, { zoom = { 0.85, 1.25, 1 } })
	d:EnableMouseWheel(true)
	CuratorOctoFull.SetScript(d, "OnMouseWheel", function() end)
	d.card = card
	d.inspect = S.Button(d, L["Inspect"], 150, 24)
	d.inspect:SetPoint("TOP", d.ped, "BOTTOM", 0, 26)
	d.inspect:SetFrameLevel(card:GetFrameLevel() + 20)
	CuratorOctoFull.SetScript(d.inspect, "OnClick", function()
		if d.w then
			SC():View(d.w)
		end
	end)
	d.hint = S.Text(d, "GameFontDisableSmall")
	d.hint:SetPoint("TOP", d.inspect, "BOTTOM", 0, -6)
	local fx = CreateFrame("Frame", nil, d)
	fx:SetAllPoints()
	fx:SetFrameLevel(card:GetFrameLevel() + 14)
	d.motes = ns.Particles:New(fx, 40)
	d.sparks = ns.Particles:New(fx, 40)
	-- what there is to know: a dark panel, lines of gold above and under it
	local x1 = x0 + cw + 40
	local textW = PAGE_W - 6 - x1 - 40
	d.panel = d:CreateTexture(nil, "BORDER", nil, 4)
	d.panel:SetPoint("TOPRIGHT", -18, -34)
	CuratorOctoFull.ColorTexture(d.panel, 0.01, 0.01, 0.03, 0.5)
	d.ruleTop = S.Divider(d, textW + 36, 1)
	d.ruleTop:SetPoint("BOTTOM", d.panel, "TOP", 0, 0)
	d.ruleBot = S.Divider(d, textW + 36, 1)
	d.ruleBot:SetPoint("TOP", d.panel, "BOTTOM", 0, 0)
	d.name = S.Text(d, "GameFontNormalHuge", "LEFT")
	d.name:SetPoint("TOPLEFT", x1, -60)
	d.name:SetWidth(textW)
	CuratorOctoFull.SetWordWrap(d.name, true)
	d.gem = d:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(d.gem, 22, 22)
	d.gem:SetPoint("TOPLEFT", d.name, "BOTTOMLEFT", -2, -9)
	d.rar = S.Text(d, "GameFontNormalLarge", "LEFT")
	d.rar:SetPoint("LEFT", d.gem, "RIGHT", 5, 0)
	d.line = S.Text(d, "GameFontHighlight", "LEFT")
	d.line:SetPoint("TOPLEFT", d.gem, "BOTTOMLEFT", 2, -10)
	d.rule = S.Divider(d, textW, 0.9)
	d.rule:SetPoint("TOPLEFT", d.line, "BOTTOMLEFT", 0, -12)
	d.live = S.Text(d, "GameFontHighlight", "LEFT")
	d.live:SetPoint("TOPLEFT", d.rule, "BOTTOMLEFT", 0, -12)
	d.live:SetTextColor(1, 0.84, 0.42)
	d.coll = S.Text(d, "GameFontHighlight", "LEFT")
	d.coll:SetPoint("TOPLEFT", d.live, "BOTTOMLEFT", 0, -8)
	d.coll:SetWidth(textW)
	CuratorOctoFull.SetWordWrap(d.coll, true)
	d.pattern = S.Text(d, "GameFontHighlight", "LEFT")
	d.pattern:SetPoint("TOPLEFT", d.coll, "BOTTOMLEFT", 0, -8)
	d.pattern:SetTextColor(1, 0.8, 0.42)
	-- (November 24, 3 h 27, his words: « elles sont déjà certifié par un mage (Tu metteras un mage random du jeu) ») its
	-- certificate of the mages: its family and its number, the master who signed it, the number of his certificate; the
	-- certificate itself a click away (UI/Mages.lua)
	d.cert = S.Text(d, "GameFontHighlight", "LEFT")
	d.cert:SetPoint("TOPLEFT", d.pattern, "BOTTOMLEFT", 0, -8)
	d.cert:SetWidth(textW - 170)
	CuratorOctoFull.SetWordWrap(d.cert, false)
	d.cert:SetTextColor(0.86, 0.92, 1)
	d.certB = S.Button(d, L["See the certificate"], 160, 20)
	d.certB:SetPoint("LEFT", d.cert, "LEFT", textW - 162, 0)
	CuratorOctoFull.SetScript(d.certB, "OnClick", function(b)
		A:SouvCert(b)
	end)
	d.certBy = S.Text(d, "GameFontHighlightSmall", "LEFT")
	d.certBy:SetPoint("TOPLEFT", d.cert, "BOTTOMLEFT", 0, -5)
	d.certBy:SetWidth(textW)
	CuratorOctoFull.SetWordWrap(d.certBy, false)
	d.certBy:SetTextColor(0.6, 0.72, 0.86)
	d.found = S.Text(d, "GameFontHighlight", "LEFT")
	d.found:SetPoint("TOPLEFT", d.certBy, "BOTTOMLEFT", 0, -8)
	d.found:SetTextColor(0.8, 0.8, 0.8)
	-- (3 h 27: « elles seront gradable via la banque! ») its expertise: the tab of its grade, when, the expert's certificate,
	-- its marks; at a banker, the button that has it appraised (UI/Expertise.lua: the scene of the expert, here); at an
	-- enchanter, the one that asks for a restoration, and he says no (« Elles ne peuvent pas etre aussi restauré »)
	local ap = CreateFrame("Frame", nil, d)
	d.textW = textW
	CuratorOctoFull.SetSize(ap, textW, 44)
	ap:SetPoint("TOPLEFT", d.found, "BOTTOMLEFT", 0, -14)
	ap.tab = ns.ExpertiseUI.Tab(ap, 92, 22)
	ap.tab:SetPoint("TOPLEFT", 0, 0)
	ap.line = S.Text(ap, "GameFontHighlight", "LEFT")
	CuratorOctoFull.SetWordWrap(ap.line, false)
	ap.marks = S.Text(ap, "GameFontHighlightSmall", "LEFT")
	ap.marks:SetPoint("TOPLEFT", 0, -30)
	ap.marks:SetWidth(textW)
	CuratorOctoFull.SetWordWrap(ap.marks, true)
	local b = S.Button(ap, "", 180, 22)
	b:SetPoint("TOPRIGHT", 0, 0)
	if b.SetMotionScriptsWhileDisabled then
		CuratorOctoFull.SetMotionScriptsWhileDisabled(b, true)
	end
	CuratorOctoFull.SetScript(b, "OnClick", function()
		A:SouvApprClick(d)
	end)
	CuratorOctoFull.SetScript(b, "OnEnter", function(self)
		A:SouvApprTip(d, self)
	end)
	CuratorOctoFull.SetScript(b, "OnLeave", function()
		GameTooltip:Hide()
	end)
	CuratorOctoFull.SetScript(b, "OnUpdate", function(self)
		if self.armed and GetTime() - self.armed >= 3 then
			self.armed = nil
			A:PaintSouvAppraise(d)
		end
	end)
	ap.button = b
	d.appr, d.apprB = ap, b
	-- the enchanter's words, in a bubble over what there is to know (UI/SouvenirAlbum.lua: A:SouvRestoreNo)
	local bu = CreateFrame("Button", nil, d)
	CuratorOctoFull.SetSize(bu, textW + 10, 92)
	bu:SetPoint("TOPLEFT", ap, "BOTTOMLEFT", -6, -4)
	bu:SetFrameLevel(d:GetFrameLevel() + 40)
	bu.bg = bu:CreateTexture(nil, "BACKGROUND")
	bu.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(bu.bg, 0.03, 0.02, 0.07, 0.94)
	bu.edge = bu:CreateTexture(nil, "BORDER")
	bu.edge:SetPoint("TOPLEFT", 0, 0)
	bu.edge:SetPoint("BOTTOMLEFT", 0, 0)
	bu.edge:SetWidth(3)
	CuratorOctoFull.ColorTexture(bu.edge, 0.66, 0.58, 1, 0.95)
	bu.top = bu:CreateTexture(nil, "BORDER")
	bu.top:SetPoint("TOPLEFT", 0, 0)
	bu.top:SetPoint("TOPRIGHT", 0, 0)
	bu.top:SetHeight(1)
	CuratorOctoFull.ColorTexture(bu.top, 0.66, 0.58, 1, 0.55)
	bu.tail = bu:CreateTexture(nil, "BACKGROUND")
	bu.tail:SetTexture("Interface\\Buttons\\WHITE8X8")
	CuratorOctoFull.SetSize(bu.tail, 14, 14)
	bu.tail:SetPoint("CENTER", bu, "TOPRIGHT", -48, 0)
	bu.tail:SetVertexColor(0.03, 0.02, 0.07, 0.94)
	CuratorOctoFull.SetRotation(bu.tail, math.pi / 4)
	bu.icon = bu:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(bu.icon, 30, 30)
	bu.icon:SetPoint("TOPLEFT", 12, -10)
	bu.icon:SetTexture("Interface\\Icons\\Trade_Engraving")
	bu.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	bu.name = S.Text(bu, "GameFontNormal", "LEFT")
	bu.name:SetPoint("TOPLEFT", bu.icon, "TOPRIGHT", 10, 0)
	bu.name:SetTextColor(0.78, 0.72, 1)
	bu.text = S.Text(bu, "GameFontHighlight", "LEFT")
	bu.text:SetPoint("TOPLEFT", bu.name, "BOTTOMLEFT", 0, -5)
	bu.text:SetWidth(textW - 54)
	CuratorOctoFull.SetWordWrap(bu.text, true)
	bu.text:SetJustifyV("TOP")
	CuratorOctoFull.SetScript(bu, "OnClick", function(self)
		A:SouvBubbleHide(d, true)
	end)
	bu:Hide()
	d.bubble = bu
	d.set = d:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(d.set, 22, 22)
	d.set:SetPoint("TOPLEFT", ap, "BOTTOMLEFT", -2, -14)
	d.set:SetTexture(MEDIA .. "SetSouvenir")
	d.num = S.Text(d, "GameFontDisable", "LEFT")
	d.num:SetPoint("LEFT", d.set, "RIGHT", 6, 0)
	-- (1.15.5, his words of November 24, 15 h 08: « partager les cartes souvenirs ») the card in the chat, the very card
	-- (UI/SouvenirAlbum.lua: K:InsertSouv); a shift-click on it in the album does the same
	d.share = S.Button(d, L["Show in the chat"], 180, 22)
	d.share:SetPoint("TOPLEFT", d.set, "BOTTOMLEFT", 2, -12)
	d.share:SetFrameLevel(card:GetFrameLevel() + 20)
	CuratorOctoFull.SetScript(d.share, "OnClick", function()
		local sv, K = SV(), ns.Links
		if d.w and sv and K and K.InsertSouv then
			K:InsertSouv(sv:Card(d.w.i) or d.w)
		end
	end)
	d.lens = S.Text(d, "GameFontHighlightSmall", "LEFT")
	d.lens:SetPoint("TOPLEFT", d.share, "BOTTOMLEFT", 0, -12)
	d.lens:SetWidth(textW)
	CuratorOctoFull.SetWordWrap(d.lens, true)
	d.lens:SetTextColor(0.8, 0.8, 0.8)
	d.panel:SetPoint("BOTTOMLEFT", d.lens, "BOTTOMLEFT", -20, -40)
	CuratorOctoFull.SetScript(d, "OnUpdate", function(_, elapsed)
		d.t = (d.t or 0) + elapsed
		local tn = card.turn
		if tn.dragging or tn.target or tn.vy ~= 0 then
			d.idle = 0
		else
			d.idle = (d.idle or 0) + elapsed
			if d.idle > 2.5 then
				card.turnFacing = (card.turnFacing or 0.4) + elapsed * 0.35
			end
		end
		ns.Inspect:Update(card, elapsed)
		if card.Tick then
			card:Tick(d.t)
		end
		-- (the card of the streamer, lenticular: another face as it turns)
		SC().Lenticular(card)
		CuratorOctoFull.SetRotation(d.rays, d.t * 0.1)
		d.pedGlow:SetAlpha((d.pedA or 0.3) * (0.8 + 0.2 * math.sin(d.t * 2)))
		if (d.grade or 1) >= 4 then
			d.moteT = (d.moteT or 0) - elapsed
			if d.moteT <= 0 then
				d.moteT = 0.32 - 0.05 * (d.grade - 4)
				local mx = cx - (d:GetWidth() or 762) / 2
				d.motes:Rise(mx - 110, mx + 110, CARD_Y - ch / 2 - 12, d.col or GOLD, 1, 300, 2.4, 14)
			end
		end
	end)
	-- (November 24, 3 h 27: the scene of the expert on this page, UI/Expertise.lua; what steps aside during it)
	ns.ExpertiseUI:BuildCeremony(d, { d.name, d.gem, d.rar, d.line, d.rule, d.live, d.coll, d.pattern, d.cert, d.certB, d.certBy, d.found,
		d.appr, d.set, d.num, d.share, d.lens, d.hint, d.inspect, d.bubble })
	CuratorOctoFull.HookScript(d, "OnHide", function()
		A:SouvBubbleHide(d, true)
	end)
	return d
end

function A:ShowSouvenirDetail(w)
	local sv = SV()
	local card = sv and sv:CardOf(w)
	if not card then
		return
	end
	local d = self:BuildSouvDetail()
	self:HideDetail()
	d.w = w
	-- (November 24, 3 h 27: the card the scene of the expert knows it by, UI/Expertise.lua: XU.Shown)
	d.souvShown = card
	d.grade = w.g
	local col = sv.GradeColor(w.g)
	d.col = col
	-- the photo of the place of its collection, cut to the page
	local s = card.series
	d.bg:SetTexture(MEDIA .. ((s and s.studio) or "StudioElwynn"))
	local fw, fh = d:GetWidth(), d:GetHeight()
	local u = ((fw and fh and fh > 0) and (fw / fh) or 1.38) / 2
	d.bg:SetTexCoord(0.5 - u / 2, 0.5 + u / 2, 0, 1)
	local opts = SC().CardOpts(w)
	opts.facing = 0.4
	d.card:SetCard(card, opts)
	d.card:ShowSide("front")
	ns.Inspect:Reset(d.card, 0, 1)
	-- (November 24, 3 h 27: in its case when it was appraised, at the zoom of its case)
	self:SouvPaintCase(d, "show")
	d.halo:SetVertexColor(col[1], col[2], col[3])
	d.rays:SetVertexColor(col[1], col[2], col[3])
	d.pedGlow:SetVertexColor(0.6 + 0.4 * col[1], 0.6 + 0.4 * col[2], 0.6 + 0.4 * col[3])
	d.pedA = 0.22 + 0.06 * w.g
	d.motes:Clear()
	d.sparks:Clear()
	d.moteT = 0.4
	local gm = GEM[w.g] or GEM[1]
	d.gem:SetTexture(MEDIA .. gm[1])
	if gm[2] then
		d.gem:SetVertexColor(gm[2][1], gm[2][2], gm[2][3])
	else
		d.gem:SetVertexColor(1, 1, 1)
	end
	S.SetFontObject(d.name, "GameFontNormalHuge")
	local name = sv:Name(w)
	d.name:SetText(name)
	if ns.TextWidth(d.name) > d.name:GetWidth() * 0.98 then
		S.Fit(d.name, name, d.name:GetWidth() * 0.98, 19, 15)
	end
	d.name:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	d.rar:SetText(sv.GradeName(w.g))
	d.rar:SetTextColor(col[1], col[2], col[3])
	d.line:SetText(L["Titanforged"] .. "  ·  " .. L["Souvenir"])
	d.live:SetText(string.format(L["Souvenir of the live of %s"], sv.DateText(w.d)))
	d.coll:SetText(string.format(L["Collection: %s"], sv.CollectionName(w.s)))
	d.pattern:SetText(string.format(L["Pattern No. %s"], w.pt or "?"))
	-- (November 24, 3 h 27: its certificate of the mages, its expertise; the enchanter's bubble of before put away)
	self:SouvPaintCert(d)
	self:SouvBubbleHide(d, true)
	self:PaintSouvAppraise(d)
	if tonumber(w.t) and tonumber(w.t) > 0 then
		-- (1.15.4: one that came in a trade or from the Bourse says so after it)
		local came = (w.o == "t" and L["From a trade"]) or (w.o == "m" and L["Bought at the Exchange"]) or nil
		d.found:SetText((w.h == "k" and L["From a contract"] or L["From a souvenir package"]) .. "  ·  " .. date("%d/%m/%Y", w.t)
			.. (came and ("  ·  " .. came) or ""))
	else
		d.found:SetText("")
	end
	d.num:SetText(sv.PackTitle({ d = w.d }))
	d.lens:SetText(card.streamer and L["A lenticular card: turn it, or move the mouse over it, and the streamer makes another face."] or "")
	d.hint:SetText(L["Drag to turn the card"])
	d.idle = 0
	d:SetAlpha(0)
	d:Show()
	self:PaintBack()
	local rays = RAYS[w.g] or 0.2
	d.rays:SetAlpha(0)
	d.halo:SetAlpha(0)
	ns.Tween(0.2, function(k)
		d:SetAlpha(k)
	end, nil, Ease.outQuad, self)
	local c = d.card
	ns.Tween(0.45, function(k, raw)
		c:ClearAllPoints()
		c:SetPoint("CENTER", d.holder, "CENTER", 0, -26 * (1 - k))
		c:SetAlpha(math.min(1, raw * 3))
		d.rays:SetAlpha(rays * k)
		d.halo:SetAlpha((0.18 + 0.05 * w.g) * k)
	end, nil, Ease.outBack, self)
	ns.Delay(0.2, function()
		if d.w ~= w then
			return
		end
		local x = 44 + c.W / 2 - (d:GetWidth() or 762) / 2
		local y = CARD_Y - c.H / 2 - 10
		d.sparks:Burst(x, y, col, 8 + 3 * w.g, 160, 0.7, 16)
	end, self)
	ns.Delay(0.25, function()
		if d.w == w and d.card.Animate then
			d.card:Animate(self)
		end
	end, self)
end

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 24, 3 h 27: « Il faut ajouter le float! (L'usure) sur ces cartes là aussi! Car elles
-- seront gradable via la banque! », « elles sont déjà certifié par un mage (Tu metteras un mage random du jeu) », « Elles
-- ne peuvent pas etre aussi restauré. (L'enchanteur qui a une bulle de texte en mode "Je veux restaurer une carte
-- souvenir" et la il dit non je ne peux pas tu trouves une belle excuse!) ») A souvenir shown big: its case when it was
-- appraised, its certificate of the mages (the master who signed it, the certificate itself a click away), its
-- expertise at a banker (the scene of the expert, UI/Expertise.lua, on this page), the enchanter who says no.
-------------------------------------------------------------------------------
local BUB = {} -- (the owner of the bubble's tweens)
-- why its expertise cannot be had now (UI/CaseDetail.lua says the same)
local WHY = {
	bank = "At a banker: open your bank, then this card in your album.",
	done = "Appraised already: a copy is appraised once.",
	rubies = "Not enough rubies.",
	closed = "Curator is closed: nothing can be bought.",
}

-- Its case when it was appraised (Souvenirs.lua: SV:LabelOf), at the zoom of its case (how: "show" at once, else easing to
-- it), as the album shows a copy appraised (UI/Expertise.lua: XU:PaintDetail).
function A:SouvPaintCase(d, how)
	local XU, sv = ns.ExpertiseUI, SV()
	local c = d.card
	local w = d.w and (sv:Card(d.w.i) or d.w)
	local info = (w and sv.Appraised(w)) and sv:LabelOf(w) or nil
	c:SlabAlpha(1)
	c:SetSlab(info)
	local t = c.turn
	if t and XU then
		local z = info and XU.SLAB_ZOOMS or XU.CARD_ZOOMS
		t.min, t.max = z[1], z[2]
		local at = info and XU.SLAB_ZOOM or 1
		if how == "show" then
			t.zoom, t.zoomTo = at, at
			if t.holder then
				t.holder:SetScale(at)
			end
		else
			t.zoomTo = at
		end
	end
end

-- Its certificate of the mages: its family and its number (in the colour of its family), the master who signed it, the
-- number of his certificate.
function A:SouvPaintCert(d)
	local sv, MG, E = SV(), ns.Mages, ns.Expertise
	local w = d.w
	local tc, master, no = sv.Cert(w)
	local tag = (tc and MG and w.pt) and MG.TagOf(w.pt, tc) or nil
	d.cert:SetText(tag and string.format(L["Certified by the mages: %s"], tag) or "")
	CuratorOctoFull.SetShown(d.certB, tag ~= nil and ns.MagesUI ~= nil)
	local by = master and string.format(L["Signed by %s, master of the mages"], master) or ""
	if master and no and E then
		by = by .. "  ·  " .. string.format(L["No. %s"], E.CertText(no))
	end
	d.certBy:SetText(by)
end

-- Its certificate itself, in its window beside the album (a click again puts it away).
function A:SouvCert()
	local f = self.frame
	local d = f and f.svd
	local w = d and d.w
	local MU, MG, sv = ns.MagesUI, ns.Mages, SV()
	if not (w and MU and MG) then
		return
	end
	if MU.win and MU.win:IsShown() and MU.win.anchor == f then
		MU:HideCertWindow(f)
		return
	end
	local tc, master, no = sv.Cert(w)
	local info = (tc and w.pt) and MG.Info(w.pt) or nil
	if not info then
		return
	end
	info.t, info.m, info.by, info.no = tc.t, tc.m, master, no
	info.cardName = sv:Name(w)
	info.subText = table.concat({ L["Titanforged"], L["Souvenir"], sv.CollectionName(w.s) }, "  ·  ")
	MU:ShowCertWindow(info, f)
end

-- Its expertise: the tab of its grade, when, the expert's certificate, its marks; the button of the expert at a banker (a
-- first click arms it, a second within three seconds has it appraised), the one of the enchanter at an enchanter.
function A:PaintSouvAppraise(d)
	local ap = d and d.appr
	local XU, E, R, RB, sv = ns.ExpertiseUI, ns.Expertise, ns.Restore, ns.Rubies, SV()
	if not (ap and d.w and sv and E) then
		return
	end
	if XU and XU.cer and XU.cer.d == d then
		return
	end
	local w = sv:Card(d.w.i) or d.w
	local b = ap.button
	local enchanter = R and R.AtEnchanter and R:AtEnchanter() or false
	-- (at an enchanter, one appraised: his button on the line of its marks, short, the line of its expertise whole beside
	-- its tab; it said only « Expertise du... » beside it)
	local low = enchanter and sv.Appraised(w)
	b:ClearAllPoints()
	b:SetPoint("TOPRIGHT", 0, low and -25 or 0)
	ap:SetHeight(low and 54 or 44)
	ap.marks:SetWidth((d.textW or 374) - (low and 190 or 0))
	ap.line:ClearAllPoints()
	if sv.Appraised(w) then
		local g = sv.Grade(w)
		ap.tab:SetGrade(g)
		ap.line:SetPoint("LEFT", ap.tab, "RIGHT", 12, 0)
		ap.line:SetWidth((d.textW or 374) - 104)
		local parts = {}
		if tonumber(w.at) then
			parts[CuratorOctoFull.Length(parts) + 1] = string.format(L["Appraised on %s"], date("%d/%m/%Y", w.at))
		end
		if tonumber(w.ce) then
			parts[CuratorOctoFull.Length(parts) + 1] = string.format(L["No. %s"], E.CertText(w.ce))
		end
		ap.line:SetText(table.concat(parts, "  ·  "))
		ap.line:SetTextColor(0.86, 0.86, 0.86)
		local m = E.DecodeMarks(w.m)
		ap.marks:SetText(m and E.MarksText(m) or "")
		ap.marks:SetTextColor(0.78, 0.8, 0.86)
	else
		ap.tab:Hide()
		ap.line:SetPoint("TOPLEFT", 0, -4)
		ap.line:SetWidth((d.textW or 374) - 190)
		ap.line:SetText(L["Not appraised"])
		ap.line:SetTextColor(0.7, 0.7, 0.74)
		ap.marks:SetText(E:AtBank() and L["The expert of the bank appraises this copy: once, for good."]
			or L["At a banker, an expert appraises this copy: once, for good."])
		ap.marks:SetTextColor(0.62, 0.64, 0.7)
	end
	-- (at an enchanter: he is asked, and says no)
	if enchanter then
		b.mode, b.armed, b.why = "restore", nil, nil
		b:SetLabel(L["Restore"])
		CuratorOctoFull.SetEnabled(b, true)
		b:Show()
		return
	end
	b.mode = "appraise"
	if sv.Appraised(w) then
		b.armed = nil
		b:Hide()
		return
	end
	b:Show()
	local ok, why = sv:CanAppraise(w.i)
	b.why = why
	local price = RB.Text(sv:AppraisePrice(w), 13)
	if b.armed and b.armedId == w.i and GetTime() - b.armed < 3 then
		b:SetLabel(L["Confirm"] .. " · " .. price)
	else
		b:SetLabel(L["Appraise"] .. " · " .. price)
	end
	CuratorOctoFull.SetEnabled(b, ok and true or false)
end

function A:SouvApprTip(d, b)
	local sv = SV()
	local w = d.w and (sv:Card(d.w.i) or d.w)
	if not w then
		return
	end
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	if b.mode == "restore" then
		GameTooltip:AddLine(L["Restoration"], 1, 1, 1)
		GameTooltip:Show()
		return
	end
	GameTooltip:AddLine(L["The expertise of a card"], 1, 1, 1)
	GameTooltip:AddLine(L["Its exact grade, hidden in its condition, told once and for all: it goes into its case."], 0.85, 0.85, 0.85, true)
	GameTooltip:AddLine(string.format(L["Price: %s"], ns.Rubies.Text(sv:AppraisePrice(w), 13)), 1, 0.82, 0.25)
	local why = b.why == "guard" and ns.Guard and ns.Guard.SHORT or WHY[b.why or ""]
	if why then
		GameTooltip:AddLine(L[why], 1, 0.45, 0.4, true)
	elseif b.armed then
		GameTooltip:AddLine(L["Click again to confirm."], 0.3, 1, 0.3)
	else
		GameTooltip:AddLine(L["Click, then click again to confirm."], 0.3, 1, 0.3)
	end
	GameTooltip:AddLine(string.format(L["Your rubies: %s"], ns.Rubies.Purse(13)), 1, 0.64, 0.68)
	GameTooltip:Show()
end

-- The button of the block: at an enchanter, he says no; at a banker, a first click arms it, a second appraises it (the
-- scene of the expert, on this page).
function A:SouvApprClick(d)
	local XU, E, sv = ns.ExpertiseUI, ns.Expertise, SV()
	local b = d.apprB
	if b.mode == "restore" then
		return self:SouvRestoreNo(d)
	end
	local w = d.w and sv:Card(d.w.i)
	if not (w and XU and E) or XU.cer then
		return
	end
	if ns.Beta and ns.Beta.Blocked and ns.Beta:Blocked() then
		return
	end
	local ok, why = sv:CanAppraise(w.i)
	if not ok then
		ns.Play(ns.SND.close)
		b.why = why
		self:SouvApprTip(d, b)
		return
	end
	if not (b.armed and b.armedId == w.i and GetTime() - b.armed < 3) then
		b.armed, b.armedId = GetTime(), w.i
		ns.Play(ns.SND.click)
		self:PaintSouvAppraise(d)
		self:SouvApprTip(d, b)
		return
	end
	b.armed, b.armedId = nil, nil
	-- (its grade told by the scene only: what is painted waits for its end)
	XU.busy = true
	local res, why2 = sv:Appraise(w.i)
	if not res then
		XU.busy = nil
		ns.Play(ns.SND.close)
		b.why = why2
		self:PaintSouvAppraise(d)
		return
	end
	GameTooltip:Hide()
	self:SouvBubbleHide(d, true)
	d.w = res
	XU:Begin({ detail = d, card = d.souvShown, grade = sv.Grade(res), marks = E.DecodeMarks(res.m), cert = tonumber(res.ce), id = res.i,
		name = sv:Name(res), label = sv:LabelOf(res), glow = sv.GradeColor(res.g), onEnd = function()
			A:SouvAfterAppraise(d)
		end })
	XU.busy = nil
	-- (the scene not shown: its page painted at once)
	if not (XU.cer and XU.cer.d == d) then
		self:SouvAfterAppraise(d)
	end
end

-- After the scene: what there is to know of it as it is now.
function A:SouvAfterAppraise(d)
	local sv = SV()
	if not (d and d.w) then
		return
	end
	d.w = sv:Card(d.w.i) or d.w
	self:SouvPaintCase(d)
	self:SouvPaintCert(d)
	self:PaintSouvAppraise(d)
end

-- (« L'enchanteur qui a une bulle de texte [...] et la il dit non je ne peux pas tu trouves une belle excuse! ») Asked to
-- restore a souvenir, the enchanter says no (Souvenirs.lua: SV.SAY_NO_RESTORE): in a bubble over what there is to know of
-- it, in the chat as he speaks, under his greeting in his window of dialogue.
function A:SouvRestoreNo(d)
	local R, sv = ns.Restore, SV()
	if not (R and sv and sv.SAY_NO_RESTORE) then
		return
	end
	-- (never the same twice in a row: one of the others, whatever the dice say)
	local others = {}
	for _, k in ipairs(sv.SAY_NO_RESTORE) do
		if L[k] ~= d.lastNo then
			others[CuratorOctoFull.Length(others) + 1] = k
		end
	end
	local line = R:Line(CuratorOctoFull.Length(others) > 0 and others or sv.SAY_NO_RESTORE)
	d.lastNo = line
	R:Say(line)
	if ns.Gossip and ns.Gossip.open then
		ns.Gossip:Say(line)
	end
	ns.Play(ns.SND.tell)
	self:SouvBubble(d, R:Who() or L["Restoration"], line)
end

function A:SouvBubble(d, who, line)
	local bu = d and d.bubble
	if not bu then
		return
	end
	ns.CancelOwner(BUB)
	bu.name:SetText(who or "")
	bu.text:SetText(string.format(L["“%s”"], line))
	bu:SetHeight(math.max(64, 10 + 16 + 5 + (CuratorOctoFull.GetStringHeight(bu.text) or 30) + 14))
	bu:SetAlpha(0)
	bu:Show()
	ns.Tween(0.18, function(e)
		bu:SetAlpha(e)
	end, nil, Ease.outQuad, BUB)
	ns.Delay(9, function()
		A:SouvBubbleHide(d)
	end, BUB)
end

function A:SouvBubbleHide(d, quick)
	local bu = d and d.bubble
	if not (bu and bu:IsShown()) then
		return
	end
	ns.CancelOwner(BUB)
	if quick then
		bu:Hide()
		return
	end
	ns.Tween(0.3, function(e)
		bu:SetAlpha(1 - e)
	end, function()
		bu:Hide()
	end, Ease.outQuad, BUB)
end

-- (a banker, an enchanter, rubies come or go: its block as it is now)
for _, ev in ipairs({ "BANK_CHANGED", "ENCHANTER_CHANGED", "RUBIES_CHANGED" }) do
	ns.On(ev, function()
		local f = A.frame
		local d = f and f.svd
		if d and d:IsShown() and d.w then
			A:PaintSouvAppraise(d)
		end
	end)
end

-- (the souvenir shown big goes with the detail of the album: Back, another page, another mode)
do
	local hideDetail = A.HideDetail
	function A:HideDetail(...)
		local f = self.frame
		local d = f and f.svd
		if d and d:IsShown() then
			d.card.turn.dragging = false
			d:Hide()
			d.w = nil
			self:PaintBack()
		end
		return hideDetail(self, unpack(arg, 1, arg.n))
	end

	local paintBack = A.PaintBack
	function A:PaintBack(...)
		paintBack(self, unpack(arg, 1, arg.n))
		local f = self.frame
		local back = (self.mode == "souvenirs" and self.tocReturn == true) or (f and f.svd and f.svd:IsShown())
		if back and f.back and not f.back:IsShown() then
			f.back:Show()
			f.boosters:ClearAllPoints()
			f.farm:ClearAllPoints()
			f.boosters:SetPoint("LEFT", f.back, "RIGHT", 12, 0)
			f.farm:SetPoint("LEFT", f.back, "RIGHT", 8, 0)
		end
	end

	local goBack = A.GoBack
	function A:GoBack(...)
		local f = self.frame
		if f and f:IsShown() and f.svd and f.svd:IsShown() then
			self:HideDetail()
			ns.Play(ns.SND.page)
			return true
		end
		if f and f:IsShown() and self.mode == "souvenirs" and self.tocReturn then
			ns.Play(ns.SND.page)
			self.tocTab = "souvenirs"
			self:SetMode("contents")
			return true
		end
		return goBack(self, unpack(arg, 1, arg.n))
	end
end

-- (a package opened, a contract signed: the page as it is now)
ns.On("SOUVENIRS_CHANGED", function()
	local f = A.frame
	if f and f:IsShown() and (A.mode == "souvenirs" or (A.mode == "contents" and A.tocTab == "souvenirs")) then
		A:Refresh()
	end
end)

-------------------------------------------------------------------------------
-- (1.15.5, his words of November 24, 15 h 08 and 15 h 09: « pourquoi tu n'as pas mis le chat qu'on pouvait partager les
-- cartes souvenirs », « que ça reprenne bien les titanforged et tout ») A souvenir in the chat, as a card of a case is
-- (UI/CaseShow.lua). Shift-click it (its page of the album, shown big, the inventory, a trade, as it comes out of its
-- package): "[Curator: <name> #v.<its pack>]" (Souvenirs.lua: SV.ShownPack, the very card, its condition veiled). With
-- Curator it shows as a link in the colour of its grade, its name in your own language, its family and its number of the
-- titans, its grade once appraised; over it, the card in a tooltip; a click opens it in the window of the cards shown
-- (UI/Links.lua), the very card: titanforged, its pattern, its wear, its case once appraised, its certificate of the
-- mages, its live, when it came out, what I have of it, who showed it; a shift-click puts it in the chat again. A version
-- of before shows the text.
-------------------------------------------------------------------------------
local K = ns.Links
local SOUV_TOKEN = "%[Curator: ([^%[%]]-) #(v%.[%w%.%-]+)%]"

local function Secret(v)
	return issecretvalue and issecretvalue(v) or false
end

-- The text a souvenir is sent as (w: one of mine, or a thing as it travels; nil: none).
function K:SouvToken(w)
	local sv = SV()
	local pack = sv and sv.ShownPack(w)
	if not pack then
		return nil
	end
	local name = string.gsub((sv:Name(w) or "?"), "[%[%]]", "")
	return string.format(("[Curator: %s #%s]"), name, pack)
end

-- Puts a souvenir in the chat (in the line being typed, else in a new one).
function K:InsertSouv(w)
	local text = self:SouvToken(w)
	if not text then
		return false
	end
	local U = ChatFrameUtil
	local insert = (U and U.InsertLink) or ChatEdit_InsertLink
	if insert then
		local ok, done = pcall(insert, text)
		if ok and done then
			ns.Play(ns.SND.click)
			return true
		end
	end
	local open = (U and U.OpenChat) or ChatFrame_OpenChat
	if open and pcall(open, text) then
		ns.Play(ns.SND.click)
		return true
	end
	return false
end

-- Its certificate of the mages: its family and its number (plain: without colour), nil: none.
local function SouvTag(it, plain)
	local sv, MG = SV(), ns.Mages
	local tc = sv and sv.Cert(it)
	return (tc and MG and it.pt) and MG.TagOf(it.pt, tc, false, plain) or nil
end

-- The link of a souvenir shown: "addon:Curator:souv:<its pack>:<who showed it>".
function K:SouvLink(it, pack, author)
	local sv, E = SV(), ns.Expertise
	local tag = SouvTag(it, true)
	local text = sv:Name(it) .. " · " .. L["Souvenir"] .. (tag and (" · " .. tag) or "")
		.. ((sv.Appraised(it) and E) and (" · " .. E.Text(sv.Grade(it))) or "")
	local color = "ff" .. Hex(sv.GradeColor(it.g))
	if not self.clickable then
		return string.format(("|c%s[%s]|r"), color, text)
	end
	return string.format(("|c%s|Haddon:Curator:souv:%s:%s|h[%s]|h|r"), color, pack, author or "", text)
end

-- What a link of a souvenir holds: the souvenir (a thing), who showed it.
function K:ParseSouv(link)
	if type(link) ~= "string" or Secret(link) then
		return nil
	end
	local pack, author = CuratorOctoFull.Match(link, "^addon:Curator:souv:(v%.[%w%.%-]+):?([^:]*)$")
	local it = pack and SV() and SV().FromShown(pack)
	if not it then
		return nil
	end
	-- (who showed it: a name of the game, never a code of the chat)
	if author == "" or CuratorOctoFull.Length(author) > 64 or string.find(author, "[|\n\r]") then
		author = nil
	end
	return it, author
end

-- How many souvenirs of that very card I have.
local function MineOf(it)
	local c = SV() and SV():Db()
	local n = 0
	for _, w in ipairs(c and c.won or {}) do
		if type(w) == "table" and w.s == it.s and w.e == it.e then
			n = n + 1
		end
	end
	return n
end

-- When and how it came out, in a line.
local function OutLine(it)
	local t = tonumber(it.ot or it.t)
	local how = it.h == "k" and L["From a contract"] or L["From a souvenir package"]
	return (t and t > 0) and (how .. "  ·  " .. date("%d/%m/%Y", t)) or how
end

-- Over a link: the card in a tooltip.
function K:SouvTooltip(owner, link)
	local it, author = self:ParseSouv(link)
	if not it then
		return false
	end
	local sv = SV()
	local col = sv.GradeColor(it.g)
	GameTooltip:SetOwner(owner, "ANCHOR_CURSOR")
	GameTooltip:AddLine(sv:Name(it), col[1], col[2], col[3])
	GameTooltip:AddLine(sv.GradeName(it.g) .. "  ·  " .. L["Titanforged"] .. "  ·  " .. L["Souvenir"], 0.86, 0.84, 0.8)
	GameTooltip:AddLine(string.format(L["Collection: %s"], sv.CollectionName(it.s)), 0.8, 0.8, 0.8)
	GameTooltip:AddLine(string.format(L["Souvenir of the live of %s"], sv.DateText(it.d)), 1, 0.84, 0.42)
	GameTooltip:AddLine(string.format(L["Pattern No. %s"], it.pt or "?"), 0.7, 0.7, 0.74)
	-- (its expertise, its certificate of the mages: as the album says them)
	A.SouvTipLines(GameTooltip, it)
	local mine = MineOf(it)
	if mine > 0 then
		GameTooltip:AddLine(string.format(L["In your album: %d"], mine), 0.4, 1, 0.4)
	else
		GameTooltip:AddLine(L["Not in your album yet"], 0.62, 0.62, 0.62)
	end
	if author and not ns.Guild:IsMe(author) then
		GameTooltip:AddLine(string.format(L["Shown by %s"], ns.Guild:Short(author)), 0.8, 0.8, 0.8)
	end
	self:AddHint(GameTooltip, true)
	GameTooltip:Show()
	self.tipShown = true
	return true
end

-- The window of the cards shown (UI/Links.lua), made able to show a souvenir: its card the one of the cards of the
-- boosters (a souvenir is one, UI/Card.lua), Inspect, Show in the chat and its certificate for it, the card of the
-- streamer lenticular there too.
local function SouvWindow()
	K:Build()
	local f = K.frame
	if f.souvReady then
		return f
	end
	f.souvReady = true
	local inspect = f.inspect:GetScript("OnClick")
	CuratorOctoFull.SetScript(f.inspect, "OnClick", function(...)
		if f.shownSouv then
			local other = f.author and not ns.Guild:IsMe(f.author)
			return SC():View(f.shownSouv, nil, other and ns.Guild:Short(f.author) or nil)
		end
		return inspect(unpack(arg, 1, arg.n))
	end)
	local link = f.link:GetScript("OnClick")
	CuratorOctoFull.SetScript(f.link, "OnClick", function(...)
		if f.shownSouv then
			-- (1.15.6 hid its button; 28 November: in the chat again)
			return K.InsertSouv ~= nil and K:InsertSouv(f.shownSouv)
		end
		return link(unpack(arg, 1, arg.n))
	end)
	local cert = f.certBtn:GetScript("OnClick")
	CuratorOctoFull.SetScript(f.certBtn, "OnClick", function(...)
		local it = f.shownSouv
		if not it then
			return cert(unpack(arg, 1, arg.n))
		end
		local MU, MG, sv = ns.MagesUI, ns.Mages, SV()
		if not (MU and MG and sv) then
			return
		end
		if MU.win and MU.win:IsShown() and MU.win.anchor == f then
			MU:HideCertWindow(f)
			return
		end
		local tc, master, no = sv.Cert(it)
		local info = (tc and it.pt) and MG.Info(it.pt) or nil
		if not info then
			return
		end
		info.t, info.m, info.by, info.no = tc.t, tc.m, master, no
		info.cardName = sv:Name(it)
		info.subText = table.concat({ L["Titanforged"], L["Souvenir"], sv.CollectionName(it.s) }, "  ·  ")
		MU:ShowCertWindow(info, f)
	end)
	CuratorOctoFull.HookScript(f, "OnUpdate", function()
		if f.shownSouv then
			SC().Lenticular(f.card)
		end
	end)
	return f
end

-- (a card of the boosters, a card of a case: no souvenir in the window any more, its gem of its own colour again)
do
	local view, viewCase = K.View, K.ViewCase
	function K:View(...)
		local f = self.frame
		if f then
			f.shownSouv = nil
			f.gem:SetVertexColor(1, 1, 1)
			-- (its button of the chat, as a souvenir shows it too)
			f.link:Show()
		end
		return view(self, unpack(arg, 1, arg.n))
	end
	function K:ViewCase(...)
		local ok = viewCase(self, unpack(arg, 1, arg.n))
		if ok and self.frame then
			self.frame.shownSouv = nil
			self.frame.link:Show()
		end
		return ok
	end
end

-- A souvenir shown in the chat, in its window (it: as K:ParseSouv reads it; author: who showed it).
function K:ViewSouv(it, author)
	local sv, E, MG = SV(), ns.Expertise, ns.Mages
	local card = sv and it and sv:CardOf(it)
	if not card then
		return false
	end
	local f = SouvWindow()
	f.shownSouv = it
	f.shownCase, f.caseCopy = nil, nil
	f.shown, f.finish, f.pattern, f.rec, f.tc = nil, nil, nil, nil, nil
	f.author = author
	if f.ccard then
		f.ccard:Hide()
	end
	local c = f.card
	c:Show()
	local opts = SC().CardOpts(it)
	opts.facing = 0.4
	c:SetCard(card, opts)
	c:ShowSide("front")
	-- (appraised: in its case, a little smaller, as in the album)
	local info = sv.Appraised(it) and sv:LabelOf(it) or nil
	c:SlabAlpha(1)
	c:SetSlab(info)
	local t = c.turn
	if t then
		t.min, t.max = info and 0.66 or 0.9, info and 1.02 or 1.15
	end
	ns.Inspect:Reset(c, 0, info and 0.8 or 1)
	-- (a card of a portrait has its button « See in 3D » under it, UI/Inspect.lua: Inspect under that, as K:View)
	local b3 = c.see3D
	f.inspect:ClearAllPoints()
	if b3 and b3:IsShown() then
		f.inspect:SetPoint("TOP", b3, "BOTTOM", 0, -6)
	else
		f.inspect:SetPoint("TOP", f.spot, "CENTER", 0, -ns.CARD_SIZES.huge[2] / 2 - 30)
	end
	f.replay:Hide()
	f.hint:ClearAllPoints()
	f.hint:SetPoint("TOP", f.inspect, "BOTTOM", 0, -8)
	local col = sv.GradeColor(it.g)
	f.halo:SetVertexColor(col[1], col[2], col[3])
	f.halo:SetAlpha(0.18 + 0.05 * (tonumber(it.g) or 1))
	local gm = GEM[tonumber(it.g) or 1] or GEM[1]
	f.gem:SetTexture(MEDIA .. gm[1])
	if gm[2] then
		f.gem:SetVertexColor(gm[2][1], gm[2][2], gm[2][3])
	else
		f.gem:SetVertexColor(1, 1, 1)
	end
	f.gem:Show()
	f.rar:ClearAllPoints()
	f.rar:SetPoint("LEFT", f.gem, "RIGHT", 5, 0)
	S.SetFontObject(f.name, "GameFontNormalHuge")
	local name = sv:Name(it)
	f.name:SetText(name)
	if ns.TextWidth(f.name) > f.name:GetWidth() * 0.98 then
		S.Fit(f.name, name, f.name:GetWidth() * 0.98, 19, 14)
	end
	f.name:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	f.rar:SetText(sv.GradeName(it.g) .. " · " .. L["Titanforged"])
	f.rar:SetTextColor(col[1], col[2], col[3])
	f.line:SetText(L["Souvenir"] .. "  ·  " .. sv.CollectionName(it.s))
	f.album:SetText(string.format(L["Pattern No. %s"], it.pt or "?"))
	-- everything known of it, a line each
	local list, certAt = {}, nil
	local function Add(text, rr, gg, bb)
		if text and text ~= "" then
			list[CuratorOctoFull.Length(list) + 1] = { text, rr, gg, bb }
		end
	end
	Add(string.format(L["Souvenir of the live of %s"], sv.DateText(it.d)), 1, 0.84, 0.42)
	-- its certificate of the mages (every souvenir has one): its family and its number, who signed it, its number
	local tag = SouvTag(it)
	if tag then
		Add(string.format(L["Certified by the mages: %s"], tag), 0.86, 0.92, 1)
		local _, master, no = sv.Cert(it)
		local by = master and string.format(L["Signed by %s, master of the mages"], master) or nil
		if by and no and E then
			by = by .. "  ·  " .. string.format(L["No. %s"], E.CertText(no))
		end
		Add(by, 0.66, 0.68, 0.76)
		certAt = CuratorOctoFull.Length(list)
	end
	-- when and how it came out
	Add(OutLine(it), 1, 1, 1)
	-- its expertise: its grade, its marks, the certificate of the expert
	if sv.Appraised(it) and E then
		Add(string.format(L["Grade: %s"], E.Label(sv.Grade(it))), 1, 1, 1)
		local m = sv.Marks(it, sv.Grade(it))
		if m then
			Add(E.MarksText(m), 0.78, 0.8, 0.86)
		end
		local ap = type(it.ap) == "table" and it.ap or nil
		local ce = tonumber((ap and ap.ce) or it.ce)
		if ce and E.CertText then
			Add(string.format(L["Certificate No. %s"], E.CertText(ce)), 0.62, 0.62, 0.66)
		end
	else
		Add(L["Never appraised"], 0.6, 0.62, 0.66)
	end
	-- the card of the streamer: lenticular
	if card.streamer then
		Add(L["A lenticular card: turn it, or move the mouse over it, and the streamer makes another face."], 0.8, 0.8, 0.8)
	end
	-- what I have of it, who showed it
	local mine = MineOf(it)
	if mine > 0 then
		Add(string.format(L["In your album: %d"], mine), 0.4, 1, 0.4)
	else
		Add(L["Not in your album yet"], 0.62, 0.62, 0.62)
	end
	local other = author and not ns.Guild:IsMe(author)
	if other then
		Add(string.format(L["Shown by %s"], ns.Guild:Short(author)), 0.8, 0.8, 0.8)
	end
	self:PaintLines(list, certAt)
	if ns.MagesUI and ns.MagesUI.HideCertWindow then
		ns.MagesUI:HideCertWindow(f)
	end
	self:PaintButtons(other, mine > 0, false)
	-- (its button of the chat: 1.15.6 hid it, 28 November shows it again)
	CuratorOctoFull.SetShown(f.link, self.InsertSouv ~= nil)
	self:Open()
	ns.Delay(0.25, function()
		if f.shownSouv == it and c.Animate then
			c:Animate(K)
		end
	end, self)
	return true
end

do
	-- (the messages with a souvenir in them: as links)
	local convert = K.Convert
	function K:Convert(msg, author, ...)
		local out = convert(self, msg, author, unpack(arg, 1, arg.n))
		local text = out or msg
		if type(text) ~= "string" or Secret(text) or not string.find(text, "#v.", 1, true) then
			return out
		end
		if Secret(author) or type(author) ~= "string" or string.find(author, "|", 1, true) then
			author = nil
		end
		local changed = false
		text = string.gsub(text, SOUV_TOKEN, function(_, pack)
			local it = SV() and SV().FromShown(pack)
			if not it then
				return nil
			end
			changed = true
			return K:SouvLink(it, pack, author)
		end)
		return changed and text or out
	end

	local onClick = K.OnClick
	function K:OnClick(link, ...)
		local it, author = self:ParseSouv(link)
		if it then
			if self:Modified() then
				-- (in the chat again, 28 November)
				if self.InsertSouv then
					self:InsertSouv(it)
				end
			else
				self:ViewSouv(it, author)
			end
			return true
		end
		return onClick(self, link, unpack(arg, 1, arg.n))
	end

	local tooltip = K.LinkTooltip
	function K:LinkTooltip(owner, link, ...)
		if self:SouvTooltip(owner, link) then
			return
		end
		return tooltip(self, owner, link, unpack(arg, 1, arg.n))
	end
end

-- (1.15.6, his words of November 24, 19 h 32: « retirer tout ce qui est souvenir package visible »: a souvenir went in the
-- chat no more, K.InsertSouv taken away here. 28 November, his words: « je ne vais pas écouter les rageux! », « remettre
-- dans collections et faire comme avant »: in the chat again, each shift-click and each hint as 1.15.5 had them.)
