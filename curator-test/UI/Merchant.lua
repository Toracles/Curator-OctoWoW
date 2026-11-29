-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19: « Pour le maitre des voleur, j'aimerai que ça soit soit genre "Voir mes
-- marchandises (Curator)" Puis on voit comme pour un vrai vendeur ») The goods of those who sell, in a window of a
-- merchant of the game, drawn as the game draws its own (Blizzard_UIPanels_Game, MerchantFrame.xml): a portrait and a
-- name at its top; the goods ten to a page in two columns, each its icon in its slot, its name, its price written as the
-- game writes its coins (grey when the purse is too light); the pages when there are more than ten; at its foot a word of
-- what the player has, and his purse. A click on a good: the question of the game, in a window of its own, bought on its
-- yes. It closes as a merchant of the game does: its button, Escape, the player walking away, another NPC talked to.
-- * A master of the rogues (Cases.lua: CS:MasterSells; UI/Gossip.lua: the role of the NPC talked to): one line of
--   Curator under his options, « See my goods (Curator) »; a click, and his window of dialogue gives way to this one.
-- * (his words of the same morning: « je veux la même avec l'autre marchand des vendeur générale et vendeur fourniture
--   d'artisanat! celui qui vend des carte et des display! ») The reseller, at those vendors (Reseller.lua): his tab on the
--   right of the window of the merchant of the game opens this one beside it; his cards of the day for rubies, the
--   displays of his shop for diamonds (Diamonds.lua; and his cases, when he has some); at its foot, as the tabs of the
--   merchant of the game, the copies he buys back and, for a Smuggler, what is under his counter (UI/Reseller.lua).
-- The goods of each one who sells: M.SELLERS (their list, the word at their foot); each kind of good, M.KINDS (its icon,
-- what it is, whether it can be bought, its purchase, the question, what is said once it is bought).
-------------------------------------------------------------------------------
local M = {}
ns.Merchant = M

M.PER_PAGE = 10
-- (yards: the player that far from where he stood when it opened, it closes, as a merchant of the game)
M.AWAY = 8
-- (the sounds of the game: its windows, IG_CHARACTER_INFO_OPEN and _CLOSE; its questions, IG_MAINMENU_OPEN and _CLOSE)
M.SND_OPEN, M.SND_CLOSE = { 839 }, { 840 }
M.SND_ASK, M.SND_ASKED = { 850 }, { 851 }
M.VENDOR_ICON = "Interface\\GossipFrame\\VendorGossipIcon"
-- (a card with no picture of its own: the cards of a deck)
M.CARD_ICON = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01"

-- (the window of the merchant of the game: its size, its goods; the size of a good, the room between them)
local W, H = 336, 444
local GOOD_W, GOOD_H, GOOD_X, GOOD_Y = 153, 44, 12, 8

-- (why a good cannot be bought, as the game says it, in red at the top of the screen)
local WHY = {
	diamonds = "Not enough diamonds.",
	rubies = "Not enough rubies.",
	sold = "Bought already: he has others tomorrow.",
	card = "He no longer has this card.",
	week = "His cases of the week are bought: more after the weekly reset (Wednesday, 5:00 in Paris).",
	locked = "Album locked: win one of its boosters by playing first.",
	event = "Only while its event lasts.",
	album = "No display of this album.",
	-- (1.15.1: a pallet of the cases, Pallets.lua)
	pallet = "No pallet of this edition.",
	here = "At the reseller only.",
	closed = "Curator is closed: nothing can be bought.",
	-- (1.15.1: a potion of experience, Gifts.lua: ns.Potions)
	level = "Your collector level is too low.",
	max = "You can't carry any more of those items.",
	-- (1.15.2: a booster to choose, Rubies.lua: RB:CanBuyPack)
	packWeek = "Your boosters of the week are bought: more after the weekly reset (Wednesday, 5:00 in Paris).",
	packAlbum = "No album can get one yet: it waits for the first boosters of its kind (a dungeon or a raid: once you have been there).",
}
M.WHY = WHY

local function Crate(case)
	return ns.Crates and ns.Crates[case]
end

local function CaseIcon(case)
	local CD = ns.CaseDetail
	return (CD and CD.IconOf and CD.IconOf({ case = case })) or "Interface\\Icons\\INV_Crate_03"
end

local function CaseTitle(case)
	local def = Crate(case)
	return L[(def and def.title) or "Test case"]
end

-- The coin of a price: "diamond" (Diamonds.lua) or "ruby" (Rubies.lua).
function M.Coin(coin)
	if coin == "ruby" then
		return ns.Rubies.ICON
	end
	return ns.Diamonds.ICON
end

-- A price as the game writes its coins (its money frames): the count followed by its coin; size: of the coin. (1.15.1:
-- rubies as the game writes its gold, its silver and its copper, the gold rubies, the silver ones, the red ones,
-- Rubies.lua: RB.Text.)
local function Coin(n, size, icon)
	return ns.Num(n) .. string.format(("|T%s:%d:%d:2:0:64:64:2:62:2:62|t"), icon, size, size)
end
function M.Coins(n, size, coin)
	size = size or 13
	n = math.max(0, math.floor(tonumber(n) or 0))
	-- (1.15.2: the rubies of before again, the whole count followed by its ruby, as the game writes a price)
	return Coin(n, size, M.Coin(coin))
end

-- (1.15.1) The purse, as the game writes its money: the diamonds, then the rubies as the bags show them. (18 h 33: the
-- diamonds kept for a later version, Core.lua: ns.DIAMONDS; the rubies alone.)
function M.Purse(size)
	size = size or 13
	local RB, DM = ns.Rubies, ns.Diamonds
	-- (1.15.2: the whole count of the rubies followed by its ruby, as the game writes its money)
	local rubies = Coin(RB:Balance(), size, RB.ICON)
	if not (DM and DM.ON) then
		return rubies
	end
	return Coin(DM:Balance(), size, DM.ICON) .. "  " .. rubies
end

-- Whether the purse holds so much of a coin.
function M.Has(coin, n)
	if coin == "ruby" then
		return ns.Rubies ~= nil and ns.Rubies:Has(n)
	end
	return ns.Diamonds ~= nil and ns.Diamonds:Has(n)
end

-- Whether the tooltip of the game is over this frame now.
local function Over(frame)
	return GameTooltip:IsShown() and GameTooltip:GetOwner() == frame
end

-- Where the player stands (nil: the game does not say, in an instance).
local function Here()
	if not UnitPosition then
		return nil
	end
	local ok, y, x, _, inst = pcall(UnitPosition, "player")
	if ok and type(x) == "number" and type(y) == "number" then
		return { x = x, y = y, inst = inst }
	end
	return nil
end

local function Say(msg)
	local ef = rawget(_G, "UIErrorsFrame")
	if ef and ef.AddMessage then
		ef:AddMessage(msg, 1, 0.1, 0.1, 1)
	else
		ns.Print(msg)
	end
end
M.Say = Say

-------------------------------------------------------------------------------
-- The kinds of goods
-------------------------------------------------------------------------------
-- A good: { kind, price, coin, name, color = { r, g, b } its name, out = sold already, and what its kind reads: case,
-- card and i (its place among the cards of the day) and finish, series }.
M.KINDS = {}

-- (the icon of a card: its portrait as the studio took it, else its own picture, else the cards of a deck)
local function CardIcon(t, card)
	local por = card and card.display and ns.Portraits and ns.Portraits[card.display]
	if por then
		t:SetTexture(ns.MEDIA .. "Portraits\\" .. card.display, "CLAMP", "CLAMP")
		-- (its top, square: the face)
		local l, r, top, b = por[1], por[2], por[3], por[4]
		local w, h = r - l, b - top
		if h > w then
			t:SetTexCoord(l, r, top, top + w)
		else
			local c = (l + r) / 2
			t:SetTexCoord(c - h / 2, c + h / 2, top, b)
		end
		return
	end
	if card and card.art and card.art.file then
		t:SetTexture(card.art.file)
		t:SetTexCoord(unpack(card.art.coords or { 0, 1, 0, 1 }))
		return
	end
	t:SetTexture(M.CARD_ICON)
	t:SetTexCoord(0, 1, 0, 1)
end

-- A case of a master of a class (Cases.lua).
M.KINDS.case = {
	icon = function(b, x)
		b.icon:SetTexture(CaseIcon(x.case))
	end,
	tip = function(owner, x)
		local CS = ns.Cases
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
		GameTooltip:SetText(CaseTitle(x.case), 1, 0.82, 0)
		if M.role == "rogue" then
			GameTooltip:AddLine(L["A case of a master of the rogues"], 0.7, 0.7, 0.7)
		end
		GameTooltip:AddLine(string.format(L["Opened with a key of its edition: %s."], ns.Rubies.Text(CS:KeyPrice(x.case), 12)), 1, 1, 1, true)
		GameTooltip:AddLine(string.format(L["Cases to open: %d  ·  Keys: %d"], CS:Count(x.case), CS:Keys(x.case)), 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end,
	can = function(x)
		return ns.Cases:CanBuyMaster(M.role, x.case)
	end,
	buy = function(x)
		local ok, why = ns.Cases:BuyMaster(M.role, x.case)
		if not ok then
			return false, why
		end
		ns.Play(ns.SND.coins)
		ns.Play(ns.SND.claim)
		ns.Print(L["A %s, for %s."], CaseTitle(x.case), M.Coins(x.price, 12, x.coin))
		return true
	end,
	ask = function(x)
		return string.format(L["Buy a %s for %s?"], CaseTitle(x.case), M.Coins(x.price, 14, x.coin))
	end,
}

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 21 h 14: « Ca serait bien aussi de voir un petit aperçu de la carte ! (et voir son
-- usure et tout) ») A card of the day beside its tooltip, as its copy will come (Reseller.lua: RV:StockCopy): its finish,
-- its pattern, its wear, never a word of its grade (the expert alone tells it); a click with Ctrl, looked at closely
-- (UI/Inspect.lua: the viewer, the wheel to bring it closer).
-------------------------------------------------------------------------------
M.PREVIEW_SIZE = "big"

-- What the card of a good shows: its copy as it will come.
function M:CardOpts(x)
	local RV, W, CP = ns.Reseller, ns.Wear, ns.Copies
	local opts = { owned = true, finish = x.finish }
	local plan = RV and RV.StockCopy and x.i and RV:StockCopy(x.i) or nil
	if plan then
		opts.wear = W and W.Of and W.Of(plan) or nil
		opts.pattern = CP and CP.Pattern and CP.Pattern(plan) or nil
	end
	return opts
end

function M:CardPreview(x, tooltip)
	tooltip = tooltip or GameTooltip
	local S = ns.Skin
	local v = self.preview
	if not v then
		local size = ns.CARD_SIZES[self.PREVIEW_SIZE] or { 180, 252 }
		v = CreateFrame("Frame", nil, UIParent, CuratorOctoFull.BackdropTemplate())
		CuratorOctoFull.SetSize(v, size[1] + 22, size[2] + 36)
		v:SetFrameStrata("TOOLTIP")
		if v.SetBackdrop then
			v:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
			v:SetBackdropColor(0.03, 0.03, 0.05, 0.94)
			v:SetBackdropBorderColor(0.8, 0.8, 0.85, 1)
		end
		v.card = ns.NewCard(v, self.PREVIEW_SIZE)
		v.card:SetPoint("TOP", v, "TOP", 0, -11)
		v.word = S.Text(v, "GameFontDisableSmall")
		v.word:SetPoint("BOTTOM", v, "BOTTOM", 0, 8)
		v.word:SetText(L["Ctrl-click: look at it closely"])
		v:Hide()
		self.preview = v
		-- (gone with the tooltip)
		if CuratorOctoFull.HookScript then
			CuratorOctoFull.HookScript(tooltip, "OnHide", function()
				if M.preview then
					M.preview:Hide()
				end
			end)
		end
	end
	v.card:SetCard(x.card, self:CardOpts(x))
	if v.card.ShowSide then
		v.card:ShowSide("front")
	end
	v.good = x
	-- (beside the tooltip, on its right; never out of the screen)
	v:ClearAllPoints()
	v:SetPoint("TOPLEFT", tooltip, "TOPRIGHT", 2, 0)
	if v.SetClampedToScreen then
		CuratorOctoFull.SetClampedToScreen(v, true)
	end
	v:Show()
	return v
end

function M:HidePreview()
	if self.preview then
		self.preview:Hide()
	end
end

-- A card of the day of the reseller (Reseller.lua: RV:Stock, its place i).
M.KINDS.card = {
	icon = function(b, x)
		CardIcon(b.icon, x.card)
	end,
	tip = function(owner, x)
		local C = ns.Collection
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
		if ns.Links and ns.Links.AddLines then
			ns.Links:AddLines(GameTooltip, x.card)
		else
			GameTooltip:AddLine(C:Name(x.card), 1, 1, 1)
		end
		if x.finish == "shiny" or x.finish == "holo" then
			local c = (x.finish == "holo") and { 1, 0.62, 1 } or { 0.55, 0.8, 1 }
			GameTooltip:AddLine(C:FinishName(x.card, x.finish), c[1], c[2], c[3])
		end
		local e = C:Entry(x.card)
		local have = e and e.n or 0
		if not x.out then
			if have > 0 then
				GameTooltip:AddLine(string.format(L["You have %d"], have), 0.75, 0.75, 0.78)
			else
				GameTooltip:AddLine(L["New!"], 0.45, 1, 0.45)
			end
		end
		local ok, why = M.KINDS.card.can(x)
		if not ok and WHY[why] then
			GameTooltip:AddLine(L[WHY[why]], 1, 0.45, 0.4, true)
		end
		GameTooltip:Show()
		-- (1.15.1: the card beside it, as its copy will come)
		M:CardPreview(x, GameTooltip)
	end,
	can = function(x)
		return ns.Reseller:CanBuy(x.i)
	end,
	-- (1.15.1: a click with Ctrl, the card looked at closely, as it will come)
	look = function(x)
		local V = ns.Viewer
		if V and V.Open then
			GameTooltip:Hide()
			V:Open({ card = x.card, opts = M:CardOpts(x) })
		end
	end,
	buy = function(x)
		local C = ns.Collection
		local done, card, price, finish = ns.Reseller:Buy(x.i)
		if not done then
			return false, card
		end
		ns.Play(ns.SND.coins)
		ns.Play((finish and ns.SND.shiny) or ns.SND.reveal[card.rarity] or ns.SND.shiny)
		local fin = (finish == "shiny" or finish == "holo") and C:FinishName(card, finish) or nil
		ns.Print(L["From the reseller: %s, for %s."], fin and (C:Name(card) .. " (" .. fin .. ")") or C:Name(card), ns.Rubies.Text(price or 0))
		return true
	end,
	ask = function(x)
		return string.format(L["Buy %s for %s?"], x.name, M.Coins(x.price, 14, x.coin))
	end,
}

-- A display of his shop (Displays.lua: D:ForSale; UI/Displays.lua: DU:SaleList).
M.KINDS.display = {
	icon = function(b, x)
		-- (its booster, standing in the slot: its top and its bottom)
		b.icon:SetTexture(nil)
		local pack = ns.MEDIA .. (x.series.pack or "PackElwynn")
		b.packTop:SetTexture(pack .. "Top")
		b.packBottom:SetTexture(pack .. "Bottom")
		b.packTop:Show()
		b.packBottom:Show()
	end,
	tip = function(owner, x)
		local DU = ns.DisplaysUI
		if DU and DU.SaleTooltip then
			DU:SaleTooltip(owner, x.series)
		end
	end,
	can = function(x)
		return ns.Displays:CanBuy(x.series)
	end,
	buy = function(x)
		local done, price = ns.Displays:Buy(x.series)
		if not done then
			return false, price
		end
		ns.Play(ns.SND.coins)
		ns.Play(ns.SND.claim)
		ns.Print(L["From the reseller: a display of %s, for %s. Open it in the inventory."], x.name, M.Coins(price or 0, 12, x.coin))
		return true
	end,
	ask = function(x)
		return string.format(L["Buy a display of %s for %s?"], x.name, M.Coins(x.price, 14, x.coin))
	end,
}

-- (1.15.1, his words of November 19, 19 h 09: « n'oublie pas d'ajouter le display du voile d'hiver! ») A pallet of the cases
-- of an edition, while its event lasts (Pallets.lua: PL:ForSale): its picture in its slot; over its tooltip, the pallet
-- in 3D turning (UI/Pallet.lua: PU:Preview); a click with Ctrl, looked at closely (PU:Inspect), as the game shows an item.
M.KINDS.pallet = {
	icon = function(b, x)
		b.icon:SetTexture(ns.MEDIA .. "PalletIcon")
		b.icon:SetTexCoord(0.04, 0.96, 0.04, 0.96)
	end,
	tip = function(owner, x)
		local PL, CS, RB = ns.Pallets, ns.Cases, ns.Rubies
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
		GameTooltip:SetText(PL:Name(x.ed), 1, 0.82, 0)
		local coll = CS and CS.COLLECTION and CS.COLLECTION[x.ed]
		if coll then
			GameTooltip:AddLine(L[coll], 0.6, 0.85, 1)
		end
		GameTooltip:AddLine(L["Limited edition: while its event lasts"], 1, 0.64, 0.32)
		GameTooltip:AddLine(L["16 cases of the Winter Veil on a pallet, tied with its ribbon. Unpack it in the inventory: its cases go among your cases to open."], 1, 1, 1, true)
		if CS then
			GameTooltip:AddLine(string.format(L["Opened with a key of its edition: %s."], RB.Text(CS:KeyPrice(x.ed), 12)), 0.85, 0.85, 0.85, true)
			GameTooltip:AddLine(string.format(L["Pallets to unpack: %d  ·  Cases to open: %d"], PL:Count(x.ed), CS:Count(x.ed)), 0.8, 0.8, 0.8)
		end
		local ok, why = PL:CanBuy(x.ed)
		if not ok and WHY[why] then
			GameTooltip:AddLine(L[WHY[why]], 1, 0.45, 0.4, true)
		end
		GameTooltip:Show()
		if ns.PalletUI then
			ns.PalletUI:Preview(x.ed, GameTooltip)
		end
	end,
	can = function(x)
		return ns.Pallets:CanBuy(x.ed)
	end,
	buy = function(x)
		local PL = ns.Pallets
		local done, price = PL:Buy(x.ed)
		if not done then
			return false, price
		end
		ns.Play(ns.SND.coins)
		ns.Play(ns.SND.claim)
		ns.Print(L["From the reseller: a %s, for %s. Unpack it in the inventory."], PL:Name(x.ed), M.Coins(price or 0, 12, x.coin))
		return true
	end,
	ask = function(x)
		return string.format(L["Buy the %s for %s?"], ns.Pallets:Name(x.ed), M.Coins(x.price, 14, x.coin))
	end,
	look = function(x)
		if ns.PalletUI then
			GameTooltip:Hide()
			ns.PalletUI:Inspect(x.ed, true)
		end
	end,
}

-- A case of his (Reseller.lua: RV:Cases).
M.KINDS.crate = {
	icon = function(b, x)
		b.icon:SetTexture(CaseIcon(x.case))
	end,
	tip = function(owner, x)
		local DU = ns.DisplaysUI
		if DU and DU.SaleCaseTooltip then
			DU:SaleCaseTooltip(owner, x.case)
		end
	end,
	can = function(x)
		return ns.Reseller:CanBuyCase(x.case)
	end,
	buy = function(x)
		local CS = ns.Cases
		local done, price = ns.Reseller:BuyCase(x.case)
		if not done then
			return false, price
		end
		ns.Play(ns.SND.coins)
		ns.Play(ns.SND.claim)
		ns.Print(L["From the reseller: %s, for %s."], CaseTitle(x.case), ns.Rubies.Text(price or 0))
		if CS then
			ns.Print(string.format(L["Cases to open: %d  ·  Keys: %d"], CS:Count(x.case), CS:Keys(x.case)))
		end
		return true
	end,
	ask = function(x)
		return string.format(L["Buy a %s for %s?"], CaseTitle(x.case), M.Coins(x.price, 14, x.coin))
	end,
}

-- (1.15.1, his words of November 20, 1 h 54: « je veux que le maitre des alchimistes vendent des potions ») A potion of
-- experience (Gifts.lua: ns.Potions) as the game shows an item: its name in the colour of its quality, the level it needs
-- (red while it is not reached), what it does once used, in green; one at a time; how many the collector has, the one
-- under way. anchor: of the tooltip (ANCHOR_RIGHT); more: what to add under it (the inventory: how it is drunk).
function M.PotionTip(owner, kind, anchor, more)
	local PO, G = ns.Potions, ns.Gifts
	local d = PO and PO:Def(kind)
	if not (d and G) then
		return
	end
	GameTooltip:SetOwner(owner, anchor or "ANCHOR_RIGHT")
	local c = PO:Color(d)
	GameTooltip:SetText(L[d.name], c[1], c[2], c[3])
	if PO:LevelOk(d) then
		GameTooltip:AddLine(string.format(L["Requires collector level %d"], d.level), 1, 1, 1)
	else
		GameTooltip:AddLine(string.format(L["Requires collector level %d"], d.level), 1, 0.13, 0.13)
	end
	local use = rawget(_G, "ITEM_SPELL_TRIGGER_ONUSE")
	use = (type(use) == "string" and use ~= "") and use or L["Use:"]
	GameTooltip:AddLine(use .. " " .. G:BoostLine("xp", d.p, d.sec), 0.12, 1, 0, true)
	GameTooltip:AddLine(L["One potion at a time: the same one again starts its time over, a stronger one takes the place of a weaker one."], 0.75, 0.75, 0.78, true)
	local bo, cur = PO:Active()
	if cur then
		GameTooltip:AddLine(string.format(L["Under way: %s, %s left."], L[cur.name], G.PlayTime(bo.left)), 1, 0.82, 0.25, true)
	end
	GameTooltip:AddLine(string.format(L["In your inventory: %d"], PO:Count(kind)), 0.75, 0.75, 0.78)
	if more then
		more()
	end
	GameTooltip:Show()
end

M.KINDS.potion = {
	icon = function(b, x)
		local d = ns.Potions:Def(x.po)
		b.icon:SetTexture(d and d.icon or "Interface\\Icons\\INV_Potion_43")
	end,
	tip = function(owner, x)
		M.PotionTip(owner, x.po)
	end,
	can = function(x)
		return ns.Potions:CanBuy(x.po)
	end,
	buy = function(x)
		local PO = ns.Potions
		local ok, why = PO:Buy(x.po)
		if not ok then
			return false, why
		end
		local d = PO:Def(x.po)
		ns.Play(ns.SND.coins)
		ns.Print(L["Bought: %s, for %s."], L[d.name], M.Coins(x.price, 12, x.coin))
		return true
	end,
	ask = function(x)
		local d = ns.Potions:Def(x.po)
		return string.format(L["Buy: %s, for %s?"], L[d.name], M.Coins(x.price, 14, x.coin))
	end,
}

-- (1.15.2, his words of November 20, 21 h 50: « Il faut que le revendeur vendent des boosters aussi ») A booster to choose
-- of a kind, at the reseller (Rubies.lua: RB:BuyPack, RB.PACK_WEEK a week): it waits with the rewards to choose, put in
-- the album wanted. The words of the counter of the rubies (UI/Rubies.lua).
local PACK_NAME = { zone = "A booster of a zone", dungeon = "A booster of a dungeon", raid = "A booster of a raid" }
local function PackWhy(why)
	return (why == "week" and "packWeek") or (why == "album" and "packAlbum") or why
end
M.KINDS.booster = {
	icon = function(b, x)
		local Hud = ns.Hud
		b.icon:SetTexture(Hud and Hud.PackIcon and Hud.PackIcon(x.pack) or "Interface\\Icons\\INV_Misc_Bag_10")
		b.icon:SetTexCoord(0, 1, 0, 1)
	end,
	tip = function(owner, x)
		local RB = ns.Rubies
		GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
		GameTooltip:SetText(L[PACK_NAME[x.pack]], 1, 0.82, 0)
		GameTooltip:AddLine(M.Coins(RB:PackPrice(x.pack) or x.price, 14, "ruby"), 1, 1, 1)
		GameTooltip:AddLine(string.format(L["This week: %d of %d"], RB:PacksThisWeek(), RB:PackWeek()), 0.85, 0.85, 0.85)
		local ok, why = RB:CanBuyPack(x.pack, "reseller")
		if not ok and why == "reroll" and ns.Reroll then
			GameTooltip:AddLine(ns.Reroll:WhyNot("choice"), 1, 0.45, 0.4, true)
		elseif not ok and WHY[PackWhy(why)] then
			GameTooltip:AddLine(L[WHY[PackWhy(why)]], 1, 0.45, 0.4, true)
		else
			-- (1.15.2, his word of 22 h 41: an album drawn at random, RB:DrawPackAlbum)
			GameTooltip:AddLine(L["A booster of an album of this kind, drawn at random among those you have unlocked."], 0.8, 0.8, 0.8, true)
		end
		GameTooltip:Show()
	end,
	can = function(x)
		local ok, why = ns.Rubies:CanBuyPack(x.pack, "reseller")
		return ok, PackWhy(why)
	end,
	buy = function(x)
		local RB = ns.Rubies
		local ok, price, s = RB:BuyPack(x.pack, "reseller")
		if not ok then
			return false, PackWhy(price)
		end
		ns.Play(ns.SND.coins)
		ns.Play(ns.SND.claim)
		if s then
			ns.Print(L["Bought: %s, for %s: a booster of %s."], L[PACK_NAME[x.pack]], M.Coins(price or 0, 12, "ruby"),
				"|cffffd100" .. ((ns.Collection and ns.Collection.SeriesName and ns.Collection:SeriesName(s)) or s.name or "?") .. "|r")
		else
			ns.Print(L["Bought: %s, for %s. It waits with your boosters to choose."], L[PACK_NAME[x.pack]], M.Coins(price or 0, 12, "ruby"))
		end
		return true
	end,
	ask = function(x)
		return string.format(L["Buy: %s, for %s?"], L[PACK_NAME[x.pack]], M.Coins(ns.Rubies:PackPrice(x.pack) or x.price, 14, "ruby"))
	end,
}

-------------------------------------------------------------------------------
-- Those who sell
-------------------------------------------------------------------------------
M.SELLERS = {}

-- The masters of the rogues: their cases, for diamonds (Cases.lua: CS.MASTERS). At their foot, what the player has of
-- the first case of the page.
M.SELLERS.rogue = {
	goods = function()
		local CS = ns.Cases
		local out = {}
		for _, x in ipairs((CS and CS.MasterSells) and CS:MasterSells("rogue") or {}) do
			out[CuratorOctoFull.Length(out) + 1] = { kind = "case", case = x.case, price = x.price, coin = CS.MasterCoin and CS.MasterCoin() or "diamond", name = CaseTitle(x.case) }
		end
		return out
	end,
	foot = function(first)
		local CS = ns.Cases
		if not (first and first.case and CS) then
			return "", ""
		end
		return string.format(L["Cases to open: %d"], CS:Count(first.case)), string.format(L["Keys: %d"], CS:Keys(first.case))
	end,
}

-- The reseller: his cards of the day for rubies, his cases, the displays of his shop for diamonds. At his foot, when his
-- cards and his displays change.
M.SELLERS.reseller = {
	goods = function()
		local RV, C, D, DU = ns.Reseller, ns.Collection, ns.Displays, ns.DisplaysUI
		local out = {}
		if not (RV and C) then
			return out
		end
		local st = RV:State()
		for i, card in ipairs(RV:Stock()) do
			local finish = RV:StockFinish(i)
			local r = ns.RARITY[card.rarity or 1] or ns.RARITY[1]
			out[CuratorOctoFull.Length(out) + 1] = {
				kind = "card", card = card, i = i, finish = finish, price = RV:Price(card, finish), coin = "ruby",
				name = C:Name(card), color = r.text, out = (st and st.got[i]) and true or false,
			}
		end
		-- (1.15.2: a booster to choose of each kind, Rubies.lua: RB:BuyPack)
		local RB = ns.Rubies
		if RB and RB.PACKS_AT_RESELLER then
			-- (those of the week bought: "Bought", as his cards of the day; a reroll: in red, as an item that cannot be used)
			local full = RB:PacksLeft() <= 0
			local rr = ns.Reroll ~= nil and ns.Reroll:Blocks("choice") or nil
			for _, kind in ipairs({ "zone", "dungeon", "raid" }) do
				local price = RB:PackPrice(kind)
				if price then
					out[CuratorOctoFull.Length(out) + 1] = { kind = "booster", pack = kind, price = price, coin = "ruby", name = L[PACK_NAME[kind]], color = { 0.55, 0.92, 1 },
						out = full or nil, low = rr }
				end
			end
		end
		-- (1.15.1: the pallets of the cases while their event lasts, Pallets.lua)
		local PL = ns.Pallets
		for _, ed in ipairs(PL and PL:ForSale() or {}) do
			out[CuratorOctoFull.Length(out) + 1] = { kind = "pallet", ed = ed, price = PL:Price(ed), coin = "ruby", name = PL:Name(ed), color = { 0.55, 0.92, 1 } }
		end
		for _, s in ipairs((DU and DU.SaleList) and DU:SaleList() or {}) do
			if s.crate then
				out[CuratorOctoFull.Length(out) + 1] = { kind = "crate", case = s.crate, price = RV:CasePrice(s.crate) or 0, coin = "ruby", name = CaseTitle(s.crate) }
			elseif D then
				out[CuratorOctoFull.Length(out) + 1] = { kind = "display", series = s, price = D:Price(s), coin = D.Coin and D.Coin() or "diamond", name = C:SeriesName(s) }
			end
		end
		return out
	end,
	foot = function()
		local I, D = ns.Inns, ns.Displays
		local nextIn = (I and I.NextIn) and I:NextIn() or nil
		local cards = nextIn and string.format(L["Other cards in %s"], ns.Duration(nextIn)) or ""
		local disp = (D and D.ShopLeft) and string.format(L["Other displays in %s"], ns.Duration(D:ShopLeft())) or ""
		return cards, disp
	end,
	tabs = true,
}

-- (1.15.1, his words of November 20, 1 h 54) The masters of the alchemists: their potions of experience (Gifts.lua:
-- ns.Potions), for rubies; one whose level is not reached, in red, as the game shows an item that cannot be used. At
-- their foot, the potions the collector has, and the one under way.
M.SELLERS.alchemist = {
	goods = function()
		local PO = ns.Potions
		local out = {}
		for _, d in ipairs(PO and PO.KINDS or {}) do
			out[CuratorOctoFull.Length(out) + 1] = { kind = "potion", po = d.key, price = d.price, coin = "ruby", name = L[d.name], color = PO:Color(d),
				low = not PO:LevelOk(d) }
		end
		return out
	end,
	foot = function()
		local PO, G = ns.Potions, ns.Gifts
		if not (PO and G) then
			return "", ""
		end
		local n = 0
		for _, x in ipairs(PO:All()) do
			n = n + x.n
		end
		local bo, cur = PO:Active()
		return string.format(L["Potions: %d"], n), cur and string.format(L["Under way: %s"], G.PlayTime(bo.left)) or ""
	end,
}

-------------------------------------------------------------------------------
-- The window
-------------------------------------------------------------------------------
-- A good of the window (its place i), as the game draws one (MerchantItemTemplate): its slot, the frame of its name,
-- its name, its button with its icon, its price.
function M:Good(f, i)
	local S = ns.Skin
	local g = CreateFrame("Frame", nil, f)
	g:SetFrameLevel(f.over)
	CuratorOctoFull.SetSize(g, GOOD_W, GOOD_H)
	local col, row = CuratorOctoFull.Mod((i - 1) , 2), math.floor((i - 1) / 2)
	g:SetPoint("TOPLEFT", f, "TOPLEFT", 11 + col * (GOOD_W + GOOD_X), -69 - row * (GOOD_H + GOOD_Y))
	g.slot = g:CreateTexture(nil, "BACKGROUND")
	g.slot:SetTexture("Interface\\Buttons\\UI-EmptySlot")
	CuratorOctoFull.SetSize(g.slot, 64, 64)
	g.slot:SetPoint("TOPLEFT", -13, 13)
	g.frame = g:CreateTexture(nil, "BACKGROUND", nil, 1)
	g.frame:SetTexture("Interface\\MerchantFrame\\UI-Merchant-LabelSlots")
	CuratorOctoFull.SetSize(g.frame, 128, 78)
	g.frame:SetPoint("LEFT", g.slot, "RIGHT", -9, -18)
	g.name = S.Text(g, "GameFontNormalSmall", "LEFT", "ARTWORK")
	CuratorOctoFull.SetSize(g.name, 100, 30)
	g.name:SetPoint("LEFT", g.slot, "RIGHT", -5, 7)
	if g.name.SetJustifyV then
		g.name:SetJustifyV("MIDDLE")
	end
	if g.name.SetWordWrap then
		CuratorOctoFull.SetWordWrap(g.name, true)
	end
	g.price = S.Text(g, "GameFontHighlightSmall", "LEFT", "ARTWORK")
	g.price:SetPoint("BOTTOMLEFT", g.frame, "BOTTOMLEFT", 2, 31)
	local b = CreateFrame("Button", nil, g)
	CuratorOctoFull.SetSize(b, 37, 37)
	b:SetPoint("TOPLEFT")
	b.icon = b:CreateTexture(nil, "BORDER")
	b.icon:SetAllPoints()
	-- (a display: its booster standing in the slot, its top over its bottom: 256 x 64 and 256 x 512, Media\Pack*)
	b.packBottom = b:CreateTexture(nil, "BORDER", nil, 1)
	CuratorOctoFull.SetSize(b.packBottom, 15, 30)
	b.packBottom:SetPoint("BOTTOM", b, "BOTTOM", 0, 2)
	b.packBottom:Hide()
	b.packTop = b:CreateTexture(nil, "BORDER", nil, 1)
	CuratorOctoFull.SetSize(b.packTop, 15, 4)
	b.packTop:SetPoint("BOTTOM", b.packBottom, "TOP", 0, 0)
	b.packTop:Hide()
	b:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2")
	local nt = b.GetNormalTexture and b:GetNormalTexture()
	if nt then
		nt:ClearAllPoints()
		CuratorOctoFull.SetSize(nt, 64, 64)
		nt:SetPoint("CENTER", 0, -1)
	end
	b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	CuratorOctoFull.SetScript(b, "OnClick", function()
		-- (1.15.1: a click with Ctrl, as the game shows an item: a pallet looked at closely, UI/Pallet.lua)
		local x = g.good
		local kind = x and M.KINDS[x.kind]
		if kind and kind.look and IsControlKeyDown and IsControlKeyDown() then
			kind.look(x)
			return
		end
		M:Ask(g.good)
	end)
	CuratorOctoFull.SetScript(b, "OnEnter", function(self)
		M:Tip(self, g.good)
	end)
	CuratorOctoFull.SetScript(b, "OnLeave", function()
		GameTooltip:Hide()
		if ResetCursor then
			pcall(ResetCursor)
		end
	end)
	g.button = b
	return g
end

-- (a tab at its foot, as the tabs of the merchant of the game: Merchant, Buyback)
function M:Tab(f, i, key)
	local S = ns.Skin
	local t = S.Make("Button", "CuratorMerchantFrameTab" .. i, f, "CharacterFrameTabButtonTemplate")
		or S.Make("Button", "CuratorMerchantFrameTab" .. i, f, "PanelTabButtonTemplate")
	if not t then
		t = S.Button(f, "", 96, 24)
	end
	t.key = key
	t:SetFrameLevel(f.over)
	if i == 1 then
		t:SetPoint("TOPLEFT", f, "BOTTOMLEFT", 11, 2)
	else
		t:SetPoint("LEFT", f.tabs[i - 1], "RIGHT", -16, 0)
	end
	CuratorOctoFull.SetScript(t, "OnClick", function(self)
		M:TabClick(self.key)
	end)
	return t
end

function M:Build()
	if self.frame then
		return self.frame
	end
	local S = ns.Skin
	-- (the window of the merchants of the game, the one of the client: its border, its portrait, its title, its close
	-- button, the inset of its goods)
	local f = S.Make("Frame", "CuratorMerchantFrame", UIParent, "ButtonFrameTemplate")
	if not f then
		f = S.Window("CuratorMerchantFrame", W, H)
	end
	if not f.Inset then
		local inset = S.Inset(f)
		inset:SetPoint("TOPLEFT", 4, -60)
		inset:SetPoint("BOTTOMRIGHT", -6, 26)
		f.Inset = inset
	end
	CuratorOctoFull.SetSize(f, W, H)
	f:SetFrameStrata("HIGH")
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:Hide()
	S.DragBar(f)
	if f.CloseButton then
		CuratorOctoFull.SetScript(f.CloseButton, "OnClick", function()
			f:Hide()
		end)
	end
	tinsert(UISpecialFrames, "CuratorMerchantFrame")
	-- (what it holds over the inset of its goods, whatever the level the client gives that inset)
	f.over = math.max(f:GetFrameLevel(), f.Inset:GetFrameLevel()) + 2
	f.goods = {}
	for i = 1, self.PER_PAGE do
		f.goods[i] = self:Good(f, i)
	end
	-- its pages: the buttons of the game, their words of the game (PREV, NEXT), the page between them
	local function Turn(dir, x)
		local b = CreateFrame("Button", nil, f)
		b:SetFrameLevel(f.over)
		CuratorOctoFull.SetSize(b, 32, 32)
		b:SetPoint("CENTER", f, "BOTTOMLEFT", x, 96)
		local bg = b:CreateTexture(nil, "BACKGROUND")
		bg:SetTexture("Interface\\Buttons\\UI-PageButton-Background")
		CuratorOctoFull.SetSize(bg, 32, 32)
		bg:SetPoint("CENTER", 0, 1)
		local which = dir < 0 and "Prev" or "Next"
		b:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. which .. "Page-Up")
		b:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. which .. "Page-Down")
		b:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. which .. "Page-Disabled")
		b:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
		b.text = S.Text(b, "GameFontNormal", dir < 0 and "LEFT" or "RIGHT", "BACKGROUND")
		if dir < 0 then
			b.text:SetPoint("LEFT", b, "RIGHT", 0, 0)
			b.text:SetText(rawget(_G, "PREV") or "<")
		else
			b.text:SetPoint("RIGHT", b, "LEFT", -3, 0)
			b.text:SetText(rawget(_G, "NEXT") or ">")
		end
		CuratorOctoFull.SetScript(b, "OnClick", function()
			M:Turn(dir)
		end)
		return b
	end
	f.prev, f.next = Turn(-1, 25), Turn(1, 310)
	local foot = CreateFrame("Frame", nil, f)
	foot:SetAllPoints()
	foot:SetFrameLevel(f.over)
	f.foot = foot
	f.page = S.Text(foot, "GameFontNormal", "CENTER", "BORDER")
	f.page:SetWidth(104)
	f.page:SetPoint("BOTTOM", f, "BOTTOM", 0, 86)
	f:EnableMouseWheel(true)
	CuratorOctoFull.SetScript(f, "OnMouseWheel", function(_, delta)
		M:Turn(delta > 0 and -1 or 1)
	end)
	-- its foot: the frame of the game around what the player has, his purse in its box
	local bot = foot:CreateTexture(nil, "OVERLAY")
	bot:SetPoint("BOTTOMLEFT", 1, 26)
	if S.Atlas(bot, "UI-Merchant-BotFrame") then
		CuratorOctoFull.SetSize(bot, 334, 61)
	else
		bot:SetTexture("Interface\\MerchantFrame\\UI-Merchant-BottomBorder")
		CuratorOctoFull.SetSize(bot, 256, 61)
		bot:SetTexCoord(0, 1, 0, 0.4765625)
		local right = foot:CreateTexture(nil, "OVERLAY")
		right:SetTexture("Interface\\MerchantFrame\\UI-Merchant-BottomBorder")
		CuratorOctoFull.SetSize(right, 76, 61)
		right:SetTexCoord(0, 0.296875, 0.4765625, 0.953125)
		right:SetPoint("LEFT", bot, "RIGHT")
	end
	f.cases = S.Text(foot, "GameFontHighlightSmall", "LEFT", "OVERLAY")
	f.cases:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 16, 62)
	f.cases:SetWidth(150)
	f.keys = S.Text(foot, "GameFontHighlightSmall", "LEFT", "OVERLAY")
	f.keys:SetPoint("TOPLEFT", f.cases, "BOTTOMLEFT", 0, -6)
	f.keys:SetWidth(150)
	local purse = S.Inset(f)
	purse:SetFrameLevel(f.over)
	purse:SetPoint("TOPLEFT", f, "BOTTOMRIGHT", -171, 27)
	purse:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -5, 4)
	local edge = S.Make("Frame", nil, f, "ThinGoldEdgeTemplate")
	if not edge then
		edge = CreateFrame("Frame", nil, f, CuratorOctoFull.BackdropTemplate())
		edge:SetBackdrop({
			bgFile = "Interface\\Buttons\\WHITE8X8",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			edgeSize = 8,
			insets = { left = 2, right = 2, top = 2, bottom = 2 },
		})
		edge:SetBackdropColor(0, 0, 0, 0.35)
		edge:SetBackdropBorderColor(0.85, 0.7, 0.3, 0.8)
	end
	edge:SetFrameLevel(f.over + 1)
	edge:SetPoint("TOPRIGHT", f, "BOTTOMRIGHT", -7, 25)
	edge:SetPoint("BOTTOMLEFT", f, "BOTTOMRIGHT", -166, 6)
	-- (the purse: the diamonds and the rubies, as the game writes its gold and its silver)
	f.money = S.Text(edge, "GameFontHighlightSmall", "RIGHT", "OVERLAY")
	f.money:SetPoint("RIGHT", edge, "RIGHT", -6, 0)
	-- (the tabs of the reseller: his goods, the copies he buys back, under his counter)
	f.tabs = {}
	f.tabs[1] = self:Tab(f, 1, "goods")
	f.tabs[2] = self:Tab(f, 2, "buy")
	f.tabs[3] = self:Tab(f, 3, "counter")
	CuratorOctoFull.SetScript(f, "OnShow", function()
		ns.Play(M.SND_OPEN)
	end)
	CuratorOctoFull.SetScript(f, "OnHide", function()
		ns.Play(M.SND_CLOSE)
		if M.dialog then
			M.dialog:Hide()
		end
		for _, g in ipairs(f.goods) do
			if Over(g.button) then
				GameTooltip:Hide()
			end
		end
		if ResetCursor then
			pcall(ResetCursor)
		end
		M.at, M.tick = nil, 0
		-- (the tab of the reseller on the window of the merchant of the game: unchecked)
		local RUI = ns.ResellerUI
		if M.role == "reseller" and RUI and RUI.tabButton and RUI.tabButton.SetChecked then
			RUI.tabButton:SetChecked(false)
		end
	end)
	-- (walked away: it closes, as a merchant of the game)
	CuratorOctoFull.SetScript(f, "OnUpdate", function(_, elapsed)
		M.tick = (M.tick or 0) + (elapsed or 0)
		if M.tick < 0.2 then
			return
		end
		M.tick = 0
		local at, now = M.at, Here()
		if at and now and (now.inst ~= at.inst or (now.x - at.x) ^ 2 + (now.y - at.y) ^ 2 > M.AWAY ^ 2) then
			f:Hide()
		end
	end)
	self.frame = f
	return f
end

-- The window of one who sells: his portrait, his name (role: "rogue", a master of the rogues, UI/Gossip.lua; "reseller",
-- the reseller at a vendor, Reseller.lua; name: his own), his goods. A master: where his window of dialogue was, then his
-- window of dialogue gone, as when a merchant of the game opens his. The reseller: beside the window of the merchant.
function M:Open(role, name)
	local seller = self.SELLERS[role or ""]
	if not (ns.db and seller) then
		return false
	end
	local f = self:Build()
	self.role, self.page = role, 1
	if role == "reseller" then
		name = L["The reseller (Curator)"]
	elseif not name and UnitName then
		local ok, n = pcall(UnitName, "npc")
		name = ok and type(n) == "string" and n or nil
	end
	self.name = name
	if f.SetPortraitToUnit then
		pcall(f.SetPortraitToUnit, f, "npc")
	elseif SetPortraitTexture then
		local t = (f.GetPortrait and f:GetPortrait()) or f.portrait
		if t then
			pcall(SetPortraitTexture, t, "npc")
		end
	end
	if f.SetTitle then
		f:SetTitle(name or "Curator")
	elseif f.TitleText then
		f.TitleText:SetText(name or "Curator")
	end
	f:ClearAllPoints()
	if role == "reseller" then
		local m = rawget(_G, "MerchantFrame")
		if m and m.IsShown and m:IsShown() then
			f:SetPoint("TOPLEFT", m, "TOPRIGHT", 46, 0)
		else
			f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -116)
		end
	elseif role == "alchemist" and M.TrainerShown() then
		-- (1.15.1: a master of the alchemists whose window of a trainer opened at once: his goods beside it, after its tab)
		f:SetPoint("TOPLEFT", rawget(_G, "ClassTrainerFrame"), "TOPRIGHT", 46, 0)
	else
		local g = rawget(_G, "GossipFrame")
		local l, t = g and g.IsShown and g:IsShown() and g:GetLeft(), g and g.IsShown and g:IsShown() and g:GetTop()
		if l and t then
			local k = CuratorOctoFull.GetEffectiveScale(g) / CuratorOctoFull.GetEffectiveScale(UIParent)
			f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l * k, t * k)
		else
			f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 16, -116)
		end
	end
	self:Paint()
	self.at, self.tick = Here(), 0
	f:Show()
	if f.Raise then
		f:Raise()
	end
	if role ~= "reseller" and not (role == "alchemist" and M.TrainerShown()) then
		if C_GossipInfo and C_GossipInfo.CloseGossip then
			pcall(C_GossipInfo.CloseGossip)
		elseif CloseGossip then
			pcall(CloseGossip)
		end
	end
	return true
end

function M:Close()
	if self.frame then
		self.frame:Hide()
	end
end

-- Whether the window of one who sells is open (role: whose; nil, anyone's).
function M:Showing(role)
	local f = self.frame
	return f ~= nil and f:IsShown() and (role == nil or self.role == role)
end

-- (the tab of the reseller on the window of the merchant of the game: his window, or no more)
function M:ToggleReseller()
	if self:Showing("reseller") then
		self:Close()
		return false
	end
	local RV = ns.Reseller
	if not (RV and RV.here) then
		ns.Print(L["The reseller stands at the vendors of general goods and of trade supplies: talk to one of them to see his cards."])
		return false
	end
	local RUI = ns.ResellerUI
	if RUI and RUI.Hide then
		RUI:Hide()
	end
	return self:Open("reseller")
end

-- (the words of a page of the game, « Page 1 de 4 », else Curator's)
local function PageWords(page, pages)
	local fmt = rawget(_G, "MERCHANT_PAGE_NUMBER")
	if type(fmt) == "string" then
		local ok, s = pcall(string.format, fmt, page, pages)
		if ok then
			return s
		end
	end
	return string.format(L["Page %d / %d"], page, pages)
end

-- (the tabs at its foot: the reseller's only; under his counter, for a Smuggler only, UI/Reseller.lua: RUI.Counter)
function M:PaintTabs()
	local f = self.frame
	local on = self.SELLERS[self.role or ""] and self.SELLERS[self.role].tabs
	local RUI = ns.ResellerUI
	local counter = on and RUI ~= nil and RUI.Counter ~= nil and RUI.Counter()
	local words = { rawget(_G, "MERCHANT") or L["His cards"], L["He buys back"], L["Under the counter"] }
	for i, t in ipairs(f.tabs) do
		local shown = on and (i < 3 or counter) and true or false
		CuratorOctoFull.SetShown(t, shown)
		if shown then
			if t.SetText then
				t:SetText(words[i])
			end
			if PanelTemplates_TabResize then
				pcall(PanelTemplates_TabResize, t, 0)
			end
		end
	end
	if on and PanelTemplates_SetNumTabs and PanelTemplates_SetTab then
		pcall(PanelTemplates_SetNumTabs, f, counter and 3 or 2)
		pcall(PanelTemplates_SetTab, f, 1)
	end
end

-- A tab clicked: his goods (here already); the copies he buys back, the inventory as he sees it (UI/Inventory.lua); under
-- his counter, his window of before on that page (UI/Reseller.lua).
function M:TabClick(key)
	local RUI = ns.ResellerUI
	if key == "goods" or not RUI then
		ns.Play(ns.SND.click)
		self:PaintTabs()
		return
	end
	ns.Play(ns.SND.click)
	if key == "buy" then
		if RUI.OpenSelling then
			RUI:OpenSelling()
		end
	elseif key == "counter" and RUI.Open then
		self:Close()
		RUI:Open("counter")
	end
	if self.frame and self.frame:IsShown() then
		self:PaintTabs()
	end
end

-- His goods as they are now: their names, their prices (grey when the purse is too light, a good sold dimmed), the empty
-- places as the game shows them; the pages; at its foot what the player has, his purse.
function M:Paint()
	local f = self.frame
	local seller = self.SELLERS[self.role or ""]
	if not (f and seller and ns.Rubies and ns.Diamonds) then
		return
	end
	local list = seller.goods()
	self.list = list
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(list) / self.PER_PAGE))
	self.page = math.min(math.max(1, self.page or 1), pages)
	for i, g in ipairs(f.goods) do
		local x = list[(self.page - 1) * self.PER_PAGE + i]
		g.good = x
		local b = g.button
		b.packTop:Hide()
		b.packBottom:Hide()
		if x then
			local kind = self.KINDS[x.kind]
			g.name:SetText(x.name or "")
			local c = x.color or { 1, 0.82, 0 }
			g.name:SetTextColor(c[1], c[2], c[3])
			b.icon:SetTexCoord(0, 1, 0, 1)
			kind.icon(b, x)
			CuratorOctoFull.SetDesaturated(b.icon, x.out and true or false)
			b.icon:SetAlpha(x.out and 0.45 or 1)
			-- (1.15.1: a potion whose level is not reached: its icon, the frame of its button, its slot and the frame of its
			-- name in red, as the game paints an item that cannot be used (MerchantFrame_UpdateMerchantInfo: 0.9 for the icon
			-- and its frame, 1 for the slot and the frame of the name))
			local low = x.low and not x.out
			b.icon:SetVertexColor(low and 0.9 or 1, low and 0 or 1, low and 0 or 1)
			local nt = b.GetNormalTexture and b:GetNormalTexture()
			if nt then
				nt:SetVertexColor(low and 0.9 or 1, low and 0 or 1, low and 0 or 1)
			end
			b:Show()
			if x.out then
				g.price:SetText(L["Bought"])
				g.price:SetTextColor(0.5, 0.5, 0.5)
			else
				g.price:SetText(self.Coins(x.price, 13, x.coin))
				local k = self.Has(x.coin, x.price) and 1 or 0.5
				g.price:SetTextColor(k, k, k)
			end
			g.price:Show()
			if low then
				g.frame:SetVertexColor(1, 0, 0)
				g.slot:SetVertexColor(1, 0, 0)
			else
				g.frame:SetVertexColor(0.5, 0.5, 0.5)
				g.slot:SetVertexColor(1, 1, 1)
			end
			if Over(b) then
				self:Tip(b, x)
			end
		else
			g.name:SetText("")
			b:Hide()
			g.price:SetText("")
			g.price:Hide()
			g.frame:SetVertexColor(0.5, 0.5, 0.5)
			g.slot:SetVertexColor(0.4, 0.4, 0.4)
		end
	end
	local many = CuratorOctoFull.Length(list) > self.PER_PAGE
	CuratorOctoFull.SetShown(f.prev, many)
	CuratorOctoFull.SetShown(f.next, many)
	CuratorOctoFull.SetShown(f.page, many)
	if many then
		f.page:SetText(PageWords(self.page, pages))
		CuratorOctoFull.SetEnabled(f.prev, self.page > 1)
		CuratorOctoFull.SetEnabled(f.next, self.page < pages)
	end
	local one, two = seller.foot(list[(self.page - 1) * self.PER_PAGE + 1])
	f.cases:SetText(one or "")
	f.keys:SetText(two or "")
	f.money:SetText(self.Purse(13))
	self:PaintTabs()
end

-- Another page (dir: -1, +1), with the sound of a page of the game.
function M:Turn(dir)
	local f = self.frame
	local list = self.list or {}
	local pages = math.max(1, math.ceil(CuratorOctoFull.Length(list) / self.PER_PAGE))
	local page = math.min(math.max(1, (self.page or 1) + dir), pages)
	if not (f and f:IsShown()) or page == self.page then
		return
	end
	self.page = page
	ns.Play(ns.SND.page)
	self:Paint()
end

-- What a good is, over it (as the game shows what a merchant sells); the cursor of the game for buying, or for what
-- cannot be bought.
function M:Tip(b, x)
	local kind = x and self.KINDS[x.kind]
	if not kind then
		return
	end
	kind.tip(b, x)
	if SetCursor then
		local ok = not x.out and not x.low and self.Has(x.coin, x.price)
		pcall(SetCursor, ok and "BUY_CURSOR" or "BUY_ERROR_CURSOR")
	end
end

-------------------------------------------------------------------------------
-- Buying
-------------------------------------------------------------------------------
-- (why it cannot be bought, as the game says it: in red at the top of the screen)
function M:Refuse(why)
	if why == "shop" then
		-- (he sells it no more: his goods as they are now)
		self:Paint()
		return
	end
	-- (1.15.2: a booster to choose, and this character a reroll: its own words, Reroll.lua)
	if why == "reroll" and ns.Reroll and ns.Reroll.SayNot then
		ns.Play(ns.SND.close)
		ns.Reroll:SayNot("choice")
		return
	end
	ns.Play(ns.SND.close)
	Say(L[WHY[why or ""] or WHY.closed])
end

-- The question of the game before a good is bought, in its window (as the game asks before a purchase): its icon, the
-- good, its price; Buy, Cancel.
function M:Dialog()
	if self.dialog then
		return self.dialog
	end
	local S = ns.Skin
	local d = CreateFrame("Frame", "CuratorMerchantConfirm", UIParent, CuratorOctoFull.BackdropTemplate())
	CuratorOctoFull.SetSize(d, 320, 110)
	d:SetPoint("TOP", UIParent, "TOP", 0, -135)
	d:SetFrameStrata("DIALOG")
	d:SetToplevel(true)
	d:EnableMouse(true)
	d:SetBackdrop({
		bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
		edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
		tile = true, tileSize = 32, edgeSize = 32,
		insets = { left = 11, right = 12, top = 12, bottom = 11 },
	})
	d:Hide()
	d.text = S.Text(d, "GameFontHighlight", "CENTER", "ARTWORK")
	d.text:SetPoint("TOP", d, "TOP", 0, -18)
	d.text:SetWidth(280)
	d.slot = d:CreateTexture(nil, "ARTWORK")
	d.slot:SetTexture("Interface\\Buttons\\UI-EmptySlot")
	CuratorOctoFull.SetSize(d.slot, 56, 56)
	d.icon = d:CreateTexture(nil, "OVERLAY")
	CuratorOctoFull.SetSize(d.icon, 32, 32)
	d.icon:SetPoint("CENTER", d.slot, "CENTER", 0, 0)
	-- (a display: its booster standing, as in its slot)
	d.packBottom = d:CreateTexture(nil, "OVERLAY", nil, 1)
	CuratorOctoFull.SetSize(d.packBottom, 14, 28)
	d.packBottom:SetPoint("BOTTOM", d.slot, "CENTER", 0, -16)
	d.packTop = d:CreateTexture(nil, "OVERLAY", nil, 1)
	CuratorOctoFull.SetSize(d.packTop, 14, 4)
	d.packTop:SetPoint("BOTTOM", d.packBottom, "TOP", 0, 0)
	d.yes = CreateFrame("Button", nil, d, "UIPanelButtonTemplate")
	CuratorOctoFull.SetSize(d.yes, 128, 21)
	d.yes:SetText(L["Buy"])
	d.yes:SetPoint("BOTTOMRIGHT", d, "BOTTOM", -6, 16)
	CuratorOctoFull.SetScript(d.yes, "OnClick", function()
		local x = d.good
		d:Hide()
		M:Buy(x)
	end)
	d.no = CreateFrame("Button", nil, d, "UIPanelButtonTemplate")
	CuratorOctoFull.SetSize(d.no, 128, 21)
	d.no:SetText(L["Cancel"])
	d.no:SetPoint("BOTTOMLEFT", d, "BOTTOM", 6, 16)
	CuratorOctoFull.SetScript(d.no, "OnClick", function()
		d:Hide()
	end)
	CuratorOctoFull.SetScript(d, "OnShow", function()
		ns.Play(M.SND_ASK)
	end)
	CuratorOctoFull.SetScript(d, "OnHide", function()
		if d.good then
			ns.Play(M.SND_ASKED)
		end
		d.good = nil
	end)
	self.dialog = d
	return d
end

-- A click on a good: why it cannot be bought, else the question.
function M:Ask(x)
	local f = self.frame
	local kind = x and self.KINDS[x.kind]
	if not (kind and f and f:IsShown()) then
		return false
	end
	local ok, why = kind.can(x)
	if not ok then
		self:Refuse(why)
		return false
	end
	local d = self:Dialog()
	d.good = x
	d.text:SetText(kind.ask(x))
	-- (its icon, as its slot shows it)
	d.icon:SetTexCoord(0, 1, 0, 1)
	d.packTop:Hide()
	d.packBottom:Hide()
	kind.icon({ icon = d.icon, packTop = d.packTop, packBottom = d.packBottom }, x)
	local th = CuratorOctoFull.GetStringHeight(d.text) or 14
	d.slot:ClearAllPoints()
	d.slot:SetPoint("TOP", d.text, "BOTTOM", 0, 2)
	d:SetHeight(18 + th + 44 + 46)
	d:Show()
	d:Raise()
	return true
end

-- A good bought (its yes): paid, given (its kind says how), the coins of the game, said in the chat; the goods painted
-- again.
function M:Buy(x)
	local f = self.frame
	local kind = x and self.KINDS[x.kind]
	if not (kind and self.role and f and f:IsShown()) then
		return false
	end
	local ok, why = kind.buy(x)
	if not ok then
		self:Refuse(why)
		self:Paint()
		return false
	end
	self:Paint()
	return true
end

-------------------------------------------------------------------------------
-- The line of Curator at the masters who sell, what paints the window again, what closes it
-------------------------------------------------------------------------------
ns.Gossip:Provide("rogue", function(_, name)
	local CS = ns.Cases
	if not (ns.db and CS and CS.MasterSells and ns.Diamonds) or (ns.Beta and ns.Beta:Over()) then
		return {}
	end
	if CuratorOctoFull.Length(CS:MasterSells("rogue")) == 0 then
		return {}
	end
	return {
		{
			text = L["See my goods (Curator)"],
			icon = M.VENDOR_ICON,
			click = function(_, nm)
				M:Open("rogue", nm or name)
			end,
		},
	}
end)

-- (1.15.1, his words of November 20, 1 h 54) The masters of the alchemists: the same line, their potions of experience.
ns.Gossip:Provide("alchemist", function(_, name)
	if not (ns.db and ns.Potions) or (ns.Beta and ns.Beta:Over()) then
		return {}
	end
	return {
		{
			text = L["See my goods (Curator)"],
			icon = M.VENDOR_ICON,
			click = function(_, nm)
				M:Open("alchemist", nm or name)
			end,
		},
	}
end)

-- (1.15.1) Whether the window of a trainer of the game is open.
function M.TrainerShown()
	local t = rawget(_G, "ClassTrainerFrame")
	return t ~= nil and t.IsShown ~= nil and t:IsShown() == true
end

-- (1.15.1) A master of the alchemists whose window of a trainer opens at once, with no window of dialogue: a tab on its
-- right opens his goods beside it, as the tab of the reseller on the window of a merchant (UI/Reseller.lua).
function M:TrainerTab(on)
	local parent = rawget(_G, "ClassTrainerFrame")
	local t = self.trainerTab
	if on and parent and not t then
		t = ns.Skin.SideTab(parent, "Interface\\Icons\\INV_Potion_43", L["See my goods (Curator)"], function()
			if M:Showing("alchemist") then
				M:Close()
			else
				M:Open("alchemist", M.trainerName)
			end
		end)
		self.trainerTab = t
	end
	if not t then
		return
	end
	t:ClearAllPoints()
	if parent and t:GetParent() == parent then
		t:SetPoint("TOPLEFT", parent, "TOPRIGHT", 0, -46)
	end
	CuratorOctoFull.SetShown(t, (on and parent) and true or false)
end

do
	local ev = CreateFrame("Frame")
	for _, e in ipairs({ "TRAINER_SHOW", "TRAINER_CLOSED" }) do
		pcall(ev.RegisterEvent, ev, e)
	end
	CuratorOctoFull.SetScript(ev, "OnEvent", function(_, event)
		if event == "TRAINER_SHOW" then
			local npc = ns.Gossip and ns.Gossip:NpcId()
			local his = ns.db and ns.Potions and ns.ALCHEMY_MASTERS and type(npc) == "number" and ns.ALCHEMY_MASTERS[npc]
				and not (ns.Beta and ns.Beta:Over())
			M.trainerName = nil
			if his and UnitName then
				local ok, n = pcall(UnitName, "npc")
				M.trainerName = ok and type(n) == "string" and n or nil
			end
			M:TrainerTab(his and true or false)
		else
			M:TrainerTab(false)
			if M:Showing("alchemist") and M.TrainerShown() == false and M.trainerName then
				M:Close()
			end
		end
	end)
end

-- (the goods painted again as the purse, the cases, the cards or the displays change)
for _, e in ipairs({ "RUBIES_CHANGED", "DIAMONDS_CHANGED", "CASES_CHANGED", "DISPLAYS_CHANGED", "CHANGED", "TALENTS_CHANGED", "PALLETS_CHANGED",
	"POTIONS_CHANGED", "BOOSTS_CHANGED", "LEVEL_UP" }) do
	local _, e = _, e; ns.On(e, function()
		local f = M.frame
		if f and f:IsShown() then
			M:Paint()
		end
	end)
end

-- (the reseller gone, the window of the merchant of the game closed: his window with it)
ns.On("RESELLER", function(here)
	if not here and M.role == "reseller" then
		M:Close()
	end
end)

-- (another NPC talked to, another window of the game for an NPC: it closes)
do
	local ev = CreateFrame("Frame")
	for _, e in ipairs({ "GOSSIP_SHOW", "MERCHANT_SHOW", "TRAINER_SHOW", "BANKFRAME_OPENED", "TAXIMAP_OPENED",
		"MAIL_SHOW", "AUCTION_HOUSE_SHOW", "PLAYER_DEAD" }) do
		pcall(ev.RegisterEvent, ev, e)
	end
	CuratorOctoFull.SetScript(ev, "OnEvent", function()
		M:Close()
	end)
end
