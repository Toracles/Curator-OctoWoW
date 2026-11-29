-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-- What the draws use, taken as this file loads (as Cases.lua takes them): a function of the game put in its place later
-- (a /run, another addon) changes nothing here.
local ipairs, pairs, type, tonumber, tostring = ipairs, pairs, type, tonumber, tostring
local floor, max, min = math.floor, math.max, math.min
local random
do
	local r = math.random
	if type(r) == "function" and (not issecurevariable or issecurevariable(math, "random")) then
		random = r
	else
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

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 23, 16 h 53: « Créer un "Souvenir Packages" ouvrable sans clé ! », « dedans je vais
-- mettre 5/6/7 collection en même temps », « chaque carte sera notée "Souvenir" avec la date du stream ») The souvenir
-- packages of the lives of Hudson on Twitch, as the souvenir packages of CS2: a drop of a live (the website, its page
-- /drops: lib/twitch/drops.ts) is a package of the month of that live, opened without a key; one card in it.
-- * What it holds: the cards of the collections the author chose for that month (his Atelier, its tab « Paquets
--   souvenir »; 5 to 7 of them, then as many as he wants: albums of the zones, the dungeons and the raids, collections
--   of the cases), carried by
--   the gift code of the drop with the date of the live (Gifts.lua: the line "souvenir"); and his own card, the card of
--   the streamer (17 h 03: « je veux créer ma carte de streameur »), in every package, at the Secret grade.
-- * Its grades and their chances (17 h 17, his words): Consumer, grey, 80 %; Industrial, light blue, 16 %; Rare, dark
--   blue, 3.2 %; Restricted, purple, 0.64 %; Classified, pink, 0.128 %; Covert (Secret), red, 0.0256 %. No priceless
--   card (« En vrai pas de carte inestimable. Juste carte secrète »). A card of an album has the grade of its rarity
--   (common Consumer, uncommon Industrial, rare Rare, epic Restricted, legendary Classified), a card of a case the grade
--   of its rank (its priceless weapons out). (November 24, 0 h 01, his words: « les mythiques des album et les secrete
--   des collection vont dans la rareté Classifié »: the mythic cards of the albums and the covert ones of the cases are
--   Classified; Covert, the card of the streamer alone.) A grade the collections of the package have no card of gives
--   way to the one under it, else to the one over it.
-- * Every card titanforged (« toutes les cartes seront à coup sûr des Forgé par les titans »), its pattern drawn
--   (Patterns.lua), the date of the live on it: the souvenir of that live, its own (a copy each, never another's).
-- * Its own: a card of a souvenir unlocks no album and counts in none, as a card of a case (its own list, here).
-- * (November 24, 3 h 27, his words: « Il faut ajouter le float! (L'usure) sur ces cartes là aussi! Car elles seront
--   gradable via la banque! », « les cartes souvenir, elles sont déjà certifié par un mage (Tu metteras un mage random du
--   jeu) », « Elles ne peuvent pas etre aussi restauré », « Les cartes souvenir ne peuvent pas etre dans le contrat
--   d'échange ») Its condition as a card of a case has one (below: SV.Fresh), its certificate of a master of the mages
--   given with it, appraised at a banker as a card of a case is (SV:Appraise); never restored, never in a contract (the
--   contracts of the souvenirs of before are no more).
-- What is kept, under the seal of the save: db.souvenirs = { packs = { { i = its number, d = the day of the live
-- (YYYYMMDD), c = its collections (their keys, in a word: "tanaris,paladin1,barrens"), t = when it came, h = how ("c" a
-- gift code, "x" the author), id = the id of its code } ... }, won = { { i = its number, d = the day of its live, s =
-- its collection (an album, a case, "hudson"), e = its card (the key of an album card "c<npc>", the entry of a case,
-- "hudson"), g = its grade (1 to 6), pt = its pattern, t = when it came out, h = how ("p" a package; "k" a contract of
-- before), q = its condition hidden (SV.Hide), tc = its certificate of the mages ({ t, m }: Mages.lua), ap = appraised
-- (ag its condition told, m its marks, ce the number of the expert's certificate, at when) } ... }, next = the next
-- number, opened }.
-------------------------------------------------------------------------------
local SV = {}
ns.Souvenirs = SV

-- the grades, from the most common: their words, their colours (those of CS2), their chances
SV.GRADES = {
	-- (28 November, his words: « Common = Basic »: the lowest grade, Basic; its key kept, the saves write the grade by its
	-- number)
	{ key = "consumer", label = "Basic", color = { 176 / 255, 195 / 255, 217 / 255 }, odds = 0.8 },
	{ key = "industrial", label = "Industrial", color = { 94 / 255, 152 / 255, 217 / 255 }, odds = 0.16 },
	{ key = "rare", label = "Rare", color = { 75 / 255, 105 / 255, 1 }, odds = 0.032 },
	{ key = "restricted", label = "Restricted", color = { 136 / 255, 70 / 255, 1 }, odds = 0.0064 },
	{ key = "classified", label = "Classified", color = { 211 / 255, 44 / 255, 230 / 255 }, odds = 0.00128 },
	{ key = "covert", label = "Covert", color = { 235 / 255, 75 / 255, 75 / 255 }, odds = 0.000256 },
}
SV.TOP = CuratorOctoFull.Length(SV.GRADES)
-- the draw: the rarest first (the rest of the chances, the common one)
local ODDS = {}
for g = SV.TOP, 2, -1 do
	ODDS[CuratorOctoFull.Length(ODDS) + 1] = { g, SV.GRADES[g].odds }
end
SV.ODDS = ODDS
-- (November 24, 3 h 27) The condition of a souvenir: drawn as the grade of a card of a case (Wear.lua: W.CASE_ODDS, set on
-- Expertise.lua, both loaded before this file), taken as this file loads. The masters of the mages who certify it, one of
-- them drawn for each (Data/Trainers.lua), in their order.
local CONDITIONS = {}
for i, o in ipairs((ns.Expertise and (ns.Expertise.CASE_ODDS or ns.Expertise.ODDS)) or { { 8, 1 } }) do
	CONDITIONS[i] = { o[1], o[2] }
end
local MASTERS = {}
for npc in pairs(ns.MAGE_MASTERS or {}) do
	MASTERS[CuratorOctoFull.Length(MASTERS) + 1] = npc
end
table.sort(MASTERS)
-- (28 November, his words: « j'aimerai avoir zero restriction de combien d'album et de case je peux mettre de dans avec
-- l'atelier ») The collections of a package: as many as there are (80 on November 28: 77 albums and 3 cases), SV.MAX a
-- bound only against a damaged word; their word (their keys and their commas: 716 letters for all of them on November
-- 28) at most SV.WORD_MAX letters (before: 7 collections, 200 letters).
SV.MAX = 999
SV.WORD_MAX = 2000
-- the card of the streamer: his collection and his card, its grade
SV.HUDSON = "hudson"
SV.HUDSON_NPC = 9600001
-- (28 November, his words: « y'a des cartes hudson qui ont été drop avec un taux de drop trop haut (10%) je veux que c'est
-- carte soit mis en qualité Industriel. Puis la nouvelle carte Hudson soit en secret ») Two cards of the streamer: the one
-- of before (SV.HUDSON, the one 1.15.6 gave one package in twenty), Industrial wherever it is, whatever a Curator of
-- before wrote of it; the new one, a card of its own (SV.HUDSON_SECRET), Covert, as rare as the Covert grade of a
-- package. Neither drawn at another grade.
SV.HUDSON_SECRET = "hudson2"
SV.HUDSON_OLD_GRADE = 2
function SV.HudsonGrade(e)
	if e == SV.HUDSON_SECRET then
		return SV.TOP
	elseif e == SV.HUDSON then
		return SV.HUDSON_OLD_GRADE
	end
	return nil
end
-- (a card of an album: its grade by its rarity; a card of a case: by its rank, 0 the industrial one. November 24: the
-- mythic cards of the albums and the covert ones of the cases, Classified; Covert, the streamer's alone)
SV.OF_RARITY = { 1, 2, 3, 4, 5, 5 }
SV.OF_RANK = { [0] = 2, 3, 4, 5, 5 }
-- the packages and the cards kept, at most (the save stays light)
SV.MAX_PACKS = 999
SV.MAX_WON = 5000

local function Now()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end

local function Int(v)
	v = floor(tonumber(v) or 0)
	return v > 0 and v or 0
end

-------------------------------------------------------------------------------
-- The day of a live, its month
-------------------------------------------------------------------------------
-- A day of a live (YYYYMMDD), whole and real (2026 to 2099), else nil.
local MDAYS = { 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }
function SV.Day(d)
	d = tonumber(d)
	if not d or d ~= floor(d) then
		return nil
	end
	local y, m, day = floor(d / 10000), CuratorOctoFull.Mod(floor(d / 100) , 100), CuratorOctoFull.Mod(d , 100)
	if y < 2026 or y > 2099 or m < 1 or m > 12 or day < 1 or day > MDAYS[m] then
		return nil
	end
	if m == 2 and day == 29 and not (CuratorOctoFull.Mod(y , 4) == 0 and (CuratorOctoFull.Mod(y , 100) ~= 0 or CuratorOctoFull.Mod(y , 400) == 0)) then
		return nil
	end
	return d
end

-- its month (YYYYMM)
function SV.Month(d)
	return floor((tonumber(d) or 0) / 100)
end

SV.MONTHS = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October",
	"November", "December" }

-- "November 2026", in the language of the player
function SV.MonthText(m)
	m = tonumber(m) or 0
	local y, mo = floor(m / 100), CuratorOctoFull.Mod(m , 100)
	return string.format(L["%s %d"], L[SV.MONTHS[mo] or "?"], y)
end

-- "23/11/2026" (as the dates of the game are written in the language of the player)
function SV.DateText(d)
	d = tonumber(d) or 0
	local y, m, day = floor(d / 10000), CuratorOctoFull.Mod(floor(d / 100) , 100), CuratorOctoFull.Mod(d , 100)
	local fmt = L["%m/%d/%Y"]
	return (string.gsub(fmt, "%%([dmY])", function(k)
		return (k == "d" and string.format(("%02d"), day)) or (k == "m" and string.format(("%02d"), m)) or tostring(y)
	end))
end

-- The days since January 1, 1970 of a day of the calendar.
local function DaysOf(y, m, d)
	y = m <= 2 and y - 1 or y
	local era = floor(y / 400)
	local yoe = y - era * 400
	local doy = floor((153 * (CuratorOctoFull.Mod((m + 9) , 12)) + 2) / 5) + d - 1
	return era * 146097 + yoe * 365 + floor(yoe / 4) - floor(yoe / 100) + doy - 719468
end

-- The last Sunday of a month of 31 days at 1 h UTC (the summer time of Paris begins and ends then, as in all Europe).
local function LastSunday(y, m)
	local days = DaysOf(y, m, 31)
	return (days - CuratorOctoFull.Mod((days + 4) , 7)) * 86400 + 3600
end

-- The day of a moment of the server, as the website takes it (the time of Paris, its summer time too: lib/souvenirs.ts),
-- YYYYMMDD.
function SV.DayOf(t)
	t = tonumber(t) or Now()
	local okY, ys = pcall(date, "!%Y", t)
	local y = tonumber(okY and ys or nil) or 2026
	local summer = t >= LastSunday(y, 3) and t < LastSunday(y, 10)
	local ok, s = pcall(date, "!%Y%m%d", t + (summer and 7200 or 3600))
	return tonumber(ok and s or nil)
end

-------------------------------------------------------------------------------
-- What a package holds
-------------------------------------------------------------------------------
-- A collection a package can hold: an album (not the Hardcup Saison 3 nor an album of an event), a case (Cases.lua).
local function Album(key)
	local s = ns.SeriesByKey and ns.SeriesByKey(key)
	if s and s.list and not s.limited and not s.event then
		return s
	end
	return nil
end
SV.Album = Album

local function CaseKnown(key)
	local CS = ns.Cases
	return CS ~= nil and CS:Known(key) and CS.Entries ~= nil and CS.Entries(key) ~= nil
end

function SV.Known(key)
	return type(key) == "string" and (Album(key) ~= nil or CaseKnown(key))
end

-- The collections of a package, from their word ("tanaris,paladin1"): their keys, each once, 1 to SV.MAX; nil and why
-- ("version": one this version does not know, "damaged").
function SV.Recipe(word)
	if type(word) ~= "string" or word == "" or CuratorOctoFull.Length(word) > SV.WORD_MAX or not CuratorOctoFull.Match(word, "^[%w,]+$") then
		return nil, "damaged"
	end
	local out, seen = {}, {}
	for k in CuratorOctoFull.Gmatch((word .. ","), "([^,]*),") do
		if k == "" or seen[k] then
			return nil, "damaged"
		end
		seen[k] = true
		if not SV.Known(k) then
			return nil, "version"
		end
		out[CuratorOctoFull.Length(out) + 1] = k
	end
	if CuratorOctoFull.Length(out) < 1 or CuratorOctoFull.Length(out) > SV.MAX then
		return nil, "damaged"
	end
	return out
end

-- The collections of a word this version can show: all of them, else those it knows (one of a version after it left
-- out), each once, SV.MAX at most; nil: none.
function SV.KnownOf(word)
	local keys = SV.Recipe(word)
	if keys then
		return keys
	end
	local out, seen = {}, {}
	for k in CuratorOctoFull.Gmatch(tostring(word or ""), "[^,]+") do
		if not seen[k] and CuratorOctoFull.Length(out) < SV.MAX and SV.Known(k) then
			seen[k] = true
			out[CuratorOctoFull.Length(out) + 1] = k
		end
	end
	return CuratorOctoFull.Length(out) > 0 and out or nil
end

-- (his words of November 24: « depuis l'atelier j'ai bien mis les collections pour Novembre 2026 mais quand je fais
-- /curator test souvenir je vois une toute autre collection ») The collections of the packages of a month as the Atelier
-- chose them: the website says them in the news of the market (Market.lua; lib/market/news.ts, its line sv), their word;
-- nil when the news do not say that month.
function SV.AtelierWord(month)
	local MK = ns.Market
	local n = MK and MK.News and MK:News()
	local w = type(n) == "table" and type(n.souvenirs) == "table" and n.souvenirs[tonumber(month) or 0]
	return type(w) == "string" and w ~= "" and w or nil
end

-- The cards of a collection by grade: { [grade] = { { s, e } ... } } (made once).
local byColl = {}
local function OfCollection(key)
	local t = byColl[key]
	if t then
		return t
	end
	t = { {}, {}, {}, {}, {}, {} }
	if key == SV.HUDSON then
		-- (28 November: the new card of the streamer, the Covert one; the one of before is drawn no more)
		t[SV.TOP][1] = { s = SV.HUDSON, e = SV.HUDSON_SECRET }
	else
		local s = Album(key)
		if s then
			for _, card in ipairs(s.list) do
				local g = SV.OF_RARITY[card.rarity]
				if g and not card.smuggle then
					t[g][CuratorOctoFull.Length(t[g]) + 1] = { s = key, e = card.key }
				end
			end
		elseif CaseKnown(key) then
			local e = ns.Cases.Entries(key)
			for r = 0, 4 do
				local g = SV.OF_RANK[r]
				for _, k in ipairs(e[r] or {}) do
					t[g][CuratorOctoFull.Length(t[g]) + 1] = { s = key, e = k }
				end
			end
		end
	end
	byColl[key] = t
	return t
end
SV.OfCollection = OfCollection

-- The cards of a package by grade (its collections; the card of the streamer at the Covert grade).
function SV.Pools(keys)
	local pools = { {}, {}, {}, {}, {}, {} }
	local list = {}
	for _, k in ipairs(keys or {}) do
		list[CuratorOctoFull.Length(list) + 1] = k
	end
	list[CuratorOctoFull.Length(list) + 1] = SV.HUDSON
	for _, k in ipairs(list) do
		for g, cards in ipairs(OfCollection(k)) do
			for _, c in ipairs(cards) do
				pools[g][CuratorOctoFull.Length(pools[g]) + 1] = c
			end
		end
	end
	return pools
end

-- How many cards of each grade a package of these collections holds (the Atelier says the same: lib/souvenirs.ts).
function SV.Counts(keys)
	local out = {}
	for g, p in ipairs(SV.Pools(keys)) do
		out[g] = CuratorOctoFull.Length(p)
	end
	return out
end

-- A grade drawn (its chances; force: that one).
local function DrawGrade(force)
	if force then
		return max(1, min(SV.TOP, floor(force)))
	end
	local r, acc = random(), 0
	for _, o in ipairs(ODDS) do
		acc = acc + o[2]
		if r < acc then
			return o[1]
		end
	end
	return 1
end
SV.DrawGrade = DrawGrade

-- The grade a draw lands on among these pools: itself when it has cards, else the nearest under it, else over it.
local function Landing(pools, g)
	for x = g, 1, -1 do
		if CuratorOctoFull.Length(pools[x]) > 0 then
			return x
		end
	end
	for x = g + 1, SV.TOP do
		if CuratorOctoFull.Length(pools[x]) > 0 then
			return x
		end
	end
	return nil
end
SV.Landing = Landing

-- A card of a package drawn: its grade, its collection, its card (force: its grade; pick: its card, { s, e }).
function SV.Draw(keys, force, pick)
	local pools = SV.Pools(keys)
	local g = Landing(pools, DrawGrade(force))
	if not g then
		return nil
	end
	if pick then
		for _, c in ipairs(pools[g]) do
			if c.s == pick.s and c.e == pick.e then
				return g, c.s, c.e
			end
		end
	end
	local c = pools[g][random(CuratorOctoFull.Length(pools[g]))]
	return g, c.s, c.e
end

-------------------------------------------------------------------------------
-- The save
-------------------------------------------------------------------------------
local function PatternNo(v)
	v = tonumber(v)
	local top = (ns.Patterns and ns.Patterns.MAX) or 19683
	if v and v == floor(v) and v >= 1 and v <= top then
		return v
	end
	return nil
end

local function DrawPattern()
	return random(1, (ns.Patterns and ns.Patterns.MAX) or 19683)
end

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 24, 3 h 27: « Il faut ajouter le float! (L'usure) sur ces cartes là aussi! Car elles
-- seront gradable via la banque! », « les cartes souvenir, elles sont déjà certifié par un mage (Tu metteras un mage random
-- du jeu) ») The condition of a souvenir, as a card of a case has one (Cases.lua): its grade drawn when it comes out (the
-- odds of the cards of the cases; Card Sleeves too, Talents.lua), kept hidden in the save mixed with its number (q), shown
-- on the card by its wear only (UI/Wear.lua: its seed from what never changes of it, wherever it goes: its collection,
-- its card, its pattern, its live, when it came out; its marks from its grade and its seed, exactly what the expert will
-- find), told by the expert of a bank (SV:Appraise). Its certificate of the mages given with it (tc: when, a master of the
-- mages drawn among all of them, Mages.lua): its family and its number told at once, nothing to pay, no visit to a master.
-------------------------------------------------------------------------------
local SALT = 52121
local function Mix(w)
	local s = tostring(Int(w.i)) .. ":" .. tostring(w.s) .. ":" .. tostring(Int(w.t))
	local h = SALT
	for k = 1, CuratorOctoFull.Length(s) do
		h = CuratorOctoFull.Mod((h * 33 + CuratorOctoFull.Byte(s, k)) , 1000003)
	end
	return CuratorOctoFull.Mod(h , 10)
end

-- Its condition kept hidden (its number, its collection and when it came out set before).
local function Hide(w, g)
	w.q = CuratorOctoFull.Mod((max(1, min(10, floor(tonumber(g) or 8))) - 1 + Mix(w)) , 10)
	w.ag = nil
end
SV.Hide = Hide

-- Its condition, 1 to 10 (nil: none known): appraised, as the expert told it (a card of the save: ag; a thing of the
-- Bourse or of a trade: its grade); else what is kept of it (the save's own: hidden, q; a thing: its grade as it travels).
function SV.Grade(w)
	if type(w) ~= "table" then
		return nil
	end
	local g
	if w.ap == true then
		g = tonumber(w.ag)
	elseif w.q ~= nil and w.grade == nil then
		g = CuratorOctoFull.Mod((floor(tonumber(w.q) or 0) - Mix(w)) , 10) + 1
	else
		g = tonumber(w.grade)
	end
	return g and max(1, min(10, floor(g))) or nil
end

-- Whether it was appraised (a card of the save, or a thing as it travels).
function SV.Appraised(w)
	return type(w) == "table" and (w.ap == true or type(w.ap) == "table")
end

-- The seed of its wear (1 to 999 999), the same wherever it goes.
function SV.WearSeed(w)
	local str = "souvenir wear:" .. tostring(w.s) .. ":" .. tostring(w.e) .. ":" .. tostring(Int(w.pt)) .. ":" .. tostring(Int(w.d))
		.. ":" .. tostring(Int(w.ot or w.t))
	local a = 5381
	for k = 1, CuratorOctoFull.Length(str) do
		a = CuratorOctoFull.Mod((a * 33 + CuratorOctoFull.Byte(str, k)) , 2147483647)
	end
	return CuratorOctoFull.Mod(a , 999998) + 1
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

-- Its four marks (the first, a centering of before, counts for nothing: Wear.lua): appraised, those printed; else from its
-- condition and its seed, as a card of a case has them (Cases.lua: MarksOf).
function SV.Marks(w, g)
	local E, W = ns.Expertise, ns.Wear
	local m
	if E and E.DecodeMarks then
		if w.ap == true then
			m = E.DecodeMarks(w.m)
		elseif type(w.ap) == "table" then
			m = E.DecodeMarks(w.ap.m)
		end
	end
	if ValidMarks(m) then
		return m
	end
	g = max(1, min(10, floor(tonumber(g) or SV.Grade(w) or 8)))
	if W and W.MarksFor and W.Rng then
		return W.MarksFor(g, W.Rng(SV.WearSeed(w) + 77))
	end
	return { g, g, g, g }
end

-- Its wear as UI/Wear.lua draws it on the card ({ g, m, seed }): its worst of its three marks (Wear.lua: W.MARKS).
function SV.WearOf(w)
	if type(w) ~= "table" then
		return nil
	end
	local m = SV.Marks(w, SV.Grade(w) or 8)
	return { g = min(m[2], m[3], m[4]), m = m, seed = SV.WearSeed(w) }
end

local function Roll(list)
	local x = random()
	for _, o in ipairs(list) do
		x = x - o[2]
		if x < 0 then
			return o[1]
		end
	end
	return list[CuratorOctoFull.Length(list)] and list[CuratorOctoFull.Length(list)][1] or nil
end

-- A condition drawn (the odds of the cards of the cases; Card Sleeves, Talents.lua).
local function DrawCondition()
	local g = Roll(CONDITIONS) or 8
	local TL = ns.Talents
	if TL and TL.Sleeves then
		g = TL:Sleeves(g) or g
	end
	return max(1, min(10, floor(tonumber(g) or 8)))
end

-- Its certificate of the mages: when, a master of the mages drawn among all of them (Mages.lua: tc, as a copy certified
-- has it).
local function Certify(w, t)
	local m = CuratorOctoFull.Length(MASTERS) > 0 and MASTERS[random(CuratorOctoFull.Length(MASTERS))] or 0
	w.tc = { t = (Int(t) > 0 and Int(t)) or Now(), m = m }
end

-- A souvenir that comes out (its number, its collection, when set): its condition drawn and hidden, its certificate.
function SV.Fresh(w)
	Hide(w, DrawCondition())
	Certify(w, w.t)
	return w
end

-- Its certificate of the mages (nil: none), its master's name in the language of the game, its number.
function SV.Cert(w)
	local tc = type(w) == "table" and w.tc
	local MG = ns.Mages
	if type(tc) == "string" and MG then
		tc = MG.Unpack(tc)
	end
	if not (type(tc) == "table" and Int(tc.t) > 0) then
		return nil
	end
	local name = MG and MG.MasterName(tc.m) or nil
	return tc, name, MG and MG.No(w.pt, tc.t) or nil
end

local checked
function SV:Db()
	local db = ns.db
	if not db then
		return nil
	end
	local c = db.souvenirs
	if type(c) ~= "table" then
		c = {}
		db.souvenirs = c
	end
	if type(c.packs) ~= "table" then
		c.packs = {}
	end
	if type(c.won) ~= "table" then
		c.won = {}
	end
	-- (once a session: the numbers, each card its pattern and a grade it can have)
	if checked ~= c then
		local top = 0
		for _, list in ipairs({ c.packs, c.won }) do
			for _, x in ipairs(list) do
				if type(x) == "table" and tonumber(x.i) and x.i > top then
					top = x.i
				end
			end
		end
		c.next = max(Int(c.next), top + 1, 1)
		for _, w in ipairs(c.won) do
			if type(w) == "table" then
				if not PatternNo(w.pt) then
					w.pt = DrawPattern()
				end
				w.g = max(1, min(SV.TOP, Int(w.g)))
				if w.s == SV.HUDSON then
					-- (28 November: the card of the streamer of before, Industrial; the new one, Covert: SV.HudsonGrade)
					w.g = SV.HudsonGrade(w.e) or w.g
				elseif w.g >= SV.TOP then
					-- (November 24: Covert, the card of the streamer alone; a souvenir of another card kept Covert before,
					-- Classified)
					w.g = SV.TOP - 1
				end
				-- (November 24, 3 h 27: a souvenir of before, its condition and its certificate, once)
				if not w.ap and w.q == nil then
					Hide(w, DrawCondition())
				end
				if not SV.Cert(w) then
					Certify(w, w.t)
				end
			end
		end
		-- (28 November, once: the card of the streamer of before Industrial, what it counted taken back: no Covert came out
		-- of a package before, none of the feats of the Covert grade nor of the streamer's card from it, Achievements.lua;
		-- the finest grade that came out, the finest of the souvenirs of the packages kept)
		if Int(c.hudsonFix) < 1 then
			c.hudsonFix = 1
			local st = ns.Stats and ns.Stats()
			if type(st) == "table" then
				st.souvenirStreamer, st.souvenirCovert = 0, 0
				if Int(st.souvBest) >= SV.TOP then
					local best = 0
					for _, w in ipairs(c.won) do
						if type(w) == "table" and not w.o then
							best = max(best, Int(w.g))
						end
					end
					st.souvBest = min(SV.TOP - 1, best)
				end
			end
		end
		checked = c
	end
	return c
end

local function NextId(c)
	local id = max(1, Int(c.next))
	c.next = id + 1
	return id
end

local function Copy(rec)
	local out = {}
	for k, v in pairs(rec) do
		out[k] = v
	end
	return out
end
SV.Copy = Copy

local function Changed()
	if ns.Fire then
		ns.Fire("SOUVENIRS_CHANGED")
	end
end

-- The packages waiting to be opened: copies, the oldest first.
function SV:Packs()
	local c = self:Db()
	local out = {}
	for _, p in ipairs(c and c.packs or {}) do
		if type(p) == "table" then
			out[CuratorOctoFull.Length(out) + 1] = Copy(p)
		end
	end
	return out
end

function SV:Count()
	local c = self:Db()
	local n = 0
	for _, p in ipairs(c and c.packs or {}) do
		if type(p) == "table" then
			n = n + 1
		end
	end
	return n
end

-- Packages given (a gift code, the author): of the live of that day, of these collections; how many came (the save holds
-- SV.MAX_PACKS at most).
function SV:AddPacks(day, keys, n, how, id)
	local c = self:Db()
	day = SV.Day(day)
	if not (c and day and type(keys) == "table" and CuratorOctoFull.Length(keys) >= 1) then
		return 0
	end
	local word = table.concat(keys, ",")
	local got = 0
	for _ = 1, max(0, min(Int(n), SV.MAX_PACKS - CuratorOctoFull.Length(c.packs))) do
		c.packs[CuratorOctoFull.Length(c.packs) + 1] = { i = NextId(c), d = day, c = word, t = Now(), h = how or "c", id = id }
		got = got + 1
	end
	if got > 0 then
		local st = ns.Stats and ns.Stats()
		if st then
			st.souvenirsGot = Int(st.souvenirsGot) + got
		end
		Changed()
	end
	return got
end

local function FindPack(id)
	local c = SV:Db()
	id = tonumber(id)
	for i, p in ipairs(c and c.packs or {}) do
		if type(p) == "table" and p.i == id then
			return i, p
		end
	end
	return nil
end

-- A package of this number: a copy of it, its collections (nil: none of that number).
function SV:Pack(id)
	local _, p = FindPack(id)
	return p and Copy(p) or nil, p and SV.Recipe(p.c) or nil
end

-- Whether a package can be opened, and why not: "none" (no such package), "full" (the save holds SV.MAX_WON cards),
-- "version" (a collection this version no longer knows), "closed" (Curator closed: a beta over), "reroll" (a reroll
-- opens nothing, as no case: Reroll.lua).
function SV:CanOpen(id)
	if not ns.db or (ns.Beta and ns.Beta:Over()) then
		return false, "closed"
	end
	local _, p = FindPack(id)
	if not p then
		return false, "none"
	end
	if ns.Reroll and ns.Reroll.NoOpening and ns.Reroll:NoOpening() then
		return false, "reroll"
	end
	local c = self:Db()
	if CuratorOctoFull.Length(c.won) >= SV.MAX_WON then
		return false, "full"
	end
	local keys, why = SV.Recipe(p.c)
	if not keys then
		return false, why or "version"
	end
	return true, nil, keys
end

-- A package opened: it goes, its card is drawn and kept at once (a window closed before the end loses nothing). The card
-- (a copy of its record), or nil and why (SV:CanOpen).
function SV:Open(id)
	local ok, why, keys = self:CanOpen(id)
	if not ok then
		return nil, why
	end
	-- (the cards changed by another addon this session: the package stays to open; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll(true) then
		return nil, "guard"
	end
	local c = self:Db()
	local i, p = FindPack(id)
	local g, s, e = SV.Draw(keys)
	if not g then
		return nil, "version"
	end
	CuratorOctoFull.Remove(c.packs, i)
	local w = { i = NextId(c), d = p.d, s = s, e = e, g = g, pt = DrawPattern(), t = Now(), h = "p" }
	-- (November 24, 3 h 27: its condition, its certificate of the mages)
	SV.Fresh(w)
	c.won[CuratorOctoFull.Length(c.won) + 1] = w
	c.opened = Int(c.opened) + 1
	local st = ns.Stats and ns.Stats()
	if st then
		st.souvenirsOpened = Int(st.souvenirsOpened) + 1
		if g >= SV.TOP then
			st.souvenirCovert = Int(st.souvenirCovert) + 1
		end
		if s == SV.HUDSON then
			st.souvenirStreamer = Int(st.souvenirStreamer) + 1
		end
		-- (1.15.5, his words of November 24, 15 h 28: the feats of the souvenirs, Achievements.lua) the lives of the packages
		-- opened, the finest grade that came out
		st.svDays = type(st.svDays) == "table" and st.svDays or {}
		if Int(p.d) > 0 then
			st.svDays[Int(p.d)] = true
		end
		st.souvBest = max(Int(st.souvBest), g)
	end
	-- (November 24, 0 h 20: its bonus, drawn and given with its card, SV:GiveBonus)
	local bonus = SV.DrawBonus()
	SV:GiveBonus(bonus)
	-- (1.15.5: the rarest bonus, the luck in the boosters and the cases: its feat, Achievements.lua)
	if st and bonus and bonus.k == "luck" then
		st.souvLuck = Int(st.souvLuck) + 1
	end
	Changed()
	local out = Copy(w)
	out.bonus = bonus
	return out
end

-- (the author's tests: a package of these collections opened, nothing kept: { g, s, e, pt, d, bonus }; bonus: the kind of
-- its bonus, SV.BONUS, else drawn)
function SV.TestDraw(keys, force, day, bonus)
	local g, s, e = SV.Draw(keys, force)
	if not g then
		return nil
	end
	-- (November 24, 3 h 27: its condition as it travels, grade, and its certificate, as a card that came out)
	local w = { i = 0, d = SV.Day(day) or SV.DayOf(), s = s, e = e, g = g, pt = DrawPattern(), t = Now(), test = true,
		bonus = SV.DrawBonus(bonus), grade = DrawCondition() }
	Certify(w, w.t)
	return w
end

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 24, 0 h 20: « quand le user ouvre le souvenir case à la fin quand il reçois la carte, y'a
-- un roll bonus ultra satisfaisant », « Entre 6 500 et 68 000 rubis (80% de chance) », « Un buff de rubis entre 150% et
-- 400% entre 1h et 4h (19% de chance) », « Un buff de chance booster et caisse entre 150% et 400% entre 1h et 4h max entre
-- 10 et 40 caisses (1% de chance) ») The bonus of a package: drawn with its card and given at once (a window closed before
-- the end loses nothing); the scene rolls it after the card (UI/CrateSouvenir.lua). Each number drawn evenly between its
-- least and its most (a percent by fives, a time by five minutes):
-- * rubies: so many rubies, as they are (Rubies.lua: RB:Gain "souvenir", no talent nor buff adds to them);
-- * ruby: a buff of the rubies earned, for a time of play;
-- * luck: a buff of luck in the boosters and the cases, for a time of play, on so many of them opened at most.
-- Its buffs are kept with the others (Gifts.lua: G:AddBoost, sv): one at a time of each kind as those of the Winter Veil
-- (another of its kind under way: it waits its turn), never on the golden boosters, waiting on a reroll. (1.15.6, his
-- words of November 24, 22 h 07: « quand j'ai déjà un bonus il faut que le nouveau soit en file d'attente avant que
-- l'autre s'expire »: one at a time with those of the Winter Veil, whatever their kind, the first come the first.)
-- A bonus: { k = "rubies", n } or { k = "ruby" or "luck", p = its percent, m = its minutes of play, o = the boosters or
-- cases it counts for (luck) }; given: got (the rubies come), waits (a buff behind another, under way or waiting).
-------------------------------------------------------------------------------
-- (1.15.6, his words of November 24, 19 h 32: « réduire les gains des bonus dans les rolls ») Smaller: 1 000 to 8 000
-- rubies (as much as a quest of the day to a quest of the week of Curator), a buff of +25 to +100 % for 30 minutes to an
-- hour, on 5 to 15 boosters or cases for the luck; the same odds. (28 November: the packages as they were before, one card
-- and its bonus roll, these gains kept.)
SV.BONUS = {
	{ k = "rubies", w = 80, n = { 1000, 8000 } },
	{ k = "ruby", w = 19, p = { 25, 100 }, m = { 30, 60 } },
	{ k = "luck", w = 1, p = { 25, 100 }, m = { 30, 60 }, o = { 5, 15 } },
}
SV.BONUS_STEP = { p = 5, m = 5 }

local function Between(r, step)
	step = step or 1
	return r[1] + step * random(0, floor((r[2] - r[1]) / step))
end

-- A bonus drawn (force: its kind, the author's tests).
function SV.DrawBonus(force)
	local def
	for _, d in ipairs(SV.BONUS) do
		if d.k == force then
			def = d
		end
	end
	if not def then
		local total = 0
		for _, d in ipairs(SV.BONUS) do
			total = total + d.w
		end
		local roll = random(1, total)
		for _, d in ipairs(SV.BONUS) do
			roll = roll - d.w
			if roll <= 0 then
				def = d
				break
			end
		end
	end
	def = def or SV.BONUS[1]
	if def.n then
		return { k = def.k, n = Between(def.n) }
	end
	return { k = def.k, p = Between(def.p, SV.BONUS_STEP.p), m = Between(def.m, SV.BONUS_STEP.m), o = def.o and Between(def.o) or nil }
end

-- A bonus given: its rubies into the purse (got), its buff under way or waiting its turn (waits). Whether it was given.
function SV:GiveBonus(b)
	if type(b) ~= "table" then
		return false
	end
	if b.k == "rubies" then
		local RB = ns.Rubies
		local got = (RB and RB:Gain(b.n, "souvenir")) or 0
		b.got = got
		return got > 0
	end
	local G = ns.Gifts
	if not (G and G.AddBoost and b.p and b.m) then
		return false
	end
	local ok, waits = G:AddBoost(b.k, b.p, b.m * 60, nil, { veil = true, souv = true, n = b.o })
	b.waits = waits or nil
	return ok and true or false
end

-- A bonus in words (the chat): its rubies, or its buff (its percent, its time of play, the boosters or cases it counts for).
function SV.BonusText(b)
	if type(b) ~= "table" then
		return ""
	end
	if b.k == "rubies" then
		local RB = ns.Rubies
		return RB and RB.Text(b.got or b.n) or tostring(b.got or b.n)
	end
	local G = ns.Gifts
	if not G then
		return ""
	end
	local text = G:BoostLine(b.k, b.p, (b.m or 0) * 60)
	if b.o and G.OPENS_MAX and G.OPENS_MAX[b.k] then
		text = text .. " " .. string.format(L[G.OPENS_MAX[b.k]], b.o)
	end
	return text
end

local function FindWon(id)
	local c = SV:Db()
	id = tonumber(id)
	for i, w in ipairs(c and c.won or {}) do
		if type(w) == "table" and w.i == id then
			return i, w
		end
	end
	return nil
end

-- The cards of the souvenirs, the oldest first: copies (grade: of that grade only).
function SV:Won(grade)
	local c = self:Db()
	local out = {}
	for _, w in ipairs(c and c.won or {}) do
		if type(w) == "table" and (not grade or w.g == grade) then
			out[CuratorOctoFull.Length(out) + 1] = Copy(w)
		end
	end
	return out
end

-- (28 November: the tab of the souvenirs in the album once one is mine, UI/Album.lua: A:TocTabs) How many cards of the
-- souvenirs are mine.
function SV:WonCount()
	local c = self:Db()
	return c and CuratorOctoFull.Length(c.won) or 0
end

function SV:Card(id)
	local _, w = FindWon(id)
	return w and Copy(w) or nil
end

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 24, 3 h 27: « elles seront gradable via la banque! ») The expertise of a souvenir, at a
-- banker, as a card of a case has it (Cases.lua: CS:Appraise): its rubies paid (the price of an appraisal of the rarity of
-- the albums its grade stands for, Expertise.lua: E.PRICE; the talents may lower it), the condition it came with told
-- (never drawn again), its marks and the expert's certificate printed, in its case. Its certificate of the mages it has
-- already: nothing to wait for. Never at an enchanter (« Elles ne peuvent pas etre aussi restauré »), never in a contract
-- (« Les cartes souvenir ne peuvent pas etre dans le contrat d'échange »): the contracts of the souvenirs are no more.
-------------------------------------------------------------------------------
-- The price of an appraisal of a souvenir (its grade).
function SV:AppraisePrice(w)
	local E = ns.Expertise
	local base = (E and E.PRICE and E.PRICE[max(1, min(6, Int(w and w.g)))]) or 800
	return (ns.Rubies and ns.Rubies.Price) and ns.Rubies:Price(base, "expertise") or base
end

-- Whether a souvenir can be appraised now: true, or false and why ("closed", "card": none of that number, "done":
-- appraised already, "bank": not at a banker, "rubies").
function SV:CanAppraise(id)
	if not ns.db or (ns.Beta and ns.Beta:Over()) then
		return false, "closed"
	end
	local _, w = FindWon(id)
	if not w then
		return false, "card"
	end
	if w.ap then
		return false, "done"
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

-- A number of certificate of the expert for a souvenir (its number and the moment: eight digits).
local function CertFor(w)
	local h = 13
	local s = "souvenir:" .. tostring(w.i) .. ":" .. tostring(Now())
	for k = 1, CuratorOctoFull.Length(s) do
		h = CuratorOctoFull.Mod((h * 31 + CuratorOctoFull.Byte(s, k)) , 99999989)
	end
	return CuratorOctoFull.Mod((h + random(0, 9999)) , 100000000)
end

-- A souvenir appraised: its rubies paid, its condition told, its marks and the expert's certificate printed, in its
-- case. What came: a copy of its record (and its price), else nil and why (as SV:CanAppraise, "guard").
function SV:Appraise(id)
	local ok, why = self:CanAppraise(id)
	if not ok then
		return nil, why
	end
	-- (the cards changed by another addon this session: nothing paid, nothing appraised; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll(true) then
		return nil, "guard"
	end
	local _, w = FindWon(id)
	local price = self:AppraisePrice(w)
	local paid, err = ns.Rubies:Spend(price, "expertise")
	if not paid then
		return nil, err
	end
	local E = ns.Expertise
	local g = SV.Grade(w) or 8
	local marks = SV.Marks(w, g)
	w.ap, w.ag, w.q = true, g, nil
	w.m = E and E.EncodeMarks and E.EncodeMarks(marks) or nil
	w.ce = CertFor(w)
	w.at = Now()
	local st = ns.Stats and ns.Stats()
	if st then
		st.appraised = Int(st.appraised) + 1
		if g >= 10 then
			st.grade10 = Int(st.grade10) + 1
			-- (1.15.5: a souvenir appraised 10, its feat, Achievements.lua)
			st.souvMint = Int(st.souvMint) + 1
		end
	end
	local out = Copy(w)
	out.price = price
	Changed()
	if ns.Fire then
		ns.Fire("SOUVENIR_APPRAISED", out)
	end
	if ns.Achievements and ns.Achievements.Queue then
		ns.Achievements:Queue()
	end
	return out
end

-- (« Elles ne peuvent pas etre aussi restauré ») A souvenir is never left with an enchanter: false and why.
function SV.CanRestore()
	return false, "souvenir"
end
-- (« L'enchanteur qui a une bulle de texte en mode "Je veux restaurer une carte souvenir" et la il dit non je ne peux pas
-- tu trouves une belle excuse! ») What the enchanter says then, one of them (UI/SouvenirAlbum.lua; Restore.lua: R:Line).
SV.SAY_NO_RESTORE = {
	"A souvenir? Its runes are woven into the very day of its live: touch one, and the memory fades with it. No, I won't.",
	"Every scratch on a souvenir tells a moment of its live. Mend them, and I would be mending your memory away.",
	"The Titans forged it, a master of the mages sealed it: my runes would quarrel with theirs, and the card would pay for it. Keep it as it is.",
}

-- What the label of its case says of it (UI/Card.lua: SetSlab, as Expertise.lua: E:LabelOf gives it), nil: not appraised.
function SV:LabelOf(w)
	local E = ns.Expertise
	if not (E and SV.Appraised(w)) then
		return nil
	end
	local g = SV.Grade(w)
	local marks = SV.Marks(w, g)
	local ap = type(w.ap) == "table" and w.ap or nil
	local MG = ns.Mages
	local tc = SV.Cert(w)
	local titan
	if MG and tc and w.pt then
		local info = MG.Info(w.pt)
		if info then
			local r, gg, b = MG.Color(info)
			titan = { family = L[info.name], n = info.n, color = { r, gg, b } }
		end
	end
	return {
		grade = g,
		text = E.Text(g),
		word = E.Word(g),
		name = self:Name(w),
		album = SV.CollectionName(w.s),
		num = SV.DateText(w.d),
		rarity = max(1, min(6, Int(w.g))),
		marks = marks,
		cert = tonumber((ap and ap.ce) or w.ce),
		color = E.Color(g),
		titan = titan,
	}
end

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 24, 1 h 27: « Les cartes souvenir peuvent etre échangeable et aller à l'HV! Par contre y'a
-- pas d'estimation niveau prix! »; the packages not opened too) The souvenirs that go: a card of the souvenirs and a
-- package not opened go in a trade (Trade.lua) and to the Bourse (Market.lua: their packs "v" and "u"), the very card
-- with its story (its collection, its card, its grade, its pattern, its live, when and how it came out); never a value of
-- reference at the Bourse nor on the website: its seller sets its price. A card that came keeps how it came (o: "t" a
-- trade, "m" the Bourse) and waits before it goes again (tq: a trade, Trade.lua T.QUARANTINE_DAYS; mq: the Bourse,
-- MK.QUARANTINE): no trade, no sale before. A package that came opens at once; one of the Bourse waits to be
-- sold or given again (Market.lua: its quarantine, qp), those of a trade are held aside until it is confirmed (Trade.lua:
-- heldx).
-------------------------------------------------------------------------------
-- Why a card of the souvenirs cannot go now (nil: it can): "locked" (it came in a trade, not free yet), "market" (bought
-- at the Bourse, not free yet).
function SV.Held(w)
	if type(w) ~= "table" then
		return "none"
	end
	local now = Now()
	if Int(w.tq) > now then
		return "locked"
	end
	if Int(w.mq) > now then
		return "market"
	end
	return nil
end

-- Whether a card of the souvenirs is one this version knows: its collection known, its card of it at that grade (the
-- card of the streamer, Covert).
function SV.CardKnown(s, e, g)
	g = tonumber(g)
	if type(s) ~= "string" or type(e) ~= "string" or not g then
		return false
	end
	if s == SV.HUDSON then
		-- (28 November: the card of the streamer of before at the Industrial grade, the new one at the Covert one)
		return SV.HudsonGrade(e) == g
	end
	if not SV.Known(s) then
		return false
	end
	for _, c in ipairs(OfCollection(s)[g] or {}) do
		if c.e == e then
			return true
		end
	end
	return false
end

-- A card of the souvenirs out of the collection (a trade, the Bourse): its record, as it was (nil: none of that number).
function SV:TakeWon(id)
	local c = self:Db()
	local i, w = FindWon(id)
	if not (c and i) then
		return nil
	end
	CuratorOctoFull.Remove(c.won, i)
	Changed()
	return w
end

-- A card of the souvenirs back as it went, its number kept (another of that number now: a new one). True: back.
function SV:PutWon(rec)
	local c = self:Db()
	if not (c and type(rec) == "table" and type(rec.s) == "string" and type(rec.e) == "string") then
		return false
	end
	local w = Copy(rec)
	if not tonumber(w.i) or FindWon(w.i) then
		-- (November 24, 3 h 27: its condition hidden with its number: hidden again with the new one)
		local g = SV.Grade(w)
		w.i = NextId(c)
		if g and not w.ap then
			Hide(w, g)
		end
	end
	-- (a souvenir of before, without them: its condition and its certificate, once)
	if not w.ap and w.q == nil then
		Hide(w, DrawCondition())
	end
	if not SV.Cert(w) then
		Certify(w, w.t)
	end
	-- (28 November: the card of the streamer of before, Industrial; the new one, Covert: SV.HudsonGrade)
	if w.s == SV.HUDSON then
		w.g = SV.HudsonGrade(w.e) or w.g
	end
	c.won[CuratorOctoFull.Length(c.won) + 1] = w
	Changed()
	return true
end

-- A card of the souvenirs that came (t: its thing as the Bourse reads it, Market.lua: { s, e, g, pt, d, ot, h, grade, ap,
-- tc }; how: "t" a trade, "m" the Bourse): its record here, a number of here, its story as it was (November 24, 3 h 27: its
-- condition, its appraisal, its certificate of the mages with it). Nil: a card this version does not know.
function SV:ReceiveWon(t, how)
	local c = self:Db()
	-- (28 November: the card of the streamer of before, Industrial whatever is written of it: SV.HudsonGrade)
	if type(t) == "table" and t.s == SV.HUDSON and t.e == SV.HUDSON then
		local copy = {}
		for k, v in pairs(t) do
			copy[k] = v
		end
		copy.g = SV.HUDSON_OLD_GRADE
		t = copy
	end
	if not (c and type(t) == "table" and SV.CardKnown(t.s, t.e, t.g)) then
		return nil
	end
	local d = SV.Day(t.d)
	if not d then
		return nil
	end
	local w = { i = NextId(c), d = d, s = t.s, e = t.e, g = floor(tonumber(t.g)), pt = PatternNo(t.pt) or DrawPattern(),
		t = Int(t.ot) > 0 and Int(t.ot) or Now(), h = t.h == "k" and "k" or "p", o = how == "m" and "m" or "t" }
	local g = tonumber(t.grade)
	g = g and max(1, min(10, floor(g))) or DrawCondition()
	local ap = type(t.ap) == "table" and t.ap or nil
	local E = ns.Expertise
	if ap and E and E.DecodeMarks and E.DecodeMarks(ap.m) then
		w.ap, w.ag, w.m, w.ce, w.at = true, g, ap.m, Int(ap.ce), Int(ap.at)
	else
		Hide(w, g)
	end
	local MG = ns.Mages
	local tc = (type(t.tc) == "string" and MG) and MG.Unpack(t.tc) or (type(t.tc) == "table" and t.tc) or nil
	if tc and Int(tc.t) > 0 then
		w.tc = { t = Int(tc.t), m = Int(tc.m) }
	else
		Certify(w, w.t)
	end
	c.won[CuratorOctoFull.Length(c.won) + 1] = w
	Changed()
	return w
end

-- How many packages of this live (its day) and these collections (their word: "tanaris,paladin1") wait to be opened.
function SV:PackCount(day, word)
	local c = self:Db()
	local n = 0
	for _, p in ipairs(c and c.packs or {}) do
		if type(p) == "table" and p.d == day and p.c == word then
			n = n + 1
		end
	end
	return n
end

-- So many packages of this live and these collections into the collection (n below 0: out of it, the oldest first), as
-- they are (how they came: "t" a trade, "m" the Bourse, "b" back from it; SV.MAX_PACKS at most). False: not so many, a
-- collection this version does not know, or more than the save holds.
function SV:MovePacks(day, word, n, how)
	local c = self:Db()
	day = SV.Day(day)
	n = floor(tonumber(n) or 0)
	if not (c and day and n ~= 0 and SV.Recipe(word)) then
		return false
	end
	if n > 0 then
		if CuratorOctoFull.Length(c.packs) + n > SV.MAX_PACKS then
			return false
		end
		for _ = 1, n do
			c.packs[CuratorOctoFull.Length(c.packs) + 1] = { i = NextId(c), d = day, c = word, t = Now(), h = how or "t" }
		end
	else
		if self:PackCount(day, word) < -n then
			return false
		end
		local gone = {}
		for i, p in ipairs(c.packs) do
			if CuratorOctoFull.Length(gone) < -n and type(p) == "table" and p.d == day and p.c == word then
				gone[CuratorOctoFull.Length(gone) + 1] = i
			end
		end
		for j = CuratorOctoFull.Length(gone), 1, -1 do
			CuratorOctoFull.Remove(c.packs, gone[j])
		end
	end
	Changed()
	return true
end

-------------------------------------------------------------------------------
-- What a card shows (UI/Card.lua; UI/CrateSouvenir.lua, UI/SouvenirAlbum.lua)
-------------------------------------------------------------------------------
-- (the albums of the cards of a case and of the streamer, as UI/Card.lua reads an album: its names, its words, its
-- studio and its mark; never in ns.Series, never an album of the game)
local pseudo = {}
local function Pseudo(key)
	local s = pseudo[key]
	if s then
		return s
	end
	-- (its studio: the red of the Hardcup Saison 3 for the streamer, the room of its case for a card of a case)
	local def = ns.Crates and ns.Crates[key]
	local room = type(def) == "table" and type(def.art) == "table" and def.art.room or nil
	s = { key = "souvenir:" .. key, souvenir = key, list = {}, byRarity = { {}, {}, {}, {}, {}, {} }, names = { enUS = {} },
		subs = { enUS = {} }, kind = "limited", limited = "souvenir", studio = room or "StudioHardcup", set = "SetSouvenir" }
	-- (28 November: the new card of the streamer, his room of his own: a glory of crimson and gold)
	if key == SV.HUDSON_SECRET then
		s.studio = "SouvHudsonStudio"
	end
	if key == SV.HUDSON or key == SV.HUDSON_SECRET then
		s.names.enUS[SV.HUDSON_NPC] = "Hudson"
		s.subs.enUS[SV.HUDSON_NPC] = "Streamer"
		local loc = ns.locale or "enUS"
		if loc ~= "enUS" then
			s.subs[loc] = { [SV.HUDSON_NPC] = L["Streamer"] }
		end
		s.official = 1
	else
		local CI = ns.CrateItems
		-- (the names and the words of a card of a case: the case's, in the language of the game, asked for each time: the
		-- game may answer later)
		s.entries = {}
		local function Entry(npc)
			return s.entries[npc]
		end
		s.names.enUS = setmetatable({}, { __index = function(_, npc)
			local e = Entry(npc)
			return e and CI and CI:Name(e) or nil
		end })
		s.subs.enUS = setmetatable({}, { __index = function(_, npc)
			local e = Entry(npc)
			return e and CI and CI:Sub(e) or nil
		end })
	end
	pseudo[key] = s
	return s
end

-- The entry of a card of a case (CrateItems.lua), by its key.
local function CaseEntry(case, key)
	local CI = ns.CrateItems
	local c = CI and CI:Case(case)
	for r = 0, 4 do
		for _, e in ipairs(c and c[r] or {}) do
			if e.key == key then
				return e, r
			end
		end
	end
	return nil
end
SV.CaseEntry = CaseEntry

-- The card a souvenir shows (a card of an album as it is, else one made for it: a card of a case, the streamer's), as
-- UI/Card.lua takes a card; nil: a card this version does not know.
local made = {}
function SV:CardOf(w)
	if type(w) ~= "table" then
		return nil
	end
	if w.s == SV.HUDSON then
		-- (28 November: two cards of the streamer. The one of before, Industrial, plain; the new one, Covert, « EXCEPTIONNELLEMENT
		-- BEAU ET UNIQUE », his words: his own frame of crimson and gold, his own room, the lights of the finest cards,
		-- UI/Card.lua: Card:SetFinish)
		local secret = w.e == SV.HUDSON_SECRET
		local k = secret and "hudson2" or "hudson"
		local card = made[k]
		if not card then
			local s = Pseudo(secret and SV.HUDSON_SECRET or SV.HUDSON)
			local r = secret and 6 or SV.HUDSON_OLD_GRADE
			card = { key = secret and "svhudson2" or "svhudson", npc = SV.HUDSON_NPC, rarity = r, base = r, type = 7, family = 0, lo = 20,
				hi = 20, friendly = true, num = 1, series = s, streamer = true, secret = secret or nil, showLevel = 20,
				art = { file = ns.MEDIA .. "SouvHudsonContent", fill = true } }
			s.list[1] = card
			made[k] = card
		end
		return card
	end
	if Album(w.s) then
		return ns.Cards and ns.Cards[w.e] or nil
	end
	if CaseKnown(w.s) then
		local k = w.s .. ":" .. tostring(w.e)
		if made[k] == nil then
			-- (the cards of its case made at once, in the order of its collection: their numbers, 1 to all of them; a number
			-- of their own out of those of the creatures, 9 700 000 and more)
			local s = Pseudo(w.s)
			local CI = ns.CrateItems
			local c = CI and CI:Case(w.s)
			local n = 0
			for r = 0, 4 do
				local r = r; for _, e in ipairs(c and c[r] or {}) do
					local _, e = _, e; n = n + 1
					local npc = 9700000 + n
					s.entries[npc] = e
					local pic = CI:Pic(e)
					-- (November 24, his word: « les illustrations sont écrasé! »: its picture of the shape of the art of a card of a
					-- case, 492 x 697, cut to the window of the card as the tiles of its case cut it, CrateItems.lua: CI.TileCoords)
					local tile, spell = e.tile, e.kind == "spell"
					local card = { key = "sv" .. w.s .. ":" .. e.key, npc = npc, rarity = SV.OF_RANK[r] or 3, base = 3, type = 7,
						family = 0, lo = 0, hi = 0, friendly = true, num = n, series = s, caseEntry = e, caseRank = r,
						art = pic and { file = pic, fill = true, aspect = 492 / 697, cut = function(aw, ah)
							return CI.TileCoords(tile, aw, ah, spell)
						end } or nil }
					s.list[n] = card
					made[w.s .. ":" .. e.key] = card
				end
			end
			s.official = n
			if made[k] == nil then
				made[k] = false
			end
		end
		local card = made[k] or nil
		-- (a card of a case without a picture of its own: its icon in the middle of its window, asked for each time: the
		-- game may answer later)
		if card and not (card.art and card.art.fill) then
			local CI = ns.CrateItems
			local icon = CI and CI:Icon(card.caseEntry)
			card.art = icon and { file = icon, icon = true } or nil
		end
		return card
	end
	return nil
end

-- The name of a collection of a package (an album, a case: the name of its collection).
function SV.CollectionName(key)
	if key == SV.HUDSON then
		return L["Hudson, the streamer"]
	end
	local s = Album(key)
	if s then
		return ns.Collection and ns.Collection:SeriesName(s) or key
	end
	local CS = ns.Cases
	local name = CS and CS.COLLECTION and CS.COLLECTION[key]
	if name then
		return L[name]
	end
	local def = ns.Crates and ns.Crates[key]
	return L[(def and def.title) or key]
end

-- The name of a card of a souvenir.
function SV:Name(w)
	local card = self:CardOf(w)
	if not card then
		return "?"
	end
	return ns.Collection and ns.Collection:Name(card) or "?"
end

-- The word of a grade, its colour.
function SV.GradeName(g)
	local x = SV.GRADES[tonumber(g) or 1] or SV.GRADES[1]
	return L[x.label]
end

function SV.GradeColor(g)
	local x = SV.GRADES[tonumber(g) or 1] or SV.GRADES[1]
	return x.color
end

-------------------------------------------------------------------------------
-- (1.15.5, his words of November 24, 15 h 08: « pourquoi tu n'as pas mis le chat qu'on pouvait partager les cartes
-- souvenirs et idem quand on regarde les collections des autres joueurs », 15 h 09: « que ça reprenne bien les
-- titanforged et tout ») A souvenir shown to the others, in the chat (UI/SouvenirAlbum.lua) and on a page of my inventory
-- (Comm.lua): the very card, as the Bourse writes it (Market.lua: MK:SouvItem, its pack "v.<collection>.<card>.<grade>.
-- <pattern>.<live>.<when>.<how>.<condition>.<appraisal>.<certificate>"): its collection, its grade, its pattern, its live,
-- when and how it came out, its certificate of the mages, its appraisal. Never appraised, its condition veiled ("q" and a
-- digit, mixed with what never changes of it): never its grade in plain text, as a card of a case shows its wear
-- (Cases.lua: CS.Veil); the Curator that reads it draws its wear as it is.
-------------------------------------------------------------------------------
local function ShownParts(pack)
	local f = {}
	for part in CuratorOctoFull.Gmatch((pack .. "."), "([^%.]*)%.") do
		f[CuratorOctoFull.Length(f) + 1] = part
	end
	return f
end

local function ShownVeil(f)
	local str = "souvenir shown:" .. table.concat({ f[2] or "", f[3] or "", f[5] or "", f[6] or "", f[7] or "" }, ":")
	local a = 7919
	for k = 1, CuratorOctoFull.Length(str) do
		a = CuratorOctoFull.Mod((a * 31 + CuratorOctoFull.Byte(str, k)) , 1000003)
	end
	return CuratorOctoFull.Mod(a , 10)
end

-- The pack of a souvenir shown (w: one of mine, or a thing as it travels, Market.lua), nil: none.
function SV.ShownPack(w)
	local MK = ns.Market
	if not (MK and MK.Pack and type(w) == "table") then
		return nil
	end
	local it = w
	if w.k ~= "v" then
		it = MK.SouvItem and MK:SouvItem(w) or nil
	end
	local pack = it and MK.Pack(it)
	if not (pack and MK.Unpack(pack)) then
		return nil
	end
	local f = ShownParts(pack)
	if CuratorOctoFull.Length(f) ~= 11 then
		return nil
	end
	if f[10] == "" then
		local g = tonumber(f[9])
		if not g then
			return nil
		end
		f[9] = "q" .. tostring(CuratorOctoFull.Mod((g - 1 + ShownVeil(f)) , 10))
	end
	return table.concat(f, ".")
end

-- A souvenir shown, read back: a thing as the Bourse has them ({ k = "v", s, e, g, pt, d, ot, h, grade, ap, tc }; its
-- grade its condition, to draw its wear), nil: not one, or not of this version.
function SV.FromShown(p)
	local MK = ns.Market
	if not (MK and MK.Unpack and type(p) == "string" and CuratorOctoFull.Length(p) <= 200 and not string.find(p, "[^%w%.%-]")) then
		return nil
	end
	local f = ShownParts(p)
	if CuratorOctoFull.Length(f) ~= 11 or f[1] ~= "v" then
		return nil
	end
	local q = CuratorOctoFull.Match(f[9], "^q(%d)$")
	if q then
		if f[10] ~= "" then
			return nil
		end
		f[9] = tostring(CuratorOctoFull.Mod((tonumber(q) - ShownVeil(f)) , 10) + 1)
	elseif f[10] == "" then
		-- (never appraised: always veiled)
		return nil
	end
	local it = MK.Unpack(table.concat(f, "."))
	if not (it and it.k == "v" and MK.Known and MK.Known(it)) then
		return nil
	end
	return it
end

-- The title of a package: "Souvenir Package · November 2026".
function SV.PackTitle(p)
	return string.format(L["Souvenir Package · %s"], SV.MonthText(SV.Month(p and p.d)))
end
