-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-------------------------------------------------------------------------------
-- (1.16.0, his word of November 18: « je pense que le tooltip est génant, et il faut mettre peut etre un bouton ou genre on
-- peut voir les info de cet armes (Comment le drop, combien ça se vend au pnj, ou il se trouve etc etc) », then « Ajoute des
-- détails stp les stats de l'armes et d'autres truc ultra interessant ») The sheet of a weapon of the Weapon Case Classic,
-- beside its card inspected (UI/Crate.lua: CR:Inspect), in place of the tooltip of the game: its stats (the game's own lines,
-- C_TooltipInfo, without what other addons add), how to get it in the world and where (Data/CrateWeaponInfo.lua), the card
-- of the creature that drops it in its album and whether the player has it, what Curator knows of it (the copies of the
-- player, its value of reference at the Exchange, its chance in the case), what a merchant gives for it. Its name under the
-- mouse: the tooltip of the game, for who wants it.
-------------------------------------------------------------------------------
local WS = {}
ns.WeaponSheet = WS

-- its width, its margins; the colours of its words
local W, PAD = 352, 14
local WHITE, GREY, DIM, GOLD, SOFT = { 1, 1, 1 }, { 0.72, 0.72, 0.76 }, { 0.5, 0.5, 0.55 }, { 1, 0.82, 0 }, { 1, 0.9, 0.55 }
local GREEN = { 0.3, 1, 0.3 }
local ICON = "|TInterface\\MoneyFrame\\UI-%sIcon:0:0:2:0|t"

local function Text(parent, size, flags)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	ns.SetFont(fs, size, flags)
	fs:SetShadowOffset(1, -1)
	fs:SetShadowColor(0, 0, 0, 1)
	fs:SetJustifyH("LEFT")
	fs:SetJustifyV("TOP")
	if fs.SetWordWrap then
		CuratorOctoFull.SetWordWrap(fs, true)
	end
	return fs
end

-- A string the game gives (never a secret one: the instances of WoW Forever hide some).
local function Plain(v)
	return type(v) == "string" and not (issecretvalue and issecretvalue(v)) and v ~= ""
end

local function Hex(c)
	return string.format(("|cff%02x%02x%02x"), math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

-- A table of words by language, in the language of the game (the Spanish of Mexico reads that of Spain; English the rest).
local function Loc(t)
	if type(t) ~= "table" then
		return nil
	end
	local loc = ns.locale
	return t[loc] or (loc == "esMX" and t.esES) or t.enUS
end

-- The name of a creature in the language of the game: those of no album first (Data/CrateWeaponInfo.lua), then the
-- albums, which know every creature of their place.
local byNpc
local function NpcName(npc)
	local A = ns.Crates and ns.Crates.arms1
	local own = A and A.infoNames and A.infoNames[npc]
	if own then
		return Loc(own)
	end
	if not byNpc then
		byNpc = {}
		for _, s in ipairs(ns.Series or {}) do
			local en = s.names and s.names.enUS
			if type(en) == "table" then
				for id in pairs(en) do
					byNpc[id] = byNpc[id] or s
				end
			end
		end
	end
	local s = byNpc[npc]
	if not s then
		return nil
	end
	local t = s.names[ns.locale] or (ns.locale == "esMX" and s.names.esES) or nil
	return (t and t[npc]) or s.names.enUS[npc]
end

-- The name of a place: the game's (C_Map.GetAreaInfo), else the title of its album, else the names of here.
local byArea
local function Album(area)
	if not byArea then
		byArea = {}
		for _, s in ipairs(ns.Series or {}) do
			if s.area then
				byArea[s.area] = byArea[s.area] or s
			end
		end
	end
	return byArea[area]
end
local function Place(area)
	if type(area) ~= "number" then
		return nil
	end
	if C_Map and C_Map.GetAreaInfo then
		local ok, n = pcall(C_Map.GetAreaInfo, area)
		if ok and Plain(n) then
			return n
		end
	end
	local s = Album(area)
	if s then
		return Loc(s.title) or s.name
	end
	local A = ns.Crates and ns.Crates.arms1
	return Loc(A and A.infoPlaces and A.infoPlaces[area])
end

local function Side(side)
	return (side == "A" and (FACTION_ALLIANCE or "Alliance")) or (side == "H" and (FACTION_HORDE or "Horde")) or nil
end

-- Copper in gold, silver and copper, with their coins.
local function Coins(c)
	c = math.floor(tonumber(c) or 0)
	local g, s, cu = math.floor(c / 10000), CuratorOctoFull.Mod(math.floor(c / 100) , 100), CuratorOctoFull.Mod(c , 100)
	local parts = {}
	if g > 0 then
		parts[CuratorOctoFull.Length(parts) + 1] = g .. string.format(ICON, "Gold")
	end
	if s > 0 then
		parts[CuratorOctoFull.Length(parts) + 1] = s .. string.format(ICON, "Silver")
	end
	if cu > 0 or CuratorOctoFull.Length(parts) == 0 then
		parts[CuratorOctoFull.Length(parts) + 1] = cu .. string.format(ICON, "Copper")
	end
	return table.concat(parts, " ")
end
WS.Coins = Coins

-- "1 in n" for a chance in a hundred.
local function OneIn(chance)
	chance = tonumber(chance) or 0
	if chance <= 0 then
		return nil
	end
	return math.max(1, math.floor(100 / chance + 0.5))
end

-- What the game knows of the item (nil while it does not: it is asked for, CrateItems.lua).
local function Game(id)
	local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
	if not get then
		return nil
	end
	local ok, name, _, quality, ilvl, req, _, sub, _, _, _, sell = pcall(get, id)
	if ok and Plain(name) then
		return { name = name, quality = quality, ilvl = ilvl, req = req, sub = Plain(sub) and sub or nil, sell = sell }
	end
	if ns.CrateItems then
		ns.CrateItems:Ask({ kind = "item", id = id })
	end
	return nil
end

-- A colour of the game (a ColorMixin or a table of r, g, b) as { r, g, b }.
local function Colour(c, default)
	if type(c) == "table" then
		if c.GetRGB then
			local ok, r, g, b = pcall(c.GetRGB, c)
			if ok and r then
				return { r, g, b }
			end
		elseif c.r then
			return { c.r, c.g, c.b }
		end
	end
	return default or WHITE
end

-- The lines of the tooltip of the game of an item, as the game makes them (C_TooltipInfo: none of what other addons add),
-- but its name and its price (said apart): { left, lcol, right, rcol }. Nothing while the game does not know the item yet.
local SCAN = "CuratorWeaponSheetScan"
local function GameLines(id)
	local out = {}
	local T = (Enum and Enum.TooltipDataLineType) or {}
	local retrieving = RETRIEVING_ITEM_INFO
	local sellWord = SELL_PRICE
	local function keep(i, ty, left, lcol, right, rcol)
		if i == 1 or ty == T.ItemName or ty == T.SellPrice or ty == T.Blank or ty == T.Separator then
			return
		end
		if not Plain(left) or (retrieving and left == retrieving) or (sellWord and string.find(left, sellWord, 1, true) == 1) then
			return
		end
		out[CuratorOctoFull.Length(out) + 1] = { left = left, lcol = lcol, right = Plain(right) and right or nil, rcol = rcol }
	end
	if C_TooltipInfo and C_TooltipInfo.GetItemByID then
		local ok, data = pcall(C_TooltipInfo.GetItemByID, id)
		if ok and type(data) == "table" and type(data.lines) == "table" then
			for i, l in ipairs(data.lines) do
				if type(l) == "table" then
					keep(i, l.type, l.leftText, Colour(l.leftColor), l.rightText, Colour(l.rightColor))
				end
			end
		end
		return out
	end
	-- (a client without it: a tooltip of its own, read line by line, up to its price; whatever goes wrong, no stats)
	if not (CreateFrame and GameTooltip) then
		return out
	end
	pcall(function()
		local tip = _G[SCAN] or CreateFrame("GameTooltip", SCAN, nil, "GameTooltipTemplate")
		tip:SetOwner(WorldFrame or UIParent, "ANCHOR_NONE")
		tip:ClearLines()
		tip:SetItemByID(id)
		for i = 1, tip:NumLines() do
			local lf, rf = _G[SCAN .. "TextLeft" .. i], _G[SCAN .. "TextRight" .. i]
			local left = lf and lf:GetText()
			if Plain(left) and sellWord and string.find(left, sellWord, 1, true) == 1 then
				break
			end
			local right = rf and rf:IsShown() and rf:GetText() or nil
			keep(i, nil, left, lf and { lf:GetTextColor() } or WHITE, right, rf and { rf:GetTextColor() } or WHITE)
		end
		tip:Hide()
	end)
	return out
end

-- Its chance in the case: the chance of its rank, shared by the weapons of that rank.
local function CaseChance(def, tier)
	if not (def and def.tiers and def.arms and def.arms[tier]) then
		return nil
	end
	local n = CuratorOctoFull.Length(def.arms[tier])
	for _, t in ipairs(def.tiers) do
		if t[1] == tier and n > 0 then
			return t[2] * 100 / n
		end
	end
end

-- What the card of a creature of an album says of it here: what it is (a boss, its levels), its card (its rarity), whether
-- the player has it. Two lines, or nothing for a creature of no album.
local function CardOf(npc, add)
	local card = ns.Cards and ns.Cards["c" .. npc]
	if not card then
		return
	end
	local s = card.series
	local bits = {}
	if s and s.bossSet and s.bossSet[npc] then
		bits[CuratorOctoFull.Length(bits) + 1] = L["Boss"]
	end
	if card.lo and card.hi and card.lo > 0 then
		bits[CuratorOctoFull.Length(bits) + 1] = card.lo == card.hi and string.format(L["Level %d"], card.lo) or string.format(L["Levels %d to %d"], card.lo, card.hi)
	end
	if CuratorOctoFull.Length(bits) > 0 then
		add(table.concat(bits, " · "), GREY, 11, 1)
	end
	local r = ns.RARITY and ns.RARITY[math.max(1, math.min(6, card.rarity or 1))]
	local owned = ns.Collection and ns.Collection:Owned(card)
	local word = r and (Hex(r.text or r.color or WHITE) .. L[r.label] .. "|r") or "?"
	local has = owned and (Hex(GREEN) .. L["in your collection"] .. "|r") or L["not in your collection yet"]
	add(string.format(L["Its card in Curator: %s"], word) .. " · " .. has, GREY, 11, 1)
end

-- The lines of the sheet of a weapon: { text, colour, size, gap over it, right, its colour }.
function WS:Lines(e, tier, def, rank, rankColour)
	local A = ns.Crates and ns.Crates.arms1
	local info = (A and A.info and A.info[e.id]) or {}
	local g = Game(e.id) or {}
	local lines = {}
	local function add(text, col, size, gap, right, rcol)
		if Plain(text) then
			lines[CuratorOctoFull.Length(lines) + 1] = { text = text, col = col or WHITE, size = size or 12, gap = gap or 3, right = right, rcol = rcol }
		end
	end
	-- its stats: the lines of the game; while it does not know them yet, what it is and its levels as the data of here has them
	local stats = GameLines(e.id)
	self.statsShown = CuratorOctoFull.Length(stats) > 0
	if CuratorOctoFull.Length(stats) > 0 then
		add(L["Its stats"], GOLD, 12, 10)
		for i, l in ipairs(stats) do
			add(l.left, l.lcol, 12, i == 1 and 4 or 2, l.right, l.rcol)
		end
	else
		local bits = {}
		local sub = g.sub or (ns.CrateItems and ns.CrateItems:From(e))
		if Plain(sub) then
			bits[CuratorOctoFull.Length(bits) + 1] = sub
		end
		local req, ilvl = g.req or info.req, g.ilvl or info.ilvl
		if req and req > 1 then
			bits[CuratorOctoFull.Length(bits) + 1] = string.format((ITEM_MIN_LEVEL or "Requires Level %d"), req)
		end
		if ilvl and ilvl > 0 then
			bits[CuratorOctoFull.Length(bits) + 1] = string.format((ITEM_LEVEL or "Item Level %d"), ilvl)
		end
		add(table.concat(bits, " · "), GREY, 11, 4)
	end
	-- how to get it, and where
	add(L["How to get it"], GOLD, 12, 12)
	if info.start then
		add(L["A starting weapon: some characters receive it when they are created."])
	end
	for _, d in ipairs(info.drops or {}) do
		local who = NpcName(d[1])
		if who then
			add(string.format(L["Dropped by %s"], who), WHITE, 12, 5)
			local where, n = Place(d[3]), OneIn(d[2])
			add(where and n and (where .. " · " .. string.format(L["1 chance in %d"], n)) or where, GREY, 11, 1)
			CardOf(d[1], add)
		end
	end
	if info.dungeon then
		local where = Place(info.dungeon)
		if where then
			add(string.format(L["Dropped in a dungeon: %s"], where), WHITE, 12, 5)
			local s = Album(info.dungeon)
			local lv = s and s.levels
			local by = L["By its creatures and its bosses"]
			add(lv and lv[1] and lv[2] and (by .. " · " .. string.format(L["Levels %d to %d"], lv[1], lv[2])) or by, GREY, 11, 1)
		end
	end
	if info.world then
		local w = info.world
		local rare = (g.quality or w[3] or 0) >= 4
		add(string.format((rare and L["A very rare world drop: any creature of level %d to %d"] or L["A world drop: any creature of level %d to %d"]), w[1], w[2]), WHITE, 12, 5)
		local places = {}
		for _, z in ipairs(info.zones or {}) do
			places[CuratorOctoFull.Length(places) + 1] = Place(z)
		end
		if CuratorOctoFull.Length(places) > 0 then
			add(string.format(L["Mostly in %s"], table.concat(places, ", ")), GREY, 11, 2)
		end
	end
	if info.chests or info.boxes then
		add(info.chests and info.boxes and L["Also in treasure chests and lockboxes."] or info.chests and L["Also in treasure chests."]
			or L["Also in lockboxes."], GREY, 11, 2)
	end
	if info.quest then
		local q = info.quest
		local title = Loc(A and A.infoQuests and A.infoQuests[q[1]])
		add(L["Reward of the quest"], WHITE, 12, 5)
		add(title, SOFT, 12, 1)
		local bits = {}
		if type(q[2]) == "string" then
			local names = LOCALIZED_CLASS_NAMES_MALE
			bits[CuratorOctoFull.Length(bits) + 1] = string.format(L["Class quest: %s"], (names and names[q[2]]) or q[2])
		else
			bits[CuratorOctoFull.Length(bits) + 1] = Place(q[2])
			bits[CuratorOctoFull.Length(bits) + 1] = Side(q[3])
		end
		if q[4] then
			bits[CuratorOctoFull.Length(bits) + 1] = string.format(L["Level %d"], q[4])
		end
		add(table.concat(bits, " · "), GREY, 11, 1)
	end
	if info.craft then
		local c = info.craft
		add(string.format(L["Crafted: %s %d"], L[c[1]], c[2]), WHITE, 12, 5)
		local who = c[3] and NpcName(c[3])
		if who then
			add(string.format(L["Its plans: dropped by %s"], who), GREY, 11, 1)
			add(Place(c[4]), GREY, 11, 1)
			CardOf(c[3], add)
		end
	end
	if info.sold then
		if CuratorOctoFull.Length(info.sold) <= 2 then
			for _, v in ipairs(info.sold) do
				local who = NpcName(v[1])
				if who then
					add(string.format(L["Sold by %s"], who), WHITE, 12, 5)
					add(Place(v[2]), GREY, 11, 1)
				end
			end
		else
			local places, seen = {}, {}
			for _, v in ipairs(info.sold) do
				local where = Place(v[2])
				if where and not seen[where] then
					seen[where] = true
					places[CuratorOctoFull.Length(places) + 1] = where
				end
			end
			if CuratorOctoFull.Length(places) > 0 then
				add(string.format(L["Sold by merchants in %s"], table.concat(places, ", ")), WHITE, 12, 5)
			end
		end
	end
	if info.pvp then
		local p = info.pvp
		local who = NpcName(p[2]) or "?"
		add(string.format(L["PvP reward: rank %d, sold by %s"], p[1], who), WHITE, 12, 5)
		local where, side = Place(p[3]), Side(p[4])
		add(where and side and (where .. " · " .. side) or where or side, GREY, 11, 1)
	end
	if info.none or not next(info) then
		add(L["No known source on WoW Forever: only this case gives it."], WHITE, 12, 5)
	end
	-- what Curator knows of it: the copies of the player, its chance in the case (his word of November 18, 21 h 25, on
	-- its value of reference at the Exchange: « Ça non retire »)
	add(L["In Curator"], GOLD, 12, 12)
	local CS = ns.Cases
	local o = CS and CS.Owned and def and def.key and (CuratorOctoFull.Select(1, CS:Owned(def.key)) or {})[e.key]
	if o and (o.n or 0) > 0 then
		local bits = { string.format(L["Yours: %d"], o.n) }
		if (o.thunder or 0) > 0 then
			bits[CuratorOctoFull.Length(bits) + 1] = string.format(L["Thunderforged: %d"], o.thunder)
		end
		if (o.titan or 0) > 0 then
			bits[CuratorOctoFull.Length(bits) + 1] = string.format(L["Titanforged: %d"], o.titan)
		end
		if (o.frost or 0) > 0 then
			bits[CuratorOctoFull.Length(bits) + 1] = string.format(L["Frosted by Jaina: %d"], o.frost)
		end
		add(table.concat(bits, " · "), GREEN, 12, 3)
	else
		add(L["Not in your collection yet."], GREY, 12, 3)
	end
	local chance = CaseChance(def, tier)
	if rank then
		local n = OneIn(chance)
		add(n and (rank .. " · " .. string.format(L["1 case in %d"], n)) or rank, rankColour or WHITE, 12, 3)
	end
	-- what a merchant gives for it (nothing said while neither the game nor the data of here knows it)
	local sell = g.sell or info.sell
	if sell then
		add(L["Sell price"], GOLD, 12, 12)
		add(sell > 0 and Coins(sell) or L["Cannot be sold"], WHITE, 12, 4)
	end
	add(L["Point at its name to see the item of the game."], DIM, 10, 12)
	return lines, g
end

-- Made once: its frame, its name (under the mouse, the item of the game), its lines.
function WS:Frame(parent)
	local f = self.frame
	if f then
		if f:GetParent() ~= parent then
			f:SetParent(parent)
		end
		return f
	end
	f = CreateFrame("Frame", nil, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	CuratorOctoFull.SetSize(f, W, 120)
	if f.SetBackdrop then
		f:SetBackdrop({
			bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			tile = true, tileSize = 16, edgeSize = 16,
			insets = { left = 4, right = 4, top = 4, bottom = 4 },
		})
		f:SetBackdropColor(0.03, 0.03, 0.05, 0.94)
	end
	f.name = Text(f, 16, "OUTLINE")
	f.name:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -PAD)
	f.name:SetWidth(W - 2 * PAD)
	local hit = CreateFrame("Frame", nil, f)
	hit:SetPoint("TOPLEFT", f.name, "TOPLEFT", -4, 4)
	hit:SetPoint("BOTTOMRIGHT", f.name, "BOTTOMRIGHT", 4, -4)
	hit:EnableMouse(true)
	CuratorOctoFull.SetScript(hit, "OnEnter", function(h)
		local id = WS.id
		if not (id and GameTooltip and GameTooltip.SetItemByID) then
			return
		end
		GameTooltip:SetOwner(h, "ANCHOR_NONE")
		GameTooltip:ClearAllPoints()
		GameTooltip:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 6)
		local ok = pcall(GameTooltip.SetItemByID, GameTooltip, id)
		if ok and GameTooltip:NumLines() > 0 then
			GameTooltip:Show()
		else
			GameTooltip:Hide()
		end
	end)
	CuratorOctoFull.SetScript(hit, "OnLeave", function(h)
		if GameTooltip:GetOwner() == h then
			GameTooltip:Hide()
		end
	end)
	f.hit = hit
	f.lines, f.rights = {}, {}
	f:Hide()
	self.frame = f
	return f
end

-- The sheet of a weapon beside its card (anchor): on its right, else on its left where the screen has no room.
-- rank, rankColour: the name and the colour of its rank in the case; def: the case. opts.hover: shown under the mouse
-- (the page of a card of the collection, UI/CaseDetail.lua): over all, as a tooltip, it stays while the mouse is on the
-- card or on it (WS:HideSoon); opts.tries: how many times it was made again while the game did not know the item.
function WS:Show(parent, anchor, e, tier, def, rank, rankColour, opts)
	if not (e and e.kind == "item" and parent and anchor) then
		return self:Hide()
	end
	opts = opts or {}
	local tries = opts.tries or 0
	local f = self:Frame(parent)
	self.id, self.anchor = e.id, anchor
	if opts.hover then
		f:SetFrameStrata("TOOLTIP")
		f:EnableMouse(true)
		CuratorOctoFull.SetScript(f, "OnLeave", function()
			WS:HideSoon()
		end)
	else
		f:SetFrameStrata(parent:GetFrameStrata() or "HIGH")
		f:EnableMouse(false)
		CuratorOctoFull.SetScript(f, "OnLeave", nil)
	end
	local lines, g = self:Lines(e, tier, def, rank, rankColour)
	-- its name, in the colour of its quality (the game's), else of its rank
	local qc = g.quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[g.quality]
	f.name:SetText(g.name or (ns.CrateItems and ns.CrateItems:Name(e)) or "?")
	if qc then
		f.name:SetTextColor(qc.r, qc.g, qc.b)
	else
		local c = rankColour or WHITE
		f.name:SetTextColor(c[1], c[2], c[3])
	end
	if f.SetBackdropBorderColor then
		local c = rankColour or GREY
		f:SetBackdropBorderColor(c[1], c[2], c[3], 1)
	end
	local inner = W - 2 * PAD
	local y = -PAD - (CuratorOctoFull.GetStringHeight(f.name) or 16)
	for i, l in ipairs(lines) do
		local fs, rs = f.lines[i], f.rights[i]
		if not fs then
			fs, rs = Text(f, 12), Text(f, 12)
			rs:SetJustifyH("RIGHT")
			f.lines[i], f.rights[i] = fs, rs
		end
		ns.SetFont(fs, l.size)
		fs:SetText(l.text)
		fs:SetTextColor(l.col[1], l.col[2], l.col[3])
		y = y - l.gap
		fs:ClearAllPoints()
		fs:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, y)
		fs:Show()
		local h = CuratorOctoFull.GetStringHeight(fs) or l.size
		-- (a line of two: its right part against the right edge, as the game sets its speed against its damage)
		if l.right then
			fs:SetWidth(inner * 0.64)
			h = CuratorOctoFull.GetStringHeight(fs) or h
			ns.SetFont(rs, l.size)
			rs:SetText(l.right)
			local rc = l.rcol or WHITE
			rs:SetTextColor(rc[1], rc[2], rc[3])
			rs:SetWidth(inner * 0.36)
			rs:ClearAllPoints()
			rs:SetPoint("TOPRIGHT", f, "TOPRIGHT", -PAD, y)
			rs:Show()
			h = math.max(h, CuratorOctoFull.GetStringHeight(rs) or 0)
		else
			fs:SetWidth(inner)
			h = CuratorOctoFull.GetStringHeight(fs) or h
			rs:Hide()
		end
		y = y - h
	end
	for i = CuratorOctoFull.Length(lines) + 1, CuratorOctoFull.Length(f.lines) do
		f.lines[i]:Hide()
		f.rights[i]:Hide()
	end
	f:SetHeight(math.floor(-y + PAD + 0.5))
	f:ClearAllPoints()
	local right = (anchor:GetRight() or 0) + W + 40 < (UIParent and UIParent:GetRight() or 9999)
	if right then
		f:SetPoint("LEFT", anchor, "RIGHT", 28, 0)
	else
		f:SetPoint("RIGHT", anchor, "LEFT", -28, 0)
	end
	f:SetFrameLevel(parent:GetFrameLevel() + 4)
	if not f:IsShown() then
		f:SetAlpha(0)
		f:Show()
		ns.Tween(0.25, function(k)
			f:SetAlpha(k)
		end, nil, nil, f)
	end
	-- (the game did not know its stats yet: asked, and the sheet made again in a moment, a few times at most)
	if not self.statsShown and tries < 4 then
		local id = e.id
		ns.Delay(0.6, function()
			if self.id == id and f:IsShown() then
				self:Show(parent, anchor, e, tier, def, rank, rankColour, { hover = opts.hover, tries = tries + 1 })
			end
		end, f)
	end
	return f
end

-- (shown under the mouse) Gone a moment after the mouse left its card and it, unless it came back to one of them.
function WS:HideSoon()
	local f = self.frame
	if not (f and f:IsShown()) then
		return
	end
	ns.Delay(0.2, function()
		local a = WS.anchor
		if f:IsShown() and not ((a and a.IsMouseOver and a:IsMouseOver()) or f:IsMouseOver()) then
			WS:Hide()
		end
	end, f)
end

function WS:Hide()
	local f = self.frame
	if f then
		ns.CancelOwner(f)
		f:Hide()
		if GameTooltip and GameTooltip:GetOwner() == f.hit then
			GameTooltip:Hide()
		end
	end
	self.id, self.anchor = nil, nil
end
