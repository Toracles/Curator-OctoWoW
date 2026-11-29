-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-- (1.14.0, after its first test) What the draws and the grades use, taken as this file loads: a function of the game
-- put in its place later (a /run, another addon) changes nothing here. The draw of chance of the game (math.random), as
-- the game gives it; already replaced when this file loads (by an addon loaded before Curator): a draw of its own.
local ipairs, pairs, type, tonumber, tostring, pcall = ipairs, pairs, type, tonumber, tostring, pcall
local floor, max, min = math.floor, math.max, math.min
local byte = string.byte
local random
do
	local r = math.random
	if type(r) == "function" and (not issecurevariable or issecurevariable(math, "random")) then
		random = r
	else
		-- (the minimal standard of Park and Miller, exact in the numbers of Lua; seeded from the clock)
		local seed = CuratorOctoFull.Mod(floor(((GetTime and GetTime()) or 0) * 1000 + ((time and time()) or 0)) , 2147483646) + 1
		random = function(a, b)
			seed = CuratorOctoFull.Mod((seed * 16807) , 2147483647)
			local u = seed / 2147483647
			if not a then
				return u
			end
			if not b then
				a, b = 1, a
			end
			return a + floor(u * (b - a + 1))
		end
	end
end
-- (whether the game has an item: its own function, as it was when this file loaded)
local ItemExists
do
	local f = C_Item and C_Item.DoesItemExistByID
	if type(f) == "function" and (not issecurevariable or issecurevariable(C_Item, "DoesItemExistByID")) then
		ItemExists = f
	end
end

-------------------------------------------------------------------------------
-- (1.14.0) The cases, for real: the case of the month (its first edition, the case of the Paladin Collection No. 1:
-- Data/CratePaladin.lua) drops, as the cases of CS2, and opens with a key of its edition.
-- * Where they come from: one chance in a hundred on each creature that gives experience (Rewards.lua: the kills that
--   count, ACTIVITY "kill"), four in a hundred on each quest turned in, the game's (the first time: ACTIVITY "quest")
--   and Curator's (a quest of a board claimed, those claimed at the end of their period, a golden quest turned in). No
--   limit of a day: the key is the brake. A reroll under its level (Reroll.lua) a quarter of the chance, its case in its
--   chest, as everything it earns. (1.15.0, his word of November 12: edition by edition, CS.DROPS; a reroll, the whole
--   chance.)
-- * A key of its edition, bought for CS.KEY_PRICE rubies (none given): one key, one case. (1.15.0: CS.KEY_PRICES, an
--   edition of its own price.)
-- * Opened (UI/Crate.lua, its band and its card): a case and a key go, the card is drawn here, from what this file took
--   for itself as the files loaded (the cards of each case, its ranks and their chances, the weapons of legend, the
--   finishes, the grades: never from the tables of the windows, within reach of another addon), kept at once, and only
--   then shown: the band runs to it. A card of a case is none of the albums: no contract of the albums, no booster takes
--   it (the Bourse and the reseller do: Market.lua, Reseller.lua).
-- * (1.14.0, after its first test) Its cards are cards of the inventory (UI/CaseInventory.lua) and of an album of their
--   own, the collection of their edition (UI/CaseAlbum.lua), never mixed with the cards of the boosters:
--   - appraised at a banker (CS:Appraise): the grade it came with, hidden in its condition (a mint card is a 9 or a 10),
--     told, its marks and its certificate printed, in its case; never drawn again. (1 November, his word) Restored at
--     the enchanters as the copies of the albums are (Restore.lua: its quote, the flaws he mends; w0, wx, wa, hm, rr,
--     aw, dq on its record): appraised, its appraisal is no more when it is left there, its new grade hidden until it
--     is appraised again.
--   - exchanged by contract between them only (CS:Contract): ten cards of a rank for one of the next, up to the covert
--     rank (a priceless card comes out of a case only); its edition one of those of the cards given (as many chances as
--     cards of it), its card among those of its rank; its grade the mean of theirs; its finish drawn as a case draws it.
-- What is kept, under the seal of the save: db.cases = { n = { [case] = to open }, keys = { [case] = keys },
-- won = { { i = its number, c = its case, r = its rank (1 to 5), e = its card (the key of its entry: "s" a spell, "n" a
-- figure, "a" an armour) or w = its weapon (its item, l its line, cl its class, fa its side), f = its finish ("thunder",
-- "titan"), q = its grade (1 to 10) as it is kept, mixed with its number (CS.Grade tells it; appraised: g = its grade, as
-- it is), t = when, h = how it came ("k": a contract; nil: a case), ap = appraised (its marks m, its certificate ce, when
-- at); (1.14.0, his idea) pt its pattern, titanforged (1 to 19683, Patterns.lua: drawn once, kept with it) } ... },
-- next = the number of the next card, opened = { [case] = opened }, got =
-- { [case] = come } }; the counters (ns.Stats: casesGot, casesOpened, caseKeys, caseContracts; appraised, grade10).
-------------------------------------------------------------------------------
local CS = {}
ns.Cases = CS

-- a key of a case, in rubies (an edition whose keys are sold: its own price, CS.KEY_PRICES)
CS.KEY_PRICE = 999
-- (1.15.0, his word of November 12, 16 h 02) The cases that drop, and where from, edition by edition (one in a hundred
-- on a creature, four on a quest, the case of the month alone, before):
-- * kill: the chance of one on each creature that gives experience;
-- * quest: on each quest turned in, the game's (the first time on the character) and Curator's (a quest of a board
--   claimed, those claimed at the end of their period, a golden quest turned in);
-- * week: the cases of each quest of the week of the boards claimed (instead of its chance on a quest);
-- * stamp: those of the stamp of an innkeeper (once a day, Inns.lua); boss: those of each boss of a dungeon defeated
--   (Rewards.lua: a dungeon not too low for the character).
-- (1.15.0, his word of November 12, 21 h 44: « que l'event Voile d'Hiver commence le 1er décembre ? Et que aussi du coup
-- l'event collection du Paladin se termine au même moment ») The cases over time, each era from its moment (the time of
-- the server; CS.SWITCH: December 1, 2026, 5:00 in Paris, the moment the discovery of the Paladins ends and the Winter
-- Veil begins, Discovery.lua: D.WINDOWS, V.WINDOWS): the case of the month (edition: CS.EDITION then), the editions
-- that drop (drops: CS.DROPS), those whose keys are sold and at what price (keys: CS.KEY_PRICES), those the reseller
-- sells (sells: CS.SELLS, { price, week: so many a week at most }, Reseller.lua).
-- * Until then, the Paladin Collection, its discovery under way: « Pour la caisse paladin il faut qu'elle soit dropable
--   (1% de chance sur un mob, 7% de chance en rendant une quête », « L'achat de clé est à 1500 par clé maintenant mais
--   uniquement pour la caisse de paladin » (16 h 02); the Winter Veil: « les caisses de la voile d'hiver et les clé ne
--   sont pas dropable/achetable avant le 1er décembre ».
-- * From then, the Winter Veil: « les weekly quest: 3 caisses. Et Un tampon chez l'aubergiste = 1 caisses. Un boss de
--   donjon tué = Une caisse. Et 5% de chance de drop sur un mob et 10% de chance de drop en rendant une quête »; the
--   Paladin Collection, its event over: « toujours achetable et dropable après le 1er mais y'a plus l'onglet, ni les
--   quetes etc. Mais le prix est plus elevé et les chances sont réduite (2000 Rubis pour une clés) et le revendeur vend
--   une caisse à 10k rubis (max 10 par semaines) »: half its chances.
-- (1.15.1, his words of November 18, 22 h 12) The Winter Veil seen and won before it begins, opened from December 1 only;
-- the Paladin Collection, its discovery over (Discovery.lua: D.WINDOWS):
-- * the Winter Veil: « Possible avant le 1 décembre : voir la caisse, gagner la caisse, voir l'onglet "voile d'hiver" »,
--   « Pas possible avant le 1 décembre : faire les haut fait, faire les quêtes, acheter la clé, acheter des cadeaux et
--   envoyer des cadeaux, ouvrir la caisse », « Prix de la clé : 1500 rubis », « 20% de chance dans une récompenses de
--   niveau, 10% de drop pour chaque quête rendu, 1% de chance lorsqu'on tue un ennemie qui rapporte de l'expérience »;
--   from December 1, its quests and its achievements too (Quests.lua: veilDaily, veilWeekly; Achievements.lua: a case of
--   it each), and (his choice of the same evening) those of November 12 besides: 3 with each quest of the week of
--   Curator, 1 with the stamp of an innkeeper, 1 with each boss of a dungeon;
-- * the Paladin Collection: « prix : 5000 rubis », « 1% de chance dans une récompenses de niveau, 0,5% de drop pour chaque
--   quête rendu, 0,05% de chance lorsqu'on tue un ennemie qui rapporte de l'expérience », « le maitre des voleurs vend les
--   caisses de paladin à 100 000 rubis » (masters: what the masters of a class sell, CS:MasterSells; the reseller sells
--   none of them any more).
-- level: the chance of a case of the edition among the three rewards of a level (Level.lua: LV:NewOffer). CS.OPENS: the
-- moment the cases of an edition open from, kept to open then (CS:CanOpen: "soon", the Master Key of the talents too).
-- (1.16.0, the same words; 1.15.1, his words of November 18, 23 h 59: « Non la caisse d'armes commence directement ! ») The
-- Weapon Case Classic, the case of the month from this version on: « prix: 1750 rubis », « 10% de chance dans une
-- récompenses de niveau, 5% de drop pour chaque quête rendu, 0,5% de chance lorsqu'on tue un ennemie qui rapporte de
-- l'expérience », and its quests and its achievements, those of the tab of its discovery until January 2 (his choice of
-- the same night; Discovery.lua: ns.ArmsDiscovery; a case of it each); the Winter Veil the case of the month in its
-- month, December. (1.15.1, the same words: « le voile d'hiver il s'agit d'une édition limité donc plus possible d'avoir
-- des caisses, mais ils peuvent tout de même ouvrir les caisses s'il en reste. bien mettre "Limited édition" ») The Winter
-- Veil a Limited Edition: from January 2, 2027, 5:00 in Paris, as it ends (Discovery.lua: V.WINDOWS), none of its cases
-- drops any more; its keys still sold, at their price, to open those left (CS.LIMITED: from when).
CS.SWITCH = 1796097600
CS.LIMITED_FROM = 1798862400
CS.ERAS = {
	{
		-- (the case of the month until December 1: the Weapon Case Classic; the Winter Veil drops already, opens then;
		-- 1.15.2: the discovery of the Paladin Collection back until then, Discovery.lua: D.WINDOWS, its cases as they
		-- dropped while it lasted, « 1% de chance sur un mob, 7% de chance en rendant une quête », its key « 1500 par clé »)
		from = 0, edition = "arms1",
		drops = {
			{ case = "arms1", kill = 0.005, quest = 0.05, level = 0.10 },
			{ case = "veil1", kill = 0.01, quest = 0.10, level = 0.20 },
			{ case = "paladin1", kill = 0.01, quest = 0.07, level = 0.01 },
		},
		keys = { arms1 = 1750, paladin1 = 1500 },
		sells = {},
		masters = { rogue = { paladin1 = 20 } },
	},
	{
		-- (December: the Winter Veil the case of the month, and its extras of November 12)
		from = CS.SWITCH, edition = "veil1",
		drops = {
			{ case = "veil1", kill = 0.01, quest = 0.10, level = 0.20, week = 3, stamp = 1, boss = 1 },
			{ case = "arms1", kill = 0.005, quest = 0.05, level = 0.10 },
			{ case = "paladin1", kill = 0.0005, quest = 0.005, level = 0.01 },
		},
		keys = { veil1 = 1500, arms1 = 1750, paladin1 = 5000 },
		sells = {},
		masters = { rogue = { paladin1 = 20 } },
	},
	{
		-- (from January 2: the Winter Veil over, a Limited Edition, none of its cases drops; its keys still sold)
		from = CS.LIMITED_FROM, edition = "arms1",
		drops = {
			{ case = "arms1", kill = 0.005, quest = 0.05, level = 0.10 },
			{ case = "paladin1", kill = 0.0005, quest = 0.005, level = 0.01 },
		},
		keys = { arms1 = 1750, veil1 = 1500, paladin1 = 5000 },
		sells = {},
		masters = { rogue = { paladin1 = 20 } },
	},
}
CS.OPENS = { veil1 = CS.SWITCH }
CS.OPENS_SAY = { veil1 = "The cases of the Winter Veil open on December 1: keep them until then." }
-- (the editions of a Limited Edition: its words on its case, Limited Edition, and from when none of its cases drops)
CS.LIMITED = { veil1 = CS.LIMITED_FROM }
-- (the era of now: CS:Refresh; the newest case, the one the author prepares: his previews of an opening, UI/Crate.lua)
CS.EDITION, CS.DROPS, CS.KEY_PRICES, CS.SELLS = "arms1", CS.ERAS[1].drops, CS.ERAS[1].keys, CS.ERAS[1].sells
CS.MASTERS = CS.ERAS[1].masters
CS.NEWEST = CS.ERAS[CuratorOctoFull.Length(CS.ERAS)].edition
CS.COLLECTION = { paladin1 = "Paladin Collection 2026", veil1 = "Winter Veil Collection 2026",
	arms1 = "Weapon Case Classic Collection" }
-- the ranks (UI/Crate.lua, CR.RANKS): the last one, the priceless cards (the weapons of legend)
CS.TOP = 5

local function Now()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end

local function Closed()
	return ns.Beta ~= nil and ns.Beta:Over()
end

-- (1.15.1) The moment the eras of the cases go by: now (the test of the Winter Veil of the author, Discovery.lua: V.test,
-- in the Winter Veil already; that of the discovery of the Weapon Case Classic, W.test, in its era).
function CS:Moment()
	local V, W = ns.Veil, ns.ArmsDiscovery
	-- (the test of the discovery of the Weapon Case Classic, Discovery.lua: W.test, in its era already)
	if W and W.test then
		return W.Now()
	end
	return (V and V.test) and math.max(V.test.now or 0, self.SWITCH) or Now()
end

-- (1.15.1, his words of November 18) The moment the cases of an edition open from (0: they open), and whether that moment
-- is still to come.
function CS:OpensAt(case)
	return tonumber(self.OPENS and self.OPENS[case or self.EDITION]) or 0
end

function CS:OpensLater(case)
	return self:OpensAt(case) > self:Moment()
end

-- (1.15.1, his words of November 18, 23 h 59: « bien mettre "Limited édition" ») Whether an edition is a Limited Edition
-- (CS.LIMITED), and whether its time is over: none of its cases drops any more, those left still open.
function CS:Limited(case)
	return self.LIMITED ~= nil and self.LIMITED[case or self.EDITION] ~= nil
end

function CS:LimitedOver(case)
	local t = self.LIMITED and self.LIMITED[case or self.EDITION]
	return t ~= nil and self:Moment() >= t
end

-- (1.15.1, his words of November 18: « Les priceless card sont intercaisse ») Whether an edition is out: its cases drop, or
-- did, in an era begun (an edition still to come gives none of its weapons of legend to the others before it).
function CS:Out(case)
	local now = self:Moment()
	for _, e in ipairs(self.ERAS) do
		if now >= e.from then
			for _, d in ipairs(e.drops or {}) do
				if d.case == case then
					return true
				end
			end
		end
	end
	return false
end

-- (1.15.0, his word of November 12, 21 h 44) The era of the cases at a moment (nil: now; the test of the Winter Veil of
-- the author, Discovery.lua: V.test, in the Winter Veil already).
function CS:Era(now)
	now = now or self:Moment()
	local era = self.ERAS[1]
	for _, e in ipairs(self.ERAS) do
		if now >= e.from then
			era = e
		end
	end
	return era
end

-- Its case of the month, its drops, its keys, the cases of the reseller, made those of now (as this file loads, at the
-- login, and now and then: an era that begins while the game runs, its windows told).
function CS:Refresh(now)
	local e = self:Era(now)
	local changed = self.era ~= nil and self.era ~= e
	self.era = e
	self.EDITION, self.DROPS, self.KEY_PRICES, self.SELLS = e.edition, e.drops, e.keys, e.sells or {}
	self.MASTERS = e.masters or {}
	if changed then
		ns.Fire("CASES_CHANGED")
		ns.Fire("CHANGED")
	end
	return e
end
CS:Refresh()

-- Whether the keys of an edition are sold now (its era: before the Winter Veil, none of its keys).
function CS:KeyOnSale(case)
	return self.KEY_PRICES[case or self.EDITION] ~= nil
end

-- (1.15.1) What a key of an edition will cost once its keys are sold (an era to come), else what it costs now.
function CS:KeyPriceLater(case)
	case = case or self.EDITION
	if self:KeyOnSale(case) then
		return self:KeyPrice(case)
	end
	local now = self:Moment()
	-- (1.15.1: as it will be paid, its talents counted, Rubies.lua: RB:Price)
	local RB = ns.Rubies
	for _, e in ipairs(self.ERAS) do
		if e.from > now and e.keys and tonumber(e.keys[case]) then
			local p = floor(tonumber(e.keys[case]))
			return (RB and RB.Price) and RB:Price(p, "key") or p
		end
	end
	return (RB and RB.Price) and RB:Price(self.KEY_PRICE, "key") or self.KEY_PRICE
end

-------------------------------------------------------------------------------
-- (1.14.0, after its first test) The grade a card came with, hidden in its condition until it is appraised
-------------------------------------------------------------------------------
-- the conditions of a card: the lowest grade of each, its word (as the window of the cases shows them, UI/Crate.lua)
CS.CONDITION = { { 9, "Mint" }, { 7, "Excellent" }, { 5, "Good" }, { 3, "Worn" }, { 1, "Poor" } }

-- The word of the condition of a grade; the step of a word (1: Mint ... 5: Poor).
local function WordOf(g)
	g = tonumber(g) or 1
	for _, c in ipairs(CS.CONDITION) do
		if g >= c[1] then
			return c[2]
		end
	end
	return CS.CONDITION[CuratorOctoFull.Length(CS.CONDITION)][2]
end
CS.WordOf = WordOf

function CS.Step(word)
	for i, c in ipairs(CS.CONDITION) do
		if c[2] == word then
			return i
		end
	end
	return CuratorOctoFull.Length(CS.CONDITION)
end

-- (kept in the save mixed with the number of its card, its edition and when it came: never as it is; a number from 0 to
-- 9 of the card)
local SALT = 40961
local function Mix(rec)
	local s = tostring(floor(tonumber(rec.i) or 0)) .. ":" .. tostring(rec.c) .. ":" .. tostring(floor(tonumber(rec.t) or 0))
	local h = SALT
	for k = 1, CuratorOctoFull.Length(s) do
		h = CuratorOctoFull.Mod((h * 33 + byte(s, k)) , 1000003)
	end
	return CuratorOctoFull.Mod(h , 10)
end

-- The grade of a card won (its record, the save's own): appraised, as it is; else from what is kept of it.
local function Grade(rec)
	if rec.ap or rec.q == nil then
		return max(1, min(10, floor(tonumber(rec.g) or 5)))
	end
	return CuratorOctoFull.Mod((floor(tonumber(rec.q) or 0) - Mix(rec)) , 10) + 1
end
CS.Grade = Grade

-- Its grade kept hidden (its number, its edition, when it came: set before).
local function Hide(rec, g)
	rec.q = CuratorOctoFull.Mod((max(1, min(10, floor(tonumber(g) or 5))) - 1 + Mix(rec)) , 10)
	rec.g = nil
end
-- (1 November, the cards of the cases restored too: Restore.lua hides the grade the enchanter left)
CS.HideGrade = Hide

-------------------------------------------------------------------------------
-- (31 October, his word: the cards of the cases worn as those of the boosters, their condition no more in words) The
-- wear of a card won, as Wear.lua gives the one of a copy of the albums (UI/Wear.lua draws it on the card): its seed (wv:
-- from what never changes of it, wherever it goes: its edition, its card, the moment it first came out; sold at the
-- Bourse, its buyer sees the very card the seller had), its four marks (those of its appraisal; else from its grade and
-- its seed, as Wear.lua makes those of a copy: exactly what the expert will find).
-------------------------------------------------------------------------------
local function WearSeed(w)
	local str = "case wear:" .. tostring(w.c) .. ":" .. tostring(w.e or ("w" .. tostring(w.w))) .. ":"
		.. tostring(floor(tonumber(w.ot or w.t) or 0))
	local a = 5381
	for k = 1, CuratorOctoFull.Length(str) do
		a = CuratorOctoFull.Mod((a * 33 + byte(str, k)) , 2147483647)
	end
	return CuratorOctoFull.Mod(a , 999998) + 1
end
CS.WearSeed = WearSeed

-- (31 October, the review of the night: the four marks of a card never appraised tell its grade, their lowest; they never
-- leave the save in plain text, veiled by its seed as its grade is mixed with its number in the save: what leaves this
-- file, a token, a link, a showcase carry them veiled; CS.WearOf lifts the veil)
local VEIL = "123456789A"
local function VeilKey(seed, i)
	local h = CuratorOctoFull.Mod(((CuratorOctoFull.Mod(floor(tonumber(seed) or 0) , 1000000)) * 7919 + i * 104729) , 2147483647)
	return CuratorOctoFull.Mod((CuratorOctoFull.Mod((h * 48271) , 2147483647)) , 10)
end
local function Veil(wm, seed, lift)
	if type(wm) ~= "string" or CuratorOctoFull.Length(wm) ~= 4 then
		return nil
	end
	local out = {}
	for i = 1, 4 do
		local v = string.find(VEIL, string.sub(wm, i, i), 1, true)
		if not v then
			return nil
		end
		local k = VeilKey(seed, i)
		local n = lift and (CuratorOctoFull.Mod((v - 1 - k) , 10)) or (CuratorOctoFull.Mod((v - 1 + k) , 10))
		out[i] = string.sub(VEIL, n + 1, n + 1)
	end
	return table.concat(out)
end
function CS.Veil(wm, seed)
	return Veil(wm, seed, false)
end
function CS.Unveil(wm, seed)
	return Veil(wm, seed, true)
end

local function ValidMarks(m)
	if type(m) ~= "table" then
		return false
	end
	for i = 1, 4 do
		local v = tonumber(m[i])
		if not (v and v >= 1 and v <= 10) then
			return false
		end
	end
	return true
end

-- Its four marks: appraised, those printed; else from its grade and its seed.
local function MarksOf(w, g, seed)
	local E, W = ns.Expertise, ns.Wear
	if w.ap and E and E.DecodeMarks then
		local m = E.DecodeMarks(w.m)
		if ValidMarks(m) then
			return m
		end
	end
	g = max(1, min(10, floor(tonumber(g) or 5)))
	if W and W.MarksFor and W.Rng then
		return W.MarksFor(g, W.Rng((tonumber(seed) or 1) + 77))
	end
	return { g, g, g, g }
end

-- (1.15.1, his word of November 17, a Sulfuras at three 10 graded 8: three marks, the cards of the cases as those of the
-- albums) A card won whose three marks say more than its grade (its first, its centering of before, counts for nothing:
-- Wear.lua, W.Whole) goes up to them, never down: appraised, the grade printed on its case; restored and waiting for its
-- appraisal, the grade kept hidden (Restore.lua: its true marks, hm). What its marks give it, as an appraisal would: each
-- of its restorations 0.2 less, and never a 10 for a card restored (his word of November 17, Wear.lua: W.WholeAfter).
function CS.MarkFix(w)
	local E, W = ns.Expertise, ns.Wear
	if type(w) ~= "table" or not (E and E.DecodeMarks and W and W.WholeAfter) then
		return false
	end
	local times = type(w.rr) == "table" and CuratorOctoFull.Length(w.rr) or 0
	if w.ap then
		local m = E.DecodeMarks(w.m)
		local g = tonumber(w.g)
		if g and ValidMarks(m) then
			local up = W.WholeAfter(m, times)
			if up > g then
				w.g = up
				return true
			end
		end
		return false
	end
	local hm = type(w.hm) == "string" and E.DecodeMarks(Veil(w.hm, w.wv, true)) or nil
	if ValidMarks(hm) then
		local up = W.WholeAfter(hm, times)
		if up > Grade(w) then
			Hide(w, up)
			return true
		end
	end
	return false
end

-- The word of the condition of a card won: what leaves this file (cw), else its grade (appraised: as it is; the save's
-- own record: from what is kept).
function CS.Word(w)
	if w.ap then
		return WordOf(w.g)
	end
	if w.cw then
		return w.cw
	end
	return WordOf(Grade(w))
end

-------------------------------------------------------------------------------
-- What the draws take, kept here (out of reach of the other addons)
-------------------------------------------------------------------------------
-- The cards of each case, by rank, taken as this file loads (Data/Crate*.lua loaded before it, and nothing of another
-- addon since): the keys of their entries, as CrateItems.lua makes them.
local ENTRIES = {}
local FROST = {}
-- (1.15.1: the edition of each weapon of legend, [item] = its case)
local OWNER = {}
-- (1.16.0) the chances of the ranks of a case that has its own (Data/Crate*.lua: def.tiers, the Weapon Case Classic: its
-- industrial rank), taken as this file loads: { rank (0 to 5), chance }, their sum 1
local CASE_TIERS = {}
for key, def in pairs(ns.Crates or {}) do
	if type(key) == "string" and type(def) == "table" then
		local e = { [0] = {}, {}, {}, {}, {} }
		-- (1.16.0, the Weapon Case Classic) its weapons, by rank (0, the industrial one, to 4): "i" and the item
		for r = 0, 4 do
			for _, a in ipairs(type(def.arms) == "table" and type(def.arms[r]) == "table" and def.arms[r] or {}) do
				local id = type(a) == "table" and tonumber(a[1]) or nil
				if id then
					e[r][CuratorOctoFull.Length(e[r]) + 1] = "i" .. tostring(id)
				end
			end
		end
		if type(def.tiers) == "table" then
			local list, sum = {}, 0
			for _, t in ipairs(def.tiers) do
				local r, p = type(t) == "table" and tonumber(t[1]) or nil, type(t) == "table" and tonumber(t[2]) or nil
				if r and p and r == floor(r) and r >= 0 and r <= 5 and p > 0 then
					list[CuratorOctoFull.Length(list) + 1] = { r, p }
					sum = sum + p
				end
			end
			if CuratorOctoFull.Length(list) > 0 and math.abs(sum - 1) < 1e-6 then
				CASE_TIERS[key] = list
			end
		end
		for _, s in ipairs(type(def.spells) == "table" and def.spells or {}) do
			e[1][CuratorOctoFull.Length(e[1]) + 1] = "s" .. tostring(s[1])
		end
		for _, m in ipairs(type(def.masters) == "table" and def.masters or {}) do
			e[2][CuratorOctoFull.Length(e[2]) + 1] = "n" .. tostring(m[1])
		end
		-- (1.15.0, the Winter Veil Collection: figures of the rare rank and of the restricted one, as the heroes)
		for _, h in ipairs(type(def.rares) == "table" and def.rares or {}) do
			e[1][CuratorOctoFull.Length(e[1]) + 1] = "n" .. tostring(h[1])
		end
		for _, h in ipairs(type(def.restricted) == "table" and def.restricted or {}) do
			e[2][CuratorOctoFull.Length(e[2]) + 1] = "n" .. tostring(h[1])
		end
		for _, h in ipairs(type(def.heroes) == "table" and def.heroes or {}) do
			e[3][CuratorOctoFull.Length(e[3]) + 1] = "n" .. tostring(h[1])
		end
		-- (1.14.0, the Paladin collection redone: the figures of the covert rank, as the heroes)
		for _, h in ipairs(type(def.covert) == "table" and def.covert or {}) do
			e[4][CuratorOctoFull.Length(e[4]) + 1] = "n" .. tostring(h[1])
		end
		for _, s in ipairs(type(def.sets) == "table" and def.sets or {}) do
			e[4][CuratorOctoFull.Length(e[4]) + 1] = "a" .. tostring(s[1])
		end
		-- (1.15.0, his word: the frost of Jaina, its chance for a card of this case, Data/CratePaladin.lua: def.frost)
		local fc = type(def.frost) == "table" and tonumber(def.frost.chance) or nil
		if fc and fc > 0 and fc <= 1 then
			FROST[key] = fc
		end
		-- (its own weapons of legend, its priceless cards: none of another case, nor another of the list; 1.15.1, his words
		-- of November 18: « Les priceless card sont intercaisse », the weapons of legend of every case out, each a card of
		-- its own collection: OWNER, DrawWeapon)
		if type(def.priceless) == "table" then
			local own = {}
			for _, w in ipairs(def.priceless) do
				local id = type(w) == "table" and tonumber(w[1]) or nil
				if id then
					own[id] = true
					OWNER[id] = key
				end
			end
			e.priceless = own
		end
		ENTRIES[key] = e
	end
end
-- The grades of the expert (Expertise.lua, loaded before this file), as they are for everyone. (1.15.1: those of the
-- cards of the cases, as they were: Wear.lua, W.CASE_ODDS)
local GRADES = {}
for i, o in ipairs((ns.Expertise and (ns.Expertise.CASE_ODDS or ns.Expertise.ODDS)) or { { 5, 1 } }) do
	GRADES[i] = { o[1], o[2] }
end
-- The chances of the ranks, the finishes, the weapons of legend (UI/Crate.lua, loaded after this file): taken when the
-- save loads (CS:Take, Core.lua: before any addon loaded after Curator runs), else those of CS2.
local TIERS, FINISHES, WEAPONS
local DEFAULT_TIERS = { { 1, 0.7992 }, { 2, 0.1598 }, { 3, 0.032 }, { 4, 0.0064 }, { 5, 0.0026 } }
-- (1.15.1, his words of November 20: titanforged only, the thunderforged ones no longer come)
local DEFAULT_FINISHES = { { "titan", 0.02 } }

function CS:Take()
	if TIERS then
		return
	end
	local CR = ns.CrateUI
	TIERS, FINISHES, WEAPONS = {}, {}, {}
	for i, t in ipairs((CR and type(CR.TIERS) == "table" and CR.TIERS) or DEFAULT_TIERS) do
		TIERS[i] = { t[1], t[2] }
	end
	for i, f in ipairs((CR and type(CR.FINISHES) == "table" and CR.FINISHES) or DEFAULT_FINISHES) do
		FINISHES[i] = { f[1], f[2] }
	end
	for i, line in ipairs((CR and type(CR.WEAPONS) == "table" and CR.WEAPONS) or {}) do
		local l = {}
		for j, w in ipairs(line) do
			l[j] = { id = w.id, class = w.class, faction = w.faction }
		end
		WEAPONS[i] = l
	end
end

-- (the author's tests: the same draws as the players')
CS.Entries = function(case)
	return ENTRIES[case]
end

-- (1.16.0) The chances of the ranks of a case (its own, else those of all the cases), and its lowest rank (0: it has the
-- industrial one, else 1).
local function TiersOf(case)
	return CASE_TIERS[case] or TIERS
end

function CS.LowOf(case)
	local e = ENTRIES[case]
	return (e and e[0] and CuratorOctoFull.Length(e[0]) > 0) and 0 or 1
end

-- (the page of the statistics, Rates.lua) The chances the draws use, copies: the ranks (1.16.0: those of a case, its own
-- when it has them; nil: the case of the month), the finishes, the grades.
function CS:Odds(case)
	self:Take()
	local TIERS = TiersOf(case or self.EDITION)
	local function Copy(list)
		local out = {}
		for i, x in ipairs(list) do
			out[i] = { x[1], x[2] }
		end
		return out
	end
	return Copy(TIERS), Copy(FINISHES), Copy(GRADES)
end

-- (1.14.0, his idea) The pattern of a titanforged card of a case (nil: none, not titanforged), one drawn, and the one
-- of a card that had none (of before; drawn from the collection and its number: the same after a game closed before it
-- saves).
local function PatternNo(v)
	v = tonumber(v)
	local max = (ns.Patterns and ns.Patterns.MAX) or 19683
	if v and v == floor(v) and v >= 1 and v <= max then
		return v
	end
	return nil
end

function CS.Pattern(w)
	if type(w) ~= "table" or w.f ~= "titan" then
		return nil
	end
	return PatternNo(w.pt)
end

local function DrawPattern()
	return random(1, (ns.Patterns and ns.Patterns.MAX) or 19683)
end
CS.DrawPattern = DrawPattern

local function DerivedPattern(w)
	local cid = ns.db and ns.db.cid
	local i = tonumber(w.i)
	if type(cid) ~= "string" or cid == "" or not i then
		return DrawPattern()
	end
	local str = "case pattern:" .. cid .. ":" .. tostring(floor(i))
	local a = 5381
	for k = 1, CuratorOctoFull.Length(str) do
		a = CuratorOctoFull.Mod((a * 33 + CuratorOctoFull.Byte(str, k)) , 2147483647)
	end
	return CuratorOctoFull.Mod(a , ((ns.Patterns and ns.Patterns.MAX) or 19683)) + 1
end

-- (1.15.0, his word of November 11: « une finition spéciale qui drop à 10 % des cas, Givrée par Jaina ») The frost of a
-- card of a case: how much of it is frosted, 1 to 100 (nil: none). A card of an edition that has it (FROST, taken as
-- this file loaded), one in so many (its chance), whatever its forged finish; its share drawn as a corruption is
-- (Collection.lua), the more the rarer: one in two under 26 %, one in two hundred all of it.
local function FrostNo(v)
	v = tonumber(v)
	if v and v == floor(v) and v >= 1 and v <= 100 then
		return v
	end
	return nil
end

local function FrostShare()
	return max(1, min(100, floor(1 + 100 * random() ^ 2)))
end
-- (a share drawn, for the tests of the openings: nothing kept, UI/Crate.lua)
CS.FrostShare = FrostShare

local function DrawFrost(case)
	local chance = FROST[case]
	if not chance or random() >= chance then
		return nil
	end
	return FrostShare()
end

-- The frost of a card won (a copy of its record, a card of the Bourse), else nil.
function CS.Frost(w)
	if type(w) ~= "table" or not FROST[w.c or w.edition or ""] then
		return nil
	end
	return FrostNo(w.fz)
end

-- The chance of a card of an edition to come frosted (nil: its cards never do).
function CS:FrostChance(case)
	return FROST[case or self.EDITION]
end

-- Each titanforged card its pattern, no other one; (1.15.0) a frost only on a card of an edition that has it, 1 to 100.
local function Patterns(c)
	for _, w in ipairs(c.won) do
		if type(w) == "table" then
			if w.f == "titan" then
				if not PatternNo(w.pt) then
					w.pt = DerivedPattern(w)
				end
			elseif w.pt ~= nil then
				w.pt = nil
			end
			if w.fz ~= nil and not (FROST[w.c or ""] and FrostNo(w.fz)) then
				w.fz = nil
			end
		end
	end
end

-------------------------------------------------------------------------------
-- The save
-------------------------------------------------------------------------------
-- (the list of the cards won whose numbers were looked at: a mark of this session, never in the save)
local numbered
local function Db()
	local db = ns.db
	if not db then
		return nil
	end
	local c = db.cases
	if type(c) ~= "table" then
		c = {}
		db.cases = c
	end
	for _, k in ipairs({ "n", "keys", "opened", "got" }) do
		if type(c[k]) ~= "table" then
			c[k] = {}
		end
	end
	if type(c.won) ~= "table" then
		c.won = {}
	end
	-- (the cards won before they had a number: one each, once)
	if numbered ~= c.won then
		local top = 0
		for _, w in ipairs(c.won) do
			if type(w) == "table" and type(w.i) == "number" and w.i > top then
				top = w.i
			end
		end
		c.next = max(floor(tonumber(c.next) or 1), top + 1)
		for _, w in ipairs(c.won) do
			if type(w) == "table" and type(w.i) ~= "number" then
				w.i = c.next
				c.next = c.next + 1
			end
		end
		-- (the grades of the cards not appraised, kept as they were before: hidden, once)
		for _, w in ipairs(c.won) do
			if type(w) == "table" and not w.ap and w.q == nil and w.g ~= nil then
				Hide(w, w.g)
			end
		end
		numbered = c.won
		-- (1.14.0: the patterns of the titanforged ones)
		Patterns(c)
		-- (31 October: the seed of the wear of each, derived from what never changes of it; once again for all, the seeds of
		-- the first test drawn otherwise)
		local again = (tonumber(c.wearSeeds) or 0) < 2
		for _, w in ipairs(c.won) do
			if type(w) == "table" and (again or not tonumber(w.wv)) then
				w.wv = WearSeed(w)
			end
		end
		c.wearSeeds = 2
	end
	return c
end
CS.Db = Db

-- The number of the next card won.
local function NextId(c)
	local id = max(1, floor(tonumber(c.next) or 1))
	c.next = id + 1
	return id
end

-- A copy of a record (what leaves this file: never the save's own table).
local function Copy(rec)
	local out = {}
	for k, v in pairs(rec) do
		out[k] = v
	end
	return out
end
CS.Copy = Copy

-- What leaves this file of a card won: a copy; its grade only once appraised (else the word of its condition, cw: the
-- windows of the game are within reach of a /run).
local function Public(rec)
	local out = Copy(rec)
	out.q = nil
	-- (1 November: what the enchanter left of its marks, told at its next appraisal only)
	out.hm = nil
	-- (31 October: its wear, its seed and its marks, as UI/Wear.lua draws it; never its grade in words)
	if not tonumber(rec.wv) then
		rec.wv = WearSeed(rec)
	end
	out.wv = rec.wv
	local E = ns.Expertise
	out.wm = E and E.EncodeMarks and Veil(E.EncodeMarks(MarksOf(rec, Grade(rec), rec.wv)), rec.wv) or nil
	if not rec.ap then
		out.g = nil
		out.cw = WordOf(Grade(rec))
	end
	return out
end
CS.Public = Public

-- (31 October) The wear of a card of a case as UI/Wear.lua draws it ({ g, m, seed }; nil: none): what left this file
-- (its seed, its marks), else what is known of it (a card of another player, of the Bourse: its condition, its grade).
local GRADE_OF_WORD = { Mint = 9, Excellent = 7, Good = 5, Worn = 3, Poor = 1 }
function CS.WearOf(w)
	if type(w) ~= "table" then
		return nil
	end
	local seed = tonumber(w.wv)
	if not seed then
		seed = WearSeed(w)
	end
	local E = ns.Expertise
	-- (1 November, restored at an enchanter, Restore.lua: its pieces laid for good as they were the first time, w0 veiled
	-- by its seed; those he mended gone, wx; what went wrong at his bench, wa)
	local w0 = type(w.w0) == "string" and E and E.DecodeMarks and E.DecodeMarks(Veil(w.w0, seed, true)) or nil
	if ValidMarks(w0) then
		-- (1.15.1: its worst of its three marks, Wear.lua: W.MARKS)
		return { g = min(w0[2], w0[3], w0[4]), m = w0, seed = seed, x = type(w.wx) == "string" and w.wx or nil,
			a = type(w.wa) == "string" and w.wa or nil }
	end
	-- (its marks as they travel: veiled by its seed)
	local m = E and E.DecodeMarks and w.wm and E.DecodeMarks(Veil(w.wm, seed, true)) or nil
	if not ValidMarks(m) then
		-- (its grade: appraised, as told; of the Bourse, as it travels; the save's own, hidden in it; else its condition)
		local g
		if w.ap and tonumber(w.g) then
			g = tonumber(w.g)
		elseif tonumber(w.grade) then
			g = tonumber(w.grade)
		elseif w.q ~= nil or tonumber(w.g) then
			g = Grade(w)
		else
			g = (w.cw and GRADE_OF_WORD[w.cw]) or 8
		end
		m = MarksOf(w, g, seed)
	end
	-- (1.15.1: its worst of its three marks, Wear.lua: W.MARKS)
	local g = min(m[2], m[3], m[4])
	return { g = g, m = m, seed = seed }
end

-- (what its wear looks like, in a word: a card drawn again only when it changed)
function CS.WearKey(w)
	local x = CS.WearOf(w)
	return x and (table.concat(x.m, "") .. ":" .. tostring(x.seed) .. ":" .. tostring(x.x or "") .. ":" .. tostring(x.a or "")) or ""
end

-- The card won of that number: its place in the list, its record (the save's own).
local function Find(id)
	local c = Db()
	id = tonumber(id)
	if not (c and id) then
		return nil
	end
	for i, w in ipairs(c.won) do
		if type(w) == "table" and w.i == id then
			return i, w
		end
	end
	return nil
end

local function Int(v)
	v = floor(tonumber(v) or 0)
	return v > 0 and v or 0
end

-- (1 November, the cards of the cases restored too) The record of a card won, the save's own (Restore.lua only: the
-- enchanter works on it as Market.lua sells it).
function CS.Own(id)
	local _, w = Find(id)
	return w
end

-- A case of this key: one of the editions there are.
function CS:Known(case)
	return type(case) == "string" and ENTRIES[case] ~= nil
end

-- The cases of an edition waiting to be opened, its keys.
function CS:Count(case)
	local c = Db()
	return c and Int(c.n[case or self.EDITION]) or 0
end

function CS:Keys(case)
	local c = Db()
	return c and Int(c.keys[case or self.EDITION]) or 0
end

-- (1.15.1) The cases of an edition opened so far (the achievements of the discovery of the Weapon Case Classic).
function CS:Opened(case)
	local c = Db()
	return (c and type(c.opened) == "table") and Int(c.opened[case or self.EDITION]) or 0
end

-- Every case waiting, of every edition.
function CS:Total()
	local c = Db()
	local n = 0
	for _, v in pairs(c and c.n or {}) do
		n = n + Int(v)
	end
	return n
end

-- The editions of which there is something (a case, a key, a card won), the edition of now first.
function CS:Editions()
	local c = Db()
	local seen, out = {}, {}
	local function Add(k)
		if self:Known(k) and not seen[k] then
			seen[k] = true
			out[CuratorOctoFull.Length(out) + 1] = k
		end
	end
	Add(self.EDITION)
	for _, t in ipairs({ c and c.n or {}, c and c.keys or {} }) do
		for k in pairs(t) do
			Add(k)
		end
	end
	for _, w in ipairs(c and c.won or {}) do
		Add(w.c)
	end
	return out
end

-- The cards won, of an edition (nil: all of them), the oldest first: copies of the records.
function CS:Won(case)
	local c = Db()
	local out = {}
	for _, w in ipairs(c and c.won or {}) do
		if type(w) == "table" and (not case or w.c == case) then
			out[CuratorOctoFull.Length(out) + 1] = Public(w)
		end
	end
	return out
end

-- How many copies of each card of an edition were won: { [entry key] = { n, thunder, titan, frost, step, word } }, and the
-- weapons ({ [item] = the same }): the finest condition among them (its step, 1: Mint; its word), never a grade hidden.
-- (1.15.0) settled: those that came in a trade and wait their quarantine left out (CS.Held: "locked"), as the achievements
-- count them (those of the boosters the same, Trade.lua; one bought at the Bourse counts at once, as before).
function CS:Owned(case, settled)
	local cards, weapons = {}, {}
	for _, w in ipairs(self:Won(case)) do
		local t
		if settled and CS.Held(w) == "locked" then
			-- (not counted yet)
		elseif w.e then
			t = cards
		elseif w.w then
			t = weapons
		end
		local k = w.e or w.w
		if t and k then
			local o = t[k] or { n = 0, thunder = 0, titan = 0, frost = 0, step = CuratorOctoFull.Length(CS.CONDITION) }
			o.n = o.n + 1
			if w.f == "thunder" then
				o.thunder = o.thunder + 1
			elseif w.f == "titan" then
				o.titan = o.titan + 1
			end
			-- (1.15.0: frosted by Jaina, whatever its forged finish)
			if CS.Frost(w) then
				o.frost = o.frost + 1
			end
			o.step = min(o.step, CS.Step(CS.Word(w)))
			o.word = CS.CONDITION[o.step][2]
			t[k] = o
		end
	end
	return cards, weapons
end

-- The cards of the collection of an edition won (each counted once), of how many there are; the weapons of legend won.
-- (1.15.0) settled: as the achievements count them (CS:Owned).
function CS:Progress(case, settled)
	case = case or self.EDITION
	local e = ENTRIES[case]
	local cards, weapons = self:Owned(case, settled)
	local owned, total, nw = 0, 0, 0
	for r = 0, 4 do
		for _, key in ipairs(e and e[r] or {}) do
			total = total + 1
			if cards[key] then
				owned = owned + 1
			end
		end
	end
	for _, o in pairs(weapons) do
		nw = nw + o.n
	end
	return owned, total, nw
end

-- A card won, by its number: a copy of its record (nil: none of that number).
function CS:Card(id)
	local _, w = Find(id)
	return w and Public(w) or nil
end

-- How fine a card won looks, to show it first (never by a grade hidden): appraised (its grade), its condition, forged
-- (titanforged, thunderforged); (1.15.0) frosted, the more the finer.
local FIN_SCORE = { titan = 2, thunder = 1 }
function CS.Score(w)
	-- (31 October, the review of the night: its condition never told but by the expert, nor by the order of its copies:
	-- appraised, its grade; else nothing, its finish only)
	local seen = w.ap and (100 + (tonumber(w.g) or 0)) or 0
	return seen * 1000 + (FIN_SCORE[w.f or ""] or 0) * 200 + (CS.Frost(w) or 0)
end

-- The finest copy won of a card of an edition (key: its entry; weapon: true, a weapon of legend of that line), a copy of
-- its record, else nil.
function CS:Best(case, key, line)
	local best, bs
	for _, w in ipairs(self:Won(case)) do
		if (line and w.w and w.l == line) or (not line and w.e == key) then
			local s = CS.Score(w)
			if not best or s > bs or (s == bs and (w.i or 0) > (best.i or 0)) then
				best, bs = w, s
			end
		end
	end
	return best
end

-------------------------------------------------------------------------------
-- The keys
-------------------------------------------------------------------------------
-- (1.14.0) What a key costs: Key Ring, a talent of the Gambler, makes it cheaper. (1.15.0) A key of an edition (nil: the
-- edition of now): its own price, else CS.KEY_PRICE.
function CS:KeyPrice(case)
	local base = self.KEY_PRICES[case or self.EDITION] or self.KEY_PRICE
	return (ns.Rubies and ns.Rubies.Price) and ns.Rubies:Price(base, "key") or base
end

-- (1.14.0) Master Key: a case opens without a key (1.15.0: twice a day, Talents.lua; once a week before).
local function MasterKey()
	local TL = ns.Talents
	return TL ~= nil and TL.Ready ~= nil and TL:Ready("masterkey")
end
-- A key of an edition bought (n of them): their rubies paid. True, else false and why ("rubies", "guard", "closed",
-- "case"; 1.15.0, "sale": its keys not sold now, CS:KeyOnSale).
function CS:BuyKey(case, n)
	case = case or self.EDITION
	n = max(1, floor(tonumber(n) or 1))
	local c = Db()
	if not c or Closed() then
		return false, "closed"
	end
	if not self:Known(case) then
		return false, "case"
	end
	if not self:KeyOnSale(case) then
		return false, "sale"
	end
	if not ns.Rubies then
		return false, "closed"
	end
	local ok, why = ns.Rubies:Spend(self:KeyPrice(case) * n, "casekey")
	if not ok then
		return false, why
	end
	c.keys[case] = Int(c.keys[case]) + n
	local st = ns.Stats()
	st.caseKeys = Int(st.caseKeys) + n
	ns.Fire("CASES_CHANGED")
	return true
end

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 18: « le maitre des voleurs vend les caisses de paladin à 100 000 rubis ») The cases the
-- masters of a class sell, as the era of now says it (CS.MASTERS: { [role] = { [case] = its price } }; UI/Gossip.lua:
-- the role of the NPC, a master of the rogues). A case bought: a case to open, the account's (never in the chest of a
-- reroll), opened with a key of its edition; no limit, no talent on it. The counter of ns.Stats: masterCases.
-- (1.15.1, his words of November 19: « l'achat de booster/display/caisse uniquement via des diamants », then his choice:
-- « caisse 20 ») Their price in diamonds (Diamonds.lua); 100 000 rubies before.
-------------------------------------------------------------------------------
-- What the masters of a role sell now: { { case, price } }, in the order of their names.
function CS:MasterSells(role)
	local out = {}
	for case, price in pairs((self.MASTERS or {})[role or ""] or {}) do
		if self:Known(case) and tonumber(price) then
			out[CuratorOctoFull.Length(out) + 1] = { case = case, price = self:MasterPrice(role, case) or max(0, floor(tonumber(price))) }
		end
	end
	table.sort(out, function(a, b)
		return a.case < b.case
	end)
	return out
end

-- (18 h 33, his words: « retirons de la 1.15.1 les diamants »: kept for a later version, Core.lua: ns.DIAMONDS;
-- meanwhile in rubies, his words of November 18: « le maitre des voleurs vend les caisses de paladin à 100 000 rubis »;
-- 19 h 09, the displays twice as dear, and his choice « Suivre les présentoirs »: twice as much, the value of reference
-- of the Bourse, Market.lua: MK.DEFAULT.caseBy)
CS.MASTERS_RUBIES = { rogue = { paladin1 = 200000 } }

-- The coin of the masters: "diamond", else "ruby" (the diamonds kept for later).
function CS.MasterCoin()
	return (ns.Diamonds and ns.Diamonds.ON) and "diamond" or "ruby"
end

-- What a case of theirs costs (nil: they sell none of it now).
function CS:MasterPrice(role, case)
	local t = (self.MASTERS or {})[role or ""]
	local p = t and tonumber(t[case])
	if p and self.MasterCoin() == "ruby" then
		p = tonumber(((self.MASTERS_RUBIES or {})[role or ""] or {})[case]) or p
	end
	return p and max(0, floor(p)) or nil
end

-- Whether a case of theirs can be bought now: true, or false and why ("closed", "shop": they sell none of it, "diamonds").
function CS:CanBuyMaster(role, case)
	if not Db() or Closed() then
		return false, "closed"
	end
	local price = self:MasterPrice(role, case)
	if not price or not self:Known(case) then
		return false, "shop"
	end
	if self.MasterCoin() == "ruby" then
		if not (ns.Rubies and ns.Rubies:Has(price)) then
			return false, "rubies"
		end
	elseif not (ns.Diamonds and ns.Diamonds:Has(price)) then
		return false, "diamonds"
	end
	return true
end

-- A case of theirs bought: its diamonds paid, a case to open. True and its price; else false and why.
function CS:BuyMaster(role, case)
	local ok, why = self:CanBuyMaster(role, case)
	if not ok then
		return false, why
	end
	local price = self:MasterPrice(role, case)
	local paid, err
	if self.MasterCoin() == "ruby" then
		paid, err = ns.Rubies:Spend(price, "mastercase")
	else
		paid, err = ns.Diamonds:Spend(price, "mastercase")
	end
	if not paid then
		return false, err
	end
	self:Add(case, 1)
	local st = ns.Stats()
	st.masterCases = Int(st.masterCases) + 1
	ns.Fire("MASTER_CASE", role, case, price)
	ns.Fire("CASES_CHANGED")
	return true, price
end

-------------------------------------------------------------------------------
-- The drops
-------------------------------------------------------------------------------
-- Cases of an edition come (how: "kill", "quest", "board", "golden", "week", "stamp", "boss"; case: nil, the edition of
-- now; a reroll: into its chest, unless they are the account's: 1.15.0, the quests of the collector, the stamp of an
-- inn). True when they came.
function CS:Give(how, n, case, account)
	n = max(1, floor(tonumber(n) or 1))
	case = case or self.EDITION
	local c = Db()
	if not c or Closed() or not self:Known(case) then
		return false
	end
	-- (1.14.0: the cards changed by another addon this session: nothing comes; Guard.lua)
	if ns.Guard and not ns.Guard:Allow() then
		return false
	end
	local RR = ns.Reroll
	local chest = not account and RR ~= nil and RR:IsReroll() and RR.StashCase ~= nil
	if chest then
		RR:StashCase(case, n)
	else
		self:Add(case, n)
	end
	ns.Fire("CASE_DROPPED", case, n, how, chest or nil)
	ns.Fire("CASES_CHANGED")
	return true
end

-- Cases of an edition among those to open (a drop; the chest of a reroll that opens: Reroll.lua).
function CS:Add(case, n)
	n = floor(tonumber(n) or 0)
	local c = Db()
	if not c or n <= 0 or not self:Known(case) then
		return
	end
	c.n[case] = Int(c.n[case]) + n
	c.got[case] = Int(c.got[case]) + n
	local st = ns.Stats()
	st.casesGot = Int(st.casesGot) + n
end

-- A chance of a case (p: of each try), tries times; (1.15.0) case: its edition (nil: the edition of now), account: the
-- account's (CS:Give). The cases that came.
function CS:Chance(p, how, tries, case, account)
	if not ns.db or Closed() then
		return 0
	end
	local RR = ns.Reroll
	if RR and RR:IsReroll() then
		p = RR:Points(p)
	end
	-- (1.14.0, Nose for Cases: more often)
	local TL = ns.Talents
	if TL and TL.Has and TL:Has("cratenose") then
		p = p * (1 + TL:V("cratenose"))
	end
	-- (1.14.0: the Ironforge Ale, a dish of the day of the innkeepers, twice as often on the creatures and the quests;
	-- Lodging.lua)
	if ns.Lodging then
		p = p * ns.Lodging:CaseMult(how)
	end
	local got = 0
	for _ = 1, max(1, floor(tonumber(tries) or 1)) do
		if random() < p then
			got = got + 1
		end
	end
	if got > 0 then
		self:Give(how, got, case, account)
	end
	return got
end

-- (1.15.0) The drops of an edition (CS.DROPS), nil when it drops no more.
function CS:Drops(case)
	for _, d in ipairs(self.DROPS) do
		if d.case == case then
			return d
		end
	end
	return nil
end

-- (1.15.0) Where the cases of an edition come from, in the words of the player (nil: the edition of now). (His word of
-- November 12, 21 h 44: an edition that drops in an era to come only, said so; a chance of half a hundredth, with its
-- decimal, as the language writes it.)
function CS:WhereFrom(case)
	case = case or self.EDITION
	local d = self:Drops(case)
	-- (1.15.1: a Limited Edition, its time over)
	if not d and self:LimitedOver(case) then
		return L["Limited Edition: its cases drop no more. A key of its edition still opens those left."]
	end
	if not d then
		local now = self.era and self.era.from or 0
		for _, e in ipairs(self.ERAS) do
			if e.from > now then
				for _, x in ipairs(e.drops or {}) do
					if x.case == case then
						return L["The cases of this edition drop from the beginning of its event."]
					end
				end
			end
		end
		return L["The cases of this edition drop no more: a key of their edition still opens them."]
	end
	-- (1.15.1, his word of November 19: « Je préférerai que ça soit des "%" car 20 in 100 c'est pas beau ») their chances in
	-- percent, as the language writes them (ns.Pct: 1 %, 10 %, a hundredth of a hundredth too, the 0,05 % of the Paladin
	-- Collection)
	local s = string.format(L["The cases come from the creatures that give experience (%s) and the quests turned in (%s)."],
		ns.Pct(d.kill), ns.Pct(d.quest))
	-- (1.15.1, his words of November 18: their chance among the rewards of a level)
	if (tonumber(d.level) or 0) > 0 then
		s = s .. " " .. string.format(L["And a %s chance to be among the three rewards of a level."], ns.Pct(d.level))
	end
	if (d.week or 0) > 0 or (d.stamp or 0) > 0 or (d.boss or 0) > 0 then
		s = s .. " " .. string.format(L["And more: %d with each quest of the week of Curator, %d with the stamp of an innkeeper, %d with each boss of a dungeon."],
			d.week or 0, d.stamp or 0, d.boss or 0)
	end
	-- (1.15.1: the masters of a class who sell them, CS:MasterSells)
	local rogue = self:MasterPrice("rogue", case)
	if rogue then
		-- (1.15.1, his words of November 19: for diamonds; 18 h 33, the diamonds kept for later: in rubies)
		local say = self.MasterCoin() == "ruby" and "The masters of the rogues sell them: %s rubies each." or "The masters of the rogues sell them: %s diamonds each."
		s = s .. " " .. string.format(L[say], ns.Num and ns.Num(rogue) or tostring(rogue))
	end
	-- (1.15.1: those that open later, kept until then)
	if self:OpensLater(case) then
		s = s .. " " .. L[self.OPENS_SAY[case] or "They open later: keep them until then."]
	end
	-- (1.15.1: a Limited Edition, until when its cases drop)
	if self:Limited(case) then
		s = s .. " " .. L["Limited Edition: none of its cases drops after January 2."]
	end
	return s
end

-- (1.15.0) Each edition that drops, its chance (what: "kill", "quest"), tries times. The cases that came.
function CS:Roll(what, how, tries, account)
	local got = 0
	for _, d in ipairs(self.DROPS) do
		local p = tonumber(d[what]) or 0
		if p > 0 and self:Known(d.case) then
			got = got + self:Chance(p, how, tries, d.case, account)
		end
	end
	return got
end

-- (1.15.0) Each edition that gives them, its cases for a thing done (what: "stamp", "boss", "week"), times times. The
-- cases that came.
function CS:Gift(what, how, times, account)
	times = max(1, floor(tonumber(times) or 1))
	local got = 0
	for _, d in ipairs(self.DROPS) do
		local n = floor(tonumber(d[what]) or 0) * times
		if n > 0 and self:Give(how, n, d.case, account) then
			got = got + n
		end
	end
	return got
end

-- (1.15.0) Quests of the boards of the collector claimed (n of them; week: quests of the week; own: the case their board
-- gives itself, Quests.lua): of each edition, its cases of a quest of the week (a board of the edition gives its own),
-- else its chance on a quest turned in. Theirs are the account's (those claimed at the end of their period on a
-- reroll). The cases that came.
function CS:Claimed(n, week, how, own)
	n = floor(tonumber(n) or 0)
	if n <= 0 then
		return 0
	end
	local got = 0
	for _, d in ipairs(self.DROPS) do
		if self:Known(d.case) then
			local w = week and floor(tonumber(d.week) or 0) or 0
			if w > 0 then
				if d.case ~= own and self:Give("week", w * n, d.case, true) then
					got = got + w * n
				end
			elseif (tonumber(d.quest) or 0) > 0 then
				got = got + self:Chance(d.quest, how or "board", n, d.case, true)
			end
		end
	end
	return got
end

local function Safely(fn, ...)
	local ok, err = pcall(fn, unpack(arg, 1, arg.n))
	if not ok and geterrorhandler then
		geterrorhandler()(err)
	end
end

-- (a creature that gives experience: Rewards.lua; a quest of the game, turned in the first time; 1.15.0: a boss of a
-- dungeon not too low for the character)
ns.On("ACTIVITY", function(kind, n)
	if kind == "kill" then
		Safely(CS.Roll, CS, "kill", "kill", n)
	elseif kind == "quest" then
		Safely(CS.Roll, CS, "quest", "quest", n)
	elseif kind == "dungeonBoss" then
		Safely(CS.Gift, CS, "boss", "boss", n)
	end
end)
-- (a golden quest turned in; 1.15.0: a quest of a board of Curator claimed, or claimed at the end of its period, Quests.lua
-- itself, Q:Claim: CS:Claimed)
ns.On("GOLDEN_DONE", function()
	Safely(CS.Roll, CS, "quest", "golden", 1)
end)
-- (1.15.0: the stamp of an innkeeper, once a day: the account's)
ns.On("INN_STAMP", function()
	Safely(CS.Gift, CS, "stamp", "stamp", 1, true)
end)

-- (1.15.0, his word of November 12, 21 h 44) The era of the cases told again: at the login, as the test of the Winter
-- Veil of the author begins or ends, the moment the next era begins (December 1, 5:00 in Paris, may come while the game
-- runs: its tab of the Winter Veil and its keys at once), and each minute besides. The moment of the next era (nil:
-- none to come).
function CS:Watch()
	local now = Now()
	local nxt
	for _, e in ipairs(self.ERAS) do
		if e.from > now and (not nxt or e.from < nxt) then
			nxt = e.from
		end
	end
	if nxt and CuratorOctoFull.Timer and CuratorOctoFull.Timer.After then
		CuratorOctoFull.Timer.After(nxt - now + 0.5, function()
			Safely(CS.Refresh, CS)
		end)
	end
	return nxt
end

ns.On("VEIL_CHANGED", function(what)
	if what == "test" then
		Safely(CS.Refresh, CS)
	end
end)

-- (1.15.1: three marks) The cards won, each as its three marks say (CS.MarkFix), once at each login; how many went up.
function CS:MarkPass()
	local c = Db()
	if not (c and type(c.won) == "table") then
		return 0
	end
	local n = 0
	for _, w in ipairs(c.won) do
		if CS.MarkFix(w) then
			n = n + 1
		end
	end
	if n > 0 then
		ns.Fire("CASES_CHANGED")
	end
	return n
end

do
	local f = CreateFrame("Frame")
	CS.frame = f
	f:RegisterEvent("PLAYER_LOGIN")
	CuratorOctoFull.SetScript(f, "OnEvent", function()
		Safely(CS.MarkPass, CS)
		Safely(CS.Refresh, CS)
		Safely(CS.Watch, CS)
		if not CS.ticker and CuratorOctoFull.Timer and CuratorOctoFull.Timer.NewTicker then
			CS.ticker = CuratorOctoFull.Timer.NewTicker(60, function()
				Safely(CS.Refresh, CS)
			end)
		end
	end)
end

-------------------------------------------------------------------------------
-- The opening
-------------------------------------------------------------------------------
local function Roll(list)
	local x = random()
	for _, t in ipairs(list) do
		if x < t[2] then
			return t[1]
		end
		x = x - t[2]
	end
	return nil
end

-- (1.15.0, his word: a bonus of luck given by a gift code, for a time of play: Gifts.lua, G:BoostPct) The chances of the
-- ranks of a case drawn: those above the first, times the bonus; the first, what they leave (all of them over one: in
-- their proportions, none of the first).
local function Lucky(list)
	local p = ns.Gifts and ns.Gifts.BoostPct and ns.Gifts:BoostPct("case") or 0
	if p <= 0 or type(list) ~= "table" then
		return list
	end
	local k = 1 + p / 100
	local out, sum, low = {}, 0, nil
	-- (1.16.0: the lowest rank of the list, the industrial one of a case that has it, takes what the others gain)
	local least
	for _, t in ipairs(list) do
		least = (least == nil or t[1] < least) and t[1] or least
	end
	for i, t in ipairs(list) do
		if t[1] == least then
			low = i
			out[i] = { t[1], 0 }
		else
			out[i] = { t[1], t[2] * k }
			sum = sum + out[i][2]
		end
	end
	if sum >= 1 then
		for _, t in ipairs(out) do
			t[2] = t[2] / sum
		end
	elseif low then
		out[low][2] = 1 - sum
	end
	return out
end
CS.Lucky = Lucky

-- Whether the game has an item (a weapon of another time it does not have is never drawn).
local function Exists(id)
	if ItemExists then
		local ok, yes = pcall(ItemExists, id)
		return not ok or yes ~= false
	end
	return true
end

-- A weapon of legend: a line, each as likely as another, then one of its versions the game has. (1.14.0, the Paladin
-- collection redone: a case with weapons of its own, one of them, each as likely as another.) (1.15.1, his words of
-- November 18: « Les priceless card sont intercaisse ! Donc si quelqu'un tombe sur une la case « ? » gold, il peut tomber
-- sur les armes de légendes entre les caisses »: those of every case out, CS:Out, each as likely as another, its case
-- (case: its edition, the collection it belongs to, whatever case it came out of); alone: those of the case only, as a
-- gift code of the author gives them.)
-- (1.15.2, his words of November 20, 21 h 50: « Les cartes inestimable, je veux que ça ne soit plus intercaisse et genre les
-- caisses ont leur propre carte inestimable ») Each case its own priceless cards again: those of its edition only
-- (CS.PRICELESS_SHARED: those of every case out, as 1.15.1 drew them).
CS.PRICELESS_SHARED = false
local function DrawWeapon(case, alone)
	local own = ENTRIES[case] and ENTRIES[case].priceless
	if own then
		local mine = {}
		for i, line in ipairs(WEAPONS) do
			for _, w in ipairs(line) do
				local of = OWNER[w.id]
				if own[w.id] or (not alone and CS.PRICELESS_SHARED and of and CS:Known(of) and CS:Out(of)) then
					mine[CuratorOctoFull.Length(mine) + 1] = { id = w.id, class = w.class, faction = w.faction, line = i, case = of or case }
				end
			end
		end
		if CuratorOctoFull.Length(mine) > 0 then
			return mine[random(CuratorOctoFull.Length(mine))]
		end
	end
	for _ = 1, 40 do
		local i = random(CuratorOctoFull.Length(WEAPONS))
		local known = {}
		for _, w in ipairs(WEAPONS[i]) do
			if Exists(w.id) then
				known[CuratorOctoFull.Length(known) + 1] = w
			end
		end
		if CuratorOctoFull.Length(known) > 0 then
			local w = known[random(CuratorOctoFull.Length(known))]
			return { id = w.id, class = w.class, faction = w.faction, line = i }
		end
	end
	local w = WEAPONS[1] and WEAPONS[1][1]
	return w and { id = w.id, class = w.class, faction = w.faction, line = 1 } or nil
end

-- (the author's tests: the weapon of legend the golden case of an edition would give, as its draw gives it; nothing kept)
function CS.TestWeapon(case, alone)
	CS:Take()
	return DrawWeapon(case, alone)
end

-- (1.15.0, his word: « créer des codes cadeaux ultra personnalisés en jeu ») What a gift code of the author gives (Gifts.lua):
-- keys of an edition; a card of a case, of an edition and a rank, that card (nil: one of its rank as a case gives it; a
-- priceless one: a weapon of legend as a case gives it), its finish ("thunder", "titan", nil), its grade (1 to 10; nil:
-- drawn as a case draws it), as one opened, its story a gift code (h "c"). The keys given, true; the card, its record.
function CS:AddKeys(case, n)
	n = floor(tonumber(n) or 0)
	local c = Db()
	if not c or n <= 0 or not self:Known(case) then
		return false
	end
	c.keys[case] = Int(c.keys[case]) + n
	ns.Fire("CASES_CHANGED")
	return true
end

-- (1.15.0, his word of November 12: « choisir le type de titanforged et aussi l'usure etc etc ») opts, of a gift code of
-- the author (Gifts.lua): { pt: its pattern, pf: a pattern of that family (Patterns.lua), mc: certified by a master of the
-- mages, ap: appraised, in its case (a titanforged one certified with it) }.
function CS:GiftCard(case, rank, entry, finish, grade, frost, opts)
	local c = Db()
	if not c or not self:Known(case) then
		return nil
	end
	self:Take()
	opts = type(opts) == "table" and opts or {}
	-- (1.16.0: the industrial rank, 0, of a case that has it)
	rank = max(CS.LowOf(case), min(self.TOP, floor(tonumber(rank) or 1)))
	local rec = { i = NextId(c), c = case, r = rank, t = Now(), h = "c", f = (finish == "thunder" or finish == "titan") and finish or nil }
	local P = ns.Patterns
	rec.pt = rec.f == "titan" and (PatternNo(opts.pt) or (opts.pf and P and P.DrawInFamily(opts.pf)) or DrawPattern()) or nil
	-- (1.15.0: frosted by Jaina, as much as said, an edition that has it only)
	rec.fz = FROST[case] and FrostNo(frost) or nil
	grade = floor(tonumber(grade) or 0)
	Hide(rec, (grade >= 1 and grade <= 10) and grade or (Roll(GRADES) or 5))
	if rank >= self.TOP then
		-- (1.15.1: a weapon of legend of this case only, as the author chose it)
		local w = DrawWeapon(case, true)
		if not w then
			return nil
		end
		rec.w, rec.l, rec.cl, rec.fa = w.id, w.line, w.class, w.faction
	else
		local list = ENTRIES[case][rank] or {}
		if entry then
			local known = false
			for _, e in ipairs(list) do
				known = known or e == entry
			end
			if not known then
				return nil
			end
			rec.e = entry
		elseif CuratorOctoFull.Length(list) > 0 then
			rec.e = list[random(CuratorOctoFull.Length(list))]
		else
			return nil
		end
	end
	-- (its certificate of the mages, its appraisal: as a master and the expert would have written them, nothing paid)
	if rec.f == "titan" and (opts.mc or opts.ap) then
		rec.tc = { t = Now(), m = 0 }
	end
	if opts.ap then
		self.AppraiseGift(rec)
	end
	c.won[CuratorOctoFull.Length(c.won) + 1] = rec
	ns.Fire("CASES_CHANGED")
	return rec
end

-- Whether a case of an edition can be opened now: nil, or why not ("none": no case, "key": no key, "closed"; 1.15.1,
-- "soon": its cases open from a moment to come, CS.OPENS).
function CS:CanOpen(case)
	case = case or self.EDITION
	if not ns.db or Closed() then
		return false, "closed"
	end
	if not self:Known(case) then
		return false, "case"
	end
	-- (1.14.0, after its test: a reroll opens no case, Reroll.lua)
	if ns.Reroll and ns.Reroll:NoOpening() then
		return false, "reroll"
	end
	if self:Count(case) <= 0 then
		return false, "none"
	end
	-- (1.15.1, his words of November 18: « ouvrir la caisse » not before December 1: kept, opened from then, with a key or
	-- the Master Key alike)
	if self:OpensLater(case) then
		return false, "soon"
	end
	if self:Keys(case) <= 0 and not MasterKey() then
		return false, "key"
	end
	return true
end

-- (1.15.3) The card a case of an edition gives, drawn whole: its rank (the luck of a gift with it), its finish, its pattern,
-- its frost, its grade, its weapon of legend or its card; a number of its own. CS:Open, and Second Chance drawing it
-- again (CS:Redraw). Nil and "case" when its rank holds nothing.
local function DrawCard(c, case)
	-- (1.15.0: a bonus of luck under way, Lucky) (1.16.0: the chances of its case, its own when it has them)
	local tier = Roll(Lucky(TiersOf(case))) or CS.LowOf(case)
	local rec = { i = NextId(c), c = case, r = tier, t = Now(), f = Roll(FINISHES) }
	-- (1.14.0: titanforged, its pattern)
	rec.pt = rec.f == "titan" and DrawPattern() or nil
	-- (1.15.0, his word: frosted by Jaina, one card in ten of a case that has it, whatever its finish)
	rec.fz = DrawFrost(case)
	-- (31 October, Card Sleeves, a talent of the Archivist: a grade better now and then)
	local g0 = Roll(GRADES) or 5
	if ns.Talents and ns.Talents.Sleeves then
		g0 = ns.Talents:Sleeves(g0) or g0
	end
	Hide(rec, g0)
	if tier >= CS.TOP then
		local w = DrawWeapon(case)
		if not w then
			tier = 1
			rec.r = 1
		else
			rec.w, rec.l, rec.cl, rec.fa = w.id, w.line, w.class, w.faction
			-- (1.15.1: a weapon of legend of another case, a card of its own collection, out of this one; frosted as the
			-- cards of its collection are, or never)
			rec.c = (w.case and CS:Known(w.case)) and w.case or case
			if rec.c ~= case then
				rec.fz = DrawFrost(rec.c)
			end
		end
	end
	if not rec.w then
		local list = ENTRIES[case][tier]
		if not (list and CuratorOctoFull.Length(list) > 0) then
			return nil, "case"
		end
		rec.e = list[random(CuratorOctoFull.Length(list))]
	end
	return rec
end

-- (the patch list, bug 8: Roni103#1646 lost a yellow weapon: the game stopped after its case opened, before it wrote the
-- save, the case came back closed, and opened again it gave another card) The card of a case opened is drawn from a
-- number the save gives for it (the collector's id, the edition, the cases of it opened before): opened again after a
-- crash, the same case gives the same card. Second Chance draws another one, from a number of its own (CS:Redraw): the
-- same again after a crash too.
local SEED_M = 2147483647
-- (a times b modulo SEED_M, exact in the numbers of Lua: a cut in two halves)
local function MulMod(a, b)
	local hi, lo = floor(a / 65536), CuratorOctoFull.Mod(a , 65536)
	return CuratorOctoFull.Mod(((CuratorOctoFull.Mod(hi * b , SEED_M)) * 65536 + lo * b) , SEED_M)
end

local function SeedOf(case, n)
	-- (the id of the save, made at its first load, and at once for one just emptied: Export.lua, E:Id; none, nil: the
	-- draw of the game, never a number shared by other saves)
	local cid = ns.Export and ns.Export.Id and ns.Export:Id()
	if type(cid) ~= "string" or cid == "" then
		return nil
	end
	local s = cid .. ":" .. tostring(case) .. ":" .. tostring(n)
	local h = 5381
	for i = 1, CuratorOctoFull.Length(s) do
		h = CuratorOctoFull.Mod((h * 33 + byte(s, i)) , SEED_M)
	end
	-- (squared three times: two cases in a row draw apart, as two cases of chance; else their cards came in a pattern)
	for _ = 1, 3 do
		h = CuratorOctoFull.Mod((MulMod(h, h) + 1013904223) , SEED_M)
	end
	return CuratorOctoFull.Mod(h , 2147483646) + 1
end

-- fn drawn with the draws of chance of that number (the minimal standard of Park and Miller, as above), the draw of the
-- game back after it.
local function Seeded(seed, fn, ...)
	if not seed then
		return fn(unpack(arg, 1, arg.n))
	end
	local saved = random
	local function Next()
		seed = CuratorOctoFull.Mod((seed * 16807) , 2147483647)
		return seed / 2147483647
	end
	for _ = 1, 4 do
		Next()
	end
	random = function(a, b)
		local u = Next()
		if not a then
			return u
		end
		if not b then
			a, b = 1, a
		end
		return a + floor(u * (b - a + 1))
	end
	local ok, r1, r2 = pcall(fn, unpack(arg, 1, arg.n))
	random = saved
	if not ok then
		error(r1, 0)
	end
	return r1, r2
end
CS.SeedOf, CS.Seeded = SeedOf, Seeded

-- A case of an edition opened: a case and a key go, its card is drawn and kept. What came (a copy of its record), else
-- nil and why ("none", "key", "guard", "closed", "case"). (1.15.3: many, one of several opened at once; Second Chance
-- draws again only the card of a case opened alone, CS:Redraw)
function CS:Open(case, many)
	case = case or self.EDITION
	local ok, why = self:CanOpen(case)
	if not ok then
		return nil, why
	end
	-- (1.14.0: the cards changed by another addon this session: the case and its key stay; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll(true) then
		return nil, "guard"
	end
	self:Take()
	local c = Db()
	-- (1.15.3: the passive Second Chance of 1.15.1 gone, a talent to use now: CS:Redraw) (bug 8: its number, the save's)
	local rec, bad = Seeded(SeedOf(case, Int(c.opened[case])), DrawCard, c, case)
	if not rec then
		return nil, bad
	end
	local tier = rec.r
	c.n[case] = Int(c.n[case]) - 1
	-- (1.14.0, Master Key: no key of the edition left, one of its keys of the day)
	local TL = ns.Talents
	if Int(c.keys[case]) <= 0 and MasterKey() then
		TL:Use("masterkey")
		rec.mk = true
	else
		c.keys[case] = Int(c.keys[case]) - 1
	end
	c.opened[case] = Int(c.opened[case]) + 1
	c.won[CuratorOctoFull.Length(c.won) + 1] = rec
	-- (1.15.3: the card Second Chance may draw again, the one just come out of a case opened alone; never kept in the save)
	CS.fresh = (not many) and { i = rec.i, case = case } or nil
	local st = ns.Stats()
	st.casesOpened = Int(st.casesOpened) + 1
	local out = Public(rec)
	-- (1.14.0, the Gambler: Kitty, rubies for each case opened; Till Money, a part of a key back for a card of the lowest
	-- rank)
	if TL and TL:Spec() == "gambler" then
		if TL:Has("kitty") then
			TL:Rubies(300 * TL:Rank("kitty"), "kitty")
		end
		if TL:Has("cashback") and tier == CS.LowOf(case) then
			TL:Rubies(math.floor(self:KeyPrice(case) * TL:V("cashback")), "cashback")
		end
	end
	ns.Fire("CASE_OPENED", case, Public(rec))
	ns.Fire("CASES_CHANGED")
	return out
end

-- (1.15.3, his words of November 23: Second Chance made a talent to use, Talents.lua) Whether the card of that number can
-- be drawn again now: the card just come out of a case opened alone, as it came (never appraised, sealed, certified, at
-- an enchanter nor restored), with a use of Second Chance left. True, else false and why ("closed", "card", "talent").
function CS:CanRedraw(id)
	if not ns.db or Closed() then
		return false, "closed"
	end
	local fresh = CS.fresh
	id = tonumber(id)
	if not (fresh and id and fresh.i == id) then
		return false, "card"
	end
	local _, w = Find(id)
	if not w or w.ap or w.aw ~= nil or w.sl or w.tc ~= nil or w.rr ~= nil or w.ce ~= nil or w.ca ~= nil then
		return false, "card"
	end
	local TL = ns.Talents
	if not (TL and TL.Charges and TL:Charges("second") > 0) then
		return false, "talent"
	end
	return true
end

-- The card just come out of a case drawn again whole (CS:CanRedraw): it goes, another card of the same case takes its
-- place (its rank, its card, its finish, its frost, its wear), the new one kept whatever it is; a use of Second Chance
-- spent. No case nor key goes, the case opened counts once; what counts the cards counts the new one in the place of
-- the one that went (CASE_REDRAWN). What came (a copy of its record), else nil and why ("closed", "card", "talent",
-- "guard", "case").
function CS:Redraw(id)
	local ok, why = self:CanRedraw(id)
	if not ok then
		return nil, why
	end
	-- (1.14.0: the cards changed by another addon this session; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll(true) then
		return nil, "guard"
	end
	self:Take()
	local c = Db()
	local at, old = Find(id)
	local case = CS.fresh.case
	-- (bug 8: a number of its own, after the case opened: drawn again after a crash, the same card again)
	local rec, bad = Seeded(SeedOf(case .. "/second", Int(c.opened[case])), DrawCard, c, case)
	if not (rec and at and old) then
		return nil, bad or "card"
	end
	if not ns.Talents:Charge("second") then
		return nil, "talent"
	end
	-- (opened with the Master Key, as the one it replaces)
	rec.mk = old.mk
	c.won[at] = rec
	CS.fresh = { i = rec.i, case = case }
	local st = ns.Stats()
	st.secondChance = Int(st.secondChance) + 1
	ns.Fire("CASE_REDRAWN", case, Public(old), Public(rec))
	ns.Fire("CASES_CHANGED")
	return Public(rec)
end

-------------------------------------------------------------------------------
-- (1.14.0, after its first test) The expertise of a card of a case, at a banker (Expertise.lua)
-------------------------------------------------------------------------------
-- the price of an appraisal of a card of each rank: the price of the expert for the rarity of the albums so placed
-- (Expertise.lua: E.PRICE; a rare card of a case as an uncommon card of the albums, a priceless one as a mythic one)
CS.APPRAISE = { 2, 3, 4, 5, 6 }
-- (1.16.0: the industrial rank, as a common card)
CS.APPRAISE[0] = 1

-- The price of an appraisal of a card won (its rank; the talents of the expertise may lower it: Rubies.lua).
function CS:AppraisePrice(w)
	local E = ns.Expertise
	local base = (E and E.PRICE and E.PRICE[self.APPRAISE[tonumber(w and w.r) or 1] or 2]) or 800
	return (ns.Rubies and ns.Rubies.Price) and ns.Rubies:Price(base, "expertise") or base
end

-- Whether a card won can be appraised now: true, or false and why ("closed", "card": none of that number, "done":
-- appraised already, "away": at an enchanter, "cert": titanforged, not certified by a master of the mages (Mages.lua),
-- "bank": not at a banker, "rubies").
function CS:CanAppraise(id)
	if not ns.db or Closed() then
		return false, "closed"
	end
	local _, w = Find(id)
	if not w then
		return false, "card"
	end
	-- (1 November: at an enchanter)
	if type(w.aw) == "table" then
		return false, "away"
	end
	if w.ap then
		return false, "done"
	end
	-- (1 November, his word: a titanforged card, its certificate of a master of the mages first, Mages.lua)
	if ns.Mages and ns.Mages.Needs(w, true) then
		return false, "cert"
	end
	local E = ns.Expertise
	if not (E and E:AtBank()) then
		return false, "bank"
	end
	if not (ns.Rubies and ns.Rubies:Has(self:AppraisePrice(w))) then
		return false, "rubies"
	end
	return true
end

-- A number of certificate for a card won (its number and the moment: eight digits).
local function CertFor(w)
	local h = 11
	local s = "case:" .. tostring(w.i) .. ":" .. tostring(Now())
	for i = 1, CuratorOctoFull.Length(s) do
		h = CuratorOctoFull.Mod((h * 31 + byte(s, i)) , 99999989)
	end
	return CuratorOctoFull.Mod((h + random(0, 9999)) , 100000000)
end

-- (1.15.0) A card given appraised by a gift code of the author (CS:GiftCard): as CS:Appraise does it, nothing paid,
-- nothing counted (the expert did not appraise it for the player).
function CS.AppraiseGift(w)
	local E = ns.Expertise
	local g = Grade(w)
	if not tonumber(w.wv) then
		w.wv = WearSeed(w)
	end
	local marks = MarksOf(w, g, w.wv)
	w.g, w.q = g, nil
	w.ap = true
	w.m = E and E.EncodeMarks and E.EncodeMarks(marks) or nil
	w.ce = CertFor(w)
	w.at = Now()
	return w
end

-- A card won appraised: its rubies paid, the grade it came with told (never drawn again), its four marks and its
-- certificate printed, in its case. What came: a copy of its record (and price), else nil and why (as CanAppraise,
-- "guard").
function CS:Appraise(id)
	local ok, why = self:CanAppraise(id)
	if not ok then
		return nil, why
	end
	-- (1.14.0: the cards changed by another addon this session: nothing paid, nothing appraised; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll(true) then
		return nil, "guard"
	end
	local _, w = Find(id)
	local price = self:AppraisePrice(w)
	local paid, err = ns.Rubies:Spend(price, "expertise")
	if not paid then
		return nil, err
	end
	local E = ns.Expertise
	local g = Grade(w)
	-- (31 October: the marks its wear shows, exactly; its seed first, for a card of before)
	if not tonumber(w.wv) then
		w.wv = WearSeed(w)
	end
	local marks = MarksOf(w, g, w.wv)
	-- (1 November: restored at an enchanter, its true marks as his work left them, Restore.lua: told now)
	local hm = type(w.hm) == "string" and E and E.DecodeMarks and E.DecodeMarks(Veil(w.hm, w.wv, true)) or nil
	if ValidMarks(hm) then
		marks = hm
	end
	-- (28 November: only taken out of its case since its last appraisal, CS:Crack: back in a case as it was, its marks
	-- kept with it; that appraisal counts for no achievement)
	local last = type(w.rr) == "table" and w.rr[CuratorOctoFull.Length(w.rr)] or nil
	local again = tonumber(w.ca) ~= nil and not (type(last) == "table" and (tonumber(last[1]) or 0) > tonumber(w.ca))
	w.ca = nil
	w.hm = nil
	w.g, w.q = g, nil
	w.ap = true
	w.m = E and E.EncodeMarks and E.EncodeMarks(marks) or nil
	w.ce = CertFor(w)
	w.at = Now()
	local st = ns.Stats()
	if not again then
		st.appraised = Int(st.appraised) + 1
		if g >= 10 then
			-- (a card restored before: its 10 is not of nature)
			if type(w.rr) == "table" and CuratorOctoFull.Length(w.rr) > 0 then
				st.restored10 = Int(st.restored10) + 1
			else
				st.grade10 = Int(st.grade10) + 1
			end
		end
	end
	local out = Copy(w)
	out.price = price
	ns.Fire("CASE_APPRAISED", out)
	ns.Fire("CASES_CHANGED")
	if ns.Achievements and ns.Achievements.Queue then
		ns.Achievements:Queue()
	end
	return out
end

-- (28 November, his words: « Faut un bouton pour retirer la case de protection avec la note! ») A card won taken out of its
-- case, as an enchanter opens it (Restore.lua: R:RestoreCase), anywhere, for nothing: its appraisal no more, its grade
-- hidden again; its marks as they were printed kept with it, veiled (hm), and when it came out (ca): appraised again at
-- a banker, it goes back in a case as it was (CS:Appraise). Whether it can be now: true, or false and why ("closed",
-- "card", "case": not in its case, "away": at an enchanter).
function CS:CanCrack(id)
	if not ns.db or Closed() then
		return false, "closed"
	end
	local _, w = Find(id)
	if not w then
		return false, "card"
	end
	if not w.ap then
		return false, "case"
	end
	if type(w.aw) == "table" then
		return false, "away"
	end
	return true
end

-- Taken out of its case: a copy of its record, else nil and why (as CS:CanCrack).
function CS:Crack(id)
	local ok, why = self:CanCrack(id)
	if not ok then
		return nil, why
	end
	local _, w = Find(id)
	local g = Grade(w)
	local E = ns.Expertise
	local m = E and E.DecodeMarks and E.DecodeMarks(w.m) or nil
	if ValidMarks(m) and tonumber(w.wv) then
		w.hm = Veil(w.m, w.wv, false)
	end
	w.ap, w.m, w.ce, w.at = nil, nil, nil, nil
	Hide(w, g)
	w.ca = Now()
	ns.Fire("CASES_CHANGED")
	ns.Fire("CHANGED")
	return Copy(w)
end

-------------------------------------------------------------------------------
-- (1.14.0, after its first test) The contracts of the cards of the cases: between them only
-------------------------------------------------------------------------------
-- the cards a contract takes, the rank it gives at most (covert: a priceless card comes out of a case only)
CS.CONTRACT = 10
CS.CONTRACT_TOP = 4

-- Whether these cards won (their numbers) make a contract: true and their rank, or false and why ("closed", "count":
-- not CS.CONTRACT of them, "card": one is not won (or twice), "rank": not all of one rank, "top": a rank no contract
-- goes past; 1.14.0, after its test, his word: "reroll", this character is one, Reroll.lua: RR:Blocks).
function CS:CanContract(ids)
	if not ns.db or Closed() then
		return false, "closed"
	end
	if ns.Reroll and ns.Reroll:Blocks("contracts") then
		return false, "reroll"
	end
	if type(ids) ~= "table" or CuratorOctoFull.Length(ids) ~= self.CONTRACT then
		return false, "count"
	end
	local seen, rank = {}, nil
	for _, id in ipairs(ids) do
		local _, w = Find(id)
		if not w or seen[w.i] then
			return false, "card"
		end
		seen[w.i] = true
		-- (1.14.0: a card bought at the Bourse waits its quarantine: Market.lua; 1 November: at an enchanter, Restore.lua;
		-- 1.15.0: one that came in a trade waits its own, Trade.lua)
		local held = CS.Held(w)
		if held then
			return false, held
		end
		local r = tonumber(w.r) or 0
		if rank and r ~= rank then
			return false, "rank"
		end
		rank = r
	end
	if not rank or rank + 1 > self.CONTRACT_TOP then
		return false, "top"
	end
	return true, rank
end

-- What a contract of that rank may give (case: of that edition; nil: the edition of now): the entries of the next rank.
function CS:Outcomes(rank, case)
	local e = ENTRIES[case or self.EDITION]
	return e and e[(tonumber(rank) or 0) + 1] or {}
end

-- A contract signed: the cards given go, one of the next rank comes (its edition: one of theirs, as many chances as
-- cards of it; its card among those of that rank of its edition; its grade the mean of theirs; its finish drawn as a case
-- draws it). What came: a copy of its record, else nil and why (as CanContract, "guard").
function CS:Contract(ids)
	local ok, rank = self:CanContract(ids)
	if not ok then
		return nil, rank
	end
	-- (1.14.0: the cards changed by another addon this session: nothing given, nothing comes; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll(true) then
		return nil, "guard"
	end
	self:Take()
	local c = Db()
	local given, sum = {}, 0
	local gone = {}
	-- (31 October, the contracts redone: every card given appraised, the one that comes appraised too: the clause of the
	-- experts)
	local certified = CuratorOctoFull.Length(ids) > 0
	for _, id in ipairs(ids) do
		local _, w = Find(id)
		given[CuratorOctoFull.Length(given) + 1] = w
		gone[w.i] = true
		sum = sum + Grade(w)
		if not w.ap then
			certified = false
		end
	end
	local from = given[random(CuratorOctoFull.Length(given))]
	local list = ENTRIES[from.c] and ENTRIES[from.c][rank + 1]
	if not (list and CuratorOctoFull.Length(list) > 0) then
		return nil, "top"
	end
	local rec = { i = NextId(c), c = from.c, r = rank + 1, e = list[random(CuratorOctoFull.Length(list))], t = Now(), h = "k", f = Roll(FINISHES) }
	rec.pt = rec.f == "titan" and DrawPattern() or nil
	-- (1.15.0: its frost drawn as a case draws it, its edition's)
	rec.fz = DrawFrost(from.c)
	local g = max(1, min(10, floor(sum / CuratorOctoFull.Length(given) + 0.5)))
	-- (31 October, Fine Print, a talent of the Smuggler: a step better than their average now and then)
	if g < 10 and ns.Talents and ns.Talents.FinePrint and ns.Talents:FinePrint() then
		g = g + 1
	end
	Hide(rec, g)
	if certified then
		local E = ns.Expertise
		rec.wv = WearSeed(rec)
		rec.g, rec.q, rec.ap = g, nil, true
		rec.m = E and E.EncodeMarks and E.EncodeMarks(MarksOf(rec, g, rec.wv)) or nil
		rec.ce = CertFor(rec)
		rec.at = Now()
		-- (1 November: titanforged, appraised only with its certificate of the mages, Mages.lua: the contract of experts
		-- writes it too)
		if rec.f == "titan" then
			rec.tc = { t = rec.at, m = 0 }
		end
		if ns.GradeTold then
			ns.GradeTold(g)
		end
	end
	local keep = {}
	for _, w in ipairs(c.won) do
		if not (type(w) == "table" and gone[w.i]) then
			keep[CuratorOctoFull.Length(keep) + 1] = w
		end
	end
	keep[CuratorOctoFull.Length(keep) + 1] = rec
	c.won = keep
	local st = ns.Stats()
	st.caseContracts = Int(st.caseContracts) + 1
	local out = Public(rec)
	local copies = {}
	for i, w in ipairs(given) do
		copies[i] = Public(w)
	end
	ns.Fire("CASE_CONTRACT", Public(rec), copies)
	ns.Fire("CASES_CHANGED")
	return out
end

-------------------------------------------------------------------------------
-- (1.14.0) The Bourse Gentepression (Market.lua): the cases and the cards of the cases that leave or come as they are
-------------------------------------------------------------------------------
-- Cases of an edition out of those to open (n below 0) or back among them, as they are: no drop counted. False when
-- there are not so many to take.
function CS:Move(case, n)
	n = floor(tonumber(n) or 0)
	local c = Db()
	if not c or n == 0 or not self:Known(case) then
		return false
	end
	if n < 0 and Int(c.n[case]) < -n then
		return false
	end
	local v = Int(c.n[case]) + n
	c.n[case] = v > 0 and v or nil
	ns.Fire("CASES_CHANGED")
	return true
end

-- (1.14.0, a player's word) Keys of an edition out (n below 0: sold to the reseller, Reseller.lua) or in. False when
-- there are not so many to take.
function CS:MoveKeys(case, n)
	n = floor(tonumber(n) or 0)
	local c = Db()
	if not c or n == 0 or not self:Known(case) then
		return false
	end
	if n < 0 and Int(c.keys[case]) < -n then
		return false
	end
	local v = Int(c.keys[case]) + n
	c.keys[case] = v > 0 and v or nil
	ns.Fire("CASES_CHANGED")
	return true
end

-- A card won out of the collection: its record, the save's own, out of the list (nil: none of that number).
function CS:TakeWon(id)
	local c = Db()
	local i, w = Find(id)
	if not (c and i) then
		return nil
	end
	CuratorOctoFull.Remove(c.won, i)
	ns.Fire("CASES_CHANGED")
	return w
end

-- A card won back as it was (its record: its number kept, the next ones after it). False when that number is there.
function CS:PutWon(rec)
	local c = Db()
	if not (c and type(rec) == "table" and type(rec.i) == "number") or Find(rec.i) then
		return false
	end
	c.won[CuratorOctoFull.Length(c.won) + 1] = rec
	c.next = max(floor(tonumber(c.next) or 1), rec.i + 1)
	ns.Fire("CASES_CHANGED")
	return true
end

-- (1.14.0) How a card of a case came, in words: an exchange contract, the Bourse, else a case.
function CS.How(w)
	local L = ns.L
	if w and w.h == "k" then
		return L["From an exchange contract"]
	elseif w and w.h == "m" then
		return L["Bought at the Exchange"]
	elseif w and w.h == "c" then
		-- (1.15.0: a gift code of the author, CS:GiftCard)
		return L["From a gift code"]
	elseif w and w.h == "t" then
		-- (1.15.0: a trade with another player, Trade.lua)
		return L["From a trade"]
	end
	return L["Out of a case"]
end

-- (1.15.0, his word of November 12, 23 h 41) Why a card won cannot leave now (nil: it can): "market" (bought at the
-- Bourse, its quarantine: mq), "locked" (came in a trade, its quarantine: tq, Trade.lua), "away" (at an enchanter,
-- Restore.lua).
function CS.Held(w)
	if type(w) ~= "table" then
		return "card"
	end
	local now = Now()
	if w.mq and (tonumber(w.mq) or 0) > now then
		return "market"
	end
	if w.tq and (tonumber(w.tq) or 0) > now then
		return "locked"
	end
	if type(w.aw) == "table" then
		return "away"
	end
	return nil
end

-- (1.15.0) A card won back as it was, its number kept (CS:PutWon); that number taken meanwhile: another of here.
function CS:PutBack(rec)
	if type(rec) ~= "table" then
		return false
	end
	if self:PutWon(rec) then
		return true
	end
	local c = Db()
	if not c then
		return false
	end
	-- (its grade hidden with its number: hidden again with the new one)
	local g = Grade(rec)
	rec.i = NextId(c)
	if not rec.ap and rec.q ~= nil then
		Hide(rec, g)
	end
	return self:PutWon(rec)
end

-- The true grade of a card won (its record, the save's own): what travels with it to the market, never shown there
-- before it is appraised.
function CS.TrueGrade(rec)
	return Grade(rec)
end

-- A card of a case come from the Bourse (it: { edition, rank, entry or weapon = { item, line, cls, side }, f = nil,
-- "thunder" or "titan", fz = its frost or nil, grade, ap = { m, ce, at } or nil, ot, oh }): a number of here, its grade
-- hidden again with it (appraised: as it was told), "m" as how it came, where it came from first kept (ot, oh). Its
-- record (the save's own). (1.15.0, his word of November 12, 23 h 41: « les cartes des caisses échangeable oui »: how,
-- "t" a trade, Trade.lua.)
local function Build(it, how, i)
	local rec = { i = i, c = it.edition, r = it.rank, t = Now(), h = how or "m", f = it.f, ot = it.ot, oh = it.oh }
	-- (1.14.0: titanforged, the pattern it had; none told, one of here)
	if rec.f == "titan" then
		rec.pt = PatternNo(it.pt) or DerivedPattern(rec)
	end
	-- (1.15.0: frosted by Jaina, as much as it was; an edition that has it only)
	rec.fz = FROST[rec.c] and FrostNo(it.fz) or nil
	if it.weapon then
		rec.w, rec.l = it.weapon.item, it.weapon.line
		rec.cl = (it.weapon.cls ~= nil and it.weapon.cls ~= "") and it.weapon.cls or nil
		rec.fa = (it.weapon.side ~= nil and it.weapon.side ~= "") and it.weapon.side or nil
	else
		rec.e = it.entry
	end
	if it.ap then
		rec.ap, rec.g, rec.m, rec.ce, rec.at = true, max(1, min(10, floor(tonumber(it.grade) or 5))), it.ap.m, it.ap.ce, it.ap.at
	else
		-- (its grade as it is: hidden once it is kept, CS:Receive)
		rec.g = max(1, min(10, floor(tonumber(it.grade) or 5)))
	end
	-- (1 November, his word: the very same card at its buyer's: restored, what the enchanter did to it, Wear.lua: its
	-- marks of then and after veiled by its seed, the same here, made of what never changes of it)
	local x = it.wear and ns.Wear and ns.Wear.Unpack and ns.Wear.Unpack(it.wear, true)
	if x then
		rec.w0, rec.wx, rec.wa, rec.hm = x.w0, x.wx, x.wa, x.hm
		rec.wv = WearSeed(rec)
	end
	-- (1 November, his idea: titanforged, its certificate of a master of the mages with it, Mages.lua)
	local tc = it.tc and rec.f == "titan" and ns.Mages and ns.Mages.Unpack(it.tc)
	if tc then
		rec.tc = tc
	end
	return rec
end

function CS:Receive(it, how)
	local c = Db()
	if not (c and type(it) == "table" and self:Known(it.edition)) then
		return nil
	end
	local rec = Build(it, how, NextId(c))
	if not rec.ap then
		Hide(rec, rec.g)
	end
	c.won[CuratorOctoFull.Length(c.won) + 1] = rec
	ns.Fire("CASES_CHANGED")
	return rec
end

-- (1.15.0) A card of a case as it would come (it: as CS:Receive takes it), to be shown before it comes (a trade not made
-- yet, UI/Social.lua): its record, kept nowhere, no number of here.
function CS.Shown(it)
	if type(it) ~= "table" or not (ns.Crates and ns.Crates[it.edition]) then
		return nil
	end
	return Build(it, "t", nil)
end


-- Recur the existing Winter Veil 1 acquisition season; saved stock and keys
-- keep their original opening rules. December/January Paris time is UTC+1.
function CS:WinterWindow(now)
    local Q = ns.Quests
    if not (Q and Q.CivilFromDays and Q.DaysFromCivil and Q.ParisOffset) then return nil end
    now = now or self:Moment()
    local year, month = Q.CivilFromDays(math.floor((now + Q.ParisOffset(now)) / 86400))
    if month == 1 then year = year - 1 end
    local first = Q.DaysFromCivil(year, 12, 1) * 86400 + 4 * 3600
    local last = Q.DaysFromCivil(year + 1, 1, 2) * 86400 + 4 * 3600
    if now >= first and now < last then return { first, last } end
end

local originalEra = CS.Era
local outside = {}
function CS:Era(now)
    now = now or self:Moment()
    if self:WinterWindow(now) then return self.ERAS[2] end
    local era = originalEra(self, now)
    if not outside[era] then
        local copy = {}
        for key, value in pairs(era) do copy[key] = value end
        copy.drops = {}
        for _, drop in ipairs(era.drops or {}) do
            if drop.case ~= "veil1" then copy.drops[CuratorOctoFull.Length(copy.drops) + 1] = drop end
        end
        outside[era] = copy
    end
    return outside[era]
end

local limitedOver = CS.LimitedOver
function CS:LimitedOver(case)
    case = case or self.EDITION
    if case == "veil1" then return self:Moment() >= self.SWITCH and self:WinterWindow() == nil end
    return limitedOver(self, case)
end

-- Direct natural awards (weekly quests, stamps, bosses) also obey the season.
local chance = CS.Chance
function CS:Chance(p, how, tries, case, account)
    if (case or self.EDITION) == "veil1" and not self:WinterWindow() then return 0 end
    return chance(self, p, how, tries, case, account)
end
CS:Refresh()

local give = CS.Give
function CS:Give(how, n, case, account)
    if (case or self.EDITION) == "veil1" and not self:WinterWindow() then return false end
    return give(self, how, n, case, account)
end
local roll, gift, claimed = CS.Roll, CS.Gift, CS.Claimed
function CS:Roll(what, how, tries, account)
    self:Refresh()
    return roll(self, what, how, tries, account)
end
function CS:Gift(what, how, times, account)
    self:Refresh()
    return gift(self, what, how, times, account)
end
function CS:Claimed(n, week, how, own)
    self:Refresh()
    return claimed(self, n, week, how, own)
end

local whereFrom = CS.WhereFrom
function CS:WhereFrom(case)
    if (case or self.EDITION) == "veil1" and not self:WinterWindow() then
        if ns.locale == "frFR" then
            return "Disponible chaque année du 1er décembre à 5 h au 2 janvier à 5 h (heure de Paris). Les caisses et clés déjà possédées restent utilisables."
        end
        return "Available each year from December 1 at 05:00 until January 2 at 05:00 (Paris time). Owned cases and keys remain usable."
    end
    return whereFrom(self, case)
end
