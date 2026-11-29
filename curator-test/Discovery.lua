-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull

-------------------------------------------------------------------------------
-- (1.14.0, after the test of the cases, his word) The discovery of the Paladin Collection Case No. 1: an event of its
-- own, in the place of Hallow's End among the tabs of the album (UI/DiscoveryPage.lua), while it lasts (D.WINDOWS, the
-- time of the server). Its quests (Quests.lua: the boards palDaily and palWeekly) give a case of the collection each,
-- half of them of the paladins (their spells, their deeds, a paladin of the account played), half of them the quests
-- of every day.
-- What makes the quests of the paladins count, here:
-- * the spells of the player (UNIT_SPELLCAST_SUCCEEDED): known by their names, in the language of the client (the
--   names of the spells below, each by the number of its first rank: every rank of a spell has its name);
-- * what the player does as a paladin (Rewards.lua: ACTIVITY, KILLED): the creatures, the undead, the demons, the
--   elites, the quests, the bosses and the dungeons;
-- * and for every class: the undead, the dungeons where the Light fights the Scourge and the Scarlet Crusade, the
--   fallen raised (Redemption, Resurrection, Ancestral Spirit, Rebirth), the cases found, opened, appraised.
-- A quest of a spell comes only when a paladin of the account knows that spell (its spell book read at each login and
-- each time it learns: c.pal, the groups it knows); a quest of a deed of a paladin, when a paladin of the account is
-- of its level (c.class, c.level: kept for each character, Rewards.lua: R:Char).
-------------------------------------------------------------------------------
local D = {}
ns.Discovery = D

D.KEY = "paladin"
D.CASE = "paladin1"
-- when it lasts: from, to (the time of the server). 2026: from October 29 to December 1, 5:00 in Paris. (1.15.1, his words
-- of November 18: « l'évent avec l'onglet découverte de la caisse collection paladin est fini. Plus de quête, les haut
-- fait ne sont plus gagnable », over with this version: November 18, 22:00 in Paris; its cases still drop, more rarely,
-- Cases.lua: CS.ERAS.) (1.15.2, his words of November 20, 21 h 19: « je vais remettre la collection paladin d'ici ce soir
-- », the players unhappy of its end before the day said: its discovery back until December 1, 5:00 in Paris, as it was
-- announced, its quests, its achievements, its tab beside the one of the Weapon Case Classic, UI/DiscoveryPage.lua:
-- A:DiscoveryOf.)
D.WINDOWS = { { 1793246400, 1796097600 } }

local function Secret(v)
	return issecretvalue and issecretvalue(v)
end

local function Now()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end

-- The window of the event now (from, to), nil when it does not last.
function D:Window(now)
	now = now or Now()
	for _, w in ipairs(self.WINDOWS) do
		if now >= w[1] and now < w[2] then
			return w
		end
	end
	return nil
end

function D:On(now)
	return self:Window(now) ~= nil
end

-- Over for good: past its last window.
function D:Over(now)
	now = now or Now()
	for _, w in ipairs(self.WINDOWS) do
		if now < w[2] then
			return false
		end
	end
	return true
end

-- How long it still lasts (0: over).
function D:Left(now)
	now = now or Now()
	local w = self:Window(now)
	return w and math.max(0, w[2] - now) or 0
end

-------------------------------------------------------------------------------
-- The spells: each group, the spells it counts (the number of the first rank of each)
-------------------------------------------------------------------------------
D.SPELLS = {
	light = { 635 },                                   -- Holy Light
	flash = { 19750 },                                 -- Flash of Light
	judge = { 20271 },                                 -- Judgement
	-- the seals: of Righteousness, of the Crusader, of Light, of Wisdom, of Justice, of Command
	seal = { 21084, 21082, 20165, 20166, 20164, 20375 },
	hammer = { 853 },                                  -- Hammer of Justice
	exorcism = { 879 },                                -- Exorcism
	turn = { 2878 },                                   -- Turn Undead
	purify = { 1152, 4987 },                           -- Purify, Cleanse
	hands = { 633 },                                   -- Lay on Hands
	shield = { 498, 642 },                             -- Divine Protection, Divine Shield
	-- the blessings: of Might, of Wisdom, of Kings, of Salvation, of Light, of Sanctuary, of Sacrifice, and the greater
	-- ones
	bless = { 19740, 19742, 20217, 1038, 19977, 20911, 6940, 25782, 25894, 25898, 25895, 25890, 25899 },
	protect = { 1022, 1044 },                          -- Blessing of Protection, Blessing of Freedom
	wrath = { 24275 },                                 -- Hammer of Wrath
	holywrath = { 2812 },                              -- Holy Wrath
	consecrate = { 26573 },                            -- Consecration (a talent)
	shock = { 20473 },                                 -- Holy Shock (a talent)
	holyshield = { 20925 },                            -- Holy Shield (a talent)
	steed = { 13819, 23214 },                          -- Summon Warhorse, Summon Charger
	redeem = { 7328 },                                 -- Redemption
	-- (every class that raises the fallen: Resurrection, Ancestral Spirit, Rebirth; Redemption above)
	rez = { 2006, 2008, 20484 },
}
-- the quests each group counts (Quests.lua: KINDS)
D.KINDS = {
	light = { "palLight" }, flash = { "palFlash" }, judge = { "palJudge" }, seal = { "palSeal" }, hammer = { "palHammer" },
	exorcism = { "palExorcism" }, turn = { "palTurn" }, purify = { "palPurify" }, hands = { "palHands" }, shield = { "palShield" },
	bless = { "palBless" }, protect = { "palProtect" }, wrath = { "palWrath" }, holywrath = { "palHolyWrath" },
	consecrate = { "palConsecrate" }, shock = { "palShock" }, holyshield = { "palHolyShield" }, steed = { "palSteed" },
	redeem = { "palRedeem", "rez" }, rez = { "rez" },
}
-- the dungeons where the Light fights (their albums)
D.LIGHT = { scarlet = true, downs = true, stratholme = true, scholomance = true }

-- The name of a spell in the language of the client (nil: the client does not have it).
local function SpellName(id)
	local name
	if C_Spell and C_Spell.GetSpellName then
		local ok, n = pcall(C_Spell.GetSpellName, id)
		name = ok and n or nil
	elseif GetSpellInfo then
		local ok, n = pcall(GetSpellInfo, id)
		name = ok and n or nil
	end
	if type(name) ~= "string" or Secret(name) or name == "" then
		return nil
	end
	return name
end
D.SpellName = SpellName

-- The groups of each name (made once the client has the names of its spells).
function D:Names()
	if self.byName then
		return self.byName
	end
	local by, any = {}, false
	for group, ids in pairs(self.SPELLS) do
		for _, id in ipairs(ids) do
			local name = SpellName(id)
			if name then
				any = true
				by[name] = by[name] or {}
				local list = by[name]
				local seen = false
				for _, g in ipairs(list) do
					seen = seen or g == group
				end
				if not seen then
					list[CuratorOctoFull.Length(list) + 1] = group
				end
			end
		end
	end
	-- (none known yet: asked again later)
	if any then
		self.byName = by
	end
	return by
end

-- The names of the dungeons of the Light, for the text of their quests: those of their albums, in their order.
D.LIGHT_ORDER = { "scarlet", "downs", "stratholme", "scholomance" }
-- (all: "A, B, C and D"; else "A, B, C or D")
function D:LightText(all)
	local names = {}
	for _, key in ipairs(self.LIGHT_ORDER) do
		local s = ns.SeriesByKey and ns.SeriesByKey(key)
		if s then
			names[CuratorOctoFull.Length(names) + 1] = (ns.Collection and ns.Collection.SeriesName and ns.Collection:SeriesName(s)) or s.name
		end
	end
	if CuratorOctoFull.Length(names) == 0 then
		return nil
	elseif CuratorOctoFull.Length(names) == 1 then
		return names[1]
	end
	local last = CuratorOctoFull.Remove(names)
	return string.format(ns.L[all and "%s and %s" or "%s or %s"], table.concat(names, ", "), last)
end

-- (their names in English, when the client does not give them)
D.EN = {
	light = { "Holy Light" }, flash = { "Flash of Light" }, judge = { "Judgement" }, hammer = { "Hammer of Justice" },
	exorcism = { "Exorcism" }, turn = { "Turn Undead" }, purify = { "Purify", "Cleanse" }, hands = { "Lay on Hands" },
	shield = { "Divine Protection", "Divine Shield" }, protect = { "Blessing of Protection", "Blessing of Freedom" },
	wrath = { "Hammer of Wrath" }, holywrath = { "Holy Wrath" }, consecrate = { "Consecration" }, shock = { "Holy Shock" },
	holyshield = { "Holy Shield" }, redeem = { "Redemption" },
}

-- The names of the spells of a group, for the text of its quest: "Holy Light", "Purify or Cleanse" (nil: none).
function D:SpellText(group)
	local ids = self.SPELLS[group] or {}
	local en = self.EN[group] or {}
	local names, seen = {}, {}
	for i, id in ipairs(ids) do
		local name = SpellName(id) or en[i]
		if name and not seen[name] then
			seen[name] = true
			names[CuratorOctoFull.Length(names) + 1] = name
		end
	end
	if CuratorOctoFull.Length(names) == 0 then
		return nil
	elseif CuratorOctoFull.Length(names) == 1 then
		return names[1]
	end
	local last = CuratorOctoFull.Remove(names)
	return string.format(ns.L["%s or %s"], table.concat(names, ", "), last)
end

-- The icon of a quest of a spell: the icon of its first spell (nil: the client does not have it).
function D:SpellIcon(group)
	local ids = self.SPELLS[group]
	local id = ids and ids[1]
	if not id then
		return nil
	end
	if C_Spell and C_Spell.GetSpellTexture then
		local ok, tex = pcall(C_Spell.GetSpellTexture, id)
		if ok and tex and not Secret(tex) then
			return tex
		end
	elseif GetSpellTexture then
		local ok, tex = pcall(GetSpellTexture, id)
		if ok and tex and not Secret(tex) then
			return tex
		end
	end
	return nil
end

-------------------------------------------------------------------------------
-- The characters of the account: their class, their level, what a paladin knows
-------------------------------------------------------------------------------
-- The class of the character played ("PALADIN"...; nil: not known).
function D:Class()
	if not UnitClass then
		return nil
	end
	local ok, _, file = pcall(UnitClass, "player")
	if not ok or type(file) ~= "string" or Secret(file) then
		return nil
	end
	return file
end

function D:IsPaladin()
	return self:Class() == "PALADIN"
end

-- The names of the spells of the spell book of the character played (nil: the client cannot tell).
function D:BookNames()
	local out
	local SB = C_SpellBook
	local bank = (Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player) or 0
	if SB and SB.GetNumSpellBookSkillLines and SB.GetSpellBookSkillLineInfo and SB.GetSpellBookItemName then
		local ok, lines = pcall(SB.GetNumSpellBookSkillLines)
		if ok and type(lines) == "number" and not Secret(lines) then
			out = {}
			for i = 1, lines do
				local ok2, info = pcall(SB.GetSpellBookSkillLineInfo, i)
				if ok2 and type(info) == "table" then
					local first, n = tonumber(info.itemIndexOffset) or 0, tonumber(info.numSpellBookItems) or 0
					for slot = first + 1, first + n do
						local ok3, name = pcall(SB.GetSpellBookItemName, slot, bank)
						if ok3 and type(name) == "string" and not Secret(name) and name ~= "" then
							out[name] = true
						end
					end
				end
			end
		end
	elseif GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemName then
		local ok, tabs = pcall(GetNumSpellTabs)
		if ok and type(tabs) == "number" then
			out = {}
			for t = 1, tabs do
				local ok2, _, _, first, n = pcall(GetSpellTabInfo, t)
				if ok2 and type(first) == "number" and type(n) == "number" then
					for slot = first + 1, first + n do
						local ok3, name = pcall(GetSpellBookItemName, slot, "spell")
						if ok3 and type(name) == "string" and not Secret(name) and name ~= "" then
							out[name] = true
						end
					end
				end
			end
		end
	end
	return out
end

-- What is kept of the character played: its class, its level; for a paladin, the groups of the spells it knows; for a
-- class that raises the fallen, whether it can (rez).
function D:Keep()
	if not (ns.db and ns.Rewards and ns.Rewards.Char) then
		return
	end
	local c = ns.Rewards:Char()
	local cls = self:Class()
	if cls then
		c.class = cls
	end
	if ns.Rewards.KeepLevel then
		ns.Rewards:KeepLevel()
	end
	local book = self:BookNames()
	if not book then
		return
	end
	local known = {}
	local any = false
	for group, ids in pairs(self.SPELLS) do
		for _, id in ipairs(ids) do
			local name = SpellName(id)
			if name and book[name] then
				known[group] = true
				any = true
			end
		end
	end
	c.pal = (cls == "PALADIN" and any) and known or nil
	c.rez = (known.redeem or known.rez) and true or nil
end

-- The characters of the account (as kept), the one played among them.
local function Chars()
	return (ns.db and type(ns.db.chars) == "table") and ns.db.chars or {}
end

-- The highest level of a paladin of the account (0: none).
function D:PalLevel()
	local best = 0
	for _, c in pairs(Chars()) do
		if type(c) == "table" and c.class == "PALADIN" and type(c.level) == "number" and c.level > best then
			best = c.level
		end
	end
	if self:IsPaladin() then
		local lvl = UnitLevel and UnitLevel("player")
		if type(lvl) == "number" and not Secret(lvl) and lvl > best then
			best = lvl
		end
	end
	return best
end

-- Whether a paladin of the account knows a spell of a group.
function D:PalKnows(group)
	for _, c in pairs(Chars()) do
		if type(c) == "table" and c.class == "PALADIN" and type(c.pal) == "table" and c.pal[group] then
			return true
		end
	end
	return false
end

-- Whether a character of the account raises the fallen.
function D:CanRez()
	for _, c in pairs(Chars()) do
		if type(c) == "table" and c.rez then
			return true
		end
	end
	return false
end

-- (Quests.lua: a quest of the paladins the account can do) A quest of a spell: a paladin who knows it; else a paladin of
-- its level.
function D:CanPal(kind)
	local Q = ns.Quests
	local k = Q and Q.KINDS[kind]
	if not k then
		return false
	end
	if k.spells then
		return self:PalKnows(k.spells)
	end
	return self:PalLevel() >= (k.pal or 1)
end

-------------------------------------------------------------------------------
-- What counts: the quests (Quests.lua), the counters of the achievements (Achievements.lua: the spells of the
-- paladins by their group, stats.pal; the fallen raised, rez; the undead defeated, scourge; the dungeons of the Light
-- completed, lightDone) and the secret ones (their flags: sBubble, sSacrifice, sUndead, sMassRez, sChapel, sCulling,
-- sPatience, sLightDay, sVigil). What a reroll does counts for no achievement (Reroll.lua: RR:Counts).
-------------------------------------------------------------------------------
local function Add(kind, n, arg)
	if ns.Quests then
		ns.Quests:Add(kind, n or 1, arg)
	end
end

local function Counts()
	return ns.db ~= nil and ns.Stats ~= nil and (ns.Reroll == nil or ns.Reroll:Counts())
end

local function Up(key, n)
	local st = ns.Stats()
	st[key] = (tonumber(st[key]) or 0) + (n or 1)
end

local function Flag(key)
	local st = ns.Stats()
	if not st[key] then
		st[key] = true
		if ns.Achievements and ns.Achievements.Queue then
			ns.Achievements:Queue()
		end
	end
end
D.HEARTH = 8690       -- Hearthstone
D.DIVINE_INT = 19752  -- Divine Intervention
D.BUBBLE_HEARTH = 10  -- the seconds between the bubble and the hearthstone
D.MASS_REZ = 60       -- three raised in so many seconds

-- The race of the character played: undead (nil: not known).
local function Undead()
	if not UnitRace then
		return false
	end
	local ok, _, file, id = pcall(UnitRace, "player")
	if not ok then
		return false
	end
	if Secret(file) or Secret(id) then
		return false
	end
	return file == "Scourge" or file == "Undead" or id == 5
end

-- The counters and the secret ones of a spell cast (its groups, its name).
function D:CountSpell(groups, name)
	if not Counts() then
		return
	end
	local st = ns.Stats()
	if type(st.pal) ~= "table" then
		st.pal = {}
	end
	local now = GetTime()
	for _, g in ipairs(groups or {}) do
		if g == "rez" or g == "redeem" then
			Up("rez")
			-- (three raised within a minute)
			local t = self.rezAt or {}
			t[CuratorOctoFull.Length(t) + 1] = now
			while CuratorOctoFull.Length(t) > 3 do
				CuratorOctoFull.Remove(t, 1)
			end
			self.rezAt = t
			if CuratorOctoFull.Length(t) == 3 and t[3] - t[1] <= self.MASS_REZ then
				Flag("sMassRez")
			end
		end
		if g ~= "rez" then
			st.pal[g] = (tonumber(st.pal[g]) or 0) + 1
		end
		if g == "shield" then
			self.bubbleAt = now
		end
		if g == "light" and Undead() then
			Flag("sUndead")
		end
	end
	if name and name == SpellName(self.HEARTH) and self.bubbleAt and now - self.bubbleAt <= self.BUBBLE_HEARTH then
		Flag("sBubble")
	end
	if name and name == SpellName(self.DIVINE_INT) then
		Flag("sSacrifice")
	end
end

-- A spell of the player, cast (once for each cast).
function D:OnSpell(unit, guid, spellID)
	if unit ~= "player" or type(spellID) ~= "number" or Secret(spellID) then
		return
	end
	if guid ~= nil and not Secret(guid) then
		if guid == self.lastCast then
			return
		end
		self.lastCast = guid
	end
	local name = SpellName(spellID)
	local groups = name and self:Names()[name]
	-- (the counters and the secret ones: the hearthstone after a bubble, Divine Intervention among them)
	self:CountSpell(groups, name)
	if not groups then
		return
	end
	local done = {}
	for _, g in ipairs(groups) do
		for _, kind in ipairs(self.KINDS[g] or {}) do
			if not done[kind] then
				done[kind] = true
				Add(kind, 1)
			end
		end
	end
end

-- (Rewards.lua) what the player did: as a paladin, the quests of the paladins; the dungeons of the Light, every class.
ns.On("ACTIVITY", function(kind, n, s)
	n = n or 1
	if D:IsPaladin() then
		if kind == "kill" then
			Add("palKill", n)
		elseif kind == "quest" then
			Add("palQuest", n)
		elseif kind == "dungeonBoss" then
			Add("palBoss", n)
		elseif kind == "dungeonDone" then
			Add("palDungeon", n)
		end
	end
	if type(s) == "table" and D.LIGHT[s.key] then
		if kind == "dungeonBoss" then
			Add("lightBoss", n)
		elseif kind == "dungeonDone" then
			Add("lightDone", n)
			if Counts() then
				Up("lightDone", n)
				-- (the four of them between two daily resets)
				local st = ns.Stats()
				local day = ns.Quests and ns.Quests:ResetKey("day")
				if type(st.lightDay) ~= "table" or st.lightDay.d ~= day then
					st.lightDay = { d = day }
				end
				st.lightDay[s.key] = true
				local all = true
				for key in pairs(D.LIGHT) do
					all = all and st.lightDay[key] == true
				end
				if all then
					Flag("sLightDay")
				end
			end
		end
	end
end)
ns.On("KILLED", function(card, elite, inside, rare)
	local t = type(card) == "table" and card.type or nil
	if t == 6 then
		Add("scourge", 1)
		if Counts() then
			Up("scourge")
		end
	end
	if D:IsPaladin() then
		if t == 6 then
			Add("palUndead", 1)
		elseif t == 3 then
			Add("palDemon", 1)
		end
		-- (31 October, his word: the rares only, no more the elites)
		if rare and not inside then
			Add("palElite", 1)
		end
	end
end)
-- (Cases.lua) the cases found (not those the quests of the discovery give), opened, their cards appraised
ns.On("CASE_DROPPED", function(_, n, how)
	if how ~= "discovery" then
		Add("caseFind", tonumber(n) or 1)
	end
end)
ns.On("CASE_OPENED", function(_, rec)
	Add("caseOpen", 1)
	if not Counts() then
		return
	end
	-- (where it was opened: the Eastern Plaguelands, Stratholme)
	local R = ns.Rewards
	local here = R and R.ZoneSeries and R:ZoneSeries()
	if here and here.key == "eastplague" then
		Flag("sChapel")
	elseif here and here.key == "stratholme" then
		Flag("sCulling")
	end
	-- (ten in a row, nothing above the Rare rank)
	local st = ns.Stats()
	-- (1.15.3: as it stood before this card, for Second Chance: CASE_REDRAWN)
	D.rareBefore = type(rec) == "table" and { i = rec.i, n = tonumber(st.caseRare) or 0 } or nil
	D.RareRow(rec)
end)
-- (ten in a row, nothing above the Rare rank: a card of a case counted)
function D.RareRow(rec)
	local st = ns.Stats()
	if type(rec) == "table" and (tonumber(rec.r) or 0) <= 1 then
		st.caseRare = (tonumber(st.caseRare) or 0) + 1
		if st.caseRare >= 10 then
			Flag("sPatience")
		end
	else
		st.caseRare = 0
	end
end
-- (1.15.3, Second Chance: a card of a case drawn again, Cases.lua: CS:Redraw) the row as it stood before the card that
-- went, then the new one counted in its place; the case opened counts once
ns.On("CASE_REDRAWN", function(_, old, new)
	if not Counts() or type(old) ~= "table" or type(new) ~= "table" then
		return
	end
	local before = D.rareBefore
	if before and before.i == old.i then
		ns.Stats().caseRare = before.n
		D.rareBefore = { i = new.i, n = before.n }
	end
	D.RareRow(new)
end)
-- (a quest of the discovery claimed between midnight and one in the morning)
ns.On("QUEST_CLAIMED", function(board)
	if type(board) ~= "table" or board.section ~= "discovery" or not Counts() then
		return
	end
	local fmt = date or (os and os.date)
	local t = fmt and fmt("*t")
	if type(t) == "table" and t.hour == 0 then
		Flag("sVigil")
	end
end)
ns.On("CASE_APPRAISED", function()
	Add("caseAppraise", 1)
end)

local f = CreateFrame("Frame")
D.frame = f
f:RegisterEvent("PLAYER_LOGIN")
CuratorOctoFull.SetScript(f, "OnEvent", function(_, event, ...)
	if event == "PLAYER_LOGIN" then
		for _, e in ipairs({ "SPELLS_CHANGED", "PLAYER_LEVEL_UP" }) do
			pcall(f.RegisterEvent, f, e)
		end
		if f.RegisterUnitEvent then
			pcall(f.RegisterUnitEvent, f, "UNIT_SPELLCAST_SUCCEEDED", "player")
		else
			pcall(f.RegisterEvent, f, "UNIT_SPELLCAST_SUCCEEDED")
		end
		D:Keep()
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
		D:OnSpell(unpack(arg, 1, arg.n))
	elseif event == "SPELLS_CHANGED" or event == "PLAYER_LEVEL_UP" then
		-- (a second after the first of them: the spell book changes many times in a row at a login, or when a trainer
		-- teaches; a change after the book was read reads it again)
		if not (CuratorOctoFull.Timer and CuratorOctoFull.Timer.After) then
			D:Keep()
		elseif not D.keeping then
			D.keeping = true
			CuratorOctoFull.Timer.After(1, function()
				D.keeping = nil
				D:Keep()
			end)
		end
	end
end)

-------------------------------------------------------------------------------
-- (1.15.0, his words of November 12, 0 h 46: « Ok gros chantier ») The Winter Veil, its first edition: a tab of the album
-- in the place of the discovery of the Paladins while it lasts (UI/DiscoveryPage.lua: its home, its shop, its tree, its
-- achievements). Its quests (Quests.lua: veilDaily, veilWeekly) give a case of the Winter Veil each. Its shop sells, for
-- rubies: the wrappings of a gift (a parcel of the Winter Veil or a chest, those the game has: his words of November 12,
-- 8 h 35, the block of ice gone), the effects of its opening (10 at most, all of them at once) and its aura (3 at most),
-- spells of the game drawn by the game; the trees (those the game has: his words of November 12, 8 h 17, its baubles,
-- garlands, stars, ambience, decor and special hangings gone). A gift: its wrapping, its effects, its aura, 1 to 5 things of the
-- collection (copies of cards, cards of the cases, boosters, golden boosters, rubies...), its friend; sealed, what it
-- holds leaves the collection at once (in deposit, as at the Bourse: Market.lua); it goes to the friend in the game,
-- from player to player (below: no app, no website), and opens from December 25 only.
-- What is kept (db.veil, under the seal of the save):
--   own = { [id] = 1 } (a tree bought), tree = { k = its tree },
--   n = the last gift sealed, out = { [n] = { to, w, fx, au, it = { packs }, r, t, rec, st (below), l, fr, q, ak, at,
--   asked, go, got, why } }, inbox = { [gid] = { f = from, to, w, fx, au, it, r, t, at, o = when opened, p = came in
--   the game, ok = its go came } }, st = { its counters }
-------------------------------------------------------------------------------
do
	local V = { test = nil }
	ns.Veil = V
	V.KEY, V.CASE = "veil", "veil1"
	-- when it lasts: December 1, 2026, 5:00 in Paris, to January 2, 2027, 5:00 (the Feast of Winter Veil of the game ends
	-- then); its gifts open from December 25, 0:00 in Paris; the feast of the game itself from December 15
	V.WINDOWS = { { 1796097600, 1798862400 } }
	V.OPENS = 1798153200
	V.GAME = { 1797289200, 1798862400 }
	V.MAX_FX, V.MAX_AURA, V.MAX_ITEMS = 10, 3, 5
	V.FX_PRICE, V.AURA_PRICE = 1000, 1000
	V.RUBIES_MAX = 10000000
	-- (a name and its realm, or its surname on WoW Forever: twelve letters of the game each, three bytes each at most)
	V.NAME_MAX = 96
	-- (his words of November 12, 9 h 55: a letter in the gift) its letters at most (a letter of the game's mail: 500), its
	-- bytes (UTF-8), its lines; written by the website at most so long (escaped: lib/veil/gifts.ts, LETTER_ESC)
	V.LETTER_MAX, V.LETTER_BYTES, V.LETTER_LINES, V.LETTER_ESC = 500, 1000, 12, 3200

	local floor, max, min = math.floor, math.max, math.min
	local function Now()
		if V.test and V.test.now then
			return V.test.now
		end
		return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
	end
	V.Now = Now
	local function Int(v)
		return max(0, floor(tonumber(v) or 0))
	end

	function V:On(now)
		if self.test then
			return true
		end
		now = now or Now()
		for _, w in ipairs(self.WINDOWS) do
			if now >= w[1] and now < w[2] then
				return true
			end
		end
		return false
	end

	-- (1.15.1, his words of November 18: « Possible avant le 1 décembre : voir la caisse, gagner la caisse, voir l'onglet
	-- "voile d'hiver" ») Before it begins: its tab seen, its case seen and won (Cases.lua: CS.ERAS), nothing else of it
	-- yet: its quests, its achievements, its keys, its shop, its gifts, its cases opened, from December 1.
	function V:Soon(now)
		if self.test then
			return false
		end
		now = now or Now()
		local first = self.WINDOWS[1]
		return first ~= nil and now < first[1]
	end

	-- How long until it begins (0: it has).
	function V:UntilStart(now)
		if not self:Soon(now) then
			return 0
		end
		return max(0, self.WINDOWS[1][1] - (now or Now()))
	end

	function V:Left(now)
		now = now or Now()
		for _, w in ipairs(self.WINDOWS) do
			if now >= w[1] and now < w[2] then
				return w[2] - now
			end
		end
		return 0
	end

	-- Over for good: past its last window.
	function V:Over(now)
		if self.test then
			return false
		end
		now = now or Now()
		for _, w in ipairs(self.WINDOWS) do
			if now < w[2] then
				return false
			end
		end
		return true
	end

	-- Whether its gifts open now (from December 25; the test: when it says so).
	function V:Christmas(now)
		if self.test then
			return self.test.christmas and true or false
		end
		return (now or Now()) >= self.OPENS
	end

	-- How long until its gifts open (0: they do).
	function V:UntilChristmas(now)
		if self:Christmas(now) then
			return 0
		end
		return max(0, self.OPENS - (now or Now()))
	end

	-- Its tab: while it lasts, and after while a gift waits under the tree, or one of mine has not arrived yet (its friend
	-- has not come: it can be taken back from there).
	function V:Tab()
		-- (1.15.1: before it begins too, his words of November 18)
		if self:On() or self:Soon() then
			return true
		end
		local v = self:Db()
		if not v then
			return false
		end
		if next(v.inbox) ~= nil and self:Waiting() > 0 then
			return true
		end
		for _, g in pairs(v.out) do
			if type(g) == "table" and (g.st == "s" or g.st == "q") then
				return true
			end
		end
		return false
	end

	-------------------------------------------------------------------------------
	-- Its shop: what it sells (id, its name in the words of the game, its price; the rest: how it is drawn)
	-------------------------------------------------------------------------------
	-- (1.15.0, his words of November 12, 8 h 35: « Idem pour les caisses mais faut retirer le "block of ice" car il est bug et
	-- c'est moche. refait tout : effects, aura et il faut que ça soit utilisable par le jeu uniquement! Fait le intélligement »)
	-- The wrappings: the parcels of the Winter Veil laid under the trees of Ironforge and Orgrimmar (the six of the game, each
	-- its paper), the chests of the game (each once: the wooden one, the iron-bound one, the pirate's, the captain's, the
	-- dark one of the dwarves, the green one of the elves, the one of Ahn'Qiraj); the block of ice gone. Their kinds, what
	-- each adds.
	V.WRAP_KINDS = { "parcel", "chest" }
	V.WRAPS = {
		parcel = { base = 2500, label = "Parcel", list = {
			{ "cp1", "Snowflake Parcel", 0 }, { "cp2", "Fir Tree Parcel", 0 }, { "cp3", "Long Crimson Parcel", 1000 },
			{ "cp4", "Holly Parcel", 500 }, { "cp5", "Snow-White Parcel", 500 }, { "cp6", "Evergreen Parcel", 0 },
		} },
		chest = { base = 2500, label = "Chest", list = {
			{ "ck1", "Wooden Chest", 0 }, { "ck2", "Iron-Bound Chest", 1000 }, { "ck3", "Pirate Chest", 1000 },
			{ "ck4", "Captain's Chest", 3000 }, { "ck5", "Dwarven Chest", 1000 }, { "ck6", "Elven Chest", 1000 },
			{ "ck7", "Chest of Ahn'Qiraj", 47500 },
		} },
	}
	-- The effects of its opening (10 at most, all at once) and the auras of its parcel (3 at most, all the time): spells of
	-- the game, each drawn by the client itself (its visual kit of the game, worn by the invisible creature of the game at
	-- the parcel: UI/DiscoveryPage.lua, V3.Kit), their names and their icons those of the game. Only the kits of 1.12
	-- (their numbers up to 6492), on the head, the chest or the feet of the creature (those thrown in the world left out);
	-- their sizes read from their models. Each: { its name, its icon, its kit, the scale of the creature for a parcel of
	-- radius 1, where it goes on the parcel (0 on the ground, 1 its middle, 2 its top), how high the spell is on the
	-- creature, its sound of the game (a sound kit played once: never one that loops), its drawing on a client without model
	-- scenes }.
	local function Spell(name, icon, kit, k, at, h, snd, d2, m)
		return { name = name, icon = icon, kit = kit, k = k, at = at, h = h, snd = snd, d2 = d2, m = m }
	end
	-- (the effects: the fireworks, the snowballs and the Wondervolt of the Winter Veil, the level gained; the frost, the light,
	-- the arcane, nature, the fire; the hearthstone)
	V.FX = {
		Spell("Red Firework", "INV_Misc_MissileSmall_Red", 516, 0.3, 0, 0, 2549, "x6"),
		Spell("Green Firework", "INV_Misc_MissileSmall_Green", 6395, 0.3, 0, 0, 2549, "x6"),
		Spell("Snowball", "INV_Ammo_Snowball", 5450, 0.8, 1, 1.88, 2559, "x1"),
		Spell("PX-238 Winter Wondervolt", "Spell_Frost_FrostShock", 6471, 0.45, 0, 0, 8575, "x30"),
		Spell("Level Up", "Spell_Holy_InnerFire", 6375, 0.6, 0, 0, 1440, "x4"),
		Spell("Frost Nova", "Spell_Frost_FrostNova", 160, 0.27, 0, 0, 3076, "x3"),
		Spell("Blizzard", "Spell_Frost_IceStorm", 413, 0.45, 0, 0, 7, "x2"),
		Spell("Frostbolt", "Spell_Frost_FrostBolt02", 4991, 0.6, 1, 1.88, 7, "x1"),
		Spell("Holy Nova", "Spell_Holy_HolyNova", 3154, 0.42, 1, 0, 2562, "x21"),
		Spell("Holy Light", "Spell_Holy_HolyBolt", 154, 0.6, 2, 2.53, 1430, "x4"),
		Spell("Resurrection", "Spell_Holy_Resurrection", 70, 0.5, 0, 0, 37, "x4"),
		Spell("Power Word: Fortitude", "Spell_Holy_WordFortitude", 433, 0.4, 0, 0, 1422, "x34"),
		Spell("Flash Heal", "Spell_Holy_FlashHeal", 2730, 0.7, 0, 0, 1434, "x21"),
		Spell("Blessing of Wisdom", "Spell_Holy_SealOfWisdom", 4770, 0.3, 0, 0, 1455, "x5"),
		Spell("Hammer of Justice", "Spell_Holy_SealOfMight", 485, 0.55, 1, 2, 3329, "x23"),
		Spell("Arcane Explosion", "Spell_Nature_WispSplode", 1004, 0.32, 1, 0, 6539, "x9"),
		Spell("Arcane Intellect", "Spell_Holy_MagicalSentry", 254, 0.7, 2, 2.28, 1642, "x10"),
		Spell("Blink", "Spell_Arcane_Blink", 3394, 0.5, 1, 1.88, 3226, "x10"),
		Spell("Mark of the Wild", "Spell_Nature_Regeneration", 542, 0.7, 2, 2.53, 1423, "x19"),
		Spell("Rejuvenation", "Spell_Nature_Rejuvenation", 56, 0.75, 0, 0, 3229, "x19"),
		Spell("Wrath", "Spell_Nature_AbolishMagic", 3292, 1, 1, 1.88, 1506, "x31"),
		Spell("Chain Lightning", "Spell_Nature_ChainLightning", 282, 0.65, 1, 1.88, 1483, "x22"),
		Spell("Fireball", "Spell_Fire_FlameBolt", 286, 0.6, 1, 1.88, 1507, "x14"),
		Spell("Hearthstone", "INV_Misc_Rune_01", 365, 0.45, 0, 0, 3315, "x32"),
	}
	-- (the auras: the ice and the snow, the winds; the shields of the mages, the shamans, the paladins and the priests; the
	-- auras of the paladins, the renewal, the thorns; the fire; the shadow. His words of November 12, 9 h 28: « Les sorts de
	-- barrière il faut mettre l'animation idle et pas l'animation ou on recopit la barrière (genre bouclier de shield) sinon
	-- ca mets l'animation qui spam »: an aura is not its kit played again and again (the barrier forming each time), but the
	-- models of its spell as they stay on the one who wears it. Its models: { the file, how high it is worn on the creature
	-- (its feet 0, its chest 1.88), its animation: 158, Hold, the barrier as it stays; 0, Stand, for a model that has no
	-- other, a loop by itself }; their animations read in the models of the game.)
	V.AURAS = {
		Spell("Ice Barrier", "Spell_Ice_Lament", 3672, 0.75, 1, 1.13, 6616, "a27", { { 166392, 0, 158 } }),
		Spell("Snowball Cloud", "INV_Ammo_Snowball", 6454, 0.45, 0, 0, 8575, "a26", { { 166913, 0, 0 } }),
		Spell("Enveloping Winds", "Spell_Nature_Cyclone", 861, 0.55, 0, 0, 0, "a2", { { 165862, 0, 158 } }),
		Spell("Evocation", "Spell_Nature_Purge", 2489, 0.55, 0, 0, 0, "a7", { { 165873, 0, 158 } }),
		Spell("Mana Shield", "Spell_Shadow_DetectLesserInvisibility", 990, 0.75, 1, 1.13, 39, "a13", { { 166540, 0, 158 } }),
		Spell("Lightning Shield", "Spell_Nature_LightningShield", 292, 1.4, 1, 1.12, 33, "a17", { { 166500, 0, 158 } }),
		Spell("Divine Shield", "Spell_Holy_DivineIntervention", 252, 0.75, 1, 1.13, 39, "a12", { { 165961, 0, 158 } }),
		Spell("Power Word: Shield", "Spell_Holy_PowerWordShield", 847, 0.75, 1, 1.13, 39, "a23", { { 166342, 0, 158 } }),
		Spell("Devotion Aura", "Spell_Holy_DevotionAura", 299, 1, 0, 0, 1505, "a22", { { 165948, 0, 158 } }),
		Spell("Retribution Aura", "Spell_Holy_AuraOfLight", 742, 1, 0, 0, 1505, "a4", { { 166708, 0, 158 } }),
		Spell("Renew", "Spell_Holy_Renew", 436, 1.2, 0, 0, 0, "a3", { { 166696, 0, 158 } }),
		Spell("Thorns", "Spell_Nature_Thorns", 3380, 1.3, 1, 1.12, 3225, "a15", { { 167115, 0, 158 }, { 167114, 1.88, 158 } }),
		Spell("Immolate", "Spell_Fire_Immolation", 235, 1, 0, 0, 38, "a30", { { 166403, 0, 158 } }),
		Spell("Burning Winds", "Spell_Nature_Cyclone", 3351, 0.55, 0, 0, 38, "a9", { { 165864, 0, 158 } }),
		Spell("Recklessness", "Ability_CriticalStrike", 825, 1.1, 1, 1.96, 3071, "a14", { { 166685, 1.88, 0 } }),
		Spell("Shadow Shield", "Spell_Shadow_AntiShadow", 1186, 1, 1, 1.29, 3219, "a8", { { 166827, 0, 158 } }),
		Spell("Shadowform", "Spell_Shadow_Shadowform", 3129, 0.7, 0, 0, 5756, "a8", { { 166808, 0, 0 } }),
		Spell("Shadow Flame", "Spell_Fire_Incinerate", 5990, 0.8, 0, 0, 5015, "a9", { { 166612, 0, 158 } }),
	}
	-- (1.15.0, his words of November 12, 8 h 17: « faisons ce que le jeu peut permettre ... Gardons juste les différents types
	-- de sapin, et retirons tout ce qui est custom de sapin ») The trees: those the game has (UI/DiscoveryPage.lua shows each
	-- one in 3D: the trees of the Winter Veil of the cities, the firs and pines of the snows); its baubles, its garlands,
	-- its stars, its ambience, its decor and its special hangings gone.
	V.TREES = {
		{ "Winter Veil Tree", 0 }, { "Little Winter Veil Tree", 5000 }, { "Pine of Dun Morogh", 10000 }, { "Fir of Elwynn", 10000 },
		{ "Pine of Silverpine", 10000 }, { "Snowy Fir of Dun Morogh", 30000 }, { "Snowy Tree of Ironforge", 30000 },
		{ "Fir of Winterspring", 50000 }, { "Great Fir of Winterspring", 80000 }, { "Winter Veil Tree of the Other Side", 150000 },
		{ "Great White Tree of the Winter Veil", 650000 }, { "Great Tree of Ironforge", 1500000 }, { "Great Tree of Orgrimmar", 1500000 },
	}
	V.ITEMS = {}
	V.CATS = {}
	local function Add(cat, id, name, price, extra)
		local it = extra or {}
		it.id, it.cat, it.name, it.price = id, cat, name, price
		V.ITEMS[id] = it
		local list = V.CATS[cat]
		if not list then
			list = {}
			V.CATS[cat] = list
		end
		list[CuratorOctoFull.Length(list) + 1] = it
		it.index = CuratorOctoFull.Length(list)
		return it
	end
	for _, kind in ipairs(V.WRAP_KINDS) do
		local w = V.WRAPS[kind]
		for _, x in ipairs(w.list) do
			Add(kind, x[1], x[2], w.base + x[3], { extra = x[3], kind = kind, wrap = true })
		end
	end
	for i, e in ipairs(V.FX) do
		Add("fx", "x" .. i, e.name, V.FX_PRICE, e)
	end
	for i, e in ipairs(V.AURAS) do
		Add("aura", "a" .. i, e.name, V.AURA_PRICE, e)
	end
	-- (the wrapping of a gift whose own is not known any more: the first parcel)
	V.WRAP0 = "cp1"
	-- (the most precious one: a parcel of legend, Achievements.lua)
	V.LEGEND = "ck7"
	for i, x in ipairs(V.TREES) do
		Add("tree", "t" .. i, x[1], x[2], { unlock = true })
	end
	V.ITEMS.t1.free = true
	-- (the shop, its pages in their order)
	-- (1.15.3, his words of November 23, 12 h 35: the Christmas Market, its stalls: V.STALLS)
	V.SHOP = { "wrap", "market", "tree" }
	V.SHOP_LABEL = { wrap = "Prepare a gift", market = "Christmas Market", tree = "Trees" }

	-- (1.15.3, his words of November 23, 11 h 33: « j'aimerai que dans la boutique de la voile d'hiver le fait de pouvoir
	-- acheter en cadeau à donner uniquement des buffs! genre buff d'XP, buff de Rubis, buff de chances, je te laisse faire
	-- un truc super de plein de truc avec des prix bien scale! ») The buffs to give: bought only for a friend, a thing of a
	-- gift (among its five: a gift of buffs alone goes too), paid as it is sealed; under way from its opening (December
	-- 25), each a bonus for a time of play as those of the gift codes (Gifts.lua: G:AddBoost, its kinds: the experience,
	-- the rubies, the luck in the boosters, in the cases, in both), its time going by only while its friend plays; one of
	-- each kind at a time, the others waiting their turn; a buff of rubies up to so many rubies more. Each: { its number,
	-- its kind, its percent, its hours of play, its price, the rubies more it gives at most, the boosters or cases it counts
	-- for at most }. Their prices: the experience a little dearer than the potions of the alchemists for as much (no level
	-- needed for it), dearer as it grows; the rubies under the most they give (a gift worth its price, never a mint: the most
	-- given, then over). (12 h 05, his words: « 25% de chance en plus c'est dérisoire meme le +50% c'est quedal je trouve
	-- pour les chances xD ») The luck: +100 % at least (its chances twice as high), +400 % at most (five times: a case never
	-- of its lowest rank); on so many boosters or cases at most (G:Opened), five an hour of its time: more than one plays
	-- through, the most only for those who kept their boosters for it; its price, what its chances more are worth, a booster
	-- bought for 2 000 rubies (Rubies.lua: RB.PACK.zone) its rare cards and better for +100 %; the luck of both a quarter
	-- dearer. (13 h 09, his words: « En fait c'est trop cher, il faut que les gens profite d'envoyer des cadeau justement! »)
	-- Half of these prices at the Christmas Market (V.XMAS), the buffs of rubies as they are (half of theirs, two friends
	-- would make rubies out of nothing). (13 h 09: « Il faut que ca soit de trucs dans l'inventaire a activer comme un
	-- objet ») Given, each in the inventory of its friend, used when they want (V:Bag, V:UseBuff).
	-- (the prices of the Christmas Market: so much of their prices of reference, written as a shop writes them)
	V.XMAS = 0.5
	local function Nice(n)
		n = math.max(1, tonumber(n) or 0)
		local step = (n < 1000 and 5) or (n < 10000 and 50) or (n < 100000 and 500) or 5000
		return math.max(step, math.floor(n / step + 0.5) * step)
	end
	V.Nice = Nice
	local function Xmas(base)
		return Nice((tonumber(base) or 0) * V.XMAS)
	end
	V.Xmas = Xmas
	V.BUFFS = {
		{ "xp1", "xp", 25, 1, 8000 }, { "xp2", "xp", 50, 2, 35000 }, { "xp3", "xp", 100, 3, 130000 }, { "xp4", "xp", 200, 4, 380000 },
		{ "ru1", "ruby", 10, 1, 7500, 10000 }, { "ru2", "ruby", 25, 2, 35000, 50000 }, { "ru3", "ruby", 50, 3, 100000, 150000 },
		{ "ru4", "ruby", 100, 4, 320000, 500000 },
		{ "pk1", "pack", 100, 2, 20000, nil, 10 }, { "pk2", "pack", 200, 4, 80000, nil, 20 }, { "pk3", "pack", 400, 6, 250000, nil, 30 },
		{ "cs1", "case", 100, 2, 20000, nil, 10 }, { "cs2", "case", 200, 4, 80000, nil, 20 }, { "cs3", "case", 400, 6, 250000, nil, 30 },
		{ "lk1", "luck", 200, 4, 100000, nil, 20 }, { "lk2", "luck", 400, 8, 400000, nil, 40 },
	}
	V.BUFF = {}
	for i, x in ipairs(V.BUFFS) do
		-- (base: its price of reference; price: at the Christmas Market, a buff of rubies at its own)
		local d = { id = x[1], kind = x[2], p = x[3], sec = x[4] * 3600, base = x[5], cap = x[6], n = x[7], index = i }
		d.price = d.kind == "ruby" and d.base or Xmas(d.base)
		V.BUFFS[i] = d
		V.BUFF[d.id] = d
	end

	-- A buff as it travels in a gift (its pack: "f.<its number>"), and back.
	function V.BuffPack(id)
		return V.BUFF[id] and ("f." .. id) or nil
	end

	function V.BuffOf(p)
		local id = type(p) == "string" and CuratorOctoFull.Match(p, "^f%.([%w]+)$")
		return id and V.BUFF[id] or nil
	end

	-------------------------------------------------------------------------------
	-- (1.15.3, his words of November 23, 12 h 35: « En vrai, mets aussi en vente des display, des caisses, des boosters, des
	-- booster en or, des palettes etc vraiment il faut que ça soit un merveilleux marché de noel (sans niquer les
	-- collections, genre le user qui veut envoyer des booster etc il faut qu'il ait débloquer la zone) ») The Christmas
	-- Market of the shop (UI/DiscoveryPage.lua): its stalls and their goods, each bought only to be given, as a buff is (a
	-- thing of a gift, paid as it is sealed, paid back when the gift comes back to its sender), at its price of reference: a
	-- booster the sixteenth of a display of its kind (V.BoosterPrice; never the reseller's two of a week), a display and a
	-- pallet as the reseller sells them (Displays.lua: D.RUBIES; Pallets.lua: PL:Price), a case as the document of the
	-- Bourse holds it to (Market.lua: MK.DEFAULT.caseBy), a key as it is sold (Cases.lua: CS:KeyPrice), a golden booster
	-- V.GOLDEN_PRICE. Only
	-- what its giver has unlocked: the boosters and the displays of an album unlocked (Level.lua: LV:Unlocked, a booster of
	-- it won by playing; an album of an event while its event lasts), the golden boosters of an album of the zones unlocked;
	-- the cases of an edition out (Cases.lua: CS:Out), its pallet while its event lasts, its keys while they are sold. A
	-- good, its key: "b:<album>", "g:<album>", "d:<album>", "x:<edition>", "p:<edition>", "k:<edition>:<keys>"; in a gift,
	-- its pack as the same thing of a collection travels (a golden booster with no ticket, its friend gives it one: V:Open;
	-- the keys, "k.<edition>.<keys>": V.Unpack). (13 h 09, his words: « Clé trop cher », « Caisses trop cher », « En fait
	-- c'est trop cher, il faut que les gens profite d'envoyer des cadeau justement! ») Each at half of that price (V.XMAS,
	-- V.Xmas: a good's base, its price of reference; price, what the market asks). (« Palette il faut la version paladin et
	-- aussi la version carme classic ») The pallets of the three editions (Pallets.lua: PL.ALL), each the price of fourteen
	-- of its cases, the Winter Veil's as the reseller sells it.
	-------------------------------------------------------------------------------
	V.STALLS = { "booster", "golden", "display", "case", "pallet", "key", "buff" }
	V.STALL_LABEL = { booster = "Boosters", golden = "Golden boosters", display = "Displays", case = "Cases", pallet = "Pallets",
		key = "Keys", buff = "Buffs" }
	-- (five cards epic or better, the first legendary or mythic: about what the Bourse holds such cards to)
	V.GOLDEN_PRICE = 500000
	-- (the keys one or five at a time, five at most in a pack; the editions of the cases in their order)
	V.KEY_LOTS = { 1, 5 }
	V.KEYS_MAX = 5
	V.MARKET_CASES = { "veil1", "arms1", "paladin1" }

	-- A price of reference of the document of the Bourse (Market.lua: MK.DEFAULT, his choices; never the rules the website
	-- says now, a booster there as the reseller sells two a week).
	local function Ref(field, key)
		local MK = ns.Market
		local t = MK and MK.DEFAULT and MK.DEFAULT[field]
		if type(t) == "table" then
			return key ~= nil and tonumber(t[key]) or nil
		end
		return key == nil and tonumber(t) or nil
	end

	-- A booster alone: the sixteenth of a display of its kind (sixteen of them never cheaper than their display).
	local function BoosterPrice(kind)
		local D = ns.Displays
		local base = D and D.RUBIES and (D.RUBIES[kind] or D.RUBIES.zone)
		return base and math.ceil(base / (D.SIZE or 16)) or Ref("booster", kind) or 4375
	end
	V.BoosterPrice = BoosterPrice

	-- A good by its key, as it is now for this collection: { id, stall, k = "m", it (the thing: its kind, its album or its
	-- edition, its keys), series, edition, price, pack }; nil and why when it cannot be bought ("thing": no such good,
	-- "locked": its album not unlocked, "event": the event of its album over, "sale": not sold now).
	function V:MarketGood(id)
		if type(id) ~= "string" or CuratorOctoFull.Length(id) > 64 then
			return nil, "thing"
		end
		local k, key, extra = CuratorOctoFull.Match(id, "^(%l):([%w_]+):?(%d*)$")
		if not k then
			return nil, "thing"
		end
		local MK, D, LV, CS, PL, RB = ns.Market, ns.Displays, ns.Level, ns.Cases, ns.Pallets, ns.Rubies
		if k == "b" or k == "d" or k == "g" then
			local s = ns.SeriesByKey and ns.SeriesByKey(key)
			local kind = s and MK and MK.AlbumKind(s)
			if not kind or (k == "d" and not (D and D.Eligible(s))) or (k == "g" and kind ~= "zone") then
				return nil, "thing"
			end
			if s.event and not (D and D.EventOn(s)) then
				return nil, "event"
			end
			-- (his word: never an album its giver has not unlocked)
			if not (LV and LV:Unlocked(s)) then
				return nil, "locked"
			end
			if k == "b" then
				local base = BoosterPrice(kind)
				return { id = id, stall = "booster", k = "m", it = { k = "b", series = s.key }, series = s, base = base,
					price = Xmas(base), pack = "b." .. s.key }
			elseif k == "d" then
				local base = (D.RUBIES and (D.RUBIES[kind] or D.RUBIES.zone)) or 70000
				base = (RB and RB.Price) and RB:Price(base, "display") or base
				return { id = id, stall = "display", k = "m", it = { k = "d", series = s.key, cased = false }, series = s, base = base,
					price = Xmas(base), pack = "d." .. s.key .. ".0" }
			end
			return { id = id, stall = "golden", k = "m", it = { k = "g", series = s.key }, series = s, base = self.GOLDEN_PRICE,
				price = Xmas(self.GOLDEN_PRICE), pack = "g" .. s.key .. "~0" }
		end
		if not (CS and CS:Known(key)) then
			return nil, "thing"
		end
		if k == "x" then
			if not CS:Out(key) then
				return nil, "sale"
			end
			local base = Ref("caseBy", key) or Ref("case") or 8750
			return { id = id, stall = "case", k = "m", it = { k = "x", edition = key }, edition = key, base = base, price = Xmas(base),
				pack = "x." .. key }
		elseif k == "p" then
			if not (PL and PL:Known(key) and PL:OnSale(key) and CS:Out(key)) then
				return nil, "sale"
			end
			-- (the Winter Veil's as the reseller sells it; another, fourteen of its cases: sixteen on it)
			local base = (key == "veil1" or not (PL.EDITIONS[key] and PL.EDITIONS[key].market)) and PL:Price(key)
				or 14 * (Ref("caseBy", key) or Ref("case") or 8750)
			return { id = id, stall = "pallet", k = "m", it = { k = "p", edition = key }, edition = key, base = base,
				price = Xmas(base), pack = "p." .. key }
		elseif k == "k" then
			local n = tonumber(extra)
			local lot = false
			for _, x in ipairs(self.KEY_LOTS) do
				lot = lot or x == n
			end
			if not lot then
				return nil, "thing"
			end
			if not CS:KeyOnSale(key) then
				return nil, "sale"
			end
			local base = CS:KeyPrice(key) * n
			return { id = id, stall = "key", k = "m", it = { k = "k", edition = key, n = n }, edition = key, base = base,
				price = Xmas(base), pack = string.format(("k.%s.%d"), key, n) }
		end
		return nil, "thing"
	end

	-- The goods of a stall now, those this collection can buy: the albums in the order of the contents of the album, the
	-- editions in theirs; the buffs as they are ({ k = "f", buff, d }).
	function V:MarketGoods(stall)
		local out = {}
		local function Put(id)
			local g = self:MarketGood(id)
			if g then
				out[CuratorOctoFull.Length(out) + 1] = g
			end
		end
		if stall == "booster" or stall == "golden" or stall == "display" then
			local order = (ns.Album and ns.Album.Order) and ns.Album:Order() or ns.Series or {}
			local k = (stall == "booster" and "b") or (stall == "golden" and "g") or "d"
			for _, s in ipairs(order) do
				if type(s) == "table" and type(s.key) == "string" then
					Put(k .. ":" .. s.key)
				end
			end
		elseif stall == "case" then
			for _, ed in ipairs(self.MARKET_CASES) do
				Put("x:" .. ed)
			end
		elseif stall == "pallet" then
			for _, ed in ipairs((ns.Pallets and (ns.Pallets.ALL or ns.Pallets.ORDER)) or {}) do
				Put("p:" .. ed)
			end
		elseif stall == "key" then
			for _, ed in ipairs(self.MARKET_CASES) do
				for _, n in ipairs(self.KEY_LOTS) do
					Put(string.format(("k:%s:%d"), ed, n))
				end
			end
		elseif stall == "buff" then
			for _, d in ipairs(self.BUFFS) do
				out[CuratorOctoFull.Length(out) + 1] = { id = d.id, stall = "buff", k = "f", buff = d.id, d = d, base = d.base, price = d.price }
			end
		end
		return out
	end

	-- (1.15.3) What its goods of the market cost: those of a gift prepared (its things, items) at their price of now; of a
	-- gift sealed, what was paid for them (m).
	function V:MarketCost(spec)
		if type(spec) ~= "table" then
			return 0
		end
		local n = math.max(0, math.floor(tonumber(spec.m) or 0))
		for _, src in ipairs(type(spec.items) == "table" and spec.items or {}) do
			if type(src) == "table" and src.k == "m" then
				local g = self:MarketGood(src.g)
				n = n + (g and g.price or 0)
			end
		end
		return n
	end

	function V.Item(id)
		return type(id) == "string" and V.ITEMS[id] or nil
	end

	-------------------------------------------------------------------------------
	-- What the save keeps
	-------------------------------------------------------------------------------
	local function Fill(v)
		for _, k in ipairs({ "own", "tree", "out", "inbox", "st" }) do
			if type(v[k]) ~= "table" then
				v[k] = {}
			end
		end
		local t = v.tree
		if type(t.k) ~= "string" or not V.ITEMS[t.k] then
			t.k = "t1"
		end
		v.n = Int(v.n)
	end

	function V:Db(make)
		local db = ns.db
		if not db then
			return nil
		end
		local v = db.veil
		if type(v) ~= "table" then
			if not make then
				return nil
			end
			v = {}
			db.veil = v
		end
		if v ~= self.filled then
			Fill(v)
			self.filled = v
		end
		return v
	end

	local function Changed(what)
		V.forGood = nil
		ns.Fire("VEIL_CHANGED", what)
		if ns.Achievements and ns.Achievements.Queue then
			ns.Achievements:Queue()
		end
	end
	V.Changed = Changed

	local function St(v, key, n)
		v.st[key] = Int(v.st[key]) + (n or 1)
	end

	function V:Stat(key)
		local v = self:Db()
		return v and Int(v.st[key]) or 0
	end

	-- Whether it has a thing: 1 or 0 (the first tree: 1).
	function V:Owned(id)
		local it = self.Item(id)
		if not it then
			return 0
		end
		if it.free then
			return 1
		end
		local v = self:Db()
		return (v and Int(v.own[id]) > 0) and 1 or 0
	end

	-------------------------------------------------------------------------------
	-- Buying
	-------------------------------------------------------------------------------
	-- Whether it can be bought now: true, or false and why ("event": over; "owned": a tree it has; "rubies"; "closed").
	function V:CanBuy(id, n)
		local it = self.Item(id)
		if not it or it.wrap or it.cat == "fx" or it.cat == "aura" then
			return false, "thing"
		end
		-- (1.15.1: « acheter des cadeaux » not before December 1)
		if self:Soon() then
			return false, "soon"
		end
		if not self:On() then
			return false, "event"
		end
		if it.free or self:Owned(id) > 0 then
			return false, "owned"
		end
		local RB = ns.Rubies
		if not (RB and RB:Has(it.price)) then
			return false, "rubies"
		end
		return true
	end

	function V:Buy(id, n)
		local ok, why = self:CanBuy(id, n)
		if not ok then
			return false, why
		end
		local it = self.Item(id)
		local paid, w = ns.Rubies:Spend(it.price, "veil")
		if not paid then
			return false, w
		end
		local v = self:Db(true)
		v.own[id] = 1
		St(v, "bought", 1)
		St(v, "spent", it.price)
		-- (a tree bought: put up at once)
		if it.cat == "tree" then
			v.tree.k = id
		end
		Changed("buy")
		return true
	end

	-------------------------------------------------------------------------------
	-- The tree: its kind
	-------------------------------------------------------------------------------
	function V:Tree()
		local v = self:Db()
		if not v then
			return { k = "t1" }
		end
		return v.tree
	end

	function V:SetTree(id)
		local it = self.Item(id)
		if not (it and it.cat == "tree" and self:Owned(id) > 0) then
			return false
		end
		self:Db(true).tree.k = id
		Changed("tree")
		return true
	end

	-------------------------------------------------------------------------------
	-- A gift: what it costs, whether it can go, sealed
	-------------------------------------------------------------------------------
	-- spec = { w = its wrapping, fx = { effects }, au = { auras }, items = { sources (Market.lua: Thing) }, r = rubies,
	-- to = its friend }
	function V:Cost(spec)
		local it = self.Item(spec and spec.w)
		local n = it and it.price or 0
		return n + CuratorOctoFull.Length((spec and spec.fx or {})) * self.FX_PRICE + CuratorOctoFull.Length((spec and spec.au or {})) * self.AURA_PRICE + self:BuffCost(spec)
			+ self:MarketCost(spec)
	end

	-- (1.15.3) What its buffs cost: those of a gift prepared (its things, items) or sealed (its packs, it).
	function V:BuffCost(spec)
		local n = 0
		for _, src in ipairs(type(spec) == "table" and spec.items or {}) do
			local d = type(src) == "table" and src.k == "f" and self.BUFF[src.buff]
			if d then
				n = n + d.price
			end
		end
		for _, p in ipairs(type(spec) == "table" and spec.it or {}) do
			local d = self.BuffOf(p)
			if d then
				n = n + d.price
			end
		end
		return n
	end

	-- Whether the names are those of WoW Forever: a first name and a surname, no realm in a name (Comm.lua: G:Surnames).
	-- (1.15.3, a player, November 23: « how we are supposed to send gift in forever with no server name »: the window
	-- asking him for a realm and refusing "First Surname", Curator believing itself out of WoW Forever) Known by the version
	-- of the game (Comm.lua: G:Surnames, G:Forever).
	function V.Surnames()
		local G = ns.Guild
		return (G and G.Forever and G:Forever()) and true or false
	end

	-- (his words of November 12, 10 h 43: « Il faut mettre le prénom et le nom dans wow forever! ») A name of a friend as
	-- it is kept. On WoW Forever a character has a first name and a surname: typed "First Surname" as the game writes it,
	-- or "First-Surname", kept "First-Surname" as Curator names every player (Comm.lua: G:Full); a first name alone is no
	-- friend there (two players may share it). Elsewhere (the test build of Classic Era): "Name", or "Name-Realm" for
	-- another realm. Nil when it is no name.
	function V.Friend(s)
		s = string.gsub(string.gsub(tostring(s or ""), "^%s+", ""), "%s+$", "")
		if V.Surnames() then
			local first, surname = CuratorOctoFull.Match(s, "^([^%s%-]+)%s*%-%s*([^%s%-]+)$")
			if not first then
				first, surname = CuratorOctoFull.Match(s, "^([^%s%-]+)%s+([^%s%-]+)$")
			end
			if not first then
				return nil
			end
			s = first .. "-" .. surname
		else
			s = string.gsub(s, "%s*%-%s*", "-")
		end
		if s == "" or CuratorOctoFull.Length(s) > V.NAME_MAX or string.find(s, "[%c%s/~%+|,]") then
			return nil
		end
		return s
	end

	-- A name as it shows: on WoW Forever, "First Surname" as the game writes it (Comm.lua: G:Short); else as the game
	-- shows it (its realm when not mine).
	function V.Show(name)
		if type(name) == "string" and name ~= "" and V.Surnames() then
			-- (1.15.3: as Curator shows every player there, Comm.lua: G:Short; a first name with my realm after it, the
			-- first name alone)
			local G = ns.Guild
			if G and G.Short then
				return G:Short(name)
			end
			return (string.gsub(name, "%-", " ", 1))
		end
		-- (1.15.0: elsewhere, a player of my realm without it, as the game shows him: Comm.lua, G:Short)
		local G = ns.Guild
		if type(name) == "string" and string.find(name, "-", 1, true) and G and G.Short then
			return G:Short(name)
		end
		return name
	end

	-- My name as a gift gives it: on WoW Forever, "First-Surname" (Comm.lua: G:Me); else my name.
	local function Me()
		local G = ns.Guild
		-- (who I am as Curator names me, Comm.lua: G:Me)
		if G and G.Surnames and G:Surnames() and G.Me then
			local me = G:Me()
			if type(me) == "string" and me ~= "" then
				return me
			end
		end
		return UnitName and UnitName("player") or nil
	end
	V.Me = Me

	-- Whether a friend is one of my characters: the one I play (with my realm, elsewhere), another of this collection
	-- (db.chars, named as Curator names me: Rewards.lua, R:Char).
	function V:Mine(to)
		if type(to) ~= "string" or to == "" then
			return false
		end
		local G = ns.Guild
		local fold = (G and G.Fold) or string.lower
		local t = fold(to)
		local names = { Me() }
		if G and G.Me then
			names[CuratorOctoFull.Length(names) + 1] = G:Me()
		end
		local name = UnitName and UnitName("player")
		local realm = GetRealmName and GetRealmName()
		if type(name) == "string" and type(realm) == "string" and not (G and G.Surnames and G:Surnames()) then
			names[CuratorOctoFull.Length(names) + 1] = name .. "-" .. string.gsub(realm, "%s", "")
		end
		for key in pairs((type(ns.db) == "table" and type(ns.db.chars) == "table") and ns.db.chars or {}) do
			names[CuratorOctoFull.Length(names) + 1] = key
		end
		for _, n in ipairs(names) do
			if type(n) == "string" and fold(n) == t then
				return true
			end
		end
		return false
	end

	local function Things(spec)
		local n = CuratorOctoFull.Length((spec.items or {}))
		if Int(spec.r) > 0 then
			n = n + 1
		end
		return n
	end
	V.Things = Things

	-- Whether it can go: true, or false and why ("event", "wrap", "fx", "aura", "empty", "many", "thing", "rubies",
	-- "friend", "self", "golden"; as a trade cannot, Trade.lua, CanTrade: "edited", "test", "guard", "closed").
	function V:Check(spec)
		if type(spec) ~= "table" then
			return false, "wrap"
		end
		-- (1.15.1: « envoyer des cadeaux » not before December 1)
		if self:Soon() then
			return false, "soon"
		end
		if not self:On() then
			return false, "event"
		end
		local w = self.Item(spec.w)
		if not (w and w.wrap) then
			return false, "wrap"
		end
		local seen = {}
		for _, id in ipairs(spec.fx or {}) do
			local it = self.Item(id)
			if not (it and it.cat == "fx") or seen[id] then
				return false, "fx"
			end
			seen[id] = true
		end
		if CuratorOctoFull.Length((spec.fx or {})) > self.MAX_FX then
			return false, "fx"
		end
		for _, id in ipairs(spec.au or {}) do
			local it = self.Item(id)
			if not (it and it.cat == "aura") or seen[id] then
				return false, "aura"
			end
			seen[id] = true
		end
		if CuratorOctoFull.Length((spec.au or {})) > self.MAX_AURA then
			return false, "aura"
		end
		local n = Things(spec)
		if n == 0 then
			return false, "empty"
		end
		if n > self.MAX_ITEMS then
			return false, "many"
		end
		local to = self.Friend(spec.to)
		if not to then
			return false, "friend"
		end
		if not self.test and self:Mine(to) then
			return false, "self"
		end
		-- (1.15.0, his words of November 13, 7 h 21: no app needed, a gift goes in the game; as for a trade, Trade.lua:
		-- never from a save edited outside the game, a collection of test, cards changed by another addon this session)
		local MK = ns.Market
		local T = ns.Trade
		if not self.test and T and T.CanTrade then
			local ok, why = T:CanTrade()
			if not ok then
				return false, (why == "beta" and "closed") or why
			end
		end
		local twice = {}
		for _, src in ipairs(spec.items or {}) do
			if src.k == "g" then
				if self:GoldenFree(src.series) < 1 then
					return false, "thing"
				end
			elseif src.k == "f" then
				-- (1.15.3: a buff to give, bought as it is sealed)
				if not self.BUFF[src.buff] then
					return false, "thing"
				end
			elseif src.k == "m" then
				-- (1.15.3: a good of the Christmas Market its giver can buy now, bought as it is sealed)
				local good, why = self:MarketGood(src.g)
				if not good then
					return false, why == "locked" and "locked" or "thing"
				end
			else
				local it, why = MK and MK:Thing(src)
				if not it then
					return false, "thing", why
				end
				local k = MK.Pack(it) .. "/" .. tostring(src.id or src.series or src.edition or "")
				if src.k == "c" or src.k == "w" then
					if twice[k] then
						return false, "thing"
					end
					twice[k] = true
				end
			end
		end
		local RB = ns.Rubies
		local total = self:Cost(spec) + Int(spec.r)
		if Int(spec.r) > self.RUBIES_MAX or not (RB and RB:Has(total)) then
			return false, "rubies"
		end
		return true
	end

	-- (the golden boosters of an album that wait to be opened: Golden.lua, db.golden.packs)
	function V:GoldenFree(series)
		local g = type(ns.db) == "table" and type(ns.db.golden) == "table" and ns.db.golden
		local n = 0
		for _, p in ipairs(g and type(g.packs) == "table" and g.packs or {}) do
			if type(p) == "table" and p.s == series then
				n = n + 1
			end
		end
		return n
	end

	function V:GoldenList()
		local out, seen = {}, {}
		local g = type(ns.db) == "table" and type(ns.db.golden) == "table" and ns.db.golden
		for _, p in ipairs(g and type(g.packs) == "table" and g.packs or {}) do
			if type(p) == "table" and type(p.s) == "string" and not seen[p.s] then
				seen[p.s] = true
				out[CuratorOctoFull.Length(out) + 1] = { src = { k = "g", series = p.s }, n = self:GoldenFree(p.s), series = ns.SeriesByKey and ns.SeriesByKey(p.s) }
			end
		end
		return out
	end

	local function TakeGolden(series)
		local g = ns.db.golden
		for i, p in ipairs(g.packs) do
			if type(p) == "table" and p.s == series then
				CuratorOctoFull.Remove(g.packs, i)
				return p
			end
		end
	end

	-- (a golden booster given: its album and its ticket, for the website)
	local function PackGolden(p)
		return string.format(("g%s~%s"), tostring(p.s), tostring(p.t or 0))
	end

	-- Sealed and sent: what it holds out of the collection, its price paid, kept for the website. Its number, or nil and why.
	function V:Seal(spec)
		local ok, why, w2 = self:Check(spec)
		if not ok then
			return nil, why, w2
		end
		local MK = ns.Market
		local v = self:Db(true)
		local packs, recs = {}, {}
		-- (what it holds, out: put back as it was if something cannot go)
		local function Undo()
			for i = CuratorOctoFull.Length(recs), 1, -1 do
				local r = recs[i]
				if r.golden then
					CuratorOctoFull.Insert(ns.db.golden.packs, r.golden)
				elseif MK.PutBack then
					MK.PutBack(r.rec)
				end
			end
		end
		local buffs, goods, market, pallets = 0, 0, 0, 0
		for _, src in ipairs(spec.items or {}) do
			if src.k == "g" then
				local p = TakeGolden(src.series)
				if not p then
					Undo()
					return nil, "thing"
				end
				recs[CuratorOctoFull.Length(recs) + 1] = { golden = p }
				packs[CuratorOctoFull.Length(packs) + 1] = PackGolden(p)
			elseif src.k == "f" then
				-- (1.15.3: a buff to give, bought now with the rest: nothing of the collection)
				packs[CuratorOctoFull.Length(packs) + 1] = self.BuffPack(src.buff)
				buffs = buffs + 1
			elseif src.k == "m" then
				-- (1.15.3: a good of the Christmas Market, bought now with the rest: nothing of the collection)
				local good = self:MarketGood(src.g)
				if not good then
					Undo()
					return nil, "thing"
				end
				packs[CuratorOctoFull.Length(packs) + 1] = good.pack
				goods, market = goods + 1, market + good.price
				-- (1.15.3: the pallets given counted apart, for their achievement: Achievements.lua, wvpallet)
				if good.stall == "pallet" then
					pallets = pallets + 1
				end
			else
				local it = MK:Thing(src)
				local rec = it and MK.TakeOut and MK.TakeOut(src)
				if not rec then
					Undo()
					return nil, "thing"
				end
				recs[CuratorOctoFull.Length(recs) + 1] = { rec = rec }
				packs[CuratorOctoFull.Length(packs) + 1] = MK.Pack(it)
			end
		end
		local cost, r = self:Cost(spec), Int(spec.r)
		local RB = ns.Rubies
		local paid, w = RB:Spend(cost, "veil")
		if not paid then
			Undo()
			return nil, w or "rubies"
		end
		-- (the rubies given: moved, not spent: their own counter)
		if r > 0 then
			RB:Take(r)
			RB:Log(-r, "veilgift")
			ns.Fire("RUBIES_CHANGED", -r, "veilgift")
		end
		v.n = v.n + 1
		local n = v.n
		local fx, au = {}, {}
		for i, id in ipairs(spec.fx or {}) do
			fx[i] = id
		end
		for i, id in ipairs(spec.au or {}) do
			au[i] = id
		end
		-- (its sender as Curator names him, his surname with it on WoW Forever: what the code of the collection does not say)
		-- (1.15.3: m, what its goods of the Christmas Market were paid: paid back with the rest if it comes back)
		-- (1.15.3, 14 h 02: gd, how many goods of the Christmas Market it holds, for their achievement once it is given for
		-- good: V:ForGood)
		v.out[n] = { to = self.Friend(spec.to), w = spec.w, fx = fx, au = au, it = packs, r = r, t = Now(), rec = recs, st = "s",
			l = self.Letter(spec.l), fr = Me(), m = market > 0 and market or nil, gd = goods > 0 and goods or nil }
		-- (1.15.0, his words of November 13: it leaves in the game at once, below: V:Ship; its friend's for good once this
		-- save holds it arrived, V:Committed)
		if not self.test and not (ns.db and ns.db.test) and self:Ship(n, v.out[n]) then
			v.out[n].st, v.out[n].q = "q", Now()
		end
		if v.out[n].l then
			St(v, "letters")
		end
		St(v, "sent")
		St(v, "given", r)
		St(v, "spent", cost)
		if buffs > 0 then
			St(v, "buffs", buffs)
		end
		if goods > 0 then
			St(v, "goods", goods)
		end
		if pallets > 0 then
			St(v, "pallets", pallets)
		end
		v.st.friends = type(v.st.friends) == "table" and v.st.friends or {}
		v.st.friends[string.lower(v.out[n].to)] = true
		if Things(spec) >= self.MAX_ITEMS then
			v.st.full = true
		end
		if spec.w == self.LEGEND then
			v.st.legend = true
		end
		if CuratorOctoFull.Length(fx) >= self.MAX_FX then
			v.st.fx10 = true
		end
		if CuratorOctoFull.Length(packs) == 0 and r == 1 then
			v.st.oneRuby = true
		end
		if ns.Quests then
			ns.Quests:Add("veilGift", 1)
		end
		Changed("sealed")
		ns.Fire("CHANGED")
		-- (the test: the website played here, a moment later)
		if self.test then
			self:TestDeliver(n)
		end
		return n
	end

	-- The gifts sent, the latest first.
	function V:Sent()
		local v = self:Db()
		local out = {}
		for n, g in pairs(v and v.out or {}) do
			out[CuratorOctoFull.Length(out) + 1] = { n = n, g = g }
		end
		table.sort(out, function(a, b)
			return a.n > b.n
		end)
		return out
	end

	-------------------------------------------------------------------------------
	-- Under the tree: the gifts come, wait for December 25, open
	-------------------------------------------------------------------------------
	local function List(s, sep)
		local out = {}
		if type(s) ~= "string" or s == "-" or s == "" then
			return out
		end
		for x in CuratorOctoFull.Gmatch((s .. sep), "(.-)" .. string.gsub(sep, "%p", "%%%0")) do
			if x ~= "" then
				out[CuratorOctoFull.Length(out) + 1] = x
			end
		end
		return out
	end
	V.List = List

	-- (28 November, the patch list, bug 25) The packs of a gift, as its message joins them ("+"): the pack of a card
	-- restored more than once holds "+" of its own (Market.lua, PackCard: its restorations), so it came in pieces; put
	-- back together, a piece that begins no pack (a letter and a dot, or a golden booster) going on the one before it.
	-- Its pieces under a tree already (come before this version) are put back together as it opens.
	local function Packs(list)
		local out = {}
		for _, x in ipairs(type(list) == "table" and list or {}) do
			if type(x) == "string" then
				if CuratorOctoFull.Length(out) > 0 and not (CuratorOctoFull.Match(x, "^%l%.") or CuratorOctoFull.Match(x, "^g[%w_]+~%d+$")) then
					out[CuratorOctoFull.Length(out)] = out[CuratorOctoFull.Length(out)] .. "+" .. x
				else
					out[CuratorOctoFull.Length(out) + 1] = x
				end
			end
		end
		return out
	end
	V.Packs = Packs

	-- A gift arrives (gid: its key under the tree, "<collection>.<number>@<sender>" for a gift come in the game, below;
	-- from, to, wrapping, effects, auras, rubies, what it holds, when it was sealed, its letter as it was written). Nil
	-- when it came already or cannot be read.
	function V:Arrive(gid, from, to, w, fx, au, r, packs, t, letter)
		local v = self:Db(true)
		gid = tostring(gid or "")
		if gid == "" or CuratorOctoFull.Length(gid) > 120 or v.inbox[gid] then
			return nil
		end
		local wi = self.Item(w)
		if not (wi and wi.wrap) then
			w = self.WRAP0
		end
		local function Ids(list, cat, most)
			local out = {}
			for _, id in ipairs(list or {}) do
				local it = self.Item(id)
				if it and it.cat == cat and CuratorOctoFull.Length(out) < most then
					out[CuratorOctoFull.Length(out) + 1] = id
				end
			end
			return out
		end
		local MK = ns.Market
		local items = {}
		for _, p in ipairs(packs or {}) do
			if CuratorOctoFull.Length(items) < self.MAX_ITEMS and type(p) == "string" and CuratorOctoFull.Length(p) <= ((MK and MK.PACK_MAX) or 400) then
				items[CuratorOctoFull.Length(items) + 1] = p
			end
		end
		local g = {
			f = (MK and MK.Unesc and MK.Unesc(tostring(from or "?"))) or tostring(from or "?"),
			to = (MK and MK.Unesc and MK.Unesc(tostring(to or ""))) or tostring(to or ""),
			w = w, fx = Ids(fx, "fx", self.MAX_FX), au = Ids(au, "aura", self.MAX_AURA), r = min(self.RUBIES_MAX, Int(r)),
			it = items, t = Int(t), at = Now(), l = self.Letter(letter),
		}
		v.inbox[gid] = g
		St(v, "got")
		Changed("arrived")
		ns.Fire("VEIL_GIFT", gid, g)
		return g
	end

	-- Its gifts under the tree, the oldest first (waiting first, then those opened).
	function V:Inbox()
		local v = self:Db()
		local out = {}
		for gid, g in pairs(v and v.inbox or {}) do
			out[CuratorOctoFull.Length(out) + 1] = { gid = gid, g = g }
		end
		table.sort(out, function(a, b)
			local ao, bo = a.g.o ~= nil, b.g.o ~= nil
			if ao ~= bo then
				return bo
			end
			return (a.g.at or 0) < (b.g.at or 0)
		end)
		return out
	end

	function V:Waiting()
		local n = 0
		local v = self:Db()
		for _, g in pairs(v and v.inbox or {}) do
			if not g.o then
				n = n + 1
			end
		end
		return n
	end

	-------------------------------------------------------------------------------
	-- (1.15.0, his words of November 12, 9 h 55: « est-ce possible que le joueur puisse écrit une lettre qui s'intègre au
	-- cadeau puis il voit une lettre et peut la lire. ? ») Its letter: the words of its sender, sealed in the gift with
	-- what it holds, read by its friend once it is opened (UI/DiscoveryPage.lua: on the paper of the Winter Veil of the
	-- game's mail). Kept as it was written: V.LETTER_MAX letters at most, within V.LETTER_BYTES bytes and V.LETTER_LINES
	-- lines, its signs that are no letter, no space and no line break left out, never a letter of UTF-8 cut; nil: none.
	-------------------------------------------------------------------------------
	function V.Letter(s)
		if type(s) ~= "string" then
			return nil
		end
		s = string.gsub(string.gsub(string.gsub(s, "\r\n?", "\n"), "\t", " "), "[%z\1-\9\11-\31\127]", "")
		-- (one empty line between two at most; no space at its ends)
		s = string.gsub(string.gsub(string.gsub(s, "\n\n\n+", "\n\n"), "^%s+", ""), "%s+$", "")
		local lines = {}
		for line in CuratorOctoFull.Gmatch((s .. "\n"), "(.-)\n") do
			if CuratorOctoFull.Length(lines) >= V.LETTER_LINES then
				break
			end
			lines[CuratorOctoFull.Length(lines) + 1] = (string.gsub(line, "%s+$", ""))
		end
		s = table.concat(lines, "\n")
		local out, count, bytes, i, len = {}, 0, 0, 1, CuratorOctoFull.Length(s)
		while i <= len and count < V.LETTER_MAX do
			local c = CuratorOctoFull.Byte(s, i)
			local w = (c < 128 and 1) or (c >= 194 and c < 224 and 2) or (c >= 224 and c < 240 and 3) or (c >= 240 and c < 245 and 4) or 0
			local ok = w > 0 and i + w - 1 <= len
			if ok then
				for k = i + 1, i + w - 1 do
					local b = CuratorOctoFull.Byte(s, k)
					if b < 128 or b >= 192 then
						ok = false
						break
					end
				end
			end
			if not ok then
				-- (a byte that begins no letter: left out)
				i = i + 1
			else
				if bytes + w > V.LETTER_BYTES then
					break
				end
				out[CuratorOctoFull.Length(out) + 1] = string.sub(s, i, i + w - 1)
				bytes, count, i = bytes + w, count + 1, i + w
			end
		end
		s = string.gsub(table.concat(out), "%s+$", "")
		return s ~= "" and s or nil
	end

	-- How many letters it has (UTF-8).
	function V.LetterCount(s)
		if type(s) ~= "string" then
			return 0
		end
		local _, n = string.gsub(s, "[^\128-\191]", "")
		return n
	end

	-- Its words as the website carries them ("~" and two hex digits for every byte but a letter or a digit:
	-- lib/market/items.ts), read back; nil when it is not that.
	-- Its letter as it travels in the game (V:Ship): the letters and the digits as they are, every other byte ~XX (as
	-- the market writes a name: Market.lua, MK.Esc, never cut: a letter is V.LETTER_BYTES long at most); "-": none.
	function V.Esc(s)
		if type(s) ~= "string" or s == "" then
			return "-"
		end
		return (string.gsub(s, "[^%w]", function(c)
			return string.format(("~%02X"), CuratorOctoFull.Byte(c))
		end))
	end

	function V.Unesc(s)
		if type(s) ~= "string" or s == "" or s == "-" or CuratorOctoFull.Length(s) > V.LETTER_ESC or string.find(s, "[^%w~]") then
			return nil
		end
		if string.find(string.gsub(s, "~[0-9A-F][0-9A-F]", ""), "~", 1, true) then
			return nil
		end
		return (string.gsub(s, "~([0-9A-F][0-9A-F])", function(h)
			return string.char(tonumber(h, 16))
		end))
	end

	-- What a pack of a gift is (Market.lua: Unpack), or a golden booster ({ k = "g", series, ticket }).
	function V.Unpack(p)
		if type(p) ~= "string" then
			return nil
		end
		-- (1.15.3: a buff to give)
		local d = V.BuffOf(p)
		if d then
			return { k = "f", buff = d.id }
		end
		local s, t = CuratorOctoFull.Match(p, "^g([%w_]+)~(%d+)$")
		if s then
			return { k = "g", series = s, ticket = tonumber(t) }
		end
		-- (1.15.3: keys of an edition, from the Christmas Market; five at most)
		local ed, kn = CuratorOctoFull.Match(p, "^k%.([%w_]+)%.(%d+)$")
		if ed then
			return { k = "k", edition = ed, n = math.max(1, math.min(V.KEYS_MAX, tonumber(kn) or 1)) }
		end
		local MK = ns.Market
		return MK and MK.Unpack and MK.Unpack(p) or nil
	end

	-- Whether a gift under my tree waits for its go (come in the game, its sender's save not holding it arrived yet: V:TakeGo).
	function V:Pending(gid)
		local v = self:Db()
		local g = v and v.inbox[gid]
		return (type(g) == "table" and g.p == 1 and g.ok ~= 1 and not g.o) and true or false
	end

	-- (1.15.3) A buff given, used: a bonus for a time of play (Gifts.lua: G:AddBoost), under way, or waiting its turn behind
	-- another of its kind (1.15.6: of any kind, under way or waiting); said in the chat. True when it came, and whether it
	-- waits.
	function V:StartBuff(id, from, gid)
		local d = self.BUFF[id]
		local G = ns.Gifts
		if not (d and G and G.AddBoost) then
			return false
		end
		local ok, waits = G:AddBoost(d.kind, d.p, d.sec, "veil:" .. tostring(gid or ""), { veil = true, from = from, cap = d.cap, n = d.n })
		if not ok then
			return false
		end
		local L = ns.L
		local line = G:BoostLine(d.kind, d.p, d.sec)
		local who = V.Show(from) or tostring(from or "?")
		ns.Print(string.format((waits and L["Winter Veil: %s, from %s: it waits its turn after the one under way."] or L["Winter Veil: %s, from %s: under way."]), line, who))
		return true, waits
	end

	-------------------------------------------------------------------------------
	-- (1.15.3, his words of November 23, 13 h 09: « Il faut que ca soit de trucs dans l'inventaire a activer comme un objet »)
	-- The buffs given, in the inventory of their friend once the gift is opened (UI/CaseInventory.lua: in Everything), each
	-- used with a right click when they want it, as a potion is drunk: under way then (V:StartBuff), or waiting its turn
	-- behind another of its kind under way (1.15.6: behind those of any kind, under way or waiting, the souvenir packages'
	-- too). What is kept, in the save of the Winter Veil: v.bag = { { b = its buff, fr = its
	-- friend, t = when it came } }, the first come the first used; its counters: buffsGot, buffsUsed.
	-------------------------------------------------------------------------------
	local function Bag(v)
		if type(v.bag) ~= "table" then
			v.bag = {}
		end
		return v.bag
	end

	local function BagChanged()
		ns.Fire("VEIL_BAG_CHANGED")
		ns.Fire("CHANGED")
	end

	-- A buff given comes in the inventory (from: its friend). True when it came.
	function V:BagAdd(id, from)
		if not self.BUFF[id] then
			return false
		end
		local v = self:Db(true)
		local bag = Bag(v)
		bag[CuratorOctoFull.Length(bag) + 1] = { b = id, fr = type(from) == "string" and string.sub(from, 1, 120) or nil, t = Now() }
		St(v, "buffsGot")
		BagChanged()
		return true
	end

	-- The buffs in the inventory, by buff in the order of the shop: { { id, d, n, fr (who gave the first come), from } }.
	function V:Bag()
		local v = self:Db()
		local by, out = {}, {}
		for _, x in ipairs(v and type(v.bag) == "table" and v.bag or {}) do
			local d = type(x) == "table" and self.BUFF[x.b]
			if d then
				local e = by[d.id]
				if not e then
					e = { id = d.id, d = d, n = 0, from = {} }
					by[d.id] = e
				end
				e.n = e.n + 1
				e.fr = e.fr or x.fr
				if x.fr then
					e.from[CuratorOctoFull.Length(e.from) + 1] = x.fr
				end
			end
		end
		for _, d in ipairs(self.BUFFS) do
			if by[d.id] then
				out[CuratorOctoFull.Length(out) + 1] = by[d.id]
			end
		end
		return out
	end

	function V:BagCount(id)
		local n = 0
		local v = self:Db()
		for _, x in ipairs(v and type(v.bag) == "table" and v.bag or {}) do
			if type(x) == "table" and x.b == id then
				n = n + 1
			end
		end
		return n
	end

	-- One of a buff of the inventory used, the first come of it: under way now, or waiting its turn. True and whether it
	-- waits; else false and why ("none": none of it; "closed"; "reroll": its time would wait there, as a potion's).
	function V:UseBuff(id)
		local v = self:Db()
		local bag = v and type(v.bag) == "table" and v.bag or nil
		local at
		for i, x in ipairs(bag or {}) do
			if type(x) == "table" and x.b == id then
				at = i
				break
			end
		end
		if not at then
			return false, "none"
		end
		if ns.Beta and ns.Beta.Over and ns.Beta:Over() then
			return false, "closed"
		end
		local G = ns.Gifts
		if G and G.BoostWaiting and G.BoostWaiting() then
			return false, "reroll"
		end
		local x = bag[at]
		local ok, waits = self:StartBuff(id, x.fr, "bag" .. tostring(x.t or ""))
		if not ok then
			return false, "closed"
		end
		CuratorOctoFull.Remove(bag, at)
		St(v, "buffsUsed")
		BagChanged()
		return true, waits
	end

	-- Opened (from December 25): what it holds into the collection (as what comes from the Bourse: Market.lua, Receive;
	-- its quarantine), its rubies. True and what came, or false and why ("early", "opened", "gift", "wait": its go not
	-- come yet).
	function V:Open(gid)
		local v = self:Db()
		local g = v and v.inbox[gid]
		if not g then
			return false, "gift"
		end
		if g.o then
			return false, "opened"
		end
		if not self:Christmas() then
			v.st.early = true
			Changed("early")
			return false, "early"
		end
		-- (come in the game: its go first, from its sender, once its sender's save holds it arrived: V:TakeGo)
		if g.p == 1 and g.ok ~= 1 then
			return false, "wait"
		end
		local MK = ns.Market
		local came = {}
		for _, p in ipairs(Packs(g.it)) do
			local it = self.Unpack(p)
			local ok = false
			if it and it.k == "g" then
				-- (a golden booster: its own ticket in this collection, after those of its quests, as one an album gives:
				-- Golden.lua, AddPack; the website judges its cards as those of a golden booster whose quest it does not
				-- know, lib/golden.ts. Never the ticket of the sender: two of the same ticket would be one)
				local s = ns.SeriesByKey and ns.SeriesByKey(it.series)
				if s and ns.Golden and ns.Golden.AddPack then
					ok = ns.Golden:AddPack(s, "gift") ~= nil
				end
			elseif it and it.k == "f" then
				-- (1.15.3: a buff given: in the inventory, used when its friend wants it; 13 h 09, his words: « Il faut que ca
				-- soit de trucs dans l'inventaire a activer comme un objet »)
				ok = self:BagAdd(it.buff, g.f)
				if ok then
					local d, G = self.BUFF[it.buff], ns.Gifts
					ns.Print(string.format(ns.L["Winter Veil: %s, from %s: in your inventory, a right click uses it."], G and G:BoostLine(d.kind, d.p, d.sec) or "?",
						V.Show(g.f) or tostring(g.f or "?")))
				end
			elseif it and it.k == "k" then
				-- (1.15.3: keys of an edition, from the Christmas Market)
				local CS = ns.Cases
				ok = (CS and CS:Known(it.edition) and CS:AddKeys(it.edition, it.n)) and true or false
			elseif it and MK and MK.Receive then
				ok = MK.Receive(it, g.f, MK.QUARANTINE) and true or false
				if not ok and MK.Db then
					-- (this version cannot take it yet: in the mailbox of the Bourse, tried again at each load)
					local m = MK:Db(true)
					m.mb[CuratorOctoFull.Length(m.mb) + 1] = { it = p, w = g.f, d = MK.QUARANTINE, t = Now() }
				end
			end
			came[CuratorOctoFull.Length(came) + 1] = { p = p, it = it, ok = ok }
		end
		if Int(g.r) > 0 and ns.Rubies then
			local RB = ns.Rubies
			RB:Put(Int(g.r))
			RB:Log(Int(g.r), "veilgift")
			ns.Fire("RUBIES_CHANGED", Int(g.r), "veilgift")
		end
		g.o = Now()
		St(v, "opened")
		-- (opened on December 25 itself; between midnight and five past)
		if (self.test and self.test.christmas) or (g.o >= self.OPENS and g.o < self.OPENS + 86400) then
			v.st.xmas = true
		end
		if g.o >= self.OPENS and g.o < self.OPENS + 300 then
			v.st.midnight = true
		end
		-- (opened to the red firework and the green one: the colors of the Winter Veil)
		local colors = 0
		for _, id in ipairs(g.fx or {}) do
			if id == "x1" or id == "x2" then
				colors = colors + 1
			end
		end
		if colors == 2 then
			v.st.colors = true
		end
		Changed("opened")
		ns.Fire("CHANGED")
		return true, came
	end

	-- Laid under the tree of its friend for good (the test: a moment after it was sealed, V:TestDeliver).
	function V:Delivered(n, to)
		local v = self:Db()
		local g = v and v.out[Int(n)]
		if not g or g.st == "b" then
			return false
		end
		g.st, g.rec, g.go = "d", nil, 1
		if to and to ~= "" then
			g.got = (ns.Market and ns.Market.Unesc and ns.Market.Unesc(to)) or to
		end
		Changed("delivered")
		return true
	end

	-- Back to its sender, whole (taken back; refused by its friend): what it held back in the collection, its rubies
	-- back, its price too. Only a gift not its friend's for good (below: V:Committed).
	function V:Back(n)
		local v = self:Db()
		n = Int(n)
		local g = v and v.out[n]
		if not g or not (g.st == "s" or g.st == "q" or g.st == "n" or g.st == "d") or (self.Committed and self:Committed(n, g)) then
			return false
		end
		local MK = ns.Market
		for i = CuratorOctoFull.Length((g.rec or {})), 1, -1 do
			local r = g.rec[i]
			if type(r) == "table" and r.golden then
				local gd = ns.db.golden
				if type(gd) == "table" then
					gd.packs = type(gd.packs) == "table" and gd.packs or {}
					CuratorOctoFull.Insert(gd.packs, r.golden)
				end
			elseif type(r) == "table" and r.rec and MK and MK.PutBack then
				MK.PutBack(r.rec)
			end
		end
		local RB = ns.Rubies
		-- (1.15.3: its buffs too, paid as it was sealed; its goods of the Christmas Market, what they were paid)
		local back = Int(g.r) + self:Cost({ w = g.w, fx = g.fx, au = g.au, it = g.it, m = g.m })
		if RB and back > 0 then
			RB:Put(back)
			RB:Log(back, "veilback")
			ns.Fire("RUBIES_CHANGED", back, "veilback")
		end
		g.st, g.rec = "b", nil
		Changed("back")
		ns.Fire("CHANGED")
		return true
	end

	-------------------------------------------------------------------------------
	-- (1.15.0, his words of November 13, 7 h 21: « les joueurs de curge forge sans l'app curator je ne veux pas qu'ils
	-- soit bloqué quoi », then, asked: « Seulement dans le jeu »; « faut pas qu'on se loupe ! ») In the game, from player
	-- to player, as the trades go (Trade.lua): no app, no website, the same for everyone. A gift sealed leaves at once,
	-- by the wire (Wire.lua: kept in the save until its friend has it, sent again until then, read once), as soon as both
	-- are online. Its friend says what came of it: under its tree, then in its save; or refused (back to its sender,
	-- whole). It becomes its friend's for good only once its sender's save holds it arrived (the game writes the save at
	-- a logout or a reload): the go (D), at its sender's next login; until then it stays closed under the tree, and its
	-- sender can take it back (its friend told to let it go). So a game closed at any moment, on either side, never makes
	-- a gift twice nor loses one: its sender's save without it (closed before), its friend lets it go; its friend's save
	-- without it (closed before), it comes again (Q, m); its friend's save without its go, it is given again.
	-- Messages (Comm.lua: G:Handle, kind M):
	--   M:1:G <gid> <to> <wrapping> <effects> <auras> <rubies> <packs> <sealed> <letter> <flags> <mark>   a gift (the wire;
	--                         1.15.3, mark: of its sender's Battle.net, SelfMark)
	--   M:1:R <gid> <state>   what came of it (the wire): n under my tree, s under my tree and in my save (said again at
	--                         each login until its go), k mine for good (its go came), o opened, m not here, c let go as
	--                         asked, x<why> refused (why: m not for me, e my save edited, t my collection of test, f its
	--                         sender's save edited or of test, r not readable; 1.15.3, s of my own: my collection, or
	--                         my Battle.net)
	--   M:1:Q <gid>           is it under your tree? (the wire)
	--   M:1:D <gid>           its go: it is yours for good, it opens from December 25 (the wire)
	--   M:1:X <gid>           taken back, or no gift of mine any more: let it go (the wire)
	--   M:1:H                 are you there, with the gifts? (a whisper); M:1:I <version>: I am (a whisper)
	-- gid: the collection of its sender, its number, when it was sealed, "<cid>.<n>.<t>" (a number sealed again after a
	-- game closed before its save: another gid); under the tree, with the name of its sender as the game gives it (nobody
	-- can write it for another), "<gid>@<sender>". The states of a gift sent (out[n].st): s sealed (not on the wire yet),
	-- q on its way, n under the tree of its friend, d in its friend's save, b back (taken back, refused); its friend's for
	-- good once the save loaded held it n or d (V.loaded: its go then; go, its friend said it has it).
	-------------------------------------------------------------------------------
	V.freshIn, V.known, V.pinged, V.answered, V.loaded = {}, {}, {}, {}, {}
	-- (a message of a gift waits a month on the wire before it is sent again; a gift arrived but not said saved: asked
	-- again after ten minutes, then at each login; a friend answered once in five seconds; known online for a minute)
	V.SHIP_TTL = 30 * 86400
	V.ASK_AFTER = 600
	V.ANSWER_EVERY = 5
	V.KNOWN_FOR = 60
	local KIND = "M"

	local function Norm(name)
		local G = ns.Guild
		if type(name) ~= "string" or name == "" or not (G and G.Full) then
			return nil
		end
		return G:Full(name)
	end
	V.Norm = Norm

	local function Fold(s)
		local G = ns.Guild
		return ((G and G.Fold) or string.lower)(s)
	end

	local function MyCid()
		local E = ns.Export
		return E and E.Id and E:Id() or nil
	end

	-- (1.15.3, his words of November 23, 13 h 44: « on ne peut pas s'envoyer ses propres cadeaux, meme a ses reroll, faut
	-- faire attention à ça. Sinon c'est trop facile. ») The mark of my Battle.net on a gift of mine: the start of the SHA-256
	-- of my BattleTag with its gid (another gid, another mark: it tells nothing of me to anyone, never the same twice). Its
	-- friend makes theirs the same way: a gift that bears their own mark comes from their own Battle.net, a character of
	-- another account of theirs played at the same time, and they refuse it (V:Receive). Nil when Battle.net does not say
	-- who I am.
	local function SelfMark(gid)
		local sha = ns.Mandatory and ns.Mandatory.Sha256
		if type(gid) ~= "string" or not (sha and BNGetInfo) then
			return nil
		end
		local ok, _, tag = pcall(BNGetInfo)
		if not (ok and type(tag) == "string" and not (issecretvalue and issecretvalue(tag)) and string.find(tag, "#", 1, true)) then
			return nil
		end
		return string.sub(sha("curator-veil-self:" .. string.lower(tag) .. ":" .. gid), 1, 16)
	end
	V.SelfMark = SelfMark

	local function Msg(op, rest)
		local G = ns.Guild
		return KIND .. ":" .. ((G and G.VERSION) or "1") .. ":" .. op .. (rest and (" " .. rest) or "")
	end

	local function Join(list, sep)
		return (type(list) == "table" and CuratorOctoFull.Length(list) > 0) and table.concat(list, sep) or "-"
	end

	-- (whispered: the line of the game « no player of that name » hidden, as for the trades: Trade.lua, NotFound)
	local function Whispered(to)
		local T = ns.Trade
		if T and T.whispered and to then
			T.whispered[to] = GetTime and GetTime() or 0
		end
	end

	-- A message to a player by the wire (Wire.lua): kept until it is there.
	local function Wired(to, text)
		local W = ns.Wire
		if not (W and to) then
			return false
		end
		Whispered(to)
		return W:Send(to, text, V.SHIP_TTL) ~= nil
	end

	-- The same message still waiting on the wire.
	local function Waiting(to, text)
		local W = ns.Wire
		return W and to and W:Waiting(to, text) ~= nil or false
	end

	-- A message to a player, unless the same one waits for them already.
	local function Once(to, text)
		if to and not Waiting(to, text) then
			return Wired(to, text)
		end
		return false
	end

	-- (when it was sealed, in letters and digits: the end of its gid)
	local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
	local function Tag(t)
		t = Int(t)
		local s = ""
		repeat
			local d = CuratorOctoFull.Mod(t , 36)
			s = string.sub(B36, d + 1, d + 1) .. s
			t = floor(t / 36)
		until t == 0
		return s
	end

	-- The gid of a gift of mine (nil: no code of the collection yet).
	local function Gid(n, g)
		local cid = MyCid()
		return (cid and type(g) == "table") and (cid .. "." .. Int(n) .. "." .. Tag(g.t)) or nil
	end
	V.Gid = Gid

	-- A gid read: its collection, its number, its tag (nil: not one).
	local function ReadGid(gid)
		if type(gid) ~= "string" or CuratorOctoFull.Length(gid) > 64 then
			return nil
		end
		local cid, num, tag = CuratorOctoFull.Match(gid, "^(%x+)%.(%d+)%.(%w+)$")
		if not cid or CuratorOctoFull.Length(num) > 9 or CuratorOctoFull.Length(tag) > 12 then
			return nil
		end
		return cid, tonumber(num), tag
	end
	V.ReadGid = ReadGid

	-- My gift of that gid: its record and its number; nil (and true: of my collection all the same, a gift my save does
	-- not hold, sealed in a game closed before its save) when none of mine.
	local function Mine(gid)
		local cid, n, tag = ReadGid(gid)
		if not cid or cid ~= MyCid() then
			return nil
		end
		local v = V:Db()
		local g = v and v.out[n]
		if type(g) ~= "table" or Tag(g.t) ~= tag then
			return nil, nil, true
		end
		return g, n
	end

	-- Its friend, as the game names players (Wire.lua: Norm): as the game said it once it answered (got: its small and
	-- capital letters), else as it was written.
	local function FriendOf(g)
		return Norm(g and (g.got or g.to))
	end

	-- (what the save loaded held of the gifts sent: their states then)
	ns.On("LOADED", function()
		local v = V:Db()
		V.loaded = {}
		for n, g in pairs(v and v.out or {}) do
			if type(g) == "table" then
				V.loaded[n] = g.st
			end
		end
	end)

	-- Whether a gift of mine is its friend's for good: the save loaded held it arrived (its go given then), or its friend
	-- said it has its go.
	function V:Committed(n, g)
		local was = self.loaded[Int(n)]
		return was == "n" or was == "d" or (type(g) == "table" and g.go == 1)
	end

	-- (1.15.3, his words of November 23, 13 h 44: « Sinon c'est trop facile ») What my gifts given for good held: those its
	-- friend has for good (its go said, or my save held it arrived: V:Committed), never one taken back or refused. The
	-- achievements of the gifts sent count them (Achievements.lua): a gift sealed then taken back, paid back whole, gives
	-- none. { sent, given (its rubies), letters, goods (of the Christmas Market), pallets, buffs, friends (how many
	-- different), full, legend, fx10, oneRuby (1 or 0) }; read again at most once a frame.
	function V:ForGood()
		local now = GetTime and GetTime() or 0
		if self.forGood and self.forGoodAt == now then
			return self.forGood
		end
		local t = { sent = 0, given = 0, letters = 0, goods = 0, pallets = 0, buffs = 0, friends = 0, full = 0, legend = 0, fx10 = 0,
			oneRuby = 0 }
		local v = self:Db()
		local who = {}
		for n, g in pairs(v and v.out or {}) do
			if type(g) == "table" and g.st ~= "b" and (g.go == 1 or self:Committed(n, g)) then
				t.sent = t.sent + 1
				t.given = t.given + Int(g.r)
				t.goods = t.goods + Int(g.gd)
				if g.l then
					t.letters = t.letters + 1
				end
				local packs = type(g.it) == "table" and g.it or {}
				for _, p in ipairs(packs) do
					if type(p) == "string" and CuratorOctoFull.Match(p, "^p%.") then
						t.pallets = t.pallets + 1
					elseif type(p) == "string" and CuratorOctoFull.Match(p, "^f%.") then
						t.buffs = t.buffs + 1
					end
				end
				local name = type(g.to) == "string" and string.lower(g.to) or nil
				if name and not who[name] then
					who[name] = true
					t.friends = t.friends + 1
				end
				if CuratorOctoFull.Length(packs) + (Int(g.r) > 0 and 1 or 0) >= self.MAX_ITEMS then
					t.full = 1
				end
				if g.w == self.LEGEND then
					t.legend = 1
				end
				if CuratorOctoFull.Length((type(g.fx) == "table" and g.fx or {})) >= self.MAX_FX then
					t.fx10 = 1
				end
				if CuratorOctoFull.Length(packs) == 0 and Int(g.r) == 1 then
					t.oneRuby = 1
				end
			end
		end
		self.forGood, self.forGoodAt = t, now
		return t
	end

	-- Whether a gift of mine can be taken back: not its friend's for good yet (its friend lets it go, if it came).
	function V:CanTakeBack(n)
		local v = self:Db()
		local g = v and v.out[Int(n)]
		if type(g) ~= "table" then
			return false
		end
		return (g.st == "s" or g.st == "q" or g.st == "n" or g.st == "d") and not self:Committed(n, g)
	end

	-- A gift on its way: its message on the wire (once: the same one waiting is not written again). True when it is in
	-- line.
	function V:Ship(n, g)
		local gid, to = Gid(n, g), FriendOf(g)
		if not (gid and to) then
			return false
		end
		if Waiting(to, Msg("G", gid .. " ")) then
			return true
		end
		local db = ns.db
		local flags = ((db and db.test) and 1 or 0) + ((db and db.edited) and 2 or 0)
		-- (1.15.3: the mark of my Battle.net last, SelfMark; "-" when Battle.net does not say who I am)
		local text = Msg("G", table.concat({ gid, V.Esc(g.to), g.w or self.WRAP0, Join(g.fx, ","), Join(g.au, ","),
			tostring(Int(g.r)), Join(g.it, "+"), tostring(Int(g.t)), V.Esc(g.l), tostring(flags), SelfMark(gid) or "-" }, " "))
		return Wired(to, text)
	end

	-- Its go, to its friend (a gift of mine its friend's for good).
	local function Go(n, g)
		local gid = Gid(n, g)
		if gid then
			Once(FriendOf(g), Msg("D", gid))
		end
	end

	-- (13 h 44, his words: never a gift to one of my own characters) A gift of mine back, whole, its friend found to be one
	-- of my own characters (its message dropped from the wire; said in red).
	local function SelfBack(n, g)
		local to, gid = FriendOf(g), Gid(n, g)
		if not V:Back(n) then
			return false
		end
		if to and gid and ns.Wire then
			ns.Wire:Drop(to, Msg("G", gid .. " "))
		end
		g.why = "s"
		ns.Print("|cffff6060" .. string.format(ns.L["Winter Veil: %s is one of your own characters: a gift goes only to a friend. It came back to you, paid back."], V.Show(g.to) or "?") .. "|r")
		return true
	end

	-- At each login (then every five minutes): the gifts not on the wire yet leave; the go of those its friend's for
	-- good, said; those arrived but not said saved, asked of again. Under my tree, those without their go said saved
	-- again (their sender gives it once its save holds them arrived). (1.15.3) One sealed for a character of this account
	-- Curator did not know yet (V:Mine: known once it came into the game), on its way still: back, whole.
	function V:Pump(login)
		local v = self:Db()
		if not v or self.test or (ns.db and ns.db.test) then
			return
		end
		local now = Now()
		for n, g in pairs(v.out) do
			if type(g) == "table" and type(n) == "number" and (g.st == "s" or g.st == "q") and self:Mine(g.to) and self:CanTakeBack(n) then
				SelfBack(n, g)
			end
			if type(g) == "table" and type(n) == "number" then
				if g.st == "s" then
					if self:Ship(n, g) then
						g.st, g.q = "q", now
						Changed("shipped")
					end
				elseif login and (g.st == "n" or g.st == "d") and g.go ~= 1 and self:Committed(n, g) then
					Go(n, g)
				end
				if (g.st == "n" or (g.st == "q" and g.ak)) and now - Int(g.at or g.ak or g.q) >= self.ASK_AFTER
					and (login or not g.asked or now - Int(g.asked) >= 3600) then
					local gid = Gid(n, g)
					if gid and Once(FriendOf(g), Msg("Q", gid)) then
						g.asked = now
					end
				end
			end
		end
		if login then
			for key, g in pairs(v.inbox) do
				local gid, from
				if type(key) == "string" then
					gid, from = CuratorOctoFull.Match(key, "^([^@]+)@(.+)$")
				end
				if gid and ReadGid(gid) and type(g) == "table" and g.p == 1 and g.ok ~= 1 and not g.o and not self.freshIn[key] then
					Once(from, Msg("R", gid .. " s"))
				end
			end
		end
	end

	-- What came of a gift of mine, as its friend says it.
	function V:Heard(sender, gid, state)
		local g, n, orphan = Mine(gid)
		if not g then
			-- (a gift my save does not hold, under its tree: sealed in a game closed before its save; let go)
			if orphan and (state == "n" or state == "s") then
				Once(sender, Msg("X", gid))
			end
			return false
		end
		local to = FriendOf(g)
		if not (to and sender and Fold(to) == Fold(sender)) then
			return false
		end
		-- (its friend as the game names him, from now on)
		if g.got ~= sender then
			g.got, to = sender, sender
		end
		local now = Now()
		if g.st == "b" then
			-- (taken back, or refused: its friend told again to let it go; one its friend has for good: noted)
			if state == "n" or state == "s" then
				Once(to, Msg("X", gid))
			elseif state == "k" or state == "o" then
				g.dup = now
			end
			return true
		end
		if state == "n" or state == "s" or state == "k" or state == "o" then
			if state == "n" then
				if g.st == "s" or g.st == "q" then
					g.st, g.at = "n", now
				end
			else
				g.st, g.at = "d", g.at or now
				if state == "k" or state == "o" then
					g.go, g.rec = 1, nil
				end
			end
			if (state == "n" or state == "s") and self:Committed(n, g) then
				Go(n, g)
			end
			Changed("arrived")
			ns.Fire("CHANGED")
		elseif state == "m" then
			-- (not under its tree: its friend's game closed before its save; it goes again)
			if g.st == "q" or g.st == "n" or g.st == "d" then
				g.st, g.ak, g.at = "q", nil, nil
				if not self:Ship(n, g) then
					g.st = "s"
				end
				Changed("again")
			end
		elseif type(state) == "string" and string.sub(state, 1, 1) == "x" then
			if not self:Committed(n, g) then
				g.why = string.sub(state, 2, 2)
				-- (1.15.3, 13 h 44: refused as one of my own characters, xs: said so)
				local line = g.why == "s" and "Winter Veil: %s is one of your own characters: a gift goes only to a friend. It came back to you, paid back."
					or "Winter Veil: %s could not take your gift; it came back to you."
				if self:Back(n) then
					ns.Print("|cffff6060" .. string.format(ns.L[line], V.Show(g.to) or "?") .. "|r")
				end
			end
		end
		return true
	end

	-- Where a gift is under my tree (key: "<gid>@<sender>"): "o" opened, "k" mine for good, "n" under my tree (not in my
	-- save yet), "s" under my tree and in my save, "m" not here.
	local function Where(key)
		local v = V:Db()
		local g = v and v.inbox[key]
		if type(g) ~= "table" then
			return "m"
		end
		if g.o then
			return "o"
		end
		if g.ok == 1 then
			return "k"
		end
		return V.freshIn[key] and "n" or "s"
	end

	-- A gift come in the game (a: gid, to, wrapping, effects, auras, rubies, packs, sealed, letter, flags): under my
	-- tree, or why not. What to answer its sender ("n", "s", "k", "o", "x<why>"), nil: nothing (not readable at all).
	function V:Receive(sender, a)
		local gid = a[1]
		local cid, _, tag = ReadGid(gid)
		if not (cid and CuratorOctoFull.Length(cid) == 16 and sender) then
			return nil
		end
		local function Dec(x, hi)
			local d = tonumber(x)
			return (d and d == floor(d) and d >= 0 and d <= hi) and d or 0
		end
		local t = Dec(a[8], 4e9)
		if Tag(t) ~= tag then
			return nil
		end
		local key = gid .. "@" .. sender
		local v = self:Db(true)
		if not v then
			return nil
		end
		if v.inbox[key] then
			return Where(key)
		end
		local db = ns.db
		if db.edited then
			return "xe"
		end
		if db.test and not self.test then
			return "xt"
		end
		if (tonumber(a[10]) or 0) ~= 0 then
			return "xf"
		end
		-- (1.15.3, his words of November 23, 13 h 44: never a gift of one's own) From this very collection (a character of
		-- this account), or bearing the mark of my own Battle.net (a character of another account of mine, played at the
		-- same time: SelfMark): refused, back to its sender, paid back.
		if cid == MyCid() or (a[11] and a[11] ~= "-" and a[11] == SelfMark(gid)) then
			return "xs"
		end
		local to = self.Unesc(a[2] or "")
		if not (to and self:Mine(to)) then
			return "xm"
		end
		local List = self.List
		local letter = (a[9] and a[9] ~= "-") and self.Unesc(a[9]) or nil
		local g = self:Arrive(key, sender, to, a[3], List(a[4], ","), List(a[5], ","), Dec(a[6], 1e9), self.Packs(List(a[7], "+")), t, letter)
		if not g then
			return "xr"
		end
		g.p = 1
		self.freshIn[key] = true
		ns.Print(string.format(ns.L["Winter Veil: a gift from %s came under your tree!"], V.Show(sender) or sender))
		ns.Fire("CHANGED")
		return "n"
	end

	-- Asked where a gift is (Where).
	function V:Where(sender, gid)
		return Where(gid .. "@" .. tostring(sender))
	end

	-- Taken back by its sender (or no gift of its save any more): away from my tree, unless mine for good. What to answer
	-- ("c" let go; else where it is: "k", "o").
	function V:LetGo(sender, gid)
		local key = gid .. "@" .. tostring(sender)
		local v = self:Db()
		local g = v and v.inbox[key]
		if type(g) ~= "table" then
			return "c"
		end
		if g.o or g.ok == 1 then
			return Where(key)
		end
		v.inbox[key] = nil
		self.freshIn[key] = nil
		ns.Print(string.format(ns.L["Winter Veil: %s took their gift back."], V.Show(sender) or sender))
		Changed("letgo")
		ns.Fire("CHANGED")
		return "c"
	end

	-- Its go, from its sender: mine for good, it opens from December 25. What to answer ("k", "o"; "m" not here).
	function V:TakeGo(sender, gid)
		local key = gid .. "@" .. tostring(sender)
		local v = self:Db()
		local g = v and v.inbox[key]
		if type(g) ~= "table" then
			return "m"
		end
		if g.ok ~= 1 then
			g.ok = 1
			Changed("go")
			ns.Fire("CHANGED")
		end
		return Where(key)
	end

	-- Taken back by its sender, as long as it is not its friend's for good: back in the collection, whole; its friend
	-- told to let it go if it came. False and why ("gift", "arrived").
	function V:TakeBack(n)
		local v = self:Db()
		n = Int(n)
		local g = v and v.out[n]
		if not g then
			return false, "gift"
		end
		if not self:CanTakeBack(n) then
			return false, "arrived"
		end
		local to, gid = FriendOf(g), Gid(n, g)
		if not self:Back(n) then
			return false, "gift"
		end
		if to and gid then
			local W = ns.Wire
			if W then
				W:Drop(to, Msg("G", gid .. " "))
			end
			Once(to, Msg("X", gid))
		end
		g.why = "k"
		ns.Print(string.format(ns.L["Winter Veil: your gift for %s came back to you."], V.Show(g.to) or "?"))
		return true
	end

	-- Whether a friend is online with Curator and its gifts (a whisper, answered by its Curator): true (answered in the
	-- last minute), false (asked, no answer), nil (not asked yet). Asked again at most every twenty seconds.
	function V:Online(name, ask)
		local to = Norm(self.Friend(name or ""))
		if not to then
			return nil
		end
		local now = GetTime and GetTime() or 0
		local k = self.known[Fold(to)]
		if k and now - k <= self.KNOWN_FOR then
			return true
		end
		local p = self.pinged[Fold(to)]
		if ask and (not p or now - p >= 20) and ns.Guild and ns.Guild.Send then
			self.pinged[Fold(to)] = now
			Whispered(to)
			ns.Guild:Send(Msg("H"), "WHISPER", to)
			p = now
		end
		if p and now - p < 4 then
			return nil, true
		end
		if p then
			return false
		end
		return nil
	end

	-- The messages of the gifts (Comm.lua: G:OnMessage, read once each by the wire).
	local function Words(body)
		local out = {}
		for w in CuratorOctoFull.Gmatch(body, "%S+") do
			out[CuratorOctoFull.Length(out) + 1] = w
		end
		return out
	end

	ns.Guild:Handle(KIND, function(body, channel, sender)
		if type(body) ~= "string" or type(sender) ~= "string" or CuratorOctoFull.Length(body) > 12000 then
			return
		end
		local w = Words(body)
		local op = CuratorOctoFull.Remove(w, 1)
		if op == "H" then
			-- (a whisper: answered by a whisper, once in five seconds; never by a Curator stopped)
			local now = GetTime and GetTime() or 0
			if (V.answered[sender] or -99) + V.ANSWER_EVERY <= now and not (ns.db and ns.db.edited) then
				V.answered[sender] = now
				Whispered(sender)
				ns.Guild:Send(Msg("I", tostring(ns.version or "1")), "WHISPER", sender)
			end
		elseif op == "I" then
			V.known[Fold(sender)] = GetTime and GetTime() or 0
			Changed("known")
		elseif V.test and (op == "G" or op == "Q" or op == "X" or op == "D") then
			-- (the test of the author, on a copy of his collection: nothing of the game kept in it; its sender asks again
			-- later, V:Pump, and it comes to the collection itself)
			return
		elseif op == "G" then
			local state = V:Receive(sender, w)
			if state then
				Wired(sender, Msg("R", w[1] .. " " .. state))
			end
		elseif op == "R" and w[1] and w[2] then
			V:Heard(sender, w[1], w[2])
		elseif op == "Q" and ReadGid(w[1]) then
			Wired(sender, Msg("R", w[1] .. " " .. V:Where(sender, w[1])))
		elseif op == "X" and ReadGid(w[1]) then
			Wired(sender, Msg("R", w[1] .. " " .. V:LetGo(sender, w[1])))
		elseif op == "D" and ReadGid(w[1]) then
			Wired(sender, Msg("R", w[1] .. " " .. V:TakeGo(sender, w[1])))
		end
	end)

	-- The wire says its friend has the message of a gift (read: its answer follows); a message given up after a
	-- month: a gift still on its way goes again.
	if ns.Wire then
		ns.Wire:OnAck(KIND, function(to, text)
			local gid = type(text) == "string" and CuratorOctoFull.Match(text, "^%u:%d+:G (%S+) ")
			local g = gid and Mine(gid)
			if g and g.st == "q" then
				g.ak = Now()
			end
		end)
		ns.Wire:OnLost(KIND, function(to, text)
			local gid = type(text) == "string" and CuratorOctoFull.Match(text, "^%u:%d+:G (%S+) ")
			local g, n = Mine(gid or "")
			if g and g.st == "q" and not g.ak then
				V:Ship(n, g)
			end
		end)
	end

	-- At each login (the wire ready, the guild and Battle.net known), then now and then.
	do
		local f = CreateFrame("Frame")
		f:RegisterEvent("PLAYER_LOGIN")
		CuratorOctoFull.SetScript(f, "OnEvent", function()
			ns.Delay(12, function()
				V:Pump(true)
			end, V)
			if CuratorOctoFull.Timer and CuratorOctoFull.Timer.NewTicker then
				V.ticker = CuratorOctoFull.Timer.NewTicker(300, function()
					V:Pump(false)
				end)
			end
		end)
	end

	-------------------------------------------------------------------------------
	-- Its counters for the quests: the creatures of the snows (Dun Morogh, the Alterac Mountains, Winterspring)
	-------------------------------------------------------------------------------
	V.SNOWS = { dunmorogh = true, alterac = true, winterspring = true }
	ns.On("ACTIVITY", function(kind, n, s)
		if kind == "kill" and type(s) == "table" and V.SNOWS[s.key] and ns.Quests then
			ns.Quests:Add("veilKill", n or 1)
		end
	end)

	-- (its cases opened, a card frosted whole among them)
	ns.On("CASE_OPENED", function(case, rec)
		if case ~= V.CASE then
			return
		end
		local v = V:Db(true)
		if not v then
			return
		end
		St(v, "cases")
		-- (1.15.3: as it stood before this card, for Second Chance: CASE_REDRAWN)
		V.frostBefore = type(rec) == "table" and { i = rec.i, was = v.st.frost100 } or nil
		if type(rec) == "table" and (tonumber(rec.fz) or 0) >= 100 then
			v.st.frost100 = true
		end
		Changed("case")
	end)
	-- (1.15.3, Second Chance: a card of a case drawn again, Cases.lua: CS:Redraw) the card that went frosted whole no more,
	-- the new one in its place; the case opened counts once
	ns.On("CASE_REDRAWN", function(case, old, new)
		if case ~= V.CASE or type(old) ~= "table" or type(new) ~= "table" then
			return
		end
		local v = V:Db(true)
		if not v then
			return
		end
		local before = V.frostBefore
		if before and before.i == old.i then
			v.st.frost100 = before.was
			V.frostBefore = { i = new.i, was = before.was }
		end
		if (tonumber(new.fz) or 0) >= 100 then
			v.st.frost100 = true
		end
		Changed("case")
	end)

	-------------------------------------------------------------------------------
	-- The test (/curator test voile): the Winter Veil on a copy of the collection, five million rubies in it, the
	-- website played here (a gift sealed comes under its own tree a moment later), December 25 when it says so
	-------------------------------------------------------------------------------
	function V:TestBegin()
		local AD = ns.Admin
		if self.test then
			return true
		end
		if not (AD and AD.Lend and ns.db and ns.Reroll and ns.Reroll.Copy) then
			return false
		end
		if AD.Lent and AD:Lent() then
			return false, "busy"
		end
		local copy = ns.Reroll.Copy(ns.db)
		copy.test = true
		copy.rubies = (tonumber(copy.rubies) or 0) + 5000000
		if not AD:Lend(copy) then
			return false
		end
		self.test = { christmas = false }
		self.filled = nil
		if ns.Quests and ns.Quests.Check then
			ns.Quests:Check(true)
		end
		Changed("test")
		return true
	end

	function V:TestEnd()
		if not self.test then
			return false
		end
		local AD = ns.Admin
		self.test = nil
		self.filled = nil
		if AD and AD.Restore then
			AD:Restore()
		end
		if ns.Quests and ns.Quests.Check then
			ns.Quests:Check(true)
		end
		Changed("test")
		return true
	end

	function V:TestChristmas(on)
		if not self.test then
			return false
		end
		self.test.christmas = on and true or false
		Changed("christmas")
		return true
	end

	-- (the website played here: a gift sealed comes under its own tree, from itself)
	function V:TestDeliver(n)
		local v = self:Db()
		local g = v and v.out[n]
		if not g then
			return
		end
		local function Go()
			if not self.test then
				return
			end
			local me = Me()
			self:Arrive("t" .. n, me or "?", g.to, g.w, g.fx, g.au, g.r, g.it, g.t, g.l)
			self:Delivered(n, g.to)
		end
		if CuratorOctoFull.Timer and CuratorOctoFull.Timer.After then
			CuratorOctoFull.Timer.After(2, Go)
		else
			Go()
		end
	end

	-- (a gift of a friend made up: its wrapping, its effects, its aura and what it holds drawn at random)
	V.TEST_FRIENDS = { "Greatfather Winter", "Metzen", "Smokywood", "Jaina", "Kalecgos" }
	-- (their letters, most of the time)
	V.TEST_LETTERS = {
		"A merry Winter Veil to you! May your albums fill up and your boosters shine. See you soon in Azeroth.",
		"Ho ho ho! I hear you have been very good this year. Here is a little something for your collection.\n\nGreatfather Winter",
		"I kept this one for you for weeks. Open it by the fire, with a mug of hot chocolate. Merry Winter Veil!",
		"Dear friend,\n\nThank you for every dungeon we ran together this year.\nNot a minute before December 25!\n\nYour friend in the snows",
	}
	function V:TestGift(n)
		if not self.test then
			return nil
		end
		local function Pick(list)
			return list[math.random(CuratorOctoFull.Length(list))]
		end
		local made = {}
		for _ = 1, max(1, Int(n)) do
			local wraps = {}
			for _, kind in ipairs(self.WRAP_KINDS) do
				for _, it in ipairs(self.CATS[kind]) do
					wraps[CuratorOctoFull.Length(wraps) + 1] = it.id
				end
			end
			local fx, au, seen = {}, {}, {}
			for _ = 1, math.random(1, self.MAX_FX) do
				local id = Pick(self.CATS.fx).id
				if not seen[id] then
					seen[id] = true
					fx[CuratorOctoFull.Length(fx) + 1] = id
				end
			end
			for _ = 1, math.random(0, self.MAX_AURA) do
				local id = Pick(self.CATS.aura).id
				if not seen[id] then
					seen[id] = true
					au[CuratorOctoFull.Length(au) + 1] = id
				end
			end
			-- (what it holds: boosters of an album, a card the collection has)
			local packs = {}
			local MK = ns.Market
			local s = ns.Series and ns.Series[math.random(CuratorOctoFull.Length(ns.Series))]
			if s and MK then
				packs[CuratorOctoFull.Length(packs) + 1] = MK.Pack({ k = "b", series = s.key })
			end
			local all = ns.Copies and ns.Copies:All() or {}
			if CuratorOctoFull.Length(all) > 0 and MK then
				local x = all[math.random(CuratorOctoFull.Length(all))]
				local it = MK:CardItem(x.card.key, x.rec)
				if it then
					packs[CuratorOctoFull.Length(packs) + 1] = MK.Pack(it)
				end
			end
			local me = Me()
			self.testN = (self.testN or 0) + 1
			local letter = (math.random() < 0.8) and ns.L[Pick(self.TEST_LETTERS)] or nil
			local g = self:Arrive("f" .. self.testN .. "_" .. math.random(1000, 9999), ns.L[Pick(self.TEST_FRIENDS)], me or "?", Pick(wraps), fx, au,
				math.random(0, 3) * 2500, packs, Now() - 3600, letter)
			made[CuratorOctoFull.Length(made) + 1] = g
		end
		return made
	end
end

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 18, 22 h 12: « Pour la caisse d'arme : prix : 1750 rubis, créer un onglet, avec des
-- quêtes, haut fait, etc », « avec les quêtes via l'onglet « découverte de la caisse d'arme classic » », « avec les haut
-- fait l'onglet « découverte de la caisse d'arme classic » »; at 22 h 54: « Non tout dans la 1.15.1 ») The discovery of the
-- Weapon Case Classic: the tab of the discoveries of the album while it lasts (UI/DiscoveryPage.lua: the page of the
-- Paladin Collection, in its armoury). Its quests (Quests.lua: armsDaily, armsWeekly) give a case of the Weapon Case
-- Classic each, half of them of the weapons, half those of every day; its achievements (Achievements.lua) a case of it
-- each. What makes the quests of the weapons count, here:
-- * the humanoids defeated that give experience (Rewards.lua: KILLED), those who carry the weapons;
-- * the weapons looted (CHAT_MSG_LOOT: the line of the game for what the player loots, as the client writes it in its
--   language; a weapon by the class of its item, its quality by the game or by the color of its link);
-- * the points gained in the skills of the weapons (SKILL_LINES_CHANGED: those skills by their number, the defense apart),
--   by a character of the account who has some to gain (c.arms: its skills, c.armsRoom: what they can still gain);
-- * the bosses of the dungeons, the dungeons completed (Rewards.lua: ACTIVITY), from level 15;
-- * the cases found, opened, appraised (above: the quests of the cases, every discovery's).
-- (his words of November 18, 23 h 59: « Non la caisse d'armes commence directement ! »; his choice of the same night: its
-- discovery until January 2, as the Winter Veil ends) From this version on, until January 2.
-- The test of the author (/curator test armes): the discovery on a copy of the collection, five million rubies in it;
-- again, back to the true one.
-------------------------------------------------------------------------------
do
	local W = { test = nil }
	ns.ArmsDiscovery = W
	W.KEY, W.CASE = "arms", "arms1"
	-- when it lasts: from this version on (the Weapon Case Classic the case of the month, Cases.lua: CS.ERAS) to January 2,
	-- 2027, 5:00 in Paris, as the Winter Veil ends (V.WINDOWS)
	W.WINDOWS = { { 0, 1798862400 } }
	-- the skills of the weapons, by their number: swords, axes, bows, guns, maces, two-handed swords, staves, two-handed
	-- maces, unarmed, two-handed axes, daggers, thrown, crossbows, wands, polearms, fist weapons (the defense apart)
	W.SKILLS = { [43] = true, [44] = true, [45] = true, [46] = true, [54] = true, [55] = true, [136] = true, [160] = true,
		[162] = true, [172] = true, [173] = true, [176] = true, [226] = true, [228] = true, [229] = true, [473] = true }
	-- the class of the weapons among the items of the game (Enum.ItemClass.Weapon), the quality of an uncommon one
	W.WEAPON, W.GOOD = 2, 2
	-- (the quality of a link by its color, when the game says nothing of it)
	W.COLORS = { ["9d9d9d"] = 0, ["ffffff"] = 1, ["1eff00"] = 2, ["0070dd"] = 3, ["a335ee"] = 4, ["ff8000"] = 5, ["e6cc80"] = 6 }

	local floor, max = math.floor, math.max
	local function Now()
		if W.test and W.test.now then
			return max(W.test.now, W.WINDOWS[1][1])
		end
		return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
	end
	W.Now = Now

	function W:Window(now)
		now = now or Now()
		for _, w in ipairs(self.WINDOWS) do
			if now >= w[1] and now < w[2] then
				return w
			end
		end
		return nil
	end

	function W:On(now)
		if self.test then
			return true
		end
		return self:Window(now) ~= nil
	end

	-- Begun: its first window come (before, nothing of it is seen: its tab, its quests, its achievements).
	function W:Begun(now)
		if self.test then
			return true
		end
		local first = self.WINDOWS[1]
		return first ~= nil and (now or Now()) >= first[1]
	end

	-- Over for good: past its last window.
	function W:Over(now)
		if self.test then
			return false
		end
		now = now or Now()
		for _, w in ipairs(self.WINDOWS) do
			if now < w[2] then
				return false
			end
		end
		return true
	end

	-- How long it still lasts (0: over), how long until it begins (0: it has).
	function W:Left(now)
		now = now or Now()
		local w = self:Window(now)
		return w and max(0, w[2] - now) or 0
	end

	function W:UntilStart(now)
		if self:Begun(now) then
			return 0
		end
		return max(0, self.WINDOWS[1][1] - (now or Now()))
	end

	local function Add(kind, n)
		if ns.Quests then
			ns.Quests:Add(kind, n or 1)
		end
	end

	-- A character of the account who can still gain points in the skills of its weapons (none seen yet: one can).
	function W:CanSkill()
		local any = false
		local top = (ns.Quests and ns.Quests.MaxLevel) and ns.Quests:MaxLevel() or 60
		for _, c in pairs((ns.db and ns.db.chars) or {}) do
			if type(c) == "table" and type(c.armsRoom) == "number" then
				any = true
				-- (its room now, or more of it with its next levels)
				if c.armsRoom > 0 or (tonumber(c.level) or top) < top then
					return true
				end
			end
		end
		return not any
	end

	-- The skills of the weapons of this character read (at the login, each time they change): the points gained since
	-- they were read last; the first time, only what they are.
	function W:ScanSkills()
		local S = C_SkillInfo
		local R = ns.Rewards
		if not (ns.db and R and R.Char and S and S.GetNumSkillLines and S.GetSkillLineInfo) then
			return 0
		end
		local lines = tonumber(S.GetNumSkillLines()) or 0
		if lines <= 0 then
			return 0 -- not known yet
		end
		local c = R:Char()
		local first = type(c.arms) ~= "table"
		if first then
			c.arms = {}
		end
		local gained, room, seen = 0, 0, false
		for i = 1, lines do
			local info = S.GetSkillLineInfo(i)
			local id = type(info) == "table" and info.skillID
			if type(id) == "number" and not (issecretvalue and issecretvalue(id)) and self.SKILLS[id] and not info.isHeader then
				local rank, top = info.rank, info.maxRank
				if type(rank) == "number" and not (issecretvalue and (issecretvalue(rank) or issecretvalue(top))) then
					seen = true
					local before = tonumber(c.arms[id])
					if before and rank > before then
						gained = gained + floor(rank - before)
					end
					c.arms[id] = rank
					if type(top) == "number" and top > rank then
						room = room + floor(top - rank)
					end
				end
			end
		end
		-- (the room kept once the skills of its weapons were seen: their header folded, none of them is)
		if seen then
			c.armsRoom = room
		end
		if gained > 0 and not first then
			Add("armsSkill", gained)
			return gained
		end
		return 0
	end

	-- The lines of the game for what the player loots (one, or several of a kind), as patterns: the link of the item in it.
	local lootPats
	local function LootPatterns()
		if lootPats then
			return lootPats
		end
		lootPats = {}
		local fmts = { _G.LOOT_ITEM_SELF_MULTIPLE or "You receive loot: %sx%d.", _G.LOOT_ITEM_SELF or "You receive loot: %s." }
		for _, fmt in ipairs(fmts) do
			if type(fmt) == "string" then
				local p = string.gsub(fmt, "%%(%d)%$([sd])", "%%%2")
				p = string.gsub(p, "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
				p = string.gsub(p, "%%%%s", "(.+)")
				p = string.gsub(p, "%%%%d", "%%d+")
				lootPats[CuratorOctoFull.Length(lootPats) + 1] = "^" .. p .. "$"
			end
		end
		return lootPats
	end
	W.LootPatterns = function()
		lootPats = nil
		return LootPatterns()
	end

	-- The quality of an item (0 poor to 5 legendary): as the game knows it, else by the color of its link.
	local function Quality(link, id)
		local get = C_Item and C_Item.GetItemQualityByID
		if get then
			local ok, q = pcall(get, id or link)
			if ok and type(q) == "number" and not (issecretvalue and issecretvalue(q)) then
				return q
			end
		end
		local iq = CuratorOctoFull.Match(link, "|cnIQ(%d+):")
		if iq then
			return tonumber(iq)
		end
		local hex = CuratorOctoFull.Match(link, "|c%x%x(%x%x%x%x%x%x)")
		return hex and W.COLORS[string.lower(hex)] or nil
	end

	-- A line of the loot of the game: a weapon the player looted counts (once for the line, however many of it).
	function W:OnLoot(text, lineID)
		if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then
			return false
		end
		if type(lineID) == "number" and not (issecretvalue and issecretvalue(lineID)) then
			if lineID == self.lastLine then
				return false
			end
			self.lastLine = lineID
		end
		local link
		for _, p in ipairs(LootPatterns()) do
			local what = CuratorOctoFull.Match(text, p)
			if what then
				link = string.find(what, "|Hitem:", 1, true) and what or nil
				break
			end
		end
		if not link then
			return false
		end
		local id = tonumber(CuratorOctoFull.Match(link, "|Hitem:(%d+)"))
		local info = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
		if not (id and info) then
			return false
		end
		local ok, _, _, _, _, _, classID = pcall(info, id)
		if not ok or classID ~= self.WEAPON then
			return false
		end
		Add("armsLoot", 1)
		local q = Quality(link, id)
		if q and q >= self.GOOD then
			Add("armsLootGood", 1)
		end
		return true
	end

	-- (Rewards.lua) the humanoids defeated that give experience; the bosses of the dungeons, the dungeons completed
	ns.On("KILLED", function(card)
		if type(card) == "table" and card.type == 7 then
			Add("armsHumanoid", 1)
		end
	end)
	ns.On("ACTIVITY", function(kind, n)
		if kind == "dungeonBoss" then
			Add("armsBoss", n or 1)
		elseif kind == "dungeonDone" then
			Add("armsDungeon", n or 1)
		end
	end)

	local f = CreateFrame("Frame")
	W.frame = f
	f:RegisterEvent("PLAYER_LOGIN")
	CuratorOctoFull.SetScript(f, "OnEvent", function(_, event, ...)
		if event == "PLAYER_LOGIN" then
			for _, e in ipairs({ "SKILL_LINES_CHANGED", "CHAT_MSG_LOOT" }) do
				pcall(f.RegisterEvent, f, e)
			end
			W:ScanSkills()
		elseif event == "SKILL_LINES_CHANGED" then
			W:ScanSkills()
		elseif event == "CHAT_MSG_LOOT" then
			local text = unpack(arg, 1, arg.n)
			W:OnLoot(text, CuratorOctoFull.Select(11, unpack(arg, 1, arg.n)))
		end
	end)

	-- The test of the author: on a copy of the collection, five million rubies in it.
	function W:TestBegin()
		local AD = ns.Admin
		if self.test then
			return true
		end
		if ns.Veil and ns.Veil.test then
			return false, "busy"
		end
		if not (AD and AD.Lend and ns.db and ns.Reroll and ns.Reroll.Copy) then
			return false
		end
		if AD.Lent and AD:Lent() then
			return false, "busy"
		end
		local copy = ns.Reroll.Copy(ns.db)
		copy.test = true
		copy.rubies = (tonumber(copy.rubies) or 0) + 5000000
		if not AD:Lend(copy) then
			return false
		end
		self.test = {}
		self:Changed("test")
		return true
	end

	function W:TestEnd()
		if not self.test then
			return false
		end
		local AD = ns.Admin
		self.test = nil
		if AD and AD.Restore then
			AD:Restore()
		end
		self:Changed("test")
		return true
	end

	-- (its era of the cases, its boards of quests, its tab: made those of now)
	function W:Changed(what)
		if ns.Cases and ns.Cases.Refresh then
			pcall(ns.Cases.Refresh, ns.Cases)
		end
		if ns.Quests and ns.Quests.Check then
			ns.Quests:Check(true)
		end
		ns.Fire("ARMS_CHANGED", what)
		if ns.Achievements and ns.Achievements.Queue then
			ns.Achievements:Queue()
		end
	end
end
