-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-- Boosters are earned with the booster bars (1.2), filled by what the player does where an album
-- lives. The bar of the world: a creature that gives experience: 2 points; a step of the objective of
-- a quest in progress: 4; a quest turned in (once for each character): 20; a place discovered: 10; a
-- level gained: 40 (1.4.1: twice what they gave before); a quest of the day of the collector: 25
-- (Quests.lua). The dungeons and the raids fill a bar of their own (1.4.1: the same bar before): a
-- creature 0.2, an elite 0.5, a boss 10, its last boss 30 (a place too low for the player gives
-- nothing). ns.PACK_POINTS fill a bar: a booster of the album of the place where it fills (a zone: its
-- album, its capital included; a dungeon or a raid: the album chosen for it, its own by default, else
-- the album of any place the player has been to). Anywhere else (a quest of the collector claimed
-- where no album lives): a booster of a zone to choose. (1.15.1, his words of November 19, 20 h 57:
-- « Il faut aussi faire que: 45 donjon par semaines, 5 raid par semaine ») The dungeons give 45 boosters a
-- week at most, the raids 5, each kind its own count (the week of the server: until its weekly reset;
-- before: 5 a day for both); past it, the points of that kind of place no longer fill their bar.
-- Defeating a creature that has a card can also find that very card. What the player does
-- is told to the quests too (the event ACTIVITY: what, how many, the album of the place). (1.4) The
-- first time a character completes a dungeon or a raid, it also gets a booster of that place,
-- whatever the limit of the week.
local R = {}
ns.Rewards = R

ns.PACK_POINTS = 100
-- the points of the bar (ns.PACK_POINTS make a booster)
local POINTS = {
	kill = 2,          -- a creature that gives experience (1.4.1: twice the points of before, as the four below)
	objective = 4,     -- a step of the objective of a quest in progress
	quest = 20,        -- a quest turned in
	explore = 10,      -- a place discovered
	level = 40,        -- a level gained
	dungeonKill = 0.2, -- a creature of a dungeon or a raid (their bar: the one of the dungeons and the raids)
	elite = 0.5,       -- an elite of a dungeon or a raid
	boss = 10,         -- a boss of a dungeon or a raid
	final = 30,        -- its last boss
}
R.POINTS = POINTS
-- (1.15.1, his words of November 19, 20 h 57) the boosters a week of the bar of the dungeons and the raids, each kind
-- of place its own (before: 5 a day for both; the talent Dungeon Raider: more, Talents.lua: TL:WeekMax)
R.WEEK = { dungeon = 45, raid = 5 }
-- the professions: the primary ones (their category of skill lines), cooking, first aid and fishing
local PROFESSIONS = 11
local SECONDARY = { [129] = true, [185] = true, [356] = true }
-- the messages of a place discovered
local EXPLORED = { ERR_ZONE_EXPLORED = true, ERR_ZONE_EXPLORED_XP = true }
-- how long a kill waits for its experience line (and a line for its kill)
local PAIR_XP = 1.5
-- chance to find the card of the creature you defeat, by rarity (bosses: better odds)
local FIND = { 0.012, 0.008, 0.005, 0.003, 0.0015, 0.0005 }
local FIND_BOSS = { [3] = 0.03, [4] = 0.02, [5] = 0.008, [6] = 0.003 }
-- (1.15.0: read by the page of the statistics, Rates.lua)
R.FIND, R.FIND_BOSS = FIND, FIND_BOSS

local function Secret(v)
	return issecretvalue and issecretvalue(v)
end

-- (1.15.0) The first value a function of the game gives, nil should it fail or keep it secret.
local function Get1(fn, ...)
	local ok, v = pcall(fn, unpack(arg, 1, arg.n))
	if ok and not Secret(v) then
		return v
	end
	return nil
end

function R:Roll()
	return (self.random or math.random)()
end

-- The series by instance and by map: a zone's map, and the map of the capital that is part of
-- its album (Stormwind in Elwynn Forest...). The dungeons also learn whether most of their
-- creatures are elites. (1.14.0: built at the loading of the save, from the albums just checked: R:Warm, Guard.lua)
-- (1.15.2, his words of November 20, 21 h 50: « Steppes ardente, ca fonctionne pas! », the bar saying « aucun album ici »
-- there) And by the name of their zone, in every language the album has: a zone whose map the game numbers otherwise than
-- the album knows it still finds its album (R:ZoneSeries).
local byInstance, byMap, byName
local function NameKey(name)
	if type(name) ~= "string" or Secret(name) then
		return nil
	end
	name = string.gsub(string.gsub(string.lower(name), "^%s+", ""), "%s+$", "")
	return name ~= "" and name or nil
end
local function Index()
	if not byMap then
		byInstance, byMap, byName = {}, {}, {}
		for _, s in ipairs(ns.Series or {}) do
			if s.instance then
				byInstance[s.instance] = s
			end
			if s.map then
				byMap[s.map] = s
			end
			if s.kind == "zone" and not s.dungeon then
				local k = NameKey(s.name)
				if k and byName[k] == nil then
					byName[k] = s
				end
				for _, title in pairs(type(s.title) == "table" and s.title or {}) do
					k = NameKey(title)
					if k and byName[k] == nil then
						byName[k] = s
					end
				end
			end
			if s.city then
				byMap[s.city] = s
			end
			if s.dungeon and s.list then
				local elites = 0
				for _, card in ipairs(s.list) do
					if ns.ELITE and ns.ELITE[card.npc] then
						elites = elites + 1
					end
				end
				s.mostlyElite = elites * 2 >= CuratorOctoFull.Length(s.list)
			end
		end
	end
end

-- (1.14.0) The index built now (Guard.lua, at the loading of the save).
function R:Warm()
	Index()
end

-- The dungeon series of the instance you are in.
function R:InstanceSeries()
	if not (IsInInstance and GetInstanceInfo) then
		return nil
	end
	local ok, inside = pcall(IsInInstance)
	if not ok or not inside then
		return nil
	end
	local ok2, _, _, _, _, _, _, _, id = pcall(GetInstanceInfo)
	if not ok2 or type(id) ~= "number" or Secret(id) then
		return nil
	end
	Index()
	return byInstance[id]
end

-- (1.15.0, his word of November 12: « j'aimerai quand même que les gens peuvent gagner des boosters mais pas possible de
-- les ouvrir jusqu'à temps qu'on trouve une solution ») A dungeon or a raid of WoW Forever this version has no album of
-- (its creatures known nowhere Curator can read them: The Drowned City, Krol'dok Stronghold, Alcaz Prison, Blackmaw Hold
-- and Shaper's Terrace, at its launch): the player inside one: { id (its number), name (as the game names it), raid },
-- else nil. Its boosters are earned as in any dungeon, sealed (R:Seal): they open once a version of Curator has its album
-- (R:Unseal).
function R:NewInstance()
	if not (IsInInstance and GetInstanceInfo) then
		return nil
	end
	local ok, inside = pcall(IsInInstance)
	if not ok or not inside or Secret(inside) then
		return nil
	end
	local ok2, name, kind, _, _, _, _, _, id = pcall(GetInstanceInfo)
	if not ok2 or type(id) ~= "number" or Secret(id) or Secret(kind) or (kind ~= "party" and kind ~= "raid") then
		return nil
	end
	Index()
	if byInstance[id] then
		return nil
	end
	if type(name) ~= "string" or Secret(name) or name == "" then
		name = nil
	end
	return { id = id, name = name or ("#" .. id), raid = kind == "raid" or nil }
end

-- The series of the place you are in: the dungeon, else the zone (from sub-zones and buildings
-- up to the zone map, or the capital's). No series in other instances (battlegrounds, other dungeons).
function R:ZoneSeries()
	local inst = self:InstanceSeries()
	if inst then
		return inst
	end
	if IsInInstance then
		local ok, inside = pcall(IsInInstance)
		if ok and inside then
			return nil
		end
	end
	if not (C_Map and C_Map.GetBestMapForUnit) then
		return nil
	end
	local ok, map = pcall(C_Map.GetBestMapForUnit, "player")
	if not ok or Secret(map) then
		map = nil
	end
	Index()
	for _ = 1, 6 do
		if not map or map == 0 then
			break
		end
		if byMap[map] then
			return byMap[map]
		end
		local info = C_Map.GetMapInfo and C_Map.GetMapInfo(map)
		map = info and info.parentMapID
		if Secret(map) then
			map = nil
		end
	end
	-- (1.15.2) no album by its map: by the name of the zone, as the game says it
	for _, fn in ipairs({ GetRealZoneText, GetZoneText }) do
		if fn then
			local ok2, name = pcall(fn)
			local k = ok2 and NameKey(name) or nil
			if k and byName[k] then
				return byName[k]
			end
		end
	end
	return nil
end

-- The zone album you are in, outside the instances: where the world gives boosters.
function R:WorldSeries()
	local s = self:ZoneSeries()
	if s and not s.dungeon then
		return s
	end
end

-------------------------------------------------------------------------------
-- The places visited, and the album a dungeon gives its boosters to
-------------------------------------------------------------------------------
function R:Visited(s)
	return s ~= nil and ns.db ~= nil and ns.db.visited[s.key] == true
end

-- The place you are in is visited (by any of your characters: the collection is the account's).
function R:Visit()
	local s = ns.db and self:ZoneSeries() or nil
	if s and not ns.db.visited[s.key] then
		ns.db.visited[s.key] = true
		ns.Fire("VISITED", s)
	end
	if s ~= self.place then
		self.place = s
		ns.Fire("PLACE_CHANGED", s)
		if s and s.dungeon and self:TooLow(s) then
			ns.Print(string.format(L["%s: too low for your level, no boosters here."], ns.Collection:SeriesName(s)))
		elseif s and s.dungeon and not ns.db.farmHint then
			-- the first dungeon: where to choose the album its boosters go to
			ns.db.farmHint = true
			ns.Print(L["In a dungeon or a raid, you choose the album that gets your boosters: at the bottom of the album."])
		end
	end
	return s
end

-- The album that gets what is earned in a dungeon or a raid: the one chosen for it, when its place
-- was visited, else its own.
function R:FarmSeries(inst)
	inst = inst or self:InstanceSeries()
	if not inst then
		return nil
	end
	local key = ns.db and ns.db.farm[inst.key]
	local s = key and ns.SeriesByKey(key)
	if s and s ~= inst and self:Visited(s) then
		return s
	end
	return inst
end

function R:SetFarm(inst, s)
	if not (inst and s and ns.db) or (s ~= inst and not self:Visited(s)) then
		return false
	end
	ns.db.farm[inst.key] = (s ~= inst) and s.key or nil
	ns.Fire("FARM_CHANGED", inst, s)
	return true
end

-------------------------------------------------------------------------------
-- The bar and the boosters
-------------------------------------------------------------------------------
-- The day of the server: the time of its next daily reset (the same all day long).
function R:Today()
	local now = CuratorOctoFull.ServerTime()
	local D = C_DateAndTime
	if D and D.GetSecondsUntilDailyReset then
		local ok, left = pcall(D.GetSecondsUntilDailyReset)
		if ok and type(left) == "number" and not Secret(left) and left > 0 then
			return math.floor((now + left) / 600 + 0.5)
		end
	end
	return math.floor(now / 86400)
end

-- (1.15.1) The week of the server: the time of its next weekly reset (the same all week long), as the quests of the
-- week know it (Quests.lua: Q:Key); while the game does not tell it yet, the week kept if it has not ended, else that of
-- the clock.
function R:ThisWeek()
	local now = CuratorOctoFull.ServerTime()
	local Q = ns.Quests
	local key = Q and Q.Key and Q:Key("week")
	if key then
		return math.floor(key / 600 + 0.5)
	end
	local w = ns.db and type(ns.db.dweek) == "table" and tonumber(ns.db.dweek.w)
	if w and w * 600 > now then
		return w
	end
	return math.floor((math.floor(now / 604800) + 1) * 604800 / 600 + 0.5)
end

-- The kind of a place for its limit: "raid", else "dungeon" (ctx: what was defeated there and its place, as R:Fill
-- has it, or the kind itself; nil: the place where the player is).
function R:LimitKind(ctx)
	if ctx == "raid" or ctx == "dungeon" then
		return ctx
	end
	if type(ctx) == "table" then
		if ctx.raid then
			return "raid"
		end
		local s = ctx.s
		if type(s) == "table" and s.instance then
			return s.raid and "raid" or "dungeon"
		end
	end
	local place = self:InstanceSeries() or self:NewInstance()
	return (place and place.raid) and "raid" or "dungeon"
end

-- The boosters a kind of place ("dungeon", "raid") gives a week.
function R:WeekMax(kind)
	kind = kind == "raid" and "raid" or "dungeon"
	local base = self.WEEK[kind]
	return ns.Talents and ns.Talents.WeekMax and ns.Talents:WeekMax(kind, base) or base
end

-- The boosters a kind of place can still give this week, and the count of the week: db.dweek = { w (the week), dungeon,
-- raid (the boosters given), told = { [kind] = true } }, sealed with the save.
function R:WeekLeft(kind)
	kind = kind == "raid" and "raid" or "dungeon"
	if not ns.db then
		return self:WeekMax(kind), { dungeon = 0, raid = 0 }
	end
	local d = ns.db.dweek
	local week = self:ThisWeek()
	if type(d) ~= "table" or d.w ~= week then
		d = { w = week, dungeon = 0, raid = 0 }
		ns.db.dweek = d
	end
	d[kind] = math.max(0, math.floor(tonumber(d[kind]) or 0))
	return math.max(0, self:WeekMax(kind) - d[kind]), d
end

-- The boosters given this week by a kind of place.
function R:WeekCount(kind)
	kind = kind == "raid" and "raid" or "dungeon"
	local _, d = self:WeekLeft(kind)
	return d[kind]
end

-- The limit of the week of a kind of place reached: said once.
function R:Capped(s, kind)
	kind = kind == "raid" and "raid" or "dungeon"
	local _, d = self:WeekLeft(kind)
	if type(d.told) ~= "table" then
		d.told = {}
	end
	if not d.told[kind] then
		d.told[kind] = true
		ns.Fire("DUNGEON_LIMIT", s, kind)
	end
end

-- The points of a bar toward its next booster (0 to ns.PACK_POINTS): the bar of the world, or (kind
-- "dungeon") the one of the dungeons and the raids (1.4.1). (1.14.0: a reroll has bars of its own, Reroll.lua;
-- account: the bars of the account all the same)
function R:Bar(kind, account)
	if not account and ns.Reroll and ns.Reroll:IsReroll() then
		return ns.Reroll:Bar(kind)
	end
	local v = ns.db and (kind == "dungeon" and ns.db.dbar or ns.db.bar)
	return math.max(0, tonumber(v) or 0)
end

-- The bar of the place where the player is: "dungeon" in a dungeon or a raid, else "world". (1.15.0: a new one of WoW
-- Forever too, R:NewInstance.)
function R:Here()
	return (self:InstanceSeries() or self:NewInstance()) and "dungeon" or "world"
end

-- (1.1 and before had a gauge for each album: the bar is the gauge of them all)
function R:Progress()
	return self:Bar()
end

-- Where the booster of the bar goes when it fills here: the album of the place (in a dungeon or a
-- raid: the album chosen for it; inst: that place), nil where no album lives.
function R:Target()
	local inst = self:InstanceSeries()
	if inst then
		return self:FarmSeries(inst), inst
	end
	return self:WorldSeries()
end

-- Points on a bar; a full bar gives a booster to s (nil: a booster of a zone to choose). daily: the
-- points of a dungeon or a raid, on their own bar (past the limit of the week, it stays where it is; 1.15.1: daily, the
-- kind of place, "dungeon" or "raid", else as ctx says it).
-- (1.14.0) A reroll (Reroll.lua): a quarter of the points, on its own bars, its boosters in its chest; account:
-- points the account claims (the quests of the collector, the talents of the trades), as they are, on the bars of
-- the account. The boosters earned.
function R:Fill(s, points, reason, daily, account, ctx)
	points = tonumber(points) or 0
	if not ns.db or points <= 0 or (ns.Beta and ns.Beta:Over()) then
		return 0
	end
	-- (1.14.0: the album the points go to as it must be, else no point: Guard.lua)
	if ns.Guard and not ns.Guard:Allow(s) then
		return 0
	end
	local left = CuratorOctoFull.Huge
	-- (1.15.1: the limit of the week of the kind of place, a dungeon or a raid: R:WeekLeft)
	local limit = daily and self:LimitKind(daily ~= true and daily or ctx) or nil
	if limit then
		left = self:WeekLeft(limit)
		if left <= 0 then
			self:Capped(s, limit)
			return 0
		end
	end
	-- (in tenths of a point: the creatures of the dungeons give fractions of one)
	local kind = daily and "dungeon" or "world"
	-- (1.6.0: the talents that fill the bars more; 1.14.0, ctx: what was defeated, the album of the place)
	if ns.Talents then
		ctx = ctx or {}
		if ctx.s == nil then
			ctx.s = s
		end
		points = ns.Talents:BarPoints(points, reason, kind, ctx)
	end
	local RR = not account and ns.Reroll or nil
	local reroll = RR ~= nil and RR:IsReroll()
	local p
	if reroll then
		-- (its own bars keep hundredths of a point: a quarter of a creature of a dungeon is no tenth)
		points = RR:Points(points)
		p = RR:Bar(kind) + points
	else
		p = math.floor((self:Bar(kind, true) + points) * 10 + 0.5) / 10
	end
	local earned = 0
	while p >= ns.PACK_POINTS and earned < left do
		p = p - ns.PACK_POINTS
		earned = earned + 1
	end
	-- (the limit of the week reached on the way: the bar stays just short of full)
	if reroll then
		RR:SetBar(kind, math.min(p, ns.PACK_POINTS - 0.01))
	else
		ns.db[daily and "dbar" or "bar"] = math.min(math.floor(p * 10 + 0.5) / 10, ns.PACK_POINTS - 0.1)
	end
	if earned > 0 then
		self:Give(s, earned, reason, limit or daily, true, account)
		-- (1.6.0: the boosters of the world of the day, for the talent Beaten Track)
		if not daily and ns.Talents then
			ns.Talents:WorldBoosters(earned, s)
		end
	end
	ns.Fire("PROGRESS", s, points, reason, kind)
	return earned
end

-- Points earned in a place: nothing where no album lives. (1.14.0, ctx: for the talents, R:Fill.)
function R:Add(s, points, reason, daily, ctx)
	if not s then
		return 0
	end
	return self:Fill(s, points, reason, daily, nil, ctx)
end

-- Points earned anywhere (the quests of the collector): the booster of a full bar goes to the album
-- of the zone you are in, else it is a booster of a zone to choose (never a booster of a dungeon: those
-- come from the dungeons and their limit of the week).
-- (1.14.0: points the account claims, as they are on any character: Reroll.lua)
function R:AddAnywhere(points, reason)
	return self:Fill(self:WorldSeries(), points, reason, false, true)
end

-- (1.14.0) The boosters of a reroll (Reroll.lua). Those the account claims, or counted for the account already (the
-- loyalty card, the passport, a treat and the gift of Hallow's End, its quests, the bounties, the wanted poster, the
-- heads with a price): as they are. Those that come of boosters a reroll earned (its bar, the bonus of Hallow's End,
-- Beaten Track): whole, in its chest. Any other (what it earns by playing: the first clear, the pay, the front): a
-- quarter, in its chest.
local ACCOUNT = { inn = true, passport = true, treat = true, welcome = true, hallowQuest = true, bounty = true, wanted = true,
	head = true, chest = true }
local DERIVED = { hallow = true, trail = true }
R.ACCOUNT_REASONS, R.DERIVED_REASONS = ACCOUNT, DERIVED

-- (1.15.0) The character at the highest level of the game (60 when the game does not say it).
function R:AtMaxLevel()
	local level = UnitLevel and Get1(UnitLevel, "player")
	local max = (GetMaxPlayerLevel and Get1(GetMaxPlayerLevel)) or 60
	return type(level) == "number" and type(max) == "number" and level >= max
end

-- (1.15.0) The bar of the world gives a reward to choose when full (R:Give: the highest level, not a reroll and its chest).
function R:WorldRewards()
	return self:AtMaxLevel() and not (ns.Reroll and ns.Reroll:IsReroll())
end

-- (1.15.0, his word of November 13: « le nom "prochain booster" faut mettre "Prochaine récompense" quand le gars est
-- lvl 60 ») The words of a bar and how full it is (kind: "world", "dungeon"; nil: the bar of the place where the player
-- is): "Next reward" when the bar of the world gives a reward to choose, else "Next booster".
function R:NextWords(kind)
	kind = kind or self:Here()
	return (kind ~= "dungeon" and self:WorldRewards()) and L["Next reward: %d%%"] or L["Next booster: %d%%"]
end

-- Boosters given: to an album (nil: boosters of a zone to choose). bar: given by a full booster bar
-- (1.9.0: said with the sound of a quest done). account (1.14.0): the account's whatever the character.
-- (1.15.0, his word of November 13) The bar of the world full on a character of the highest level: a reward to choose
-- instead, three drawn as for a level and the booster of the album of the place the fourth (Level.lua: LV:AddBarChoice);
-- PACK_EARNED says it without its album, its seventh word true.
function R:Give(s, n, reason, daily, bar, account)
	if not ns.db or n <= 0 or (ns.Beta and ns.Beta:Over()) then
		return
	end
	-- (1.14.0: the album the boosters go to as it must be, else none: Guard.lua)
	if ns.Guard and not ns.Guard:Allow(s) then
		return
	end
	local RR = ns.Reroll
	local chest = not account and not ACCOUNT[reason] and RR ~= nil and RR:IsReroll()
	if chest and not bar and not DERIVED[reason] then
		n = RR:Quarter("give:" .. tostring(reason), n)
		if n <= 0 then
			return
		end
	end
	-- (1.15.1: daily, the boosters of the bar of the dungeons and the raids: counted in the limit of the week of the kind
	-- of place, "dungeon" or "raid", as said, else that of the place where the player is)
	local d, limit
	if daily then
		limit = self:LimitKind(daily ~= true and daily or nil)
		local left
		left, d = self:WeekLeft(limit)
		n = math.min(n, left)
		if n <= 0 then
			return self:Capped(s, limit)
		end
		d[limit] = d[limit] + n
	end
	local four
	if chest then
		RR:StashPacks(s, n)
	elseif s and bar and not daily and ns.Level and ns.Level.AddBarChoice and self:AtMaxLevel() and ns.Level:AddBarChoice(s, n) > 0 then
		four = true
	elseif s then
		ns.AddPacks(s, n)
	elseif ns.Level then
		ns.Level:AddChoice("zone", n)
	end
	ns.Fire("PACK_EARNED", (not four) and s or nil, n, reason, bar == true, chest or nil, four)
	if d and d[limit] >= self:WeekMax(limit) then
		self:Capped(s, limit)
	end
end

-------------------------------------------------------------------------------
-- (1.15.0, his word of November 12) The sealed boosters of the dungeons of WoW Forever this version has no album of
-- (R:NewInstance): earned as any booster of a dungeon (their bar, the limit of the week, the first clear), kept apart,
-- never opened here: db.sealedPacks = { ["i" .. its number] = { n (how many), name (the dungeon, as the game named
-- it), r (a raid) } }, sealed with the save. A version that has its album (its number, s.instance): its boosters
-- (R:Unseal). (1.15.1, the ticket of Amane) 1.15.0 kept them in db.sealed, the table of the seals of the Masters of
-- Warlocks (Seal.lua: the cards by their key), and R:Unseal, at each login, took away every key that was not one of a
-- dungeon: every seal of a card. Apart now; those of 1.15.0 move here once (Packs), the seals of the cards stay.
-------------------------------------------------------------------------------
local function Packs(make)
	local db = ns.db
	if not db then
		return nil
	end
	local old = db.sealed
	if type(old) == "table" then
		for key, x in pairs(old) do
			if type(key) == "string" and CuratorOctoFull.Match(key, "^i%d+$") then
				local all = type(db.sealedPacks) == "table" and db.sealedPacks or {}
				db.sealedPacks = all
				if type(x) == "table" then
					local y = all[key]
					if type(y) == "table" then
						y.n = math.max(0, math.floor(tonumber(y.n) or 0)) + math.max(0, math.floor(tonumber(x.n) or 0))
					else
						all[key] = x
					end
				end
				old[key] = nil
			end
		end
		if next(old) == nil then
			db.sealed = nil
		end
	end
	if make and type(db.sealedPacks) ~= "table" then
		db.sealedPacks = {}
	end
	return type(db.sealedPacks) == "table" and db.sealedPacks or nil
end
R.SealedPacks = Packs

-- The points of a new dungeon, on the bar of the dungeons and the raids as R:Fill puts them there (the talents of the
-- bars, a reroll its own bar): a full bar, a sealed booster of it. The sealed boosters earned.
function R:FillSealed(nd, points, reason, ctx)
	points = tonumber(points) or 0
	if not (ns.db and nd) or points <= 0 or (ns.Beta and ns.Beta:Over()) then
		return 0
	end
	if ns.Guard and not ns.Guard:Allow() then
		return 0
	end
	local limit = nd.raid and "raid" or "dungeon"
	local left = self:WeekLeft(limit)
	if left <= 0 then
		self:Capped(nil, limit)
		return 0
	end
	if ns.Talents then
		ctx = ctx or {}
		points = ns.Talents:BarPoints(points, reason, "dungeon", ctx)
	end
	local RR = ns.Reroll
	local reroll = RR ~= nil and RR:IsReroll()
	local p
	if reroll then
		points = RR:Points(points)
		p = RR:Bar("dungeon") + points
	else
		p = math.floor((self:Bar("dungeon", true) + points) * 10 + 0.5) / 10
	end
	local earned = 0
	while p >= ns.PACK_POINTS and earned < left do
		p = p - ns.PACK_POINTS
		earned = earned + 1
	end
	if reroll then
		RR:SetBar("dungeon", math.min(p, ns.PACK_POINTS - 0.01))
	else
		ns.db.dbar = math.min(math.floor(p * 10 + 0.5) / 10, ns.PACK_POINTS - 0.1)
	end
	if earned > 0 then
		earned = self:Seal(nd, earned, reason, true)
	end
	ns.Fire("PROGRESS", nil, points, reason, "dungeon")
	return earned
end

-- Sealed boosters given (daily: those of the bar, counted in the limit of the week of their kind of place): kept with
-- their dungeon, said (UI/Toast.lua: SEALED_EARNED), counted for the quests as boosters earned. How many.
function R:Seal(nd, n, reason, daily)
	n = math.floor(tonumber(n) or 0)
	if not (ns.db and nd and nd.id) or n <= 0 then
		return 0
	end
	local d
	local limit = nd.raid and "raid" or "dungeon"
	if daily then
		local left
		left, d = self:WeekLeft(limit)
		n = math.min(n, left)
		if n <= 0 then
			self:Capped(nil, limit)
			return 0
		end
		d[limit] = d[limit] + n
	end
	local all = Packs(true)
	local key = "i" .. math.floor(nd.id)
	local x = type(all[key]) == "table" and all[key] or { n = 0 }
	x.n = math.max(0, math.floor(tonumber(x.n) or 0)) + n
	x.name = nd.name or x.name
	x.r = nd.raid and true or nil
	all[key] = x
	if ns.Quests and ns.Quests.Add then
		ns.Quests:Add("earn", n)
	end
	ns.Fire("SEALED_EARNED", nd, n, reason)
	ns.Fire("CHANGED")
	if d and d[limit] >= self:WeekMax(limit) then
		self:Capped(nil, limit)
	end
	return n
end

-- The sealed boosters, each dungeon apart: { { key, id, name, n, raid } }, the most first.
function R:Sealed()
	local out = {}
	for key, x in pairs(Packs() or {}) do
		local id = tonumber(CuratorOctoFull.Match(tostring(key), "^i(%d+)$"))
		local n = type(x) == "table" and math.floor(tonumber(x.n) or 0) or 0
		if id and n > 0 then
			out[CuratorOctoFull.Length(out) + 1] = { key = key, id = id, name = type(x.name) == "string" and x.name or ("#" .. id), n = n, raid = x.r and true or nil }
		end
	end
	table.sort(out, function(a, b)
		if a.n ~= b.n then
			return a.n > b.n
		end
		return a.id < b.id
	end)
	return out
end

function R:SealedCount()
	local n = 0
	for _, x in ipairs(self:Sealed()) do
		n = n + x.n
	end
	return n
end

-- (at the login) The sealed boosters of a dungeon this version has the album of: its boosters now, said; its first
-- clears, those of its album. How many came.
function R:Unseal()
	local all = Packs()
	if type(all) ~= "table" then
		return 0
	end
	Index()
	local total = 0
	for key, x in pairs(all) do
		local id = tonumber(CuratorOctoFull.Match(tostring(key), "^i(%d+)$"))
		local s = id and byInstance[id]
		if s and type(x) == "table" then
			local n = math.max(0, math.floor(tonumber(x.n) or 0))
			local before = ns.Packs(s)
			if n > 0 then
				ns.AddPacks(s, n)
			end
			if ns.Packs(s) == before + n then
				all[key] = nil
				for _, c in pairs(type(ns.db.chars) == "table" and ns.db.chars or {}) do
					if type(c) == "table" and type(c.cleared) == "table" and c.cleared[key] then
						c.cleared[s.key] = c.cleared[s.key] or c.cleared[key]
						c.cleared[key] = nil
					end
				end
				if n > 0 then
					total = total + n
					ns.Print(string.format(L["Your sealed boosters of %s open now: %d."], ns.Collection:SeriesName(s), n))
				end
			end
		elseif not id then
			all[key] = nil
		end
	end
	if next(all) == nil then
		ns.db.sealedPacks = nil
	end
	return total
end

-- (Core.lua: the collection emptied) its sealed boosters go with its boosters, as they went with db.sealed before.
ns.On("COLLECTION_EMPTIED", function(db)
	if type(db) == "table" then
		db.sealedPacks = nil
	end
end)

-- A creature of a new dungeon defeated: as in any dungeon (R:OnKill), but only one that gives experience (its levels
-- known nowhere: one that gives none is too low), its points toward a sealed booster; its cases, the quests.
function R:OnNewKill(nd, xp, guid)
	if not xp then
		return 0
	end
	-- (1.15.1: at the level of the player, this visit; its diamonds when it is done, Diamonds.lua)
	self.newXP = { id = nd.id, t = GetTime() }
	local c = self:Classify(guid)
	local elite = c == "elite" or c == "rareelite" or c == "worldboss"
	local pts = elite and POINTS.elite or POINTS.dungeonKill
	if elite and ns.Talents then
		pts = ns.Talents:ElitePoints(pts, true)
	end
	local got = self:FillSealed(nd, pts, "kill", { elite = elite })
	ns.Fire("ACTIVITY", (nd.raid and "raid" or "dungeon") .. (elite and "Elite" or "Kill"), 1)
	ns.Fire("ACTIVITY", "kill", 1)
	return got
end

-- A boss of a new dungeon (the end of its encounter: its name, its number): its points, its last one more (the journal
-- of the game, R:FinalEncounter), the first clear of the character a sealed booster more; counted once.
function R:OnNewBoss(nd, name, encounter)
	local now = GetTime()
	self.bossDone = self.bossDone or {}
	local id = "i" .. nd.id .. ":" .. tostring(encounter or name or "?")
	if self.bossDone[id] and now - self.bossDone[id] < 120 then
		return
	end
	self.bossDone[id] = now
	local final = false
	if type(encounter) == "number" then
		local last = self:FinalEncounter()
		final = last ~= nil and last == encounter
	end
	local again = false
	if final then
		self.doneAt = self.doneAt or {}
		local key = "i" .. nd.id
		local at = self.doneAt[key]
		if at and now - at < self.DONE_AGAIN then
			again = true
		else
			self.doneAt[key] = now
		end
	end
	local pts = (final and not again) and POINTS.final or POINTS.boss
	if ns.Talents then
		pts = ns.Talents:BossPoints(pts)
	end
	self:FillSealed(nd, pts, (final and not again) and (nd.raid and "raid" or "dungeon") or "boss",
		{ boss = true, elite = true, raid = nd.raid })
	ns.Fire("ACTIVITY", nd.raid and "raidBoss" or "dungeonBoss", 1)
	if final and not again then
		ns.Fire("ACTIVITY", nd.raid and "raidDone" or "dungeonDone", 1)
		-- (the first time this character completes it: a sealed booster more, whatever the limit of the week)
		local c = self:Char()
		c.cleared = c.cleared or {}
		local key = "i" .. nd.id
		if not c.cleared[key] and not (ns.Beta and ns.Beta:Over()) then
			c.cleared[key] = CuratorOctoFull.ServerTime()
			self:Seal(nd, ns.Talents and ns.Talents:FirstClearBoosters() or 1, "first", false)
		end
	end
end

-- A card found on the creature it shows (holographic or shiny now and then, as in the boosters; in a
-- dungeon or a raid, titanforged or thunderforged). boss: the card of a boss, found on that boss. ctx
-- (1.6.0, for the talents): { elite, boss, rare (the game says so), prey (the Prey of the Day) }. (1.8.0)
-- The card of a rumor of an innkeeper: twice the chance, all day (Tavern.lua); (1.14.0) a lead, three times, and the
-- rest and the dish of the day (Lodging.lua).
function R:Find(card, chance, boss, ctx)
	if ns.Beta and ns.Beta:Over() then
		return
	end
	-- (1.14.0: the card and its album changed by another addon this session: nothing found, no chance of the talents
	-- spent, nothing counted; Guard.lua)
	if ns.Guard and not ns.Guard:Allow(card and card.series, card) then
		return false
	end
	-- (1.8.0: the card of a rumor of the tavern, twice as easy to find all day; 1.14.0: a lead, three times, for days;
	-- the rest and the dish of the day of the inns, Lodging.lua)
	if ns.Tavern then
		chance = ns.Tavern:FindChance(chance, card, ctx, boss)
	end
	local TL = ns.Talents
	if TL then
		chance = TL:FindChance(chance, card, ctx)
	end
	-- (1.14.0: a reroll, a quarter of the chance, the card in its chest; a card a summit gives, given)
	local RR = ns.Reroll
	local reroll = RR ~= nil and RR:IsReroll()
	local gift = ctx and ctx.gift
	if reroll and not gift then
		chance = RR:Points(chance)
	end
	-- (28 November, his words: « En vrai il faut rework ca pour que ça soit mieux quoi »: the creature of a lead of the tavern
	-- defeated fills its bar; full, its card is found for sure, Tavern.lua: T:Hunt)
	local sure = gift == nil and ns.Tavern ~= nil and ns.Tavern.Hunt ~= nil and ns.Tavern:Hunt(card, ctx, boss) or false
	local got = gift ~= nil or sure or self:Roll() < chance
	if TL then
		TL:Found(got, card, ctx)
	end
	if got then
		local C = ns.Collection
		local top, second = C.ODDS.holo, C.ODDS.shiny
		if C:Forged(card) then
			top, second = C.DUNGEON.titan, C.DUNGEON.thunder
		end
		if TL then
			top, second = TL:FoundFinish(top, second, ctx)
		end
		if TL and gift then
			TL:GiftTaken(gift, card)
		end
		-- (1.14.0, Blank Squares: a card already there gives way to another one of its album and rarity, missing)
		if TL and not gift and TL.Blank then
			card = TL:Blank(card)
		end
		local r = self:Roll()
		-- (1.15.1, his words of November 20: the thunderforged ones come no more, whatever adds to them)
		local finish = (r < top and "holo") or nil
		-- (1.12.0: a card of an album of an event: corrupted now and then, never forged)
		local corruption
		if card.series and card.series.event then
			finish, corruption = C:RollEventFinish()
		end
		-- (1.14.0, after its test, his word: a card a reroll finds counts for no achievement, Reroll.lua: RR:Counts)
		local st = ns.Stats()
		if RR == nil or RR:Counts() then
			st.found = st.found + 1
			if boss then
				st.bossFound = st.bossFound + 1
			end
			-- (1.5.0, a secret feat: the card of Hogger, found on Hogger)
			if ns.Achievements and card.key == ns.Achievements.HOGGER then
				st.hogger = true
			end
		end
		if reroll then
			local new = not ns.Collection:Owned(card) and not RR:Holds(card)
			RR:StashCard(card, finish, corruption, "f")
			ns.Fire("CARD_FOUND", card, finish, new, nil, true)
			if TL then
				TL:OnFound(card, ctx)
			end
			return true
		end
		local new, count = ns.Collection:Grant(card, finish, nil, corruption)
		-- (1.14.0: refused, the card changed by another addon: Guard.lua)
		if new == nil then
			return false
		end
		ns.Fire("CARD_FOUND", card, finish, new, count)
		if TL then
			TL:OnFound(card, ctx)
		end
		return true
	end
end

-- What this character did (quests, their objectives, professions) and its level: kept apart for each
-- character.
function R:Char()
	local me = (ns.Guild and ns.Guild:Me()) or "?"
	local chars = ns.db.chars
	local c = chars[me]
	if not c then
		c = { quests = {}, obj = {}, skills = {} }
		chars[me] = c
	end
	-- (bug 7) once for each name it has in a session: its records under its names of before, back in this one
	if self.mendedFor ~= me and me ~= "?" then
		if self:Mend(me, c) then
			self.mendedFor = me
		end
	end
	return c
end

-- (the patch list, bug 7: namesHANDL3#1371) 1.15.3 named the characters otherwise (Comm.lua, G:Me: First-Surname, its
-- first name alone at the login; First-Realm before) and left their records under the names of before, found no more:
-- the chest of a reroll, the quests of the character, as if emptied. A record of this character under another name,
-- known by its GUID (c.guid, Reroll.lua: RR:Bind), is put back into the one of its name now, what both hold together
-- (the boosters, cards, cases, experience and rubies of a chest added; the quests done of either; the steps and the
-- ranks seen, the higher). A record of another character under this name (c.guid another): left as it is. False: its
-- GUID not known yet.
local ADDED = { rbar = true, rdbar = true }

local function AddCounts(into, from)
	for k, n in pairs(from) do
		local v = (tonumber(into[k]) or 0) + (tonumber(n) or 0)
		into[k] = v ~= 0 and v or nil
	end
end

local function MendChest(into, from)
	for _, k in ipairs({ "packs", "choice", "cases" }) do
		if type(from[k]) == "table" then
			into[k] = type(into[k]) == "table" and into[k] or {}
			AddCounts(into[k], from[k])
		end
	end
	if type(from.cards) == "table" then
		into.cards = type(into.cards) == "table" and into.cards or {}
		for _, x in ipairs(from.cards) do
			into.cards[CuratorOctoFull.Length(into.cards) + 1] = x
		end
	end
	for _, k in ipairs({ "xp", "rubies" }) do
		local v = (tonumber(into[k]) or 0) + (tonumber(from[k]) or 0)
		into[k] = v ~= 0 and v or nil
	end
	if tonumber(from.t) and (not tonumber(into.t) or from.t < into.t) then
		into.t = from.t
	end
	for k, v in pairs(from) do
		if into[k] == nil then
			into[k] = v
		end
	end
end

local function MendInto(c, old)
	for k, v in pairs(old) do
		local cur = c[k]
		if cur == nil then
			c[k] = v
		elseif type(cur) == "table" and type(v) == "table" then
			if k == "quests" then
				for q, done in pairs(v) do
					if cur[q] == nil then
						cur[q] = done
					end
				end
			elseif k == "obj" then
				for q, seen in pairs(v) do
					local mine = cur[q]
					if type(mine) ~= "table" then
						cur[q] = seen
					elseif type(seen) == "table" then
						for i, n in pairs(seen) do
							if (tonumber(n) or 0) > (tonumber(mine[i]) or 0) then
								mine[i] = n
							end
						end
					end
				end
			elseif k == "skills" then
				for id, rank in pairs(v) do
					if (tonumber(rank) or 0) > (tonumber(cur[id]) or 0) then
						cur[id] = rank
					end
				end
			elseif k == "chest" then
				MendChest(cur, v)
			elseif k == "rq" then
				AddCounts(cur, v)
			end
		elseif ADDED[k] then
			c[k] = (tonumber(cur) or 0) + (tonumber(v) or 0)
		elseif k == "level" or k == "asked" then
			local a, b = tonumber(cur), tonumber(v)
			if a and b then
				c[k] = k == "level" and math.max(a, b) or math.min(a, b)
			end
		end
	end
end

function R:Mend(me, c)
	local chars = ns.db and ns.db.chars
	local ok, g = false, nil
	if UnitGUID then
		ok, g = pcall(UnitGUID, "player")
	end
	if not ok or type(g) ~= "string" or Secret(g) or g == "" or type(chars) ~= "table" then
		return false
	end
	if c.guid ~= nil and c.guid ~= g then
		return true
	end
	local moved = false
	for key, old in pairs(chars) do
		if key ~= me and type(old) == "table" and old ~= c and old.guid == g then
			MendInto(c, old)
			chars[key] = nil
			moved = true
		end
	end
	if moved then
		c.guid = g
	end
	return true
end

-- The level of this character, kept with what it did (the quests of the account follow its characters).
function R:KeepLevel(level)
	level = level or (UnitLevel and UnitLevel("player"))
	if type(level) == "number" and not Secret(level) and level > 0 then
		self:Char().level = level
	end
end

-------------------------------------------------------------------------------
-- Creatures
-------------------------------------------------------------------------------
local function NpcFromGUID(guid)
	if type(guid) ~= "string" or Secret(guid) then
		return nil
	end
	local ok, kind, id = pcall(function()
		local k, _, _, _, _, npc = strsplit("-", guid)
		return k, tonumber(npc)
	end)
	if ok and (kind == "Creature" or kind == "Vehicle") then
		return id
	end
end

-- The unit that shows a creature (its target, its nameplate...), if any.
local function UnitOf(guid)
	if type(guid) == "string" and not Secret(guid) and UnitTokenFromGUID then
		local ok, unit = pcall(UnitTokenFromGUID, guid)
		if ok and type(unit) == "string" and not Secret(unit) then
			return unit
		end
	end
end

-- Whether the player still gains experience (else the creatures that would give some count).
function R:GainsXP()
	if IsXPUserDisabled then
		local ok, off = pcall(IsXPUserDisabled)
		if ok and off == true then
			return false
		end
	end
	local max = GetMaxPlayerLevel and GetMaxPlayerLevel()
	local level = UnitLevel and UnitLevel("player")
	return not (type(max) == "number" and type(level) == "number" and level >= max)
end

-- The highest level of a creature that gives no experience to a player of a level ("grey").
local function GreyLevel(level)
	if level <= 5 then
		return 0
	elseif level <= 39 then
		return level - 5 - math.floor(level / 10)
	elseif level <= 59 then
		return level - 1 - math.floor(level / 5)
	end
	return level - 9
end
R.GreyLevel = GreyLevel

-- A creature that would give experience to the player: its level (from a unit that shows it, else
-- from its card) above the grey ones.
function R:WouldGiveXP(npc, guid)
	local level
	local unit = UnitOf(guid)
	if unit and UnitLevel then
		local ok, lv = pcall(UnitLevel, unit)
		if ok and type(lv) == "number" and not Secret(lv) then
			level = lv
		end
	end
	if not level then
		local card = npc and ns.Cards["c" .. npc]
		level = card and card.hi
	end
	if not level then
		return false
	end
	if level < 0 then
		return true -- a boss, "??"
	end
	return level > GreyLevel((UnitLevel and UnitLevel("player")) or 1)
end

-- (1.15.0, his word of November 12, the players: « finir un donjon ne comptait pas pour la quete ») A dungeon or a raid
-- whose creatures gave experience to the player this visit (R.xpIn: the newer clients bring a dungeon to the level of the
-- player, its levels in the albums say nothing then): never too low.
R.XP_KEEP = 7200
function R:SawXP(s)
	if s and s.dungeon then
		self.xpIn = { key = s.key, t = GetTime() }
	end
end

-- A dungeon or a raid too low for the player (its strongest creatures are grey): it gives nothing. (1.15.0: unless its
-- creatures gave experience this visit, R:SawXP.)
function R:TooLow(s)
	if not (s and s.dungeon and s.levels) then
		return false
	end
	local x = self.xpIn
	if x and x.key == s.key and GetTime() - x.t < self.XP_KEEP then
		return false
	end
	return s.levels[2] <= GreyLevel((UnitLevel and UnitLevel("player")) or 1)
end

-- (1.15.0, the players) The experience of the player, as it changes: in a dungeon, its creatures give some (R:SawXP).
function R:OnXPChanged()
	local xp = UnitXP and Get1(UnitXP, "player")
	local lv = UnitLevel and Get1(UnitLevel, "player")
	if type(xp) ~= "number" or type(lv) ~= "number" then
		return
	end
	local was, wasLv = self.xpNow, self.xpLv
	self.xpNow, self.xpLv = xp, lv
	if was and ((lv == wasLv and xp > was) or (wasLv and lv > wasLv)) then
		local s = self:InstanceSeries()
		if s then
			self:SawXP(s)
		end
	end
end

-- (1.15.0) The encounter that ends the dungeon the player is in, as the journal of the game orders its encounters (the
-- last one): its id, nil without the journal (each instance asked once).
function R:FinalEncounter()
	local CEJ = rawget(_G, "C_EncounterJournal")
	local byIndex = rawget(_G, "EJ_GetEncounterInfoByIndex")
	if not (CEJ and CEJ.GetInstanceForGameMap and byIndex and GetInstanceInfo) then
		return nil
	end
	local ok, _, _, _, _, _, _, _, id = pcall(GetInstanceInfo)
	if not ok or type(id) ~= "number" or Secret(id) then
		return nil
	end
	self.ejFinal = self.ejFinal or {}
	if self.ejFinal[id] == nil then
		local last = false
		local okJ, journal = pcall(CEJ.GetInstanceForGameMap, id)
		if okJ and type(journal) == "number" and not Secret(journal) then
			for i = 1, 40 do
				local okE, name, _, _, _, _, _, encounter = pcall(byIndex, i, journal)
				if not okE or not name then
					break
				end
				if type(encounter) == "number" and not Secret(encounter) then
					last = encounter
				end
			end
		end
		self.ejFinal[id] = last
	end
	return self.ejFinal[id] or nil
end

-- What the game says of a creature (a unit that shows it): "normal", "elite", "rare", "rareelite",
-- "worldboss"... (nil: not known).
function R:Classify(guid)
	local unit = UnitOf(guid)
	if unit and UnitClassification then
		local ok, c = pcall(UnitClassification, unit)
		if ok and type(c) == "string" and not Secret(c) then
			return c
		end
	end
end

-- (1.14.0) The level of a creature defeated: a unit that shows it, else its card (nil: not known; -1: a boss).
function R:LevelOf(npc, guid)
	local unit = UnitOf(guid)
	if unit and UnitLevel then
		local ok, lv = pcall(UnitLevel, unit)
		if ok and type(lv) == "number" and not Secret(lv) then
			return lv
		end
	end
	local card = npc and ns.Cards["c" .. npc]
	return card and card.hi or nil
end

-- An elite of a dungeon or a raid: the data of the albums, else what a unit that shows it tells,
-- else what most creatures of the place are.
function R:IsElite(npc, guid, s)
	local card = npc and ns.Cards["c" .. npc]
	if card and card.series.dungeon then
		return ns.ELITE[npc] == true
	end
	local c = self:Classify(guid)
	if c then
		return c == "elite" or c == "rareelite" or c == "worldboss"
	end
	Index()
	return s.mostlyElite == true
end

-- (1.6.0) What the talents need of a creature defeated (1.14.0: { elite, rare, guid, gift: the summit that gives its
-- card }).
function R:FindContext(card, guid, elite)
	local TL = ns.Talents
	if not (TL and TL:Spec()) then
		return nil
	end
	local c = self:Classify(guid)
	local rare
	if c then
		rare = c == "rare" or c == "rareelite"
	end
	if not rare and card and card.npc and ns.RARE and ns.RARE[card.npc] then
		rare = true
	end
	local ctx = { elite = elite, rare = rare, guid = guid }
	ctx.gift = card ~= nil and TL:GiftFor(card, ctx) or nil
	return ctx
end

-- A creature defeated. npc: its NPC id (nil when the client keeps it unnamed); xp: it gave
-- experience (or would have, at the highest level).
function R:OnKill(npc, xp, guid)
	local s = self:ZoneSeries()
	if not s then
		-- (1.15.0: a dungeon of WoW Forever this version has no album of: its boosters sealed)
		local nd = self:NewInstance()
		if nd then
			return self:OnNewKill(nd, xp, guid)
		end
		return
	end
	local card = npc and ns.Cards["c" .. npc]
	local own = card ~= nil and card.series == s
	if s.dungeon then
		-- (1.15.0: a creature of the place that gave experience: the place is not too low, whatever its levels)
		if xp then
			self:SawXP(s)
		end
		if own and s.bossSet[npc] then
			return self:OnBoss(s, card)
		end
		if self:TooLow(s) then
			return
		end
		local elite = self:IsElite(npc, guid, s)
		if own then
			self:Find(card, FIND[card.base or card.rarity], nil, self:FindContext(card, guid, elite))
		end
		-- (1.12.0: the card of the album of Hallow's End of this creature, now and then, while it lasts)
		if ns.Hallow then
			ns.Hallow:OnKill(npc)
		end
		local pts = elite and POINTS.elite or POINTS.dungeonKill
		if elite and ns.Talents then
			pts = ns.Talents:ElitePoints(pts, true)
		end
		local got = self:Fill(self:FarmSeries(s), pts, "kill", true, nil, { elite = elite, s = s })
		ns.Fire("ACTIVITY", (s.raid and "raid" or "dungeon") .. (elite and "Elite" or "Kill"), 1, s)
		-- (a creature of a place not too low gives experience: it counts as those of the world)
		ns.Fire("ACTIVITY", "kill", 1, s)
		-- (1.9.0: its kind, for the quests: the creatures of a type)
		ns.Fire("KILLED", card, elite, true)
		return got
	end
	-- in the world, a creature counts when it gives experience
	if not xp then
		return
	end
	-- (1.6.0: the elites of the world, for the talents; 1.14.0: of every tree)
	local TL = ns.Talents
	local elite = (TL and TL:Spec()) and self:IsElite(npc, guid, s) or false
	if own then
		self:Find(card, FIND[card.base or card.rarity], nil, self:FindContext(card, guid, elite))
	end
	-- (1.12.0: the card of the album of Hallow's End of this creature, now and then, while it lasts)
	if ns.Hallow then
		ns.Hallow:OnKill(npc)
	end
	self:Add(s, POINTS.kill, "kill", nil, { level = self:LevelOf(npc, guid), elite = elite })
	ns.Fire("ACTIVITY", "kill", 1, s)
	-- (1.9.0: its kind and whether it was an elite or a rare one, for the quests; 31 October, a rare apart: the quests count
	-- the rares only, no more the elites)
	local c = self:Classify(guid)
	local rare = (npc and ns.RARE and ns.RARE[npc]) or c == "rare" or c == "rareelite"
	ns.Fire("KILLED", card, elite or c == "elite" or c == "rareelite" or c == "rare" or c == "worldboss", false, rare and true or false)
	-- (1.10.0: a rare of the world, for the golden quests: the list of the rares, else what a unit showed)
	if rare then
		ns.Fire("RARE_KILLED", s, npc)
	end
end

-- A kill and its experience line come one after the other, in either order: each waits a moment
-- for the other. A kill without a line gave no experience; a line without a kill (a client
-- without the kill event, the kill of a pet) is a kill that gave some.
R.kills, R.lines = {}, {}

local function Same(a, b)
	return a == nil or b == nil or a == b
end

function R:OnKillEvent(npc, guid)
	self.killEvent = true
	if not self:GainsXP() then
		return self:OnKill(npc, self:WouldGiveXP(npc, guid), guid)
	end
	for i, l in ipairs(self.lines) do
		if Same(npc, l.npc) then
			CuratorOctoFull.Remove(self.lines, i)
			return self:OnKill(npc or l.npc, true, guid)
		end
	end
	local k = { npc = npc, guid = guid }
	CuratorOctoFull.Insert(self.kills, k)
	ns.Delay(PAIR_XP, function()
		for i, x in ipairs(R.kills) do
			if x == k then
				CuratorOctoFull.Remove(R.kills, i)
				return R:OnKill(k.npc, false, k.guid)
			end
		end
	end, R)
end

function R:OnXPLine(name)
	local s = self:ZoneSeries()
	-- (1.15.0: a dungeon of WoW Forever this version has no album of, its creatures known by no name: R:OnNewKill)
	if not s and not self:NewInstance() then
		return
	end
	local npc = s and self:NpcByName(s, name) or nil
	for i, k in ipairs(self.kills) do
		if Same(k.npc, npc) then
			CuratorOctoFull.Remove(self.kills, i)
			return self:OnKill(k.npc or npc, true, k.guid)
		end
	end
	if not self.killEvent then
		return self:OnKill(npc, true)
	end
	local l = { npc = npc }
	CuratorOctoFull.Insert(self.lines, l)
	ns.Delay(PAIR_XP, function()
		for i, x in ipairs(R.lines) do
			if x == l then
				CuratorOctoFull.Remove(R.lines, i)
				return R:OnKill(l.npc, true)
			end
		end
	end, R)
end

-- The boss cards of a dungeon by the name the game gives the encounter.
-- (1.15.2) Other names the game gives a boss in its encounters: Baron Rivendare, by his title of the later expansions.
R.ALIAS = { [10440] = { "Lord Aurius Rivendare", "Baron Vaillefendre", "Baron Totenschwur" } }
function R:BossByName(s, name)
	if type(name) ~= "string" or Secret(name) then
		return nil
	end
	local low = string.lower(name)
	for _, card in ipairs(s.list) do
		if s.bossSet[card.npc] then
			local here = ns.Collection:Name(card)
			local en = s.names.enUS[card.npc]
			if (here and string.lower(here) == low) or (en and string.lower(en) == low) then
				return card
			end
			for _, alias in ipairs(self.ALIAS[card.npc] or {}) do
				if string.lower(alias) == low then
					return card
				end
			end
		end
	end
end

-- (1.15.2, his words of November 20, 21 h 50, a player: « Je viens de faire full strat sans reset live et UD et ca n'a pas
-- compté ») Whether a boss ends its dungeon: its last boss (s.final), or the last one of one of its wings (s.finals: the
-- two sides of Stratholme, the four wings of the Scarlet Monastery, the three of Dire Maul, the lower and the upper
-- Blackrock Spire), each wing a dungeon completed.
function R.IsFinal(s, npc)
	if not (s and npc) then
		return false
	end
	if npc == s.final then
		return true
	end
	for _, f in ipairs(s.finals or {}) do
		if f == npc then
			return true
		end
	end
	return false
end

-- A boss defeated: its points (the last one: more). The end of its encounter and its kill both report
-- it: it counts once. An encounter whose name matches no boss card (a translation, a fight of several creatures)
-- is the boss card killed a few seconds before or after it.
local PAIR = 15
-- (1.15.0, the players: « finir un donjon ne comptait pas ») encounter: the id of the encounter of the game, its last one
-- by the journal of the game ending the dungeon (R:FinalEncounter) whatever its name; the end of a dungeon counted
-- once a visit (R.DONE_AGAIN), its encounter and the kill of its last boss both telling it.
R.DONE_AGAIN = 600
function R:OnBoss(s, card, name, fromEncounter, encounter)
	local now = GetTime()
	self.bossDone = self.bossDone or {}
	local id = card and card.key or name or "?"
	if self.bossDone[id] and now - self.bossDone[id] < 120 then
		return
	end
	self.bossDone[id] = now
	local count = true
	if card then
		if self.encounterAlone and now - self.encounterAlone < PAIR then
			-- that encounter was this boss: already counted
			self.encounterAlone = nil
			count = false
		elseif not fromEncounter then
			self.killAlone = now
		end
	else
		if self.killAlone and now - self.killAlone < PAIR then
			-- the boss killed just before: already counted
			self.killAlone = nil
			return
		end
		self.encounterAlone = now
	end
	local final = card ~= nil and R.IsFinal(s, card.npc)
	if not final and type(encounter) == "number" and not Secret(encounter) then
		local last = self:FinalEncounter()
		final = last ~= nil and last == encounter
	end
	-- (1.15.0: told already this visit; 1.15.2: each wing its own, the last boss of the dungeon and its encounter one)
	local again = false
	if final then
		self.doneAt = self.doneAt or {}
		local key = (card and card.npc ~= s.final) and (s.key .. ":" .. card.npc) or s.key
		local at = self.doneAt[key]
		if at and now - at < self.DONE_AGAIN then
			again = true
		else
			self.doneAt[key] = now
		end
	end
	if final and not again then
		-- the dungeon (or the raid) is done (1.14.0, after its test, his word: for the achievements, not by a reroll,
		-- Reroll.lua: RR:Counts; a quarter of the times counted before his word)
		local st = ns.Stats()
		if not ns.Reroll or ns.Reroll:Counts() then
			st.done[s.key] = (st.done[s.key] or 0) + 1
		end
	end
	-- a dungeon too low for the player: no points, no card
	local low = self:TooLow(s)
	if count then
		if not low then
			local pts = (final and not again) and POINTS.final or POINTS.boss
			-- (1.14.0: the talents of the bosses, Hunting Tally; the raids, Dragonslayer and Beat by their reason)
			if ns.Talents then
				pts = ns.Talents:BossPoints(pts)
			end
			self:Fill(self:FarmSeries(s), pts, (final and not again) and (s.raid and "raid" or "dungeon") or "boss", true, nil,
				{ boss = true, elite = true, raid = s.raid and true or nil, s = s })
			ns.Fire("ACTIVITY", s.raid and "raidBoss" or "dungeonBoss", 1, s)
			if final and not again then
				ns.Fire("ACTIVITY", s.raid and "raidDone" or "dungeonDone", 1, s)
			end
		end
		ns.Fire("BOSS_DEFEATED", s, card)
	elseif final and not low and not again then
		-- (the encounter of the last boss came first, without a name to know it: it counted as a boss;
		-- the place is done all the same, and the points of a last boss are made up)
		local pts = POINTS.final - POINTS.boss
		self:Fill(self:FarmSeries(s), pts, s.raid and "raid" or "dungeon", true, nil, { boss = true, elite = true, raid = s.raid and true or nil, s = s })
		ns.Fire("ACTIVITY", s.raid and "raidDone" or "dungeonDone", 1, s)
	end
	if card and not low then
		local ctx = (ns.Talents and ns.Talents:Spec()) and { boss = true, elite = true, raid = s.raid and true or nil } or nil
		local chance = FIND_BOSS[card.base or card.rarity] or FIND[card.base or card.rarity]
		local found = self:Find(card, chance, true, ctx)
		-- (1.14.0, Death Halloo: the last boss of a dungeon draws its card a second time)
		if not found and final and not s.raid and ns.Talents and ns.Talents:Has("halali") then
			self:Find(card, chance, true, ctx)
		end
		-- (1.12.0: its card of the album of Hallow's End, now and then, while it lasts)
		if ns.Hallow then
			ns.Hallow:OnKill(card.npc)
		end
	end
	if final and not low and not again then
		self:FirstClear(s)
		-- (1.14.0: the talents of the bosses defeated, Talents.lua)
		if ns.Talents and ns.Talents.BossDone then
			ns.Talents:BossDone(s, card, final)
		end
	elseif card and not low and s.raid and ns.Talents and ns.Talents.BossDone then
		ns.Talents:BossDone(s, card, false)
	end
end

-- (1.4) The first time this character completes a dungeon or a raid (its last boss defeated, the place
-- not too low for it): a booster of that place, besides what the bar gives, whatever the limit of the
-- day. True when it is given.
function R:FirstClear(s)
	if not (ns.db and s and s.dungeon) or (ns.Beta and ns.Beta:Over()) then
		return false
	end
	local c = self:Char()
	c.cleared = c.cleared or {}
	if c.cleared[s.key] then
		return false
	end
	-- (1.14.0: its album changed by another addon this session: the first clear waits for the next one; Guard.lua)
	if ns.Guard and not ns.Guard:Allow(s) then
		return false
	end
	c.cleared[s.key] = CuratorOctoFull.ServerTime()
	-- (1.6.0: two with the talent Trailblazer)
	self:Give(s, ns.Talents and ns.Talents:FirstClearBoosters() or 1, "first", false)
	return true
end

-- Without the kill event (some clients keep it from addons), the experience message names the
-- creature: "%s dies, you gain %d experience."
local xpPattern
-- (1.14.4, the German players: « die Quests funktionieren nicht », no card found on a creature, no point for it) The
-- line of the game as each language writes it: numbered in German ("%1$s stirbt, Ihr bekommt %2$d Erfahrung."), with the
-- grammar of the client in Korean (the word after the name, "%s|1이;가;") and in Russian (the plural of the points, after
-- the number), which the line itself resolves. Read up to the number (what follows it changes: a bonus of the group, a
-- plural); the word of the grammar after the name taken off it. Before, none of those three languages ever read the
-- line: a creature of the world counted for nothing there.
function R.XPPattern(fmt)
	fmt = string.gsub(fmt, "%%(%d)%$([sd])", "%%%2")
	local at = string.find(fmt, "%d", 1, true)
	if at then
		fmt = string.sub(fmt, 1, at + 1)
	end
	local words = {}
	fmt = string.gsub(fmt, "|[12]([^;]*);([^;]*);", function(a, b)
		words[CuratorOctoFull.Length(words) + 1] = a
		words[CuratorOctoFull.Length(words) + 1] = b
		return "\001"
	end)
	fmt = string.gsub(fmt, "|%d[^;]*;", "\001")
	fmt = string.gsub(fmt, "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
	fmt = string.gsub(string.gsub(string.gsub(fmt, "%%%%s", "(.+)"), "%%%%d", "%%d+"), "\001", ".-")
	return "^" .. fmt, words
end

-- (the patch list, bug 19, ticket #169: in a group, the Russian client writes the line otherwise, « ..., вы получаете
-- опыт: 118. (Группа: +20) », its word before the number: a creature killed in a group counted for nothing there) Every
-- form of the line the game has, alone, in a group, in a raid, rested, as the client of its language writes each: the
-- first that reads the line names its creature. Those that name none (no creature before the number) left out.
local XP_FORMS = {
	"COMBATLOG_XPGAIN_FIRSTPERSON", "COMBATLOG_XPGAIN_FIRSTPERSON_GROUP", "COMBATLOG_XPGAIN_FIRSTPERSON_RAID",
	"COMBATLOG_XPGAIN_EXHAUSTION1", "COMBATLOG_XPGAIN_EXHAUSTION1_GROUP", "COMBATLOG_XPGAIN_EXHAUSTION1_RAID",
	"COMBATLOG_XPGAIN_EXHAUSTION2", "COMBATLOG_XPGAIN_EXHAUSTION2_GROUP", "COMBATLOG_XPGAIN_EXHAUSTION2_RAID",
	"COMBATLOG_XPGAIN_EXHAUSTION4", "COMBATLOG_XPGAIN_EXHAUSTION4_GROUP", "COMBATLOG_XPGAIN_EXHAUSTION4_RAID",
	"COMBATLOG_XPGAIN_EXHAUSTION5", "COMBATLOG_XPGAIN_EXHAUSTION5_GROUP", "COMBATLOG_XPGAIN_EXHAUSTION5_RAID",
}

function R.XPForms(get)
	get = get or function(key)
		return _G[key]
	end
	local forms, seen = {}, {}
	local list = {}
	for _, key in ipairs(XP_FORMS) do
		local fmt = get(key)
		if type(fmt) == "string" and fmt ~= "" then
			list[CuratorOctoFull.Length(list) + 1] = fmt
		end
	end
	if CuratorOctoFull.Length(list) == 0 then
		list[1] = "%s dies, you gain %d experience."
	end
	for _, fmt in ipairs(list) do
		local pattern, words = R.XPPattern(fmt)
		if not seen[pattern] and string.find(pattern, "(.+)", 1, true) then
			seen[pattern] = true
			forms[CuratorOctoFull.Length(forms) + 1] = { pattern = pattern, words = words }
		end
	end
	return forms
end

function R.XPNameIn(forms, text)
	for _, form in ipairs(forms) do
		local name = CuratorOctoFull.Match(text, form.pattern)
		if name then
			for _, w in ipairs(form.words) do
				if w ~= "" and CuratorOctoFull.Length(name) > CuratorOctoFull.Length(w) and string.sub(name, -CuratorOctoFull.Length(w)) == w then
					return string.sub(name, 1, -CuratorOctoFull.Length(w) - 1)
				end
			end
			return name
		end
	end
	return nil
end

local function XPName(text)
	if type(text) ~= "string" or Secret(text) then
		return nil
	end
	xpPattern = xpPattern or R.XPForms()
	return R.XPNameIn(xpPattern, text)
end

function R:NpcByName(s, name)
	for _, card in ipairs(s.list) do
		if ns.Collection:Name(card) == name then
			return card.npc
		end
	end
end

-------------------------------------------------------------------------------
-- Quests, places, levels (in the world); the professions count for the quests of the collector only
-------------------------------------------------------------------------------
-- A quest turned in: once per quest for each character (a repeatable quest counts the first time).
function R:OnQuestTurnedIn(questID, xp, money)
	local c = self:Char()
	local first = false
	if type(questID) == "number" and not Secret(questID) then
		if c.quests[questID] then
			return
		end
		c.quests[questID] = true
		first = true
		-- the steps of a quest that cannot come back are forgotten (a repeatable one keeps them)
		local Q = C_QuestLog
		local ok, again = pcall(function()
			return Q and Q.IsRepeatableQuest and Q.IsRepeatableQuest(questID)
		end)
		if ok and again == false then
			c.obj[questID] = nil
		end
	end
	local ws = self:WorldSeries()
	self:Add(ws, ns.Talents and ns.Talents:QuestPoints(POINTS.quest, ws) or POINTS.quest, "quest")
	if first then
		ns.Fire("ACTIVITY", "quest", 1)
		-- (1.14.0, his word: its rubies, after the money it gives, once a quest and a character)
		self:TurnInRubies(questID, money)
	end
end

-- (1.14.0, his word) The rubies of a quest of the game turned in (Rubies.lua: RB:OfTurnIn, their guard of the week); a
-- reroll's: a quarter of them, in its chest (Reroll.lua). How many came to the collector.
function R:TurnInRubies(questID, money)
	local RB = ns.Rubies
	if not (RB and RB.OfTurnIn) then
		return 0
	end
	if Secret(money) then
		money = nil
	end
	local n = RB:OfTurnIn(money)
	local RR = ns.Reroll
	if RR and RR:IsReroll() then
		RR:StashRubies(RR:Quarter("rubies:turnin", n))
		return 0
	end
	return RB:Gain(n, "turnin", { quest = questID })
end

-- The objectives of the quests in progress: a step beyond the furthest one reached counts (a quest
-- seen for the first time, or taken again, only sets where it is).
function R:ScanObjectives()
	local Q = C_QuestLog
	if not (ns.db and Q and Q.GetNumQuestLogEntries and Q.GetInfo and Q.GetQuestObjectives) then
		return
	end
	local c = self:Char()
	local steps = 0
	local n = Q.GetNumQuestLogEntries() or 0
	for i = 1, n do
		local info = Q.GetInfo(i)
		local id = info and not info.isHeader and info.questID
		if type(id) == "number" and not Secret(id) then
			local objectives = Q.GetQuestObjectives(id)
			if type(objectives) == "table" then
				local seen = c.obj[id]
				local first = seen == nil
				seen = seen or {}
				for k, o in ipairs(objectives) do
					local got = type(o) == "table" and tonumber(o.numFulfilled) or 0
					local before = seen[k]
					if first or before == nil then
						seen[k] = math.max(got, before or 0)
					elseif got > before then
						seen[k] = got
						steps = steps + 1
					end
				end
				c.obj[id] = seen
			end
		end
	end
	if steps > 0 then
		self:Add(self:WorldSeries(), POINTS.objective * steps, "objective")
		ns.Fire("ACTIVITY", "objective", steps)
	end
	return steps
end

-- The professions: each point beyond the highest rank known counts for the quests of the collector
-- (not for the bar: 1.2). A profession learned again starts where it was; one seen for the first
-- time with points already only sets them.
function R:ScanSkills()
	local S = C_SkillInfo
	if not (ns.db and S and S.GetNumSkillLines and S.GetSkillLineInfo) then
		return
	end
	local lines = S.GetNumSkillLines() or 0
	if lines == 0 then
		return -- not known yet
	end
	local c = self:Char()
	local first = not c.skillsInit
	local gained = 0
	for i = 1, lines do
		local info = S.GetSkillLineInfo(i)
		if type(info) == "table" and not info.isHeader and (info.skillLineCategoryID == PROFESSIONS or SECONDARY[info.skillID]) then
			local id, rank = info.skillID, tonumber(info.rank) or 0
			local before = c.skills[id]
			if before == nil then
				c.skills[id] = rank
				if not first and rank <= 1 then
					gained = gained + rank -- a profession just learned
					-- (1.15.1: each profession, from where it was to where it is, for the talents of the Explorator)
					if rank > 0 then
						ns.Fire("PROFESSION_RANK", id, 0, rank)
					end
				end
			elseif rank > before then
				gained = gained + rank - before
				c.skills[id] = rank
				ns.Fire("PROFESSION_RANK", id, before, rank)
			end
		end
	end
	c.skillsInit = true
	if gained > 0 then
		ns.Fire("ACTIVITY", "profession", gained)
	end
	return gained
end

-- A message at the top of the screen: a place discovered.
function R:OnInfoMessage(kind)
	if Secret(kind) then
		return
	end
	local explored = (kind ~= nil) and (kind == _G.LE_GAME_ERR_ZONE_EXPLORED or kind == _G.LE_GAME_ERR_ZONE_EXPLORED_XP)
	if not explored and GetGameMessageInfo then
		local ok, name = pcall(GetGameMessageInfo, kind)
		explored = ok and EXPLORED[name] == true
	end
	if explored then
		self:Add(self:WorldSeries(), POINTS.explore, "explore")
		ns.Fire("ACTIVITY", "explore", 1)
		-- (1.6.0: the talent Explorer)
		if ns.Talents then
			ns.Talents:Explored(self:WorldSeries())
		end
	end
end

-------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------
local f = CreateFrame("Frame")
R.frame = f
f:RegisterEvent("PLAYER_LOGIN")

-- some things are read a moment after their event (the map, the quest log, the skills)
local function Soon(key, delay, fn)
	R.soon = R.soon or {}
	if R.soon[key] then
		return
	end
	R.soon[key] = true
	ns.Delay(delay, function()
		R.soon[key] = nil
		fn()
	end, R)
end

CuratorOctoFull.SetScript(f, "OnEvent", function(_, event, ...)
	if event == "PLAYER_LOGIN" then
		for _, e in ipairs({ "PARTY_KILL", "CHAT_MSG_COMBAT_XP_GAIN", "QUEST_TURNED_IN", "PLAYER_LEVEL_UP", "ENCOUNTER_END", "BOSS_KILL",
			"UI_INFO_MESSAGE", "QUEST_LOG_UPDATE", "SKILL_LINES_CHANGED", "ZONE_CHANGED_NEW_AREA", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS",
			"PLAYER_ENTERING_WORLD", "PLAYER_XP_UPDATE" }) do
			pcall(f.RegisterEvent, f, e)
		end
		R:Seed()
		R:KeepLevel()
		-- (1.15.0: the experience of now, the next one compared with it)
		R:OnXPChanged()
		Soon("visit", 1, function()
			R:Visit()
		end)
		Soon("skills", 2, function()
			R:ScanSkills()
		end)
		-- (1.15.0: the sealed boosters of a dungeon this version has the album of: its boosters now)
		Soon("unseal", 4, function()
			R:Unseal()
		end)
	elseif event == "PARTY_KILL" then
		local _, target = unpack(arg, 1, arg.n)
		R:OnKillEvent(NpcFromGUID(target), (type(target) == "string" and not Secret(target)) and target or nil)
	elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then
		local name = XPName(unpack(arg, 1, arg.n))
		if name then
			R:OnXPLine(name)
		end
	elseif event == "ENCOUNTER_END" or event == "BOSS_KILL" then
		local encounter, name, _, _, success = unpack(arg, 1, arg.n)
		if event == "ENCOUNTER_END" and (Secret(success) or success ~= 1) then
			return
		end
		local s = R:InstanceSeries()
		if s then
			-- (1.15.0: its id too, the last one ending the dungeon whatever its name)
			R:OnBoss(s, R:BossByName(s, name), (type(name) == "string" and not Secret(name)) and name or nil, true,
				(type(encounter) == "number" and not Secret(encounter)) and encounter or nil)
		elseif event == "ENCOUNTER_END" then
			-- (1.15.0: a dungeon of WoW Forever this version has no album of: its boosters sealed)
			local nd = R:NewInstance()
			if nd then
				R:OnNewBoss(nd, (type(name) == "string" and not Secret(name)) and name or nil,
					(type(encounter) == "number" and not Secret(encounter)) and encounter or nil)
			end
		end
	elseif event == "PLAYER_XP_UPDATE" then
		R:OnXPChanged()
	elseif event == "QUEST_TURNED_IN" then
		-- (1.14.0: the quest, its experience, its money)
		R:OnQuestTurnedIn(unpack(arg, 1, arg.n))
	elseif event == "QUEST_LOG_UPDATE" then
		Soon("objectives", 0.3, function()
			R:ScanObjectives()
		end)
	elseif event == "SKILL_LINES_CHANGED" then
		Soon("skills", 0.3, function()
			R:ScanSkills()
		end)
	elseif event == "UI_INFO_MESSAGE" then
		R:OnInfoMessage((unpack(arg, 1, arg.n)))
	elseif event == "PLAYER_LEVEL_UP" then
		R:KeepLevel((unpack(arg, 1, arg.n)))
		-- (1.14.0: the level known before its points: a reroll that reaches its level of the chest is no reroll)
		if ns.Reroll then
			ns.Reroll:OnLevel((unpack(arg, 1, arg.n)))
		end
		R:OctoLevelUp((unpack(arg, 1, arg.n)))
		ns.Fire("ACTIVITY", "level", 1)
	else
		-- a new place (zone, sub-zone, instance)
		Soon("visit", 0.5, function()
			R:Visit()
		end)
	end
end)

-- The places visited before they were kept (0.9 and before): the albums whose gauge moved (the gauges
-- of 1.1 and before) and the dungeons completed.
function R:Seed()
	local db = ns.db
	if not db or db.visitedInit then
		return
	end
	db.visitedInit = true
	for key, p in pairs(db.progress or {}) do
		if p > 0 and ns.SeriesByKey(key) then
			db.visited[key] = true
		end
	end
	for key in pairs((db.stats and db.stats.done) or {}) do
		if ns.SeriesByKey(key) then
			db.visited[key] = true
		end
	end
end
