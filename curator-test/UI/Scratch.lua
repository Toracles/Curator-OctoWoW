-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local S = ns.Skin
local MEDIA = ns.MEDIA

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 17 h 10: « Ha mais c'est nul, moi je veux vraiment UNE vrai carte a gratter ! »)
-- The Scratch Card of the Gambler, a true ticket: nine boxes under a silver foil, scratched with the mouse, a coin in the
-- hand; three identical symbols, that prize (Talents.lua: TL:NewTicket, the prize drawn as the booster is kept, each other
-- prize twice). The prize paid once the ticket is scratched (TL:CashTicket); the window closed before, the rest scratched
-- at once; a ticket left when the game closes, back at the login. Several of them: one after the other.
-- Its textures: make_scratch.py. Its sounds: the game's only (his word), /curator test son grattage: each by its number.
-------------------------------------------------------------------------------
local SU = { fades = {}, tw = {}, dust = {}, sparks = {}, run = {} }
ns.ScratchUI = SU

local function TL()
	return ns.Talents
end

-- The ticket, in the units of the window (make_scratch.py draws it with the same numbers)
local W, H = 360, 520
local TEX_V = 740 / 1024
local PLAQUE = { 40, 14, 320, 62 }
local BOX_W, BOX_H, GAP = 92, 74, 8
local GRID_X, GRID_Y = 34, 116
local GRID_W, GRID_H = 3 * BOX_W + 2 * GAP, 3 * BOX_H + 2 * GAP
local FOIL_IN = 3
local FOIL_W, FOIL_H = BOX_W - 2 * FOIL_IN, BOX_H - 2 * FOIL_IN
local FOIL_V = 203 / 256
-- its foil in cells: the coin takes off those near it, scratches half those around them
local CELL_C, CELL_R = 18, 14
local CW, CH = FOIL_W / CELL_C, FOIL_H / CELL_R
local R_IN, R_OUT = 10, 15
local CLEAR_AT = 0.56
local SLOT_X, SLOT_W, SLOT_Y, SLOT_STEP = 31, 70, 398, 76

-- The symbols: their picture, its size in a box, the ink of their words
local SYMBOL = {
	[500] = { tex = MEDIA .. "Ruby", size = 40, ink = { 0.58, 0.05, 0.10 } },
	-- (1.15.2: the rubies of before again: red rubies, two and a heap, no more silver ones)
	[2000] = { tex = MEDIA .. "ScratchPairRed", size = 50, ink = { 0.52, 0.04, 0.09 } },
	[10000] = { tex = MEDIA .. "ScratchHeapRed", size = 56, ink = { 0.46, 0.03, 0.08 } },
	zone = { tex = MEDIA .. "PackZoneChoice", size = 50, ink = { 0.07, 0.25, 0.50 } },
}
SU.SYMBOL = SYMBOL

local function Label(sym)
	if sym == "zone" then
		return L["Zone booster"]
	end
	-- (18 h 08, his words: « Le plus logique c'est d'écrire "2" au lieu de 2000 car la on voit le rubis argenté »: the count
	-- of the gems shown, as the purse counts them, a silver ruby for a thousand: 500, 2, 10. 1.15.2: the rubies of before
	-- again, red ones: their whole count, 500, 2 000, 10 000)
	return ns.Num(sym)
end

-- The sounds: a number, a sound kit of the game; { file = n }, a file of the game by its number (the first one this client
-- plays). Their names and their order for /curator test son grattage.
SU.SOUNDS = {
	come = { 1192, 1201 },                                   -- the ticket comes (a paper picked up)
	scratch = { { file = 567610 }, { file = 569805 }, 1161 }, -- scratched (a stone rubbed on a stone, a whetstone, paper)
	box = { 1221, 120 },                                     -- a box uncovered (gems picked up)
	all = { 1161 },                                          -- all of it scratched at once (crinkling paper)
	win = { 120, 865 },                                      -- rubies won (the coins of the loot)
	pack = { 31578, 888 },                                   -- a booster won (the toast of an epic item)
	big = { 63971, 31578, 888 },                             -- 10 000 rubies (the toast of a legendary item)
	collect = { 64329, 120 },                                -- collected (a box opened, coins)
}
SU.SOUND_LIST = {
	{ "The ticket comes", "come" }, { "Scratching", "scratch", true }, { "A box uncovered", "box" }, { "Scratch all", "all" },
	{ "Rubies won", "win" }, { "A booster won", "pack" }, { "Jackpot: 10 000 rubies", "big" }, { "Collected", "collect" },
}

local function PlayAny(list)
	if (ns.db and ns.db.mute) or type(list) ~= "table" then
		return false
	end
	for _, x in ipairs(list) do
		if type(x) == "table" then
			if PlaySoundFile then
				local ok, willPlay, handle = pcall(PlaySoundFile, x.file, "SFX")
				if ok and willPlay ~= false then
					return true, handle, x.file
				end
			end
		else
			local ok, handle = ns.Play(x)
			if ok then
				return true, handle, x
			end
		end
	end
	return false
end
SU.PlayAny = PlayAny

-- the languages whose letters the font of the titles has
local FANCY = { enUS = true, enGB = true, frFR = true, deDE = true, esES = true, esMX = true, ptBR = true, itIT = true }
local function Font(fs, size, fancy, flags)
	local loc = ns.locale or (GetLocale and GetLocale()) or "enUS"
	if fancy and FANCY[loc] then
		fs:SetFont("Fonts\\MORPHEUS.TTF", size, flags or "")
	else
		ns.SetFont(fs, size, flags)
	end
end

-- A text at its size, smaller when it does not fit its width (min: the smallest it gets).
local function Fit(fs, size, fancy, width, min, flags)
	Font(fs, size, fancy, flags)
	local w = (fs.GetUnboundedStringWidth and fs:GetUnboundedStringWidth()) or fs:GetStringWidth() or 0
	if w > width and w > 0 then
		Font(fs, math.max(min or 8, math.floor(size * width / w)), fancy, flags)
	end
end

local function Text(parent, size, color, fancy, layer, flags)
	local fs = parent:CreateFontString(nil, layer or "OVERLAY")
	Font(fs, size, fancy, flags)
	fs:SetTextColor(color[1], color[2], color[3])
	fs:SetJustifyH("CENTER")
	return fs
end

local function Ease(p)
	return 1 - (1 - p) * (1 - p) * (1 - p)
end

local function Free(t)
	if t.SetSnapToPixelGrid then
		t:SetSnapToPixelGrid(false)
	end
	if t.SetTexelSnappingBias then
		t:SetTexelSnappingBias(0)
	end
end

-------------------------------------------------------------------------------
-- The window
-------------------------------------------------------------------------------
function SU:Build()
	if self.frame then
		return self.frame
	end
	local f = CreateFrame("Frame", "CuratorScratchCard", UIParent)
	CuratorOctoFull.SetSize(f, W, H)
	f:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
	-- (over the scene of the boosters, FULLSCREEN_DIALOG: the ticket comes once its cards are there, UI/Booster.lua)
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:SetFrameLevel(600)
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:SetMovable(true)
	CuratorOctoFull.SetClampedToScreen(f, true)
	f:Hide()
	-- (all of it in a card of its own, that comes in as a ticket is shown)
	local card = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(card, W, H)
	card:SetPoint("CENTER")
	f.card = card
	local shadow = card:CreateTexture(nil, "BACKGROUND", nil, -8)
	shadow:SetTexture(MEDIA .. "Shadow")
	shadow:SetPoint("TOPLEFT", -30, 22)
	shadow:SetPoint("BOTTOMRIGHT", 30, -34)
	shadow:SetAlpha(0.85)
	local art = card:CreateTexture(nil, "BACKGROUND")
	art:SetTexture(MEDIA .. "ScratchTicket")
	art:SetTexCoord(0, 1, 0, TEX_V)
	art:SetAllPoints()
	-- (the light of a jackpot, turning over the ticket)
	f.rays = card:CreateTexture(nil, "BACKGROUND", nil, 6)
	f.rays:SetTexture(MEDIA .. "Rays")
	f.rays:SetBlendMode("ADD")
	f.rays:SetVertexColor(1, 0.78, 0.32)
	CuratorOctoFull.SetSize(f.rays, 460, 460)
	f.rays:SetPoint("CENTER", card, "TOPLEFT", W / 2, -(GRID_Y + GRID_H / 2))
	f.rays:Hide()
	-- the title, the line under it (the result, once scratched)
	f.title = Text(card, 24, { 1, 0.84, 0.42 }, true)
	f.title:SetPoint("CENTER", card, "TOPLEFT", (PLAQUE[1] + PLAQUE[3]) / 2, -(PLAQUE[2] + PLAQUE[4]) / 2 - 1)
	f.title:SetShadowColor(0, 0, 0, 0.9)
	f.title:SetShadowOffset(1, -1)
	f.rule = Text(card, 13, { 0.98, 0.90, 0.76 })
	f.rule:SetPoint("CENTER", card, "TOPLEFT", W / 2, -86)
	f.rule:SetWidth(300)
	f.rule:SetShadowColor(0, 0, 0, 1)
	f.rule:SetShadowOffset(1, -1)
	-- (its frame grows as it comes: centred on a point of its own, that does not move)
	local at = CreateFrame("Frame", nil, card)
	CuratorOctoFull.SetSize(at, 1, 1)
	at:SetPoint("CENTER", card, "TOPLEFT", W / 2, -86)
	f.res = CreateFrame("Frame", nil, card)
	CuratorOctoFull.SetSize(f.res, 320, 36)
	f.res:SetPoint("CENTER", at, "CENTER")
	f.res.text = Text(f.res, 17, { 1, 0.86, 0.36 }, true, nil, "")
	f.res.text:SetPoint("CENTER")
	f.res.text:SetWidth(320)
	f.res.text:SetShadowColor(0.15, 0, 0.05, 1)
	f.res.text:SetShadowOffset(1, -1)
	f.res:Hide()
	-- the nine boxes: their symbol, its words, the foil over them
	self.boxes = {}
	for i = 1, 9 do
		local row, col = math.floor((i - 1) / 3), CuratorOctoFull.Mod((i - 1) , 3)
		local box = CreateFrame("Frame", nil, card)
		CuratorOctoFull.SetSize(box, BOX_W, BOX_H)
		box.x, box.y = GRID_X + col * (BOX_W + GAP), GRID_Y + row * (BOX_H + GAP)
		box:SetPoint("TOPLEFT", card, "TOPLEFT", box.x, -box.y)
		box.icon = box:CreateTexture(nil, "ARTWORK")
		box.icon:SetPoint("CENTER", 0, 9)
		box.label = Text(box, 13, { 0.3, 0.2, 0.1 }, false, "ARTWORK")
		box.label:SetPoint("BOTTOM", 0, 7)
		box.label:SetWidth(BOX_W - 6)
		CuratorOctoFull.SetWordWrap(box.label, false)
		box.dim = box:CreateTexture(nil, "ARTWORK", nil, 7)
		CuratorOctoFull.ColorTexture(box.dim, 0.14, 0.04, 0.10, 0.5)
		box.dim:SetPoint("TOPLEFT", FOIL_IN - 1, -(FOIL_IN - 1))
		box.dim:SetPoint("BOTTOMRIGHT", -(FOIL_IN - 1), FOIL_IN - 1)
		box.dim:Hide()
		box.cells, box.a, box.jit = {}, {}, {}
		for r = 1, CELL_R do
			for c = 1, CELL_C do
				local t = box:CreateTexture(nil, "OVERLAY")
				t:SetTexture(MEDIA .. "ScratchFoil")
				Free(t)
				CuratorOctoFull.SetSize(t, CW + (c < CELL_C and 0.3 or 0), CH + (r < CELL_R and 0.3 or 0))
				t:SetPoint("TOPLEFT", box, "TOPLEFT", FOIL_IN + (c - 1) * CW, -(FOIL_IN + (r - 1) * CH))
				t:SetTexCoord((c - 1) / CELL_C, c / CELL_C, (r - 1) / CELL_R * FOIL_V, r / CELL_R * FOIL_V)
				box.cells[CuratorOctoFull.Length(box.cells) + 1] = t
			end
		end
		box.n = CuratorOctoFull.Length(box.cells)
		box.halo = box:CreateTexture(nil, "OVERLAY", nil, 7)
		box.halo:SetTexture(MEDIA .. "ScratchHalo")
		box.halo:SetBlendMode("ADD")
		box.halo:SetVertexColor(1, 0.76, 0.26)
		CuratorOctoFull.SetSize(box.halo, BOX_W * 124 / 92, BOX_H * 106 / 74)
		box.halo:SetPoint("CENTER")
		box.halo:Hide()
		self.boxes[i] = box
	end
	-- the prizes: what three of each symbol win
	f.legend = Text(card, 11, { 0.98, 0.84, 0.50 })
	f.legend:SetPoint("CENTER", card, "TOPLEFT", W / 2, -387)
	f.legend:SetWidth(300)
	f.slots = {}
	for k, sym in ipairs(TL() and TL().TICKET or { 500, 2000, 10000, "zone" }) do
		local cx = SLOT_X + (k - 1) * SLOT_STEP + SLOT_W / 2
		local icon = card:CreateTexture(nil, "ARTWORK")
		local def = SYMBOL[sym]
		icon:SetTexture(def.tex)
		local sz = math.floor(def.size * 0.5 + 0.5)
		CuratorOctoFull.SetSize(icon, sz, sz)
		icon:SetPoint("CENTER", card, "TOPLEFT", cx, -(SLOT_Y + 13))
		local lab = Text(card, 10, { 1, 0.9, 0.62 }, false, "ARTWORK")
		lab:SetPoint("CENTER", card, "TOPLEFT", cx, -(SLOT_Y + 33))
		lab:SetWidth(SLOT_W - 4)
		CuratorOctoFull.SetWordWrap(lab, false)
		f.slots[k] = { icon = icon, label = lab, sym = sym }
	end
	-- the stub: its number, how many are waiting
	f.serial = Text(card, 9, { 0.96, 0.86, 0.62 })
	f.serial:SetPoint("TOPLEFT", card, "TOPLEFT", 28, -497)
	f.serial:SetJustifyH("LEFT")
	f.count = Text(card, 12, { 1, 0.86, 0.5 })
	f.count:SetPoint("CENTER", card, "TOPLEFT", 160, -478)
	-- its buttons
	f.all = S.Button(card, "", 138, 26)
	f.all:SetPoint("TOPLEFT", card, "TOPLEFT", 196, -464)
	CuratorOctoFull.SetScript(f.all, "OnClick", function()
		SU:ScratchAll()
	end)
	f.collect = S.Button(card, "", 138, 26)
	f.collect:SetPoint("TOPLEFT", card, "TOPLEFT", 196, -464)
	CuratorOctoFull.SetScript(f.collect, "OnClick", function()
		SU:Collect()
	end)
	f.collect:Hide()
	f.close = S.CloseButton(card)
	f.close:SetPoint("TOPRIGHT", card, "TOPRIGHT", -3, -3)
	CuratorOctoFull.SetScript(f.close, "OnClick", function()
		f:Hide()
	end)
	-- over the boxes: the dust of the foil, the sparks of a win, the coin in the hand
	local top = CreateFrame("Frame", nil, card)
	top:SetAllPoints()
	top:SetFrameLevel(card:GetFrameLevel() + 20)
	f.top = top
	for i = 1, 60 do
		local t = top:CreateTexture(nil, "OVERLAY")
		t:SetTexture(MEDIA .. "Dot")
		t:Hide()
		self.dust[i] = { t = t }
	end
	for i = 1, 24 do
		local t = top:CreateTexture(nil, "OVERLAY", nil, 2)
		t:SetTexture(MEDIA .. "Spark")
		t:SetBlendMode("ADD")
		t:Hide()
		self.sparks[i] = { t = t }
	end
	f.coin = top:CreateTexture(nil, "OVERLAY", nil, 7)
	f.coin:SetTexture(MEDIA .. "ScratchCoin")
	CuratorOctoFull.SetSize(f.coin, 30, 30)
	f.coin:Hide()
	-- the mouse: on the boxes it scratches, elsewhere it moves the ticket
	CuratorOctoFull.SetScript(f, "OnMouseDown", function(_, button)
		SU:MouseDown(button)
	end)
	CuratorOctoFull.SetScript(f, "OnMouseUp", function(_, button)
		SU:MouseUp(button)
	end)
	CuratorOctoFull.SetScript(f, "OnUpdate", function(_, elapsed)
		SU:Tick(elapsed)
	end)
	CuratorOctoFull.SetScript(f, "OnHide", function()
		SU:Closed()
	end)
	self.frame = f
	return f
end

-- The mouse over the ticket, in its units from its top left (y down).
function SU:Cursor()
	local card = self.frame.card
	local x, y = GetCursorPosition()
	local s = CuratorOctoFull.GetEffectiveScale(card)
	return x / s - (card:GetLeft() or 0), (card:GetTop() or 0) - y / s
end

local function OnGrid(x, y)
	return x >= GRID_X - 6 and x <= GRID_X + GRID_W + 6 and y >= GRID_Y - 6 and y <= GRID_Y + GRID_H + 6
end

function SU:MouseDown(button)
	if button ~= "LeftButton" or not self.ticket then
		return
	end
	local x, y = self:Cursor()
	if OnGrid(x, y) and not self.cashed then
		self.down, self.lx, self.ly = true, nil, nil
		self:Stroke()
	else
		self.frame:StartMoving()
		self.moving = true
	end
end

function SU:MouseUp()
	self.down = false
	self.lx, self.ly = nil, nil
	if self.moving then
		self.moving = nil
		self.frame:StopMovingOrSizing()
	end
	self:Quiet()
end

-------------------------------------------------------------------------------
-- A ticket
-------------------------------------------------------------------------------
-- The tickets waiting, the first one shown (one shown already: how many there are, said again). False: none.
function SU:Open()
	local T = TL()
	local list = T and T:Tickets()
	if not (list and list[1]) then
		return false
	end
	local f = self:Build()
	if f:IsShown() and self.ticket then
		self.total = (self.done or 0) + CuratorOctoFull.Length(list)
		self:PaintCount()
		return true
	end
	self.done, self.total = 0, CuratorOctoFull.Length(list)
	self:Setup(list[1])
	f:Show()
	f:Raise()
	return true
end

function SU:Setup(tk)
	local f = self.frame
	ns.CancelOwner(self.run)
	self.run = {}
	self.ticket, self.cashed, self.all = tk, false, nil
	self.down, self.lx, self.ly = false, nil, nil
	self.fades = {}
	self.tw = {}
	self:Quiet()
	for _, d in ipairs(self.dust) do
		d.life = nil
		d.t:Hide()
	end
	for _, sp in ipairs(self.sparks) do
		sp.life = nil
		sp.t:Hide()
	end
	local T = TL()
	f.title:SetText(T and T:Name("scratch") or L["Scratch Card"])
	Fit(f.title, 24, true, 222, 14)
	f.rule:SetText(L["Scratch the nine boxes with the mouse."])
	f.rule:Show()
	f.res:Hide()
	f.rays:Hide()
	f.legend:SetText(L["Three identical symbols win:"])
	for _, s in ipairs(f.slots) do
		s.label:SetText(Label(s.sym))
		Fit(s.label, 10, false, SLOT_W - 6, 7)
	end
	for i, box in ipairs(self.boxes) do
		local sym = tk.b and tk.b[i] or 500
		local def = SYMBOL[sym] or SYMBOL[500]
		box.sym = sym
		box.icon:SetTexture(def.tex)
		CuratorOctoFull.SetSize(box.icon, def.size, def.size)
		box.icon:SetAlpha(1)
		box.label:SetText(Label(sym))
		Fit(box.label, 13, false, BOX_W - 8, 9)
		box.label:SetTextColor(def.ink[1], def.ink[2], def.ink[3])
		box.got, box.cleared = 0, false
		local shade = 0.93 + 0.07 * math.random()
		for k, t in ipairs(box.cells) do
			box.a[k] = 1
			box.jit[k] = 0.78 + 0.4 * math.random()
			t:SetAlpha(1)
			t:SetVertexColor(shade, shade, shade)
			t:Show()
		end
		box.dim:Hide()
		box.halo:Hide()
	end
	local n = tonumber(tk.n) or 0
	f.serial:SetText(string.format(("%04d  %05d"), CuratorOctoFull.Mod(n , 10000), CuratorOctoFull.Mod((n * 7919 + 1151) , 100000)))
	f.all:SetLabel(L["Scratch all"])
	f.all:Show()
	f.collect:Hide()
	self:PaintCount()
	-- it comes in
	local card = f.card
	card:SetAlpha(0)
	self:Tween("come", 0.38, function(p)
		local e = Ease(p)
		card:SetAlpha(e)
		card:ClearAllPoints()
		card:SetPoint("CENTER", f, "CENTER", 0, -46 * (1 - e))
	end)
	PlayAny(self.SOUNDS.come)
end

function SU:PaintCount()
	local f = self.frame
	local total = self.total or 1
	if total > 1 then
		f.count:SetText(string.format(("%d / %d"), math.min(total, (self.done or 0) + (self.cashed and 0 or 1)), total))
	else
		f.count:SetText("")
	end
end

-------------------------------------------------------------------------------
-- Scratching
-------------------------------------------------------------------------------
-- The coin at (x, y) of the ticket: the cells near it gone, those around them half. How many changed.
function SU:ScratchAt(x, y)
	local changed = 0
	for _, box in ipairs(self.boxes) do
		if not box.cleared then
			local lx, ly = x - box.x - FOIL_IN, y - box.y - FOIL_IN
			if lx > -R_OUT and ly > -R_OUT and lx < FOIL_W + R_OUT and ly < FOIL_H + R_OUT then
				local c0 = math.max(1, math.floor((lx - R_OUT) / CW) + 1)
				local c1 = math.min(CELL_C, math.floor((lx + R_OUT) / CW) + 1)
				local r0 = math.max(1, math.floor((ly - R_OUT) / CH) + 1)
				local r1 = math.min(CELL_R, math.floor((ly + R_OUT) / CH) + 1)
				for r = r0, r1 do
					for c = c0, c1 do
						local k = (r - 1) * CELL_C + c
						local a = box.a[k]
						if a > 0 then
							local dx, dy = (c - 0.5) * CW - lx, (r - 0.5) * CH - ly
							local d2 = dx * dx + dy * dy
							local rin = R_IN * box.jit[k]
							if d2 <= rin * rin then
								box.got = box.got + a
								box.a[k] = 0
								box.cells[k]:Hide()
								changed = changed + 1
								if math.random() < 0.2 then
									self:Fleck(box.x + FOIL_IN + (c - 0.5) * CW, box.y + FOIL_IN + (r - 0.5) * CH)
								end
							elseif a == 1 and d2 <= R_OUT * R_OUT * box.jit[k] then
								box.got = box.got + 0.5
								box.a[k] = 0.5
								box.cells[k]:SetAlpha(1.0 - 0.75 * box.jit[k] + 0.08)
								changed = changed + 1
							end
						end
					end
				end
				if box.got >= CLEAR_AT * box.n then
					self:Clear(box)
				end
			end
		end
	end
	return changed
end

-- The coin moved while held down: along its way, a stroke every few units.
function SU:Stroke()
	local x, y = self:Cursor()
	local changed = 0
	if self.lx then
		local dx, dy = x - self.lx, y - self.ly
		local steps = math.min(30, math.max(1, math.ceil(math.sqrt(dx * dx + dy * dy) / (R_IN * 0.45))))
		for s = 1, steps do
			changed = changed + self:ScratchAt(self.lx + dx * s / steps, self.ly + dy * s / steps)
		end
	else
		changed = self:ScratchAt(x, y)
	end
	self.lx, self.ly = x, y
	if changed > 0 then
		local now = GetTime()
		self.lastScratch = now
		self.scratched = (self.scratched or 0) + changed
		if not self.scratchSound or now - (self.scratchAt or 0) > 0.5 then
			if self.scratchSound and StopSound then
				StopSound(self.scratchSound, 120)
			end
			local ok, handle = PlayAny(self.SOUNDS.scratch)
			self.scratchSound = ok and handle or nil
			self.scratchAt = now
		end
	end
	return changed
end

-- The sound of the scratching stopped.
function SU:Quiet()
	if self.scratchSound and StopSound then
		StopSound(self.scratchSound, 150)
	end
	self.scratchSound = nil
end

-- A box scratched far enough: the rest of its foil falls, its symbol shows.
function SU:Clear(box)
	if box.cleared or not self.ticket then
		return
	end
	box.cleared = true
	local now = GetTime()
	for k, t in ipairs(box.cells) do
		if box.a[k] > 0 then
			box.a[k] = 0
			self.fades[CuratorOctoFull.Length(self.fades) + 1] = { t = t, at = now + math.random() * 0.16, dur = 0.2, from = t:GetAlpha() }
		end
	end
	for _ = 1, 10 do
		self:Fleck(box.x + FOIL_IN + math.random() * FOIL_W, box.y + FOIL_IN + math.random() * FOIL_H)
	end
	local def = SYMBOL[box.sym] or SYMBOL[500]
	self:Tween(box, 0.32, function(p)
		local s = 1 + 0.28 * math.sin(p * math.pi) * (1 - p * 0.4)
		CuratorOctoFull.SetSize(box.icon, def.size * s, def.size * s)
	end)
	if now - (self.boxSound or 0) > 0.09 then
		self.boxSound = now
		PlayAny(self.SOUNDS.box)
	end
	for _, b in ipairs(self.boxes) do
		if not b.cleared then
			return
		end
	end
	self:Quiet()
	self.down = false
	ns.Delay(0.5, function()
		SU:Reveal()
	end, self.run)
end

-- All of it scratched at once, a box after the other.
function SU:ScratchAll()
	if not self.ticket or self.cashed or self.all then
		return
	end
	self.all = true
	PlayAny(self.SOUNDS.all)
	local n = 0
	for _, box in ipairs(self.boxes) do
		local _, box = _, box; if not box.cleared then
			n = n + 1
			ns.Delay(0.07 * (n - 1), function()
				SU:Clear(box)
			end, self.run)
		end
	end
	if n == 0 then
		self:Reveal()
	end
end

-- Every box uncovered: the three of the prize shine, the others veiled; the prize paid.
function SU:Reveal()
	local tk = self.ticket
	if not tk or self.cashed then
		return
	end
	self.cashed = true
	self.all = nil
	self.done = (self.done or 0) + 1
	local T = TL()
	if T then
		T:CashTicket(tk)
	end
	local f = self.frame
	for _, box in ipairs(self.boxes) do
		if box.sym == tk.p then
			box.halo:Show()
			self:Burst(box)
		else
			box.dim:Show()
			box.icon:SetAlpha(0.75)
		end
	end
	local prize = tk.p
	local text
	if prize == "zone" then
		text = L["You win a booster of a zone to choose!"]
		PlayAny(self.SOUNDS.pack)
	else
		text = string.format(L["You win %s!"], ns.Rubies and ns.Rubies.Text(prize, 16) or ns.Num(prize))
		if prize == 10000 then
			text = L["Jackpot!"] .. " " .. text
			PlayAny(self.SOUNDS.big)
			f.rays:SetAlpha(0)
			f.rays:Show()
			self:Tween("rays", 0.6, function(p)
				f.rays:SetAlpha(0.42 * p)
			end)
		else
			PlayAny(self.SOUNDS.win)
		end
	end
	f.rule:Hide()
	f.res.text:SetText(text)
	Fit(f.res.text, 17, true, 316, 11)
	f.res:Show()
	f.res:SetAlpha(0)
	self:Tween("res", 0.34, function(p)
		f.res:SetAlpha(math.min(1, p * 2))
		f.res:SetScale(1 + 0.6 * (1 - Ease(p)))
	end)
	f.all:Hide()
	f.collect:SetLabel(prize == "zone" and L["Choose my booster"] or L["Collect"])
	f.collect:Show()
	self:PaintCount()
end

-- The prize taken: the next ticket, else the window closed (a booster won: its reward to choose shown).
function SU:Collect()
	local tk = self.ticket
	if tk and not self.cashed then
		self:Reveal()
	end
	PlayAny(self.SOUNDS.collect)
	local T = TL()
	local list = T and T:Tickets()
	if list and list[1] then
		self.total = (self.done or 0) + CuratorOctoFull.Length(list)
		self:Setup(list[1])
		return
	end
	self.frame:Hide()
	if tk and tk.p == "zone" and ns.OffersUI and ns.OffersUI.Show then
		ns.OffersUI:Show()
	end
end

-- The window closed: the ticket shown scratched at once (its prize is never lost); those left said.
function SU:Closed()
	-- (the interface hidden, Alt-Z: the ticket stays as it is)
	if self.frame:IsShown() then
		return
	end
	ns.CancelOwner(self.run)
	self:Quiet()
	self.down, self.moving = false, nil
	self.frame.coin:Hide()
	local tk = self.ticket
	if tk and not self.cashed then
		self.cashed = true
		local T = TL()
		if T then
			T:CashTicket(tk)
		end
	end
	self.ticket, self.all = nil, nil
	local T = TL()
	local left = T and CuratorOctoFull.Length(T:Tickets()) or 0
	if left > 0 then
		ns.Print(string.format(L["Scratch cards waiting: %d (/curator scratch)."], left))
	end
end

-------------------------------------------------------------------------------
-- Its motion: the strokes while the coin is held down, the coin, the foil falling, the dust, the sparks, the tweens
-------------------------------------------------------------------------------
function SU:Tween(key, dur, fn, done)
	self.tw[key] = { t0 = GetTime(), dur = dur, fn = fn, done = done }
	fn(0)
end

function SU:Fleck(x, y)
	for _, d in ipairs(self.dust) do
		if not d.life then
			d.x, d.y = x, y
			d.vx, d.vy = (math.random() - 0.5) * 70, -20 - math.random() * 30
			d.life, d.age = 0.55 + math.random() * 0.4, 0
			local s = 1.6 + math.random() * 2.2
			local v = 0.72 + math.random() * 0.22
			CuratorOctoFull.SetSize(d.t, s, s)
			d.t:SetVertexColor(v, v, v + 0.03)
			d.t:Show()
			return
		end
	end
end

function SU:Burst(box)
	local n = 0
	for _, sp in ipairs(self.sparks) do
		if not sp.life then
			local a = math.random() * math.pi * 2
			local cx, cy = box.x + BOX_W / 2, box.y + BOX_H / 2
			sp.x, sp.y = cx + math.cos(a) * BOX_W * 0.42, cy + math.sin(a) * BOX_H * 0.42
			sp.vx, sp.vy = math.cos(a) * 26, math.sin(a) * 26
			sp.life, sp.age = 0.7 + math.random() * 0.4, 0
			sp.size = 14 + math.random() * 12
			sp.t:SetVertexColor(1, 0.85, 0.45)
			sp.t:Show()
			n = n + 1
			if n >= 5 then
				return
			end
		end
	end
end

function SU:Tick(elapsed)
	local f = self.frame
	local now = GetTime()
	-- the coin, in the hand over the boxes; the strokes while it is held down
	local x, y = self:Cursor()
	local over = self.ticket and not self.cashed and OnGrid(x, y)
	if over or self.down then
		f.coin:Show()
		f.coin:ClearAllPoints()
		f.coin:SetPoint("CENTER", f.card, "TOPLEFT", x + 10, -(y + 11))
		CuratorOctoFull.SetRotation(f.coin, self.down and math.sin(now * 24) * 0.22 or 0)
	else
		f.coin:Hide()
	end
	if self.down then
		if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
			self:MouseUp()
		else
			self:Stroke()
		end
	end
	if self.scratchSound and now - (self.lastScratch or 0) > 0.14 then
		self:Quiet()
	end
	-- the foil falling
	local keep = {}
	for _, x2 in ipairs(self.fades) do
		local p = (now - x2.at) / x2.dur
		if p >= 1 then
			x2.t:Hide()
		else
			if p > 0 then
				x2.t:SetAlpha(x2.from * (1 - p))
			end
			keep[CuratorOctoFull.Length(keep) + 1] = x2
		end
	end
	self.fades = keep
	-- the dust of the foil, the sparks
	for _, d in ipairs(self.dust) do
		if d.life then
			d.age = d.age + elapsed
			if d.age >= d.life then
				d.life = nil
				d.t:Hide()
			else
				d.vy = d.vy + 240 * elapsed
				d.x, d.y = d.x + d.vx * elapsed, d.y + d.vy * elapsed
				d.t:ClearAllPoints()
				d.t:SetPoint("CENTER", f.card, "TOPLEFT", d.x, -d.y)
				d.t:SetAlpha(1 - d.age / d.life)
			end
		end
	end
	for _, sp in ipairs(self.sparks) do
		if sp.life then
			sp.age = sp.age + elapsed
			if sp.age >= sp.life then
				sp.life = nil
				sp.t:Hide()
			else
				local p = sp.age / sp.life
				sp.x, sp.y = sp.x + sp.vx * elapsed, sp.y + sp.vy * elapsed
				local s = sp.size * math.sin(p * math.pi)
				CuratorOctoFull.SetSize(sp.t, math.max(1, s), math.max(1, s))
				sp.t:ClearAllPoints()
				sp.t:SetPoint("CENTER", f.card, "TOPLEFT", sp.x, -sp.y)
				CuratorOctoFull.SetRotation(sp.t, p * 2)
				sp.t:SetAlpha(1 - p * p)
			end
		end
	end
	-- the three of the prize, their light; the jackpot: its rays turning, sparks again and again
	if self.cashed and self.ticket then
		local glow = 0.75 + 0.25 * math.sin(now * 4.2)
		for _, box in ipairs(self.boxes) do
			if box.halo:IsShown() then
				box.halo:SetAlpha(glow)
			end
		end
		if f.rays:IsShown() then
			CuratorOctoFull.SetRotation(f.rays, CuratorOctoFull.Mod((now * 0.22) , (math.pi * 2)))
			if now - (self.sparkAt or 0) > 0.45 then
				self.sparkAt = now
				for _, box in ipairs(self.boxes) do
					if box.halo:IsShown() and math.random() < 0.5 then
						self:Burst(box)
					end
				end
			end
		end
	end
	-- the tweens (those that end, after)
	local ended
	for key, tw in pairs(self.tw) do
		local p = math.min(1, (now - tw.t0) / tw.dur)
		tw.fn(p)
		if p >= 1 then
			self.tw[key] = nil
			if tw.done then
				ended = ended or {}
				ended[CuratorOctoFull.Length(ended) + 1] = tw.done
			end
		end
	end
	for _, fn in ipairs(ended or {}) do
		fn()
	end
end

-------------------------------------------------------------------------------
-- A ticket left when the game closed: back a moment after the login
-------------------------------------------------------------------------------
ns.On("LOGIN", function()
	ns.Delay(6, function()
		local T = TL()
		if T and ns.db and CuratorOctoFull.Length(T:Tickets()) > 0 and not (SU.frame and SU.frame:IsShown()) then
			SU:Open()
		end
	end, SU)
end)
