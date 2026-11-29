-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local A = ns.Album
local S = ns.Skin
local Hud = ns.Hud
local TL = ns.Talents

-- (1.6.0) The page of the talents, in the album. (1.15.1, his words of November 19, 15 h 20, with a picture of the
-- talents of WoW Forever: « Que les arbres de talents soit comme dans wow forever », « Les trois spé sont utilisable en
-- même temps ») The three trees side by side, as the talent frame of the game: the art of each tree behind it, its
-- emblem, its name and the points spent in it on its head, its talents in their slots, seven rows of four, the branches
-- of the game between a talent and the one under it that needs it; under each tree, the points it still asks for its
-- next row (« Dépenser 5 points de talents de plus dans [Spé] pour débloquer une nouvelle ligne »). Above them, the
-- points to place and the talents to use; under them, the contract of reconversion, Cancel and Apply changes. A click
-- places a point, a right click takes it back (before they are applied), and Apply (two clicks) makes them the talents
-- of the account. Its tooltips tell what each talent does, at its rank and at the next one, and what it still needs.
local TOP_H = 44
local FOOT_H = 30
local GAP = 8
local HEAD_H = 40
local NOTE_H = 30
local GOLDEN = { 1, 0.8, 0.32 }
local DIM = { 0.62, 0.62, 0.68 }
local GREEN = { 0.35, 1, 0.35 }
local PURPLE = { 0.85, 0.66, 1 }
local CONFIRM = 4
-- (the talents to use, in the strip above the trees: those of the bar of the boosters, and the Expert's Wager)
local STRIP = { "survey", "rush", "mark", "double", "sidebet", "wheel", "allin", "wager" }

local function Hex(c)
	return string.format(("%02x%02x%02x"), math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

-- How often a talent of the day or of the week plays (1.15.0: Master Key, twice a day).
local function Often(d)
	if d.limit == "day" then
		return (d.uses or 1) == 2 and L["Twice a day"] or L["Once a day"]
	elseif d.limit == "week" then
		return L["Once a week"]
	end
	return nil
end

local function Secret(v)
	return issecretvalue and issecretvalue(v) or false
end

-- The name of a tree in its colour.
local function SpecText(key, female)
	local sp = TL.SPEC_BY[key or ""]
	if not sp then
		return ""
	end
	return "|cff" .. Hex(sp.color) .. (TL:SpecName(key, female) or "") .. "|r"
end
TL.SpecText = SpecText

-------------------------------------------------------------------------------
-- The pieces
-------------------------------------------------------------------------------
-- (1.9.0) A talent as in the talent frame of the game: its icon in the slot of the game, coloured by its state (green:
-- a point can go there, gold: every rank, grey: not yet), its rank in the small box at its corner, the light of the
-- points placed and not applied behind it.
local BTN = 37
local function NewTalent(parent)
	local b = CreateFrame("Button", nil, parent)
	CuratorOctoFull.SetSize(b, BTN, BTN)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b.size = BTN
	b.glow = b:CreateTexture(nil, "BACKGROUND", nil, -2)
	b.glow:SetTexture(MEDIA .. "TalentGlow")
	b.glow:SetBlendMode("ADD")
	b.glow:SetPoint("CENTER")
	CuratorOctoFull.SetSize(b.glow, BTN * 2.1, BTN * 2.1)
	b.glow:SetAlpha(0)
	b.slot = b:CreateTexture(nil, "BACKGROUND")
	b.slot:SetTexture("Interface\\Buttons\\UI-EmptySlot-White")
	CuratorOctoFull.SetSize(b.slot, 64, 64)
	b.slot:SetPoint("CENTER", 0, -1)
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetAllPoints()
	b.rankBorder = b:CreateTexture(nil, "OVERLAY")
	b.rankBorder:SetTexture("Interface\\TalentFrame\\TalentFrame-RankBorder")
	CuratorOctoFull.SetSize(b.rankBorder, 32, 32)
	b.rankBorder:SetPoint("CENTER", b, "BOTTOMRIGHT", 0, 0)
	b.rank = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	b.rank:SetPoint("CENTER", b.rankBorder, "CENTER", 1, 0)
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	CuratorOctoFull.SetScript(b, "OnEnter", function(self)
		A:TalentTooltip(self)
	end)
	CuratorOctoFull.SetScript(b, "OnLeave", function()
		GameTooltip:Hide()
	end)
	CuratorOctoFull.SetScript(b, "OnClick", function(self, button)
		A:TalentClick(self, button)
	end)
	return b
end

-- The branches of the game between a talent and the one that needs it (UI-TalentBranches: gold when what it needs is
-- learned whole, grey else) and the arrow at their end. Their pieces: a bar, a corner.
local BRANCHES = "Interface\\TalentFrame\\UI-TalentBranches"
local ARROWS = "Interface\\TalentFrame\\UI-TalentArrows"
local BRANCH = {
	v = { 0, 0.125, 0, 0.484375, 0.515625, 1 },
	h = { 0.2578125, 0.3828125, 0, 0.5, 0.5, 1 },
	upLeft = { 0.38671875, 0.51171875, 0, 0.5, 0.5, 1 },
	upRight = { 0.51171875, 0.38671875, 0, 0.5, 0.5, 1 },
	leftDown = { 0.515625, 0.640625, 0, 0.5, 0.5, 1 },
	rightDown = { 0.640625, 0.515625, 0, 0.5, 0.5, 1 },
}
local ARROW_DOWN = { 0, 0.5, 0, 0.5, 0.5, 1 }

-- A piece of a branch from the pool of a tree (x, y from its top left, y downwards).
local function Piece(grid, file, coords, on, x, y, w, h)
	grid.used = grid.used + 1
	local t = grid.pieces[grid.used]
	if not t then
		t = grid.lines:CreateTexture(nil, "ARTWORK")
		grid.pieces[grid.used] = t
	end
	t:SetTexture(file)
	t:SetTexCoord(coords[1], coords[2], on and coords[3] or coords[5], on and coords[4] or coords[6])
	t:ClearAllPoints()
	t:SetPoint("TOPLEFT", grid, "TOPLEFT", x, -y)
	CuratorOctoFull.SetSize(t, w, h)
	t:SetDrawLayer("ARTWORK", on and 1 or 0)
	t:Show()
	return t
end

-- The art of the game behind a tree, as the talent frame shows it: its four pieces (the picture is 300 by 331 on a
-- canvas of 320 by 384), cut to fill the place of the tree without being stretched (Talents.lua: its spec.art).
local ART_W, ART_H = 300, 331
local ART_PIECES = {
	{ "TopLeft", 0, 0, 256, 256 }, { "TopRight", 256, 0, 64, 256 },
	{ "BottomLeft", 0, 256, 256, 128 }, { "BottomRight", 256, 256, 64, 128 },
}
local function PaintArt(tree, key)
	local def = TL.SPEC_BY[key or ""] or TL.SPECS[1]
	local name = def.art or "DruidRestoration"
	if tree.art.name == name then
		return
	end
	tree.art.name = name
	local w, h = tree:GetWidth(), tree:GetHeight()
	local k = math.max(w / ART_W, h / ART_H)
	local cw, ch = w / k, h / k
	local x0, y0 = (ART_W - cw) / 2, (ART_H - ch) / 2
	for i, pc in ipairs(ART_PIECES) do
		local t = tree.art[i]
		local ix0, iy0 = math.max(x0, pc[2]), math.max(y0, pc[3])
		local ix1, iy1 = math.min(x0 + cw, pc[2] + pc[4]), math.min(y0 + ch, pc[3] + pc[5])
		if ix1 > ix0 and iy1 > iy0 then
			t:SetTexture("Interface\\TalentFrame\\" .. name .. "-" .. pc[1])
			t:SetTexCoord((ix0 - pc[2]) / pc[4], (ix1 - pc[2]) / pc[4], (iy0 - pc[3]) / pc[5], (iy1 - pc[3]) / pc[5])
			t:ClearAllPoints()
			t:SetPoint("TOPLEFT", tree, "TOPLEFT", (ix0 - x0) * k, -(iy0 - y0) * k)
			CuratorOctoFull.SetSize(t, (ix1 - ix0) * k, (iy1 - iy0) * k)
			t:Show()
		else
			t:Hide()
		end
	end
end

-- A talent to use, in the strip above the trees: its icon in its ring, its state under it; a click uses it.
local function NewActive(parent)
	local it = CreateFrame("Button", nil, parent)
	CuratorOctoFull.SetSize(it, 28, 28)
	it.light = it:CreateTexture(nil, "BACKGROUND")
	it.light:SetTexture(MEDIA .. "Glow")
	it.light:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(it.light, 56, 56)
	it.light:SetPoint("CENTER")
	it.light:SetAlpha(0)
	it.icon = Hud.RoundIcon(it, 21, "ARTWORK")
	it.icon:SetPoint("CENTER")
	it.ring = it:CreateTexture(nil, "OVERLAY")
	it.ring:SetTexture(MEDIA .. "IconRing")
	it.ring:SetPoint("CENTER")
	CuratorOctoFull.SetSize(it.ring, 32, 32)
	it.text = Hud.Text(it, 10, "OUTLINE", "OVERLAY", 3)
	it.text:SetPoint("TOP", it, "BOTTOM", 0, 3)
	CuratorOctoFull.SetScript(it, "OnClick", function(self)
		A:ActiveClick(self)
	end)
	CuratorOctoFull.SetScript(it, "OnEnter", function(self)
		A:ActiveTooltip(self)
	end)
	CuratorOctoFull.SetScript(it, "OnLeave", function()
		GameTooltip:Hide()
	end)
	it:Hide()
	return it
end

-- Where a talent stands in its tree (from its top left, y downwards): its row, its column (four of them).
local function TalentAt(grid, d)
	return grid.x0 + ((d.col or 1) - 1) * grid.colStep, grid.top + (d.tier - 1) * grid.row
end
A.TalentAt = TalentAt

-- A bar of a way, from p to q: upright (v) or not, the line it runs along (c), from a to b along it.
local function Bar(p, q)
	if math.abs(p[1] - q[1]) < 0.5 then
		return { v = true, c = p[1], a = math.min(p[2], q[2]), b = math.max(p[2], q[2]) }
	end
	return { v = false, c = p[2], a = math.min(p[1], q[1]), b = math.max(p[1], q[1]) }
end

-- Whether a way passes over a talent of its tree (the two it links aside), or out of the tree.
local function OverTalents(grid, way, from, to)
	local m = BTN / 2 + 6
	local w = grid:GetWidth()
	for i = 1, CuratorOctoFull.Length(way) - 1 do
		local s = Bar(way[i], way[i + 1])
		if s.v and (s.c < 6 or s.c > w - 6) then
			return true
		end
		for _, d in ipairs(TL.TREE[from.spec] or {}) do
			if d ~= from and d ~= to then
				local x, y = TalentAt(grid, d)
				if s.v then
					if math.abs(x - s.c) < m and y + BTN / 2 > s.a and y - BTN / 2 < s.b then
						return true
					end
				elseif math.abs(y - s.c) < BTN / 2 + 4 and x + m > s.a and x - m < s.b then
					return true
				end
			end
		end
	end
	return false
end

-- The way of a branch from a talent to the one that needs it, as in the talent frame of the game: straight down; or
-- down the gap beside it, when a talent stands in between; or sideways under it then down.
local function Way(grid, from, to)
	local ax, ay = TalentAt(grid, from)
	local bx, by = TalentAt(grid, to)
	local half = grid.row / 2
	local gapA, gapB = ay + half, by - half
	local top = by - BTN / 2 - 2
	local P, T = { ax, ay }, { bx, top }
	local list = {}
	if math.abs(ax - bx) < 1 then
		list[1] = { P, T }
		list[2] = { P, { ax, gapA }, { ax - grid.colStep / 2, gapA }, { ax - grid.colStep / 2, gapB }, { bx, gapB }, T }
		list[3] = { P, { ax, gapA }, { ax + grid.colStep / 2, gapA }, { ax + grid.colStep / 2, gapB }, { bx, gapB }, T }
	else
		list[1] = { P, { ax, gapA }, { bx, gapA }, T }
		list[2] = { P, { ax, gapB }, { bx, gapB }, T }
	end
	for _, way in ipairs(list) do
		if not OverTalents(grid, way, from, to) then
			return way
		end
	end
	return list[1]
end
A.TalentWay = Way

-- A branch drawn along its way: its bars, its corners, its arrow (on: gold).
local function DrawWay(grid, way, on)
	local W = 32
	for i = 1, CuratorOctoFull.Length(way) - 1 do
		local p, q = way[i], way[i + 1]
		if math.abs(p[1] - q[1]) < 0.5 then
			local y1, y2 = math.min(p[2], q[2]), math.max(p[2], q[2])
			Piece(grid, BRANCHES, BRANCH.v, on, p[1] - W / 2, y1, W, y2 - y1)
		else
			local x1, x2 = math.min(p[1], q[1]), math.max(p[1], q[1])
			Piece(grid, BRANCHES, BRANCH.h, on, x1, p[2] - W / 2, x2 - x1, W)
		end
	end
	for i = 2, CuratorOctoFull.Length(way) - 1 do
		local p, c, q = way[i - 1], way[i], way[i + 1]
		local kind
		if math.abs(p[1] - c[1]) < 0.5 then
			kind = q[1] < c[1] and "upLeft" or "upRight"
		else
			kind = p[1] < c[1] and "leftDown" or "rightDown"
		end
		Piece(grid, BRANCHES, BRANCH[kind], on, c[1] - W / 2, c[2] - W / 2, W, W)
	end
	local e = way[CuratorOctoFull.Length(way)]
	Piece(grid, ARROWS, ARROW_DOWN, on, e[1] - W / 2, e[2] - 18, W, W)
end

-------------------------------------------------------------------------------
-- Building the page
-------------------------------------------------------------------------------
-- A tree: its art, its edges, its head (its emblem, its name, the points spent in it), its talents in their slots, the
-- branches between them, the points its next row asks under them.
local function NewTree(page, spec, w, h)
	local tr = CreateFrame("Frame", nil, page)
	CuratorOctoFull.SetSize(tr, w, h)
	tr.key = spec.key
	tr.art = {}
	for i = 1, CuratorOctoFull.Length(ART_PIECES) do
		tr.art[i] = tr:CreateTexture(nil, "BACKGROUND")
	end
	tr.edge = {}
	for i, pt in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
		local e = tr:CreateTexture(nil, "BORDER")
		CuratorOctoFull.ColorTexture(e, 0, 0, 0, 0.85)
		e:SetPoint(pt[1])
		e:SetPoint(pt[2])
		if i <= 2 then
			e:SetHeight(2)
		else
			e:SetWidth(2)
		end
		tr.edge[i] = e
	end
	-- its head
	local hd = CreateFrame("Frame", nil, tr)
	hd:SetPoint("TOPLEFT", 2, -2)
	hd:SetPoint("TOPRIGHT", -2, -2)
	hd:SetHeight(HEAD_H - 2)
	hd.bg = hd:CreateTexture(nil, "BORDER")
	hd.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(hd.bg, 0, 0, 0, 0.6)
	hd.line = hd:CreateTexture(nil, "ARTWORK")
	hd.line:SetPoint("BOTTOMLEFT")
	hd.line:SetPoint("BOTTOMRIGHT")
	hd.line:SetHeight(1)
	CuratorOctoFull.ColorTexture(hd.line, spec.color[1], spec.color[2], spec.color[3], 0.55)
	hd.icon = Hud.RoundIcon(hd, 26, "ARTWORK", 2)
	hd.icon:SetPoint("LEFT", 10, 0)
	Hud.SetIcon(hd.icon, { spec.icon })
	hd.ring = hd:CreateTexture(nil, "OVERLAY")
	hd.ring:SetTexture(MEDIA .. "IconRing")
	CuratorOctoFull.SetSize(hd.ring, 34, 34)
	hd.ring:SetPoint("CENTER", hd.icon, "CENTER")
	hd.spent = Hud.Text(hd, 16, "OUTLINE")
	hd.spent:SetPoint("RIGHT", -12, 0)
	hd.spent:SetTextColor(GOLDEN[1], GOLDEN[2], GOLDEN[3])
	hd.name = S.Text(hd, "GameFontNormal", "LEFT")
	hd.name:SetPoint("LEFT", hd.icon, "RIGHT", 9, 0)
	hd.name:SetWidth(w - 100)
	CuratorOctoFull.SetWordWrap(hd.name, false)
	hd.name:SetTextColor(spec.color[1], spec.color[2], spec.color[3])
	hd:EnableMouse(true)
	CuratorOctoFull.SetScript(hd, "OnEnter", function(self)
		A:TreeTooltip(self, spec.key)
	end)
	CuratorOctoFull.SetScript(hd, "OnLeave", function()
		GameTooltip:Hide()
	end)
	tr.head = hd
	-- its talents
	local grid = CreateFrame("Frame", nil, tr)
	grid:SetPoint("TOPLEFT", 0, -HEAD_H)
	CuratorOctoFull.SetSize(grid, w, h - HEAD_H - NOTE_H)
	grid.colStep = w / TL.COLS
	grid.x0 = grid.colStep / 2
	grid.row = math.floor((h - HEAD_H - NOTE_H) / TL.TIERS)
	grid.top = grid.row / 2 + 2
	grid.lines = CreateFrame("Frame", nil, grid)
	grid.lines:SetAllPoints()
	grid.pieces, grid.used = {}, 0
	grid.nodes = {}
	grid.key = spec.key
	for _, d in ipairs(TL.TREE[spec.key] or {}) do
		local b = NewTalent(grid)
		b:SetFrameLevel(grid.lines:GetFrameLevel() + 2)
		local x, y = TalentAt(grid, d)
		b:SetPoint("CENTER", grid, "TOPLEFT", x, -y)
		b.d = d
		Hud.SetIcon(b.icon, { TL:Icon(d) })
		-- (the icon whole, as the game shows it in its slot)
		b.icon:SetTexCoord(0, 1, 0, 1)
		grid.nodes[d.id] = b
		page.nodes[d.id] = b
	end
	tr.grid = grid
	-- the points its next row asks
	tr.noteBg = tr:CreateTexture(nil, "BORDER")
	tr.noteBg:SetPoint("BOTTOMLEFT", 2, 2)
	tr.noteBg:SetPoint("BOTTOMRIGHT", -2, 2)
	tr.noteBg:SetHeight(NOTE_H - 2)
	CuratorOctoFull.ColorTexture(tr.noteBg, 0, 0, 0, 0.55)
	tr.note = S.Text(tr, "GameFontHighlightSmall")
	tr.note:SetPoint("CENTER", tr.noteBg, "CENTER", 0, 0)
	tr.note:SetWidth(w - 16)
	CuratorOctoFull.SetWordWrap(tr.note, true)
	if tr.note.SetMaxLines then
		CuratorOctoFull.SetMaxLines(tr.note, 2)
	end
	return tr
end

function A:BuildTalents()
	local f = self.frame
	if f.tal then
		return
	end
	local U = self.U
	local page = CreateFrame("Frame", nil, f.body)
	page:SetPoint("TOPLEFT", 16, -10)
	page:SetPoint("BOTTOMRIGHT", -16, 10)
	page:SetFrameLevel(f.body:GetFrameLevel() + 20)
	page:Hide()
	f.tal = page
	local pw = U.PAGE_W - 32
	local ph = U.PAGE_H - 20
	page.pw, page.ph = pw, ph
	page.nodes = {}

	-- above the trees: the points to place, the talents to use
	local top = CreateFrame("Frame", nil, page)
	top:SetPoint("TOPLEFT")
	top:SetPoint("TOPRIGHT")
	top:SetHeight(TOP_H)
	top.bg = Hud.Card(top, 0.75, "BACKGROUND")
	top.n = Hud.Text(top, 24, "OUTLINE")
	top.n:SetPoint("LEFT", 16, 0)
	top.n:SetTextColor(GOLDEN[1], GOLDEN[2], GOLDEN[3])
	top.left = S.Text(top, "GameFontNormal", "LEFT")
	top.left:SetPoint("BOTTOMLEFT", top.n, "RIGHT", 8, 1)
	top.note = S.Text(top, "GameFontHighlightSmall", "LEFT")
	top.note:SetPoint("TOPLEFT", top.n, "RIGHT", 8, -1)
	top.note:SetTextColor(DIM[1], DIM[2], DIM[3])
	top.acts = {}
	for i = 1, CuratorOctoFull.Length(STRIP) do
		top.acts[i] = NewActive(top)
	end
	top.actTitle = S.Text(top, "GameFontHighlightSmall", "RIGHT")
	top.actTitle:SetTextColor(DIM[1], DIM[2], DIM[3])
	page.top = top

	-- the three trees, side by side
	local th = ph - TOP_H - FOOT_H - 2 * GAP
	local tw = math.floor((pw - 2 * GAP) / CuratorOctoFull.Length(TL.SPECS))
	page.trees = {}
	for i, spec in ipairs(TL.SPECS) do
		local tr = NewTree(page, spec, tw, th)
		tr:SetPoint("TOPLEFT", (i - 1) * (tw + GAP), -(TOP_H + GAP))
		page.trees[i] = tr
	end

	-- under them: the contract of reconversion, what was placed, Cancel, Apply changes
	local foot = CreateFrame("Frame", nil, page)
	foot:SetPoint("BOTTOMLEFT")
	foot:SetPoint("BOTTOMRIGHT")
	foot:SetHeight(FOOT_H)
	foot.respec = S.Button(foot, L["Reconversion contract"], 190, 24)
	foot.respec:SetPoint("LEFT", 0, 0)
	CuratorOctoFull.SetScript(foot.respec, "OnClick", function()
		ns.Play(ns.SND.page)
		A:TalentView("respec")
	end)
	CuratorOctoFull.SetScript(foot.respec, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Reconversion contract"], 1, 1, 1)
		GameTooltip:AddLine(L["Every point free again, to place anew in the three trees: paid in rubies."], 0.85, 0.85, 0.85, true)
		if ns.Rubies then
			if TL:FreeRespec() then
				GameTooltip:AddLine(L["Price: offered, your first reconversion"], 0.45, 1, 0.45, true)
			else
				GameTooltip:AddLine(string.format(L["Price: %s"], ns.Rubies.Text(TL:RespecCost())), 1, 0.82, 0.25)
			end
			GameTooltip:AddLine(string.format(L["Your rubies: %s"], ns.Rubies.Purse()), 0.85, 0.85, 0.85)
		end
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(foot.respec, "OnLeave", function()
		GameTooltip:Hide()
	end)
	foot.apply = S.Button(foot, L["Apply changes"], 210, 24)
	foot.apply:SetPoint("RIGHT", 0, 0)
	CuratorOctoFull.SetScript(foot.apply, "OnClick", function()
		A:ApplyTalents()
	end)
	foot.cancel = S.Button(foot, L["Cancel"], 110, 24)
	foot.cancel:SetPoint("RIGHT", foot.apply, "LEFT", -6, 0)
	CuratorOctoFull.SetScript(foot.cancel, "OnClick", function()
		ns.Play(ns.SND.click)
		A.talApply = nil
		TL:Cancel()
	end)
	foot.note = S.Text(foot, "GameFontHighlightSmall", "LEFT")
	foot.note:SetPoint("LEFT", foot.respec, "RIGHT", 10, 0)
	foot.note:SetPoint("RIGHT", foot.cancel, "LEFT", -10, 0)
	CuratorOctoFull.SetWordWrap(foot.note, true)
	if foot.note.SetMaxLines then
		CuratorOctoFull.SetMaxLines(foot.note, 2)
	end
	foot.note:SetTextColor(DIM[1], DIM[2], DIM[3])
	page.foot = foot

	-- the contract of reconversion, over the page
	local rs = CreateFrame("Frame", nil, page)
	rs:SetAllPoints()
	rs:SetFrameLevel(page:GetFrameLevel() + 10)
	rs.paper = rs:CreateTexture(nil, "BACKGROUND")
	rs.paper:SetTexture(MEDIA .. "ContractBand")
	rs.paper:SetPoint("TOPLEFT", 60, -14)
	rs.paper:SetPoint("BOTTOMRIGHT", -60, 56)
	rs.paper:SetAlpha(0.95)
	rs.rodTop = rs:CreateTexture(nil, "ARTWORK", nil, 3)
	rs.rodTop:SetTexture(MEDIA .. "ScrollRod")
	rs.rodTop:SetHeight(26)
	rs.rodTop:SetPoint("LEFT", rs.paper, "TOPLEFT", -14, 2)
	rs.rodTop:SetPoint("RIGHT", rs.paper, "TOPRIGHT", 14, 2)
	rs.rodBot = rs:CreateTexture(nil, "ARTWORK", nil, 3)
	rs.rodBot:SetTexture(MEDIA .. "ScrollRod")
	rs.rodBot:SetHeight(26)
	rs.rodBot:SetPoint("LEFT", rs.paper, "BOTTOMLEFT", -14, -2)
	rs.rodBot:SetPoint("RIGHT", rs.paper, "BOTTOMRIGHT", 14, -2)
	local INK = { 0.30, 0.18, 0.08 }
	local cw = pw - 200
	local function Ink(size)
		local t = U.Text(rs, size, "")
		t:SetTextColor(INK[1], INK[2], INK[3])
		t:SetShadowOffset(0, 0)
		return t
	end
	rs.title = Ink(20)
	rs.title:SetPoint("TOP", 0, -48)
	rs.title:SetText(L["Reconversion contract"])
	rs.text = Ink(13)
	rs.text:SetPoint("TOP", 0, -88)
	rs.text:SetWidth(cw)
	CuratorOctoFull.SetWordWrap(rs.text, true)
	rs.price = Ink(16)
	rs.price:SetPoint("TOP", 0, -196)
	rs.down = Ink(12)
	rs.down:SetPoint("TOP", 0, -222)
	rs.after = Ink(13)
	rs.after:SetPoint("TOP", 0, -262)
	rs.after:SetWidth(cw)
	CuratorOctoFull.SetWordWrap(rs.after, true)
	rs.worth = Ink(13)
	rs.worth:SetPoint("TOP", 0, -300)
	rs.worth:SetWidth(cw)
	CuratorOctoFull.SetWordWrap(rs.worth, true)
	rs.seal = rs:CreateTexture(nil, "OVERLAY")
	rs.seal:SetTexture(MEDIA .. "Seal")
	CuratorOctoFull.SetSize(rs.seal, 60, 60)
	rs.seal:SetPoint("BOTTOMRIGHT", rs.paper, "BOTTOMRIGHT", -30, 22)
	rs.sign = Hud.ClaimButton(rs, 200, 34, L["Sign the contract"])
	rs.sign:SetPoint("BOTTOM", rs, "BOTTOM", 0, 10)
	CuratorOctoFull.SetScript(rs.sign, "OnClick", function()
		A:SignRespec()
	end)
	rs.back = S.Button(rs, L["Back"], 120, 22)
	rs.back:SetPoint("RIGHT", rs.sign, "LEFT", -14, 0)
	CuratorOctoFull.SetScript(rs.back, "OnClick", function()
		ns.Play(ns.SND.page)
		A:TalentView("tree")
	end)
	rs:Hide()
	page.respec = rs

	-- the time of the talents to use moves on while the page is open; the points placed and not applied breathe
	page.tick = 0
	CuratorOctoFull.SetScript(page, "OnUpdate", function(self, elapsed)
		self.tick = self.tick + elapsed
		if self.tick >= 1 then
			self.tick = 0
			A:PaintActives()
		end
		self.t = (self.t or 0) + elapsed
		for _, b in pairs(self.nodes) do
			if b.pending then
				b.glow:SetAlpha(0.35 + 0.25 * math.sin(self.t * 4))
			end
		end
	end)
end

function A:ShowTalentsPage(shown)
	local f = self.frame
	if shown then
		self:BuildTalents()
	end
	if f.tal then
		CuratorOctoFull.SetShown(f.tal, shown)
	end
	if not shown then
		self.talApply, self.talRespecOk = nil, nil
	end
end

-- Another screen of the page: "tree" (the three trees), "respec" (the contract of reconversion).
function A:TalentView(view)
	self.talView = view
	self.talApply, self.talRespecOk = nil, nil
	self:Refresh()
end

-------------------------------------------------------------------------------
-- Painting the page
-------------------------------------------------------------------------------
function A:RefreshTalents()
	local f = self.frame
	local page = f.tal
	for _, c in ipairs(f.slots) do
		c:Hide()
		c.sig = nil
	end
	f.toc:Hide()
	f.list:Hide()
	self:ShowPager(false)
	self:RefreshFooter(false)
	local view = (self.talView == "respec" and TL:Spent() > 0) and "respec" or "tree"
	self.talView = view
	local points = TL:Points()
	local spent = TL:Spent(TL:Pending())
	local level = TL:Level()
	-- (1.15.1, seen on a capture of Salogeo: "1 points") one point, said in the singular
	local head = points == 1 and string.format(L["Collector level %d: 1 point"], level) or string.format(L["Collector level %d: %d points"], level, points)
	self:SetTitle(L["Talents"], head)
	if points > 0 then
		self:SetBar(spent, points, string.format(L["%d / %d points"], spent, points))
	else
		self:SetBar(math.min(level, TL.CHOOSE), TL.CHOOSE, string.format(L["Level %d / %d"], level, TL.CHOOSE))
	end
	CuratorOctoFull.SetShown(page.respec, view == "respec")
	local trees = view == "tree"
	CuratorOctoFull.SetShown(page.top, trees)
	CuratorOctoFull.SetShown(page.foot, trees)
	for _, tr in ipairs(page.trees) do
		CuratorOctoFull.SetShown(tr, trees)
	end
	if view == "respec" then
		return self:PaintRespec()
	end
	self:PaintTop()
	self:PaintActives()
	self:PaintTrees()
end

-- Above the trees: the points to place.
function A:PaintTop()
	local top = self.frame.tal.top
	local points = TL:Points()
	if points <= 0 then
		top.n:SetText("0")
		top.left:SetText(L["talent points"])
		top.note:SetText(string.format(L["Your first talent point comes at collector level %d, then one more with each level."], TL.CHOOSE))
		return
	end
	local p = TL:Pending()
	local left = points - TL:Spent(p)
	top.n:SetText(ns.Num(left))
	top.left:SetText(left == 1 and L["point to place"] or L["points to place"])
	local pend = TL:PendingCount()
	if pend > 0 then
		top.note:SetText("|cff" .. Hex(GREEN) .. string.format(L["%d placed, not applied"], pend) .. "|r")
	else
		top.note:SetText(string.format(L["%d spent of %d"], TL:Spent(), points))
	end
end

-- The state of a talent to use: its words, their colour (Talents.lua, TL:ActiveState).
function A:ActiveState(id)
	local d = TL.BY[id]
	local state, left = TL:ActiveState(id)
	if state == "running" then
		return string.format(L["Active: %s"], ns.Duration(left)), GREEN
	elseif state == "armed" then
		return L["Armed"], PURPLE
	elseif state == "cooldown" then
		if d and d.limit then
			return string.format(L["Again in %s"], ns.Duration(left)), DIM
		end
		return string.format(L["Ready in %s"], ns.Duration(left)), DIM
	end
	return L["Ready"], GOLDEN
end

-- (a time, short, under an icon)
local function Short(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	if sec >= 86400 then
		return string.format(L["%d d"], math.floor(sec / 86400))
	elseif sec >= 3600 then
		return string.format(L["%d h"], math.ceil(sec / 3600))
	end
	return string.format(L["%d min"], math.max(1, math.ceil(sec / 60)))
end

-- The talents to use, learned, in the strip above the trees (from its right end).
function A:PaintActives()
	local page = self.frame and self.frame.tal
	if not (page and page:IsShown() and page.top:IsShown()) then
		return
	end
	local top = page.top
	local list = {}
	for _, id in ipairs(STRIP) do
		if TL:Has(id) then
			list[CuratorOctoFull.Length(list) + 1] = id
		end
	end
	local n = CuratorOctoFull.Length(list)
	for i, it in ipairs(top.acts) do
		local id = list[i]
		it.id = id
		CuratorOctoFull.SetShown(it, id ~= nil)
		if id then
			it:ClearAllPoints()
			it:SetPoint("CENTER", top, "RIGHT", -24 - (n - i) * 40, 5)
			if it.iconId ~= id then
				it.iconId = id
				Hud.SetIcon(it.icon, { TL:Icon(TL.BY[id]) })
			end
			local state, left = TL:ActiveState(id)
			CuratorOctoFull.SetDesaturated(it.icon, state == "cooldown")
			if state == "running" then
				it.light:SetVertexColor(0.45, 1, 0.4)
				it.light:SetAlpha(0.7)
				it.text:SetText(Short(left))
				it.text:SetTextColor(0.55, 1, 0.5)
			elseif state == "armed" then
				it.light:SetVertexColor(0.8, 0.52, 1)
				it.light:SetAlpha(0.6)
				it.text:SetText(L["Armed"])
				it.text:SetTextColor(0.85, 0.66, 1)
			elseif state == "cooldown" then
				it.light:SetAlpha(0)
				it.text:SetText(Short(left))
				it.text:SetTextColor(0.62, 0.62, 0.66)
			else
				it.light:SetVertexColor(1, 0.82, 0.36)
				it.light:SetAlpha(0.35)
				it.text:SetText("")
			end
		end
	end
	top.actTitle:ClearAllPoints()
	top.actTitle:SetPoint("RIGHT", top, "RIGHT", -24 - n * 40 + 10, 5)
	top.actTitle:SetText(n > 0 and L["Active talents"] or L["Your active talents show here."])
end

-- The talents to use: what a click does.
local WHERE = {
	survey = "Click: start it now.",
	rush = "Click: start it now.",
	mark = "Click: mark your target (a creature that has a card, or an enemy player).",
	double = "Click: bet your next booster (click again: take the bet back).",
	sidebet = "Click: bet 1 000 rubies on your next booster of a zone (click again: take the bet back).",
	wheel = "Click: spin the wheel.",
	allin = "Click: go all in.",
	wager = "Click: bet on your next appraisal (click again: take the wager back).",
}

function A:ActiveTooltip(it)
	local id = it.id
	local d = id and TL.BY[id]
	if not d then
		return
	end
	GameTooltip:SetOwner(it, "ANCHOR_BOTTOM")
	self:TalentLines(d, TL:Rank(id), TL:Rank(id), false)
	local text, col = self:ActiveState(id)
	GameTooltip:AddLine(text, col[1], col[2], col[3])
	if id == "mark" and TL:Ready("legendhead") then
		GameTooltip:AddLine(string.format(L["%s: your next mark is legendary."], TL:Name("legendhead")), 1, 0.5, 0.2, true)
	end
	GameTooltip:AddLine(L[WHERE[id] or "It works by itself."], GOLDEN[1], GOLDEN[2], GOLDEN[3], true)
	GameTooltip:Show()
end

function A:ActiveClick(it)
	local id = it.id
	if not id then
		return
	end
	local ok, why = TL:Activate(id)
	if ok then
		local d = TL.BY[id]
		Hud.Burst(it, TL.SPEC_BY[d.spec].color, 12, 90, 14)
	else
		ns.Play(ns.SND.close)
		if why == "ready" then
			ns.Print(L["%s recharges: ready in %s."], TL:Name(id), ns.Duration(TL:Left(id)))
		end
	end
	self:PaintActives()
	if it:IsMouseOver() then
		self:ActiveTooltip(it)
	end
end

-- The colours of the game: the slot and the rank of a talent where a point can go (green), of one with every rank
-- (gold), of one that cannot be taken yet (grey).
local GREEN_SLOT, GOLD_SLOT, GREY_SLOT = { 0.1, 1, 0.1 }, { 1, 0.82, 0 }, { 0.5, 0.5, 0.5 }

function A:PaintTrees()
	local page = self.frame.tal
	local ranks = TL:Pending()
	local base = TL:Ranks()
	local left = TL:Points() - TL:Spent(ranks)
	for _, tr in ipairs(page.trees) do
		self:PaintTree(tr, ranks, base, left)
	end
	-- under them
	local foot = page.foot
	local pend = TL:PendingCount()
	CuratorOctoFull.SetEnabled(foot.cancel, pend > 0)
	CuratorOctoFull.SetEnabled(foot.respec, TL:Spent() > 0)
	if pend > 0 then
		local confirm = self.talApply and GetTime() - self.talApply < CONFIRM
		foot.note:SetText(confirm and ("|cffffd060" .. L["Applied points stay: only a reconversion contract frees them."] .. "|r")
			or string.format(L["%d points placed: apply them to make them count."], pend))
		foot.apply:SetLabel(confirm and L["Confirm"] or L["Apply changes"])
		CuratorOctoFull.SetEnabled(foot.apply, true)
	else
		foot.note:SetText(left > 0 and L["Click: a point · Right click: take it back (before you apply them)"] or L["Every point is placed. Each collector level gives one more."])
		foot.apply:SetLabel(L["Apply changes"])
		CuratorOctoFull.SetEnabled(foot.apply, false)
	end
end

-- A tree as the game paints its talents: a talent whose row is open, whose need is met, with a point to place or points
-- in it, in colour (green, gold with every rank); the others grey, their rank hidden while they have none.
function A:PaintTree(tr, ranks, base, left)
	local key = tr.key
	local def = TL.SPEC_BY[key]
	local col = def.color
	local female = TL:Female()
	PaintArt(tr, key)
	tr.head.name:SetText(TL:SpecName(key, female))
	tr.head.spent:SetText(ns.Num(TL:TreeSpent(key, ranks)))
	local grid = tr.grid
	for id, b in pairs(grid.nodes) do
		local d = b.d
		local r = ranks[id] or 0
		local applied = base[id] or 0
		local open = TL:TierOpen(ranks, key, d.tier)
		local _, need = TL:Needs(d, ranks)
		local state
		if open and need and (left > 0 or r > 0) then
			state = r >= d.ranks and "max" or (r > 0 and "learned" or "open")
		else
			state = "closed"
		end
		b.state, b.mine, b.r, b.applied = state, true, r, applied
		b.pending = r > applied
		local slot = (state == "max" and GOLD_SLOT) or ((state == "open" or state == "learned") and GREEN_SLOT) or GREY_SLOT
		b.slot:SetVertexColor(slot[1], slot[2], slot[3])
		local grey = state == "closed"
		CuratorOctoFull.SetDesaturated(b.icon, grey)
		if grey then
			b.icon:SetVertexColor(0.65, 0.65, 0.65)
		else
			b.icon:SetVertexColor(1, 1, 1)
		end
		-- its rank in the box at its corner (hidden while it has none and cannot have one)
		local showRank = not (grey and r == 0)
		CuratorOctoFull.SetShown(b.rankBorder, showRank)
		CuratorOctoFull.SetShown(b.rank, showRank)
		b.rank:SetText(r)
		local c = grey and GREY_SLOT or (state == "max" and GOLD_SLOT) or GREEN_SLOT
		b.rank:SetTextColor(c[1], c[2], c[3])
		b.rankBorder:SetVertexColor(grey and 0.5 or 1, grey and 0.5 or 1, grey and 0.5 or 1)
		b.glow:SetVertexColor(col[1], col[2], col[3])
		if not b.pending then
			b.glow:SetAlpha(0)
		end
	end
	-- the branches: from a talent to the one that needs it (gold once it is learned whole)
	for i = 1, grid.used do
		grid.pieces[i]:Hide()
	end
	grid.used = 0
	local ways = {}
	for _, d in ipairs(TL.TREE[key] or {}) do
		local from = d.req and TL.BY[d.req[1]]
		if from then
			ways[CuratorOctoFull.Length(ways) + 1] = { way = Way(grid, from, d), from = from, to = d, on = (ranks[from.id] or 0) >= from.ranks }
		end
	end
	-- (the grey ones first: where two meet, the gold one shows)
	table.sort(ways, function(p, q)
		return (p.on and 1 or 0) < (q.on and 1 or 0)
	end)
	for _, w in ipairs(ways) do
		DrawWay(grid, w.way, w.on)
	end
	grid.ways = ways
	-- under it: the points its next row asks (his words: « Dépenser 5 points de talents de plus dans [Spé] pour débloquer
	-- une nouvelle ligne »)
	local name = SpecText(key, female)
	local nextTier
	for t = 2, TL.TIERS do
		if not TL:TierOpen(ranks, key, t) then
			nextTier = t
			break
		end
	end
	if nextTier then
		local more = TL.Gate(nextTier) - TL.Below(ranks, key, nextTier)
		if more == 1 then
			tr.note:SetText(string.format(L["Spend 1 more talent point in %s to unlock a new row."], name))
		else
			tr.note:SetText(string.format(L["Spend %d more talent points in %s to unlock a new row."], more, name))
		end
		tr.note:SetTextColor(0.9, 0.86, 0.76)
	else
		tr.note:SetText(string.format(L["Every row of %s is unlocked."], name))
		tr.note:SetTextColor(GOLDEN[1], GOLDEN[2], GOLDEN[3])
	end
end

-- The head of a tree: what it is, the points spent in it.
function A:TreeTooltip(owner, key)
	local def = TL.SPEC_BY[key]
	if not def then
		return
	end
	local ranks = TL:Pending()
	GameTooltip:SetOwner(owner, "ANCHOR_TOP")
	GameTooltip:AddLine(TL:SpecName(key, TL:Female()), def.color[1], def.color[2], def.color[3])
	GameTooltip:AddLine(L[def.desc], 1, 1, 1, true)
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(string.format(L["%d points spent in this tree, of %d ranks"], TL:TreeSpent(key, ranks), TL.RANKS[key] or 0), GOLDEN[1], GOLDEN[2], GOLDEN[3])
	GameTooltip:Show()
end

-- The lines of a talent in a tooltip: its name, its rank, what it does (at its rank, then at the next one). r: its rank
-- there, applied: its rank applied; look: a talent looked at (no rank).
function A:TalentLines(d, r, applied, look)
	local col = TL.SPEC_BY[d.spec].color
	GameTooltip:AddLine(L[d.name], col[1], col[2], col[3])
	if not look then
		GameTooltip:AddLine(string.format(L["Rank %d/%d"], r, d.ranks), 1, 0.82, 0.3)
	end
	if d.active then
		GameTooltip:AddLine(L["Active talent"], 0.55, 0.85, 1)
	elseif d.limit then
		GameTooltip:AddLine(Often(d), 0.55, 0.85, 1)
	end
	GameTooltip:AddLine(TL:Text(d.id, math.max(1, r)), 1, 1, 1, true)
	if r > 0 and r < d.ranks then
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Next rank:"], 1, 0.82, 0.3)
		GameTooltip:AddLine(TL:Text(d.id, r + 1), 1, 1, 1, true)
	end
	if d.capstone then
		GameTooltip:AddLine(L["A summit of the tree: the first time it works, an achievement and a title of prestige."], 1, 0.82, 0.3, true)
	end
end

function A:TalentTooltip(b)
	local d = b.d
	if not d then
		return
	end
	GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
	self:TalentLines(d, b.r or 0, b.applied or 0, false)
	local ranks = TL:Pending()
	local open = TL:TierOpen(ranks, d.spec, d.tier)
	local female = TL:Female()
	if not open then
		-- (as the game says it: « Requires 10 points in Fire Talents »)
		GameTooltip:AddLine(string.format(L["Requires %d points in %s talents."], TL.Gate(d.tier), TL:SpecName(d.spec, female)), 1, 0.3, 0.3, true)
	end
	local need, ok = TL:Needs(d, ranks)
	if need and not ok then
		local text = need.ranks == 1 and string.format(L["Requires 1 point in %s."], TL:Name(need.id)) or string.format(L["Requires %d points in %s."], need.ranks, TL:Name(need.id))
		GameTooltip:AddLine(text, 1, 0.3, 0.3, true)
	end
	if d.charges and (b.applied or 0) > 0 then
		-- (1.15.3, Second Chance: its uses left, the next one back, Talents.lua: TL:Charges)
		local left, most, back = TL:Charges(d.id)
		GameTooltip:AddLine(string.format(L["Uses left: %d / %d"], left, most), GOLDEN[1], GOLDEN[2], GOLDEN[3])
		if back > 0 then
			GameTooltip:AddLine(string.format(L["Next one back in %s."], ns.Duration(back)), DIM[1], DIM[2], DIM[3])
		end
	elseif (d.active or d.limit) and (b.applied or 0) > 0 then
		local text, col = self:ActiveState(d.id)
		GameTooltip:AddLine(text, col[1], col[2], col[3])
	end
	local can, why = TL:CanAdd(ranks, d.id)
	if can then
		GameTooltip:AddLine(L["Click: one point"], GOLDEN[1], GOLDEN[2], GOLDEN[3])
	elseif why == "points" and (b.r or 0) < d.ranks then
		GameTooltip:AddLine(L["No point left to place: each collector level gives one."], 0.8, 0.8, 0.8, true)
	end
	if (b.r or 0) > (b.applied or 0) then
		GameTooltip:AddLine(L["Right click: take the point back"], GOLDEN[1], GOLDEN[2], GOLDEN[3])
	end
	GameTooltip:Show()
end

function A:TalentClick(b, button)
	local d = b.d
	if not d then
		return
	end
	local ok
	if button == "RightButton" then
		ok = TL:RemovePoint(d.id)
		if ok then
			ns.Play(ns.SND.cardFlip)
		end
	else
		ok = TL:AddPoint(d.id)
		if ok then
			ns.Play(ns.SND.ink)
			Hud.Burst(b, TL.SPEC_BY[d.spec].color, 8, 70, 12)
		end
	end
	if not ok then
		ns.Play(ns.SND.close)
	end
	self.talApply = nil
	if b:IsMouseOver() then
		self:Refresh()
		self:TalentTooltip(b)
	end
end

-- Apply (two clicks: the points placed stay).
function A:ApplyTalents()
	if TL:PendingCount() <= 0 then
		return
	end
	if not (self.talApply and GetTime() - self.talApply < CONFIRM) then
		self.talApply = GetTime()
		ns.Play(ns.SND.click)
		self:Refresh()
		ns.Delay(CONFIRM + 0.05, function()
			if A.talApply and GetTime() - A.talApply >= CONFIRM then
				A.talApply = nil
				if A.frame:IsShown() and A.mode == "talents" then
					A:Refresh()
				end
			end
		end, self)
		return
	end
	self.talApply = nil
	local before = TL.Copy(TL:Ranks())
	if not TL:Apply() then
		ns.Play(ns.SND.close)
		return
	end
	ns.Play(ns.SND.rankUp)
	local nodes = self.frame.tal.nodes
	for id, r in pairs(TL:Ranks()) do
		local d = TL.BY[id]
		if d and r > (before[id] or 0) and nodes[id] then
			Hud.Burst(nodes[id], TL.SPEC_BY[d.spec].color, 14, 120, 16)
		end
	end
end

-------------------------------------------------------------------------------
-- The contract of reconversion
-------------------------------------------------------------------------------
function A:PaintRespec()
	local rs = self.frame.tal.respec
	local cost = TL:RespecCost()
	local RB = ns.Rubies
	rs.text:SetText(L["Every point you applied is free again, to place anew in the three trees. It is paid in rubies, earned with your quests, your achievements and your levels. Its price doubles with each reconversion and comes down a step for each month without one."])
	if TL:FreeRespec() then
		rs.price:SetText(L["Price: offered, your first reconversion"])
	else
		rs.price:SetText(string.format(L["Price: %s"], RB.Text(cost, 16)))
	end
	local down = TL:RespecDown()
	rs.down:SetText(down and string.format(L["Goes down a step in %s"], ns.Duration(down)) or L["At its lowest price"])
	rs.after:SetText(string.format(L["After it: your %d points to place again, as you like."], TL:Points()))
	local have = RB:Balance()
	local enough = have >= cost and not (ns.Beta and ns.Beta:Over())
	if cost <= 0 then
		rs.worth:SetText(string.format(L["Your rubies: %s. It costs you nothing."], RB.Purse(14)))
		rs.worth:SetTextColor(0.30, 0.18, 0.08)
	elseif enough then
		rs.worth:SetText(string.format(L["Your rubies: %s. Left after it: %s."], RB.Purse(14), RB.Text(have - cost, 14)))
		rs.worth:SetTextColor(0.30, 0.18, 0.08)
	else
		rs.worth:SetText(string.format(L["Your rubies: %s. Not enough for it: they come with your quests, your achievements and your levels."], RB.Purse(14)))
		rs.worth:SetTextColor(0.62, 0.08, 0.05)
	end
	local confirm = self.talRespecOk and GetTime() - self.talRespecOk < CONFIRM
	CuratorOctoFull.SetEnabled(rs.sign, enough)
	rs.sign:SetLabel(confirm and L["Confirm"] or L["Sign the contract"])
	rs.sign:SetPulse(confirm and true or false)
	CuratorOctoFull.SetDesaturated(rs.seal, not enough)
	rs.seal:SetAlpha(enough and 1 or 0.4)
end

function A:SignRespec()
	if TL:Spent() <= 0 then
		return
	end
	if not (self.talRespecOk and GetTime() - self.talRespecOk < CONFIRM) then
		self.talRespecOk = GetTime()
		ns.Play(ns.SND.click)
		self:Refresh()
		ns.Delay(CONFIRM + 0.05, function()
			if A.talRespecOk and GetTime() - A.talRespecOk >= CONFIRM then
				A.talRespecOk = nil
				if A.frame:IsShown() and A.mode == "talents" then
					A:Refresh()
				end
			end
		end, self)
		return
	end
	self.talRespecOk = nil
	local ok, paid = TL:Respec()
	if not ok then
		ns.Play(ns.SND.close)
		self:Refresh()
		return
	end
	ns.Play(ns.SND.seal)
	ns.Play(ns.SND.burn)
	ns.Print(L["Reconversion contract signed (%s): your %d points are free again."], ns.Rubies.Text(paid), TL:Points())
	self:TalentView("tree")
end

-------------------------------------------------------------------------------
-- Elsewhere: the creatures and the enemy players in their tooltip, the toasts of the talents, the badge of the tab
-------------------------------------------------------------------------------
-- (1.14.0) The creatures, in their tooltip: during a Survey (the Explorator), those whose card the album of the zone is
-- missing; the creature or the enemy player marked by a Price on its Head (the Bounty Hunter).
local function NpcOf(guid)
	if type(guid) ~= "string" or Secret(guid) then
		return nil
	end
	local kind, _, _, _, _, id = strsplit("-", guid)
	if kind == "Creature" or kind == "Vehicle" then
		return tonumber(id)
	end
end

local function OnCreatureTooltip(tooltip)
	if tooltip ~= GameTooltip or not ns.db then
		return
	end
	local survey, mark = TL:SurveyLeft() > 0, TL:MarkLeft() > 0
	if not (survey or mark) then
		return
	end
	local ok, _, unit = pcall(tooltip.GetUnit, tooltip)
	if not ok or not unit or Secret(unit) then
		return
	end
	local ok3, guid = pcall(UnitGUID, unit)
	if not ok3 or Secret(guid) then
		return
	end
	local added = false
	if mark and TL:Marked(guid) then
		tooltip:AddLine(string.format(L["Price on its Head: %s left."], ns.Duration(TL:MarkLeft())), 1, 0.45, 0.32)
		added = true
	end
	local npc = NpcOf(guid)
	local card = npc and ns.Cards["c" .. npc]
	if survey and card then
		local zone = ns.Rewards and ns.Rewards:ZoneSeries()
		if zone and card.series == zone and TL.Missing(card) then
			local r = ns.RARITY[card.rarity]
			local gem = "|T" .. MEDIA .. "Gem" .. card.rarity .. ":12:12:0:0|t "
			tooltip:AddLine(gem .. string.format(L["Survey: its card is missing from your album (%s)."], "|cff" .. Hex(r.text) .. L[r.label] .. "|r"), 0.45, 1, 0.55, true)
			added = true
		end
	end
	if added then
		tooltip:Show()
	end
end
TL.OnCreatureTooltip = OnCreatureTooltip

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
	local unitType = (Enum and Enum.TooltipDataType and Enum.TooltipDataType.Unit) or 2
	TooltipDataProcessor.AddTooltipPostCall(unitType, OnCreatureTooltip)
elseif GameTooltip and CuratorOctoFull.HookScript then
	CuratorOctoFull.HookScript(GameTooltip, "OnTooltipSetUnit", OnCreatureTooltip)
end

-- The page follows the talents and the level.
for _, e in ipairs({ "TALENTS_CHANGED", "TALENTS_PENDING", "TALENT_USED", "TALENT_ARMED", "TALENT_RUNNING", "LEVEL_UP" }) do
	local _, e = _, e; ns.On(e, function()
		local f = A.frame
		if not (f and f:IsShown()) then
			return
		end
		if A.mode == "talents" then
			A:Refresh()
		else
			A:PaintBadges()
		end
	end)
end

-- The points to place: the badge of the tab.
function TL:Waiting()
	if not ns.db then
		return 0
	end
	return math.max(0, self:Points() - self:Spent())
end

-- A level that gives a point: said in the chat (at level 5, the first one).
ns.On("LEVEL_UP", function(level, before)
	if not ns.db or level <= (before or 0) then
		return
	end
	if level >= TL.CHOOSE and (before or 0) < TL.CHOOSE then
		ns.Print(L["Level %d: your first talent point, to place in the three trees (/curator talents)."], TL.CHOOSE)
		return
	end
	-- (1.14.0: past the legend, a point every two levels)
	if TL:Points(level) > TL:Points(before or (level - 1)) then
		ns.Print(L["A new talent point to place (/curator talents)."])
	end
end)

-- The toasts of the talents: a card given (Finds).
local function Toast(item)
	if ns.Toast then
		ns.Toast:Push(item)
	end
end

ns.On("TALENT_CARD", function(id, card, chest)
	local C = ns.Collection
	-- (1.14.0: the card of a reroll, in its chest: Reroll.lua)
	local line = ns.Toast and ns.Toast.Line and ns.Toast.Line(card) or C:SeriesName(card.series)
	if chest then
		line = string.format(L["In this character's chest: it opens at level %d."], ns.Reroll and ns.Reroll.LEVEL or 15)
	end
	Toast({
		title = string.format(L["%s: a card!"], TL:Name(id)),
		name = C:Name(card),
		color = ns.RARITY[card.rarity].text,
		line = line,
		card = card,
		sound = ns.SND.reveal[card.rarity] or ns.SND.shiny,
		onClick = function()
			A:ShowSeries(card.series)
		end,
	})
end)

-- (1.14.0) The toasts of the talents of an album that reaches a part of its cards (Atlas).
ns.On("TALENT_PROC", function(id, s, part)
	if id == "atlas" and type(s) == "table" and type(part) == "number" then
		Toast({
			title = string.format(L["%s: %d%% of the album!"], TL:Name("atlas"), math.floor(part * 100 + 0.5)),
			name = ns.Collection:SeriesName(s),
			color = { 0.42, 0.88, 0.56 },
			line = L["Rubies for your Atlas: the album of a zone, a part of its cards."],
			tex = { s.set or "SetElwynn" },
			sound = ns.SND.coins,
			onClick = function()
				A:ShowSeries(s)
			end,
		})
	end
end)
