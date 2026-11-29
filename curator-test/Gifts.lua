-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-------------------------------------------------------------------------------
-- (1.12.0) The gift codes of the author: boosters to choose (of a zone, a dungeon, a raid) and rubies, for
-- one player, once. The author makes a code on his computer (npm run gift, in the website: signed with the
-- key of the news of the front, FEED_PRIVATE_KEY), the player pastes it in the game (UI/Gift.lua: the
-- boosters of the inventory, or /curator gift). The addon believes a code only signed by that key (Front.lua: F:Check,
-- its public half in Data/FeedKey.lua), for this player (a character, Name-Realm; a Battle.net account, its
-- BattleTag; a collection, its id: Export.lua), before its date, and never twice (db.gifts: the id of each
-- code used, when).
-- The code: CG1.<its text, base64url>.<the signature of the text, base64url>. Its text, a thing a line:
--   gift 1 / id <letters and digits> / to <who> / zone <n> / dungeon <n> / raid <n> / rubies <n> / xp <n> /
--   until <time> / note <a word of the author>
-- (1.12.1) xp: the experience of the collector (the purse of XP of the Hardcup Saison 3, from the website: a code
-- for each album, for its Battle.net account). 1.12.0 does not know it: it refuses such a code, and says to update.
-- (1.13.0) cards <album> <place>:<copies>:<thunderforged>:<titanforged>,...: the cards of an album of a limited
-- edition (the Hardcup Saison 3, its cards brought from WoW Classic with the purse of XP: the same code), each by its
-- place in its album (from 1), its copies and the forged ones among them. Only an album of a limited edition (no
-- other card comes from a code); 1.12.1 does not know the line: it says to update.
-- (1.13.0) displays <album> <n>: displays of 16 boosters of an album that can have them (Displays.lua, D.Eligible: the
-- zones, an event and, since the first test of 1.13.0, the dungeons and the raids), a line for each album; an album
-- this version does not know: it says to update.
-- (1.15.4) souvenir <day of the live, YYYYMMDD> <n> <collections, by their keys>: souvenir packages of a live of Hudson,
-- the drops of the website (lib/twitch/drops.ts), each of the month of its live, opened without a key (Souvenirs.lua);
-- 1.15.3 does not know the line, a collection this version does not know neither: they say to update.
-- (a later form of the text says gift 2: this version does not read it, and says to update Curator)
-- (1.15.0, his word: « créer des codes cadeaux ultra personnalisés en jeu, et les envoyer par courrier ») CG2: the codes
-- the author makes in the game itself (UI/Admin.lua, his own build), signed with the key of the gifts (its public half:
-- Data/FeedKey.lua, ns.GIFT_KEY; 1024 bits, its signature 171 letters, so that a code goes into a letter of the game, 500
-- letters) or, as CG1, with the key of the website. Its text, a thing a line, its words separated by a space:
--   gift 2 / i <id> / t <who: Name-Realm, a BattleTag, a collection, or * for anyone> / u <until> / n <a word of the author> /
--   r <rubies> / x <experience> / c <zone|dungeon|raid|golden> <n>: rewards to choose / b <album> <n>: boosters /
--   o <album> <n>: golden boosters / d <album> <n>: displays / s <edition> <n>: cases / k <edition> <n>: keys /
--   a <album> <place> <n> <finish> <grade>: a card (- plain, t thunderforged, h titanforged, c or c<0-100> corrupted;
--   its grade 1 to 10, 0 as it comes) / e <edition> <rank> <card|-> <finish> <grade>: a card of a case (- plain, t, h;
--   its card by its key, - one of its rank as a case gives it; a priceless one: a weapon as a case gives it) /
--   f <xp|ruby|pack|case|luck> <percent> <minutes>: a bonus for a time of play (G:AddBoost, below) /
--   v <day of a live, YYYYMMDD> <n> <collections, by their keys: tanaris,paladin1>: souvenir packages (1.15.4,
--   Souvenirs.lua; the line "souvenir" of a code of the website, the same words)
-- (his word of November 12: « choisir le type de titanforged et aussi l'usure etc etc ») After the grade of a card, its
-- options, a word each, in this order: p<1 to 19683> its pattern, or pf<1 to 12> a pattern of that family (titanforged,
-- Patterns.lua); w<1 to 20> its wear, a level of Wear.lua (a card of an album, its grade then 0); z<1 to 100> frosted by
-- Jaina (a card of a case of an edition that has it); mc certified by a master of the mages (titanforged); ap appraised,
-- in its case (never a corrupted copy; a titanforged one certified with it).
-- Anything else in it: a later form, Curator to update.
-------------------------------------------------------------------------------
local G = {}
ns.Gifts = G

G.PREFIX = "CG1"
G.KINDS = { "zone", "dungeon", "raid" }
G.MAX_BOOSTERS = 99 -- of each kind, in one code
G.MAX_RUBIES = 100000
G.MAX_XP = 500000 -- (1.12.1) of the collector, in one code
G.MAX_COPIES = 999 -- (1.13.0) of a card, in one code
G.MAX_CODE = 3000 -- the letters of a code (its signature alone: 342)
G.NOTE_MAX = 160
-- (1.15.0) CG2: what one code gives at most, of each thing (a line of an album twice: added up); the letters of a letter
-- of the game (its body)
G.PREFIX2 = "CG2"
G.MAX2 = { r = 10000000, x = 10000000, n = 999, p = 1000, m = 43200 }
G.LETTER = 500
-- (1.15.0, his word) The bonuses a code gives for a time of play (G:AddBoost): of the experience, of the rubies, of the luck
-- in the boosters, in the cases, in both; their percent G.MAX2.p at most, their time G.MAX2.m minutes (720 hours).
G.BOOSTS = { "xp", "ruby", "pack", "case", "luck" }
local BOOST = {}
for _, k in ipairs(G.BOOSTS) do
	BOOST[k] = true
end
G.KINDS2 = { "zone", "dungeon", "raid", "golden" }
local FINISH2 = { ["-"] = false, t = "shiny", h = "holo", c = "corrupt" }
local CASE_FINISH = { ["-"] = false, t = "thunder", h = "titan" }
G.FINISH2, G.CASE_FINISH = FINISH2, CASE_FINISH

local KIND = {}
for _, k in ipairs(G.KINDS) do
	KIND[k] = true
end
-- what a gift gives, said (the words of the boosters to choose, Locale.lua)
-- (1.14.0, his word: a reward to choose among three, the booster of its kind one of them: Level.lua, LV:AddChoice)
local ONE = { zone = "1 reward to choose (a booster of a zone among the three)", dungeon = "1 reward to choose (a booster of a dungeon among the three)", raid = "1 reward to choose (a booster of a raid among the three)" }
local MANY = { zone = "%d rewards to choose (each with a booster of a zone among the three)", dungeon = "%d rewards to choose (each with a booster of a dungeon among the three)", raid = "%d rewards to choose (each with a booster of a raid among the three)" }
-- (1.15.0: a code of the author made in the game, CG2: the golden booster among the three too)
ONE.golden = "1 reward to choose (a golden booster among the three)"
MANY.golden = "%d rewards to choose (each with a golden booster among the three)"

local function Now()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end

local function Secret(v)
	return issecretvalue ~= nil and issecretvalue(v) or false
end

local function Known(v)
	return type(v) == "string" and not Secret(v) and v ~= ""
end

-------------------------------------------------------------------------------
-- Base64url (the code) and hexadecimal (the signature, as Front.lua takes it)
-------------------------------------------------------------------------------
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local VAL = {}
for i = 1, 64 do
	VAL[CuratorOctoFull.Byte(B64, i)] = i - 1
end

local function Unbase64(s)
	if type(s) ~= "string" or s == "" or CuratorOctoFull.Mod(CuratorOctoFull.Length(s) , 4) == 1 then
		return nil
	end
	local out, acc, bits = {}, 0, 0
	for i = 1, CuratorOctoFull.Length(s) do
		local v = VAL[CuratorOctoFull.Byte(s, i)]
		if not v then
			return nil
		end
		acc, bits = acc * 64 + v, bits + 6
		if bits >= 8 then
			bits = bits - 8
			local p = 2 ^ bits
			local byte = math.floor(acc / p)
			out[CuratorOctoFull.Length(out) + 1] = string.char(byte)
			acc = acc - byte * p
		end
	end
	return table.concat(out)
end
G.Unbase64 = Unbase64

-- (1.15.0) A text in base64url, without its padding (the author's codes made in the game).
local function Base64(s)
	local out, n = {}, CuratorOctoFull.Length(s)
	for i = 1, n, 3 do
		local a, b, c = CuratorOctoFull.Byte(s, i, i + 2)
		local v = a * 65536 + (b or 0) * 256 + (c or 0)
		local k = (i + 2 <= n) and 4 or ((i + 1 <= n) and 3 or 2)
		for j = 1, k do
			local d = CuratorOctoFull.Mod(math.floor(v / 2 ^ (6 * (4 - j))) , 64)
			out[CuratorOctoFull.Length(out) + 1] = string.sub(B64, d + 1, d + 1)
		end
	end
	return table.concat(out)
end
G.Base64 = Base64

local function Hex(bytes)
	return (string.gsub(bytes, ".", function(c)
		return string.format(("%02x"), CuratorOctoFull.Byte(c))
	end))
end

-------------------------------------------------------------------------------
-- Who the code is for
-------------------------------------------------------------------------------
-- (its ASCII capitals made small, without its spaces, hyphens, apostrophes and dots: "Argent Dawn" and
-- "ArgentDawn" are one realm)
local function Fold(s)
	return (string.gsub(string.gsub(s, "[%s%-'%.]", ""), "[A-Z]", string.lower))
end

local function Lower(s)
	return (string.gsub(s, "[A-Z]", string.lower))
end

local function BattleTag()
	if BNGetInfo then
		local ok, _, tag = pcall(BNGetInfo)
		if ok and Known(tag) then
			return tag
		end
	end
	return nil
end

-- What the code is for: "char", "bnet" or "cid" (1.15.0: "all", anyone, a code of the author made in the game).
function G.Kind(to)
	if type(to) ~= "string" then
		return nil
	end
	if to == "*" then
		return "all"
	elseif CuratorOctoFull.Length(to) == 16 and not string.find(to, "[^0-9a-fA-F]") then
		return "cid"
	elseif string.find(to, "#", 1, true) then
		return "bnet"
	elseif string.find(to, "^[^%-]+%-.+$") then
		return "char"
	end
	return nil
end

-- The code is for this player: this character, this Battle.net account, this collection.
function G:ForMe(to)
	local kind = G.Kind(to)
	if kind == "all" then
		return true
	elseif kind == "cid" then
		local id = ns.Export and ns.Export.Id and ns.Export:Id()
		return Known(id) and id == Lower(to)
	elseif kind == "bnet" then
		local tag = BattleTag()
		return tag ~= nil and Lower(tag) == Lower(to)
	elseif kind == "char" then
		local name, realm = CuratorOctoFull.Match(to, "^([^%-]+)%-(.+)$")
		local me = UnitName and UnitName("player")
		if not Known(me) then
			return false
		end
		if Fold(name) ~= Fold(me) then
			return false
		end
		-- (its realm; 1.13.1: on OctoWoW, its surname, where the game gives the realm of other characters)
		local _, surname = UnitName("player")
		if UnitFullName then
			local ok, _, second = pcall(UnitFullName, "player")
			if ok and Known(second) then
				surname = second
			end
		end
		for _, r in ipairs({ (GetNormalizedRealmName and GetNormalizedRealmName()) or false, (GetRealmName and GetRealmName()) or false, surname or false }) do
			if Known(r) and Fold(r) == Fold(realm) then
				return true
			end
		end
	end
	return false
end

-------------------------------------------------------------------------------
-- A code read
-------------------------------------------------------------------------------
-- (1.13.0) The cards of a line "cards": { series, cards = { { card, n, s, h } }, copies }, or nil and why: "version" (an
-- album this version does not know: a later one), "damaged" (not an album of a limited edition, a place it does not
-- have, a card twice, more forged copies than copies).
local function ReadCards(v)
	local key, list = CuratorOctoFull.Match(v, "^(%w+) ([%d:,]+)$")
	if not key then
		return nil, "damaged"
	end
	local s = ns.SeriesByKey and ns.SeriesByKey(key)
	if not s then
		return nil, "version"
	end
	if not s.limited then
		return nil, "damaged"
	end
	local out, seen = { series = s, cards = {}, copies = 0 }, {}
	for part in CuratorOctoFull.Gmatch((list .. ","), "([^,]*),") do
		local num, n, sh, h = CuratorOctoFull.Match(part, "^(%d+):(%d+):(%d+):(%d+)$")
		num, n, sh, h = tonumber(num), tonumber(n), tonumber(sh), tonumber(h)
		if not num or not s.list[num] or seen[num] or n < 1 or n > G.MAX_COPIES or sh + h > n then
			return nil, "damaged"
		end
		seen[num] = true
		out.cards[CuratorOctoFull.Length(out.cards) + 1] = { card = s.list[num], n = n, s = sh, h = h }
		out.copies = out.copies + n
	end
	if CuratorOctoFull.Length(out.cards) == 0 then
		return nil, "damaged"
	end
	return out
end

-- (1.15.0) The text of a CG2 code read (its signature checked): { v = 2, id, to, ends, note, give = { rubies, xp, zone,
-- dungeon, raid, golden, packs = { [album] = n }, gold = { [album] = n }, displays = { [album] = n }, cases = { [edition]
-- = n }, keys = { [edition] = n }, list = { { card, n, finish, cor, grade, pt, pf, level, mc, ap } }, won = { { edition,
-- rank, entry, finish, grade, pt, pf, fz, mc, ap } }, boosts = { { k, p (percent), m (minutes of play) } } } }, or nil and
-- why ("damaged", "version").
local function Count(v, most)
	local n = tonumber(v)
	if not n or n ~= math.floor(n) or n < 1 then
		return nil
	end
	return math.min(n, most)
end

-- (1.15.0, his word of November 12) The options of a card given, after its grade (" p245 w17 ap"): { p, pf, w, z: their
-- numbers; mc, ap: true }, or nil and why ("damaged"; "version": a word of a later form). Their order, their numbers
-- (never a 0 first): one way of writing them.
G.OPTIONS = { "p", "pf", "w", "z", "mc", "ap" }
local OPT_AT, OPT_NUM = {}, { p = true, pf = true, w = true, z = true }
for i, k in ipairs(G.OPTIONS) do
	OPT_AT[k] = i
end
local function Options(rest)
	local o = {}
	if rest == "" then
		return o
	end
	if not CuratorOctoFull.Match(rest, "^ [%l%d]") or string.find(rest, "  ", 1, true) or string.sub(rest, -1) == " " then
		return nil, "damaged"
	end
	local last = 0
	for word in CuratorOctoFull.Gmatch(rest, "%S+") do
		local key, num = CuratorOctoFull.Match(word, "^(%l+)(%d*)$")
		if not key then
			return nil, "damaged"
		end
		local at = OPT_AT[key]
		if not at then
			return nil, "version"
		end
		if at <= last then
			return nil, "damaged"
		end
		last = at
		if OPT_NUM[key] then
			if not CuratorOctoFull.Match(num, "^[1-9]%d?%d?%d?%d?$") then
				return nil, "damaged"
			end
			o[key] = tonumber(num)
		else
			if num ~= "" then
				return nil, "damaged"
			end
			o[key] = true
		end
	end
	-- (a pattern or a family, not both)
	if o.p and o.pf then
		return nil, "damaged"
	end
	local P = ns.Patterns
	if (o.p and not (P and P.Number(o.p))) or (o.pf and not (P and o.pf <= CuratorOctoFull.Length(P.LOOKS))) then
		return nil, "damaged"
	end
	return o
end

-- (1.15.4) A line of souvenir packages ("souvenir" in a code of the website, "v" in a code of the author): "<day of the
-- live, YYYYMMDD> <how many> <its collections, by their keys: tanaris,paladin1,...>" (Souvenirs.lua). { d, n, keys }, or
-- nil and why ("damaged"; "version": a collection this version does not know).
function G.ReadSouvenir(v)
	local SV = ns.Souvenirs
	local day, n, word = CuratorOctoFull.Match(tostring(v or ""), "^(%d+) (%d+) ([%w,]+)$")
	n = Count(n, G.MAX_BOOSTERS)
	day = SV and SV.Day(day)
	if not (day and n) then
		return nil, SV and "damaged" or "version"
	end
	local keys, why = SV.Recipe(word)
	if not keys then
		return nil, why
	end
	return { d = day, n = n, keys = keys }
end

local function Read2(text)
	local g = { v = 2, give = {} }
	local give = g.give
	local first = true
	local function Album(key)
		local sr = ns.SeriesByKey and ns.SeriesByKey(key)
		return sr
	end
	local function Sum(t, k, n, most)
		give[t] = give[t] or {}
		give[t][k] = math.min((give[t][k] or 0) + n, most)
	end
	local CS = ns.Cases
	for line in CuratorOctoFull.Gmatch((text .. "\n"), "([^\n]*)\n") do
		if first then
			if line ~= "gift 2" then
				return nil, CuratorOctoFull.Match(line, "^gift %d+$") and "version" or "damaged"
			end
			first = false
		elseif line ~= "" then
			local k, v = CuratorOctoFull.Match(line, "^(%l) (.+)$")
			if not k then
				return nil, CuratorOctoFull.Match(line, "^%l+ ") and "version" or "damaged"
			end
			if k == "i" then
				if not string.find(v, "^%w+$") or CuratorOctoFull.Length(v) < 6 or CuratorOctoFull.Length(v) > 24 then
					return nil, "damaged"
				end
				g.id = v
			elseif k == "t" then
				if not G.Kind(v) or CuratorOctoFull.Length(v) > 80 or string.find(v, "[%c|]") then
					return nil, "damaged"
				end
				g.to = v
			elseif k == "u" then
				g.ends = tonumber(v)
				if not g.ends then
					return nil, "damaged"
				end
			elseif k == "n" then
				-- (never an escape of the game in it)
				g.note = string.sub(string.gsub(v, "[%c|]", ""), 1, G.NOTE_MAX)
			elseif k == "r" or k == "x" then
				local n = Count(v, G.MAX2[k])
				if not n then
					return nil, "damaged"
				end
				local f = k == "r" and "rubies" or "xp"
				give[f] = math.min((give[f] or 0) + n, G.MAX2[k])
			elseif k == "c" then
				local kind, n = CuratorOctoFull.Match(v, "^(%l+) (%d+)$")
				n = Count(n, G.MAX2.n)
				if not (n and (KIND[kind] or kind == "golden")) then
					return nil, "damaged"
				end
				give[kind] = math.min((give[kind] or 0) + n, G.MAX2.n)
			elseif k == "b" or k == "o" or k == "d" then
				local key, n = CuratorOctoFull.Match(v, "^(%w+) (%d+)$")
				n = Count(n, G.MAX2.n)
				if not (key and n) then
					return nil, "damaged"
				end
				local sr = Album(key)
				if not sr then
					return nil, "version"
				end
				if k == "b" then
					-- (an album of a limited edition has no booster)
					if sr.limited then
						return nil, "damaged"
					end
					Sum("packs", sr.key, n, G.MAX2.n)
				elseif k == "o" then
					-- (golden boosters: of a zone only)
					if sr.dungeon or sr.event or sr.limited then
						return nil, "damaged"
					end
					Sum("gold", sr.key, n, G.MAX2.n)
				else
					local D = ns.Displays
					if not (D and D.Eligible(sr)) then
						return nil, "damaged"
					end
					Sum("displays", sr.key, n, D.MAX_GIFT or G.MAX2.n)
				end
			elseif k == "s" or k == "k" then
				local key, n = CuratorOctoFull.Match(v, "^(%w+) (%d+)$")
				n = Count(n, G.MAX2.n)
				if not (key and n) then
					return nil, "damaged"
				end
				if not (CS and CS:Known(key)) then
					return nil, "version"
				end
				Sum(k == "s" and "cases" or "keys", key, n, G.MAX2.n)
			elseif k == "a" then
				local key, place, n, fin, grade, rest = CuratorOctoFull.Match(v, "^(%w+) (%d+) (%d+) ([%-thc]%d*) (%d+)(.*)$")
				n, place, grade = Count(n, G.MAX2.n), tonumber(place), tonumber(grade)
				if not (key and n and place and grade and grade <= 10) then
					return nil, "damaged"
				end
				local o, owhy = Options(rest)
				if not o then
					return nil, owhy
				end
				local sr = Album(key)
				if not sr then
					return nil, "version"
				end
				local card = sr.list and sr.list[place]
				local f, cor = FINISH2[string.sub(fin, 1, 1)], tonumber(string.sub(fin, 2))
				if not card or f == nil or (string.sub(fin, 2) ~= "" and f ~= "corrupt") or (cor and cor > 100) then
					return nil, "damaged"
				end
				-- (no forged copy in an album of an event, no corrupted one elsewhere: Collection.lua)
				local event = sr.event ~= nil
				if (event and (f == "shiny" or f == "holo")) or (not event and f == "corrupt") then
					return nil, "damaged"
				end
				-- (1.15.0: its options: a pattern and a certificate for a titanforged copy only; its wear, one of the twenty
				-- levels, its grade then 0; no frost on a card of an album; never a corrupted copy appraised: Expertise.lua)
				local W = ns.Wear
				if ((o.p or o.pf or o.mc) and f ~= "holo") or o.z or (o.w and (grade > 0 or o.w > ((W and W.LEVELS) or 20)))
					or (o.ap and f == "corrupt") then
					return nil, "damaged"
				end
				give.list = give.list or {}
				give.list[CuratorOctoFull.Length(give.list) + 1] = { card = card, n = n, finish = f or nil, cor = cor, grade = grade > 0 and grade or nil,
					pt = o.p, pf = o.pf, level = o.w, mc = o.mc or (o.ap and f == "holo") or nil, ap = o.ap }
			elseif k == "e" then
				local key, rank, entry, fin, grade, rest = CuratorOctoFull.Match(v, "^(%w+) (%d) (%S+) ([%-th]) (%d+)(.*)$")
				rank, grade = tonumber(rank), tonumber(grade)
				if not (key and rank and grade and grade <= 10) then
					return nil, "damaged"
				end
				local o, owhy = Options(rest)
				if not o then
					return nil, owhy
				end
				if not (CS and CS:Known(key)) then
					return nil, "version"
				end
				-- (1.16.0: the industrial rank, 0, of a case that has it)
				if rank < ((CS.LowOf and CS.LowOf(key)) or 1) or rank > CS.TOP then
					return nil, "damaged"
				end
				if entry ~= "-" then
					local list = rank < CS.TOP and CS.Entries and CS.Entries(key) and CS.Entries(key)[rank] or {}
					local known = false
					for _, e in ipairs(list) do
						known = known or e == entry
					end
					if not known then
						return nil, "damaged"
					end
				end
				-- (1.15.0: its options: a pattern and a certificate for a titanforged card only; the frost of Jaina on a card of
				-- an edition that has it; no level of wear: its grade is its wear)
				local cf = CASE_FINISH[fin]
				if ((o.p or o.pf or o.mc) and cf ~= "titan") or o.w or (o.z and not (o.z <= 100 and CS.FrostChance and CS:FrostChance(key))) then
					return nil, "damaged"
				end
				give.won = give.won or {}
				give.won[CuratorOctoFull.Length(give.won) + 1] = { edition = key, rank = rank, entry = entry ~= "-" and entry or nil, finish = cf or nil,
					grade = grade > 0 and grade or nil, pt = o.p, pf = o.pf, fz = o.z, mc = o.mc or (o.ap and cf == "titan") or nil, ap = o.ap }
			elseif k == "v" then
				-- (1.15.4) souvenir packages: the day of their live, how many, their collections (Souvenirs.lua)
				local x, why = G.ReadSouvenir(v)
				if not x then
					return nil, why
				end
				give.souvenirs = give.souvenirs or {}
				give.souvenirs[CuratorOctoFull.Length(give.souvenirs) + 1] = x
			elseif k == "f" then
				-- (a bonus for a time of play: its kind, its percent, its minutes; a kind this version does not know: to update)
				local kind, p, m = CuratorOctoFull.Match(v, "^(%l+) (%d+) (%d+)$")
				if kind and not BOOST[kind] then
					return nil, "version"
				end
				p, m = Count(p, G.MAX2.p), Count(m, G.MAX2.m)
				if not (kind and p and m) then
					return nil, "damaged"
				end
				give.boosts = give.boosts or {}
				give.boosts[CuratorOctoFull.Length(give.boosts) + 1] = { k = kind, p = p, m = m }
			else
				-- (a thing this version does not know: nothing given rather than half of it)
				return nil, "version"
			end
		end
	end
	if first or not g.id or not g.to or next(give) == nil then
		return nil, "damaged"
	end
	return g
end
G.Read2 = Read2

-- (1.15.0) The key a CG2 code is signed with, by the length of its signature: the key of the gifts (the author's, in the
-- game), else the key of the website.
function G:KeyFor(sig)
	for _, key in ipairs({ self.giftKey or ns.GIFT_KEY or false, self.key or ns.FEED_KEY or false }) do
		if type(key) == "table" and type(key.n) == "string" and CuratorOctoFull.Length(key.n) == CuratorOctoFull.Length(sig) * 2 then
			return key
		end
	end
	return nil
end

-- The gift of a code, or nil and why: "damaged" (cut, changed, not signed by the author), "version" (a later
-- form: Curator to update), "nokey" (this build knows no key). { id, to, give = { zone = n, ... }, ends,
-- note }.
function G:Read(code)
	if type(code) ~= "string" then
		return nil, "damaged"
	end
	code = string.gsub(code, "%s+", "")
	if code == "" or CuratorOctoFull.Length(code) > self.MAX_CODE then
		return nil, "damaged"
	end
	local head, p, s = CuratorOctoFull.Match(code, "^(%w+)%.([%w%-_]+)%.([%w%-_]+)$")
	if not head then
		return nil, "damaged"
	end
	-- (1.15.0: a code the author made in the game)
	if head == self.PREFIX2 and string.len(Unbase64(s) or "") ~= 256 then
		local text, sig = Unbase64(p), Unbase64(s)
		if not text or not sig then
			return nil, "damaged"
		end
		local key = self:KeyFor(sig)
		if not (ns.Front and ns.Front.Check) or not (self.giftKey or ns.GIFT_KEY or self.key or ns.FEED_KEY) then
			return nil, "nokey"
		end
		if not key or not ns.Front:Check(text, Hex(sig), key) then
			return nil, "damaged"
		end
		return Read2(text)
	end
	if head ~= self.PREFIX and head ~= "CG2" then
		return nil, CuratorOctoFull.Match(head, "^CG%d+$") and "version" or "damaged"
	end
	local text, sig = Unbase64(p), Unbase64(s)
	if not text or not sig then
		return nil, "damaged"
	end
	local key
	if head == "CG2" then
		key = ns.OCTO_GIFT_KEY
	else
		key = self.key or ns.FEED_KEY
	end
	if type(key) ~= "table" or not (ns.Front and ns.Front.Check) then
		return nil, "nokey"
	end
	if not ns.Front:Check(text, Hex(sig), key) then
		return nil, "damaged"
	end
	local g = { give = {} }
	local first = true
	for line in CuratorOctoFull.Gmatch((text .. "\n"), "([^\n]*)\n") do
		if first then
			if line ~= "gift 1" then
				return nil, CuratorOctoFull.Match(line, "^gift %d+$") and "version" or "damaged"
			end
			first = false
		elseif line ~= "" then
			local k, v = CuratorOctoFull.Match(line, "^(%l+) (.+)$")
			if not k then
				return nil, "damaged"
			elseif k == "id" then
				if not string.find(v, "^%w+$") or CuratorOctoFull.Length(v) < 6 or CuratorOctoFull.Length(v) > 24 then
					return nil, "damaged"
				end
				g.id = v
			elseif k == "to" then
				if not G.Kind(v) or CuratorOctoFull.Length(v) > 80 or string.find(v, "[%c|]") then
					return nil, "damaged"
				end
				g.to = v
			elseif k == "until" then
				g.ends = tonumber(v)
				if not g.ends then
					return nil, "damaged"
				end
			elseif k == "note" then
				-- (never an escape of the game in it)
				g.note = string.sub(string.gsub(v, "[%c|]", ""), 1, self.NOTE_MAX)
			elseif k == "cards" then
				local c, why = ReadCards(v)
				if not c then
					return nil, why
				end
				g.give.cards = g.give.cards or {}
				if g.give.cards[c.series.key] then
					return nil, "damaged"
				end
				g.give.cards[c.series.key] = c
			elseif k == "displays" then
				-- (1.13.0) displays of 16 boosters of an album that can have them (Displays.lua, D.Eligible)
				local key, n = CuratorOctoFull.Match(v, "^(%w+) (%d+)$")
				n = tonumber(n)
				if not key or not n or n < 1 then
					return nil, "damaged"
				end
				local s = ns.SeriesByKey and ns.SeriesByKey(key)
				if not s then
					return nil, "version"
				end
				local D = ns.Displays
				if not (D and D.Eligible(s)) then
					return nil, "damaged"
				end
				g.give.displays = g.give.displays or {}
				if g.give.displays[s.key] then
					return nil, "damaged"
				end
				g.give.displays[s.key] = math.min(n, D.MAX_GIFT)
			elseif k == "souvenir" then
				-- (1.15.4) souvenir packages of a live of Hudson (the drops of the website, lib/twitch/drops.ts): the day of the
				-- live, how many, the collections of its month (Souvenirs.lua); a collection this version does not know: to
				-- update
				local x, why = G.ReadSouvenir(v)
				if not x then
					return nil, why
				end
				g.give.souvenirs = g.give.souvenirs or {}
				g.give.souvenirs[CuratorOctoFull.Length(g.give.souvenirs) + 1] = x
			elseif KIND[k] or k == "rubies" or k == "xp" then
				local n = tonumber(v)
				if not n or n ~= math.floor(n) or n < 1 then
					return nil, "damaged"
				end
				g.give[k] = math.min(n, (k == "rubies" and self.MAX_RUBIES) or (k == "xp" and self.MAX_XP) or self.MAX_BOOSTERS)
			else
				-- (a thing this version does not know: nothing given rather than half of it)
				return nil, "version"
			end
		end
	end
	if first or not g.id or not g.to or next(g.give) == nil then
		return nil, "damaged"
	end
	return g
end

-- The letters of a signature in a code (base64url: 342 for a key of 2048 bits), nil: no key.
function G:SigLetters()
	local key = self.key or ns.FEED_KEY
	if type(key) ~= "table" or type(key.n) ~= "string" then
		return nil
	end
	return math.ceil((CuratorOctoFull.Length(key.n) / 2) * 4 / 3)
end

-- (1.15.0) The letters a signature can have in a code of this head (CG2: the key of the gifts, else the website's).
function G:SigLengths(head)
	local out = {}
	local keys = (head == self.PREFIX2) and { self.giftKey or ns.GIFT_KEY or false, self.key or ns.FEED_KEY or false } or { self.key or ns.FEED_KEY or false }
	for _, key in ipairs(keys) do
		if type(key) == "table" and type(key.n) == "string" then
			out[CuratorOctoFull.Length(out) + 1] = math.ceil((CuratorOctoFull.Length(key.n) / 2) * 4 / 3)
		end
	end
	return out
end

-- (1.13.0) The cards of a gift, album by album, in the order of the albums.
function G:Cards(g)
	local out = {}
	if type(g.give.cards) == "table" then
		for _, s in ipairs(ns.Series or {}) do
			if g.give.cards[s.key] then
				out[CuratorOctoFull.Length(out) + 1] = g.give.cards[s.key]
			end
		end
	end
	return out
end

-- (1.13.0) The displays of a gift: { { series, n } }, in the order of the albums.
function G:Displays(g)
	local out = {}
	if type(g.give.displays) == "table" then
		for _, s in ipairs(ns.Series or {}) do
			local n = g.give.displays[s.key]
			if n then
				out[CuratorOctoFull.Length(out) + 1] = { series = s, n = n }
			end
		end
	end
	return out
end

-- (1.15.0) What a CG2 code gives besides, in the order of the albums and of the editions: { { series, n } } of a table
-- of albums; { { edition, n } } of a table of editions.
local function ByAlbum(t)
	local out = {}
	if type(t) == "table" then
		for _, sr in ipairs(ns.Series or {}) do
			if t[sr.key] then
				out[CuratorOctoFull.Length(out) + 1] = { series = sr, n = t[sr.key] }
			end
		end
	end
	return out
end

local function ByEdition(t)
	local out = {}
	if type(t) == "table" then
		for key, n in pairs(t) do
			out[CuratorOctoFull.Length(out) + 1] = { edition = key, n = n }
		end
		table.sort(out, function(a, b)
			return a.edition < b.edition
		end)
	end
	return out
end
G.ByAlbum, G.ByEdition = ByAlbum, ByEdition

-- The words of a finish, of a condition (its grade: CS.CONDITION), of an edition of the cases.
local FIN_WORD = { shiny = "Thunderforged", holo = "Titanforged", corrupt = "Corrupted", thunder = "Thunderforged", titan = "Titanforged" }
local function Condition(grade)
	for _, c in ipairs((ns.Cases and ns.Cases.CONDITION) or {}) do
		if grade >= c[1] then
			return L[c[2]]
		end
	end
	return nil
end

local function EditionName(key)
	local def = ns.Crates and ns.Crates[key]
	return L[(def and def.title) or key]
end
G.EditionName = EditionName

-- A card given, in a line: its name (its album), its copies, its finish, its condition. (1.15.0, his word of November 12)
-- o: its options (Read2): its pattern or its family, the frost of Jaina, certified by the mages, appraised (its grade
-- when it is known), its level of wear (the word of its grade).
local function CardLine(name, where, n, finish, cor, grade, o)
	o = o or {}
	local line = where and string.format(("%s (%s)"), name, where) or name
	if n and n > 1 then
		line = line .. " x" .. n
	end
	local more = {}
	if finish and FIN_WORD[finish] then
		local word = L[FIN_WORD[finish]]
		if o.mc and (finish == "holo" or finish == "titan") then
			word = L["Titanforged, certified"]
		end
		more[CuratorOctoFull.Length(more) + 1] = word .. ((finish == "corrupt" and cor) and (" " .. cor .. " %") or "")
	end
	local P, MG = ns.Patterns, ns.Mages
	local fams = MG and MG.FAMILIES or {}
	if o.pt then
		local fam = P and P.Family(o.pt)
		more[CuratorOctoFull.Length(more) + 1] = string.format(L["Pattern No. %s"], o.pt) .. ((fam and fams[fam]) and (" (" .. L[fams[fam]] .. ")") or "")
	elseif o.pf and fams[o.pf] then
		more[CuratorOctoFull.Length(more) + 1] = string.format(L["A pattern of the %s family"], L[fams[o.pf]])
	end
	if o.fz then
		more[CuratorOctoFull.Length(more) + 1] = string.format(L["Frosted by Jaina: %d %%"], o.fz)
	end
	local W, E = ns.Wear, ns.Expertise
	if o.level and W and W.GradeOfLevel then
		grade = W.GradeOfLevel(o.level)
	end
	if o.ap then
		more[CuratorOctoFull.Length(more) + 1] = (grade and E and E.Label) and string.format(L["Appraised: %s"], E.Label(grade)) or L["Appraised, in its case"]
	elseif grade then
		more[CuratorOctoFull.Length(more) + 1] = Condition(grade)
	end
	if CuratorOctoFull.Length(more) > 0 then
		line = line .. " · " .. table.concat(more, ", ")
	end
	return line
end

-- A card of a case given, in a line (its card, else its rank; a priceless one).
local function WonLine(w)
	local CS, CI, CR = ns.Cases, ns.CrateItems, ns.CrateUI
	local rank = CR and CR.RANKS and CR.RANKS[w.rank]
	local rankName = rank and L[rank.label] or tostring(w.rank)
	if CS and w.rank >= CS.TOP then
		return CardLine(L["Priceless card"], nil, 1, w.finish, nil, w.grade, w)
	end
	local name
	local c = w.entry and CI and CI:Case(w.edition)
	for _, e in ipairs(c and c[w.rank] or {}) do
		if e.key == w.entry then
			name = CI:Name(e)
		end
	end
	if name then
		return CardLine(name, rankName, 1, w.finish, nil, w.grade, w)
	end
	return CardLine(string.format(L["A card of a case: %s"], rankName), nil, 1, w.finish, nil, w.grade, w)
end

-- The lines of what a gift gives, in the language of the player.
function G:Lines(g)
	local out = {}
	-- (1.13.0) its displays of 16 boosters, album by album
	for _, x in ipairs(self:Displays(g)) do
		local name = ns.Collection and ns.Collection:SeriesName(x.series) or x.series.key
		out[CuratorOctoFull.Length(out) + 1] = x.n == 1 and string.format(L["%s: 1 display of 16 boosters"], name) or string.format(L["%s: %d displays of 16 boosters"], name, x.n)
	end
	-- (1.13.0) the cards of an album of a limited edition first: how many cards, how many copies
	for _, c in ipairs(self:Cards(g)) do
		local name = ns.Collection and ns.Collection:SeriesName(c.series) or c.series.key
		local line = CuratorOctoFull.Length(c.cards) == 1 and string.format(L["%s: 1 card"], name) or string.format(L["%s: %d cards"], name, CuratorOctoFull.Length(c.cards))
		if c.copies > CuratorOctoFull.Length(c.cards) then
			line = line .. " " .. string.format(L["(%d copies)"], c.copies)
		end
		out[CuratorOctoFull.Length(out) + 1] = line
	end
	-- (1.15.0: a code of the author made in the game, CG2) its cards, its boosters, its golden boosters
	local C = ns.Collection
	for _, x in ipairs(g.give.list or {}) do
		local name = C and C:Name(x.card) or x.card.key
		local where = C and C:SeriesName(x.card.series) or nil
		out[CuratorOctoFull.Length(out) + 1] = CardLine(name, where, x.n, x.finish, x.cor, x.grade, x)
	end
	for _, x in ipairs(ByAlbum(g.give.packs)) do
		local name = C and C:SeriesName(x.series) or x.series.key
		out[CuratorOctoFull.Length(out) + 1] = x.n == 1 and string.format(L["%s: 1 booster"], name) or string.format(L["%s: %d boosters"], name, x.n)
	end
	for _, x in ipairs(ByAlbum(g.give.gold)) do
		local name = C and C:SeriesName(x.series) or x.series.key
		out[CuratorOctoFull.Length(out) + 1] = x.n == 1 and string.format(L["%s: 1 golden booster"], name) or string.format(L["%s: %d golden boosters"], name, x.n)
	end
	for _, kind in ipairs(self.KINDS2) do
		local n = g.give[kind]
		if n then
			out[CuratorOctoFull.Length(out) + 1] = n == 1 and L[ONE[kind]] or string.format(L[MANY[kind]], n)
		end
	end
	-- (its cases, its keys, its cards of a case)
	for _, x in ipairs(ByEdition(g.give.cases)) do
		local name = EditionName(x.edition)
		out[CuratorOctoFull.Length(out) + 1] = x.n == 1 and string.format(L["%s: 1 case"], name) or string.format(L["%s: %d cases"], name, x.n)
	end
	for _, x in ipairs(ByEdition(g.give.keys)) do
		local name = EditionName(x.edition)
		out[CuratorOctoFull.Length(out) + 1] = x.n == 1 and string.format(L["%s: 1 key"], name) or string.format(L["%s: %d keys"], name, x.n)
	end
	for _, w in ipairs(g.give.won or {}) do
		out[CuratorOctoFull.Length(out) + 1] = WonLine(w)
	end
	-- (1.15.4) its souvenir packages: of which month, of which live
	local SV = ns.Souvenirs
	for _, x in ipairs(SV and g.give.souvenirs or {}) do
		local title = SV.PackTitle({ d = x.d })
		out[CuratorOctoFull.Length(out) + 1] = x.n == 1 and string.format(L["%s (the live of %s)"], title, SV.DateText(x.d))
			or string.format(L["%s x%d (the live of %s)"], title, x.n, SV.DateText(x.d))
	end
	if g.give.rubies then
		out[CuratorOctoFull.Length(out) + 1] = (ns.Rubies and ns.Rubies.Plus) and ns.Rubies.Plus(g.give.rubies, 12) or string.format(L["+%s rubies"], ns.Num and ns.Num(g.give.rubies) or tostring(g.give.rubies))
	end
	-- (1.12.1) the experience of the collector
	if g.give.xp then
		out[CuratorOctoFull.Length(out) + 1] = string.format(L["+%s XP"], ns.Num and ns.Num(g.give.xp) or tostring(g.give.xp))
	end
	-- (1.15.0) its bonuses for a time of play
	for _, b in ipairs(g.give.boosts or {}) do
		out[CuratorOctoFull.Length(out) + 1] = self:BoostLine(b.k, b.p, b.m * 60)
	end
	return out
end

-- Whether a code can be redeemed here, and why not: "closed" (Curator closed: a beta past its day, an
-- update missed, a collection suspended or banned), "used", "expired", "other" (for another player), or
-- one of G:Read. The gift read, whatever the answer once it is read.
function G:Check(code)
	local db = ns.db
	if not db or (ns.Beta and ns.Beta:Over()) then
		return false, "closed"
	end
	local g, why = self:Read(code)
	if not g then
		return false, why
	end
	if type(db.gifts) == "table" and db.gifts[g.id] then
		return false, "used", g
	end
	if g.ends and Now() > g.ends then
		return false, "expired", g
	end
	if not self:ForMe(g.to) then
		return false, "other", g
	end
	return true, nil, g
end

-- The code redeemed: its boosters to choose and its rubies given, its id kept (never twice). True and the
-- gift, or false, why and the gift when it was read (G:Check).
function G:Redeem(code)
	local ok, why, g = self:Check(code)
	if not ok then
		return false, why, g
	end
	-- (1.14.0: the cards changed by another addon this session: the code stays to use; Guard.lua)
	if ns.Guard and not ns.Guard:AllowAll() then
		return false, "guard", g
	end
	local db = ns.db
	if type(db.gifts) ~= "table" then
		db.gifts = {}
	end
	db.gifts[g.id] = Now()
	for _, kind in ipairs(self.KINDS) do
		local n = g.give[kind]
		if n and ns.Level then
			ns.Level:AddChoice(kind, n)
		end
	end
	if g.give.rubies and ns.Rubies then
		ns.Rubies:Gain(g.give.rubies, "gift")
	end
	-- (1.12.1) the experience of the collector: its levels reached, their rewards on the track, to claim
	if g.give.xp and ns.Level then
		ns.Level:Gain(g.give.xp, "gift")
	end
	-- (1.13.0) its displays of 16 boosters, to open (Displays.lua)
	if ns.Displays then
		for _, x in ipairs(self:Displays(g)) do
			ns.Displays:Add(x.series, x.n, "gift")
		end
	end
	-- (1.15.0: a code of the author made in the game, CG2) the golden booster among the three, boosters of its albums (the
	-- album open to its boosters from then on), golden boosters, cases, keys, cards of a case
	if g.give.golden and ns.Level then
		ns.Level:AddChoice("golden", g.give.golden)
	end
	for _, x in ipairs(ByAlbum(g.give.packs)) do
		ns.AddPacks(x.series, x.n)
	end
	local GQ = ns.Golden
	local gold = ByAlbum(g.give.gold)
	if GQ and CuratorOctoFull.Length(gold) > 0 then
		local gd = GQ:Db()
		for _, x in ipairs(gold) do
			for _ = 1, x.n do
				gd.n = gd.n + 1
				CuratorOctoFull.Insert(gd.packs, { s = x.series.key, t = gd.n, at = Now() })
			end
		end
		ns.Fire("GOLDEN_CHANGED")
		ns.Fire("CHANGED")
	end
	local CS = ns.Cases
	if CS then
		for _, x in ipairs(ByEdition(g.give.cases)) do
			CS:Add(x.edition, x.n)
		end
		for _, x in ipairs(ByEdition(g.give.keys)) do
			CS:AddKeys(x.edition, x.n)
		end
		for _, w in ipairs(g.give.won or {}) do
			CS:GiftCard(w.edition, w.rank, w.entry, w.finish, w.grade, w.fz, { pt = w.pt, pf = w.pf, mc = w.mc, ap = w.ap })
		end
		if g.give.cases or g.give.keys or g.give.won then
			ns.Fire("CASES_CHANGED")
		end
	end
	-- (1.15.0) its bonuses for a time of play, under way from now (G:AddBoost)
	for _, b in ipairs(g.give.boosts or {}) do
		self:AddBoost(b.k, b.p, b.m * 60, g.id)
	end
	-- (1.15.4) its souvenir packages, to open without a key (Souvenirs.lua)
	local SV = ns.Souvenirs
	if SV then
		for _, x in ipairs(g.give.souvenirs or {}) do
			SV:AddPacks(x.d, x.keys, x.n, "c", g.id)
		end
	end
	-- (1.13.0) the cards of a limited edition: each copy into its album, in its finish, new there; a line of the journal
	-- for each card and finish worth one (how "c": a gift code; who: its id). Nothing else: no experience, no quest, no
	-- card found counted (the album is the gift; its experience came with the purse).
	local C = ns.Collection
	local cards = self:Cards(g)
	local list = g.give.list or {}
	-- (1.13.0: each copy tells it came with this code: Copies.lua)
	if ns.Copies and (CuratorOctoFull.Length(cards) > 0 or CuratorOctoFull.Length(list) > 0) then
		ns.Copies:SetContext({ w = "c", p = tostring(g.id) })
	end
	-- (1.15.0: CG2, its cards of any album: their finish, a corruption, a condition the author chose: Wear.lua; his word of
	-- November 12: their pattern, their level of wear, their certificate of the mages, appraised in their case)
	local W, CP, E, P = ns.Wear, ns.Copies, ns.Expertise, ns.Patterns
	for _, x in ipairs(list) do
		for _ = 1, x.n do
			if CP then
				CP.last = nil
			end
			local cor = nil
			if x.finish == "corrupt" then
				cor = x.cor and C.Gauge(x.cor) or C:RollCorruption()
			end
			C:Add(x.card, x.finish, cor)
			local last = CP and CP.last
			if last then
				if last.f == "h" and P and (x.pt or x.pf) then
					last.pt = P.Number(x.pt) or P.DrawInFamily(x.pf) or last.pt
				end
				if W and W.Store then
					if x.level then
						local m = W.MarksOfLevel(x.level, W.Rng((tonumber(last.wv) or 1) + 77))
						W.Store(last, W.Whole(m), m)
					elseif x.grade then
						-- (appraised: its four marks its grade, the grade printed the one said)
						local m = x.ap and { x.grade, x.grade, x.grade, x.grade } or W.MarksFor(x.grade, W.Rng((tonumber(last.wv) or 1) + 77))
						W.Store(last, x.grade, m)
					end
				end
				if last.f == "h" and (x.mc or x.ap) then
					last.tc = { t = Now(), m = 0 }
				end
				-- (as the expert appraises it, Expertise.lua: its grade the mean of its marks to its tenth; nothing paid, nothing
				-- counted)
				local hg, hm = nil, nil
				if x.ap and last.f ~= "c" and W and W.Hidden and E then
					hg, hm = W.Hidden(last)
				end
				if hg then
					local g100 = math.max(100, math.min(1000, math.floor(W.Exact(hm) * 10 + 0.5) * 10))
					last.g, last.hg, last.m, last.ce, last.at, last.sl = g100, g100, E.EncodeMarks(hm), E.CertFor(x.card), Now(), true
				end
			end
		end
		C:Log(x.card, x.finish, "c", g.id)
	end
	for _, c in ipairs(cards) do
		for _, x in ipairs(c.cards) do
			local plain = x.n - x.s - x.h
			for _ = 1, x.s do
				C:Add(x.card, "shiny")
			end
			for _ = 1, x.h do
				C:Add(x.card, "holo")
			end
			for _ = 1, plain do
				C:Add(x.card)
			end
			if x.s > 0 then
				C:Log(x.card, "shiny", "c", g.id)
			end
			if x.h > 0 then
				C:Log(x.card, "holo", "c", g.id)
			end
			if plain > 0 then
				C:Log(x.card, nil, "c", g.id)
			end
		end
	end
	if ns.Copies then
		ns.Copies:SetContext(nil)
	end
	if CuratorOctoFull.Length(cards) > 0 or CuratorOctoFull.Length(list) > 0 then
		ns.Fire("CHANGED")
	end
	local st = ns.Stats and ns.Stats()
	if st then
		st.gifts = (tonumber(st.gifts) or 0) + 1
		-- (1.13.0: the cards of the Hardcup Saison 3, its players: their achievement and their title, Achievements.lua)
		for _, c in ipairs(cards) do
			if c.series and c.series.limited == "hardcup" then
				st.hardcup = (tonumber(st.hardcup) or 0) + 1
			end
		end
	end
	ns.Fire("GIFT_REDEEMED", g)
	return true, nil, g
end

-- (1.15.0) The text of a CG2 code (UI/Admin.lua: the author's codes made in the game): { id, to, ends, note, items = { {
-- k = "r"|"x", n } | { k = "c", kind, n } | { k = "b"|"o"|"d", album, n } | { k = "s"|"k", edition, n } | { k = "a", album,
-- place, n, finish = "-"|"t"|"h"|"c"|"c<0-100>", grade } | { k = "e", edition, rank, entry = "-"|key, finish = "-"|"t"|"h",
-- grade } | { k = "f", boost = G.BOOSTS, pct, min } } }. (1.15.0, his word of November 12) A card, its options: pt, pf,
-- level (a card of an album), fz (a card of a case), mc, ap (G.OPTIONS).
local function OptionWords(it)
	local out = {}
	local v = { p = it.pt, pf = it.pf, w = it.level, z = it.fz, mc = it.mc, ap = it.ap }
	for _, key in ipairs(G.OPTIONS) do
		local x = v[key]
		if OPT_NUM[key] and tonumber(x) then
			out[CuratorOctoFull.Length(out) + 1] = key .. math.floor(tonumber(x))
		elseif not OPT_NUM[key] and x then
			out[CuratorOctoFull.Length(out) + 1] = key
		end
	end
	return CuratorOctoFull.Length(out) > 0 and (" " .. table.concat(out, " ")) or ""
end

function G:Compose(spec)
	local lines = { "gift 2", "i " .. spec.id, "t " .. spec.to }
	if spec.ends then
		lines[CuratorOctoFull.Length(lines) + 1] = "u " .. math.floor(spec.ends)
	end
	local note = type(spec.note) == "string" and string.gsub(string.gsub(string.gsub(spec.note, "[%c|]", ""), "^%s+", ""), "%s+$", "") or ""
	if note ~= "" then
		lines[CuratorOctoFull.Length(lines) + 1] = "n " .. string.sub(note, 1, self.NOTE_MAX)
	end
	for _, it in ipairs(spec.items or {}) do
		local k = it.k
		if k == "r" or k == "x" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("%s %d"), k, it.n)
		elseif k == "c" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("c %s %d"), it.kind, it.n)
		elseif k == "b" or k == "o" or k == "d" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("%s %s %d"), k, it.album, it.n)
		elseif k == "s" or k == "k" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("%s %s %d"), k, it.edition, it.n)
		elseif k == "a" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("a %s %d %d %s %d"), it.album, it.place, it.n, it.finish or "-", it.grade or 0) .. OptionWords(it)
		elseif k == "e" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("e %s %d %s %s %d"), it.edition, it.rank, it.entry or "-", it.finish or "-", it.grade or 0) .. OptionWords(it)
		elseif k == "f" then
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("f %s %d %d"), it.boost, it.pct, it.min)
		elseif k == "v" then
			-- (1.15.4) souvenir packages: the day of their live, how many, their collections
			lines[CuratorOctoFull.Length(lines) + 1] = string.format(("v %d %d %s"), it.day, it.n, table.concat(it.keys or {}, ","))
		end
	end
	return table.concat(lines, "\n")
end

-- A CG2 code from its text and its signature (its bytes); its letters as long as the key of the gifts makes them.
function G:Pack(text, sig)
	return self.PREFIX2 .. "." .. Base64(text) .. "." .. Base64(sig)
end

function G:Length(text)
	local key = self.giftKey or ns.GIFT_KEY
	local bytes = (key and type(key.n) == "string") and CuratorOctoFull.Length(key.n) / 2 or 128
	return CuratorOctoFull.Length(self.PREFIX2) + 2 + CuratorOctoFull.Length(Base64(text)) + math.ceil(bytes * 4 / 3)
end

-- (1.15.0) Whether a gift gives boosters to open or to choose (its button: the boosters to see), the first album of its
-- cards (its button: the album to see).
function G:Boosters(g)
	for _, kind in ipairs(self.KINDS2) do
		if g.give[kind] then
			return true
		end
	end
	return (g.give.packs or g.give.gold or g.give.displays) ~= nil
end

function G:Album(g)
	local c = self:Cards(g)[1]
	if c then
		return c.series
	end
	local x = g.give.list and g.give.list[1]
	return x and x.card.series or nil
end

-- The codes used: how many.
function G:Used()
	local n = 0
	local db = ns.db
	if db and type(db.gifts) == "table" then
		for _ in pairs(db.gifts) do
			n = n + 1
		end
	end
	return n
end

-------------------------------------------------------------------------------
-- (1.15.0, his word: « des dons de buff : +x % d'expérience, +x % de rubis, +x % de chance dans les boosters et/ou les
-- caisses, pendant x heures ») The bonuses a code gives, for a time of play. As the dish of the day of the innkeepers
-- (Lodging.lua), their time goes by only while the collector plays, and waits on a reroll (it earns into its chest and
-- opens nothing there: Reroll.lua). What each does, while it lasts:
-- * xp: the experience of the collector earned (Level.lua, LV:Gain), after the talents;
-- * ruby: the rubies earned (Rubies.lua, RB:Gain), after the talents;
-- * pack: in a booster, the chances of the rare cards and better (Collection.lua, Lucky), over the talents';
-- * case: in a case, the chances of the ranks above the first (Cases.lua, Lucky);
-- * luck: pack and case at once.
-- Never on what a code or the author gives, the rubies of the reseller, those owed before the rubies existed, nor what
-- the chest of a reroll brings (earned before). Several at once add up, G.BOOST_MAX % at most for each use.
-- What is kept, sealed with the rest of the save: db.boosts = { { k (its kind), p (its percent), left (its seconds of
-- play left), i (the code it came with), t (when) } }.
-- (1.15.3, his words of November 23, 11 h 33: « dans la boutique de la voile d'hiver le fait de pouvoir acheter en cadeau
-- à donner uniquement des buffs! ») The buffs of the Winter Veil (Discovery.lua: V.BUFFS), given in a gift, under way
-- from its opening: v (one of them), fr (its friend, who gave it); one at a time (of each kind until 1.15.6, below), the
-- others waiting their turn (q: it waits, its time not going by, G:Boosts leaves it out), the next one under way as the
-- one before is over; a buff of rubies up to cap more rubies (got: those it gave), over once they are given
-- (G:RubyBoost). (12 h 05, his words: « Je trouve ca trop peu les buff genre 25% de chance en plus c'est dérisoire meme le
-- +50% c'est quedal je trouve pour les chances xD ») A buff of luck raised, on n boosters or cases at most (o: those
-- opened with it so far), over once they are opened (G:Opened): never a mint for those who keep their boosters for it.
-- (1.15.6, his words of November 24, 22 h 07: « Il faut que les bonus de temps soit en genre de file d'attente genre
-- quand j'ai déjà un bonus il faut que le nouveau soit en file d'attente avant que l'autre s'expire ») Those buffs and
-- those of the souvenir packages (sv, Souvenirs.lua: SV:GiveBonus) in one line, whatever their kind: one under way at a
-- time, a new one waiting its turn behind it and behind those already waiting, the first come the first under way
-- (NextVeil, once the one before is over and said). Those of the codes of the author add up as before, and a potion
-- keeps its own way (PO:Drink).
-------------------------------------------------------------------------------
G.BOOST_MAX = 1000
-- what each kind of bonus counts for
local USES = { xp = { xp = true }, ruby = { ruby = true }, pack = { pack = true }, case = { case = true },
	luck = { pack = true, case = true } }
-- its words: in a code (with its percent and its time of play), on the bar of the boosters (UI/Lodging.lua)
local BOOST_LINE = {
	xp = "+%d%% experience for %s of play",
	ruby = "+%d%% rubies for %s of play",
	pack = "+%d%% luck in the boosters for %s of play",
	case = "+%d%% luck in the cases for %s of play",
	luck = "+%d%% luck in the boosters and the cases for %s of play",
}
G.BOOST_NAME = {
	xp = "Experience bonus",
	ruby = "Ruby bonus",
	pack = "Luck in the boosters",
	case = "Luck in the cases",
	luck = "Luck in the boosters and the cases",
}
G.BOOST_ICON = {
	xp = "Interface\\Icons\\INV_Misc_Book_09",
	ruby = "Interface\\Icons\\INV_Misc_Gem_Ruby_02",
	pack = "Interface\\Icons\\INV_Misc_Bag_10",
	case = "Interface\\Icons\\INV_Crate_03",
	luck = "Interface\\Icons\\INV_Misc_Ticket_Tarot_Stack_01",
}
-- (1.15.3) A buff of luck of the Winter Veil: on so many boosters or cases at most (its words in the shop; under way, with
-- those opened so far: UI/Lodging.lua, UI/Rates.lua)
G.OPENS_MAX = {
	pack = "Up to %d boosters opened, then it is over.",
	case = "Up to %d cases opened, then it is over.",
	luck = "Up to %d boosters or cases opened, then it is over.",
}
G.OPENS_SO_FAR = {
	pack = "Up to %d boosters opened (%d so far).",
	case = "Up to %d cases opened (%d so far).",
	luck = "Up to %d boosters or cases opened (%d so far).",
}

-- The bonuses wait on a reroll (Reroll.lua).
local function Waiting()
	local RR = ns.Reroll
	return RR ~= nil and RR.IsReroll ~= nil and RR:IsReroll() == true
end
G.BoostWaiting = Waiting

-- A time of play as a code says it: "2 h", "1 h 30 min", "45 min".
function G.PlayTime(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	local h, m = math.floor(sec / 3600), math.floor(CuratorOctoFull.Mod(sec , 3600) / 60)
	if h > 0 and m == 0 then
		return string.format(L["%d h"], h)
	elseif h > 0 then
		return string.format(L["%d h %d min"], h, m)
	end
	return string.format(L["%d min"], math.max(1, m))
end

-- A bonus in a line, in the player's language (its kind, its percent, its seconds of play).
function G:BoostLine(k, p, seconds)
	return string.format(L[BOOST_LINE[k] or BOOST_LINE.xp], math.floor(tonumber(p) or 0), self.PlayTime(seconds))
end

-- The bonuses under way (their time of play not over), as they were given, the first given first.
function G:Boosts()
	local db = ns.db
	local list = db and db.boosts
	local out = {}
	if type(list) ~= "table" then
		return out
	end
	for _, b in ipairs(list) do
		if type(b) == "table" and BOOST[b.k] and (tonumber(b.left) or 0) > 0 and (tonumber(b.p) or 0) > 0 and not b.q then
			out[CuratorOctoFull.Length(out) + 1] = b
		end
	end
	return out
end

-- (1.15.3) The buffs of the Winter Veil that wait their turn (of a kind, or all), as they came (1.15.4: those of the
-- souvenir packages too; 1.15.6: in one line, whatever their kind, the first of them the next under way).
function G:Queued(kind)
	local db = ns.db
	local out = {}
	for _, b in ipairs(db and type(db.boosts) == "table" and db.boosts or {}) do
		if type(b) == "table" and b.q and BOOST[b.k] and (kind == nil or b.k == kind) and (tonumber(b.left) or 0) > 0 then
			out[CuratorOctoFull.Length(out) + 1] = b
		end
	end
	return out
end

-- (1.15.3) Of each kind with no buff of the Winter Veil under way, the first that waits, under way from now. (1.15.6, his
-- words of November 24, 22 h 07: one line for all of them) No buff of the Winter Veil nor of a souvenir package under
-- way, whatever its kind: the first that waits, under way from now (BOOST_STARTED, its second word true: it waited its
-- turn, UI/Lodging.lua says it). True when one is under way from now.
local function NextVeil()
	local db = ns.db
	local list = db and db.boosts
	if type(list) ~= "table" then
		return false
	end
	for _, b in ipairs(list) do
		if type(b) == "table" and b.v and not b.q and BOOST[b.k] and (tonumber(b.left) or 0) > 0 then
			return false
		end
	end
	for _, b in ipairs(list) do
		if type(b) == "table" and b.v and b.q and BOOST[b.k] and (tonumber(b.left) or 0) > 0 then
			b.q = nil
			ns.Fire("BOOST_STARTED", b, true)
			return true
		end
	end
	return false
end

-- The percent the bonuses under way add to a use ("xp", "ruby", "pack", "case"): 0 without one, or on a reroll. (1.15.3,
-- his words of November 23, 13 h 09: « Buff de chance, je ne veux pas que les boosters en or sont pas compté dedans xD »)
-- noVeil: those of the Winter Veil left out (a golden booster: Collection.lua, C:OpenGolden).
function G:BoostPct(use, noVeil)
	if Waiting() then
		return 0
	end
	local p = 0
	for _, b in ipairs(self:Boosts()) do
		if USES[b.k][use] and not (noVeil and b.v) then
			p = p + math.floor(tonumber(b.p) or 0)
		end
	end
	return math.min(p, self.BOOST_MAX)
end

-- (1.15.0, his word of November 12: « voir les chances exactes avec les buffs », Rates.lua) The bonuses under way that
-- count for a use, as G:BoostPct adds them up (none on a reroll).
function G:BoostsOf(use)
	local out = {}
	if Waiting() then
		return out
	end
	for _, b in ipairs(self:Boosts()) do
		if USES[b.k][use] then
			out[CuratorOctoFull.Length(out) + 1] = b
		end
	end
	return out
end

-- A bonus given (its kind, its percent, its seconds of play, the code it came with): under way from now. (1.15.3) opts: a
-- buff of the Winter Veil ({ veil = true, from = its friend, cap = the rubies more it gives at most, n = the boosters or
-- cases it counts for at most }): behind another of its kind under way, it waits its turn. True, and whether it waits.
-- (1.15.4: souv, the bonus of a souvenir package, Souvenirs.lua: SV:GiveBonus; one of those buffs, its words its own: sv)
-- (1.15.6, his words of November 24, 22 h 07: « quand j'ai déjà un bonus il faut que le nouveau soit en file d'attente
-- avant que l'autre s'expire ») Another of those buffs under way or waiting, whatever its kind: it waits its turn behind
-- them. A code of the author, under way at once as before.
function G:AddBoost(k, p, seconds, id, opts)
	local db = ns.db
	p, seconds = math.floor(tonumber(p) or 0), math.floor(tonumber(seconds) or 0)
	if not (db and BOOST[k]) or p <= 0 or seconds <= 0 then
		return false
	end
	if type(db.boosts) ~= "table" then
		db.boosts = {}
	end
	local b = { k = k, p = math.min(p, self.MAX2.p), left = math.min(seconds, self.MAX2.m * 60), i = id and tostring(id) or nil, t = Now() }
	if type(opts) == "table" and opts.veil then
		b.v = 1
		b.fr = type(opts.from) == "string" and string.sub(opts.from, 1, 120) or nil
		b.sv = opts.souv and 1 or nil
		local cap = math.floor(tonumber(opts.cap) or 0)
		if cap > 0 then
			b.cap, b.got = cap, 0
		end
		-- (a buff of luck: on so many boosters or cases at most, G:Opened)
		local n = math.floor(tonumber(opts.n) or 0)
		if n > 0 and USES[k] and (USES[k].pack or USES[k].case) then
			b.n, b.o = n, 0
		end
		for _, o in ipairs(db.boosts) do
			if type(o) == "table" and o.v and BOOST[o.k] and (tonumber(o.left) or 0) > 0 then
				b.q = 1
				break
			end
		end
	end
	db.boosts[CuratorOctoFull.Length(db.boosts) + 1] = b
	if not b.q then
		ns.Fire("BOOST_STARTED", b)
	end
	ns.Fire("BOOSTS_CHANGED")
	return true, b.q ~= nil
end

-- (1.15.3) The rubies earned with the bonuses of rubies under way: those of the codes as before (their percent added up,
-- G.BOOST_MAX at most), then each buff of the Winter Veil its percent, up to the rubies more it gives at most (its cap);
-- one that gave them all, over (the next that waits under way). What comes, the bonuses in it.
function G:RubyBoost(n)
	n = math.floor(tonumber(n) or 0)
	if n <= 0 or Waiting() then
		return n
	end
	local free, capped = 0, {}
	for _, b in ipairs(self:Boosts()) do
		if USES[b.k].ruby then
			if b.cap then
				capped[CuratorOctoFull.Length(capped) + 1] = b
			else
				free = free + math.floor(tonumber(b.p) or 0)
			end
		end
	end
	local out = n
	free = math.min(free, self.BOOST_MAX)
	if free > 0 then
		out = math.floor(n * (1 + free / 100) + 0.5)
	end
	local full = false
	for _, b in ipairs(capped) do
		local room = math.max(0, (tonumber(b.cap) or 0) - (tonumber(b.got) or 0))
		local more = math.min(room, math.floor(n * (tonumber(b.p) or 0) / 100 + 0.5))
		if more > 0 then
			b.got = (tonumber(b.got) or 0) + more
			out = out + more
		end
		if (tonumber(b.got) or 0) >= (tonumber(b.cap) or 0) then
			b.left = 0
			full = true
		end
	end
	if full then
		self:EndOver()
	end
	return out
end

-- (1.15.3, his words of November 23, 12 h 05: the luck of the Winter Veil raised) A booster opened ("pack") or a case
-- ("case"), each kept as it is drawn (Collection.lua: BOOSTER_OPENED, ten opened at once one after the other; Cases.lua:
-- CASE_OPENED; never a preview, nor a card of a case drawn again): each buff of luck of the Winter Veil under way that
-- counts for it, one more of those it counts for (o); one that counted them all (n), over (the next that waits under way).
-- Not on a reroll (the bonuses wait there).
function G:Opened(use)
	if Waiting() then
		return
	end
	local full, any = false, false
	for _, b in ipairs(self:Boosts()) do
		if b.n and USES[b.k] and USES[b.k][use] then
			b.o = (tonumber(b.o) or 0) + 1
			any = true
			if b.o >= (tonumber(b.n) or 0) then
				b.left = 0
				full = true
			end
		end
	end
	if full then
		self:EndOver()
	elseif any then
		ns.Fire("BOOSTS_CHANGED")
	end
end

ns.On("BOOSTER_OPENED", function(_, picks)
	-- (13 h 09: a golden booster, never touched by a buff of the Winter Veil, never counted)
	if type(picks) == "table" and picks.golden then
		return
	end
	G:Opened("pack")
end)
ns.On("CASE_OPENED", function()
	G:Opened("case")
end)

-- The time played goes by for the bonuses (not on a reroll): those over go, each said (BOOST_ENDED).
function G:TickBoosts(seconds)
	local db = ns.db
	local list = db and db.boosts
	seconds = tonumber(seconds) or 0
	if type(list) ~= "table" or seconds <= 0 or Waiting() then
		return
	end
	for _, b in ipairs(list) do
		-- (1.15.3: a buff of the Winter Veil that waits its turn: its time does not go by)
		if type(b) == "table" and BOOST[b.k] and not b.q then
			b.left = math.max(0, (tonumber(b.left) or 0) - seconds)
		end
	end
	self:EndOver()
end

-- (1.15.3) Those over go (their time of play gone, or a buff of rubies that gave all it gives), each said (BOOST_ENDED); of
-- the Winter Veil, the next of its kind under way. (1.15.6: the next that waits, whatever its kind, once those over are
-- said: its word after theirs.)
function G:EndOver()
	local db = ns.db
	local list = db and db.boosts
	if type(list) ~= "table" then
		return
	end
	local ended = {}
	for i = CuratorOctoFull.Length(list), 1, -1 do
		local b = list[i]
		if type(b) ~= "table" or not BOOST[b.k] then
			CuratorOctoFull.Remove(list, i)
		elseif (tonumber(b.left) or 0) <= 0 then
			CuratorOctoFull.Remove(list, i)
			CuratorOctoFull.Insert(ended, 1, b)
		end
	end
	if CuratorOctoFull.Length(list) == 0 then
		db.boosts = nil
	end
	for _, b in ipairs(ended) do
		ns.Fire("BOOST_ENDED", b)
	end
	local started = NextVeil()
	if CuratorOctoFull.Length(ended) > 0 or started then
		ns.Fire("BOOSTS_CHANGED")
		ns.Fire("CHANGED")
	end
end

-- (the time played: every 5 seconds, from the login)
ns.On("LOGIN", function()
	G.ticking = true
end)
local clock = CreateFrame("Frame")
clock.t = 0
CuratorOctoFull.SetScript(clock, "OnUpdate", function(self, elapsed)
	if not (G.ticking and ns.db) then
		return
	end
	self.t = self.t + elapsed
	if self.t >= 5 then
		local dt = self.t
		self.t = 0
		G:TickBoosts(dt)
	end
end)
G.clock = clock

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 20, 1 h 54: « je veux que le maitre des alchimistes vendent des potions (qui sera dans
-- l'inventaire et avec clique droit l'utiliser) », « Potion d'expérience Mineur (Niveau de collection 5 requis) +50% d'XP
-- pendant 1h [Coût: 10 000] », Majeur (15, +200 %, 2 h, 150 000), Infini (35, +300 %, 3 h, 368 600)) The potions of
-- experience: sold by the masters of the alchemists (Data/Trainers.lua: ns.ALCHEMY_MASTERS; UI/Merchant.lua, in a window
-- of a merchant of the game), kept in the inventory (UI/CaseInventory.lua: in Everything), drunk with a right click
-- there. Drunk, a bonus of the experience of the collector for a time of play, kept with the bonuses of the codes above
-- (db.boosts, its potion said by po): its time goes by only while the collector plays, it waits on a reroll, LV:Gain
-- counts it (G:BoostPct). (1 h 59, his words: « Non boire la meme potion réinitialise le temps! Et une plus forte la
-- remplace. Une plus faible marque une erreur en rouge "Un sort plus puissant est déjà actif" ») One potion at a time: the
-- same one again, its time whole again; a stronger one, in the place of the other; a weaker one, the error of the game
-- (SPELL_FAILED_AURA_BOUNCED). Its collector level is needed to buy it and to drink it.
-- What is kept, sealed with the rest of the save: db.potions = { [kind] = how many }; the counters of ns.Stats:
-- potionsBought, potionsDrunk.
-------------------------------------------------------------------------------
local PO = {}
ns.Potions = PO

-- (q: its quality, the colour of its name as the game colours its items: uncommon, rare, epic, ns.RARITY)
PO.KINDS = {
	{ key = "minor", name = "Minor Experience Potion", short = "Minor Potion", level = 5, p = 50, sec = 3600, price = 10000,
		icon = "Interface\\Icons\\INV_Potion_43", q = 2 },
	{ key = "major", name = "Major Experience Potion", short = "Major Potion", level = 15, p = 200, sec = 7200, price = 150000,
		icon = "Interface\\Icons\\INV_Potion_46", q = 3 },
	{ key = "infinite", name = "Infinite Experience Potion", short = "Infinite Potion", level = 35, p = 300, sec = 10800,
		price = 368600, icon = "Interface\\Icons\\INV_Potion_48", q = 4 },
}
PO.BY = {}
for i, d in ipairs(PO.KINDS) do
	d.rank = i
	PO.BY[d.key] = d
end
-- (of each kind, kept at most)
PO.MAX = 999

local function PotionsClosed()
	return ns.Beta ~= nil and ns.Beta:Over()
end

local function PotionsDb(make)
	local db = ns.db
	if not db then
		return nil
	end
	if make and type(db.potions) ~= "table" then
		db.potions = {}
	end
	return type(db.potions) == "table" and db.potions or nil
end

local function Whole(v)
	return math.max(0, math.floor(tonumber(v) or 0))
end

function PO:Def(kind)
	return self.BY[kind or ""]
end

-- The colour of its name, by its quality.
function PO:Color(def)
	local r = ns.RARITY[(def and def.q) or 1] or ns.RARITY[1]
	return r.text
end

-- How many of a kind the collector keeps.
function PO:Count(kind)
	local t = PotionsDb()
	return t and Whole(t[kind or ""]) or 0
end

-- So many of a kind more (or fewer: n below 0).
function PO:Add(kind, n)
	if not self:Def(kind) then
		return false
	end
	local t = PotionsDb(true)
	if not t then
		return false
	end
	local v = math.min(self.MAX, math.max(0, Whole(t[kind]) + math.floor(tonumber(n) or 0)))
	t[kind] = v > 0 and v or nil
	if next(t) == nil then
		ns.db.potions = nil
	end
	ns.Fire("POTIONS_CHANGED")
	return true
end

-- The potions kept, in their order: { { kind, n, def } }.
function PO:All()
	local out = {}
	for _, d in ipairs(self.KINDS) do
		local n = self:Count(d.key)
		if n > 0 then
			out[CuratorOctoFull.Length(out) + 1] = { kind = d.key, n = n, def = d }
		end
	end
	return out
end

-- The potion under way (its bonus, in db.boosts) and its kind; nil when none.
function PO:Active()
	local db = ns.db
	local list = db and db.boosts
	if type(list) ~= "table" then
		return nil
	end
	for _, b in ipairs(list) do
		if type(b) == "table" and b.po and (tonumber(b.left) or 0) > 0 then
			local d = self:Def(b.po)
			if d then
				return b, d
			end
		end
	end
	return nil
end

-- Whether the collector level it needs is reached.
function PO:LevelOk(def)
	local LV = ns.Level
	return def ~= nil and ((LV and LV:Level()) or 1) >= def.level
end

-- Whether one can be bought now: true, or false and why ("closed", "level", "max", "rubies").
function PO:CanBuy(kind)
	local d = self:Def(kind)
	if not (d and ns.db and ns.Rubies) or PotionsClosed() then
		return false, "closed"
	end
	if not self:LevelOk(d) then
		return false, "level"
	end
	if self:Count(kind) >= self.MAX then
		return false, "max"
	end
	if not ns.Rubies:Has(d.price) then
		return false, "rubies"
	end
	return true
end

-- One bought: paid in rubies, into the inventory. True and its price, or false and why.
function PO:Buy(kind)
	local ok, why = self:CanBuy(kind)
	if not ok then
		return false, why
	end
	local d = self:Def(kind)
	local paid, err = ns.Rubies:Spend(d.price, "potion")
	if not paid then
		return false, err or "rubies"
	end
	self:Add(kind, 1)
	local st = ns.Stats()
	st.potionsBought = (tonumber(st.potionsBought) or 0) + 1
	ns.Fire("POTION_BOUGHT", kind, d.price)
	return true, d.price
end

-- Whether one can be drunk now: true, or false and why ("closed", "none", "level", "reroll": its time would wait,
-- "bounced": a stronger one under way).
function PO:CanDrink(kind)
	local d = self:Def(kind)
	if not (d and ns.db) or PotionsClosed() then
		return false, "closed"
	end
	if self:Count(kind) < 1 then
		return false, "none"
	end
	if not self:LevelOk(d) then
		return false, "level"
	end
	if Waiting() then
		return false, "reroll"
	end
	local _, cur = self:Active()
	if cur and cur.rank > d.rank then
		return false, "bounced"
	end
	return true
end

-- One drunk: its bonus under way from now, its time whole (the same potion again: its time whole again; a stronger one:
-- in the place of the other). True and the kind it took the place of (nil: none), or false and why.
function PO:Drink(kind)
	local ok, why = self:CanDrink(kind)
	if not ok then
		return false, why
	end
	local d = self:Def(kind)
	local db = ns.db
	local was = self:Active()
	local before = was and was.po or nil
	local list = type(db.boosts) == "table" and db.boosts or {}
	for i = CuratorOctoFull.Length(list), 1, -1 do
		local b = list[i]
		if type(b) == "table" and b.po then
			CuratorOctoFull.Remove(list, i)
		end
	end
	local b = { k = "xp", p = d.p, left = d.sec, po = d.key, t = Now() }
	list[CuratorOctoFull.Length(list) + 1] = b
	db.boosts = list
	self:Add(kind, -1)
	local st = ns.Stats()
	st.potionsDrunk = (tonumber(st.potionsDrunk) or 0) + 1
	ns.Fire("POTION_DRUNK", kind, before)
	ns.Fire("BOOST_STARTED", b)
	ns.Fire("BOOSTS_CHANGED")
	ns.Fire("CHANGED")
	return true, before
end

-- What the game says when a stronger one is under way, in the language of the game (its own words).
function PO.Bounced()
	local s = rawget(_G, "SPELL_FAILED_AURA_BOUNCED")
	if type(s) == "string" and s ~= "" then
		return s
	end
	return L["A more powerful spell is already active"]
end
