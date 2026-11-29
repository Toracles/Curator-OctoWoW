-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local S = ns.Skin
local MK = ns.Market
local C = ns.Collection
local MEDIA = ns.MEDIA

-------------------------------------------------------------------------------
-- (1.14.0) The Bourse Gentepression on the screen (Market.lua): a fourth tab, "Curator", at the bottom of the window of
-- the auction house of the game, in the look of the game (its frame, its fonts, its buttons; the cards drawn as in
-- Curator). Four pages: Buy (the selection of the news of the market: what you lack and your favorites first, the
-- filters, the sorts, a thing alike grouped; its card under the mouse, its sheet on a click: its story, the curve of its
-- price), Sell (everything that can go, a box each, its price held to its bounds, its days and their fee, a barter, an
-- accroche, several at once; the buy orders open for what you have), My sales (in deposit, online, sold, back:
-- withdraw, lower the price, put on sale again), My purchases (on the way, received, refunded; the buy orders). Only at
-- an auctioneer: MK.at, the window of the auction house open. While the website keeps the market closed: "Opening
-- soon". The window of the auction house of a client of another kind: the same page beside it, in a window of its own.
-------------------------------------------------------------------------------
local MUI = { page = "buy", f = {}, sort = "rarity", shown = {} }
ns.MarketUI = MUI

local W, H = 800, 538 -- (1.15.1: the window of the auction house of the game, AuctionHouseFrame)
local ROWS = 10
local ROW_H = 23
local GOLD, WHITE, DIM = S.GOLD, S.WHITE, { 0.62, 0.62, 0.66 }
local GREEN, RED = { 0.3, 1, 0.3 }, { 1, 0.4, 0.35 }
local ARM = 3 -- (seconds) a first click arms a button that spends, a second one within does it
local SITE = "curator-wow.com/bourse"

-- (a whole number of a record, as the addon keeps them)
local function Int(v)
	return math.max(0, math.floor(tonumber(v) or 0))
end
local PAGES = {
	{ key = "buy", label = "Buy", icon = "Interface\\Icons\\INV_Misc_Coin_01" },
	{ key = "sell", label = "Sell", icon = "Interface\\Icons\\INV_Misc_Note_02" },
	{ key = "mine", label = "My sales", icon = "Interface\\Icons\\INV_Misc_Bag_10" },
	{ key = "bought", label = "My purchases", icon = "Interface\\Icons\\INV_Letter_15" },
}
-- the lines a seller may add under a thing (MK.ACCROCHES of them)
MUI.ACCROCHES = {
	"Collector's piece", "Friendly price", "Quick sale", "To complete your album", "The jewel of my collection",
	"Making room", "Rare on the market", "A bargain", "For a true fan",
}
-- (why a thing cannot be listed or bought, in the words of the player)
local WHY = {
	test = "A test collection never goes to the Exchange.",
	edited = "A save edited outside the game never goes to the Exchange.",
	beta = "Curator is stopped: nothing goes to the Exchange.",
	author = "Your build of the author gives cards: the Exchange is for the players (your test mode: /curator test bourse).",
	guard = "Another addon changed the cards of Curator this session: /reload first.",
	pass = "The Exchange asks for the pass of your collection, as the trades do.",
	app = "No news of the Exchange yet: the Curator app brings them (every quarter of an hour, then /reload).",
	old = "The news of the Exchange are too old: open the Curator app, then reload your interface.",
	closed = "The Exchange is not open yet.",
	away = "You list and buy only at an auctioneer.",
	thing = "This thing cannot go now.",
	price = "A price out of its bounds.",
	-- (1.15.1: a buy order with no price, now that a price has no bounds)
	price0 = "Its price: in rubies.",
	asks = "What the barter asks is out of the bounds of the thing.",
	days = "A duration the Exchange does not know.",
	rubies = "Not enough rubies.",
	limit = "Too many listings at once.",
	day = "Enough purchases for today.",
	cap = "Enough displays bought this week.",
	give = "What you give does not answer what the barter asks.",
	gone = "This listing is no longer in the selection.",
	mine = "Your own listing.",
	none = "Nothing to do.",
	locked = "It came in a trade or from the Exchange not long ago: it waits for the end of its quarantine.",
	-- (1.14.0, his word: the boosters and the displays of an album unlocked only, Market.lua: MK:Locked)
	unlock = "Album locked: win one of its boosters by playing first.",
	market = "Bought at the Exchange not long ago: it waits for the end of its quarantine.",
	away2 = "At an enchanter now.",
	signed = "The copy signed by its innkeeper stays.",
	staked = "Put on a duel.",
}
MUI.WHY = WHY

local function Now()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end

local function Text(fs, s)
	fs:SetText(s or "")
end

local function Color(fs, c)
	fs:SetTextColor(c[1], c[2], c[3])
end

local function Rubies(n, size)
	return ns.Rubies.Text(n or 0, size or 12)
end
MUI.Rubies = Rubies

-------------------------------------------------------------------------------
-- What a thing is, in words and in pictures
-------------------------------------------------------------------------------
local FIN = { s = "shiny", h = "holo", c = "corrupt" }
local CRATE_FIN = { t = "thunder", T = "titan" }

-- The entry of a card of a case (its edition, its key: CrateItems.lua).
local function Entry(edition, key)
	local CI = ns.CrateItems
	local c = CI and CI:Case(edition)
	-- (1.16.0: the industrial rank, 0, of a case that has it)
	for r = 0, 4 do
		for _, e in ipairs(c and c[r] or {}) do
			if e.key == key then
				return e
			end
		end
	end
	return nil
end
MUI.Entry = Entry

-- The name of a case of an edition.
local function CaseName(edition)
	local def = ns.Crates and ns.Crates[edition]
	return (def and def.title and L[def.title]) or L["A case"]
end

-- The card of the albums of a thing (nil: not a copy of a card).
function MUI.Card(it)
	return it and it.k == "c" and ns.Cards["c" .. it.npc] or nil
end

-- (1.15.4, his words of November 24, 1 h 27: « Les cartes souvenir peuvent etre échangeable et aller à l'HV! Par contre
-- y'a pas d'estimation niveau prix! ») A card of the souvenirs (Market.lua: "v") as Souvenirs.lua keeps one: its record,
-- to name it and draw it (UI/Card.lua, UI/CrateSouvenir.lua: SC.CardOpts).
function MUI.SouvRecord(it)
	if not (it and it.k == "v") then
		return nil
	end
	-- (November 24, 3 h 27: its condition, its appraisal, its certificate as they travel: its wear on its card, Souvenirs.lua)
	return { i = 0, s = it.s, e = it.e, g = it.g, pt = it.pt, d = it.d, t = it.ot, h = it.h, grade = it.grade, ap = it.ap, tc = it.tc }
end

-- (1.15.4) The card of the albums a card of the souvenirs is a souvenir of (nil: a card of a case, the streamer's).
function MUI.SouvCard(it)
	local npc = it and it.k == "v" and tonumber(CuratorOctoFull.Match(tostring(it.e), "^c(%d+)$"))
	return npc and ns.Cards["c" .. npc] or nil
end

-- Its name, as the player reads it.
function MUI.Name(it)
	if not it then
		return "?"
	end
	if it.k == "c" then
		local card = MUI.Card(it)
		return card and C:Name(card) or ("#" .. it.npc)
	elseif it.k == "b" then
		local s = ns.SeriesByKey(it.series)
		return string.format(L["Booster: %s"], s and C:SeriesName(s) or it.series)
	elseif it.k == "d" then
		local s = ns.SeriesByKey(it.series)
		return string.format(L["Display: %s"], s and C:SeriesName(s) or it.series)
	elseif it.k == "x" then
		return CaseName(it.edition)
	elseif it.k == "p" then
		-- (1.15.1: a pallet of the cases of an edition, Pallets.lua)
		return ns.Pallets and ns.Pallets:Name(it.edition) or L["Pallet"]
	elseif it.k == "w" then
		if it.weapon then
			local CC = ns.CrateCard
			return (CC and CC.WeaponName and CC.WeaponName({ id = it.weapon.item })) or L["A weapon of legend"]
		end
		local e = Entry(it.edition, it.entry)
		return e and ns.CrateItems:Name(e) or "?"
	elseif it.k == "v" then
		-- (1.15.4: a card of the souvenirs, its own name: Souvenirs.lua, SV:Name)
		local SV = ns.Souvenirs
		return SV and SV:Name(MUI.SouvRecord(it)) or "?"
	elseif it.k == "u" then
		-- (1.15.4: a package of the souvenirs, of its live: « Paquet souvenir · 24/11/2026 »; its month in its badges)
		local SV = ns.Souvenirs
		return SV and string.format(L["Souvenir Package · %s"], SV.DateText(it.d)) or "?"
	end
	return "?"
end

-- The colour of its name: the rarity of a card, the rank of a card of a case; the rest in gold.
function MUI.Color(it)
	if it and it.k == "c" then
		local card = MUI.Card(it)
		local r = card and ns.RARITY[card.rarity]
		return r and r.text or WHITE
	elseif it and it.k == "w" then
		local CR = ns.CrateUI
		local rank = CR and CR.RANKS and CR.RANKS[it.rank]
		return (rank and (rank.text or rank.color)) or WHITE
	elseif it and it.k == "v" then
		-- (1.15.4: the colour of its grade)
		local SV = ns.Souvenirs
		return (SV and SV.GradeColor(it.g)) or WHITE
	end
	return GOLD
end

-- Its icon (a texture).
function MUI.Icon(it)
	if not it then
		return "Interface\\Icons\\INV_Misc_QuestionMark"
	end
	if it.k == "c" then
		local card = MUI.Card(it)
		return MEDIA .. "Gem" .. ((card and card.rarity) or 1)
	elseif it.k == "b" then
		-- (1.14.2: a booster is drawn in two halves, its lower one as its icon, as on the booster bar; s.pack alone
		-- is no file)
		local s = ns.SeriesByKey(it.series)
		return MEDIA .. ((s and s.pack) or "PackElwynn") .. "Bottom"
	elseif it.k == "d" then
		return MEDIA .. "DisplayIcon"
	elseif it.k == "x" then
		-- (1.15.1, his picture of the Bourse, November 19, 15 h 56: « j'aimerai qu'il y a la bonne image pour les caisses
		-- eh ! ») a case of a collection: a crate of the game (the icon of its edition where it has one, Data/CrateWeapon.lua:
		-- def.icon); where its icon can be cut, the medallion of its lid (MUI.IconSpec). (CaseIcon is the protective case of
		-- a card appraised, not a case to open.)
		local def = ns.Crates and ns.Crates[it.edition]
		return (def and def.icon) or "Interface\\Icons\\INV_Crate_03"
	elseif it.k == "p" then
		-- (1.15.1: a pallet, its picture in 3D: Media/PalletIcon, UI/Pallet.lua)
		return MEDIA .. "PalletIcon"
	elseif it.k == "u" or it.k == "v" then
		-- (1.15.4: the souvenirs, their medal)
		return MEDIA .. "SouvMedal"
	elseif it.k == "w" then
		-- (1.15.0, his words of November 13, 7 h 59, a picture of the Bourse: « les cartes de caisses ne sont pas visible
		-- sur les icone ») a weapon of legend: its own icon; a spell, a set: theirs; a figure: the light of its case (its
		-- picture, cut to its face where the frame can say so: MUI.SetIcon)
		local CI = ns.CrateItems
		if it.weapon then
			local CC = ns.CrateCard
			local icon = CC and CC.WeaponIcon and CC.WeaponIcon({ id = it.weapon.item })
			if icon then
				return icon
			end
		elseif it.entry then
			local e = Entry(it.edition, it.entry)
			local icon = e and CI and CI:Icon(e)
			if icon then
				return icon
			end
			if e and e.kind == "npc" then
				local def = ns.Crates and ns.Crates[it.edition]
				return (def and def.icon) or "Interface\\Icons\\Spell_Holy_HolyBolt"
			end
		end
	end
	return "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- Its icon with the part of it to show ({ file, coords }: UI/Fx.lua, ns.SetIcon): a figure of a case, its face on its
-- picture (as the tiles of its case show it: CrateItems.lua, CI.TileCoords); the icons of the game, their edges trimmed.
-- (1.15.1) A case: the medallion of its lid, in the language of the game (its emblem: the hammer of the Silver Hand, the
-- snowflake of the Winter Veil, the swords of the arms), as the album and the discoveries show it (UI/CaseInventory.lua,
-- UI/DiscoveryPage.lua; a lid of its own: Data/CrateWeapon.lua, art.lidMedal).
local CASE_MEDAL = { 0.369, 0.631, 0.125, 0.387 }
MUI.CASE_MEDAL = CASE_MEDAL
function MUI.IconSpec(it)
	if it and it.k == "p" then
		return { MEDIA .. "PalletIcon", { 0.04, 0.96, 0.04, 0.96 } }
	end
	-- (1.15.4: a package of the souvenirs, their medal; a card of them, the picture of its card: a card of a case as its own
	-- (below), the streamer his face, a card of an album its window, MUI.CardWindow)
	if it and it.k == "u" then
		return { MEDIA .. "SouvMedal", { 0, 1, 0, 1 } }
	end
	if it and it.k == "v" then
		-- (28 November: both cards of the streamer, the one of before and the new one, Souvenirs.lua: SV.HudsonGrade)
		if it.s == "hudson" then
			return { MEDIA .. "SouvHudsonNeutre", { 0.14, 0.86, 0.1, 0.82 } }
		elseif not MUI.SouvCard(it) then
			return MUI.IconSpec({ k = "w", edition = it.s, entry = it.e })
		end
		return { MEDIA .. "SouvMedal", { 0, 1, 0, 1 } }
	end
	if it and it.k == "x" then
		local def = ns.Crates and ns.Crates[it.edition]
		local box = def and def.art and def.art.box
		if box then
			return { MEDIA .. ns.CaseTexture(box .. "Top"), def.art.lidMedal or CASE_MEDAL }
		end
		return { MUI.Icon(it), { 0.07, 0.93, 0.07, 0.93 } }
	end
	if it and it.k == "w" then
		local CI = ns.CrateItems
		local e = (not it.weapon) and it.entry and Entry(it.edition, it.entry)
		local art = e and e.kind == "npc" and CI and CI:Pic(e)
		if art then
			return { art, { CI.TileCoords(e.tile, 1, 1, false) } }
		end
		return { MUI.Icon(it), { 0.07, 0.93, 0.07, 0.93 } }
	end
	return { MUI.Icon(it) }
end

-- (1.15.1, his pictures of the Bourse, November 19, 15 h 05: « Je préfèrerai voir un bout de carte (genre une icon) au
-- lieu des pastilles ») A card: the window of its card as its icon, made square (its middle, as tall as it), the
-- backdrop of its album and its creature over it, as its card draws them in 2D (UI/Card.lua, Card:SetCard: its portrait
-- of the studio laid over the whole window; a participant of the Hardcup Saison 3, his picture; a creature the studio
-- did not take, its portrait by the game). The window of a card: 318 x 294 of its 366 x 512, on a card of 180 x 252
-- (UI/Card.lua: ART_L, ART_T, ART_R, ART_B); its backdrop, the middle of the picture of the studio (2 wide for 1 high).
local WIN_K = (180 * 318 / 366) / (252 * 294 / 512)
local SQ = (1 - 1 / WIN_K) / 2
local BACK_TC = { 0.25, 0.75, 0, 1 }

-- The window of the card of a thing, its square: { backdrop, coords } and { file, tc, clamp } or { display, tc } (its
-- creature); nil: not a card, or a card with nothing to show in it (its gem then, as before).
function MUI.CardWindow(it)
	local card = MUI.Card(it) or MUI.SouvCard(it)
	if not card then
		return nil
	end
	local s = card.series
	local back = { MEDIA .. ((s and s.studio) or "StudioElwynn"), BACK_TC }
	local art = card.art
	if art and art.fill and art.file then
		-- (as its card cuts it: as wide as its window, a little more of its top, where the face is)
		local v = 1 / WIN_K
		local top = (1 - v) * 0.35
		return back, { file = art.file, tc = { SQ, 1 - SQ, top, top + v } }
	end
	local d = tonumber(card.display) or 0
	local por = d > 0 and ns.Portraits and ns.Portraits[d]
	if por then
		local l, r = por[1], por[2]
		return back, { file = MEDIA .. "Portraits\\" .. d, tc = { l + (r - l) * SQ, r - (r - l) * SQ, por[3], por[4] }, clamp = true }
	end
	if d > 0 and SetPortraitTextureFromCreatureDisplayID then
		return back, { display = d, tc = { 0.08, 0.92, 0.08, 0.92 } }
	end
	return nil
end

-- The creature of a card over its icon: a texture of its own laid on the icon, shown, hidden, faded and greyed with it.
local function Figure(tex)
	local f = tex.curFig
	if f then
		return f
	end
	local layer, sub = tex:GetDrawLayer()
	f = tex:GetParent():CreateTexture(nil, layer or "ARTWORK", nil, math.min(7, (sub or 0) + 1))
	f:SetAllPoints(tex)
	f:Hide()
	tex.curFig = f
	hooksecurefunc(tex, "Show", function(self)
		CuratorOctoFull.SetShown(self.curFig, self.curFigOn == true)
	end)
	hooksecurefunc(tex, "Hide", function(self)
		self.curFig:Hide()
	end)
	hooksecurefunc(tex, "SetShown", function(self, on)
		CuratorOctoFull.SetShown(self.curFig, (on and self.curFigOn == true) and true or false)
	end)
	hooksecurefunc(tex, "SetAlpha", function(self, a)
		self.curFig:SetAlpha(a)
	end)
	hooksecurefunc(tex, "SetDesaturated", function(self, on)
		CuratorOctoFull.SetDesaturated(self.curFig, on)
	end)
	return f
end

-- Its icon on a texture (a card: the window of its card, its creature over it).
function MUI.SetIcon(tex, it)
	if not tex then
		return
	end
	local back, fig = MUI.CardWindow(it)
	ns.SetIcon(tex, back or MUI.IconSpec(it))
	if not (fig or tex.curFig) then
		return
	end
	local f = Figure(tex)
	local on = false
	if fig and fig.display then
		on = pcall(SetPortraitTextureFromCreatureDisplayID, f, fig.display) and true or false
	elseif fig then
		if fig.clamp then
			f:SetTexture(fig.file, "CLAMP", "CLAMP")
		else
			f:SetTexture(fig.file)
		end
		on = true
	end
	if on then
		f:SetTexCoord(fig.tc[1], fig.tc[2], fig.tc[3], fig.tc[4])
		f:SetAlpha(tex:GetAlpha())
		CuratorOctoFull.SetDesaturated(f, tex.IsDesaturated and tex:IsDesaturated() or false)
	end
	tex.curFigOn = on
	CuratorOctoFull.SetShown(f, on and tex:IsShown())
end

-- (1 November) The family and the number of a titanforged copy certified by a master of the mages, in its colour (nil:
-- not certified; case: a card of a case), Mages.lua.
function MUI.Family(it, case)
	local MG = ns.Mages
	if not (MG and it.pt and it.tc) then
		return nil
	end
	return MG.TagOf(it.pt, MG.Unpack(it.tc), case)
end

-- The finish of a thing, in words (nil: none to say).
function MUI.FinishText(it)
	if it.k == "c" and it.f ~= "n" then
		local card = MUI.Card(it)
		return card and C:FinishName(card, FIN[it.f]) or nil
	elseif it.k == "w" then
		-- (1.15.0: frosted by Jaina, its share, first)
		local CR = ns.CrateUI
		if CR and CR.FinishWords then
			return CR:FinishWords(CRATE_FIN[it.f], it.fz, false, " · ")
		end
		return it.f ~= "n" and (it.f == "T" and L["Titanforged"] or L["Thunderforged"]) or nil
	elseif it.k == "v" then
		-- (1.15.4: every card of the souvenirs, titanforged)
		return L["Titanforged"]
	end
	return nil
end

-- The badges of a thing, true to its story: what the addon tells of it (never written by the seller).
function MUI.Badges(it)
	local out = {}
	if it.k == "c" then
		local card = MUI.Card(it)
		-- (its grade only while its case is closed on it: a restoration opens it, its grade known at its next appraisal)
		if it.g > 0 and it.sl == true then
			out[CuratorOctoFull.Length(out) + 1] = string.format(L["Grade %s"], ns.Expertise.Text(it.g / 100))
		elseif it.g > 0 then
			out[CuratorOctoFull.Length(out) + 1] = L["Case opened"]
		end
		local f = it.f ~= "c" and MUI.FinishText(it)
		if f then
			out[CuratorOctoFull.Length(out) + 1] = f
		end
		-- (1.14.0: a titanforged copy, its pattern, Patterns.lua; 1 November, his word: told by the masters of the mages
		-- only, its family and its number once certified, Mages.lua)
		if it.pt then
			out[CuratorOctoFull.Length(out) + 1] = MUI.Family(it) or L["Not certified"]
		end
		if CuratorOctoFull.Length(it.r) > 0 then
			out[CuratorOctoFull.Length(out) + 1] = L["Restored"]
		end
		if it.f == "c" and not it.seal then
			out[CuratorOctoFull.Length(out) + 1] = string.format(L["Corrupted %d %%"], it.cor)
		end
		if it.seal then
			out[CuratorOctoFull.Length(out) + 1] = string.format(L["Reliquary %s"], ns.Masters.Roman(it.seal.rank))
		end
		local s = card and card.series
		if s and s.key == "hallow" then
			out[CuratorOctoFull.Length(out) + 1] = L["Hallow's End 2026"]
		elseif s and s.limited == "hardcup" then
			out[CuratorOctoFull.Length(out) + 1] = L["Hardcup Saison 3"]
		end
		if it.ow == "f" then
			out[CuratorOctoFull.Length(out) + 1] = L["Found on the creature"]
		end
		if MUI.LaunchWeek(it.ot) then
			out[CuratorOctoFull.Length(out) + 1] = L["Launch week"]
		end
	elseif it.k == "d" and it.cased then
		out[CuratorOctoFull.Length(out) + 1] = L["In its case"]
	elseif it.k == "w" then
		local f = MUI.FinishText(it)
		if f then
			out[CuratorOctoFull.Length(out) + 1] = f
		end
		-- (1.14.0: titanforged, its pattern; 1 November: its family and its number once certified, Mages.lua)
		if it.pt then
			out[CuratorOctoFull.Length(out) + 1] = MUI.Family(it, true) or L["Not certified"]
		end
		-- (31 October, his word: never its condition in words; it shows on the card, its wear)
		if it.ap then
			out[CuratorOctoFull.Length(out) + 1] = it.grade == 10 and L["Grade 10"] or string.format(L["Grade %d"], it.grade)
		end
	elseif it.k == "v" then
		-- (1.15.4: its grade, its live, titanforged as every card of the souvenirs: the first two shown where the room is
		-- short, MUI.Title)
		local SV = ns.Souvenirs
		if SV then
			out[CuratorOctoFull.Length(out) + 1] = SV.GradeName(it.g)
			out[CuratorOctoFull.Length(out) + 1] = string.format(L["The live of %s"], SV.DateText(it.d))
			out[CuratorOctoFull.Length(out) + 1] = L["Titanforged"]
			-- (November 24, 3 h 27: its family and its number, certified by a master of the mages; appraised, its grade)
			local fam = it.tc and MUI.Family({ pt = it.pt, tc = it.tc })
			if fam then
				out[CuratorOctoFull.Length(out) + 1] = fam
			end
			if it.ap then
				out[CuratorOctoFull.Length(out) + 1] = it.grade == 10 and L["Grade 10"] or string.format(L["Grade %d"], it.grade)
			end
		end
	elseif it.k == "u" then
		-- (1.15.4: the month of its live, its souvenirs of the album: its date in its name)
		local SV = ns.Souvenirs
		if SV then
			out[CuratorOctoFull.Length(out) + 1] = SV.MonthText(SV.Month(it.d))
		end
	end
	return out
end

-- (the week of the release of OctoWoW: from Wednesday 4 November 2026, 5:00 in Paris, seven days)
MUI.LAUNCH = 1793764800
function MUI.LaunchWeek(t)
	t = tonumber(t) or 0
	return t >= MUI.LAUNCH and t < MUI.LAUNCH + 7 * 86400
end

-- Its name with its badges, on one line (most: so many badges at most).
function MUI.Title(it, most)
	local b = MUI.Badges(it)
	if CuratorOctoFull.Length(b) == 0 then
		return MUI.Name(it)
	end
	if most and CuratorOctoFull.Length(b) > most then
		local keep = {}
		for i = 1, most do
			keep[i] = b[i]
		end
		b = keep
	end
	return MUI.Name(it) .. "  ·  " .. table.concat(b, " · ")
end

-- What a barter asks, in words.
function MUI.AskText(a)
	if not a then
		return "?"
	end
	if a.k == "c" then
		local card = ns.Cards["c" .. a.npc]
		local name = card and C:Name(card) or ("#" .. a.npc)
		local f = a.f ~= "n" and card and C:FinishName(card, FIN[a.f]) or nil
		local g = (a.min or 0) > 0 and string.format(L["grade %d or more"], a.min) or nil
		return name .. (f and (" (" .. f .. ")") or "") .. (g and (", " .. g) or "")
	elseif a.k == "b" or a.k == "d" then
		return MUI.Name({ k = a.k, series = a.series, cased = a.cased }) .. ((a.k == "d" and a.cased) and (" (" .. L["In its case"] .. ")") or "")
	elseif a.k == "p" then
		return MUI.Name({ k = "p", edition = a.edition })
	end
	return CaseName(a.edition)
end

-- The time left before an end ("2 d 4 h"; "-": none).
function MUI.Left(ends)
	ends = tonumber(ends)
	if not ends or ends <= 0 then
		return "-"
	end
	local left = ends - Now()
	if left <= 0 then
		return L["Ended"]
	end
	return ns.Duration(left)
end

-------------------------------------------------------------------------------
-- Little pieces of the game
-------------------------------------------------------------------------------
-- A box to type in (numeric: digits only), in a dark inset; hint: a grey word while it is empty; onChange(box, byUser)
-- at each change of its text.
local function EditBox(parent, w, numeric, max, hint, onChange)
	local box = S.Inset(parent)
	CuratorOctoFull.SetSize(box, w, 22)
	local eb = CreateFrame("EditBox", nil, box)
	eb:SetPoint("TOPLEFT", 6, -2)
	eb:SetPoint("BOTTOMRIGHT", -6, 2)
	CuratorOctoFull.SetAutoFocus(eb, false)
	eb:SetFontObject(GameFontHighlightSmall)
	eb:SetMaxLetters(max or (numeric and 9 or 40))
	if numeric and eb.SetNumeric then
		eb:SetNumeric(true)
	end
	box.eb = eb
	box.hint = S.Text(box, "GameFontDisableSmall", "LEFT")
	box.hint:SetPoint("LEFT", 8, 0)
	box.hint:SetPoint("RIGHT", -6, 0)
	CuratorOctoFull.SetWordWrap(box.hint, false)
	box.hint:SetText(hint or "")
	local function Paint()
		CuratorOctoFull.SetShown(box.hint, (eb:GetText() or "") == "" and not eb:HasFocus())
	end
	CuratorOctoFull.SetScript(eb, "OnTextChanged", function(_, user)
		Paint()
		if onChange then
			onChange(box, user)
		end
	end)
	CuratorOctoFull.SetScript(eb, "OnEditFocusGained", Paint)
	CuratorOctoFull.SetScript(eb, "OnEditFocusLost", Paint)
	CuratorOctoFull.SetScript(eb, "OnEscapePressed", function(self)
		self:ClearFocus()
	end)
	CuratorOctoFull.SetScript(eb, "OnEnterPressed", function(self)
		self:ClearFocus()
	end)
	function box:Get()
		return tonumber(self.eb:GetText() or "")
	end
	function box:Set(v)
		self.eb:SetText(v ~= nil and tostring(v) or "")
		Paint()
	end
	function box:Text()
		return self.eb:GetText() or ""
	end
	Paint()
	return box
end
MUI.EditBox = EditBox

-- (1.15.1, his words of November 19: « Rubis rouge, Rubis argenté et Rubis en Or », « c'est la même currency comme pour les
-- Po du jeu », the Bourse « à l'identique du HV ») A price in three boxes, as the auction house of the game takes its gold,
-- its silver and its copper (LargeMoneyInputFrameTemplate: its boxes LargeInputBoxTemplate, the art of the auction house,
-- the box of the gold the widest, the coin at the right of each, the numbers on the left, a zero written): the gold rubies,
-- the silver ones, the red ones, three digits each. small: smaller boxes (the filters). hint: said under the mouse.
-- box:Get(): the rubies (nil: the three empty), box:Set(v), box:SetEnabled(on); onChange(box, user) as an EditBox, once for
-- each Set; Tab goes to the next box, as at the auction house.
-- (1.15.2, his words of November 20, 21 h 43: « On va repartir sur les rubis de base »: one box again, the whole count of
-- the rubies in it, ten digits at most, its ruby at its right; the same box:Get, box:Set, box:SetEnabled.)
local DENOMS = { { "red", 1 } }
local function MoneyBox(parent, small, hint, onChange)
	local RB = ns.Rubies
	local high = small and 24 or 33
	local wGold, wPart, gap = small and 54 or 74, small and 46 or 58, small and 3 or 6
	local box = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(box, wGold + wPart * 2 + gap * 2, high)
	box.parts = {}
	local quiet = false
	local function Tip(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		if hint then
			GameTooltip:AddLine(hint, 1, 1, 1)
		end
		GameTooltip:AddLine(L["Rubies"], 1, 0.86, 0.6, true)
		GameTooltip:Show()
	end
	local x = 0
	for i, d in ipairs(DENOMS) do
		local i, d = i, d; local w = wGold + wPart * 2 + gap * 2
		local eb = CreateFrame("EditBox", nil, box)
		CuratorOctoFull.SetSize(eb, w, high)
		eb:SetPoint("LEFT", x, 0)
		x = x + w + gap
		CuratorOctoFull.SetAutoFocus(eb, false)
		if eb.SetNumeric then
			eb:SetNumeric(true)
		end
		eb:SetMaxLetters(10)
		S.SetFontObject(eb, rawget(_G, "PriceFont") and "PriceFont" or "GameFontHighlight")
		eb:SetTextInsets(10, 24, 0, small and 1 or 5)
		local l = eb:CreateTexture(nil, "BACKGROUND")
		local r = eb:CreateTexture(nil, "BACKGROUND")
		local m = eb:CreateTexture(nil, "BACKGROUND")
		local art = S.Atlas(l, "auctionhouse-ui-inputfield-left")
		S.Atlas(r, "auctionhouse-ui-inputfield-right")
		S.Atlas(m, "auctionhouse-ui-inputfield-middle")
		if not art then
			CuratorOctoFull.ColorTexture(l, 0.25, 0.22, 0.18, 1)
			CuratorOctoFull.ColorTexture(r, 0.25, 0.22, 0.18, 1)
			CuratorOctoFull.ColorTexture(m, 0.05, 0.05, 0.05, 0.9)
		end
		CuratorOctoFull.SetSize(l, 8, high)
		l:SetPoint("LEFT")
		CuratorOctoFull.SetSize(r, 8, high)
		r:SetPoint("RIGHT")
		m:SetPoint("TOPLEFT", l, "TOPRIGHT")
		m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
		eb.gem = eb:CreateTexture(nil, "ARTWORK")
		eb.gem:SetTexture((d[1] == "gold" and RB.GOLD_ICON) or (d[1] == "silver" and RB.SILVER_ICON) or RB.ICON)
		CuratorOctoFull.SetSize(eb.gem, small and 11 or 13, small and 11 or 13)
		eb.gem:SetPoint("RIGHT", -10, small and 0 or 2)
		eb.unit = d[2]
		eb.eb = eb
		function eb:Set(v)
			self:SetText(v ~= nil and tostring(v) or "")
		end
		function eb:Text()
			return self:GetText() or ""
		end
		CuratorOctoFull.SetScript(eb, "OnTextChanged", function(_, user)
			if onChange and not quiet then
				onChange(box, user)
			end
		end)
		CuratorOctoFull.SetScript(eb, "OnEscapePressed", function(self)
			self:ClearFocus()
		end)
		CuratorOctoFull.SetScript(eb, "OnEnterPressed", function(self)
			self:ClearFocus()
		end)
		CuratorOctoFull.SetScript(eb, "OnEditFocusGained", function(self)
			if self.HighlightText then
				self:HighlightText()
			end
		end)
		CuratorOctoFull.SetScript(eb, "OnEnter", Tip)
		CuratorOctoFull.SetScript(eb, "OnLeave", function()
			GameTooltip:Hide()
		end)
		box[d[1]] = eb
		box.parts[i] = eb
	end
	for i, eb in ipairs(box.parts) do
		local i, eb = i, eb; local n = CuratorOctoFull.Length(box.parts)
		local after, before = box.parts[CuratorOctoFull.Mod(i , n) + 1], box.parts[CuratorOctoFull.Mod((i - 2) , n) + 1]
		CuratorOctoFull.SetScript(eb, "OnTabPressed", function()
			local to = (IsShiftKeyDown and IsShiftKeyDown()) and before or after
			to:SetFocus()
		end)
	end
	function box:Get()
		local total, any = 0, false
		for _, eb in ipairs(self.parts) do
			local v = tonumber(eb:GetText() or "")
			if v then
				any = true
				total = total + v * eb.unit
			end
		end
		return any and total or nil
	end
	-- (as the auction house writes a price: the three written, zeros too; nil: the three empty)
	function box:Set(v)
		v = tonumber(v)
		quiet = true
		if not v then
			for _, eb in ipairs(self.parts) do
				eb:Set(nil)
			end
		else
			-- (each box its share, the highest first: one box, the whole count)
			local left = math.max(0, math.floor(v))
			for _, eb in ipairs(self.parts) do
				local n = math.floor(left / eb.unit)
				eb:Set(n)
				left = left - n * eb.unit
			end
		end
		quiet = false
		if onChange then
			onChange(self, false)
		end
	end
	function box:SetEnabled(on)
		for _, eb in ipairs(self.parts) do
			CuratorOctoFull.SetEnabled(eb, on and true or false)
			if not on then
				eb:ClearFocus()
			end
		end
		self:SetAlpha(on and 1 or 0.45)
	end
	function box:Text()
		local out = {}
		for _, eb in ipairs(self.parts) do
			out[CuratorOctoFull.Length(out) + 1] = eb:Text()
		end
		return table.concat(out, " ")
	end
	return box
end
MUI.MoneyBox = MoneyBox

local function Clock()
	return (GetTime and GetTime()) or 0
end

-- A button that spends: a first click arms it ("Confirm?"), a second one within ARM seconds does it.
local function ArmButton(parent, text, w, onDo)
	local b = S.Button(parent, text, w, 22)
	b.text0 = text
	CuratorOctoFull.SetScript(b, "OnClick", function(self)
		if self.armed and Clock() - self.armed <= ARM then
			self.armed = nil
			self:SetText(self.text0)
			onDo(self)
			return
		end
		self.armed = Clock()
		self:SetText(L["Confirm?"])
		ns.Play(ns.SND.tick)
		if CuratorOctoFull.Timer and CuratorOctoFull.Timer.After then
			CuratorOctoFull.Timer.After(ARM + 0.05, function()
				if self.armed and Clock() - self.armed >= ARM then
					self.armed = nil
					self:SetText(self.text0)
				end
			end)
		end
	end)
	function b:SetLabel(t)
		self.text0 = t
		if not self.armed then
			self:SetText(t)
		end
	end
	function b:Disarm()
		self.armed = nil
		self:SetText(self.text0)
	end
	return b
end
MUI.ArmButton = ArmButton

-- A text on its line, smaller when it is long (the client cuts what is still too long).
local function Fit(fs, text, size)
	S.Fit(fs, text or "", fs:GetWidth() - 2, size or 10, 8)
end

-- A row of a list: its icon, its name, its columns (cols: { width, justify } after the name).
local function Row(parent, nameW, cols)
	local r = S.ListButton(parent)
	r:SetHeight(ROW_H - 1)
	r.icon = r:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(r.icon, ROW_H - 5, ROW_H - 5)
	r.icon:SetPoint("LEFT", 3, 0)
	r.name = S.Text(r, "GameFontNormalSmall", "LEFT")
	r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
	r.name:SetWidth(nameW)
	CuratorOctoFull.SetWordWrap(r.name, false)
	r.cols = {}
	local x = 3 + (ROW_H - 5) + 6 + nameW + 6
	for i, c in ipairs(cols) do
		local fs = S.Text(r, "GameFontHighlightSmall", c[2] or "RIGHT")
		fs:SetPoint("LEFT", x, 0)
		fs:SetWidth(c[1])
		CuratorOctoFull.SetWordWrap(fs, false)
		r.cols[i] = fs
		x = x + c[1] + 6
	end
	r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	return r
end

-- A tab of the pages of the Bourse, at the top of its panel.
-- A button whose words are its own (smaller when long), out of reach of the fonts of its states: b:Words(text, colour).
local function OwnWords(b, left, right, justify)
	b:SetText("")
	b.words = S.Text(b, "GameFontNormal", justify or "CENTER")
	b.words:SetPoint("LEFT", left or 6, 0)
	b.words:SetPoint("RIGHT", right or -6, 0)
	CuratorOctoFull.SetWordWrap(b.words, false)
	function b:Words(text, c)
		self.text0 = text
		S.Fit(self.words, text or "", self.words:GetWidth() - 4, 12, 8)
		c = c or (self:IsEnabled() and GOLD or { 0.5, 0.5, 0.5 })
		self.words:SetTextColor(c[1], c[2], c[3])
	end
	return b
end

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 12 h 39: « Pour l'HV (la bourse) je veux que ça ressemble à l'identique du HV qu'on
-- connait avec les différentes genre », three pictures of the auction house of the game; 12 h 45, of the things alike
-- grouped, a click on one its listings one by one: « Fait pareil ») The pieces of the auction house of the game, as its
-- client draws them (Blizzard_AuctionHouseUI and its pieces of Classic: their sizes, their art, their words)
-------------------------------------------------------------------------------
local AH_ROW = 20 -- (a line of its tables, AuctionHouseItemListLineTemplate)

-- A word of the auction house of the game, in the language of the client (AUCTION_HOUSE_BUY_TAB...); ours where it has none.
-- (1.15.1, his picture of November 19, 14 h 51: a client in French, Curator in English in its options) The words of the game
-- only while Curator speaks the language of the game; else its own words, in the language chosen in its options, so that
-- a page never mixes two languages.
local function GW(global, key)
	local v = rawget(_G, global)
	if type(v) == "string" and v ~= "" and not string.find(v, "%", 1, true) and ns.locale == GetLocale() then
		return v
	end
	return L[key]
end
MUI.GW = GW

-- A text of its tables: the numbers of the game (Number14FontWhite), else its white font.
local function NumText(parent, justify, layer)
	local fs = S.Text(parent, rawget(_G, "Number14FontWhite") and "Number14FontWhite" or "GameFontHighlight", justify or "LEFT", layer)
	CuratorOctoFull.SetWordWrap(fs, false)
	return fs
end

-- An inset of the auction house (AuctionHouseBackgroundTemplate; Classic: its ground as big as the client draws it, at its
-- top left): the edge of the insets of the game; ground: an atlas of the auction house, or a file.
local function AHInset(parent, ground, gw, gh, gx, gy)
	local f = CreateFrame("Frame", nil, parent)
	f.ground = f:CreateTexture(nil, "BACKGROUND")
	if string.find(ground, "\\", 1, true) then
		f.ground:SetTexture(ground)
	elseif not S.Atlas(f.ground, ground) then
		CuratorOctoFull.ColorTexture(f.ground, 0.07, 0.06, 0.05, 1)
	end
	f.ground:SetPoint("TOPLEFT", gx or 3, gy or -3)
	CuratorOctoFull.SetSize(f.ground, gw, gh)
	f.edge = S.Inset(f)
	f.edge:SetAllPoints()
	if f.edge.Bg then
		f.edge.Bg:Hide()
	elseif f.edge.SetBackdropColor then
		f.edge:SetBackdropColor(0, 0, 0, 0)
	end
	return f
end
MUI.AHInset = AHInset

-- A list that scrolls (its lines drawn again): the wheel of the mouse, a bar of the game on its right (its arrows, its knob:
-- the scroll bar of Classic). sc:Set(count, shown): how many, how many lines at once; sc.offset, sc.onScroll().
local function Scroller(parent, onScroll)
	local sc = CreateFrame("Slider", nil, parent)
	sc:SetWidth(16)
	sc:SetOrientation("VERTICAL")
	sc:SetThumbTexture("Interface\\Buttons\\UI-ScrollBar-Knob")
	local thumb = sc.GetThumbTexture and sc:GetThumbTexture()
	if thumb then
		CuratorOctoFull.SetSize(thumb, 18, 24)
		thumb:SetTexCoord(0.20, 0.80, 0.125, 0.875)
	end
	sc:SetMinMaxValues(0, 0)
	sc:SetValueStep(1)
	if sc.SetObeyStepOnDrag then
		sc:SetObeyStepOnDrag(true)
	end
	sc:SetValue(0)
	sc.offset = 0
	local function Arrow(dir)
		local b = CreateFrame("Button", nil, sc)
		CuratorOctoFull.SetSize(b, 18, 16)
		local which = dir < 0 and "Up" or "Down"
		for state, fn in pairs({ Up = "SetNormalTexture", Down = "SetPushedTexture", Disabled = "SetDisabledTexture" }) do
			b[fn](b, "Interface\\Buttons\\UI-ScrollBar-Scroll" .. which .. "Button-" .. state)
			local t = b["Get" .. string.sub(fn, 4)] and b["Get" .. string.sub(fn, 4)](b)
			if t then
				t:SetTexCoord(0.20, 0.80, 0.25, 0.75)
			end
		end
		b:SetHighlightTexture("Interface\\Buttons\\UI-ScrollBar-Scroll" .. which .. "Button-Highlight", "ADD")
		local hl = b:GetHighlightTexture()
		if hl then
			hl:SetTexCoord(0.20, 0.80, 0.25, 0.75)
		end
		CuratorOctoFull.SetScript(b, "OnClick", function()
			sc:SetValue(sc:GetValue() + dir)
			ns.Play(ns.SND.click)
		end)
		return b
	end
	sc.up = Arrow(-1)
	sc.up:SetPoint("BOTTOM", sc, "TOP", 0, 0)
	sc.down = Arrow(1)
	sc.down:SetPoint("TOP", sc, "BOTTOM", 0, 0)
	CuratorOctoFull.SetScript(sc, "OnValueChanged", function(self, v)
		v = math.floor((tonumber(v) or 0) + 0.5)
		if v ~= self.offset then
			self.offset = v
			if onScroll then
				onScroll(v)
			end
		end
		local lo, hi = self:GetMinMaxValues()
		CuratorOctoFull.SetEnabled(self.up, v > lo)
		CuratorOctoFull.SetEnabled(self.down, v < hi)
	end)
	function sc:Set(count, shown)
		local most = math.max(0, (count or 0) - (shown or 0))
		self:SetMinMaxValues(0, most)
		if self.offset > most then
			self.offset = most
		end
		self:SetValue(self.offset)
		CuratorOctoFull.SetEnabled(self.up, self.offset > 0)
		CuratorOctoFull.SetEnabled(self.down, self.offset < most)
		local thumb2 = self.GetThumbTexture and self:GetThumbTexture()
		if thumb2 then
			CuratorOctoFull.SetShown(thumb2, most > 0)
		end
	end
	-- (the wheel of the mouse over what it scrolls)
	function sc:Wheel(frame)
		frame:EnableMouseWheel(true)
		CuratorOctoFull.SetScript(frame, "OnMouseWheel", function(_, delta)
			sc:SetValue(sc:GetValue() - delta * 2)
		end)
	end
	sc:Set(0, 0)
	return sc
end
MUI.Scroller = Scroller

-- A button of the categories (AuctionCategoryButtonTemplate; Classic: AuctionHouseFilterButton_SetUp), its three levels: a
-- category, a subcategory, a subcategory of it.
local function CategoryButton(parent)
	local b = CreateFrame("Button", nil, parent)
	CuratorOctoFull.SetSize(b, 132, 21)
	b.lines = b:CreateTexture(nil, "BACKGROUND")
	S.Atlas(b.lines, "auctionhouse-nav-button-tertiary-filterline")
	CuratorOctoFull.SetSize(b.lines, 5, 11)
	b.lines:SetPoint("LEFT", 18, 3)
	b.normal = b:CreateTexture(nil, "BACKGROUND", nil, 1)
	b.normal:SetTexture("Interface\\AuctionFrame\\UI-AuctionFrame-FilterBg")
	b.normal:SetTexCoord(0, 0.53125, 0, 0.625)
	b.hl = b:CreateTexture(nil, "BORDER")
	b.hl:SetTexture("Interface\\PaperDollInfoFrame\\UI-Character-Tab-Highlight")
	b.hl:SetBlendMode("ADD")
	b.hl:Hide()
	b.sel = b:CreateTexture(nil, "ARTWORK")
	b.sel:SetBlendMode("ADD")
	b.sel:Hide()
	b.text = S.Text(b, "GameFontNormalSmall", "LEFT")
	CuratorOctoFull.SetWordWrap(b.text, false)
	CuratorOctoFull.SetScript(b, "OnEnter", function(self)
		self.hl:Show()
		S.SetFontObject(self.text, "GameFontHighlightSmall")
		if self.text.IsTruncated and self.text:IsTruncated() then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(self.text:GetText() or "", 1, 1, 1)
			GameTooltip:Show()
		end
	end)
	CuratorOctoFull.SetScript(b, "OnLeave", function(self)
		self.hl:Hide()
		S.SetFontObject(self.text, self.font or "GameFontNormalSmall")
		GameTooltip:Hide()
	end)
	function b:SetUp(level, name, selected)
		self.level = level
		self.normal:ClearAllPoints()
		self.sel:ClearAllPoints()
		self.hl:ClearAllPoints()
		self.text:ClearAllPoints()
		if level == 1 then
			self.font = "GameFontNormalSmall"
			CuratorOctoFull.SetSize(self.normal, 136, 20)
			self.normal:SetPoint("TOPLEFT", -2, 0)
			self.normal:SetAlpha(1)
			S.Atlas(self.sel, "auctionhouse-nav-button-select")
			CuratorOctoFull.SetSize(self.sel, 134, 20)
			self.sel:SetPoint("LEFT")
			CuratorOctoFull.SetSize(self.hl, 132, 21)
			self.hl:SetPoint("LEFT")
			self.text:SetPoint("LEFT", 8, 0)
			self.lines:Hide()
		elseif level == 2 then
			self.font = "GameFontHighlightSmall"
			CuratorOctoFull.SetSize(self.normal, 128, 20)
			self.normal:SetPoint("TOPLEFT", 6, 0)
			self.normal:SetAlpha(1)
			S.Atlas(self.sel, "auctionhouse-nav-button-secondary-select")
			CuratorOctoFull.SetSize(self.sel, 128, 20)
			self.sel:SetPoint("TOPLEFT", 6, 0)
			CuratorOctoFull.SetSize(self.hl, 122, 21)
			self.hl:SetPoint("TOPLEFT", 10, 0)
			self.text:SetPoint("LEFT", 18, 0)
			self.lines:Hide()
		else
			self.font = "GameFontHighlightSmall"
			CuratorOctoFull.SetSize(self.normal, 128, 20)
			self.normal:SetPoint("TOPLEFT", 14, 0)
			self.normal:SetAlpha(0)
			S.Atlas(self.sel, "auctionhouse-ui-row-select")
			CuratorOctoFull.SetSize(self.sel, 116, 18)
			self.sel:SetPoint("TOPRIGHT", 0, -2)
			CuratorOctoFull.SetSize(self.hl, 116, 18)
			self.hl:SetPoint("TOPRIGHT", 0, -2)
			self.text:SetPoint("LEFT", 26, 0)
			self.lines:Show()
		end
		self.text:SetPoint("RIGHT", -4, 0)
		S.SetFontObject(self.text, self.font)
		self.text:SetText(name or "")
		CuratorOctoFull.SetShown(self.sel, selected and true or false)
	end
	return b
end

-- A head of a column (ColumnDisplayButtonShortTemplate: the column tabs of the game; its arrow, auctionhouse-ui-sortarrow,
-- on the one the list is sorted by).
local function ColumnHead(parent, text)
	local h = CreateFrame("Button", nil, parent)
	h:SetHeight(19)
	h.left = h:CreateTexture(nil, "BACKGROUND")
	h.left:SetTexture("Interface\\FriendsFrame\\WhoFrame-ColumnTabs")
	h.left:SetTexCoord(0, 0.078125, 0, 0.59375)
	CuratorOctoFull.SetSize(h.left, 5, 19)
	h.left:SetPoint("TOPLEFT")
	h.right = h:CreateTexture(nil, "BACKGROUND")
	h.right:SetTexture("Interface\\FriendsFrame\\WhoFrame-ColumnTabs")
	h.right:SetTexCoord(0.90625, 0.96875, 0, 0.59375)
	CuratorOctoFull.SetSize(h.right, 4, 19)
	h.right:SetPoint("BOTTOMRIGHT")
	h.middle = h:CreateTexture(nil, "BACKGROUND")
	h.middle:SetTexture("Interface\\FriendsFrame\\WhoFrame-ColumnTabs")
	h.middle:SetTexCoord(0.078125, 0.90625, 0, 0.59375)
	h.middle:SetPoint("TOPLEFT", h.left, "TOPRIGHT")
	h.middle:SetPoint("BOTTOMRIGHT", h.right, "BOTTOMLEFT")
	h.text = S.Text(h, "GameFontHighlightSmall", "LEFT")
	h.text:SetPoint("LEFT", 8, 0)
	CuratorOctoFull.SetWordWrap(h.text, false)
	h.text:SetText(text or "")
	h.arrow = h:CreateTexture(nil, "OVERLAY")
	S.Atlas(h.arrow, "auctionhouse-ui-sortarrow")
	CuratorOctoFull.SetSize(h.arrow, 9, 9)
	h.arrow:SetPoint("LEFT", h.text, "RIGHT", 3, 0)
	h.arrow:Hide()
	h:SetHighlightTexture("Interface\\PaperDollInfoFrame\\UI-Character-Tab-Highlight", "ADD")
	local hl = h:GetHighlightTexture()
	if hl then
		hl:ClearAllPoints()
		hl:SetPoint("TOPLEFT", 0, 0)
		hl:SetPoint("BOTTOMRIGHT", 4, -2)
	end
	-- (the arrow: up for the least first, down for the most first)
	function h:SetArrow(on, up)
		CuratorOctoFull.SetShown(self.arrow, on and true or false)
		if up then
			self.arrow:SetTexCoord(0, 1, 1, 0)
		else
			self.arrow:SetTexCoord(0, 1, 0, 1)
		end
	end
	return h
end

-- A table of the auction house (AuctionHouseItemListTemplate): its inset and its ground (the marble of Classic below its
-- heads), its heads (a click on a head that has a key sorts by it: onSort(key)), its lines (AuctionHouseItemListLineTemplate:
-- 20 high, the stripes, the light under the mouse, the light of the line chosen), its scroll bar. cols: { key, text, width
-- (nil: what is left), justify, icon (a cell of a thing: its icon, its border, its name) }. t:SetList(list, paint) shows a
-- list, paint(line, x, i) fills a line; line.cells[i] (line.cells[i].icon, .border for a thing).
local function Table(parent, w, h, cols, o)
	o = o or {}
	local t = AHInset(parent, o.ground or "Interface\\FrameGeneral\\UI-Background-Marble", o.gw or (w - 28), o.gh or (h - 23), 2, -21)
	CuratorOctoFull.SetSize(t, w, h)
	t.cols = cols
	t.list = {}
	local inner = w - 4 - 26
	local fixed, fill = 0, 0
	for _, c in ipairs(cols) do
		if c.width then
			fixed = fixed + c.width
		else
			fill = fill + 1
		end
	end
	t.heads = {}
	local x = 4
	for i, c in ipairs(cols) do
		local i, c = i, c; local cw = c.width or math.floor((inner - fixed) / math.max(1, fill))
		c.x, c.w = x - 4, cw
		local hd = ColumnHead(t, c.text)
		hd:SetWidth(cw + 2)
		hd:SetPoint("TOPLEFT", x, -1)
		hd.key = c.key
		if c.key and o.onSort then
			CuratorOctoFull.SetScript(hd, "OnClick", function()
				ns.Play(ns.SND.click)
				o.onSort(c.key)
			end)
		else
			hd:EnableMouse(false)
		end
		t.heads[i] = hd
		x = x + cw
	end
	t.nLines = math.max(1, math.floor((h - 26 - 3) / AH_ROW))
	t.lines = {}
	for i = 1, t.nLines do
		local i = i; local ln = CreateFrame("Button", nil, t)
		ln:SetHeight(AH_ROW)
		ln:SetPoint("TOPLEFT", 4, -26 - (i - 1) * AH_ROW)
		ln:SetWidth(inner)
		ln:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		ln.stripe = ln:CreateTexture(nil, "BACKGROUND")
		ln.stripe:SetAllPoints()
		S.Atlas(ln.stripe, (CuratorOctoFull.Mod(i , 2) == 1) and "auctionhouse-rowstripe-1" or "auctionhouse-rowstripe-2")
		CuratorOctoFull.SetShown(ln.stripe, not o.noStripes)
		ln.selTex = ln:CreateTexture(nil, "OVERLAY")
		ln.selTex:SetAllPoints()
		S.Atlas(ln.selTex, "auctionhouse-ui-row-select")
		ln.selTex:SetBlendMode("ADD")
		ln.selTex:Hide()
		ln.hlTex = ln:CreateTexture(nil, "OVERLAY", nil, 1)
		ln.hlTex:SetAllPoints()
		S.Atlas(ln.hlTex, "auctionhouse-ui-row-highlight")
		ln.hlTex:SetBlendMode("ADD")
		ln.hlTex:Hide()
		ln.cells = {}
		for ci, c in ipairs(cols) do
			local cell
			local pad = c.pad or 6
			if c.icon then
				cell = NumText(ln, "LEFT")
				cell.icon = ln:CreateTexture(nil, "ARTWORK")
				CuratorOctoFull.SetSize(cell.icon, 14, 14)
				cell.icon:SetPoint("LEFT", ln, "LEFT", c.x + pad, 0)
				-- (over the creature of a card, laid on its icon: MUI.SetIcon)
				cell.border = ln:CreateTexture(nil, "ARTWORK", nil, 2)
				S.Atlas(cell.border, "auctionhouse-itemicon-small-border")
				CuratorOctoFull.SetSize(cell.border, 16, 16)
				cell.border:SetPoint("CENTER", cell.icon, "CENTER")
				cell:SetPoint("LEFT", cell.icon, "RIGHT", 4, -1)
				cell:SetWidth(math.max(10, c.w - pad - 14 - 4 - 4))
			else
				cell = NumText(ln, c.justify or "LEFT")
				cell:SetPoint("LEFT", ln, "LEFT", c.x + pad, 0)
				cell:SetWidth(math.max(10, c.w - pad * 2))
			end
			ln.cells[ci] = cell
		end
		CuratorOctoFull.SetScript(ln, "OnEnter", function(self)
			self.hlTex:Show()
			if o.onEnter and self.x then
				o.onEnter(self, self.x)
			end
		end)
		CuratorOctoFull.SetScript(ln, "OnLeave", function(self)
			self.hlTex:Hide()
			GameTooltip:Hide()
		end)
		CuratorOctoFull.SetScript(ln, "OnClick", function(self, button)
			if o.onClick and self.x then
				o.onClick(self.x, button, self)
			end
		end)
		function ln:SetSelected(on)
			CuratorOctoFull.SetShown(self.selTex, on and true or false)
		end
		t.lines[i] = ln
	end
	t.empty = S.Text(t, "GameFontNormal", "CENTER")
	t.empty:SetPoint("TOP", t, "TOP", 0, -26 - 45)
	t.empty:SetPoint("LEFT", 45, 0)
	t.empty:SetPoint("RIGHT", -67, 0)
	CuratorOctoFull.SetWordWrap(t.empty, true)
	t.scroll = Scroller(t, function()
		if t.paint then
			t:Draw()
		end
	end)
	t.scroll:SetPoint("TOPRIGHT", -6, -26 - 16)
	t.scroll:SetPoint("BOTTOMRIGHT", -6, 3 + 16)
	t.scroll:Wheel(t)
	function t:Draw()
		local first = self.scroll.offset or 0
		for i, ln in ipairs(self.lines) do
			local xi = self.list[first + i]
			ln.x = xi
			if xi then
				ln:Show()
				self.paint(ln, xi, first + i)
			else
				ln:Hide()
			end
		end
	end
	function t:SetList(list, paint, emptyText)
		self.list = list or {}
		self.paint = paint
		self.scroll:Set(CuratorOctoFull.Length(self.list), self.nLines)
		self:Draw()
		CuratorOctoFull.SetShown(self.empty, CuratorOctoFull.Length(self.list) == 0 and emptyText ~= nil)
		self.empty:SetText(emptyText or "")
	end
	function t:SortArrows(key, up)
		for _, hd in ipairs(self.heads) do
			hd:SetArrow(hd.key ~= nil and hd.key == key, up)
		end
	end
	-- (a line shown again, the list scrolled to it)
	function t:ShowIndex(i)
		local first = self.scroll.offset or 0
		if i <= first then
			self.scroll:SetValue(i - 1)
		elseif i > first + self.nLines then
			self.scroll:SetValue(i - self.nLines)
		end
	end
	return t
end
MUI.Table = Table

-- A square button of the game with an icon (SquareIconButtonTemplate: the favorites of the auction house, its refresh).
local function SquareButton(parent, size)
	local b = CreateFrame("Button", nil, parent)
	CuratorOctoFull.SetSize(b, size or 32, size or 32)
	b:SetNormalTexture("Interface\\Buttons\\UI-SquareButton-Up")
	b:SetPushedTexture("Interface\\Buttons\\UI-SquareButton-Down")
	b:SetDisabledTexture("Interface\\Buttons\\UI-SquareButton-Disabled")
	b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
	b.Icon = b:CreateTexture(nil, "OVERLAY")
	CuratorOctoFull.SetSize(b.Icon, 16, 16)
	b.Icon:SetPoint("CENTER", -1, 0)
	CuratorOctoFull.SetScript(b, "OnMouseDown", function(self)
		if self:IsEnabled() then
			self.Icon:SetPoint("CENTER", -2, -1)
		end
	end)
	CuratorOctoFull.SetScript(b, "OnMouseUp", function(self)
		self.Icon:SetPoint("CENTER", -1, 0)
	end)
	return b
end

-- The thin edge of gold of the game around a purse (ThinGoldEdgeTemplate).
local function GoldEdge(parent)
	local e = S.Make("Frame", nil, parent, "ThinGoldEdgeTemplate")
	if e then
		return e
	end
	e = CreateFrame("Frame", nil, parent)
	local l = e:CreateTexture(nil, "BACKGROUND")
	l:SetTexture("Interface\\Common\\Moneyframe")
	l:SetTexCoord(0.953125, 0.9921875, 0, 0.296875)
	l:SetWidth(7)
	l:SetPoint("TOPLEFT")
	l:SetPoint("BOTTOMLEFT")
	local r = e:CreateTexture(nil, "BACKGROUND")
	r:SetTexture("Interface\\Common\\Moneyframe")
	r:SetTexCoord(0, 0.0546875, 0, 0.296875)
	r:SetWidth(7)
	r:SetPoint("TOPRIGHT")
	r:SetPoint("BOTTOMRIGHT")
	local m = e:CreateTexture(nil, "BACKGROUND")
	m:SetTexture("Interface\\Common\\Moneyframe")
	m:SetTexCoord(0, 0.9921875, 0.3125, 0.609375)
	m:SetPoint("TOPLEFT", l, "TOPRIGHT")
	m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
	return e
end

-- A tab at the foot of the window (CharacterFrameTabButtonTemplate, the tabs of the auction house: AuctionHouseFrameTabTemplate);
-- the art of the game drawn where the client has no such tab. t:SetSelected(on), t:SetLabel(text).
local function BottomTab(parent, name, text)
	local t = S.Make("Button", name, parent, "CharacterFrameTabButtonTemplate")
	if t then
		t.native = true
		t:SetText(text)
		function t:SetLabel(s)
			self:SetText(s)
			if PanelTemplates_TabResize then
				pcall(PanelTemplates_TabResize, self, 0)
			end
		end
		function t:SetSelected(on)
			if on and PanelTemplates_SelectTab then
				pcall(PanelTemplates_SelectTab, self)
			elseif PanelTemplates_DeselectTab then
				pcall(PanelTemplates_DeselectTab, self)
			end
		end
		return t
	end
	return MUI.DrawnTab(parent, name, text, false)
end

-- (a tab drawn with the art of the game: its inactive and active pieces; top: turned over, for the top of a page)
function MUI.DrawnTab(parent, name, text, top)
	local t = CreateFrame("Button", name, parent)
	t:SetHeight(32)
	local y0, y1 = 0, 1
	if top then
		y0, y1 = 1, 0
	end
	local function Pieces(file, y)
		local l = t:CreateTexture(nil, "BACKGROUND")
		l:SetTexture(file)
		l:SetTexCoord(0, 0.15625, y0, y1)
		CuratorOctoFull.SetSize(l, 20, 32)
		l:SetPoint("TOPLEFT", 0, y)
		local r = t:CreateTexture(nil, "BACKGROUND")
		r:SetTexture(file)
		r:SetTexCoord(0.84375, 1, y0, y1)
		CuratorOctoFull.SetSize(r, 20, 32)
		r:SetPoint("TOPRIGHT", 0, y)
		local m = t:CreateTexture(nil, "BACKGROUND")
		m:SetTexture(file)
		m:SetTexCoord(0.15625, 0.84375, y0, y1)
		m:SetPoint("TOPLEFT", l, "TOPRIGHT")
		m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
		return { l, m, r }
	end
	t.off = Pieces("Interface\\PaperDollInfoFrame\\UI-Character-InActiveTab", 0)
	t.on = Pieces("Interface\\PaperDollInfoFrame\\UI-Character-ActiveTab", top and -4 or 4)
	t.text = S.Text(t, "GameFontNormalSmall", "CENTER")
	t.text:SetPoint("CENTER", 0, 2)
	t:SetHighlightTexture("Interface\\PaperDollInfoFrame\\UI-Character-Tab-Highlight", "ADD")
	local hl = t:GetHighlightTexture()
	if hl then
		hl:ClearAllPoints()
		hl:SetPoint("LEFT", 10, -4)
		hl:SetPoint("RIGHT", -10, -4)
	end
	function t:SetLabel(s)
		self.text:SetText(s)
		self:SetWidth(math.max(36, math.min(88, S.Width(self.text, 60))) + 40)
	end
	function t:SetSelected(on)
		for _, p in ipairs(self.off) do
			CuratorOctoFull.SetShown(p, not on)
		end
		for _, p in ipairs(self.on) do
			CuratorOctoFull.SetShown(p, on and true or false)
		end
		S.SetFontObject(self.text, on and "GameFontHighlightSmall" or "GameFontNormalSmall")
		self.text:ClearAllPoints()
		if top then
			self.text:SetPoint("CENTER", 0, on and 3 or -2)
		else
			self.text:SetPoint("CENTER", 0, on and -3 or 2)
		end
	end
	t:SetLabel(text)
	t:SetSelected(false)
	return t
end

-- A tab at the top of a page (PanelTopTabButtonTemplate: the tabs Auctions and Bids of the auction house).
local function TopTab(parent, name, text)
	local t = S.Make("Button", name, parent, "PanelTopTabButtonTemplate")
	if t then
		t.native = true
		t:SetText(text)
		function t:SetLabel(s)
			self:SetText(s)
			if PanelTemplates_TabResize then
				pcall(PanelTemplates_TabResize, self, 0)
			end
		end
		function t:SetSelected(on)
			if on and PanelTemplates_SelectTab then
				pcall(PanelTemplates_SelectTab, self)
			elseif PanelTemplates_DeselectTab then
				pcall(PanelTemplates_DeselectTab, self)
			end
		end
		t:SetLabel(text)
		return t
	end
	return MUI.DrawnTab(parent, name, text, true)
end

-- The box of a search of the game (SearchBoxTemplate: its glass, its words in grey while it is empty, its cross), b:Text(),
-- b:Set(text); b.eb: itself.
local function SearchBox(parent, w, onChange)
	local b = S.Make("EditBox", nil, parent, "SearchBoxTemplate")
	if not b then
		b = S.Make("EditBox", nil, parent, "InputBoxTemplate") or CreateFrame("EditBox", nil, parent)
		CuratorOctoFull.SetAutoFocus(b, false)
		b:SetFontObject(GameFontHighlightSmall)
		b:SetTextInsets(16, 20, 0, 0)
		b.searchIcon = b:CreateTexture(nil, "OVERLAY")
		S.Atlas(b.searchIcon, "common-search-magnifyingglass")
		CuratorOctoFull.SetSize(b.searchIcon, 10, 10)
		b.searchIcon:SetPoint("LEFT", 1, -1)
		b.Instructions = S.Text(b, "GameFontDisableSmall", "LEFT")
		b.Instructions:SetPoint("TOPLEFT", 16, 0)
		b.Instructions:SetPoint("BOTTOMRIGHT", -20, 0)
		b.Instructions:SetTextColor(0.35, 0.35, 0.35)
		b.Instructions:SetText(rawget(_G, "SEARCH") or L["Search"])
		CuratorOctoFull.SetScript(b, "OnEscapePressed", function(self)
			self:ClearFocus()
		end)
		CuratorOctoFull.SetScript(b, "OnEnterPressed", function(self)
			self:ClearFocus()
		end)
	end
	CuratorOctoFull.SetSize(b, w, 22)
	b:SetMaxLetters(40)
	b.eb = b
	CuratorOctoFull.HookScript(b, "OnTextChanged", function(self, user)
		if self.Instructions then
			CuratorOctoFull.SetShown(self.Instructions, (self:GetText() or "") == "")
		end
		if onChange then
			onChange(self, user)
		end
	end)
	function b:Text()
		return self:GetText() or ""
	end
	function b:Set(v)
		self:SetText(v or "")
	end
	return b
end

-- A window of the auction house that asks before it is done (AuctionHouseBuyDialogTemplate: its dark edge, what it is, its
-- price, its two buttons), over the window, the rest of it darkened. d:Ask(text, price, yes, onYes, no).
local function AHDialog(f)
	local over = CreateFrame("Button", nil, f)
	over:SetPoint("TOPLEFT", 0, -22)
	over:SetPoint("BOTTOMRIGHT")
	over:SetFrameLevel(f:GetFrameLevel() + 60)
	over.shade = over:CreateTexture(nil, "BACKGROUND")
	over.shade:SetAllPoints()
	CuratorOctoFull.ColorTexture(over.shade, 0, 0, 0, 0.4)
	over:Hide()
	local d = CreateFrame("Frame", nil, over, (not S.Has("DialogBorderDarkTemplate")) and "BackdropTemplate" or nil)
	CuratorOctoFull.SetSize(d, 420, 104)
	d:SetPoint("CENTER", f, "CENTER", 0, 50)
	d:SetFrameLevel(over:GetFrameLevel() + 2)
	local border = S.Make("Frame", nil, d, "DialogBorderDarkTemplate")
	if border then
		border:SetAllPoints()
	elseif d.SetBackdrop then
		d:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			tile = true, tileSize = 32, edgeSize = 32,
			insets = { left = 11, right = 12, top = 12, bottom = 11 },
		})
	end
	d.text = S.Text(d, rawget(_G, "Number15FontWhite") and "Number15FontWhite" or "GameFontHighlight", "CENTER")
	d.text:SetPoint("TOP", 0, -20)
	d.text:SetWidth(380)
	CuratorOctoFull.SetWordWrap(d.text, true)
	d.price = NumText(d, "CENTER")
	d.price:SetPoint("TOP", d.text, "BOTTOM", 0, -6)
	d.yes = S.Button(d, "", 120, 22)
	d.yes:SetPoint("BOTTOM", -64, 18)
	d.no = S.Button(d, rawget(_G, "CANCEL") or L["Cancel"], 120, 22)
	d.no:SetPoint("BOTTOM", 64, 18)
	CuratorOctoFull.SetScript(d.no, "OnClick", function()
		ns.Play(ns.SND.click)
		over:Hide()
	end)
	CuratorOctoFull.SetScript(over, "OnClick", function()
		over:Hide()
	end)
	CuratorOctoFull.SetScript(d.yes, "OnClick", function()
		over:Hide()
		if d.onYes then
			d.onYes()
		end
	end)
	over.d = d
	function over:Ask(text, price, yes, onYes, no)
		d.text:SetText(text or "")
		d.price:SetText(price or "")
		CuratorOctoFull.SetShown(d.price, price ~= nil)
		d.yes:SetText(yes or L["Buy"])
		d.no:SetText(no or rawget(_G, "CANCEL") or L["Cancel"])
		d.onYes = onYes
		d:SetHeight(price and 104 or 88)
		ns.Play(ns.SND.click)
		self:Show()
	end
	return over
end
MUI.AHDialog = AHDialog

-------------------------------------------------------------------------------
-- The panel: the window of the auction house of the game (1.15.1: AuctionHouseFrame, 800 x 538), its three tabs at its foot
-- (Buy, Sell, Auctions), its purse at its foot on the left, its refresh
-------------------------------------------------------------------------------
local TABS = {
	{ key = "buy", global = "AUCTION_HOUSE_BUY_TAB", label = "Buy" },
	{ key = "sell", global = "AUCTION_HOUSE_SELL_TAB", label = "Sell" },
	{ key = "auctions", global = "AUCTION_HOUSE_AUCTIONS_SUB_TAB", label = "Auctions" },
}
-- (the title of the window on each page, as the auction house of the game titles its own)
local TITLES = {
	buy = { "AUCTION_HOUSE_FRAME_TITLE_BUY", "Browse Auctions" },
	sell = { "AUCTION_HOUSE_FRAME_TITLE_SELL", "Post Auctions" },
	mine = { "AUCTION_HOUSE_AUCTIONS_SUB_TAB", "Auctions" },
	bought = { "AUCTION_HOUSE_AUCTIONS_SUB_TAB", "Auctions" },
}

function MUI:Build(parent)
	if self.frame then
		if parent and self.frame:GetParent() ~= parent then
			self.frame:SetParent(parent)
		end
		return self.frame
	end
	local f = CreateFrame("Frame", "CuratorMarket", parent or UIParent)
	CuratorOctoFull.SetSize(f, W, H)
	f:Hide()
	f:EnableMouse(true)
	-- (where its pages are, under the title of the window and over its foot: what covers them, the picker of a barter)
	f.bg = CreateFrame("Frame", nil, f)
	f.bg:SetPoint("TOPLEFT", 4, -24)
	f.bg:SetPoint("BOTTOMRIGHT", -4, 29)
	-- its purse (MoneyFrameInset, MoneyFrameBorder): the rubies as the game writes its gold, its silver and its copper
	f.moneyInset = S.Inset(f)
	f.moneyInset:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 2, 27)
	f.moneyInset:SetPoint("BOTTOMRIGHT", f, "BOTTOMLEFT", 167, 3)
	f.moneyEdge = GoldEdge(f)
	CuratorOctoFull.SetSize(f.moneyEdge, 158, 19)
	f.moneyEdge:SetPoint("BOTTOMLEFT", 5, 6)
	f.moneyEdge:SetFrameLevel(f.moneyInset:GetFrameLevel() + 2)
	f.rubies = NumText(f.moneyEdge, "RIGHT", "OVERLAY")
	f.rubies:SetPoint("RIGHT", -6, 0)
	f.moneyEdge:EnableMouse(true)
	CuratorOctoFull.SetScript(f.moneyEdge, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Rubies"], 1, 1, 1)
		GameTooltip:AddLine(ns.Num(ns.Rubies:Balance()), 1, 0.86, 0.6)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(f.moneyEdge, "OnLeave", function()
		GameTooltip:Hide()
	end)
	-- its tabs at its foot
	f.tabs = {}
	for i, t in ipairs(TABS) do
		local i, t = i, t; local b = BottomTab(f, "CuratorMarketTab" .. i, GW(t.global, t.label))
		b:SetID(i)
		if i == 1 then
			b:SetPoint("BOTTOMLEFT", 20, -28)
		else
			b:SetPoint("LEFT", f.tabs[i - 1], "RIGHT", -15, 0)
		end
		b.key = t.key
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.page)
			MUI:Page(t.key == "auctions" and (MUI.auctionsPage or "mine") or t.key)
		end)
		f.tabs[i] = b
	end
	if PanelTemplates_SetNumTabs and f.tabs[1].native then
		pcall(PanelTemplates_SetNumTabs, f, CuratorOctoFull.Length(TABS))
	end
	-- its refresh (AuctionHouseRefreshFrameTemplate: the button of the game with its arrows, and before it what it does and
	-- the age of the list; a click on the words: the address of every listing, to copy): the interface reloads, the game
	-- saves, the Curator app sends the save and brings the news
	f.refresh = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(f.refresh, 330, 24)
	f.refresh:SetFrameLevel(f:GetFrameLevel() + 30)
	f.reload = SquareButton(f.refresh, 26)
	f.reload.Icon:SetTexture("Interface\\Buttons\\UI-RefreshButton")
	f.reload:SetPoint("RIGHT")
	CuratorOctoFull.SetScript(f.reload, "OnClick", function()
		MUI:Reload()
	end)
	CuratorOctoFull.SetScript(f.reload, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Send and receive"], 1, 1, 1)
		GameTooltip:AddLine(L["The interface reloads: the game saves, the Curator app sends your save to the Exchange at once (the first to arrive wins), and what the news brought comes. The news come back every quarter of an hour."], 0.85, 0.85, 0.85, true)
		local news = MK:News()
		if news and news.t then
			GameTooltip:AddLine(string.format(L["The news of the Exchange here: %s ago"], ns.Duration(math.max(0, Now() - news.t))), 0.62, 0.62, 0.66, true)
		end
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(f.reload, "OnLeave", function()
		GameTooltip:Hide()
	end)
	f.fresh = CreateFrame("Button", nil, f.refresh)
	f.fresh:SetPoint("LEFT")
	f.fresh:SetPoint("RIGHT", f.reload, "LEFT", -3, 0)
	f.fresh:SetHeight(20)
	f.fresh.text = S.Text(f.fresh, "GameFontNormalSmall", "RIGHT")
	f.fresh.text:SetPoint("LEFT")
	f.fresh.text:SetPoint("RIGHT")
	CuratorOctoFull.SetWordWrap(f.fresh.text, false)
	CuratorOctoFull.SetScript(f.fresh, "OnClick", function(self)
		MUI:CopyBox(self, "https://" .. SITE)
	end)
	CuratorOctoFull.SetScript(f.fresh, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Every listing is on the website"], 1, 1, 1)
		GameTooltip:AddLine(L["In the game, a selection: what you lack and your favorites first. Click: the address of the website, to copy."], 0.85, 0.85, 0.85, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(f.fresh, "OnLeave", function()
		GameTooltip:Hide()
	end)
	f.pages = {}
	f.pages.buy = self:BuildBuy(f)
	f.pages.sell = self:BuildSell(f)
	f.pages.mine = self:BuildMine(f)
	f.pages.bought = self:BuildBought(f)
	-- (what asks before it is done: a purchase, a barter, a listing withdrawn)
	f.dialog = AHDialog(f)
	-- (closed: the opening to come)
	local cl = CreateFrame("Frame", nil, f)
	cl:SetAllPoints(f.bg)
	cl:SetFrameLevel(f:GetFrameLevel() + 40)
	cl:EnableMouse(true)
	cl.bg = cl:CreateTexture(nil, "BACKGROUND")
	cl.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(cl.bg, 0.03, 0.03, 0.04, 0.94)
	cl.crest = cl:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(cl.crest, 72, 72)
	cl.crest:SetPoint("TOP", 0, -96)
	cl.crest:SetTexture("Interface\\Icons\\INV_Misc_Coin_17")
	cl.title = S.Text(cl, "GameFontNormalHuge", "CENTER")
	cl.title:SetPoint("TOP", cl.crest, "BOTTOM", 0, -14)
	cl.title:SetText(L["Opening soon"])
	cl.text = S.Text(cl, "GameFontHighlight", "CENTER")
	cl.text:SetPoint("TOP", cl.title, "BOTTOM", 0, -12)
	cl.text:SetWidth(W - 160)
	CuratorOctoFull.SetWordWrap(cl.text, true)
	cl.say = S.Text(cl, "GameFontNormal", "CENTER")
	cl.say:SetPoint("TOP", cl.text, "BOTTOM", 0, -18)
	cl.say:SetWidth(W - 160)
	CuratorOctoFull.SetWordWrap(cl.say, true)
	cl.say:SetTextColor(0.85, 0.75, 0.5)
	cl:Hide()
	f.closed = cl
	CuratorOctoFull.SetScript(f, "OnShow", function()
		MUI:Paint()
	end)
	self.frame = f
	ns.On("MARKET_CHANGED", function()
		if f:IsShown() then
			MUI:Paint()
		end
	end)
	ns.On("RUBIES_CHANGED", function()
		if f:IsShown() then
			MUI:PaintHead()
		end
	end)
	return f
end

-- The page shown (the page Auctions: its tab Auctions, "mine", or its tab Bids, "bought").
function MUI:Page(key)
	self.page = key or self.page or "buy"
	if self.page == "mine" or self.page == "bought" then
		self.auctionsPage = self.page
	end
	local f = self.frame
	if not f then
		return
	end
	for k, p in pairs(f.pages) do
		CuratorOctoFull.SetShown(p, k == self.page)
	end
	if f.dialog then
		f.dialog:Hide()
	end
	self:Paint()
end

-- The interface reloaded: the game saves (the app sends the save), the news written since are read. (The test of the
-- author: the website played here at once.)
function MUI:Reload()
	ns.Play(ns.SND.click or ns.SND.tick)
	if self.testing then
		self:TestJudge(true)
		return
	end
	if ReloadUI then
		ReloadUI()
	end
end

-- Where the refresh stands on a page (as the auction house of the game puts its own: over the top right of its list; on
-- the page Buy, at its foot on the right while its list is shown).
function MUI:PlaceRefresh(to, point, rel, x, y)
	local r = self.frame and self.frame.refresh
	if r then
		r:ClearAllPoints()
		r:SetPoint(point, to, rel, x, y)
		r:Show()
	end
end

-- What the foot and the head of the window say: the purse, the tab lit, the title of the page, what the refresh does.
function MUI:PaintHead()
	local f = self.frame
	if not f then
		return
	end
	-- (1.15.1: the purse as the game writes its gold: its gold rubies, its silver ones, its red ones; 1.15.2: the whole count
	-- with its ruby again)
	f.rubies:SetText(ns.Rubies.Purse(13))
	local tab = (self.page == "mine" or self.page == "bought") and 3 or (self.page == "sell" and 2) or 1
	for i, b in ipairs(f.tabs) do
		b:SetSelected(i == tab)
	end
	if f.tabs[1].native and PanelTemplates_SetTab then
		pcall(PanelTemplates_SetTab, f, tab)
	end
	local w = self.win
	if w and w.SetTitle then
		local t = TITLES[self.page or "buy"] or TITLES.buy
		w:SetTitle(GW(t[1], t[2]))
	end
	-- (something waits for the website: Send now (Put online now, on the page Sell); else Receive)
	local waiting = self:Waiting()
	local word = (waiting and self.page == "sell" and L["Put online now"]) or (waiting and L["Send now"]) or L["Receive"]
	f.reload.text0 = word
	local news = MK:News()
	local age = news and news.t and string.format(L["List of %s ago"], ns.Duration(math.max(0, Now() - news.t))) or nil
	f.fresh.text:SetText(age and (word .. "  ·  " .. age) or word)
	if waiting then
		f.fresh.text:SetTextColor(0.3, 1, 0.3)
	else
		f.fresh.text:SetTextColor(1, 0.82, 0)
	end
end

-- A box with an address to copy (Ctrl+C), under a frame; it goes with Escape, Enter, or its cross (1 November, his word:
-- « SANS cliquer sur "Retour" impossible de retour »: a click elsewhere no more).
function MUI:CopyBox(owner, text)
	local cb = self.copy
	if not cb then
		cb = CreateFrame("Frame", nil, self.frame)
		CuratorOctoFull.SetSize(cb, 300, 52)
		cb:SetFrameLevel(self.frame:GetFrameLevel() + 40)
		cb.bg = S.Inset(cb)
		cb.bg:SetAllPoints()
		local c = CreateFrame("Frame", nil, cb)
		c:SetAllPoints()
		c:SetFrameLevel(cb.bg:GetFrameLevel() + 1)
		cb.hint = S.Text(c, "GameFontHighlightSmall", "LEFT")
		cb.hint:SetPoint("TOPLEFT", 10, -8)
		cb.hint:SetWidth(256)
		CuratorOctoFull.SetWordWrap(cb.hint, false)
		cb.hint:SetText(L["Ctrl+C (Cmd+C on a Mac) copies the address: paste it in your browser."])
		cb.box = EditBox(c, 280, false, 80)
		cb.box:SetPoint("TOPLEFT", 10, -22)
		local eb = cb.box.eb
		CuratorOctoFull.SetScript(eb, "OnEscapePressed", function()
			cb:Hide()
		end)
		CuratorOctoFull.SetScript(eb, "OnEnterPressed", function()
			cb:Hide()
		end)
		cb.close = S.CloseButton(c)
		cb.close:SetPoint("TOPRIGHT", 2, 2)
		CuratorOctoFull.SetScript(cb.close, "OnClick", function()
			cb:Hide()
		end)
		CuratorOctoFull.SetScript(eb, "OnTextChanged", function(self, user)
			-- (the address stays as it is: a key typed by mistake changes nothing)
			if user and self:GetText() ~= cb.text then
				self:SetText(cb.text)
				self:HighlightText()
			end
		end)
		self.copy = cb
	end
	cb.text = text
	cb:ClearAllPoints()
	cb:SetPoint("TOPRIGHT", owner, "BOTTOMRIGHT", 0, -4)
	cb.box.eb:SetText(text)
	cb:Show()
	cb.box.eb:SetFocus()
	cb.box.eb:HighlightText()
	ns.Play(ns.SND.click)
end

-- Something of the save the website has not seen yet (a listing, a purchase, a withdrawal...).
function MUI:Waiting()
	local m = MK:Db()
	if not m then
		return false
	end
	if next(m.bu) or next(m.fl) or next(m.wd) or next(m.pc) then
		return true
	end
	for n in pairs(m.ls) do
		if MK:StateOf(n) == "waiting" then
			return true
		end
	end
	for n in pairs(m.od) do
		if MK:StateOf(n, true) == "waiting" then
			return true
		end
	end
	return false
end

function MUI:Paint()
	local f = self.frame
	if not (f and f:IsShown()) then
		return
	end
	self:PaintHead()
	local ok, why, when = MK:CanUse(true)
	local closed = not ok and why == "closed"
	CuratorOctoFull.SetShown(f.closed, closed)
	if closed then
		local d = tonumber(when)
		f.closed.text:SetText(d and d > 0 and string.format(L["The Steamwheedle Exchange opens on %s."], date("%d/%m/%Y %H:%M", d))
			or L["The Steamwheedle Exchange opens soon: one market for the Horde and the Alliance of every realm."])
		f.closed.say:SetText(L["\"Horde or Alliance, gold stays gold. Come back when the Cartel opens its doors.\""])
	end
	local p = self.page or "buy"
	if p == "buy" then
		self:PaintBuy()
	elseif p == "sell" then
		self:PaintSell()
	elseif p == "mine" then
		self:PaintMine()
	else
		self:PaintBought()
	end
end

-- A line at the bottom of a page: why nothing can be done (nil: all is well).
function MUI:Why(fs, why, extra)
	if not why then
		fs:SetText("")
		return
	end
	local text = L[WHY[why] or WHY.thing]
	if why == "pass" and ns.Pass and ns.Pass.Text then
		text = ns.Pass:Text(extra)
	end
	fs:SetText(text)
	fs:SetTextColor(RED[1], RED[2], RED[3])
end

-------------------------------------------------------------------------------
-- The auction house of the game: a tab of its own (the window of Vanilla, AuctionFrame: its fourth tab), or a tab on its
-- side (its window of another kind). (1.15.1, the Bourse as the auction house of the game: its own window, as big as the
-- window of the auction house, over it; the pages of the auction house as they are under it.)
-------------------------------------------------------------------------------
function MUI:Hook()
	local af = _G.AuctionFrame
	if self.hooked or not af then
		return self.hooked
	end
	self.hooked = true
	local n = (af.numTabs or 3) + 1
	local tab = S.Make("Button", "AuctionFrameTab" .. n, af, "AuctionTabTemplate")
		or S.Make("Button", "AuctionFrameTab" .. n, af, "CharacterFrameTabButtonTemplate")
	if not tab then
		-- (no tab of the game: a button of the game under the window, where the tabs are)
		tab = S.Make("Button", "AuctionFrameTab" .. n, af, "UIPanelButtonTemplate") or S.Button(af, "", 100, 24)
		CuratorOctoFull.SetSize(tab, 100, 24)
	end
	tab:SetID(n)
	tab:SetText("Curator")
	local prev = _G["AuctionFrameTab" .. (n - 1)]
	if prev then
		tab:SetPoint("LEFT", prev, "RIGHT", -15, 0)
	else
		tab:SetPoint("BOTTOMLEFT", af, "BOTTOMLEFT", 15 + (n - 1) * 80, -30)
	end
	if PanelTemplates_TabResize then
		pcall(PanelTemplates_TabResize, tab, 0)
	end
	if PanelTemplates_SetNumTabs then
		pcall(PanelTemplates_SetNumTabs, af, n)
		pcall(PanelTemplates_EnableTab, af, n)
	end
	self.tab, self.tabId = tab, n
	CuratorOctoFull.SetScript(tab, "OnClick", function()
		ns.Play(ns.SND.page)
		MUI:Toggle(af)
	end)
	return true
end

-- The window of the Bourse over the window of an auction house (its top left on its top left), or hidden again.
function MUI:Toggle(over)
	local w = self:Window()
	if w:IsShown() then
		w:Hide()
		return false
	end
	w:ClearAllPoints()
	if over and over.IsShown and over:IsShown() then
		w:SetPoint("TOPLEFT", over, "TOPLEFT", 0, 0)
	else
		w:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
	end
	self:ShowWindow()
	self:Page(self.page)
	-- (the auction house of the game under it: its own tabs out of sight, where the Bourse has its own)
	if over and over == rawget(_G, "AuctionHouseFrame") then
		self:VeilTabs(over, true)
	end
	return true
end

-- (1.15.1, his picture of November 19, 14 h 51: « ça se chevauche ») The tabs of the auction house of the game stay under
-- its window, where the window of the Bourse has its own: out of sight and out of reach while the Bourse is over them,
-- as they were when it goes (their alpha, their mouse; nothing of theirs written on them).
function MUI:VeilTabs(ah, on)
	if not on then
		for t, was in pairs(self.veiled or {}) do
			t:SetAlpha(was.a or 1)
			if t.EnableMouse then
				t:EnableMouse(was.m ~= false)
			end
		end
		self.veiled = nil
		return
	end
	local tabs = {}
	for _, t in ipairs(type(ah and ah.Tabs) == "table" and ah.Tabs or {}) do
		tabs[CuratorOctoFull.Length(tabs) + 1] = t
	end
	if CuratorOctoFull.Length(tabs) == 0 then
		for _, n in ipairs({ "AuctionHouseFrameBuyTab", "AuctionHouseFrameSellTab", "AuctionHouseFrameAuctionsTab" }) do
			local t = rawget(_G, n)
			if t then
				tabs[CuratorOctoFull.Length(tabs) + 1] = t
			end
		end
	end
	self.veiled = self.veiled or {}
	for _, t in ipairs(tabs) do
		if t.SetAlpha and not self.veiled[t] then
			self.veiled[t] = { a = t:GetAlpha(), m = t.IsMouseEnabled and t:IsMouseEnabled() }
			t:SetAlpha(0)
			if t.EnableMouse then
				t:EnableMouse(false)
			end
		end
	end
end

-- The panel in a frame (its own window, or the window of the test of the author): there, shown.
function MUI:Place(parent, x, y)
	local panel = self:Build(parent)
	panel:ClearAllPoints()
	panel:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
	panel:SetFrameLevel(parent:GetFrameLevel() + 10)
	panel:Show()
	return panel
end

-- Its own window shown, the panel in it (the whole window: the panel draws what the window of the auction house holds).
function MUI:ShowWindow()
	local w = self:Window()
	w:Show()
	self:Place(w, 0, 0)
	return w
end

-- Its own window: the window of the auction house of the game (PortraitFrameTemplate, 800 x 538, the portrait of the player,
-- the title of its page).
function MUI:Window()
	if self.win then
		return self.win
	end
	local w = S.Window("CuratorMarketWindow", W, H)
	w:SetFrameStrata("HIGH")
	w:SetToplevel(true)
	w:Hide()
	if w.SetPortraitToUnit then
		pcall(w.SetPortraitToUnit, w, "player")
	elseif w.SetPortraitToAsset then
		w:SetPortraitToAsset("Interface\\Icons\\INV_Misc_Coin_17")
	end
	w:SetTitle(GW("AUCTION_HOUSE_FRAME_TITLE_BUY", "Browse Auctions"))
	S.DragBar(w, 22)
	tinsert(UISpecialFrames, "CuratorMarketWindow")
	CuratorOctoFull.HookScript(w, "OnHide", function()
		MUI:VeilTabs(nil, false)
		if MUI.side and MUI.side.SetChecked then
			MUI.side:SetChecked(false)
		end
		if MUI.frame and MUI.frame.dialog then
			MUI.frame.dialog:Hide()
		end
	end)
	self.win = w
	return w
end

-- The auction house opened, closed.
function MUI:Opened()
	MK.at = true
	MK:Forget()
	if self:Hook() then
		return
	end
	-- (another window of the auction house: a tab on its side opens the Bourse over it)
	local ah = _G.AuctionHouseFrame
	self:Window()
	if not self.side and ah then
		local b = S.SideTab(ah, "Interface\\Icons\\INV_Misc_Coin_17", L["Steamwheedle Exchange"], function(t)
			-- (1.15.3: a tab just dragged opens nothing)
			if MUI.sideMoved and GetTime() - MUI.sideMoved < 0.3 then
				return
			end
			local on = MUI:Toggle(ah)
			if t and t.SetChecked then
				t:SetChecked(on)
			end
		end)
		self.side = b
		self:PlaceSide()
		self:DragSide(b, ah)
	end
end

-- (1.15.3, a player's ticket: the tab of the Exchange stuck on the side of the auction house, in the way) The tab along
-- the right edge of the window of the auction house, at the height the player dragged it to (db.bourseTab.y, from the
-- top of the window: 40 under it at first), kept; the windows of Curator back in their places, it comes back there too
-- (UI/Options.lua: O:ResetWindows).
MUI.SIDE_Y = -40
function MUI:SideY()
	local at = ns.db and ns.db.bourseTab
	return (type(at) == "table" and tonumber(at.y)) or self.SIDE_Y
end

function MUI:PlaceSide()
	local b, ah = self.side, _G.AuctionHouseFrame
	if not (b and ah) then
		return
	end
	b:ClearAllPoints()
	b:SetPoint("TOPLEFT", ah, "TOPRIGHT", b.gap or 0, self:SideY())
end

-- Dragged up or down along the edge (never past the top or the bottom of the window), let go: kept there.
function MUI:DragSide(b, ah)
	if not (b.RegisterForDrag and b.SetScript) then
		return
	end
	b:EnableMouse(true)
	b:RegisterForDrag("LeftButton")
	local driver = CreateFrame("Frame")
	driver:Hide()
	CuratorOctoFull.SetScript(driver, "OnUpdate", function()
		local d = b.drag
		if not d then
			driver:Hide()
			return
		end
		local _, y = GetCursorPosition()
		local k = (b.GetEffectiveScale and CuratorOctoFull.GetEffectiveScale(b)) or 1
		local low = -math.max(0, (ah:GetHeight() or 538) - (b:GetHeight() or 50))
		local off = math.max(low, math.min(0, d.from + (y / k - d.y0)))
		b.dragY = off
		b:ClearAllPoints()
		b:SetPoint("TOPLEFT", ah, "TOPRIGHT", b.gap or 0, off)
	end)
	CuratorOctoFull.SetScript(b, "OnDragStart", function()
		local _, y = GetCursorPosition()
		local k = (b.GetEffectiveScale and CuratorOctoFull.GetEffectiveScale(b)) or 1
		b.drag = { y0 = y / k, from = MUI:SideY() }
		GameTooltip:Hide()
		driver:Show()
	end)
	CuratorOctoFull.SetScript(b, "OnDragStop", function()
		b.drag = nil
		driver:Hide()
		if b.dragY and ns.db then
			ns.db.bourseTab = { y = math.floor(b.dragY + 0.5) }
		end
		b.dragY = nil
		MUI.sideMoved = GetTime()
		MUI:PlaceSide()
	end)
	-- (its words: it can be moved)
	if CuratorOctoFull.HookScript then
		CuratorOctoFull.HookScript(b, "OnEnter", function()
			if GameTooltip:IsShown() then
				GameTooltip:AddLine(L["Drag it up or down to move it along the window."], 0.7, 0.7, 0.7, true)
				GameTooltip:Show()
			end
		end)
	end
end

function MUI:Closed()
	if self.testing then
		-- (the test of the author: the Exchange anywhere, in its own window)
		return
	end
	MK.at = false
	if self.frame then
		self.frame:Hide()
	end
	if self.win then
		self.win:Hide()
	end
	if self.sheet then
		self.sheet:Hide()
	end
	if self.picker then
		self.picker:Hide()
	end
end

do
	local ev = CreateFrame("Frame")
	ev:RegisterEvent("AUCTION_HOUSE_SHOW")
	ev:RegisterEvent("AUCTION_HOUSE_CLOSED")
	ev:RegisterEvent("ADDON_LOADED")
	CuratorOctoFull.SetScript(ev, "OnEvent", function(_, event, arg1)
		if event == "AUCTION_HOUSE_SHOW" then
			MUI:Opened()
		elseif event == "AUCTION_HOUSE_CLOSED" then
			MUI:Closed()
		elseif event == "ADDON_LOADED" and (arg1 == "Blizzard_AuctionUI" or arg1 == "Blizzard_AuctionHouseUI") then
			MUI:Hook()
		end
	end)
end

-------------------------------------------------------------------------------
-- Pieces of the pages
-------------------------------------------------------------------------------
local TYPES = {
	{ key = "all", label = "Everything" }, { key = "c", label = "Cards" }, { key = "w", label = "Cards of the cases" },
	{ key = "b", label = "Boosters" }, { key = "d", label = "Displays" }, { key = "x", label = "Cases" },
	-- (1.15.1: the pallets of the cases, Pallets.lua)
	{ key = "p", label = "Pallets" },
}
local FINISHES = {
	{ key = "all", label = "Every finish" }, { key = "n", label = "Normal" }, { key = "s", label = "Thunderforged" },
	{ key = "h", label = "Titanforged" }, { key = "c", label = "Corrupted" },
	-- (1.15.0, his word: frosted by Jaina, the cards of the Winter Veil, whatever their forged finish)
	{ key = "z", label = "Frosted by Jaina" },
}
-- (1 November, 13 h 26, his word: « y'a pas les options pour les cartes de caisses, pour les types de titanforges etc etc ..
-- vraiment il faut que ça soit précis ») A finish of the cards of the albums, as a card of a case has it (thunderforged t,
-- titanforged T); its titanforged (its certificate, its family); appraised; restored.
local FINISH_CASE = { n = "n", s = "t", h = "T" }
local RANK_KEY = 100 -- (the ranks of the cards of the cases in the menu of the rarities: 101 to 105)
-- (1.16.0: the industrial rank, 0, in that menu: 109, F.rank 9)
local INDUSTRIAL = 9

local function Titan(it)
	return (it.k == "c" and it.f == "h") or (it.k == "w" and it.f == "T") or it.k == "v"
end

-- Its grade as the expert found it, appraised (a copy in its case; a card of a case appraised); nil: not appraised.
local function GradeOf(it)
	if it.k == "c" then
		return (it.sl == true and (tonumber(it.g) or 0) >= 100) and it.g / 100 or nil
	elseif it.k == "w" then
		return it.ap and tonumber(it.grade) or nil
	end
	return nil
end

local function Restored(it)
	return (it.k == "c" and type(it.r) == "table" and CuratorOctoFull.Length(it.r) > 0) or (it.k == "w" and it.wear ~= nil)
end

-- Whether a thing answers a filter of its titanforged ("yes": certified by a master of the mages, "no": not, "f<n>":
-- certified, of that family).
local function TitanOk(it, v)
	if not Titan(it) then
		return false
	elseif v == "yes" then
		return it.tc ~= nil
	elseif v == "no" then
		return it.tc == nil
	end
	local fam = tonumber(CuratorOctoFull.Match(tostring(v), "^f(%d+)$"))
	local MG = ns.Mages
	local info = fam and it.tc and it.pt and MG and MG.Info(it.pt, it.k == "w")
	return info ~= nil and info.family == fam
end

-- Whether a thing answers a filter of its grade (-1: not appraised; -2: appraised; n: n or more).
local function GradeOk(it, g)
	if not (it.k == "c" or it.k == "w") then
		return false
	end
	local v = GradeOf(it)
	if g == -1 then
		return v == nil
	elseif g == -2 then
		return v ~= nil
	end
	return v ~= nil and v >= g
end
MUI.TitanOk, MUI.GradeOk, MUI.Restored = TitanOk, GradeOk, Restored

local SORTS = {
	{ key = "rarity", label = "Sort: rarity" }, { key = "price", label = "Sort: price" },
	{ key = "new", label = "Sort: newest" }, { key = "ending", label = "Sort: ending soon" },
}
local KIND_ORDER = { c = 1, w = 2, v = 2, d = 3, b = 4, x = 5, u = 5 }

-- A menu of the game (dd) of options { key, label (or text, already in the words of the player) }: get() the one
-- chosen, set(key) on a choice.
local function Menu(dd, list, get, set)
	dd:SetupMenu(function(_, root)
		local options = type(list) == "function" and list() or list
		if root.SetScrollMode and CuratorOctoFull.Length(options) > 14 then
			root:SetScrollMode(400)
		end
		for _, o in ipairs(options) do
			local _, o = _, o; root:CreateRadio(o.text or L[o.label], function()
				return get() == o.key
			end, function()
				set(o.key)
			end, o.key)
		end
	end)
end

-- A menu of the game, small (a button that opens it, its option chosen on it): dd:SetupMenu(generator), dd:GenerateMenu().
-- (Without the menus of the game: a click takes the next option.)
local function SmallDrop(parent, w)
	local d = S.Button(parent, "", w, 22)
	d.label:ClearAllPoints()
	d.label:SetPoint("LEFT", 8, 0)
	d.label:SetPoint("RIGHT", -22, 0)
	d.label:SetJustifyH("LEFT")
	CuratorOctoFull.SetWordWrap(d.label, false)
	d.arrow = d:CreateTexture(nil, "OVERLAY")
	CuratorOctoFull.SetSize(d.arrow, 16, 16)
	d.arrow:SetPoint("RIGHT", -5, 0)
	d.arrow:SetTexture("Interface\\Buttons\\Arrow-Down-Up")
	local radios = {}
	function d:SetupMenu(gen)
		self.generator = gen
		self:GenerateMenu()
	end
	function d:GenerateMenu()
		if not self.generator then
			return
		end
		local chosen
		local root = {}
		radios = {}
		function root:CreateRadio(text, isSelected, setSelected, data)
			radios[CuratorOctoFull.Length(radios) + 1] = { isSelected = isSelected, setSelected = setSelected, data = data }
			if isSelected(data) then
				chosen = text
			end
			return {}
		end
		function root.CreateTitle()
			return {}
		end
		function root.CreateDivider() end
		function root.SetScrollMode() end
		self.generator(self, root)
		self:SetText(chosen or "")
	end
	CuratorOctoFull.SetScript(d, "OnClick", function(self)
		if not self.generator then
			return
		end
		ns.Play(ns.SND.click)
		if MenuUtil and MenuUtil.CreateContextMenu then
			MenuUtil.CreateContextMenu(self, function(owner, root)
				self.generator(owner, root)
			end)
			return
		end
		local at = 0
		for i, r in ipairs(radios) do
			if r.isSelected(r.data) then
				at = i
			end
		end
		local nextOne = radios[CuratorOctoFull.Mod(at , math.max(1, CuratorOctoFull.Length(radios))) + 1]
		if nextOne then
			nextOne.setSelected(nextOne.data)
		end
		self:GenerateMenu()
	end)
	return d
end
MUI.SmallDrop = SmallDrop

-- (a menu says the option chosen again when it changed elsewhere)
local function Sync(dd, v)
	if dd.shownValue ~= v then
		dd.shownValue = v
		if dd.GenerateMenu then
			dd:GenerateMenu()
		end
	end
end

-- The albums, in the order of the contents of the album, for a menu (first: the option of every album).
local function AlbumList(first)
	local out = { { key = "all", text = L[first or "All albums"] } }
	local A = ns.Album
	for _, s in ipairs((A and A.Order and A:Order()) or ns.Series or {}) do
		out[CuratorOctoFull.Length(out) + 1] = { key = s.key, text = C:SeriesName(s) }
	end
	return out
end

-- The durations of a listing, for a menu (base: the price, or the value of reference of a barter: its fee told).
local function DayList(base)
	local out = {}
	for _, d in ipairs(MK:Rules().days) do
		local text = d[1] == 1 and L["1 day"] or string.format(L["%d days"], d[1])
		if base then
			text = text .. "  ·  " .. string.format(L["fee %s"], Rubies(MK:Fee(base, d[1]) or 0, 10))
		end
		out[CuratorOctoFull.Length(out) + 1] = { key = d[1], text = text }
	end
	return out
end

-- The duration chosen at first: three days (else the first the rules know).
local function DefaultDays()
	local days = MK:Rules().days
	for _, d in ipairs(days) do
		if d[1] == 3 then
			return 3
		end
	end
	return days[1] and days[1][1] or 1
end

-- A label on the left of a field (smaller when long: 82 wide at most).
local function Label(parent, text, object)
	local fs = S.Text(parent, object or "GameFontNormalSmall", "LEFT")
	fs:SetText(text)
	if not object and S.Width(fs) > 82 then
		S.Fit(fs, text, 82, 10, 7.5)
	end
	return fs
end

-- A little tab of a page (its parts: My things, Buy orders...): b:Paint(on, text).
local function SubTab(parent, w)
	local b = OwnWords(S.Button(parent, "", w, 20))
	function b:Paint(on, text)
		if on then
			self:LockHighlight()
		else
			self:UnlockHighlight()
		end
		self:Words(text, on and WHITE or GOLD)
	end
	return b
end

-- The story of a thing, line by line ({ text, colour }): what the addon tells of it, never what the seller wrote.
function MUI.Story(it)
	local out = {}
	local function Add(text, c, wrap)
		out[CuratorOctoFull.Length(out) + 1] = { text, c or { 1, 1, 1 }, wrap }
	end
	if it.k == "c" then
		local card = MUI.Card(it)
		if card then
			Add(C:SeriesName(card.series) .. "  ·  " .. L[ns.RARITY[card.rarity].label], { 0.7, 0.7, 0.72 })
		end
		local f = MUI.FinishText(it)
		if f then
			Add(f)
		end
		local E = ns.Expertise
		if it.g > 0 and it.sl ~= true then
			Add(L["Its case opened: its grade is known at its next appraisal."], { 0.72, 0.86, 1 }, true)
		elseif it.g > 0 then
			Add(string.format(L["Grade: %s"], E.Label(it.g / 100)))
			local m = E.DecodeMarks(it.m)
			if m then
				Add(E.MarksText(m), { 0.78, 0.8, 0.86 }, true)
			end
			if it.ce > 0 then
				Add(string.format(L["Certificate No. %s"], E.CertText(it.ce)), DIM)
			end
		end
		if CuratorOctoFull.Length(it.r) > 0 then
			local days = {}
			for _, x in ipairs(it.r) do
				if (x[1] or 0) > 0 then
					days[CuratorOctoFull.Length(days) + 1] = date("%d/%m/%Y", x[1])
				end
			end
			Add((CuratorOctoFull.Length(it.r) == 1 and L["Restored once"] or string.format(L["Restored %d times"], CuratorOctoFull.Length(it.r))) .. (CuratorOctoFull.Length(days) > 0 and ("  ·  " .. table.concat(days, ", ")) or ""), { 0.66, 0.9, 1 }, true)
		end
		if it.f == "c" then
			Add(string.format(L["A corrupted copy: %d %%"], it.cor), { 0.82, 0.6, 1 })
		end
		if it.seal then
			local SL = ns.Masters
			Add(string.format(L["Sealed: %s"], SL.Label(it.seal.rank)))
			Add(string.format(L["Pact No. %s"], tostring(it.seal.pact)) .. (it.seal.master ~= "" and ("  ·  " .. it.seal.master) or ""), DIM)
		end
		if it.ot > 0 or it.och ~= "" or it.ow ~= "" then
			local CU = ns.CopiesUI
			local parts = { (CU and CU.How and it.ow ~= "") and CU.How({ w = it.ow }) or L["First"] }
			if it.ot > 0 then
				parts[CuratorOctoFull.Length(parts) + 1] = date("%d/%m/%Y", it.ot)
			end
			if it.och ~= "" then
				parts[CuratorOctoFull.Length(parts) + 1] = it.och
			end
			Add(table.concat(parts, "  ·  "), { 0.7, 0.72, 0.78 }, true)
		end
	elseif it.k == "w" then
		local CR = ns.CrateUI
		local rank = CR and CR.RANKS and CR.RANKS[it.rank]
		Add(CaseName(it.edition) .. (rank and ("  ·  " .. L[rank.label]) or ""), { 0.7, 0.7, 0.72 })
		for _, b in ipairs(MUI.Badges(it)) do
			Add(b)
		end
		if it.weapon then
			local note = ns.CrateCard and ns.CrateCard.WeaponNote and ns.CrateCard.WeaponNote({ id = it.weapon.item,
				class = it.weapon.cls ~= "" and it.weapon.cls or nil, faction = it.weapon.side ~= "" and it.weapon.side or nil })
			Add(L["A weapon of legend"] .. (note and ("  ·  " .. note) or ""), { 1, 0.5, 0.2 })
		end
		if it.ap then
			Add(string.format(L["Certificate No. %s"], ns.Expertise.CertText(it.ap.ce)), DIM)
		end
		if it.ot > 0 then
			Add((it.oh == "k" and L["From a contract"] or L["From a case"]) .. "  ·  " .. date("%d/%m/%Y", it.ot), { 0.7, 0.72, 0.78 })
		end
	elseif it.k == "d" then
		Add(L["16 boosters, sealed in their box"])
		if it.cased then
			Add(L["In its protective case"], { 0.72, 0.86, 1 })
		end
	elseif it.k == "b" then
		Add(L["A booster to open"])
	elseif it.k == "x" then
		Add(L["A case to open with a key of its edition"])
	elseif it.k == "p" then
		Add(L["16 cases of its edition on a pallet, to unpack"])
	elseif it.k == "v" then
		-- (1.15.4: a card of the souvenirs, its story: its grade, titanforged, its pattern, its live, its collection, how it
		-- came out)
		local SV = ns.Souvenirs
		if SV then
			Add(SV.GradeName(it.g) .. "  ·  " .. L["Titanforged"] .. "  ·  " .. string.format(L["Pattern No. %s"], tostring(it.pt)), SV.GradeColor(it.g))
			Add(string.format(L["Souvenir of the live of %s"], SV.DateText(it.d)), { 1, 0.84, 0.42 })
			Add(string.format(L["Collection: %s"], SV.CollectionName(it.s)), { 0.7, 0.7, 0.72 })
			if it.ot > 0 then
				Add((it.h == "k" and L["From a contract"] or L["From a souvenir package"]) .. "  ·  " .. date("%d/%m/%Y", it.ot), { 0.7, 0.72, 0.78 })
			end
		end
		Add(L["No price of reference: its seller sets it."], DIM, true)
	elseif it.k == "u" then
		-- (1.15.4: a package of the souvenirs not opened, its collections)
		local SV = ns.Souvenirs
		Add(L["A souvenir package to open, without a key: one titanforged card of these collections, the date of its live on it."], { 1, 0.84, 0.42 }, true)
		if SV then
			-- (28 November: as many collections as the author wants in a package; the first ten named, the others counted)
			local names, keys = {}, it.keys or {}
			for i, k in ipairs(keys) do
				if i > 10 then
					break
				end
				names[CuratorOctoFull.Length(names) + 1] = SV.CollectionName(k)
			end
			local text = table.concat(names, ", ")
			if CuratorOctoFull.Length(keys) > 10 then
				text = text .. " " .. string.format(L["and %d other collections"], CuratorOctoFull.Length(keys) - 10)
			end
			Add(text, { 0.7, 0.7, 0.72 }, true)
		end
		Add(L["No price of reference: its seller sets it."], DIM, true)
	end
	return out
end

-- The tooltip of a thing (owner: the frame under the mouse; extra: lines after it).
function MUI:Tooltip(owner, it, extra)
	if not it then
		return
	end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	local c = MUI.Color(it)
	GameTooltip:AddLine(MUI.Name(it), c[1], c[2], c[3])
	for _, l in ipairs(MUI.Story(it)) do
		GameTooltip:AddLine(l[1], l[2][1], l[2][2], l[2][3], l[3] and true or false)
	end
	for _, l in ipairs(extra or {}) do
		local col = l[2] or { 1, 0.82, 0.25 }
		GameTooltip:AddLine(l[1], col[1], col[2], col[3], true)
	end
	GameTooltip:Show()
end

-- A favorite of mine (a star in the game, or on the website: the news say so).
function MUI:Favorite(spec)
	if MK:IsFavorite(spec) then
		return true
	end
	local n = MK:News()
	return n ~= nil and n.favs ~= nil and n.favs[spec] == true
end

-- The things of the collection that answer what a barter (or an order) asks, one each, the plainest first: their
-- sources, and the things; nil when one is missing.
function MUI:Givable(asks, sellable)
	sellable = sellable or MK:Sellable()
	local used, out, items = {}, {}, {}
	for _, a in ipairs(asks or {}) do
		local best, bi
		for i, x in ipairs(sellable) do
			if not used[i] and MK.Answers(x.it, a) then
				-- (a copy appraised, restored, of an origin of its own: last)
				local it = x.it
				local v = (it.g or 0) + CuratorOctoFull.Length((it.r or {})) * 1000 + ((it.ot or 0) > 0 and 1 or 0)
				if not best or v < best then
					best, bi = v, i
				end
			end
		end
		if not bi then
			return nil
		end
		used[bi] = true
		out[CuratorOctoFull.Length(out) + 1] = sellable[bi].src
		items[CuratorOctoFull.Length(items) + 1] = sellable[bi].it
	end
	return out, items
end

-- A rubies text, or "-".
local function Price(p, size)
	return p and Rubies(p, size or 11) or "-"
end

-- What a barter asks, on one line (its rubies more after it).
local function BarterText(asks, cp)
	local parts = {}
	for _, a in ipairs(asks or {}) do
		parts[CuratorOctoFull.Length(parts) + 1] = MUI.AskText(a)
	end
	local s = table.concat(parts, " + ")
	if (cp or 0) > 0 then
		s = s .. " + " .. Rubies(cp, 11)
	end
	return s
end
MUI.BarterText = BarterText

-- The editions of the things (a filter of the page Buy): the limited ones of the albums, the week of the release, the
-- cases.
function MUI:Editions()
	local out = { { key = "all", text = L["Every edition"] }, { key = "hallow", text = L["Hallow's End 2026"] },
		{ key = "hardcup", text = L["Hardcup Saison 3"] }, { key = "launch", text = L["Launch week"] } }
	local CS = ns.Cases
	local keys = {}
	for key in pairs(ns.Crates or {}) do
		if CS and CS:Known(key) then
			keys[CuratorOctoFull.Length(keys) + 1] = key
		end
	end
	table.sort(keys)
	for _, key in ipairs(keys) do
		out[CuratorOctoFull.Length(out) + 1] = { key = "x:" .. key, text = CaseName(key) }
	end
	return out
end

-- A thing of an edition (the filter of the page Buy).
function MUI.OfEdition(it, edition)
	if edition == "all" then
		return true
	end
	local card = MUI.Card(it)
	local s = (card and card.series) or (it.series and ns.SeriesByKey(it.series)) or nil
	if edition == "hallow" then
		return s ~= nil and s.key == "hallow"
	elseif edition == "hardcup" then
		return s ~= nil and s.limited == "hardcup"
	elseif edition == "launch" then
		return MUI.LaunchWeek(it.ot)
	end
	local case = CuratorOctoFull.Match(edition, "^x:(.+)$")
	return case ~= nil and (it.k == "w" or it.k == "x" or it.k == "p") and it.edition == case
end

-- A star on a thing, or off (a star of the website goes off on the website).
function MUI:ToggleFavorite(it)
	local spec = MK.Spec(it)
	if MK:IsFavorite(spec) then
		MK:Favorite(spec, false)
	elseif self:Favorite(spec) then
		ns.Print(L["A star put on the website: it goes off on the website, on the page of the thing."])
		return
	else
		MK:Favorite(spec, true)
	end
	ns.Play(ns.SND.click)
	if self.sheet and self.sheet:IsShown() then
		self:PaintSheet()
	end
	self:Paint()
end

-- The lines of a listing for its tooltip: its price, its seller, its time left, how many alike.
function MUI:SelLines(sel)
	local out = { { " " } }
	if sel.price then
		out[CuratorOctoFull.Length(out) + 1] = { string.format(L["Price: %s"], Rubies(sel.price, 12)), WHITE }
	end
	if CuratorOctoFull.Length((sel.asks or {})) > 0 then
		out[CuratorOctoFull.Length(out) + 1] = { string.format(L["Barter: %s"], BarterText(sel.asks, sel.cp)), { 0.6, 0.9, 1 } }
	end
	out[CuratorOctoFull.Length(out) + 1] = { string.format(L["Seller: %s"], MK.Name(sel.seller)) .. "  ·  " .. MUI.Left(sel.ends), DIM }
	if sel.count > 1 then
		out[CuratorOctoFull.Length(out) + 1] = { string.format(L["%d alike on sale, from %s"], sel.count, Rubies(sel.from or sel.price or 0, 12)), DIM }
	end
	if sel.ac and MUI.ACCROCHES[sel.ac + 1] then
		out[CuratorOctoFull.Length(out) + 1] = { "\"" .. L[MUI.ACCROCHES[sel.ac + 1]] .. "\"", { 1, 0.86, 0.5 } }
	end
	-- (1.15.0, his word of November 13: what its seller says of the wear of a card not appraised)
	if sel.dw and MK.SAID[sel.dw] then
		out[CuratorOctoFull.Length(out) + 1] = { string.format(L["Wear as the seller says: %s"], L[MK.SAID[sel.dw]]), { 0.9, 0.82, 0.62 } }
	end
	local n = MK:News()
	local q = n and n.prices[MK.Spec(sel.it)]
	if q and q.median then
		out[CuratorOctoFull.Length(out) + 1] = { string.format(L["Median of 30 days: %s (%d sales)"], Rubies(q.median, 12), q.n), DIM }
	end
	out[CuratorOctoFull.Length(out) + 1] = { L["Right click: its sheet"], { 0.62, 0.62, 0.66 } }
	return out
end

-- The rank of a thing in the sort by rarity (the best first).
local function Rank(it)
	local card = MUI.Card(it)
	if card then
		return card.rarity * 10 + ((it.f == "h" and 3) or (it.f == "s" and 2) or 0)
	elseif it.k == "w" then
		-- (1.15.0: frosted, finer, the more the finer)
		return it.rank * 12 + ((it.f == "T" and 3) or (it.f == "t" and 2) or 0) + (it.fz and (0.5 + it.fz / 200) or 0)
	elseif it.k == "d" then
		return 40
	elseif it.k == "p" then
		return 45
	elseif it.k == "b" then
		return 20
	elseif it.k == "v" then
		-- (1.15.4: a card of the souvenirs, by its grade)
		return 12 * it.g + 3
	elseif it.k == "u" then
		return 42
	end
	return 10
end
MUI.Rank = Rank

-- The selection, as the filters and the sort say.
function MUI:Selection()
	local n = MK:News()
	local F = self.f
	local p = self.frame and self.frame.pages.buy
	local text = p and string.lower(p.search:Text()) or ""
	local lo, hi = F.min, F.max
	local sellable = F.barter and MK:Sellable() or nil
	local out = {}
	for _, sel in ipairs(n and n.sel or {}) do
		local it = sel.it
		local card = MUI.Card(it)
		local keep = true
		if not self:InCategory(it) then
			keep = false
		elseif F.rarity > 0 and not (card and card.rarity == F.rarity) then
			keep = false
		elseif (F.rank or 0) > 0 and not (it.k == "w" and it.rank == ((F.rank == INDUSTRIAL) and 0 or F.rank)) then
			keep = false
		elseif F.finish == "z" and not (it.k == "w" and it.fz) then
			keep = false
		elseif F.finish ~= "all" and F.finish ~= "z" and not ((it.k == "c" and it.f == F.finish) or (it.k == "w" and it.f == FINISH_CASE[F.finish])) then
			keep = false
		elseif (F.titan or "all") ~= "all" and not TitanOk(it, F.titan) then
			keep = false
		elseif F.grade ~= 0 and not GradeOk(it, F.grade) then
			keep = false
		elseif (F.restored or "all") ~= "all" and not ((it.k == "c" or it.k == "w") and Restored(it) == (F.restored == "yes")) then
			keep = false
		elseif not MUI.OfEdition(it, F.edition or "all") then
			keep = false
		elseif lo and (sel.price or 0) < lo then
			keep = false
		elseif hi and (sel.price or CuratorOctoFull.Huge) > hi then
			keep = false
		elseif F.missing and not (card and not C:Owned(card)) then
			keep = false
		elseif F.fav and not self:Favorite(MK.Spec(it)) then
			keep = false
		elseif F.barter and not (CuratorOctoFull.Length(sel.asks) > 0 and self:Givable(sel.asks, sellable)) then
			keep = false
		elseif text ~= "" and not string.find(string.lower(MUI.Title(it)), text, 1, true) then
			keep = false
		end
		if keep then
			out[CuratorOctoFull.Length(out) + 1] = sel
		end
	end
	local sort = self.sort or "rarity"
	table.sort(out, function(a, b)
		if sort == "price" then
			local pa, pb = a.price or CuratorOctoFull.Huge, b.price or CuratorOctoFull.Huge
			if pa ~= pb then
				return pa < pb
			end
		elseif sort == "new" then
			if a.id ~= b.id then
				return a.id > b.id
			end
		elseif sort == "ending" then
			if a.ends ~= b.ends then
				return a.ends < b.ends
			end
		else
			local ra, rb = Rank(a.it), Rank(b.it)
			if ra ~= rb then
				return ra > rb
			end
		end
		return a.id > b.id
	end)
	return out
end

-- Why the thing chosen cannot be bought now (nil: it can), and what is given for a barter.
function MUI:CanBuy(sel)
	local ok, why, extra = MK:CanUse()
	if not ok then
		return why, extra
	end
	if MK:Locked(sel.it) then
		return "unlock"
	end
	local barter = sel.price == nil
	local give = barter and self:Givable(sel.asks) or nil
	if barter and not give then
		return "give"
	end
	if not ns.Rubies:Has(barter and (sel.cp or 0) or sel.price) then
		return "rubies"
	end
	return nil, give
end

-------------------------------------------------------------------------------
-- Buy (1.15.1: the page "Browse Auctions" of the auction house of the game): the bar of the search (the favorites, the
-- search, Filter, Search), the categories on the left (the genres of the Bourse), the things on sale on the right, a thing
-- alike grouped (its lowest price, how many on sale); a click on one: its listings one by one (Back, the thing, its
-- listings, Buy out)
-------------------------------------------------------------------------------
local LX = 172 -- (the left of the list, past the categories)
local CAT_ROWS = 20 -- (the buttons of the categories at once)
local AKINDS = { { "zone", "Zones" }, { "dungeon", "Dungeons" }, { "raid", "Raids" }, { "event", "Events" }, { "limited", "Limited editions" } }

-- The thing of the auction house a listing is (its line in the list: AuctionHouse, an item key): a card of an album (its
-- creature), a card of a case (its edition and its entry; a weapon of legend: its item), a booster, a display (its album),
-- a case (its edition).
function MUI.GroupKey(it)
	if not it then
		return "?"
	end
	if it.k == "c" then
		return "c" .. tostring(it.npc)
	elseif it.k == "w" then
		return "w" .. tostring(it.edition) .. ":" .. tostring(it.entry or (it.weapon and ("i" .. tostring(it.weapon.item))) or "?")
	elseif it.k == "b" or it.k == "d" then
		return it.k .. tostring(it.series)
	elseif it.k == "x" then
		return "x" .. tostring(it.edition)
	elseif it.k == "p" then
		return "p" .. tostring(it.edition)
	elseif it.k == "v" then
		-- (1.15.4: a card of the souvenirs, each its own line: its live and its pattern its own)
		return "v" .. tostring(MK.Pack(it))
	elseif it.k == "u" then
		return "u" .. tostring(MK.Pack(it))
	end
	return "?" .. tostring(it.k)
end

-- The editions of the cases, by their names.
function MUI:CaseEditions()
	local out = {}
	for key, def in pairs(ns.Crates or {}) do
		if type(def) == "table" and def.title then
			out[CuratorOctoFull.Length(out) + 1] = { key = key, text = L[def.short or def.title] }
		end
	end
	table.sort(out, function(a, b)
		return a.text < b.text
	end)
	return out
end

-- The categories of the page Buy (the genres of the Bourse, as the categories of the auction house of the game): the cards of
-- the albums (by the kinds of albums, then each album), the cards of the cases and the cases (each edition), the boosters
-- and the displays (by the kinds of albums). A category: { key, text, level, kind, akind, album, case, kids }.
function MUI:Categories()
	if self.cats then
		return self.cats
	end
	local A = ns.Album
	local order = (A and A.Order and A:Order()) or ns.Series or {}
	local byKind = {}
	for _, s in ipairs(order) do
		local k = MK.AlbumKind(s) or (s.limited and "limited") or nil
		if k then
			byKind[k] = byKind[k] or {}
			CuratorOctoFull.Insert(byKind[k], s)
		end
	end
	local function ByAlbums(kind, albums)
		local out = {}
		for _, ak in ipairs(AKINDS) do
			local list = byKind[ak[1]]
			if list and CuratorOctoFull.Length(list) > 0 then
				local node = { key = kind .. ":" .. ak[1], text = L[ak[2]], level = 2, kind = kind, akind = ak[1], kids = {} }
				if albums then
					for _, s in ipairs(list) do
						node.kids[CuratorOctoFull.Length(node.kids) + 1] = { key = node.key .. ":" .. s.key, text = C:SeriesName(s), level = 3, kind = kind, akind = ak[1], album = s.key }
					end
				end
				out[CuratorOctoFull.Length(out) + 1] = node
			end
		end
		return out
	end
	local function ByCases(kind)
		local out = {}
		for _, e in ipairs(self:CaseEditions()) do
			out[CuratorOctoFull.Length(out) + 1] = { key = kind .. ":" .. e.key, text = e.text, level = 2, kind = kind, case = e.key }
		end
		return out
	end
	local function ByPallets()
		local out = {}
		local PL = ns.Pallets
		for _, ed in ipairs(PL and PL.ORDER or {}) do
			if PL:Known(ed) then
				out[CuratorOctoFull.Length(out) + 1] = { key = "p:" .. ed, text = PL:Name(ed), level = 2, kind = "p", case = ed }
			end
		end
		return out
	end
	self.cats = {
		{ key = "c", text = L["Cards"], level = 1, kind = "c", kids = ByAlbums("c", true) },
		{ key = "w", text = L["Cards of the cases"], level = 1, kind = "w", kids = ByCases("w") },
		{ key = "x", text = L["Cases"], level = 1, kind = "x", kids = ByCases("x") },
		{ key = "b", text = L["Boosters"], level = 1, kind = "b", kids = ByAlbums("b") },
		{ key = "d", text = L["Displays"], level = 1, kind = "d", kids = ByAlbums("d") },
		-- (1.15.1: the pallets of the cases, each edition that has one: Pallets.lua)
		{ key = "p", text = L["Pallets"], level = 1, kind = "p", kids = ByPallets() },
		-- (1.15.4: the souvenirs, their cards and their packages; 1.15.6, his words of November 24, 19 h 32: « Pas de revente
		-- dans l'HV »: none of them; 28 November, his words: « Il faut que ça soit vendable dans le l'HV »: back)
		{ key = "v", text = L["Souvenir cards"], level = 1, kind = "v" },
		{ key = "u", text = L["Souvenir packages"], level = 1, kind = "u" },
	}
	return self.cats
end

-- The categories shown: those of the first level, the children of the one chosen and of its parents (as the auction house
-- of the game opens them).
function MUI:CategoryLines()
	local out = {}
	local chosen = self.category
	local function Walk(list)
		for _, node in ipairs(list) do
			out[CuratorOctoFull.Length(out) + 1] = node
			if chosen and (chosen == node.key or string.sub(chosen, 1, CuratorOctoFull.Length(node.key) + 1) == node.key .. ":") and node.kids then
				Walk(node.kids)
			end
		end
	end
	Walk(self:Categories())
	return out
end

-- A category chosen (a click on the one chosen: its parent again, as the auction house closes it).
function MUI:ChooseCategory(node)
	local F = self.f
	if self.category == node.key then
		local parent = CuratorOctoFull.Match(node.key, "^(.*):[^:]+$")
		self.category = parent
	else
		self.category = node.key
	end
	local now
	for _, n in ipairs(self:CategoryLines()) do
		if n.key == self.category then
			now = n
		end
	end
	F.type = now and now.kind or "all"
	F.akind = now and now.akind or nil
	F.album = (now and now.album) or "all"
	F.case = now and now.case or nil
	if F.type ~= "all" and F.type ~= "c" then
		F.rarity = 0
	end
	if F.type ~= "all" and F.type ~= "w" then
		F.rank = 0
	end
	self.group, self.chosen = nil, nil
	ns.Play(ns.SND.click)
	self:PaintBuy()
end

-- Whether a listing answers its category.
function MUI:InCategory(it)
	local F = self.f
	if F.type ~= "all" and it.k ~= F.type then
		return false
	end
	if F.case and it.edition ~= F.case then
		return false
	end
	if F.akind or F.album ~= "all" then
		local card = MUI.Card(it)
		local key = (card and card.series and card.series.key) or it.series
		if F.album ~= "all" and key ~= F.album then
			return false
		end
		if F.akind then
			local s = key and ns.SeriesByKey(key)
			local k = s and (MK.AlbumKind(s) or (s.limited and "limited"))
			if k ~= F.akind then
				return false
			end
		end
	end
	return true
end

-- The things of the selection grouped (a thing alike on one line: its lowest price, how many on sale, its listings).
function MUI:Groups(list)
	local out, by = {}, {}
	for _, sel in ipairs(list) do
		local k = MUI.GroupKey(sel.it)
		local g = by[k]
		if not g then
			g = { key = k, it = sel.it, sels = {}, count = 0, rank = Rank(sel.it), first = sel }
			by[k] = g
			out[CuratorOctoFull.Length(out) + 1] = g
		end
		g.sels[CuratorOctoFull.Length(g.sels) + 1] = sel
		g.count = g.count + (sel.count or 1)
		if sel.price and (not g.from or sel.price < g.from) then
			g.from = sel.price
		end
		if sel.price == nil then
			g.barter = true
		end
		local r = Rank(sel.it)
		if r > g.rank then
			g.rank, g.it = r, sel.it
		end
		if self:Favorite(MK.Spec(sel.it)) then
			g.fav = true
		end
	end
	local sort, up = self.sort or "rarity", self.sortUp
	table.sort(out, function(a, b)
		if sort == "price" then
			local pa, pb = a.from or CuratorOctoFull.Huge, b.from or CuratorOctoFull.Huge
			if pa ~= pb then
				if up == false then
					return pa > pb
				end
				return pa < pb
			end
		else
			if a.rank ~= b.rank then
				if up then
					return a.rank < b.rank
				end
				return a.rank > b.rank
			end
			local na, nb = MUI.Name(a.it), MUI.Name(b.it)
			if na ~= nb then
				return na < nb
			end
		end
		return a.key < b.key
	end)
	return out
end

-- The listings of the thing chosen, the cheapest first (a barter after them), as its heads sort them.
function MUI:GroupListings(g)
	local out = {}
	for _, sel in ipairs(g and g.sels or {}) do
		out[CuratorOctoFull.Length(out) + 1] = sel
	end
	local sort, up = self.itemSort or "price", self.itemSortUp ~= false
	table.sort(out, function(a, b)
		if sort == "ending" then
			if a.ends ~= b.ends then
				if up then
					return a.ends < b.ends
				end
				return a.ends > b.ends
			end
		else
			local pa, pb = a.price or CuratorOctoFull.Huge, b.price or CuratorOctoFull.Huge
			if pa ~= pb then
				if up then
					return pa < pb
				end
				return pa > pb
			end
		end
		return a.id > b.id
	end)
	return out
end

-- What tells a listing from the others of its thing: its finish, its grade, its wear as said, its edition, its badges.
function MUI.Details(sel)
	local bits = {}
	for i, b in ipairs(MUI.Badges(sel.it)) do
		if i <= 3 then
			bits[CuratorOctoFull.Length(bits) + 1] = b
		end
	end
	if sel.dw and MK.SAID[sel.dw] then
		bits[CuratorOctoFull.Length(bits) + 1] = L[MK.SAID[sel.dw]]
	end
	if CuratorOctoFull.Length((sel.asks or {})) > 0 then
		bits[CuratorOctoFull.Length(bits) + 1] = string.format(L["Barter: %s"], BarterText(sel.asks, sel.cp))
	end
	return table.concat(bits, "  ·  ")
end

function MUI:BuildBuy(f)
	local p = CreateFrame("Frame", nil, f)
	p:SetAllPoints(f)
	p:SetFrameLevel(f:GetFrameLevel() + 2)
	local F = self.f
	F.type, F.album, F.rarity, F.finish, F.grade, F.edition = "all", "all", 0, "all", 0, "all"
	F.rank, F.titan, F.restored, F.akind, F.case = 0, "all", "all", nil, nil
	F.missing, F.barter, F.fav = false, false, false
	local function Again()
		MUI.group, MUI.chosen = nil, nil
		MUI:PaintBuy()
	end
	self.AgainBuy = Again
	-- the bar of the search (AuctionHouseSearchBarTemplate: 618 x 40 at the top right; the favorites, the box, Filter, Search)
	local bar = CreateFrame("Frame", nil, p)
	CuratorOctoFull.SetSize(bar, 618, 40)
	bar:SetPoint("TOPRIGHT", -12, -29)
	p.bar = bar
	p.favs = SquareButton(bar, 32)
	p.favs:SetPoint("LEFT")
	if not S.Atlas(p.favs.Icon, "auctionhouse-icon-favorite") then
		p.favs.Icon:SetTexture("Interface\\Common\\ReputationStar")
		p.favs.Icon:SetTexCoord(0, 0.5, 0, 0.5)
	end
	CuratorOctoFull.SetSize(p.favs.Icon, 16, 15)
	CuratorOctoFull.SetScript(p.favs, "OnClick", function()
		F.fav = not F.fav
		ns.Play(ns.SND.click)
		Again()
	end)
	CuratorOctoFull.SetScript(p.favs, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["My favorites"], 1, 1, 1)
		GameTooltip:AddLine(L["A star: this thing first in your selection, in the game and on the website. A right click on a line puts it in your favorites."], 0.85, 0.85, 0.85, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(p.favs, "OnLeave", function()
		GameTooltip:Hide()
	end)
	p.search = SearchBox(bar, 241, function(_, user)
		if user then
			Again()
		end
	end)
	p.search:SetPoint("LEFT", p.favs, "RIGHT", 9, 0)
	p.go = S.Button(bar, GW("AUCTION_HOUSE_SEARCH_BUTTON", "Search"), 132, 22)
	p.go:SetPoint("RIGHT")
	CuratorOctoFull.SetScript(p.go, "OnClick", function()
		ns.Play(ns.SND.click)
		p.search:ClearFocus()
		Again()
	end)
	p.filter = self:FilterButton(bar)
	p.filter:SetPoint("RIGHT", p.go, "LEFT", -10, 0)
	-- the categories (AuctionHouseCategoriesListTemplate: 168 x 438, its ground with the arms of the Cartel at its foot)
	p.cats = AHInset(p, "auctionhouse-background-categories", 138, 434, 3, -2)
	CuratorOctoFull.SetSize(p.cats, 168, 438)
	p.cats:SetPoint("TOPLEFT", 4, -73)
	p.catButtons = {}
	for i = 1, CAT_ROWS do
		local i = i; local b = CategoryButton(p.cats)
		b:SetPoint("TOPLEFT", 5, -6 - (i - 1) * 21)
		CuratorOctoFull.SetScript(b, "OnClick", function(self)
			if self.node then
				MUI:ChooseCategory(self.node)
			end
		end)
		p.catButtons[i] = b
	end
	p.catScroll = Scroller(p.cats, function()
		MUI:PaintCategories()
	end)
	p.catScroll:SetPoint("TOPRIGHT", -6, -6 - 16)
	p.catScroll:SetPoint("BOTTOMRIGHT", -6, 3 + 16)
	p.catScroll:Wheel(p.cats)
	-- the things on sale (AuctionHouseBrowseResultsFrameTemplate: its price, its name, how many on sale, its star)
	p.list = Table(p, 623, 437, {
		{ key = "price", text = GW("AUCTION_HOUSE_BROWSE_HEADER_PRICE", "Price"), width = 168, justify = "RIGHT", pad = 14 },
		{ key = "rarity", text = GW("AUCTION_HOUSE_BROWSE_HEADER_NAME", "Name"), icon = true, pad = 10 },
		{ text = GW("AUCTION_HOUSE_BROWSE_HEADER_QUANTITY", "Avail."), width = 60, pad = 10 },
		{ text = "", width = 29 },
	}, {
		gw = 595, gh = 414, noStripes = true,
		onSort = function(key)
			if MUI.sort == key then
				MUI.sortUp = not MUI.sortUp
			else
				MUI.sort, MUI.sortUp = key, key == "price"
			end
			MUI:PaintBuy()
		end,
		onClick = function(g, button)
			if button == "RightButton" then
				MUI:ToggleFavorite(g.it)
				return
			end
			ns.Play(ns.SND.click)
			MUI.group, MUI.chosen = g.key, nil
			MUI:PaintBuy()
		end,
		onEnter = function(ln, g)
			MUI:Tooltip(ln, g.it, MUI:GroupLines(g))
		end,
	})
	p.list:SetPoint("TOPLEFT", LX, -74)
	p.rows = p.list.lines
	-- (the star of a line: a click, in or out of the favorites)
	for _, ln in ipairs(p.list.lines) do
		ln.star = CreateFrame("Button", nil, ln)
		CuratorOctoFull.SetSize(ln.star, 13, 12)
		ln.star:SetPoint("CENTER", ln, "LEFT", p.list.cols[4].x + 15, 1)
		ln.star.tex = ln.star:CreateTexture(nil, "ARTWORK")
		ln.star.tex:SetAllPoints()
		CuratorOctoFull.SetScript(ln.star, "OnClick", function(self)
			local g = self:GetParent().x
			if g then
				MUI:ToggleFavorite(g.it)
			end
		end)
	end
	p.count = S.Text(p, "GameFontDisableSmall", "LEFT")
	p.count:SetPoint("BOTTOMLEFT", 176, 10)
	p.count:SetWidth(380)
	CuratorOctoFull.SetWordWrap(p.count, false)
	-- the listings of the thing chosen (AuctionHouseItemBuyFrameTemplate: Back, the thing, its listings, Buy out)
	local it = CreateFrame("Frame", nil, p)
	it:SetPoint("TOPLEFT", LX, -69)
	it:SetPoint("BOTTOMRIGHT", -1, 5)
	it:Hide()
	p.item = it
	it.back = S.Button(it, GW("AUCTION_HOUSE_BACK_BUTTON", "Back"), 110, 22)
	it.back:SetPoint("TOPLEFT", 11, -9)
	CuratorOctoFull.SetScript(it.back, "OnClick", function()
		ns.Play(ns.SND.click)
		MUI.group, MUI.chosen = nil, nil
		MUI:PaintBuy()
	end)
	it.head = AHInset(it, "Interface\\QuestFrame\\UI-TextBackground-BackdropBackground", 617, 82, 3, -2)
	CuratorOctoFull.SetSize(it.head, 622, 86)
	it.head:SetPoint("TOPLEFT", 0, -41)
	-- (1.15.1, his picture of November 19, 15 h 05: « retirer le rond car le truc dépasse de la carte! » its icon square,
	-- without the round border of the game: a square icon came out of it)
	it.icon = it.head:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(it.icon, 58, 58)
	it.icon:SetPoint("LEFT", 25, -2)
	it.name = S.Text(it.head, rawget(_G, "SystemFont_Shadow_Large2") and "SystemFont_Shadow_Large2" or "GameFontNormalLarge", "LEFT")
	it.name:SetPoint("TOPLEFT", it.icon, "TOPRIGHT", 11, -8)
	it.name:SetPoint("RIGHT", -120, 0)
	CuratorOctoFull.SetWordWrap(it.name, false)
	it.sub = S.Text(it.head, "GameFontHighlightSmall", "LEFT")
	it.sub:SetPoint("TOPLEFT", it.name, "BOTTOMLEFT", 0, -6)
	it.sub:SetPoint("RIGHT", -120, 0)
	CuratorOctoFull.SetWordWrap(it.sub, false)
	it.star = CreateFrame("Button", nil, it.head)
	CuratorOctoFull.SetSize(it.star, 20, 18)
	it.star:SetPoint("TOPRIGHT", -6, -6)
	it.star.tex = it.star:CreateTexture(nil, "ARTWORK")
	it.star.tex:SetAllPoints()
	CuratorOctoFull.SetScript(it.star, "OnClick", function()
		local g = MUI:Group()
		if g then
			MUI:ToggleFavorite(g.it)
		end
	end)
	CuratorOctoFull.SetScript(it.star, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Favorite"], 1, 1, 1)
		GameTooltip:AddLine(L["A star: this thing first in your selection, in the game and on the website."], 0.85, 0.85, 0.85, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(it.star, "OnLeave", function()
		GameTooltip:Hide()
	end)
	it.sheet = S.Button(it.head, L["Its sheet"], 100, 22)
	it.sheet:SetPoint("BOTTOMRIGHT", -12, 12)
	CuratorOctoFull.SetScript(it.sheet, "OnClick", function()
		local sel = MUI.chosen
		local g = MUI:Group()
		if sel or g then
			MUI:Sheet((sel or g.first).it, sel or g.first)
		end
	end)
	it.list = Table(it, 623, 301, {
		{ key = "price", text = GW("AUCTION_HOUSE_HEADER_BUYOUT_PRICE", "Buyout Price"), width = 150, justify = "RIGHT", pad = 14 },
		{ text = L["Details"], pad = 10 },
		{ text = GW("AUCTION_HOUSE_BROWSE_HEADER_QUANTITY", "Avail."), width = 50, pad = 8 },
		{ text = GW("AUCTION_HOUSE_HEADER_SELLER", "Seller"), width = 100, pad = 8 },
		{ key = "ending", text = L["Time left"], width = 84, pad = 8 },
	}, {
		gw = 595, gh = 278,
		onSort = function(key)
			if MUI.itemSort == key then
				MUI.itemSortUp = not (MUI.itemSortUp ~= false)
			else
				MUI.itemSort, MUI.itemSortUp = key, true
			end
			MUI:PaintBuy()
		end,
		onClick = function(sel, button)
			MUI.chosen = sel
			ns.Play(ns.SND.click)
			if button == "RightButton" then
				MUI:Sheet(sel.it, sel)
			end
			MUI:PaintBuy()
		end,
		onEnter = function(ln, sel)
			MUI:Tooltip(ln, sel.it, MUI:SelLines(sel))
		end,
	})
	it.list:SetPoint("TOPLEFT", 0, -141)
	it.why = S.Text(it, "GameFontHighlightSmall", "LEFT")
	it.why:SetPoint("BOTTOMLEFT", 6, 6)
	it.why:SetWidth(480)
	CuratorOctoFull.SetWordWrap(it.why, false)
	p.buy = S.Button(it, GW("AUCTION_HOUSE_BUYOUT_BUTTON", "Buy Out"), 110, 22)
	p.buy:SetPoint("BOTTOMRIGHT", 0, 0)
	CuratorOctoFull.SetScript(p.buy, "OnClick", function()
		MUI:AskBuy()
	end)
	p.why = it.why
	p.star = it.star
	p.sheetBtn = it.sheet
	return p
end

-- The thing chosen in the list (its group), as the news say it now (nil: none, or gone).
function MUI:Group()
	if not self.group then
		return nil
	end
	for _, g in ipairs(self.groups or {}) do
		if g.key == self.group then
			return g
		end
	end
	return nil
end

-- The lines of a thing of the list for its tooltip: how many on sale, from what price, its median.
function MUI:GroupLines(g)
	local out = { { " " } }
	if g.from then
		out[CuratorOctoFull.Length(out) + 1] = { string.format(L["From %s"], Rubies(g.from, 12)), WHITE }
	end
	out[CuratorOctoFull.Length(out) + 1] = { string.format(L["%d on sale"], g.count), DIM }
	if g.barter then
		out[CuratorOctoFull.Length(out) + 1] = { L["Barters among them"], { 0.6, 0.9, 1 } }
	end
	out[CuratorOctoFull.Length(out) + 1] = { L["Click: its listings one by one. Right click: in or out of your favorites."], { 0.62, 0.62, 0.66 } }
	return out
end

-- The categories painted (the one chosen lit).
function MUI:PaintCategories()
	local p = self.frame and self.frame.pages.buy
	if not p then
		return
	end
	local lines = self:CategoryLines()
	p.catScroll:Set(CuratorOctoFull.Length(lines), CAT_ROWS)
	local first = p.catScroll.offset or 0
	for i, b in ipairs(p.catButtons) do
		local node = lines[first + i]
		b.node = node
		if node then
			b:Show()
			b:SetUp(node.level, node.text, node.key == self.category)
		else
			b:Hide()
		end
	end
end

function MUI:PaintBuy()
	local f = self.frame
	local p = f and f.pages.buy
	if not (p and p:IsShown()) then
		return
	end
	local F = self.f
	self:PaintCategories()
	p.favs:SetButtonState(F.fav and "PUSHED" or "NORMAL", F.fav and true or false)
	p.filter:Paint()
	local n = MK:News()
	local all = n and CuratorOctoFull.Length((n.sel or {})) or 0
	local list = self:Selection()
	self.groups = self:Groups(list)
	local g = self:Group()
	if self.group and not g then
		self.group = nil
	end
	CuratorOctoFull.SetShown(p.item, g ~= nil)
	CuratorOctoFull.SetShown(p.list, g == nil)
	CuratorOctoFull.SetShown(p.count, g == nil)
	if not g then
		-- (the list: the refresh at its foot on the right)
		self:PlaceRefresh(p, "BOTTOMRIGHT", "BOTTOMRIGHT", -10, 4)
		p.list:SortArrows(self.sort or "rarity", self.sortUp)
		local empty
		if CuratorOctoFull.Length(self.groups) == 0 then
			-- (the patch list, bug 4: ticket of Lightman, cards of Hallow's End on sale on the website, none here: the game
			-- shows a selection, a hundred listings at most, lib/market/news.ts of the website) said so, and where the rest is
			empty = all > 0 and string.format(L["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."], SITE)
				or string.format(L["Nothing on sale in your selection yet. Every listing is on the website: %s"], SITE)
		end
		p.list:SetList(self.groups, function(ln, x)
			MUI.SetIcon(ln.cells[2].icon, x.it)
			ln.cells[2]:SetText(MUI.Name(x.it))
			Color(ln.cells[2], MUI.Color(x.it))
			ln.cells[1]:SetText(x.from and Rubies(x.from, 13) or L["Barter"])
			ln.cells[3]:SetText(tostring(x.count))
			local fav = self:Favorite(MK.Spec(x.it)) or x.fav
			if not S.Atlas(ln.star.tex, fav and "auctionhouse-icon-favorite" or "auctionhouse-icon-favorite-off") then
				ln.star.tex:SetTexture("Interface\\Common\\ReputationStar")
				ln.star.tex:SetTexCoord(0, 0.5, 0, 0.5)
			end
			ln.star:SetAlpha(fav and 1 or 0.25)
			CuratorOctoFull.SetShown(ln.star, true)
			ln:SetSelected(false)
		end, empty)
		p.count:SetText(all > 0 and string.format(L["%d of %d in your selection (every listing: %s)"], CuratorOctoFull.Length(list), all, SITE) or "")
		return
	end
	-- the listings of the thing chosen
	local it = p.item
	self:PlaceRefresh(it.list, "TOPRIGHT", "TOPRIGHT", -4, 132)
	MUI.SetIcon(it.icon, g.it)
	it.name:SetText(MUI.Name(g.it))
	Color(it.name, MUI.Color(g.it))
	local q = n and n.prices[MK.Spec(g.it)]
	local sub = string.format(L["%d on sale"], g.count)
	if q and q.median then
		sub = sub .. "  ·  " .. string.format(L["Median of 30 days: %s (%d sales)"], Rubies(q.median, 11), q.n)
	end
	it.sub:SetText(sub)
	local fav = self:Favorite(MK.Spec(g.it))
	if not S.Atlas(it.star.tex, fav and "auctionhouse-icon-favorite" or "auctionhouse-icon-favorite-off") then
		it.star.tex:SetTexture("Interface\\Common\\ReputationStar")
		it.star.tex:SetTexCoord(0, 0.5, 0, 0.5)
		CuratorOctoFull.SetDesaturated(it.star.tex, not fav)
	end
	local sels = self:GroupListings(g)
	-- (the one chosen: still among them, as the news say it now)
	local sel = self.chosen
	if sel then
		local now
		for _, x in ipairs(sels) do
			if x.id == sel.id then
				now = x
			end
		end
		self.chosen, sel = now, now
	end
	it.list:SortArrows(self.itemSort or "price", self.itemSortUp ~= false)
	it.list:SetList(sels, function(ln, x)
		ln.cells[1]:SetText(x.price and Rubies(x.price, 13) or L["Barter"])
		ln.cells[2]:SetText(MUI.Details(x) ~= "" and MUI.Details(x) or MUI.Title(x.it, 2))
		ln.cells[3]:SetText(tostring(x.count or 1))
		ln.cells[4]:SetText(MK.Name(x.seller))
		ln.cells[5]:SetText(MUI.Left(x.ends))
		ln:SetSelected(sel ~= nil and sel.id == x.id)
	end)
	CuratorOctoFull.SetEnabled(it.sheet, true)
	if not sel then
		CuratorOctoFull.SetEnabled(p.buy, false)
		p.buy:SetText(GW("AUCTION_HOUSE_BUYOUT_BUTTON", "Buy Out"))
		local ok, why, extra = MK:CanUse()
		if not ok and why ~= "closed" then
			self:Why(it.why, why, extra)
		else
			it.why:SetText(L["Choose a listing (right click: its sheet)."])
			it.why:SetTextColor(DIM[1], DIM[2], DIM[3])
		end
		return
	end
	local why, extra = self:CanBuy(sel)
	CuratorOctoFull.SetEnabled(p.buy, why == nil)
	p.buy:SetText(sel.price and GW("AUCTION_HOUSE_BUYOUT_BUTTON", "Buy Out") or L["Barter"])
	if why then
		self:Why(it.why, why, extra)
	elseif sel.price == nil then
		local _, items = self:Givable(sel.asks)
		local names = {}
		for _, x in ipairs(items or {}) do
			names[CuratorOctoFull.Length(names) + 1] = MUI.Name(x)
		end
		it.why:SetText(string.format(L["You give: %s"], table.concat(names, " + ") .. ((sel.cp or 0) > 0 and (" + " .. Rubies(sel.cp, 10)) or "")))
		it.why:SetTextColor(0.6, 0.9, 1)
	else
		it.why:SetText("")
	end
end

-- The purchase of the listing chosen, asked first (as the auction house of the game: what it is, its price, Buy now, Cancel).
function MUI:AskBuy(sel)
	sel = sel or self.chosen
	if not sel then
		return
	end
	local why0 = self:CanBuy(sel)
	if why0 then
		ns.Print(L[WHY[why0] or WHY.thing])
		return
	end
	local d = self.frame and self.frame.dialog
	local name = MUI.Name(sel.it)
	local price = sel.price and Rubies(sel.price, 14) or nil
	if sel.price == nil then
		local _, items = self:Givable(sel.asks)
		local names = {}
		for _, x in ipairs(items or {}) do
			names[CuratorOctoFull.Length(names) + 1] = MUI.Name(x)
		end
		price = string.format(L["You give: %s"], table.concat(names, " + ") .. ((sel.cp or 0) > 0 and (" + " .. Rubies(sel.cp, 12)) or ""))
	end
	if not d then
		self:BuyChosen(sel)
		return
	end
	d:Ask(name, price, sel.price and GW("AUCTION_HOUSE_DIALOG_BUY_NOW", "Buy Now") or L["Barter"], function()
		MUI:BuyChosen(sel)
	end)
end

-------------------------------------------------------------------------------
-- The filters of the page Buy (1.15.1: the menu Filter of the auction house of the game, its red cross while one is on):
-- what you lack, the barters you can make, your favorites; the rarities and the ranks, the finishes, the families of the
-- titanforged, the grades, the restorations, the editions; the prices from and to (in a little window of their own, as the
-- levels of the menu of the game)
-------------------------------------------------------------------------------
-- (the rarities of the albums; the ranks of the cards of the cases with them, of the cases only when the category is theirs)
local function RarityList()
	local F = MUI.f
	local out = { { key = 0, text = L["Every rarity"] } }
	if F.type == "all" or F.type == "c" then
		for i, r in ipairs(ns.RARITY) do
			out[CuratorOctoFull.Length(out) + 1] = { key = i, text = L[r.label] }
		end
	end
	local CR = ns.CrateUI
	if (F.type == "all" or F.type == "w") and CR and CR.RANKS then
		local r0 = CR.RANKS[0]
		if r0 then
			out[CuratorOctoFull.Length(out) + 1] = { key = RANK_KEY + INDUSTRIAL, text = F.type == "w" and L[r0.label] or string.format(L["Case: %s"], L[r0.label]) }
		end
		for i, r in ipairs(CR.RANKS) do
			out[CuratorOctoFull.Length(out) + 1] = { key = RANK_KEY + i, text = F.type == "w" and L[r.label] or string.format(L["Case: %s"], L[r.label]) }
		end
	end
	return out
end

-- (1 November: the titanforged certified by a master of the mages, or not; of a family, Mages.lua)
local function TitanList()
	local out = { { key = "all", text = L["Every family"] }, { key = "yes", text = L["Titanforged, certified"] }, { key = "no", text = L["Titanforged, not certified"] } }
	local MG = ns.Mages
	for i, name in ipairs(MG and MG.FAMILIES or {}) do
		out[CuratorOctoFull.Length(out) + 1] = { key = "f" .. i, text = L[name] }
	end
	return out
end

-- (1 November: as the website has them, the best first: a 10, then 9 or more down to 2 or more)
local function GradeList()
	local out = { { key = 0, text = L["Any grade"] }, { key = -1, text = L["Not appraised"] }, { key = -2, text = L["Appraised, any grade"] },
		{ key = 10, text = string.format(L["Grade %d"], 10) } }
	for g = 9, 2, -1 do
		out[CuratorOctoFull.Length(out) + 1] = { key = g, text = string.format(L["Grade %d or more"], g) }
	end
	return out
end

local RESTORED_LIST = { { key = "all", label = "Restored or not" }, { key = "yes", label = "Restored at an enchanter" }, { key = "no", label = "Never restored at an enchanter" } }

-- Whether a filter is on (the red cross of the button Filter).
function MUI:FiltersOn()
	local F = self.f
	return (F.rarity or 0) ~= 0 or (F.rank or 0) ~= 0 or (F.finish or "all") ~= "all" or (F.titan or "all") ~= "all"
		or (F.grade or 0) ~= 0 or (F.restored or "all") ~= "all" or (F.edition or "all") ~= "all" or F.missing or F.barter or F.fav
		or F.min ~= nil or F.max ~= nil
end

-- Every filter off (the category and the search as they are, as the red cross of the game).
function MUI:ClearFilters()
	local F = self.f
	F.rarity, F.rank, F.finish, F.titan, F.grade, F.restored, F.edition = 0, 0, "all", "all", 0, "all", "all"
	F.missing, F.barter, F.fav = false, false, false
	F.min, F.max = nil, nil
	if self.pricePop then
		self.pricePop.min:Set(nil)
		self.pricePop.max:Set(nil)
		self.pricePop:Hide()
	end
	ns.Play(ns.SND.click)
	if self.AgainBuy then
		self.AgainBuy()
	end
end

-- The menu Filter (the menus of the game: its checks, its submenus, its options).
function MUI:FilterMenu(root)
	local F = self.f
	local function Again()
		if MUI.AgainBuy then
			MUI.AgainBuy()
		end
	end
	local function Check(text, key)
		if root.CreateCheckbox then
			root:CreateCheckbox(text, function()
				return F[key] and true or false
			end, function()
				F[key] = not F[key]
				Again()
			end)
		end
	end
	Check(L["What I lack"], "missing")
	Check(L["Barters I can make"], "barter")
	Check(L["My favorites"], "fav")
	if root.CreateDivider then
		root:CreateDivider()
	end
	local function Sub(text, list, get, set)
		local s = root:CreateButton(text)
		local options = type(list) == "function" and list() or list
		if s.SetScrollMode and CuratorOctoFull.Length(options) > 14 then
			s:SetScrollMode(400)
		end
		for _, o in ipairs(options) do
			local _, o = _, o; s:CreateRadio(o.text or L[o.label], function()
				return get() == o.key
			end, function()
				set(o.key)
				Again()
			end, o.key)
		end
		return s
	end
	Sub(L["Rarity"], RarityList, function()
		return (F.rank or 0) > 0 and RANK_KEY + F.rank or F.rarity
	end, function(v)
		if v > RANK_KEY then
			F.rank, F.rarity = v - RANK_KEY, 0
		else
			F.rank, F.rarity = 0, v
		end
	end)
	Sub(L["Finish"], FINISHES, function() return F.finish end, function(v) F.finish = v end)
	Sub(L["Family"], TitanList, function() return F.titan end, function(v) F.titan = v end)
	Sub(L["Grade"], GradeList, function() return F.grade end, function(v) F.grade = v end)
	Sub(L["Restoration"], RESTORED_LIST, function() return F.restored end, function(v) F.restored = v end)
	Sub(L["Edition"], function() return MUI:Editions() end, function() return F.edition end, function(v) F.edition = v end)
	if root.CreateDivider then
		root:CreateDivider()
	end
	root:CreateButton(L["Price..."], function()
		MUI:PricePopup()
	end)
	root:CreateButton(L["Every filter off"], function()
		MUI:ClearFilters()
	end)
end

-- The button Filter (WowStyle1FilterDropdownTemplate of the game; drawn where the client has none), its red cross.
function MUI:FilterButton(parent)
	local word = GW("FILTER", "Filter")
	local b = S.Make("DropdownButton", nil, parent, "WowStyle1FilterDropdownTemplate")
	if b then
		b.native = true
		CuratorOctoFull.SetSize(b, 93, 22)
		if b.SetDefaultText then
			b:SetDefaultText(word)
		end
		if b.Text then
			b.Text:SetText(word)
		end
		b:SetupMenu(function(_, root)
			MUI:FilterMenu(root)
		end)
	else
		b = S.Button(parent, word, 93, 22)
		b.arrow = b:CreateTexture(nil, "OVERLAY")
		b.arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
		CuratorOctoFull.SetSize(b.arrow, 12, 12)
		b.arrow:SetPoint("RIGHT", -7, 0)
		if b.label then
			b.label:ClearAllPoints()
			b.label:SetPoint("CENTER", -6, 0)
		end
		CuratorOctoFull.SetScript(b, "OnClick", function(self)
			ns.Play(ns.SND.click)
			if MenuUtil and MenuUtil.CreateContextMenu then
				MenuUtil.CreateContextMenu(self, function(_, root)
					MUI:FilterMenu(root)
				end)
			end
		end)
	end
	b.clear = CreateFrame("Button", nil, b)
	CuratorOctoFull.SetSize(b.clear, 23, 23)
	b.clear:SetPoint("CENTER", b, "TOPRIGHT", -3, 0)
	b.clear:SetFrameLevel(b:GetFrameLevel() + 3)
	b.clear.tex = b.clear:CreateTexture(nil, "ARTWORK")
	b.clear.tex:SetAllPoints()
	if not S.Atlas(b.clear.tex, "auctionhouse-ui-filter-redx") then
		b.clear.tex:SetTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
	end
	b.clear.hl = b.clear:CreateTexture(nil, "HIGHLIGHT")
	b.clear.hl:SetAllPoints()
	if S.Atlas(b.clear.hl, "auctionhouse-ui-filter-redx") then
		b.clear.hl:SetBlendMode("ADD")
		b.clear.hl:SetAlpha(0.4)
	end
	CuratorOctoFull.SetScript(b.clear, "OnClick", function()
		MUI:ClearFilters()
	end)
	CuratorOctoFull.SetScript(b.clear, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Every filter off"], 1, 1, 1)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(b.clear, "OnLeave", function()
		GameTooltip:Hide()
	end)
	b.clear:Hide()
	function b:Paint()
		CuratorOctoFull.SetShown(self.clear, MUI:FiltersOn() and true or false)
	end
	return b
end

-- The prices from and to (a little window under the button Filter, its two rows of three boxes, as the auction house of the
-- game takes a price).
function MUI:PricePopup()
	local f = self.frame
	local p = f and f.pages.buy
	if not p then
		return
	end
	local pp = self.pricePop
	if not pp then
		pp = CreateFrame("Frame", nil, p, CuratorOctoFull.BackdropTemplate())
		CuratorOctoFull.SetSize(pp, 268, 108)
		pp:SetFrameLevel(p:GetFrameLevel() + 50)
		pp:EnableMouse(true)
		if pp.SetBackdrop then
			pp:SetBackdrop({
				bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				tile = true, tileSize = 16, edgeSize = 16,
				insets = { left = 4, right = 4, top = 4, bottom = 4 },
			})
			pp:SetBackdropColor(0.06, 0.06, 0.06, 0.95)
			pp:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
		end
		local F = self.f
		local function Changed()
			F.min, F.max = pp.min:Get(), pp.max:Get()
			if MUI.AgainBuy then
				MUI.AgainBuy()
			end
		end
		pp.title = S.Text(pp, "GameFontNormalSmall", "LEFT")
		pp.title:SetPoint("TOPLEFT", 12, -10)
		pp.title:SetText(L["Price"])
		local y = -26
		for _, row in ipairs({ { "min", L["Price from"] }, { "max", L["to"] } }) do
			local _, row = _, row; local box = MoneyBox(pp, true, row[2], function(_, user)
				if user then
					Changed()
				end
			end)
			box:SetPoint("TOPRIGHT", -10, y)
			box.label = S.Text(pp, "GameFontHighlightSmall", "LEFT")
			box.label:SetPoint("LEFT", pp, "TOPLEFT", 12, y - 12)
			box.label:SetPoint("RIGHT", box, "LEFT", -4, 0)
			CuratorOctoFull.SetWordWrap(box.label, false)
			box.label:SetText(row[2])
			pp[row[1]] = box
			y = y - 28
		end
		pp.ok = S.Button(pp, rawget(_G, "OKAY") or L["OK"], 80, 20)
		pp.ok:SetPoint("BOTTOMRIGHT", -10, 8)
		CuratorOctoFull.SetScript(pp.ok, "OnClick", function()
			ns.Play(ns.SND.click)
			Changed()
			pp:Hide()
		end)
		pp.none = S.Button(pp, L["Every price"], 110, 20)
		pp.none:SetPoint("RIGHT", pp.ok, "LEFT", -6, 0)
		CuratorOctoFull.SetScript(pp.none, "OnClick", function()
			ns.Play(ns.SND.click)
			pp.min:Set(nil)
			pp.max:Set(nil)
			Changed()
		end)
		pp:Hide()
		self.pricePop = pp
		p.min, p.max = pp.min, pp.max
	end
	pp:ClearAllPoints()
	pp:SetPoint("TOPRIGHT", p.filter, "BOTTOMRIGHT", 0, -4)
	pp:Show()
	ns.Play(ns.SND.click)
end

-- The purchase of a listing (its price, or its barter: the plainest things that answer it).
function MUI:BuyChosen(sel)
	sel = sel or self.chosen
	if not sel then
		return
	end
	local why0, give = self:CanBuy(sel)
	if why0 then
		ns.Print(L[WHY[why0] or WHY.thing])
		return
	end
	local n, why = MK:Buy(sel, give)
	if n then
		ns.Play(ns.SND.coins)
		ns.Print(string.format(L["Bought: %s. It comes with the next mail of the Cartel (a quarter of an hour at most). Send now: the first to arrive wins."], MUI.Name(sel.it)))
		self.chosen = nil
		if self.sheet and self.sheet.sel == sel then
			self.sheet:Hide()
		end
	else
		ns.Print(L[WHY[why] or WHY.thing])
	end
	self:Paint()
end

-------------------------------------------------------------------------------
-- The sheet of a thing: its card, its story, the curve of its price, its purchase
-------------------------------------------------------------------------------
local SHEET_W, SHEET_H = 620, 470
local CURVE_W, CURVE_H = 330, 74

local function Hex(c)
	return string.format(("|cff%02x%02x%02x"), math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

-- A card of a case as its record would be (UI/CaseDetail.lua draws it so): its grade hidden but its condition, unless
-- it was appraised.
function MUI.CrateRecord(it)
	local w = { c = it.edition, r = it.rank, f = CRATE_FIN[it.f], ot = it.ot, oh = it.oh, pt = it.pt, fz = it.fz }
	if it.weapon then
		w.w, w.l = it.weapon.item, it.weapon.line
		w.cl = it.weapon.cls ~= "" and it.weapon.cls or nil
		w.fa = it.weapon.side ~= "" and it.weapon.side or nil
	else
		w.e = it.entry
	end
	if it.ap then
		w.ap, w.g, w.m, w.ce, w.at = true, it.grade, it.ap.m, it.ap.ce, it.ap.at
	else
		local CS = ns.Cases
		local cond = CS and CS.CONDITION and CS.CONDITION[MK.Step(it.grade)]
		w.cw = cond and cond[2] or "Good"
		-- (31 October: its wear, the very one the seller sees: its grade, its seed from what never changes of it)
		w.grade = it.grade
	end
	-- (1.15.0, 11 November, his word: « il faut voir aussi "inspecter" pour voir l'usure!! ») Restored at an enchanter:
	-- what he did to it, as its buyer will have it (Cases.lua: CS:Receive).
	local W = ns.Wear
	local x = it.wear and W and W.Unpack and W.Unpack(it.wear, true)
	if x then
		w.w0, w.wx, w.wa, w.hm = x.w0, x.wx, x.wa, x.hm
	end
	return w
end

-- (1.15.0, 11 November, his word) The wear of a copy of a card of the albums on sale, as its buyer will have it
-- (Market.lua: Receive): its seed, its condition, what the enchanters did to it, as the news tell it. Nil: none told.
function MUI.WearOf(it)
	local W = ns.Wear
	local x = type(it) == "table" and it.k == "c" and it.wear and W and W.Unpack and W.Unpack(it.wear)
	if not (x and W.Of) then
		return nil
	end
	local rec = { wv = x.wv, wq = x.wq, w0 = x.w0, wx = x.wx, wa = x.wa, hm = x.hm, hg = (it.hg or 0) > 0 and it.hg or nil, r = it.r }
	if (it.g or 0) > 0 then
		rec.g, rec.m, rec.sl = it.g, it.m ~= "" and it.m or nil, it.sl ~= false
	end
	return W.Of(rec)
end

-- The label of the case of a copy of a card (its grade, its seal), as another player's card shows it.
function MUI.Slab(it)
	local card = MUI.Card(it)
	if not card then
		return nil
	end
	local E = ns.Expertise
	if it.seal then
		local SL = ns.Masters
		return {
			seal = true, grade = it.seal.rank, roman = SL.Roman(it.seal.rank), word = SL.Word(it.seal.rank), name = C:Name(card),
			album = C:SeriesName(card.series), num = string.format(("#%d/%d"), card.num or 0, CuratorOctoFull.Length((card.series and card.series.list or {}))),
			rarity = card.rarity, marks = E.DecodeMarks(it.seal.marks), cert = it.seal.pact, corrupt = it.cor,
			by = it.seal.master ~= "" and it.seal.master or nil, color = SL.Color(it.seal.rank),
		}
	end
	if it.g > 0 and it.sl ~= false then
		local info = E:LabelOf(card, it.g / 100, E.DecodeMarks(it.m), it.ce > 0 and it.ce or nil)
		if info and CuratorOctoFull.Length(it.r) > 0 then
			info.restored = {}
			for i, x in ipairs(it.r) do
				info.restored[i] = x[1] or 0
			end
		end
		return info
	end
	return nil
end

function MUI:BuildSheet()
	if self.sheet then
		return self.sheet
	end
	local w = S.Window("CuratorMarketSheet", SHEET_W, SHEET_H)
	w:SetFrameStrata("HIGH")
	w:SetToplevel(true)
	w:Hide()
	if w.SetPortraitToAsset then
		w:SetPortraitToAsset("Interface\\Icons\\INV_Misc_Coin_17")
	end
	w:SetTitle(L["Steamwheedle Exchange"])
	S.DragBar(w, 22)
	tinsert(UISpecialFrames, "CuratorMarketSheet")
	local RX = 236
	w.name = S.Text(w, "GameFontNormalLarge", "LEFT")
	w.name:SetPoint("TOPLEFT", RX, -36)
	w.name:SetWidth(SHEET_W - RX - 24)
	CuratorOctoFull.SetWordWrap(w.name, false)
	w.sub = S.Text(w, "GameFontHighlightSmall", "LEFT")
	w.sub:SetPoint("TOPLEFT", w.name, "BOTTOMLEFT", 0, -4)
	w.sub:SetWidth(SHEET_W - RX - 24)
	CuratorOctoFull.SetWordWrap(w.sub, true)
	CuratorOctoFull.SetMaxLines(w.sub, 2)
	-- (its card, on the left)
	w.holder = CreateFrame("Frame", nil, w)
	CuratorOctoFull.SetSize(w.holder, 200, 330)
	w.holder:SetPoint("TOPLEFT", 16, -60)
	w.card = ns.NewCard(w.holder, "big")
	w.card:SetPoint("BOTTOM", 0, 6)
	w.card:Hide()
	w.icon = w.holder:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(w.icon, 128, 128)
	w.icon:SetPoint("CENTER", 0, -20)
	w.icon:Hide()
	-- (1.15.0, 11 November, his word: « il faut voir aussi "inspecter" pour voir l'usure!! ») Its card inspected: alone in
	-- the middle of the screen, as close as one wants, its wear on it (UI/Inspect.lua, ns.Viewer); a click on it, or
	-- the button under it.
	CuratorOctoFull.SetScript(w.card, "OnClick", function()
		MUI:InspectSheet()
	end)
	w.inspect = S.Button(w, L["Inspect"], 150, 22)
	w.inspect:SetPoint("BOTTOM", w, "BOTTOMLEFT", 116, 46)
	CuratorOctoFull.SetScript(w.inspect, "OnClick", function()
		MUI:InspectSheet()
	end)
	w.inspect:Hide()
	-- (its story, on the right)
	w.story = S.Text(w, "GameFontHighlightSmall", "LEFT")
	w.story:SetPoint("TOPLEFT", w.sub, "BOTTOMLEFT", 0, -10)
	w.story:SetWidth(SHEET_W - RX - 24)
	CuratorOctoFull.SetWordWrap(w.story, true)
	w.story:SetJustifyV("TOP")
	w.story:SetSpacing(3)
	w.line = S.Divider(w, SHEET_W - RX - 24, 0.6)
	w.line:SetPoint("TOPLEFT", w.story, "BOTTOMLEFT", 0, -10)
	w.offer = S.Text(w, "GameFontNormal", "LEFT")
	w.offer:SetPoint("TOPLEFT", w.line, "BOTTOMLEFT", 0, -10)
	w.offer:SetWidth(SHEET_W - RX - 24)
	CuratorOctoFull.SetWordWrap(w.offer, true)
	w.offer:SetJustifyV("TOP")
	w.offer:SetSpacing(3)
	-- (the curve of its price: the month of the sales alike)
	local cv = CreateFrame("Frame", nil, w)
	CuratorOctoFull.SetSize(cv, CURVE_W, CURVE_H)
	cv:SetPoint("BOTTOMLEFT", RX + 10, 58)
	cv.bg = cv:CreateTexture(nil, "BACKGROUND")
	cv.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(cv.bg, 0, 0, 0, 0.35)
	cv.median = cv:CreateTexture(nil, "ARTWORK")
	cv.median:SetHeight(1)
	CuratorOctoFull.ColorTexture(cv.median, GOLD[1], GOLD[2], GOLD[3], 0.55)
	cv.dots = {}
	cv.top = S.Text(cv, "GameFontDisableSmall", "LEFT")
	cv.top:SetPoint("BOTTOMLEFT", cv, "TOPLEFT", 0, 3)
	cv.left = S.Text(cv, "GameFontDisableSmall", "LEFT")
	cv.left:SetPoint("TOPLEFT", cv, "BOTTOMLEFT", 0, -3)
	cv.left:SetText(L["30 days ago"])
	cv.right = S.Text(cv, "GameFontDisableSmall", "RIGHT")
	cv.right:SetPoint("TOPRIGHT", cv, "BOTTOMRIGHT", 0, -3)
	cv.right:SetText(L["Today"])
	cv.none = S.Text(cv, "GameFontDisableSmall", "CENTER")
	cv.none:SetPoint("CENTER")
	cv.none:SetWidth(CURVE_W - 20)
	CuratorOctoFull.SetWordWrap(cv.none, true)
	w.curve = cv
	w.caption = S.Text(w, "GameFontHighlightSmall", "LEFT")
	w.caption:SetPoint("BOTTOMLEFT", cv, "TOPLEFT", 0, 16)
	w.caption:SetWidth(CURVE_W + 40)
	CuratorOctoFull.SetWordWrap(w.caption, false)
	-- (the purchase)
	w.buy = ArmButton(w, L["Buy"], 170, function()
		MUI:BuyChosen(w.sel)
	end)
	w.buy:SetPoint("BOTTOMRIGHT", -16, 16)
	w.why = S.Text(w, "GameFontHighlightSmall", "RIGHT")
	w.why:SetPoint("RIGHT", w.buy, "LEFT", -12, 0)
	w.why:SetWidth(300)
	CuratorOctoFull.SetWordWrap(w.why, false)
	w.star = CreateFrame("Button", nil, w)
	CuratorOctoFull.SetSize(w.star, 24, 24)
	w.star:SetPoint("BOTTOMLEFT", 20, 16)
	w.star.tex = w.star:CreateTexture(nil, "ARTWORK")
	w.star.tex:SetAllPoints()
	w.star.tex:SetTexture("Interface\\Common\\ReputationStar")
	w.star.tex:SetTexCoord(0, 0.5, 0, 0.5)
	w.star.label = S.Text(w.star, "GameFontNormalSmall", "LEFT")
	w.star.label:SetPoint("LEFT", w.star, "RIGHT", 4, 0)
	CuratorOctoFull.SetScript(w.star, "OnClick", function()
		if w.it then
			MUI:ToggleFavorite(w.it)
		end
	end)
	w.t = 0
	CuratorOctoFull.SetScript(w, "OnUpdate", function(self, elapsed)
		self.t = self.t + elapsed
		if self.card:IsShown() and self.card.Tick then
			self.card:Tick(self.t)
		end
	end)
	CuratorOctoFull.SetScript(w, "OnHide", function(self)
		self.sel = nil
		-- (a pallet turning in it: still)
		if self.pallet then
			self.pallet:SetIdle(false)
		end
	end)
	self.sheet = w
	return w
end

-- The sheet of a thing (sel: its listing in the selection; nil: a thing of mine, its story and its prices only).
function MUI:Sheet(it, sel)
	if not it then
		return
	end
	local w = self:BuildSheet()
	w.it, w.sel = it, sel
	w:ClearAllPoints()
	local anchor = (self.frame and self.frame:IsVisible()) and (_G.AuctionFrame and _G.AuctionFrame:IsShown() and _G.AuctionFrame or self.win) or nil
	if anchor then
		w:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 10, 0)
	else
		w:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
	end
	w:Show()
	ns.Play(ns.SND.open)
	self:PaintSheet()
end

function MUI:PaintSheet()
	local w = self.sheet
	if not (w and w:IsShown() and w.it) then
		return
	end
	local it, sel = w.it, w.sel
	-- (a listing gone from the news: the sheet says so)
	if sel then
		local n = MK:News()
		local now
		for _, x in ipairs(n and n.sel or {}) do
			if x.id == sel.id then
				now = x
			end
		end
		w.sel, sel = now, now
		w.gone = now == nil
	else
		w.gone = false
	end
	local c = MUI.Color(it)
	w.name:SetText(MUI.Name(it))
	w.name:SetTextColor(c[1], c[2], c[3])
	local badges = MUI.Badges(it)
	w.sub:SetText(table.concat(badges, "  ·  "))
	-- its picture
	w.card:Hide()
	w.icon:Hide()
	if w.crate then
		w.crate:Hide()
	end
	-- (1.15.1, his words of November 19, 19 h 09: « Faut faire la modélisation 3D et la prévisualisation »: a pallet in 3D,
	-- turning, a drag turns it all the way round: UI/Pallet.lua)
	if w.pallet then
		w.pallet:SetIdle(false)
		w.pallet:Hide()
	end
	if it.k == "p" and ns.Pallet3D then
		if not w.pallet then
			w.pallet = ns.Pallet3D.New(w.holder, 210, "mid")
			w.pallet:SetPoint("CENTER", 0, -10)
		end
		w.pallet:SetEdition(it.edition)
		w.pallet:Reset()
		w.pallet.baseYaw, w.pallet.basePitch, w.pallet.t = ns.Pallet3D.YAW, ns.Pallet3D.PITCH, 0
		w.pallet:SetIdle(true)
		w.pallet:SetDraggable(true)
		w.pallet:Show()
	elseif it.k == "c" and MUI.Card(it) then
		local card = MUI.Card(it)
		-- (1.15.0, 11 November: its wear on it, as its buyer will have it)
		local opts = { owned = true, finish = FIN[it.f], corrupt = it.f == "c" and it.cor or nil, pattern = it.pt, wear = MUI.WearOf(it) }
		local sig = MK.Pack(it)
		if w.card.sig ~= sig then
			w.card.sig = sig
			w.card:SetCard(card, opts)
			w.card:ShowSide("front")
			if w.card.SlabAlpha then
				w.card:SlabAlpha(1)
			end
			w.card:SetSlab(MUI.Slab(it))
			if w.card.Animate then
				w.card:Animate(w)
			end
		end
		w.card:Show()
	elseif it.k == "v" and ns.Souvenirs and ns.SouvenirCrate then
		-- (1.15.4: a card of the souvenirs, its card as its buyer will have it)
		local rec = MUI.SouvRecord(it)
		local card = ns.Souvenirs:CardOf(rec)
		local sig = MK.Pack(it)
		if card and w.card.sig ~= sig then
			w.card.sig = sig
			w.card:SetCard(card, ns.SouvenirCrate.CardOpts(rec))
			w.card:ShowSide("front")
			if w.card.SlabAlpha then
				w.card:SlabAlpha(1)
			end
			-- (November 24, 3 h 27: in its case once appraised, Souvenirs.lua: SV:LabelOf)
			w.card:SetSlab(it.ap and ns.Souvenirs:LabelOf(rec) or nil)
			if w.card.Animate then
				w.card:Animate(w)
			end
		end
		CuratorOctoFull.SetShown(w.card, card ~= nil)
	elseif it.k == "w" and ns.CrateCard and ns.CaseDetail then
		local CD = ns.CaseDetail
		if not w.crate then
			w.crate = ns.CrateCard.New(w.holder, ns.CARD_SIZES.big[1])
			w.crate:SetPoint("BOTTOM", 0, 6)
		end
		local rec = MUI.CrateRecord(it)
		local desc = CD.DescOf(rec)
		local sig = MK.Pack(it)
		-- (1.15.0, 11 November: inspected on a click, as the card of the albums)
		if not w.crate.inspectable then
			w.crate.inspectable = true
			w.crate:EnableMouse(true)
			CuratorOctoFull.SetScript(w.crate, "OnMouseUp", function(_, button)
				if button == "LeftButton" then
					MUI:InspectSheet()
				end
			end)
		end
		if desc and w.crate.sig ~= sig then
			w.crate.sig = sig
			w.crate:Set(CD.PickOf(desc, rec), ns.CrateUI.RANKS)
			local def = ns.Crates and ns.Crates[rec.c]
			w.crate:SetBack(def and def.art and def.art.back or nil)
			w.crate:SetLive(true)
			w.crate:SlabAlpha(1)
			w.crate:SetSlab(rec.ap and CD.Label(desc, rec) or nil)
		end
		CuratorOctoFull.SetShown(w.crate, desc ~= nil)
	else
		MUI.SetIcon(w.icon, it)
		w.icon:Show()
	end
	CuratorOctoFull.SetShown(w.inspect, self:SheetCard() ~= nil and ns.Viewer ~= nil)
	-- its story
	local lines = {}
	local noRef = L["No price of reference: its seller sets it."]
	for _, l in ipairs(MUI.Story(it)) do
		-- (1.15.4: a souvenir, its line of no reference said once, over the curve: MUI:PaintCurve)
		if not (MK.NoRef(it) and l[1] == noRef) then
			lines[CuratorOctoFull.Length(lines) + 1] = Hex(l[2]) .. l[1] .. "|r"
		end
	end
	w.story:SetText(table.concat(lines, "\n"))
	-- the listing
	local offer = {}
	if sel then
		if sel.price then
			offer[CuratorOctoFull.Length(offer) + 1] = string.format(L["Price: %s"], Rubies(sel.price, 14))
		end
		if CuratorOctoFull.Length((sel.asks or {})) > 0 then
			offer[CuratorOctoFull.Length(offer) + 1] = Hex({ 0.6, 0.9, 1 }) .. string.format(L["Barter: %s"], BarterText(sel.asks, sel.cp)) .. "|r"
		end
		offer[CuratorOctoFull.Length(offer) + 1] = Hex(DIM) .. string.format(L["Seller: %s"], MK.Name(sel.seller)) .. "  ·  " .. string.format(L["Time left: %s"], MUI.Left(sel.ends)) .. "|r"
		if sel.ac and MUI.ACCROCHES[sel.ac + 1] then
			offer[CuratorOctoFull.Length(offer) + 1] = Hex({ 1, 0.86, 0.5 }) .. "\"" .. L[MUI.ACCROCHES[sel.ac + 1]] .. "\"|r"
		end
		-- (1.15.0: what its seller says of the wear of a card not appraised)
		if sel.dw and MK.SAID[sel.dw] then
			offer[CuratorOctoFull.Length(offer) + 1] = Hex({ 0.9, 0.82, 0.62 }) .. string.format(L["Wear as the seller says: %s"], L[MK.SAID[sel.dw]]) .. "|r"
		end
		if sel.count > 1 then
			offer[CuratorOctoFull.Length(offer) + 1] = Hex(DIM) .. string.format(L["%d alike on sale, from %s"], sel.count, Rubies(sel.from or sel.price or 0, 11)) .. "|r"
		end
	elseif w.gone then
		offer[CuratorOctoFull.Length(offer) + 1] = Hex(RED) .. L["This listing is no longer in the selection."] .. "|r"
	end
	w.offer:SetText(table.concat(offer, "\n"))
	CuratorOctoFull.SetShown(w.line, CuratorOctoFull.Length(offer) > 0)
	-- the curve of the month
	self:PaintCurve(it)
	-- the star, the purchase
	local fav = self:Favorite(MK.Spec(it))
	CuratorOctoFull.SetDesaturated(w.star.tex, not fav)
	w.star.label:SetText(fav and L["In your favorites"] or L["Add to your favorites"])
	CuratorOctoFull.SetShown(w.buy, sel ~= nil)
	if sel then
		local why, extra = self:CanBuy(sel)
		CuratorOctoFull.SetEnabled(w.buy, why == nil)
		w.buy:SetLabel(sel.price and string.format(L["Buy: %s"], Rubies(sel.price, 11)) or L["Barter"])
		if why then
			self:Why(w.why, why, extra)
		else
			w.why:SetText("")
		end
	else
		w.why:SetText("")
	end
end

-- (1.15.0) The card the sheet shows (a copy of a card of the albums, a card of a case), nil for a thing without one.
function MUI:SheetCard()
	local w = self.sheet
	if not (w and w.it) then
		return nil
	end
	if (w.it.k == "c" or w.it.k == "v") and w.card:IsShown() and w.card.card then
		return w.card
	elseif w.it.k == "w" and w.crate and w.crate:IsShown() and w.crate.pick then
		return w.crate
	end
	return nil
end

-- (1.15.0, 11 November, his word: « il faut voir aussi "inspecter" pour voir l'usure!! ») The card of the sheet
-- inspected (UI/Inspect.lua): as close as one wants, its wear on it; on sale, whose copy it is said.
function MUI:InspectSheet()
	local src = self:SheetCard()
	if not (src and ns.Viewer) then
		return false
	end
	local sel = self.sheet.sel
	GameTooltip:Hide()
	return ns.Viewer:OpenFrom(src, { owner = sel and sel.seller and MK.Name(sel.seller) or nil })
end

-- The prices of the month of a thing alike (the news: q), as points over the days.
function MUI:PaintCurve(it)
	local w = self.sheet
	local cv = w.curve
	local n = MK:News()
	local q = n and n.prices[MK.Spec(it)]
	local unique = MK.Ident(it) == nil
	for _, d in ipairs(cv.dots) do
		d:Hide()
	end
	cv.median:Hide()
	cv.top:SetText("")
	-- (1.15.4, his word: « pas d'estimation niveau prix »: a souvenir, no curve of the month at all, its line alone)
	CuratorOctoFull.SetShown(cv, not MK.NoRef(it))
	if not (q and q.n > 0 and CuratorOctoFull.Length(q.pts) > 0) then
		cv.none:SetText(L["No sale alike these 30 days."])
		cv.none:Show()
		-- (1.15.4: a souvenir, no value of reference: « pas d'estimation niveau prix »)
		w.caption:SetText(MK.NoRef(it) and L["No price of reference: its seller sets it."] or string.format(L["Its value of reference: %s"], Rubies(MK:Ref(it), 11)))
		return
	end
	cv.none:Hide()
	local top = q.median or 0
	for _, pt in ipairs(q.pts) do
		top = math.max(top, pt[2])
	end
	top = math.max(1, top * 1.15)
	for i, pt in ipairs(q.pts) do
		local d = cv.dots[i]
		if not d then
			d = cv:CreateTexture(nil, "OVERLAY")
			CuratorOctoFull.SetSize(d, 6, 6)
			d:SetTexture("Interface\\Buttons\\WHITE8X8")
			cv.dots[i] = d
		end
		local x = (30 - math.min(30, math.max(0, pt[1]))) / 30 * (CURVE_W - 8) + 1
		local y = pt[2] / top * (CURVE_H - 8) + 1
		d:ClearAllPoints()
		d:SetPoint("BOTTOMLEFT", cv, "BOTTOMLEFT", x, y)
		d:SetVertexColor(1, 0.86, 0.4)
		d:Show()
	end
	if q.median then
		cv.median:ClearAllPoints()
		cv.median:SetPoint("BOTTOMLEFT", cv, "BOTTOMLEFT", 0, q.median / top * (CURVE_H - 8) + 4)
		cv.median:SetWidth(CURVE_W)
		cv.median:Show()
	end
	local highest = 0
	for _, pt in ipairs(q.pts) do
		highest = math.max(highest, pt[2])
	end
	cv.top:SetText(string.format(L["Highest: %s"], Rubies(highest, 10)))
	local text = string.format(L["Median of 30 days: %s (%d sales)"], Rubies(q.median or 0, 11), q.n)
	if unique then
		text = string.format(L["Copies alike without a story of their own: %s (%d sales)"], Rubies(q.median or 0, 11), q.n)
	end
	w.caption:SetText(text)
end

-------------------------------------------------------------------------------
-- Sell (1.15.1: the page "Post Auctions" of the auction house of the game): on the left, Create Auction (the thing chosen in
-- its frame, how many, its price in three boxes per thing, its duration, its wear, its line, its barter, its deposit, its
-- total, the button), Barter only at its foot; on the right, what can go (my things, their count, their median) or the buy
-- orders open for what I have
-------------------------------------------------------------------------------
local SELL_W = 363 -- (the frame of the listing, AuctionHouseItemSellFrame)
local LBL_W = 93 -- (its labels, on the left of their fields)
local CTRL_X = 11 + LBL_W + 18 -- (its fields)

-- The things of the collection that can go, alike together: { it, srcs, n, key } (copies alike: one line, their count;
-- a booster, a display, a case: their count; a thing of a story of its own: a line each).
function MUI:Things()
	local out, by = {}, {}
	for _, x in ipairs(MK:Sellable()) do
		local id = MK.Ident(x.it)
		if (x.it.k == "c" or x.it.k == "w") and id then
			local g = by[id]
			if g then
				g.srcs[CuratorOctoFull.Length(g.srcs) + 1] = x.src
				g.n = g.n + 1
			else
				g = { it = x.it, srcs = { x.src }, n = 1, key = id }
				by[id] = g
				out[CuratorOctoFull.Length(out) + 1] = g
			end
		else
			out[CuratorOctoFull.Length(out) + 1] = { it = x.it, srcs = { x.src }, n = x.n or 1, key = x.pack }
		end
	end
	table.sort(out, function(a, b)
		local ka, kb = KIND_ORDER[a.it.k] or 9, KIND_ORDER[b.it.k] or 9
		if ka ~= kb then
			return ka < kb
		end
		local ra, rb = Rank(a.it), Rank(b.it)
		if ra ~= rb then
			return ra > rb
		end
		local na, nb = MUI.Name(a.it), MUI.Name(b.it)
		if na ~= nb then
			return na < nb
		end
		return a.key < b.key
	end)
	return out
end

-- The price a thing is offered at first: the median of the month (in its bounds), else its value of reference. (1.15.0,
-- his word of November 13: as worn as its seller says, the median too: those of the month, copies alike as they are.)
function MUI:FirstPrice(it, said)
	-- (1.15.4: a souvenir, no value of reference and no price first: its seller writes his own)
	if MK.NoRef(it) then
		return nil
	end
	local ref = MK:Ref(it, said)
	local lo, hi = MK:Bounds(ref)
	local n = MK:News()
	local q = MK.Ident(it) and n and n.prices[MK.Spec(it)]
	local p = ref
	if q and q.median then
		p = math.floor(q.median * MK:WearPct(it, said) / 100 + 0.5)
	end
	return math.max(lo, math.min(hi, p))
end

-- (1.15.0) A share of a value, per cent, as a factor ("x0,9", "x1,12"), the decimals the language writes.
function MUI.Times(pct)
	local s = string.gsub(string.gsub(string.format(("%.2f"), (tonumber(pct) or 100) / 100), "0+$", ""), "%.$", "")
	return "x" .. string.gsub(s, "%.", ns.L["."])
end

-- (1.15.0) The wear the form says of the thing chosen: what its seller says of a card not appraised (nil: nothing to say).
function MUI:FormWear(it)
	return MK.SaysWear(it) and (self.form.dw or MK.SAID_FIRST) or nil
end

-- A row of the form (AuctionHouseSellFrameAlignedControlTemplate: its label on the left, gold, on the right of its 93; sub:
-- the small words under it, "per item").
local function SellRow(parent, label, sub, high)
	local r = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(r, SELL_W - 22, high or 30)
	r.label = S.Text(r, "GameFontNormal", "RIGHT")
	r.label:SetWidth(LBL_W)
	CuratorOctoFull.SetWordWrap(r.label, false)
	if sub then
		r.label:SetPoint("LEFT", 0, 7)
		r.sub = S.Text(r, "GameFontNormalSmall", "RIGHT")
		r.sub:SetWidth(LBL_W - 3)
		r.sub:SetPoint("TOPRIGHT", r.label, "BOTTOMRIGHT", 0, -1)
		r.sub:SetTextColor(0.5, 0.5, 0.5)
		r.sub:SetText(sub)
	else
		r.label:SetPoint("LEFT")
	end
	r.label:SetText(label or "")
	return r
end

-- A box of the game to type a count in (LargeInputBoxTemplate: the art of the auction house).
local function CountBox(parent, w, onChange)
	local eb = CreateFrame("EditBox", nil, parent)
	CuratorOctoFull.SetSize(eb, w, 33)
	CuratorOctoFull.SetAutoFocus(eb, false)
	if eb.SetNumeric then
		eb:SetNumeric(true)
	end
	eb:SetMaxLetters(3)
	S.SetFontObject(eb, rawget(_G, "NumberFont_Normal_Med") and "NumberFont_Normal_Med" or "GameFontHighlight")
	eb:SetTextInsets(10, 10, 0, 5)
	local l, r, m = eb:CreateTexture(nil, "BACKGROUND"), eb:CreateTexture(nil, "BACKGROUND"), eb:CreateTexture(nil, "BACKGROUND")
	S.Atlas(l, "auctionhouse-ui-inputfield-left")
	S.Atlas(r, "auctionhouse-ui-inputfield-right")
	S.Atlas(m, "auctionhouse-ui-inputfield-middle")
	CuratorOctoFull.SetSize(l, 8, 33)
	l:SetPoint("LEFT")
	CuratorOctoFull.SetSize(r, 8, 33)
	r:SetPoint("RIGHT")
	m:SetPoint("TOPLEFT", l, "TOPRIGHT")
	m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
	eb.eb = eb
	CuratorOctoFull.SetScript(eb, "OnTextChanged", function(self, user)
		if onChange then
			onChange(self, user)
		end
	end)
	CuratorOctoFull.SetScript(eb, "OnEscapePressed", function(self)
		self:ClearFocus()
	end)
	CuratorOctoFull.SetScript(eb, "OnEnterPressed", function(self)
		self:ClearFocus()
	end)
	function eb:Get()
		return tonumber(self:GetText() or "")
	end
	function eb:Set(v)
		self:SetText(v ~= nil and tostring(v) or "")
	end
	return eb
end

function MUI:BuildSell(f)
	local p = CreateFrame("Frame", nil, f)
	p:SetAllPoints(f)
	p:SetFrameLevel(f:GetFrameLevel() + 2)
	p:Hide()
	self.sellMode = "things"
	self.sellType = "all"
	self.form = { d = DefaultDays() }
	-- on the left: Create Auction (AuctionHouseSellFrameTemplate: 363 wide, its ground of Classic, its tab above it)
	p.left = AHInset(p, "Interface\\QuestFrame\\UI-TextBackground-BackdropBackground", 357, 438, 3, -2)
	CuratorOctoFull.SetSize(p.left, SELL_W, 442)
	p.left:SetPoint("TOPLEFT", 4, -69)
	p.tabL = p.left:CreateTexture(nil, "ARTWORK")
	S.Atlas(p.tabL, "auctionhouse-selltab-left")
	CuratorOctoFull.SetSize(p.tabL, 9, 23)
	p.tabL:SetPoint("BOTTOMLEFT", p.left, "TOPLEFT", 42, -3)
	p.tabText = S.Text(p.left, "GameFontNormalSmall", "LEFT")
	p.tabText:SetPoint("LEFT", p.tabL, "RIGHT", 12, 0)
	p.tabText:SetText(GW("CREATE_AUCTION", "Create Auction"))
	p.tabM = p.left:CreateTexture(nil, "BORDER")
	S.Atlas(p.tabM, "auctionhouse-selltab-middle")
	p.tabM:SetHeight(23)
	p.tabM:SetPoint("TOPLEFT", p.tabL, "TOPRIGHT")
	p.tabM:SetPoint("RIGHT", p.tabText, "RIGHT", 12, 0)
	p.tabR = p.left:CreateTexture(nil, "ARTWORK")
	S.Atlas(p.tabR, "auctionhouse-selltab-right")
	CuratorOctoFull.SetSize(p.tabR, 9, 23)
	p.tabR:SetPoint("TOPLEFT", p.tabM, "TOPRIGHT")
	-- on the right: what can go (my things), or the buy orders open for what I have
	local function Again()
		MUI.sellScroll = 0
		MUI:PaintSell()
	end
	p.things = Table(p, 427, 442, {
		{ text = GW("AUCTION_HOUSE_HEADER_ITEM", "Item"), icon = true, pad = 10 },
		{ text = GW("AUCTION_HOUSE_BROWSE_HEADER_QUANTITY", "Avail."), width = 50, pad = 8 },
		{ text = L["Median"], width = 132, justify = "RIGHT", pad = 12 },
	}, {
		gw = 399, gh = 418,
		onClick = function(x, button)
			if x.order then
				MUI.sellOrder = x.order
				ns.Play(ns.SND.click)
				MUI:PaintSell()
			else
				MUI:ChooseThing(x)
				if button == "RightButton" then
					MUI:Sheet(x.it)
				end
			end
		end,
		onEnter = function(ln, x)
			if x.order then
				local o = x.order
				GameTooltip:SetOwner(ln, "ANCHOR_RIGHT")
				GameTooltip:AddLine(L["Buy order"], 1, 1, 1)
				GameTooltip:AddLine(MUI.AskText(o.ask), GOLD[1], GOLD[2], GOLD[3], true)
				GameTooltip:AddLine(string.format(L["Pays: %s"], Rubies(o.price, 12)), 1, 1, 1)
				GameTooltip:AddLine(string.format(L["Buyer: %s"], MK.Name(o.buyer)) .. "  ·  " .. MUI.Left(o.ends), DIM[1], DIM[2], DIM[3])
				GameTooltip:Show()
			else
				MUI:Tooltip(ln, x.it, x.n > 1 and { { " " }, { string.format(L["%d of them can go"], x.n), DIM } } or nil)
			end
		end,
	})
	p.things:SetPoint("TOPLEFT", p.left, "TOPRIGHT", 1, 0)
	p.rows = p.things.lines
	-- (its two tabs above it: my things, the buy orders; the search on their right)
	p.tabThings = TopTab(p, "CuratorMarketSellTab1", L["My things"])
	p.tabThings:SetPoint("BOTTOMLEFT", p.things, "TOPLEFT", 6, -2)
	CuratorOctoFull.SetScript(p.tabThings, "OnClick", function()
		MUI.sellMode = "things"
		ns.Play(ns.SND.click)
		Again()
	end)
	p.tabOrders = TopTab(p, "CuratorMarketSellTab2", L["Buy orders"])
	p.tabOrders:SetPoint("LEFT", p.tabThings, "RIGHT", -3, 0)
	CuratorOctoFull.SetScript(p.tabOrders, "OnClick", function()
		MUI.sellMode = "orders"
		ns.Play(ns.SND.click)
		Again()
	end)
	-- (each tab with its own words: Paint(on, text), as the other pages)
	for _, t in ipairs({ p.tabThings, p.tabOrders }) do
		local _, t = _, t; function t:Paint(on, text)
			self:SetLabel(text)
			self:SetSelected(on)
		end
	end
	p.search = SearchBox(p, 170, function(_, user)
		if user then
			Again()
		end
	end)
	p.search:SetPoint("BOTTOMRIGHT", p.things, "TOPRIGHT", -4, 6)
	p.count = S.Text(p, "GameFontDisableSmall", "LEFT")
	p.count:SetPoint("BOTTOMLEFT", 176, 10)
	p.count:SetWidth(330)
	CuratorOctoFull.SetWordWrap(p.count, false)
	self:BuildForm(p)
	self:BuildFill(p)
	return p
end

-- The form of a listing (the thing chosen on the right), in the frame Create Auction.
function MUI:BuildForm(p)
	local fm = CreateFrame("Frame", nil, p.left)
	fm:SetAllPoints()
	fm:SetFrameLevel(p.left:GetFrameLevel() + 2)
	p.form = fm
	local F = self.form
	-- the thing (AuctionHouseInteractableItemDisplayTemplate: the frame of the game, its icon, its name)
	fm.slot = CreateFrame("Button", nil, fm)
	CuratorOctoFull.SetSize(fm.slot, 342, 72)
	fm.slot:SetPoint("TOPLEFT", 11, -12)
	fm.slot.art = fm.slot:CreateTexture(nil, "ARTWORK")
	if S.Atlas(fm.slot.art, "auctionhouse-itemheaderframe") then
		CuratorOctoFull.SetSize(fm.slot.art, 342, 72)
		fm.slot.art:SetPoint("CENTER")
	end
	fm.icon = fm.slot:CreateTexture(nil, "ARTWORK", nil, 1)
	CuratorOctoFull.SetSize(fm.icon, 52, 52)
	fm.icon:SetPoint("LEFT", 15, 0)
	fm.empty = fm.slot:CreateTexture(nil, "ARTWORK", nil, 1)
	S.Atlas(fm.empty, "auctionhouse-itemicon-empty")
	CuratorOctoFull.SetSize(fm.empty, 58, 58)
	fm.empty:SetPoint("CENTER", fm.icon, "CENTER")
	fm.name = S.Text(fm.slot, rawget(_G, "SystemFont_Shadow_Large") and "SystemFont_Shadow_Large" or "GameFontNormalLarge", "LEFT")
	fm.name:SetPoint("TOPLEFT", fm.icon, "TOPRIGHT", 12, -4)
	fm.name:SetPoint("RIGHT", -34, 0)
	CuratorOctoFull.SetWordWrap(fm.name, false)
	fm.badges = S.Text(fm.slot, "GameFontHighlightSmall", "LEFT")
	fm.badges:SetPoint("TOPLEFT", fm.name, "BOTTOMLEFT", 0, -5)
	fm.badges:SetPoint("RIGHT", -34, 0)
	CuratorOctoFull.SetWordWrap(fm.badges, false)
	CuratorOctoFull.SetScript(fm.slot, "OnEnter", function(self)
		local g = MUI:ChosenThing()
		if g then
			MUI:Tooltip(self, g.it)
		end
	end)
	CuratorOctoFull.SetScript(fm.slot, "OnLeave", function()
		GameTooltip:Hide()
	end)
	fm.sheet = CreateFrame("Button", nil, fm.slot)
	CuratorOctoFull.SetSize(fm.sheet, 20, 20)
	fm.sheet:SetPoint("TOPRIGHT", -8, -8)
	fm.sheet.tex = fm.sheet:CreateTexture(nil, "ARTWORK")
	fm.sheet.tex:SetAllPoints()
	fm.sheet.tex:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
	CuratorOctoFull.SetScript(fm.sheet, "OnClick", function()
		local g = MUI:ChosenThing()
		if g then
			MUI:Sheet(g.it)
		end
	end)
	CuratorOctoFull.SetScript(fm.sheet, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Its sheet"], 1, 1, 1)
		GameTooltip:AddLine(L["Its story and the prices of the month of the things alike."], 0.85, 0.85, 0.85, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(fm.sheet, "OnLeave", function()
		GameTooltip:Hide()
	end)
	fm.none = S.Text(fm.slot, "GameFontNormal", "LEFT")
	fm.none:SetPoint("LEFT", fm.icon, "RIGHT", 12, 0)
	fm.none:SetPoint("RIGHT", -12, 0)
	CuratorOctoFull.SetWordWrap(fm.none, true)
	fm.none:SetText(L["Choose on the right what you put on sale."])
	fm.rows = {}
	-- how many (AuctionHouseAlignedQuantityInputFrameTemplate: its box, Max)
	local rc = SellRow(fm, GW("AUCTION_HOUSE_QUANTITY_LABEL", "Quantity"))
	fm.count = CountBox(rc, 80, function(_, user)
		if user then
			F.count = fm.count:Get()
			MUI:PaintForm()
		end
	end)
	fm.count:SetPoint("LEFT", rc.label, "RIGHT", 18, -2)
	fm.max = S.Button(rc, GW("AUCTION_HOUSE_MAX_QUANTITY_BUTTON", "Max"), 75, 22)
	fm.max:SetPoint("LEFT", fm.count, "RIGHT", 6, 2)
	CuratorOctoFull.SetScript(fm.max, "OnClick", function()
		local g = MUI:ChosenThing()
		if g then
			F.count = g.n
			fm.count:Set(g.n)
			ns.Play(ns.SND.click)
			MUI:PaintForm()
		end
	end)
	fm.of = S.Text(rc, "GameFontHighlightSmall", "LEFT")
	fm.of:SetPoint("LEFT", fm.max, "RIGHT", 6, 0)
	fm.countL, fm.rowCount = rc.label, rc
	-- its price per thing (AuctionHouseAlignedPriceInputFrameTemplate: Buyout price, per item; its three boxes)
	local rp = SellRow(fm, GW("AUCTION_HOUSE_BUYOUT_LABEL", "Buyout Price"), GW("AUCTION_HOUSE_PER_ITEM_LABEL", "per item"), 33)
	fm.price = MoneyBox(rp, false, L["Price"], function(_, user)
		if user then
			F.p = fm.price:Get()
			F.auto = false
			MUI:PaintForm()
		end
	end)
	fm.price:SetPoint("LEFT", rp.label, "RIGHT", 18, -9)
	fm.priceL, fm.rowPrice = rp.label, rp
	-- (its reference, its median, what the reseller gives: under its price)
	local rr = SellRow(fm, "", nil, 12)
	fm.ref = S.Text(rr, "GameFontDisableSmall", "LEFT")
	fm.ref:SetPoint("LEFT", CTRL_X - 11, 0)
	fm.ref:SetWidth(SELL_W - CTRL_X - 6)
	CuratorOctoFull.SetWordWrap(fm.ref, false)
	fm.rowRef = rr
	-- its duration (AuctionHouseAlignedDurationTemplate: the menu of the game)
	local rd = SellRow(fm, GW("AUCTION_HOUSE_DURATION_LABEL", "Duration"))
	fm.days = S.Dropdown(rd, 150)
	fm.days:SetPoint("LEFT", rd.label, "RIGHT", 19, -2)
	fm.days:SetupMenu(function(_, root)
		for _, o in ipairs(DayList()) do
			local _, o = _, o; root:CreateRadio(o.text, function()
				return F.d == o.key
			end, function()
				F.d = o.key
				MUI:PaintForm()
			end, o.key)
		end
	end)
	fm.daysL, fm.rowDays = rd.label, rd
	-- (1.15.0, his words of November 13, 13 h 03 and 13 h 06) its wear: a card not appraised, of an album or of a case, what
	-- its seller says of it (the buyers see it); one appraised, its grade, as it is, nothing to say
	local rw = SellRow(fm, L["Wear"])
	fm.wear = S.Dropdown(rw, 200)
	fm.wear:SetPoint("LEFT", rw.label, "RIGHT", 19, -2)
	fm.wear:SetupMenu(function(_, root)
		local g = MUI:ChosenThing()
		for i, t in ipairs(MK.SAID) do
			local i, t = i, t; root:CreateRadio(L[t] .. "  " .. MUI.Times(g and MK:WearPct(g.it, i) or 100), function()
				return (F.dw or MK.SAID_FIRST) == i
			end, function()
				F.dw = i
				local g2 = MUI:ChosenThing()
				if g2 and F.auto then
					F.p = MUI:FirstPrice(g2.it, i)
					fm.price:Set(F.p)
				end
				MUI:PaintForm()
			end, i)
		end
	end)
	if fm.wear.SetTooltip then
		fm.wear:SetTooltip(function(tip)
			tip:AddLine(L["Wear"], 1, 1, 1)
			tip:AddLine(L["Say how worn this card is: the buyers see it, and its value of reference follows it. A card appraised shows its grade instead."], 0.85, 0.85, 0.85, true)
		end)
	end
	fm.wearT = S.Text(rw, "GameFontHighlightSmall", "LEFT")
	fm.wearT:SetPoint("LEFT", rw.label, "RIGHT", 18, 0)
	fm.wearL, fm.rowWear = rw.label, rw
	-- its line, several at once
	local ra = SellRow(fm, L["Its line"])
	fm.ac = S.Dropdown(ra, 220)
	fm.ac:SetPoint("LEFT", ra.label, "RIGHT", 19, -2)
	fm.ac:SetupMenu(function(_, root)
		root:CreateRadio(L["No line"], function()
			return F.ac == nil
		end, function()
			F.ac = nil
			MUI:PaintForm()
		end, -1)
		for i, t in ipairs(MUI.ACCROCHES) do
			local i, t = i, t; root:CreateRadio("\"" .. L[t] .. "\"", function()
				return F.ac == i - 1
			end, function()
				F.ac = i - 1
				MUI:PaintForm()
			end, i - 1)
		end
	end)
	fm.acL, fm.rowLine = ra.label, ra
	-- a barter: what it asks (three things at most), the rubies more
	local rb = SellRow(fm, L["Barter"])
	fm.chips = {}
	for i = 1, MK.ASKS do
		local i = i; local b = S.Button(rb, "", 100, 22)
		CuratorOctoFull.SetWordWrap(b.label, false)
		CuratorOctoFull.SetScript(b, "OnClick", function()
			CuratorOctoFull.Remove(F.asks, i)
			ns.Play(ns.SND.click)
			MUI:PaintForm()
		end)
		CuratorOctoFull.SetScript(b, "OnEnter", function(self)
			local a = F.asks[i]
			if a then
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(MUI.AskText(a), 1, 1, 1, true)
				GameTooltip:AddLine(L["Click: no longer ask for it."], 0.85, 0.85, 0.85, true)
				GameTooltip:Show()
			end
		end)
		CuratorOctoFull.SetScript(b, "OnLeave", function()
			GameTooltip:Hide()
		end)
		fm.chips[i] = b
	end
	fm.ask = S.Button(rb, L["Ask for..."], 100, 22)
	CuratorOctoFull.SetScript(fm.ask, "OnClick", function()
		MUI:Pick(L["What do you ask for it?"], function(spec)
			local a = MK.ReadAsk(spec)
			if a and CuratorOctoFull.Length(F.asks) < MK.ASKS then
				F.asks[CuratorOctoFull.Length(F.asks) + 1] = a
			end
			MUI:PaintForm()
		end)
	end)
	fm.barterL, fm.rowBarter = rb.label, rb
	local rm = SellRow(fm, L["and"], nil, 33)
	fm.cp = MoneyBox(rm, false, L["rubies more"], function(_, user)
		if user then
			F.cp = fm.cp:Get()
			MUI:PaintForm()
		end
	end)
	fm.cp:SetPoint("LEFT", rm.label, "RIGHT", 18, -2)
	fm.cpL, fm.rowMore = rm.label, rm
	-- its deposit (AuctionHouseAlignedPriceDisplayTemplate), its total
	local rf = SellRow(fm, GW("AUCTION_HOUSE_DEPOSIT_LABEL", "Deposit"), nil, 24)
	fm.fee = NumText(rf, "LEFT")
	fm.fee:SetPoint("LEFT", rf.label, "RIGHT", 18, 0)
	fm.feeL, fm.rowFee = rf.label, rf
	local rt = SellRow(fm, GW("AUCTION_HOUSE_TOTAL_PRICE_LABEL", "Total Price"), nil, 24)
	fm.total = NumText(rt, "LEFT")
	fm.total:SetPoint("LEFT", rt.label, "RIGHT", 18, 0)
	fm.totalL, fm.rowTotal = rt.label, rt
	-- what a sale gives
	local rg = SellRow(fm, "", nil, 12)
	fm.get = S.Text(rg, "GameFontDisableSmall", "LEFT")
	fm.get:SetPoint("LEFT", CTRL_X - 11, 0)
	fm.get:SetWidth(SELL_W - CTRL_X - 6)
	CuratorOctoFull.SetWordWrap(fm.get, false)
	fm.rowGet = rg
	fm.rows = { rc, rp, rr, rd, rw, ra, rb, rm, rf, rt, rg }
	-- the button (Create Auction, 194 wide), Barter only at the foot of the frame (as Buyout mode)
	fm.list = S.Button(fm, GW("AUCTION_HOUSE_POST_BUTTON", "Create Auction"), 194, 22)
	CuratorOctoFull.SetScript(fm.list, "OnClick", function()
		MUI:ListChosen()
	end)
	function fm.list:SetLabel(t)
		self:SetText(t)
	end
	function fm.list:Disarm()
	end
	fm.only = S.Check(fm, L["Barter only"])
	fm.only:SetPoint("BOTTOMLEFT", 10, 8)
	CuratorOctoFull.SetScript(fm.only, "OnClick", function(self)
		F.only = self:GetChecked() and true or false
		ns.Play(ns.SND.click)
		MUI:PaintForm()
	end)
	fm.why = S.Text(fm, "GameFontHighlightSmall", "LEFT")
	fm.why:SetPoint("BOTTOMLEFT", 12, 36)
	fm.why:SetWidth(SELL_W - 24)
	CuratorOctoFull.SetWordWrap(fm.why, true)
	CuratorOctoFull.SetMaxLines(fm.why, 2)
	return fm
end

-- The form to sell to a buy order (the order chosen on the right), in the frame Create Auction.
function MUI:BuildFill(p)
	local fo = CreateFrame("Frame", nil, p.left)
	fo:SetAllPoints()
	fo:SetFrameLevel(p.left:GetFrameLevel() + 2)
	fo:Hide()
	p.fill = fo
	fo.title = S.Text(fo, "GameFontNormalLarge", "LEFT")
	fo.title:SetPoint("TOPLEFT", 14, -18)
	fo.title:SetWidth(SELL_W - 28)
	CuratorOctoFull.SetWordWrap(fo.title, false)
	fo.text = S.Text(fo, "GameFontHighlight", "LEFT")
	fo.text:SetPoint("TOPLEFT", 14, -48)
	fo.text:SetWidth(SELL_W - 28)
	CuratorOctoFull.SetWordWrap(fo.text, true)
	fo.text:SetJustifyV("TOP")
	fo.text:SetSpacing(4)
	fo.why = S.Text(fo, "GameFontHighlightSmall", "LEFT")
	fo.why:SetPoint("BOTTOMLEFT", 14, 40)
	fo.why:SetWidth(SELL_W - 28)
	CuratorOctoFull.SetWordWrap(fo.why, false)
	fo.go = S.Button(fo, L["Sell to this order"], 194, 22)
	fo.go:SetPoint("BOTTOM", 0, 12)
	CuratorOctoFull.SetScript(fo.go, "OnClick", function()
		MUI:AskFill()
	end)
	fo.none = S.Text(fo, "GameFontNormal", "CENTER")
	fo.none:SetPoint("TOPLEFT", 24, -120)
	fo.none:SetWidth(SELL_W - 48)
	CuratorOctoFull.SetWordWrap(fo.none, true)
	fo.none:SetText(L["The buy orders of the other players for what you have: choose one on the right, the plainest of your copies that answers it goes."])
	return fo
end

-- The thing chosen on the right (nil: none, or gone since).
function MUI:ChosenThing()
	local key = self.sellKey
	if not key then
		return nil
	end
	for _, g in ipairs(self.things or {}) do
		if g.key == key then
			return g
		end
	end
	return nil
end

-- A thing chosen to sell: its form as it should start (pre: a listing of before, its price and its days).
function MUI:ChooseThing(g, pre)
	self.sellKey = g.key
	local F = self.form
	-- (1.15.0: its wear as said before, else good condition)
	F.dw = (pre and pre.dw) or MK.SAID_FIRST
	F.auto = not (pre and pre.p)
	F.p = (pre and pre.p) or self:FirstPrice(g.it, MK.SaysWear(g.it) and F.dw or nil)
	F.only = pre ~= nil and pre.p == nil and CuratorOctoFull.Length((pre.tr or {})) > 0
	F.d = (pre and pre.d) or DefaultDays()
	F.asks = {}
	for _, a in ipairs(pre and pre.tr or {}) do
		local x = type(a) == "string" and MK.ReadAsk(a) or a
		if x then
			F.asks[CuratorOctoFull.Length(F.asks) + 1] = x
		end
	end
	F.cp = pre and pre.cp or nil
	F.ac = pre and pre.ac or nil
	F.count = 1
	ns.Play(ns.SND.click)
	local fm = self.frame and self.frame.pages.sell.form
	if fm then
		fm.price:Set(F.p)
		fm.cp:Set(F.cp)
		fm.count:Set(1)
		fm.only:SetChecked(F.only)
		fm.list:Disarm()
	end
	self:PaintSell()
end

-- What the form asks, as MK:List takes it; and why it cannot go (nil: it can), with what to say.
function MUI:FormOpts(g)
	local F = self.form
	local it = g.it
	local dw = self:FormWear(it)
	local ref = MK:Ref(it, dw)
	local lo, hi = MK:Bounds(ref)
	local opts = { p = (not F.only) and F.p or nil, d = F.d, ac = F.ac, dw = dw }
	if CuratorOctoFull.Length(F.asks) > 0 then
		opts.tr = {}
		for i, a in ipairs(F.asks) do
			opts.tr[i] = MK.AskText(a)
		end
		opts.cp = F.cp
	end
	local ok, why, extra = MK:CanUse()
	if not ok then
		return opts, why, extra
	end
	-- (1.15.4: a souvenir, no value of reference: its seller sets its price, MK.NoRef)
	if ref <= 0 and not MK.NoRef(it) then
		return opts, "thing"
	end
	if F.only and CuratorOctoFull.Length(F.asks) == 0 then
		return opts, "barter0"
	end
	if not F.only and not F.p then
		return opts, "price0"
	end
	-- (1.15.1, his word of November 17: no bounds any more; a price under a ruby, as a price missing)
	if opts.p and opts.p < lo then
		return opts, "price0"
	end
	if opts.p and opts.p > hi then
		return opts, "bounds", string.format(L["From %s to %s."], Rubies(lo, 10), Rubies(hi, 10))
	end
	if CuratorOctoFull.Length(F.asks) > 0 then
		local asked = F.cp or 0
		for _, a in ipairs(F.asks) do
			asked = asked + MK:RefAsk(a)
		end
		if asked < lo or asked > hi then
			return opts, "asks2", string.format(L["What it asks is worth %s: from %s to %s."], Rubies(asked, 10), Rubies(lo, 10), Rubies(hi, 10))
		end
	end
	local count = math.max(1, math.min(g.n, F.count or 1))
	local fee = MK:Fee(opts.p or ref, F.d) or 0
	if MK:Active() + count > MK:Rules().listingsMax then
		return opts, "limit"
	end
	if not ns.Rubies:Has(fee * count) then
		return opts, "rubies"
	end
	return opts, nil, nil, fee, count
end

local FORM_WHY = {
	barter0 = "A barter asks for something: Ask for...",
	price0 = "Its price: in rubies.",
	bounds = "A price out of its bounds.",
	asks2 = "What the barter asks is out of the bounds of the thing.",
}

function MUI:PaintSell()
	local f = self.frame
	local p = f and f.pages.sell
	if not (p and p:IsShown()) then
		return
	end
	self:PlaceRefresh(p, "BOTTOMRIGHT", "BOTTOMRIGHT", -10, 4)
	local n = MK:News()
	local orders = n and n.orders or {}
	local mode = self.sellMode
	p.tabThings:Paint(mode == "things", L["My things"])
	p.tabOrders:Paint(mode == "orders", CuratorOctoFull.Length(orders) > 0 and string.format(L["Buy orders (%d)"], CuratorOctoFull.Length(orders)) or L["Buy orders"])
	local text = string.lower(p.search:Text())
	local list = {}
	if mode == "orders" then
		local sellable = MK:Sellable()
		for _, o in ipairs(orders) do
			if text == "" or string.find(string.lower(MUI.AskText(o.ask)), text, 1, true) then
				list[CuratorOctoFull.Length(list) + 1] = { order = o, can = self:Givable({ o.ask }, sellable) ~= nil }
			end
		end
	else
		self.things = self:Things()
		for _, g in ipairs(self.things) do
			if (self.sellType == "all" or g.it.k == self.sellType) and (text == "" or string.find(string.lower(MUI.Title(g.it)), text, 1, true)) then
				list[CuratorOctoFull.Length(list) + 1] = g
			end
		end
	end
	p.things.heads[2].text:SetText(mode == "orders" and "" or GW("AUCTION_HOUSE_BROWSE_HEADER_QUANTITY", "Avail."))
	p.things.heads[3].text:SetText(mode == "orders" and L["Price"] or L["Median"])
	local empty = (CuratorOctoFull.Length(list) == 0) and (mode == "orders" and L["No buy order open for what you have."] or L["Nothing of your collection can go now."]) or nil
	p.things:SetList(list, function(ln, x)
		local c = ln.cells
		if x.order then
			local o = x.order
			MUI.SetIcon(c[1].icon, { k = o.ask.k, npc = o.ask.npc, series = o.ask.series, edition = o.ask.edition })
			CuratorOctoFull.SetDesaturated(c[1].icon, not x.can)
			c[1]:SetText(MUI.AskText(o.ask))
			Color(c[1], x.can and GOLD or DIM)
			c[2]:SetText("")
			c[3]:SetText(Rubies(o.price, 13))
			ln:SetSelected(self.sellOrder ~= nil and self.sellOrder.id == o.id)
		else
			MUI.SetIcon(c[1].icon, x.it)
			CuratorOctoFull.SetDesaturated(c[1].icon, false)
			c[1]:SetText(MUI.Title(x.it, 2))
			Color(c[1], MUI.Color(x.it))
			c[2]:SetText(tostring(x.n))
			local q = n and n.prices[MK.Spec(x.it)]
			c[3]:SetText((q and q.median) and Rubies(q.median, 13) or "")
			ln:SetSelected(self.sellKey == x.key)
		end
	end, empty)
	if mode == "orders" then
		p.count:SetText("")
		p.form:Hide()
		p.fill:Show()
		self:PaintFill()
	else
		local total = 0
		for _, g in ipairs(self.things or {}) do
			total = total + g.n
		end
		p.count:SetText(string.format(L["%d things can go  ·  %d of %d listings at once"], total, MK:Active(), MK:Rules().listingsMax))
		p.fill:Hide()
		p.form:Show()
		self:PaintForm()
	end
end

function MUI:PaintForm()
	local fm = self.frame and self.frame.pages.sell.form
	if not (fm and fm:IsShown()) then
		return
	end
	local g = self:ChosenThing()
	local F = self.form
	for _, x in ipairs({ fm.icon, fm.name, fm.badges, fm.sheet, fm.only, fm.why }) do
		CuratorOctoFull.SetShown(x, g ~= nil)
	end
	CuratorOctoFull.SetShown(fm.empty, g == nil)
	CuratorOctoFull.SetShown(fm.none, g == nil)
	-- (the rows shown, top to bottom: as the auction house of the game, its price, its duration, its deposit and its total
	-- even before a thing is chosen)
	local it = g and g.it
	local card = it and (it.k == "c" or it.k == "w")
	local dw = it and self:FormWear(it)
	local show = {
		[fm.rowCount] = g ~= nil and g.n > 1, [fm.rowPrice] = true, [fm.rowRef] = g ~= nil, [fm.rowDays] = true,
		[fm.rowWear] = card, [fm.rowLine] = g ~= nil, [fm.rowBarter] = g ~= nil, [fm.rowMore] = g ~= nil and CuratorOctoFull.Length(F.asks) > 0,
		[fm.rowFee] = true, [fm.rowTotal] = true, [fm.rowGet] = g ~= nil,
	}
	local y = -92
	for _, r in ipairs(fm.rows) do
		if show[r] then
			r:ClearAllPoints()
			r:SetPoint("TOPLEFT", 11, y)
			r:Show()
			y = y - r:GetHeight() - 6
		else
			r:Hide()
		end
	end
	fm.list:ClearAllPoints()
	fm.list:SetPoint("TOPLEFT", 11 + 74, y - 6)
	if not g then
		fm.price:Set(nil)
		CuratorOctoFull.SetEnabled(fm.price, false)
		CuratorOctoFull.SetEnabled(fm.days, false)
		fm.fee:SetText("")
		fm.total:SetText("")
		CuratorOctoFull.SetEnabled(fm.list, false)
		return
	end
	CuratorOctoFull.SetEnabled(fm.days, true)
	MUI.SetIcon(fm.icon, it)
	fm.name:SetText(MUI.Name(it))
	Color(fm.name, MUI.Color(it))
	fm.badges:SetText(table.concat(MUI.Badges(it), "  ·  "))
	local ref = MK:Ref(it, dw)
	local n = MK:News()
	local q = n and n.prices[MK.Spec(it)]
	-- (1.15.1, his word of November 17: no bounds any more, its reference alone; Market.lua, MK:Bounds)
	local refText = string.format(L["Reference %s"], Rubies(ref, 10))
	if q and q.median then
		refText = refText .. "  ·  " .. string.format(L["median %s (%d sales)"], Rubies(q.median, 10), q.n)
	end
	-- (1.15.4, his word: « pas d'estimation niveau prix »: a souvenir, none)
	if MK.NoRef(it) then
		refText = L["No price of reference: its seller sets it."]
	end
	-- (what the reseller would give for it)
	local RV = ns.Reseller
	local cardOf = MUI.Card(it)
	if cardOf and it.f ~= "c" and RV and RV.Offer then
		refText = refText .. "  ·  " .. string.format(L["reseller %s"], Rubies(RV:Offer(cardOf, FIN[it.f] or "normal"), 10))
	end
	S.Fit(fm.ref, refText, SELL_W - CTRL_X - 6, 10, 7.5)
	CuratorOctoFull.SetEnabled(fm.price, not F.only)
	local base = (not F.only and F.p) or ref
	-- (the duration chosen said again when it changed)
	Sync(fm.days, tostring(F.d))
	local count = math.max(1, math.min(g.n, F.count or 1))
	local fee = MK:Fee(base, F.d) or 0
	fm.fee:SetText(Rubies(fee * count, 13) .. "  " .. L["(given back if it sells)"])
	if F.only then
		fm.total:SetText(L["Barter"])
	else
		fm.total:SetText(F.p and Rubies(F.p * count, 13) or "")
	end
	-- the barter: its chips, then Ask for... while there is room
	local slots = CuratorOctoFull.Length(F.asks) + ((CuratorOctoFull.Length(F.asks) < MK.ASKS) and 1 or 0)
	local w = math.floor((SELL_W - 22 - (CTRL_X - 11) - (slots - 1) * 4) / math.max(1, slots))
	for i, b in ipairs(fm.chips) do
		local a = F.asks[i]
		CuratorOctoFull.SetShown(b, a ~= nil)
		if a then
			b:SetWidth(w)
			b:ClearAllPoints()
			b:SetPoint("LEFT", fm.barterL, "RIGHT", 18 + (i - 1) * (w + 4), 0)
			b:SetText(MUI.AskText(a))
		end
	end
	CuratorOctoFull.SetShown(fm.ask, CuratorOctoFull.Length(F.asks) < MK.ASKS)
	fm.ask:SetWidth(w)
	fm.ask:ClearAllPoints()
	fm.ask:SetPoint("LEFT", fm.barterL, "RIGHT", 18 + CuratorOctoFull.Length(F.asks) * (w + 4), 0)
	Sync(fm.ac, F.ac or -1)
	-- several at once
	fm.of:SetText(string.format(L["of %d"], g.n))
	-- (1.15.0) its wear: what its seller says of a card not appraised; one appraised, its grade
	CuratorOctoFull.SetShown(fm.wear, card and dw ~= nil)
	CuratorOctoFull.SetShown(fm.wearT, card and dw == nil)
	if card and dw then
		Sync(fm.wear, tostring(dw) .. ":" .. tostring(g.key))
	elseif card then
		local grade = it.k == "c" and (it.g or 0) / 100 or (tonumber(it.grade) or 0)
		fm.wearT:SetText(string.format(L["Appraised: %s"], ns.Expertise.Text(grade)) .. "  " .. MUI.Times(MK:WearPct(it)))
	end
	-- what a sale gives
	local get = {}
	if not F.only and F.p then
		get[CuratorOctoFull.Length(get) + 1] = string.format(L["Sold: you get %s (the share of the Cartel: %d %%)"], Rubies(MK:Net(F.p), 10), MK:Rules().commission)
	end
	if CuratorOctoFull.Length(F.asks) > 0 then
		get[CuratorOctoFull.Length(get) + 1] = L["Bartered: what it asks"] .. ((F.cp or 0) > 0 and (" + " .. Rubies(MK:Net(F.cp), 10)) or "")
	end
	S.Fit(fm.get, table.concat(get, "  ·  "), SELL_W - CTRL_X - 6, 10, 7.5)
	local _, why, extra = self:FormOpts(g)
	CuratorOctoFull.SetEnabled(fm.list, why == nil)
	fm.list:SetText(GW("AUCTION_HOUSE_POST_BUTTON", "Create Auction"))
	if why and FORM_WHY[why] then
		fm.why:SetText(L[FORM_WHY[why]] .. (extra and ("  " .. extra) or ""))
		fm.why:SetTextColor(RED[1], RED[2], RED[3])
	else
		self:Why(fm.why, why, extra)
	end
end

-- The thing chosen put on sale (so many at once): each its own listing, each its fee.
function MUI:ListChosen()
	local g = self:ChosenThing()
	if not g then
		return
	end
	local opts, why = self:FormOpts(g)
	if why then
		ns.Print(L[FORM_WHY[why] or WHY[why] or WHY.thing])
		return
	end
	local count = math.max(1, math.min(g.n, self.form.count or 1))
	local done, err = 0, nil
	for i = 1, count do
		local src = (g.it.k == "c" or g.it.k == "w") and g.srcs[i] or g.srcs[1]
		local n, w = MK:List(src, opts)
		if not n then
			err = w
			break
		end
		done = done + 1
	end
	if done > 0 then
		ns.Play(ns.SND.coins)
		ns.Print((done > 1 and string.format(L["%d put on sale: %s."], done, MUI.Name(g.it)) or string.format(L["Put on sale: %s."], MUI.Name(g.it)))
			.. " " .. L["It goes to the Exchange with your next save: Send now."])
		self.sellKey = nil
	end
	if err then
		ns.Print(L[WHY[err] or WHY.thing])
	end
	self:Paint()
end

function MUI:PaintFill()
	local fo = self.frame and self.frame.pages.sell.fill
	if not fo then
		return
	end
	local o = self.sellOrder
	if o then
		local now
		local n = MK:News()
		for _, x in ipairs(n and n.orders or {}) do
			if x.id == o.id then
				now = x
			end
		end
		self.sellOrder, o = now, now
	end
	CuratorOctoFull.SetShown(fo.none, o == nil)
	CuratorOctoFull.SetShown(fo.title, o ~= nil)
	CuratorOctoFull.SetShown(fo.text, o ~= nil)
	CuratorOctoFull.SetShown(fo.go, o ~= nil)
	CuratorOctoFull.SetShown(fo.why, o ~= nil)
	if not o then
		return
	end
	fo.title:SetText(string.format(L["Buy order of %s"], MK.Name(o.buyer)))
	local give, items = self:Givable({ o.ask })
	local lines = {
		string.format(L["Wants: %s"], MUI.AskText(o.ask)),
		string.format(L["Pays: %s"], Rubies(o.price, 12)) .. "  ·  " .. string.format(L["Time left: %s"], MUI.Left(o.ends)),
		string.format(L["You get: %s (the share of the Cartel: %d %%)"], Rubies(MK:Net(o.price), 12), MK:Rules().commission),
	}
	if items and items[1] then
		lines[CuratorOctoFull.Length(lines) + 1] = Hex({ 0.6, 0.9, 1 }) .. string.format(L["You give: %s"], MUI.Title(items[1])) .. "|r"
	end
	fo.text:SetText(table.concat(lines, "\n"))
	local ok, why, extra = MK:CanUse()
	if ok and not give then
		ok, why = false, "give"
	end
	CuratorOctoFull.SetEnabled(fo.go, ok)
	self:Why(fo.why, not ok and why or nil, extra)
end

-- The sale to the buy order chosen, asked first.
function MUI:AskFill()
	local o = self.sellOrder
	if not o then
		return
	end
	local give, items = self:Givable({ o.ask })
	if not give then
		ns.Print(L[WHY.give])
		return
	end
	local d = self.frame and self.frame.dialog
	if not d then
		self:FillChosen()
		return
	end
	d:Ask(string.format(L["Buy order of %s"], MK.Name(o.buyer)) .. "\n" .. string.format(L["You give: %s"], items and items[1] and MUI.Title(items[1]) or MUI.AskText(o.ask)),
		Rubies(MK:Net(o.price), 14), L["Sell to this order"], function()
			MUI:FillChosen()
		end)
end

function MUI:FillChosen()
	local o = self.sellOrder
	if not o then
		return
	end
	local give = self:Givable({ o.ask })
	if not give then
		ns.Print(L[WHY.give])
		return
	end
	local n, why = MK:Fill(o, give[1])
	if n then
		ns.Play(ns.SND.coins)
		ns.Print(string.format(L["Sold to the order of %s: it goes with your next save (Send now). The first to arrive wins."], MK.Name(o.buyer)))
		self.sellOrder = nil
	else
		ns.Print(L[WHY[why] or WHY.thing])
	end
	self:Paint()
end

-------------------------------------------------------------------------------
-- My sales, my purchases: what is in deposit, on the way, and what happened
-------------------------------------------------------------------------------
local LIST_ROWS = 9
local STATE = {
	online = { "Online", GREEN }, hidden = { "Hidden for now", { 1, 0.6, 0.2 } }, waiting = { "Not sent yet", DIM },
	withdraw = { "Withdrawal asked", GOLD }, price = { "New price asked", GOLD },
}
local STATE_TIP = {
	online = "In the selection of the players.",
	hidden = "The website keeps it out of the selection for now (a save to check, a collection under watch): it comes back as soon as all is well.",
	waiting = "The website has not seen it yet: it goes with your next save (Send now).",
	withdraw = "It goes with your next save: the website gives it back if nobody bought it before.",
	price = "It goes with your next save: the website lowers its price if nobody bought it before.",
}
-- (why the website gave a thing back, refused it, refunded a purchase)
local SITE_WHY = {
	closed = "the Exchange was closed", kind = "a thing the Exchange does not take", price = "a price out of its bounds",
	fee = "its fee was not right", limit = "too many listings at once", rules = "the rules had changed",
	pair = "five sales a week between two players at most", self = "between two of your collections", gone = "sold before",
	day = "enough purchases for the day", cap = "enough displays for the week", e = "its time was over", w = "withdrawn",
	x = "taken back by the Exchange", f = "a ban",
}
local EVENT = {
	listed = "Listed", sold = "Sold to %s", back = "Came back", refused = "Refused", bought = "Bought from %s",
	refund = "Refunded", ordered = "Buy order placed", unfilled = "Buy order over",
}
MUI.STATE = STATE
local SELLER_EVENTS = { listed = true, sold = true, back = true, refused = true }
local BUYER_EVENTS = { bought = true, refund = true, ordered = true, unfilled = true }

-- The listings of mine in deposit: { n, l, it, price, state, ends }.
function MUI:Deposit()
	local m = MK:Db()
	local out = {}
	for n, l in pairs(m and m.ls or {}) do
		local st, s = MK:StateOf(n)
		local state = (m.wd[n] and "withdraw") or (m.pc[n] and "price") or st
		out[CuratorOctoFull.Length(out) + 1] = { n = n, l = l, it = MK.Unpack(l.it), price = MK:PriceOf(n), state = state, ends = s and s.ends }
	end
	table.sort(out, function(a, b)
		return a.n > b.n
	end)
	return out
end

-- The buy orders of mine: { n, o, ask, price, state, ends }.
function MUI:Orders()
	local m = MK:Db()
	local out = {}
	for n, o in pairs(m and m.od or {}) do
		local st, s = MK:StateOf(n, true)
		out[CuratorOctoFull.Length(out) + 1] = { n = n, o = o, ask = MK.ReadAsk(o.k), price = o.p, state = m.wd[n] and "withdraw" or st, ends = s and s.ends }
	end
	table.sort(out, function(a, b)
		return a.n > b.n
	end)
	return out
end

-- The purchases on their way: { n, b, it, paid }.
function MUI:OnTheWay()
	local m = MK:Db()
	local out = {}
	for n, b in pairs(m and m.bu or {}) do
		out[CuratorOctoFull.Length(out) + 1] = { n = n, b = b, it = MK.Unpack(b.it or ""), paid = b.p }
	end
	for n, x in pairs(m and m.fl or {}) do
		out[CuratorOctoFull.Length(out) + 1] = { n = n, fill = x, it = MK.Unpack(x.it or ""), paid = x.p }
	end
	table.sort(out, function(a, b)
		return a.n > b.n
	end)
	return out
end

-- What happened (kinds: SELLER_EVENTS or BUYER_EVENTS), the newest first.
function MUI:History(kinds)
	local m = MK:Db()
	local out = {}
	for i = CuratorOctoFull.Length((m and m.h or {})), 1, -1 do
		local h = m.h[i]
		if type(h) == "table" and kinds[h.k] then
			out[CuratorOctoFull.Length(out) + 1] = h
		end
	end
	return out
end

-- An event in words: its line, the rubies it moved (+ in, - out), its colour.
function MUI.Event(h)
	local what = L[EVENT[h.k] or h.k]
	if h.k == "sold" or h.k == "bought" then
		what = string.format(what, h.w or "?")
	elseif (h.k == "back" or h.k == "refused" or h.k == "refund" or h.k == "unfilled") and h.w and SITE_WHY[h.w] then
		what = what .. ": " .. L[SITE_WHY[h.w]]
	end
	local p = tonumber(h.p)
	local money, col = "", WHITE
	if h.k == "sold" or h.k == "refund" or h.k == "unfilled" then
		money, col = p and p > 0 and ("+" .. Rubies(p, 10)) or "", GREEN
	elseif h.k == "bought" or h.k == "ordered" then
		money, col = p and p > 0 and ("-" .. Rubies(p, 10)) or "", WHITE
	elseif h.k == "listed" then
		money = p and Rubies(p, 10) or L["Barter"]
	elseif h.k == "back" or h.k == "refused" then
		col = { 1, 0.6, 0.2 }
	end
	return what, money, col
end

-- The thing of an event (a thing, or what an order asked).
local function EventThing(h)
	if h.k == "ordered" or h.k == "unfilled" then
		local a = MK.ReadAsk(h.it or "")
		return nil, a
	end
	return MK.Unpack(h.it or ""), nil
end

-- The thing of an event come back, among the things that can go now (nil: no longer there).
function MUI:BackThing(h)
	local it = MK.Unpack(h.it or "")
	if not it then
		return nil
	end
	local key = MK.Ident(it)
	key = ((it.k == "c" or it.k == "w") and key) or (key == nil and h.it) or MK.Pack(it)
	for _, g in ipairs(self:Things()) do
		if g.key == key then
			return g
		end
	end
	return nil
end

-- The price it was put on sale at last (its history).
function MUI:LastListed(pack)
	for _, h in ipairs(self:History({ listed = true })) do
		if h.it == pack then
			return h.p
		end
	end
	return nil
end

-- A thing come back on the page Sell, chosen, its price of before.
function MUI:Relist(h)
	local g = self:BackThing(h)
	if not g then
		return
	end
	self:Page("sell")
	self.sellMode = "things"
	self:ChooseThing(g, { p = self:LastListed(h.it) })
end

-------------------------------------------------------------------------------
-- (1.15.1) The page Auctions of the auction house of the game: its two tabs at its top (Auctions: my sales; Bids: my
-- purchases and my buy orders), what they hold on the left (AuctionHouseAuctionsSummaryList), the list on the right, its
-- buttons at its foot on the right (Cancel Auction...)
-------------------------------------------------------------------------------
-- A line of what a tab holds, on the left (AuctionHouseAuctionsSummaryLineTemplate: 21 high, its words in gold, lit when
-- chosen): b:Paint(on, text).
local function SummaryLine(parent)
	local b = CreateFrame("Button", nil, parent)
	CuratorOctoFull.SetSize(b, 148, 21)
	b.text = S.Text(b, "GameFontNormal", "LEFT")
	b.text:SetPoint("LEFT", 4, 0)
	b.text:SetPoint("RIGHT", -4, 0)
	CuratorOctoFull.SetWordWrap(b.text, false)
	b.sel = b:CreateTexture(nil, "OVERLAY")
	b.sel:SetAllPoints()
	S.Atlas(b.sel, "auctionhouse-ui-row-select")
	b.sel:SetBlendMode("ADD")
	b.sel:SetAlpha(0.8)
	b.sel:Hide()
	b.hl = b:CreateTexture(nil, "HIGHLIGHT")
	b.hl:SetAllPoints()
	S.Atlas(b.hl, "auctionhouse-ui-row-highlight")
	b.hl:SetBlendMode("ADD")
	function b:Paint(on, text)
		CuratorOctoFull.SetShown(self.sel, on and true or false)
		self.text:SetText(text or "")
	end
	return b
end

-- The frame of the page Auctions (its tabs, what they hold, its list): the same for my sales and my purchases.
function MUI:AuctionsFrame(f, key, cols, entries, onClick, onEnter, listHigh)
	local p = CreateFrame("Frame", nil, f)
	p:SetAllPoints(f)
	p:SetFrameLevel(f:GetFrameLevel() + 2)
	p:Hide()
	-- (its tabs at its top: Auctions, Bids)
	p.topTabs = {}
	for i, t in ipairs({ { "mine", GW("AUCTION_HOUSE_AUCTIONS_SUB_TAB", "Auctions") }, { "bought", GW("AUCTION_HOUSE_BIDS_SUB_TAB", "Bids") } }) do
		local i, t = i, t; local b = TopTab(p, "CuratorMarket" .. key .. "Tab" .. i, t[2])
		if i == 1 then
			b:SetPoint("BOTTOMLEFT", p, "TOPLEFT", 47, -75)
		else
			b:SetPoint("LEFT", p.topTabs[1], "RIGHT", -3, 0)
		end
		b:SetSelected(t[1] == key)
		CuratorOctoFull.SetScript(b, "OnClick", function()
			ns.Play(ns.SND.click)
			MUI:Page(t[1])
		end)
		b.key = t[1]
		p.topTabs[i] = b
	end
	-- (what it holds, on the left)
	p.summary = AHInset(p, "Interface\\QuestFrame\\UI-TextBackground-BackdropBackground", 138, 434, 3, -2)
	CuratorOctoFull.SetSize(p.summary, 168, 438)
	p.summary:SetPoint("TOPLEFT", 4, -73)
	p.tabs = {}
	for i, e in ipairs(entries) do
		local b = SummaryLine(p.summary)
		b:SetPoint("TOPLEFT", 3, -3 - (i - 1) * 21)
		b.key = e
		p.tabs[i] = b
	end
	-- the list
	p.list = Table(p, 623, listHigh, cols, { gw = 595, gh = 414, onClick = onClick, onEnter = onEnter })
	p.list:SetPoint("TOPLEFT", 172, -74)
	p.rows = p.list.lines
	p.why = S.Text(p, "GameFontHighlightSmall", "LEFT")
	p.why:SetWidth(600)
	CuratorOctoFull.SetWordWrap(p.why, true)
	CuratorOctoFull.SetMaxLines(p.why, 2)
	return p
end

-- My sales: in deposit, what happened (history).
function MUI:BuildMine(f)
	self.mineTab = "deposit"
	local p = self:AuctionsFrame(f, "Mine", {
		{ text = GW("AUCTION_HOUSE_HEADER_ITEM", "Item"), icon = true, pad = 10 },
		{ text = L["State"], width = 150, pad = 8 },
		{ text = GW("AUCTION_HOUSE_HEADER_BUYOUT_PRICE", "Buyout Price"), width = 150, justify = "RIGHT", pad = 12 },
		{ text = L["Time left"], width = 76, pad = 8 },
	}, { "deposit", "history" }, function(x, button)
		MUI.mineChosen = x
		ns.Play(ns.SND.click)
		if button == "RightButton" then
			local it = x.it or (x.h and EventThing(x.h))
			if it then
				MUI:Sheet(it)
			end
		end
		MUI:PaintMine()
	end, function(r, x)
		if x.h then
			local it = EventThing(x.h)
			if it then
				MUI:Tooltip(r, it, { { " " }, { date("%d/%m/%Y %H:%M", tonumber(x.h.t) or 0), DIM } })
			end
		elseif x.it then
			local extra = { { " " }, { L[STATE[x.state] and STATE[x.state][1] or "?"], STATE[x.state] and STATE[x.state][2] or WHITE },
				{ L[STATE_TIP[x.state] or ""], DIM } }
			if x.l.tr then
				local asks = {}
				for _, a in ipairs(x.l.tr) do
					asks[CuratorOctoFull.Length(asks) + 1] = MK.ReadAsk(a)
				end
				extra[CuratorOctoFull.Length(extra) + 1] = { string.format(L["Barter: %s"], BarterText(asks, x.l.cp)), { 0.6, 0.9, 1 } }
			end
			MUI:Tooltip(r, x.it, extra)
		end
	end, 419)
	p.tabDeposit, p.tabHistory = p.tabs[1], p.tabs[2]
	CuratorOctoFull.SetScript(p.tabDeposit, "OnClick", function()
		MUI.mineTab, MUI.mineChosen = "deposit", nil
		ns.Play(ns.SND.click)
		MUI:PaintMine()
	end)
	CuratorOctoFull.SetScript(p.tabHistory, "OnClick", function()
		MUI.mineTab, MUI.mineChosen = "history", nil
		ns.Play(ns.SND.click)
		MUI:PaintMine()
	end)
	p.why:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 6, -3)
	-- (its buttons at its foot on the right: Cancel Auction; a lower price, its three boxes; Put on sale again)
	p.withdraw = S.Button(p, GW("AUCTION_HOUSE_CANCEL_AUCTION_BUTTON", "Cancel Auction"), 158, 22)
	p.withdraw:SetPoint("BOTTOMRIGHT", -3, 5)
	CuratorOctoFull.SetScript(p.withdraw, "OnClick", function()
		local x = MUI.mineChosen
		if not (x and x.n) then
			return
		end
		local function Go()
			local ok, why = MK:Withdraw(x.n)
			ns.Print(ok and L["Withdrawal asked: it goes with your next save (Send now). It comes back if nobody bought it before."] or L[WHY[why] or WHY.thing])
			MUI:Paint()
		end
		if f.dialog then
			f.dialog:Ask(L["Cancel this auction?"] .. "\n" .. (x.it and MUI.Name(x.it) or ""), x.price and Rubies(x.price, 14) or nil,
				rawget(_G, "YES") or L["Yes"], Go, rawget(_G, "NO") or L["No"])
		else
			Go()
		end
	end)
	p.lower = S.Button(p, L["Lower the price"], 120, 22)
	p.lower:SetPoint("RIGHT", p.withdraw, "LEFT", -10, 0)
	CuratorOctoFull.SetScript(p.lower, "OnClick", function()
		local x = MUI.mineChosen
		local v = p.newPrice:Get()
		if x and x.n and v then
			local ok, why, lo = MK:Reprice(x.n, v)
			if ok then
				ns.Play(ns.SND.coins)
				ns.Print(string.format(L["New price asked: %s. It goes with your next save (Send now)."], Rubies(v, 12)))
				p.newPrice:Set(nil)
			elseif why == "price" then
				ns.Print(string.format(L["A lower price, from %s."], Rubies(lo or 1, 12)))
			else
				ns.Print(L[WHY[why] or WHY.thing])
			end
			MUI:Paint()
		end
	end)
	p.newPrice = MoneyBox(p, true, L["new price"], function()
		MUI:PaintMine()
	end)
	p.newPrice:SetPoint("RIGHT", p.lower, "LEFT", -6, 0)
	p.again = S.Button(p, L["Put on sale again"], 158, 22)
	p.again:SetPoint("BOTTOMRIGHT", -3, 5)
	CuratorOctoFull.SetScript(p.again, "OnClick", function()
		local x = MUI.mineChosen
		if x and x.h then
			MUI:Relist(x.h)
		end
	end)
	return p
end

function MUI:PaintMine()
	local f = self.frame
	local p = f and f.pages.mine
	if not (p and p:IsShown()) then
		return
	end
	self:PlaceRefresh(p.list, "BOTTOMRIGHT", "TOPRIGHT", -4, 3)
	local deposit = self:Deposit()
	p.tabDeposit:Paint(self.mineTab == "deposit", string.format(L["In deposit (%d)"], CuratorOctoFull.Length(deposit)))
	p.tabHistory:Paint(self.mineTab == "history", L["History"])
	local history = self.mineTab == "history"
	p.list.heads[2].text:SetText(history and L["What happened"] or L["State"])
	p.list.heads[3].text:SetText(history and L["Rubies"] or GW("AUCTION_HOUSE_HEADER_BUYOUT_PRICE", "Buyout Price"))
	p.list.heads[4].text:SetText(history and L["Date"] or L["Time left"])
	local list = {}
	if history then
		for _, h in ipairs(self:History(SELLER_EVENTS)) do
			list[CuratorOctoFull.Length(list) + 1] = { h = h, key = "h" .. tostring(h.t) .. (h.it or "") .. h.k }
		end
	else
		for _, x in ipairs(deposit) do
			x.key = "n" .. x.n
			list[CuratorOctoFull.Length(list) + 1] = x
		end
	end
	local chosen = self.mineChosen
	local still
	for _, x in ipairs(list) do
		if chosen and x.key == chosen.key then
			still = x
		end
	end
	self.mineChosen, chosen = still, still
	p.list:SetList(list, function(ln, x)
		local c = ln.cells
		if x.h then
			local it = EventThing(x.h)
			MUI.SetIcon(c[1].icon, it)
			c[1]:SetText(it and MUI.Title(it, 2) or "?")
			Color(c[1], it and MUI.Color(it) or WHITE)
			local what, money, col = MUI.Event(x.h)
			c[2]:SetText(what)
			Color(c[2], col)
			c[3]:SetText(money)
			c[4]:SetText(date("%d/%m", tonumber(x.h.t) or 0))
		else
			MUI.SetIcon(c[1].icon, x.it)
			c[1]:SetText(x.it and MUI.Title(x.it, 2) or "?")
			Color(c[1], x.it and MUI.Color(x.it) or WHITE)
			local st = STATE[x.state] or STATE.waiting
			c[2]:SetText(L[st[1]])
			Color(c[2], st[2])
			c[3]:SetText(x.price and Rubies(x.price, 13) or L["Barter"])
			c[4]:SetText(x.state == "waiting" and "-" or MUI.Left(x.ends))
		end
		ln:SetSelected(chosen == x)
	end, (CuratorOctoFull.Length(list) == 0) and (history and L["Nothing yet."] or L["Nothing on sale. The page Sell puts your things in deposit at the Exchange."]) or nil)
	-- (what can be done with the one chosen)
	CuratorOctoFull.SetShown(p.withdraw, not history)
	CuratorOctoFull.SetShown(p.again, history)
	local ok, why, extra = MK:CanUse()
	if not history then
		local x = chosen
		local can = x ~= nil and x.state ~= "withdraw" and MK.at
		CuratorOctoFull.SetEnabled(p.withdraw, can and true or false)
		local v = p.newPrice:Get()
		local priced = x ~= nil and x.price ~= nil
		CuratorOctoFull.SetShown(p.newPrice, priced)
		CuratorOctoFull.SetShown(p.lower, priced)
		CuratorOctoFull.SetEnabled(p.lower, (can and x.price and x.state ~= "price" and v and v < x.price) and true or false)
		if not MK.at then
			self:Why(p.why, "away")
		elseif x then
			p.why:SetText(L[STATE_TIP[x.state] or ""])
			p.why:SetTextColor(DIM[1], DIM[2], DIM[3])
		else
			p.why:SetText("")
		end
	else
		p.newPrice:Hide()
		p.lower:Hide()
		local g = chosen and chosen.h and (chosen.h.k == "back" or chosen.h.k == "refused") and self:BackThing(chosen.h) or nil
		CuratorOctoFull.SetEnabled(p.again, g ~= nil and ok)
		self:Why(p.why, (not ok and why ~= "closed") and why or nil, extra)
	end
end

-- My purchases: on the way, my buy orders, what happened (history).
function MUI:BuildBought(f)
	self.boughtTab = "way"
	local p = self:AuctionsFrame(f, "Bought", {
		{ text = GW("AUCTION_HOUSE_HEADER_ITEM", "Item"), icon = true, pad = 10 },
		{ text = L["State"], width = 170, pad = 8 },
		{ text = L["Price"], width = 140, justify = "RIGHT", pad = 12 },
		{ text = L["Time left"], width = 76, pad = 8 },
	}, { "way", "orders", "history" }, function(x, button)
		MUI.boughtChosen = x
		ns.Play(ns.SND.click)
		if button == "RightButton" and x.it then
			MUI:Sheet(x.it)
		end
		MUI:PaintBought()
	end, function(r, x)
		local it = x.it or (x.h and EventThing(x.h))
		if it then
			MUI:Tooltip(r, it, x.h and { { " " }, { date("%d/%m/%Y %H:%M", tonumber(x.h.t) or 0), DIM } } or nil)
		elseif x.ask then
			GameTooltip:SetOwner(r, "ANCHOR_RIGHT")
			GameTooltip:AddLine(L["Buy order"], 1, 1, 1)
			GameTooltip:AddLine(MUI.AskText(x.ask), GOLD[1], GOLD[2], GOLD[3], true)
			GameTooltip:AddLine(L["Its rubies wait in deposit: they come back if nobody answers it."], 0.85, 0.85, 0.85, true)
			GameTooltip:Show()
		end
	end, 365)
	for _, b in ipairs(p.tabs) do
		local _, b = _, b; CuratorOctoFull.SetScript(b, "OnClick", function(self)
			MUI.boughtTab, MUI.boughtChosen = self.key, nil
			ns.Play(ns.SND.click)
			MUI:PaintBought()
		end)
	end
	p.why:SetPoint("BOTTOMLEFT", p, "BOTTOMLEFT", 176, 8)
	p.why:SetWidth(440)
	CuratorOctoFull.SetMaxLines(p.why, 1)
	p.withdraw = S.Button(p, L["Withdraw the order"], 158, 22)
	p.withdraw:SetPoint("BOTTOMRIGHT", -3, 5)
	CuratorOctoFull.SetScript(p.withdraw, "OnClick", function()
		local x = MUI.boughtChosen
		if not (x and x.n and x.ask) then
			return
		end
		local function Go()
			local ok, why = MK:Withdraw(x.n)
			ns.Print(ok and L["Withdrawal asked: it goes with your next save (Send now). Its rubies come back if nobody answered it before."] or L[WHY[why] or WHY.thing])
			MUI:Paint()
		end
		if f.dialog then
			f.dialog:Ask(L["Withdraw this buy order?"] .. "\n" .. MUI.AskText(x.ask), Rubies(x.price, 14), rawget(_G, "YES") or L["Yes"], Go, rawget(_G, "NO") or L["No"])
		else
			Go()
		end
	end)
	-- (a buy order: what, its price in three boxes, its days, the button; its reference under it)
	self.order = { d = DefaultDays() }
	p.what = S.Button(p, L["Ask for..."], 170, 22)
	p.what:SetPoint("TOPLEFT", p.list, "BOTTOMLEFT", 4, -6)
	CuratorOctoFull.SetWordWrap(p.what.label, false)
	CuratorOctoFull.SetScript(p.what, "OnClick", function()
		MUI:Pick(L["What do you want to buy?"], function(spec)
			MUI.order.ask = MK.ReadAsk(spec)
			if MUI.order.ask then
				local lo, hi = MK:Bounds(MK:RefAsk(MUI.order.ask))
				MUI.order.p = math.max(lo, math.min(hi, MK:RefAsk(MUI.order.ask)))
				p.price:Set(MUI.order.p)
			end
			MUI:PaintBought()
		end)
	end)
	p.price = MoneyBox(p, true, L["Price"], function(_, user)
		if user then
			MUI.order.p = p.price:Get()
			MUI:PaintBought()
		end
	end)
	p.price:SetPoint("LEFT", p.what, "RIGHT", 8, 0)
	p.days = S.Dropdown(p, 120)
	p.days:SetPoint("LEFT", p.price, "RIGHT", 10, -1)
	p.days:SetupMenu(function(_, root)
		for _, o in ipairs(DayList()) do
			local _, o = _, o; root:CreateRadio(o.text, function()
				return MUI.order.d == o.key
			end, function()
				MUI.order.d = o.key
				MUI:PaintBought()
			end, o.key)
		end
	end)
	p.place = S.Button(p, L["Place the order"], 140, 22)
	p.place:SetPoint("LEFT", p.days, "RIGHT", 10, 1)
	CuratorOctoFull.SetScript(p.place, "OnClick", function()
		local o = MUI.order
		if not (o.ask and o.p) then
			return
		end
		local function Go()
			local n, why, lo, hi = MK:Order(MK.AskText(o.ask), o.p, o.d)
			if n then
				ns.Play(ns.SND.coins)
				ns.Print(string.format(L["Buy order placed: %s for %s. Its rubies wait in deposit; it goes with your next save (Send now)."], MUI.AskText(o.ask), Rubies(o.p, 12)))
				o.ask, o.p = nil, nil
				p.price:Set(nil)
			elseif why == "price" then
				ns.Print(string.format(L["Its price: from %s to %s."], Rubies(lo or 1, 12), Rubies(hi or 1, 12)))
			else
				ns.Print(L[WHY[why] or WHY.thing])
			end
			MUI:Paint()
		end
		if f.dialog then
			f.dialog:Ask(L["Buy order"] .. "\n" .. MUI.AskText(o.ask), Rubies(o.p, 14), L["Place the order"], Go)
		else
			Go()
		end
	end)
	p.orderRef = S.Text(p, "GameFontDisableSmall", "LEFT")
	p.orderRef:SetPoint("TOPLEFT", p.what, "BOTTOMLEFT", 2, -6)
	p.orderRef:SetWidth(600)
	CuratorOctoFull.SetWordWrap(p.orderRef, false)
	return p
end

function MUI:PaintBought()
	local f = self.frame
	local p = f and f.pages.bought
	if not (p and p:IsShown()) then
		return
	end
	self:PlaceRefresh(p.list, "BOTTOMRIGHT", "TOPRIGHT", -4, 3)
	local way, orders = self:OnTheWay(), self:Orders()
	for _, b in ipairs(p.tabs) do
		local text = (b.key == "way" and string.format(L["On the way (%d)"], CuratorOctoFull.Length(way))) or (b.key == "orders" and string.format(L["Buy orders (%d)"], CuratorOctoFull.Length(orders))) or L["History"]
		b:Paint(self.boughtTab == b.key, text)
	end
	local tab = self.boughtTab
	p.list.heads[2].text:SetText(tab == "history" and L["What happened"] or L["State"])
	p.list.heads[3].text:SetText(tab == "history" and L["Rubies"] or L["Price"])
	p.list.heads[4].text:SetText((tab == "history" and L["Date"]) or (tab == "way" and L["Since"]) or L["Time left"])
	local list = {}
	if tab == "history" then
		for _, h in ipairs(self:History(BUYER_EVENTS)) do
			list[CuratorOctoFull.Length(list) + 1] = { h = h, key = "h" .. tostring(h.t) .. (h.it or "") .. h.k }
		end
	elseif tab == "orders" then
		for _, x in ipairs(orders) do
			x.key = "o" .. x.n
			list[CuratorOctoFull.Length(list) + 1] = x
		end
	else
		for _, x in ipairs(way) do
			x.key = "b" .. x.n
			list[CuratorOctoFull.Length(list) + 1] = x
		end
	end
	local chosen
	for _, x in ipairs(list) do
		if self.boughtChosen and x.key == self.boughtChosen.key then
			chosen = x
		end
	end
	self.boughtChosen = chosen
	local empty = (CuratorOctoFull.Length(list) == 0) and ((tab == "history" and L["Nothing yet."]) or (tab == "orders" and L["No buy order. Below: what you want, its price, its days; its rubies wait in deposit."])
		or L["Nothing on its way. What you buy comes with the next mail of the Cartel."]) or nil
	p.list:SetList(list, function(ln, x)
		local c = ln.cells
		if x.h then
			local it, ask = EventThing(x.h)
			MUI.SetIcon(c[1].icon, it or (ask and { k = ask.k, npc = ask.npc, series = ask.series, edition = ask.edition }))
			c[1]:SetText(it and MUI.Title(it, 2) or (ask and MUI.AskText(ask)) or "?")
			Color(c[1], it and MUI.Color(it) or GOLD)
			local what, money, col = MUI.Event(x.h)
			c[2]:SetText(what)
			Color(c[2], col)
			c[3]:SetText(money)
			c[4]:SetText(date("%d/%m", tonumber(x.h.t) or 0))
		elseif x.ask then
			MUI.SetIcon(c[1].icon, { k = x.ask.k, npc = x.ask.npc, series = x.ask.series, edition = x.ask.edition })
			c[1]:SetText(MUI.AskText(x.ask))
			Color(c[1], GOLD)
			local st = STATE[x.state] or STATE.waiting
			c[2]:SetText(L[st[1]])
			Color(c[2], st[2])
			c[3]:SetText(Rubies(x.price, 13))
			c[4]:SetText(x.state == "waiting" and "-" or MUI.Left(x.ends))
		else
			MUI.SetIcon(c[1].icon, x.it)
			c[1]:SetText(x.it and MUI.Title(x.it, 2) or "?")
			Color(c[1], x.it and MUI.Color(x.it) or WHITE)
			c[2]:SetText(x.fill and L["Sold to an order: on its way"] or L["On its way"])
			Color(c[2], DIM)
			c[3]:SetText(x.b and x.b.gv and CuratorOctoFull.Length(x.b.gv) > 0 and (L["Barter"] .. ((x.paid or 0) > 0 and (" + " .. Rubies(x.paid, 12)) or "")) or Rubies(x.paid or 0, 13))
			c[4]:SetText(ns.Duration(math.max(0, Now() - (tonumber((x.b or x.fill).t) or Now()))))
		end
		ln:SetSelected(chosen == x)
	end, empty)
	local orderTab = tab == "orders"
	for _, x in ipairs({ p.what, p.price, p.days, p.place, p.orderRef }) do
		CuratorOctoFull.SetShown(x, orderTab)
	end
	CuratorOctoFull.SetShown(p.withdraw, orderTab and chosen ~= nil)
	CuratorOctoFull.SetEnabled(p.withdraw, chosen ~= nil and chosen.state ~= "withdraw" and MK.at and true or false)
	local ok, why, extra = MK:CanUse()
	if orderTab then
		local o = self.order
		Sync(p.days, o.d)
		p.what:SetText(o.ask and MUI.AskText(o.ask) or L["Ask for..."])
		if o.ask then
			local ref = MK:RefAsk(o.ask)
			local lo, hi = MK:Bounds(ref)
			-- (1.15.1, his word of November 17: no bounds any more, its reference alone; a price missing, said as such)
			p.orderRef:SetText(string.format(L["Reference %s"], Rubies(ref, 10)))
			if ok and not (o.p and o.p >= lo and o.p <= hi) then
				ok, why = false, "price0"
			end
			if ok and not ns.Rubies:Has(o.p) then
				ok, why = false, "rubies"
			end
			if ok and MK:Active() >= MK:Rules().listingsMax then
				ok, why = false, "limit"
			end
		else
			p.orderRef:SetText(L["A buy order: rubies in deposit for a precise thing; the first who sells it to you takes them."])
			ok = false
			why = nil
		end
		CuratorOctoFull.SetEnabled(p.place, ok)
		self:Why(p.why, (not ok and why ~= "closed") and why or nil, extra)
	else
		if tab == "way" and CuratorOctoFull.Length(list) > 0 then
			p.why:SetText(L["The next mail of the Cartel brings the answer: the thing, or what you gave, back."])
			p.why:SetTextColor(DIM[1], DIM[2], DIM[3])
		else
			self:Why(p.why, (not ok and why ~= "closed") and why or nil, extra)
		end
	end
end

-------------------------------------------------------------------------------
-- What a barter or a buy order asks for: a card (its finish, a grade from which), a booster, a display, a case
-------------------------------------------------------------------------------
local PICK_ROWS = 8
local PICK_KINDS = { { key = "c", label = "Cards" }, { key = "b", label = "Boosters" }, { key = "d", label = "Displays" }, { key = "x", label = "Cases" },
	{ key = "p", label = "Pallets" } }
local PICK_FIN = { { key = "n", label = "Normal" }, { key = "s", label = "Thunderforged" }, { key = "h", label = "Titanforged" }, { key = "c", label = "Corrupted" } }

-- The things that can be asked for, of a kind (text: in their names; album: of one album only, cards).
function MUI:Askable(kind, text, album)
	local out = {}
	local A = ns.Album
	local order = (A and A.Order and A:Order()) or ns.Series or {}
	if kind == "c" then
		for _, s in ipairs(order) do
			if album == "all" or s.key == album then
				for _, card in ipairs(s.list or {}) do
					local name = C:Name(card)
					if text == "" or string.find(string.lower(name), text, 1, true) then
						out[CuratorOctoFull.Length(out) + 1] = { k = "c", npc = card.npc, card = card, name = name, sub = C:SeriesName(s), color = ns.RARITY[card.rarity].text }
					end
				end
			end
		end
	elseif kind == "b" or kind == "d" then
		local D = ns.Displays
		for _, s in ipairs(order) do
			local ok = (kind == "b" and MK.AlbumKind(s) ~= nil) or (kind == "d" and D and D.Eligible(s))
			-- (1.14.0, his word: an album unlocked only)
			ok = ok and not MK:Locked({ k = kind, series = s.key })
			local name = C:SeriesName(s)
			if ok and (text == "" or string.find(string.lower(name), text, 1, true)) then
				out[CuratorOctoFull.Length(out) + 1] = { k = kind, series = s.key, name = MUI.Name({ k = kind, series = s.key }), sub = "", color = GOLD }
			end
		end
	elseif kind == "x" then
		local CS = ns.Cases
		for key in pairs(ns.Crates or {}) do
			if CS and CS:Known(key) then
				local name = CaseName(key)
				if text == "" or string.find(string.lower(name), text, 1, true) then
					out[CuratorOctoFull.Length(out) + 1] = { k = "x", edition = key, name = name, sub = "", color = GOLD }
				end
			end
		end
		table.sort(out, function(a, b)
			return a.edition < b.edition
		end)
	elseif kind == "p" then
		-- (1.15.1: a pallet of an edition, Pallets.lua)
		local PL = ns.Pallets
		for _, ed in ipairs(PL and PL.ORDER or {}) do
			if PL:Known(ed) then
				local name = PL:Name(ed)
				if text == "" or string.find(string.lower(name), text, 1, true) then
					out[CuratorOctoFull.Length(out) + 1] = { k = "p", edition = ed, name = name, sub = "", color = GOLD }
				end
			end
		end
	end
	return out
end

function MUI:BuildPicker()
	if self.picker then
		return self.picker
	end
	local f = self.frame
	local pk = CreateFrame("Frame", nil, f)
	pk:SetAllPoints(f.bg)
	pk:SetFrameLevel(f:GetFrameLevel() + 30)
	pk:EnableMouse(true)
	pk:Hide()
	pk.bg = pk:CreateTexture(nil, "BACKGROUND")
	pk.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(pk.bg, 0.04, 0.035, 0.03, 0.97)
	pk.edge = S.Inset(pk)
	pk.edge:SetAllPoints()
	-- (what it holds, over its inset)
	local c = CreateFrame("Frame", nil, pk)
	c:SetAllPoints()
	c:SetFrameLevel(pk.edge:GetFrameLevel() + 1)
	pk.c = c
	pk.kind, pk.album, pk.fin, pk.min, pk.cased, pk.page = "c", "all", "n", 0, false, 1
	local function Again()
		pk.page, pk.chosen = 1, nil
		MUI:PaintPicker()
	end
	pk.title = S.Text(c, "GameFontNormalLarge", "LEFT")
	pk.title:SetPoint("TOPLEFT", 14, -12)
	pk.tabs = {}
	for i, k in ipairs(PICK_KINDS) do
		local i, k = i, k; local b = SubTab(c, 110)
		b:SetPoint("TOPLEFT", 14 + (i - 1) * 114, -38)
		CuratorOctoFull.SetScript(b, "OnClick", function()
			pk.kind = k.key
			ns.Play(ns.SND.click)
			Again()
		end)
		b.key, b.text0 = k.key, L[k.label]
		pk.tabs[i] = b
	end
	pk.search = EditBox(c, 200, false, 40, L["Search"], Again)
	pk.search:SetPoint("TOPLEFT", 14, -64)
	pk.albumDd = SmallDrop(c, 230)
	pk.albumDd:SetPoint("LEFT", pk.search, "RIGHT", 8, 0)
	Menu(pk.albumDd, function() return AlbumList() end, function() return pk.album end, function(v) pk.album = v Again() end)
	pk.rows = {}
	for i = 1, PICK_ROWS do
		local i = i; local r = Row(c, 250, { { 180, "LEFT" } })
		r:SetPoint("TOPLEFT", 14, -92 - (i - 1) * ROW_H)
		r:SetWidth(480)
		CuratorOctoFull.SetScript(r, "OnClick", function(self)
			if self.x then
				pk.chosen = self.x
				ns.Play(ns.SND.click)
				MUI:PaintPicker()
			end
		end)
		CuratorOctoFull.SetScript(r, "OnDoubleClick", function(self)
			if self.x then
				pk.chosen = self.x
				MUI:PickChosen()
			end
		end)
		pk.rows[i] = r
	end
	pk.pager = S.Pager(c)
	pk.pager:SetPoint("TOPRIGHT", pk, "TOPLEFT", 494, -92 - PICK_ROWS * ROW_H - 2)
	CuratorOctoFull.SetScript(pk.pager.prev, "OnClick", function()
		pk.page = math.max(1, pk.page - (IsShiftKeyDown and IsShiftKeyDown() and S.JUMP or 1))
		MUI:PaintPicker()
	end)
	CuratorOctoFull.SetScript(pk.pager.next, "OnClick", function()
		pk.page = pk.page + (IsShiftKeyDown and IsShiftKeyDown() and S.JUMP or 1)
		MUI:PaintPicker()
	end)
	pk.empty = S.Text(c, "GameFontDisable", "CENTER")
	pk.empty:SetPoint("TOPLEFT", 14, -140)
	pk.empty:SetWidth(480)
	CuratorOctoFull.SetWordWrap(pk.empty, true)
	-- (on the right: its finish, a grade from which, in its case)
	local RX = 514
	pk.choice = S.Text(c, "GameFontNormal", "LEFT")
	pk.choice:SetPoint("TOPLEFT", RX, -92)
	pk.choice:SetWidth(W - RX - 20)
	CuratorOctoFull.SetWordWrap(pk.choice, true)
	pk.finL = Label(c, L["Finish"])
	pk.finL:SetPoint("TOPLEFT", RX, -128)
	pk.finDd = SmallDrop(c, 200)
	pk.finDd:SetPoint("TOPLEFT", RX, -142)
	Menu(pk.finDd, PICK_FIN, function() return pk.fin end, function(v)
		pk.fin = v
		if v == "c" then
			pk.min = 0
		end
		MUI:PaintPicker()
	end)
	pk.minL = Label(c, L["Its grade"])
	pk.minL:SetPoint("TOPLEFT", RX, -174)
	pk.minDd = SmallDrop(c, 200)
	pk.minDd:SetPoint("TOPLEFT", RX, -188)
	Menu(pk.minDd, function()
		local out = { { key = 0, text = L["Any copy"] } }
		for g = 1, 10 do
			out[CuratorOctoFull.Length(out) + 1] = { key = g, text = string.format(L["Appraised %d or more"], g) }
		end
		return out
	end, function() return pk.min end, function(v) pk.min = v MUI:PaintPicker() end)
	pk.casedBox = S.Check(c, L["In its protective case"])
	pk.casedBox:SetPoint("TOPLEFT", RX - 2, -128)
	CuratorOctoFull.SetScript(pk.casedBox, "OnClick", function(self)
		pk.cased = self:GetChecked() and true or false
		MUI:PaintPicker()
	end)
	pk.ref = S.Text(c, "GameFontDisableSmall", "LEFT")
	pk.ref:SetPoint("TOPLEFT", RX, -222)
	pk.ref:SetWidth(W - RX - 20)
	CuratorOctoFull.SetWordWrap(pk.ref, true)
	pk.ok = S.Button(c, L["Choose"], 110, 22)
	pk.ok:SetPoint("BOTTOMRIGHT", -14, 12)
	CuratorOctoFull.SetScript(pk.ok, "OnClick", function()
		MUI:PickChosen()
	end)
	pk.cancel = S.Button(c, L["Cancel"], 100, 22)
	pk.cancel:SetPoint("RIGHT", pk.ok, "LEFT", -6, 0)
	CuratorOctoFull.SetScript(pk.cancel, "OnClick", function()
		pk:Hide()
	end)
	self.picker = pk
	return pk
end

-- The spec of what the picker shows chosen (nil: nothing chosen).
function MUI:PickSpec()
	local pk = self.picker
	local x = pk and pk.chosen
	if not x then
		return nil
	end
	if x.k == "c" then
		return "c." .. x.npc .. "." .. pk.fin .. ((pk.fin ~= "c" and pk.min > 0) and ("." .. pk.min) or "")
	elseif x.k == "b" then
		return "b." .. x.series
	elseif x.k == "d" then
		return "d." .. x.series .. "." .. (pk.cased and "1" or "0")
	elseif x.k == "p" then
		return "p." .. x.edition
	end
	return "x." .. x.edition
end

-- What a barter or an order asks for, chosen: onPick(spec).
function MUI:Pick(title, onPick)
	local pk = self:BuildPicker()
	pk.title:SetText(title)
	pk.onPick, pk.chosen = onPick, nil
	pk:Show()
	ns.Play(ns.SND.open)
	self:PaintPicker()
end

function MUI:PickChosen()
	local pk = self.picker
	local spec = self:PickSpec()
	if not (pk and spec and MK.ReadAsk(spec)) then
		return
	end
	pk:Hide()
	ns.Play(ns.SND.click)
	if pk.onPick then
		pk.onPick(spec)
	end
end

function MUI:PaintPicker()
	local pk = self.picker
	if not (pk and pk:IsShown()) then
		return
	end
	for _, b in ipairs(pk.tabs) do
		b:Paint(pk.kind == b.key, b.text0)
	end
	Sync(pk.albumDd, pk.album)
	CuratorOctoFull.SetShown(pk.albumDd, pk.kind == "c")
	local list = self:Askable(pk.kind, string.lower(pk.search:Text()), pk.album)
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(list) / PICK_ROWS))
	pk.page = math.min(math.max(1, pk.page), pages)
	pk.pager:Set(pk.page, pages, string.format(L["Page %d/%d"], pk.page, pages))
	CuratorOctoFull.SetShown(pk.pager, pages > 1)
	local first = (pk.page - 1) * PICK_ROWS
	for i, r in ipairs(pk.rows) do
		local x = list[first + i]
		r.x = x
		if x then
			r:Show()
			MUI.SetIcon(r.icon, x)
			Fit(r.name, x.name)
			Color(r.name, x.color or WHITE)
			Fit(r.cols[1], x.sub or "")
			r:SetSelected(pk.chosen ~= nil and pk.chosen.k == x.k and pk.chosen.npc == x.npc and pk.chosen.series == x.series and pk.chosen.edition == x.edition)
		else
			r:Hide()
		end
	end
	CuratorOctoFull.SetShown(pk.empty, CuratorOctoFull.Length(list) == 0)
	pk.empty:SetText(L["Nothing of that name."])
	local x = pk.chosen
	local card = x and x.k == "c"
	CuratorOctoFull.SetShown(pk.finL, card)
	CuratorOctoFull.SetShown(pk.finDd, card)
	CuratorOctoFull.SetShown(pk.minL, card and pk.fin ~= "c")
	CuratorOctoFull.SetShown(pk.minDd, card and pk.fin ~= "c")
	CuratorOctoFull.SetShown(pk.casedBox, x ~= nil and x.k == "d")
	pk.casedBox:SetChecked(pk.cased)
	Sync(pk.finDd, pk.fin)
	Sync(pk.minDd, pk.min)
	local spec = self:PickSpec()
	local a = spec and MK.ReadAsk(spec)
	pk.choice:SetText(a and MUI.AskText(a) or L["Choose in the list."])
	pk.ref:SetText(a and string.format(L["Its value of reference: %s"], Rubies(MK:RefAsk(a), 10)) or "")
	CuratorOctoFull.SetEnabled(pk.ok, a ~= nil)
end

-------------------------------------------------------------------------------
-- The test of the author (his build): the Exchange on a copy of his collection, nothing kept; its news made up (a
-- selection of the albums, buy orders, the prices of the month), the website played here: what goes is judged at once,
-- the buyers and the sellers come by themselves. /curator test bourse again: back to his collection.
-------------------------------------------------------------------------------
local TEST_FR = {
	["(Test: the Exchange on a copy of your collection, nothing is kept. Its news are made up; the website is played here: Send now answers at once, buyers and sellers come by themselves. /curator test bourse again: back to your collection.)"] =
		"(Test : la Bourse sur une copie de ta collection, rien n'est gardé. Ses nouvelles sont inventées ; le site est joué ici : Envoyer maintenant répond tout de suite, des acheteurs et des vendeurs viennent tout seuls. Retape /curator test bourse pour revenir à ta collection.)",
	["(Test over: your own collection is back.)"] = "(Test terminé : ta vraie collection est revenue.)",
	["(Another test runs already: end it first.)"] = "(Un autre test est déjà en cours : termine-le d'abord.)",
	["(Test: the website answered.)"] = "(Test : le site a répondu.)",
}
local function TT(k)
	return (GetLocale and GetLocale() == "frFR" and TEST_FR[k]) or k
end
local TEST_NAMES = { "Thrall", "Jaina", "Sylvanas", "Varian", "Baine", "Tyrande", "Vol~27jin", "D~C3~A9londra", "Gelbin", "Rexxar" }
local TEST_MARKS = { "9999", "9A99", "A9A9", "AAAA", "8999", "9989", "7898", "A99A" }

local function Pick(list)
	return list[math.random(1, CuratorOctoFull.Length(list))]
end

-- A price of a thing made up: about its value of reference, in its bounds.
local function TestPrice(it)
	-- (1.15.4: a souvenir, a price as a seller would set it)
	if MK.NoRef(it) then
		return math.random(5, 300) * 1000
	end
	local ref = MK:Ref(it)
	local lo, hi = MK:Bounds(ref)
	return math.max(lo, math.min(hi, math.floor(ref * (0.6 + math.random() * 0.8))))
end

-- The news made up for the test: the market open, a selection of every album, buy orders for cards of the collection,
-- the prices of the month of the things alike.
function MUI:TestNews()
	local now = Now()
	local news = { t = now, v = now + 3 * 86400, open = true, opens = 0, msgs = {}, mine = {}, sel = {}, orders = {}, prices = {},
		favs = {}, rules = {} }
	for k, v in pairs(MK.DEFAULT) do
		news.rules[k] = v
	end
	local id = 5000
	local function Add(it, price, opts)
		opts = opts or {}
		local pack = MK.Pack(it)
		local x = MK.Unpack(pack)
		if not x then
			return
		end
		id = id + 1
		news.sel[CuratorOctoFull.Length(news.sel) + 1] = { id = id, ends = now + (opts.days or Pick({ 1, 3, 5, 7 })) * 86400 - math.random(0, 80000),
			price = price, count = opts.count or 1, from = price, seller = Pick(TEST_NAMES),
			ac = (math.random(1, 3) == 1) and math.random(0, MK.ACCROCHES - 1) or nil, asks = opts.asks or {}, cp = opts.cp or 0,
			pack = pack, it = x }
		local spec = MK.Ident(x)
		-- (1.15.4, his word: « pas d'estimation niveau prix »: a souvenir, no prices of the month)
		if spec and price and not news.prices[spec] and not MK.NoRef(x) then
			local pts = {}
			for i = 1, math.random(2, 8) do
				pts[i] = { math.random(0, 29), math.max(1, math.floor(price * (0.75 + math.random() * 0.5))) }
			end
			table.sort(pts, function(a, b)
				return a[1] > b[1]
			end)
			news.prices[spec] = { median = math.floor(price * (0.9 + math.random() * 0.2)), n = CuratorOctoFull.Length(pts), pts = pts }
		end
	end
	local FIN_PICK = { "n", "n", "n", "n", "s", "s", "h" }
	for _, s in ipairs(ns.Series or {}) do
		local list = s.list or {}
		for _ = 1, math.min(CuratorOctoFull.Length(list), 3) do
			local card = list[math.random(1, CuratorOctoFull.Length(list))]
			local it = { k = "c", npc = card.npc, f = Pick(FIN_PICK), g = 0, m = "", ce = 0, hg = 0, r = {}, ot = 0, ow = "", och = "", cor = 0 }
			if math.random(1, 5) == 1 then
				local g = math.random(70, 100) * 10
				it.g, it.hg, it.m, it.ce, it.sl = g, g, Pick(TEST_MARKS), math.random(100000, 999999), true
				if math.random(1, 3) == 1 then
					it.r = { { now - math.random(1, 40) * 86400, math.random(1, 4), math.random(10, 100) } }
				end
				it.ot = MUI.LAUNCH + math.random(0, 9 * 86400)
				it.ow = Pick({ "b", "f", "b", "k" })
				it.och = MK.Unesc(Pick(TEST_NAMES)) or ""
			end
			-- (1.14.0: a titanforged copy, its pattern; 1 November, the filters of the Bourse to try: one in two certified by a
			-- master of the mages)
			if it.f == "h" and ns.Copies then
				it.pt = ns.Copies.DrawPattern()
				local MG = ns.Mages
				if MG and math.random(1, 2) == 1 then
					it.tc = MG.Pack({ t = now - math.random(1, 20) * 86400, m = MG.TEST_MASTER })
				end
			end
			-- (1.15.0, his words of November 13, 7 h 59: « Quand on regarde un article il faut voir l'usure de la carte tel
			-- quelle ! ») its wear, as every copy of a collection has it (Wear.lua): its seed, its condition (the one its
			-- appraisal found, when it has one; else drawn from all of them, as a copy that comes)
			local W, E = ns.Wear, ns.Expertise
			if W and W.Pack and W.Store and W.MarksOfLevel then
				local rec = { wv = math.random(1, 999998) }
				local m = (it.g > 0 and E and E.DecodeMarks) and E.DecodeMarks(it.m) or nil
				local g = it.g > 0 and math.max(1, math.min(10, math.floor(it.g / 100 + 0.5))) or nil
				if not (m and g) then
					m = W.MarksOfLevel(W.Level(math.random()), math.random)
					g = W.Whole(m)
				end
				W.Store(rec, g, m)
				it.wear = W.Pack(rec)
			end
			Add(it, TestPrice(it), { count = MK.PlainCopy(it) and math.random(1, 4) or 1 })
		end
		if MK.AlbumKind(s) then
			local b = { k = "b", series = s.key }
			if math.random(1, 3) == 1 then
				Add(b, TestPrice(b), { count = math.random(1, 6) })
			end
			if ns.Displays and ns.Displays.Eligible(s) and math.random(1, 6) == 1 then
				local d = { k = "d", series = s.key, cased = math.random(1, 2) == 1 }
				Add(d, TestPrice(d))
			end
		end
	end
	-- (a reliquary, a barter or two, a case and its cards)
	local CI = ns.CrateItems
	local case = ns.Cases and ns.Cases.EDITION
	if case and CI and CI:Case(case) then
		Add({ k = "x", edition = case }, 250, { count = 3 })
		local c = CI:Case(case)
		-- (1.16.0: the industrial rank, 0, of a case that has it)
		for r = 0, 4 do
			local e = (c[r] and CuratorOctoFull.Length(c[r]) > 0) and Pick(c[r]) or nil
			local ap = math.random(1, 2) == 1
			local w = { k = "w", edition = case, rank = r, entry = e and e.key, f = Pick({ "n", "n", "t", "T" }), grade = math.random(3, 10),
				ot = MUI.LAUNCH + math.random(0, 9 * 86400), oh = "" }
			if ap then
				w.ap = { m = Pick(TEST_MARKS), ce = math.random(10000, 99999), at = now - 3600 }
			end
			-- (1 November, the filters of the Bourse to try: a titanforged one with its pattern, certified one time in two; one
			-- in three restored at an enchanter)
			local MG, W = ns.Mages, ns.Wear
			if w.f == "T" and ns.Copies then
				w.pt = ns.Copies.DrawPattern()
				if MG and math.random(1, 2) == 1 then
					w.tc = MG.Pack({ t = now - math.random(1, 20) * 86400, m = MG.TEST_MASTER })
				end
			end
			if W and W.Pack and math.random(1, 3) == 1 then
				w.wear = W.Pack({ w0 = Pick(TEST_MARKS) }, true)
			end
			-- (1.15.0: frosted by Jaina, one in three of an edition that has it, to see)
			local CSZ = ns.Cases
			if CSZ and CSZ.FrostChance and CSZ:FrostChance(case) and math.random(1, 3) == 1 then
				w.fz = CSZ.FrostShare()
			end
			if e then
				Add(w, TestPrice(w))
			end
		end
	end
	-- (1.15.4, his words of November 24, 1 h 27: the souvenirs at the Bourse, to see: a card of each grade, of the live of
	-- yesterday, and its packages not opened; their prices as their sellers set them, none of reference)
	local SV = ns.Souvenirs
	if SV and SV.Draw and SV.DayOf then
		local keys = {}
		for _, s in ipairs(ns.Series or {}) do
			if CuratorOctoFull.Length(keys) < 4 and SV.Album(s.key) then
				keys[CuratorOctoFull.Length(keys) + 1] = s.key
			end
		end
		if case and SV.Known(case) then
			keys[CuratorOctoFull.Length(keys) + 1] = case
		end
		local day = SV.Day(SV.DayOf(now - 86400))
		if CuratorOctoFull.Length(keys) > 0 and day then
			for g = 1, SV.TOP do
				local gg, s, e = SV.Draw(keys, g)
				if gg == g then
					local v = { k = "v", s = s, e = e, g = gg, pt = math.random(1, (ns.Patterns and ns.Patterns.MAX) or 19683), d = day,
						ot = now - math.random(3600, 9 * 86400), h = math.random(1, 4) == 1 and "k" or "p" }
					Add(v, TestPrice(v))
				end
			end
			local u = { k = "u", d = day, keys = keys }
			Add(u, TestPrice(u), { count = math.random(1, 3) })
		end
	end
	local mine = {}
	for _, x in ipairs(ns.Copies and ns.Copies:All() or {}) do
		mine[CuratorOctoFull.Length(mine) + 1] = x.card
	end
	for i = 1, math.min(2, CuratorOctoFull.Length(mine)) do
		local card = Pick(mine)
		local s = card.series
		if MK.AlbumKind(s) then
			local b = { k = "b", series = s.key }
			Add(b, nil, { asks = { { k = "c", npc = card.npc, f = "n", min = 0 } }, cp = i == 1 and 0 or 200 })
		end
	end
	-- (buy orders for cards of the collection)
	for i = 1, math.min(5, CuratorOctoFull.Length(mine)) do
		local card = Pick(mine)
		local a = { k = "c", npc = card.npc, f = "n", min = 0 }
		local ref = MK:RefAsk(a)
		local lo, hi = MK:Bounds(ref)
		news.orders[CuratorOctoFull.Length(news.orders) + 1] = { id = 7000 + i, ends = now + math.random(1, 7) * 86400, price = math.max(lo, math.min(hi, math.floor(ref * 1.1))),
			buyer = Pick(TEST_NAMES), spec = MK.AskText(a), ask = a }
	end
	return news
end

-- The website played here: what the save asks is judged at once (listings online, purchases come, withdrawals, new
-- prices, sales to the orders); now and then a buyer takes a listing, a seller answers an order. now: Send now.
function MUI:TestJudge(now)
	local news = MK.test and MK.test.news
	local db = ns.db
	local m = MK:Db()
	if not (self.testing and news and db and m) then
		return
	end
	local cid, t = db.cid, Now()
	local out = {}
	local function Say(body)
		out[CuratorOctoFull.Length(out) + 1] = body
	end
	local function Mine(n, order)
		for i, x in ipairs(news.mine) do
			if x.n == n and x.order == order then
				return x, i
			end
		end
		return nil
	end
	local function Gone(n, order)
		local _, i = Mine(n, order)
		if i then
			CuratorOctoFull.Remove(news.mine, i)
		end
	end
	for n in pairs(m.wd) do
		if m.ls[n] then
			Say(string.format(("back %d w"), n))
			Gone(n, false)
		elseif m.od[n] then
			Say(string.format(("oend %d w"), n))
			Gone(n, true)
		end
	end
	for n, p in pairs(m.pc) do
		local x = Mine(n, false)
		if x then
			x.price = p
		end
	end
	for n, b in pairs(m.bu) do
		local hit, at
		for i, x in ipairs(news.sel) do
			if x.id == b.l then
				hit, at = x, i
			end
		end
		if hit then
			-- (as the website says it: the purchase it closes, its aim, its rubies, what it gave)
			local given = (b.gv and CuratorOctoFull.Length(b.gv) > 0) and (" " .. table.concat(b.gv, " ")) or ""
			Say(string.format(("got %d 0 %s - %d %d %s%s"), n, hit.seller, Int(b.l), Int(b.p), hit.pack, given))
			hit.count = hit.count - 1
			if hit.count <= 0 then
				CuratorOctoFull.Remove(news.sel, at)
			end
		else
			Say(string.format(("ref %d gone"), n))
		end
	end
	for n, f in pairs(m.fl) do
		local hit, at
		for i, o in ipairs(news.orders) do
			if o.id == f.o then
				hit, at = o, i
			end
		end
		if hit then
			Say(string.format(("fsold %d %d %d %s %d %s"), n, MK:Net(hit.price), hit.price, hit.buyer, Int(f.o), f.it))
			CuratorOctoFull.Remove(news.orders, at)
		else
			Say(string.format(("fno %d gone"), n))
		end
	end
	-- (the buyers, the sellers: a listing online for a while, an order)
	for _, x in ipairs(news.mine) do
		local l = (not x.order) and m.ls[x.n]
		local o = x.order and m.od[x.n]
		if l and not m.wd[x.n] and t - (tonumber(l.t) or t) >= 20 and math.random() < 0.4 then
			local packs = {}
			for _, a in ipairs(l.tr or {}) do
				local ask = MK.ReadAsk(a)
				if ask and ask.k == "c" then
					packs[CuratorOctoFull.Length(packs) + 1] = MK.Pack({ k = "c", npc = ask.npc, f = ask.f, g = (ask.min or 0) * 100, m = (ask.min or 0) > 0 and "9999" or "",
						ce = (ask.min or 0) > 0 and math.random(100000, 999999) or 0, sl = true, hg = (ask.min or 0) * 100, r = {}, ot = 0, ow = "",
						och = "", cor = ask.f == "c" and 50 or 0 })
				elseif ask then
					packs[CuratorOctoFull.Length(packs) + 1] = MK.Pack({ k = ask.k, series = ask.series, cased = ask.cased, edition = ask.edition })
				end
			end
			local paid = l.p or l.cp or 0
			local p = m.pc[x.n] or l.p
			if p and CuratorOctoFull.Length(packs) == 0 then
				paid = p
			end
			x.sold = true
			-- (as the website says it: the listing it closes, its days, its fee, its thing, then what the buyer gave)
			local body = string.format(("sold %d %d %d %s %s %d %d %s"), x.n, MK:Net(paid) + Int(l.fee), paid, Pick(TEST_NAMES),
				math.random(1, 3) == 1 and "x" or "-", Int(l.d), Int(l.fee), l.it)
			Say(CuratorOctoFull.Length(packs) > 0 and (body .. " " .. table.concat(packs, " ")) or body)
		elseif o and not m.wd[x.n] and t - (tonumber(o.t) or t) >= 30 and math.random() < 0.4 then
			local ask = MK.ReadAsk(o.k)
			if ask and (ask.k ~= "c" or (ask.min or 0) == 0) then
				local it = ask.k == "c" and { k = "c", npc = ask.npc, f = ask.f, g = 0, m = "", ce = 0, hg = 0, r = {}, ot = 0, ow = "", och = "",
					cor = ask.f == "c" and 50 or 0 } or { k = ask.k, series = ask.series, cased = ask.cased, edition = ask.edition }
				x.sold = true
				Say(string.format(("ogot %d %s %d %s"), x.n, Pick(TEST_NAMES), Int(o.p), MK.Pack(it)))
			end
		end
	end
	for i = CuratorOctoFull.Length(news.mine), 1, -1 do
		if news.mine[i].sold then
			CuratorOctoFull.Remove(news.mine, i)
		end
	end
	-- (what is new: online)
	for n, l in pairs(m.ls) do
		if not Mine(n, false) and not m.wd[n] then
			news.mine[CuratorOctoFull.Length(news.mine) + 1] = { cid = cid, n = n, shown = true, price = m.pc[n] or l.p, ends = t + (tonumber(l.d) or 3) * 86400, id = 90000 + n, order = false }
		end
	end
	for n, o in pairs(m.od) do
		if not Mine(n, true) and not m.wd[n] then
			news.mine[CuratorOctoFull.Length(news.mine) + 1] = { cid = cid, n = n, shown = true, price = o.p, ends = t + (tonumber(o.d) or 3) * 86400, id = 90000 + n, order = true }
		end
	end
	local msgs = {}
	for i, body in ipairs(out) do
		local kind, rest = CuratorOctoFull.Match(body, "^(%S+)%s*(.*)$")
		local args = {}
		for a in CuratorOctoFull.Gmatch(rest, "%S+") do
			args[CuratorOctoFull.Length(args) + 1] = a
		end
		msgs[i] = { seq = m.seq + i, kind = kind, args = args }
	end
	news.msgs[cid] = msgs
	news.t = math.max(news.t, t)
	MK:Apply()
	news.msgs[cid] = {}
	if now then
		ns.Print(TT("(Test: the website answered.)"))
	end
	self:Paint()
	if self.sheet and self.sheet:IsShown() then
		self:PaintSheet()
	end
end

-- The test begun, or ended (again).
function MUI:Test()
	local AD = ns.Admin
	if not (AD and AD.Lend and ns.db and ns.Reroll and ns.Reroll.Copy) then
		return
	end
	if self.testing then
		self.testing = nil
		if self.ticker then
			self.ticker:Cancel()
			self.ticker = nil
		end
		MK.test = nil
		MK.at = (_G.AuctionFrame and _G.AuctionFrame:IsShown()) or false
		MK:Forget()
		AD:Restore()
		if self.win then
			self.win:Hide()
		end
		if self.sheet then
			self.sheet:Hide()
		end
		ns.Print(TT("(Test over: your own collection is back.)"))
		return
	end
	if AD.Lent and AD:Lent() then
		ns.Print(TT("(Another test runs already: end it first.)"))
		return
	end
	local copy = ns.Reroll.Copy(ns.db)
	copy.test = true
	if not AD:Lend(copy) then
		return
	end
	self.testing = true
	MK.test = { news = self:TestNews() }
	MK.at = true
	MK:Forget()
	if CuratorOctoFull.Timer and CuratorOctoFull.Timer.NewTicker then
		self.ticker = CuratorOctoFull.Timer.NewTicker(10, function()
			MUI:TestJudge()
		end)
	end
	ns.Print(TT("(Test: the Exchange on a copy of your collection, nothing is kept. Its news are made up; the website is played here: Send now answers at once, buyers and sellers come by themselves. /curator test bourse again: back to your collection.)"))
	if not (self:Hook() and _G.AuctionFrame and _G.AuctionFrame:IsShown()) then
		local w = self:Window()
		w:ClearAllPoints()
		w:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
		self:ShowWindow()
	end
	self:Page("buy")
end

-------------------------------------------------------------------------------
-- What the news of the Bourse brought, at the login: an alert, a line in the chat each
-------------------------------------------------------------------------------
function MUI:Said(said)
	if type(said) ~= "table" or CuratorOctoFull.Length(said) == 0 then
		return
	end
	local Push = function(item)
		if ns.Toast and ns.Toast.Push then
			ns.Toast:Push(item)
		end
	end
	local sold, soldCards, rubies, back = 0, 0, 0, 0
	for _, h in ipairs(said) do
		local _, h = _, h; local it, ask = EventThing(h)
		local name = (it and MUI.Name(it)) or (ask and MUI.AskText(ask)) or "?"
		local what, money = MUI.Event(h)
		ns.Print(string.format(L["Steamwheedle Exchange: %s, %s"], name, what) .. (money ~= "" and ("  " .. money) or ""))
		if h.k == "sold" then
			sold = sold + 1
			soldCards = soldCards + ((it and it.k == "c") and 1 or 0)
			rubies = rubies + (tonumber(h.p) or 0)
		elseif h.k == "bought" and it then
			-- (what comes: as a card found)
			local card = MUI.Card(it)
			local finish = card and FIN[it.f] or nil
			local line = (card and ns.Toast and ns.Toast.Line) and ns.Toast.Line(card, finish, it.pt) or table.concat(MUI.Badges(it), "  ·  ")
			Push({ title = L["Delivered by the mail of the Cartel"], name = MUI.Name(it), color = MUI.Color(it), line = line,
				card = card, finish = finish, pt = it.pt, tex = (not card) and MUI.IconSpec(it) or nil,
				sound = (card and ns.SND.reveal[card.rarity]) or ns.SND.cardFlip,
				onClick = function()
					MUI.page = "bought"
				end })
		elseif h.k == "back" or h.k == "refused" or h.k == "refund" or h.k == "unfilled" then
			back = back + 1
		end
	end
	if sold > 0 then
		local name
		if soldCards == sold then
			name = sold == 1 and string.format(L["You sold a card: +%s"], Rubies(rubies, 12)) or string.format(L["You sold %d cards: +%s"], sold, Rubies(rubies, 12))
		else
			name = sold == 1 and string.format(L["You sold a thing: +%s"], Rubies(rubies, 12)) or string.format(L["You sold %d things: +%s"], sold, Rubies(rubies, 12))
		end
		Push({ title = L["Steamwheedle Exchange"], name = name, color = GOLD, line = L["The share of the Cartel taken, your fees given back."],
			tex = { "Interface\\Icons\\INV_Misc_Coin_17" }, sound = ns.SND.coins })
	end
	if back > 0 then
		Push({ title = L["Steamwheedle Exchange"], name = back == 1 and L["A thing came back"] or string.format(L["%d things came back"], back),
			color = WHITE, line = L["My sales, My purchases: what happened."], tex = { "Interface\\Icons\\INV_Letter_15" }, sound = ns.SND.close })
	end
end

ns.On("MARKET_NEWS", function(said)
	MUI:Said(said)
end)

-- (the section of the Exchange of the social page of the album, shown: it follows)
ns.On("MARKET_CHANGED", function()
	local A = ns.Album
	if A and A.frame and A.frame:IsShown() and A.mode == "guild" and A.socSec == "market" and not A.member then
		A:Refresh()
	end
end)
