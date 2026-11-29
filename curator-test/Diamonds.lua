-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 9 h 37: « gardons cette currency Diamant mais genre ça va être des trucs que tu
-- gagnes en donjon/raid et pvp uniquement ... Et genre l'achat de booster/display/caisse uniquement via des diamants »,
-- then his choices of 9 h 50, the cap of the week) The diamonds: a money of their own, won only in the dungeons, the
-- raids and the battlegrounds, that alone buys the displays of the reseller (Displays.lua) and the cases of the masters
-- of the rogues (Cases.lua: CS:BuyMaster).
-- * A dungeon finished at your level (its last boss; one too low gives nothing, Rewards.lua: R:TooLow): DM.DUNGEON,
--   DM.DUNGEON_WEEK of them a week at most;
-- * a raid finished (its last boss), once a raid and a week: DM.RAID_FORTY a raid of forty (the Molten Core, Blackwing
--   Lair, the Temple of Ahn'Qiraj, Naxxramas), DM.RAID the others (Zul'Gurub, the Ruins of Ahn'Qiraj, Onyxia's Lair);
-- * a battleground finished by a player who took part in it (an honorable kill, a killing blow or one of its objectives):
--   DM.BG_WIN won, DM.BG_LOSS lost, DM.BG_WEEK of them a week at most;
-- * the quests of Curator of the week and of the month of the dungeons and of PvP (Quests.lua: board.diamonds);
-- * DM.START once, with 1.15.1.
-- A reroll wins none by playing (Reroll.lua: RR:Counts). The week: that of the quests (Wednesday, 5:00 in Paris). What is
-- kept, under the seal of the save: db.diamonds (how many), db.diamond = { w = the week, dun = won by the dungeons this
-- week, bg = by the battlegrounds, raids = { [the key of a raid] = true, finished this week }, start = given, log = the
-- last comings and goings }; the counters of ns.Stats: diamondEarned, diamondSpent.
-------------------------------------------------------------------------------
local DM = {}
ns.Diamonds = DM
-- (18 h 33, his words: « retirons de la 1.15.1 les diamants, on va le faire pour une prochaine maj »: kept for a later
-- version, Core.lua: ns.DIAMONDS; off, none won nor spent)
DM.ON = ns.DIAMONDS == true

DM.ICON = ns.MEDIA .. "Diamond"
DM.DUNGEON = 1
DM.DUNGEON_WEEK = 14
DM.RAID = 5
DM.RAID_FORTY = 10
DM.FORTY = { moltencore = true, blackwing = true, ahnqiraj = true, naxxramas = true }
DM.BG_WIN, DM.BG_LOSS = 2, 1
DM.BG_WEEK = 20
DM.START = 5
DM.LOG_MAX = 30
-- (their light, their numbers: white and blue)
DM.COLOR = { 0.62, 0.86, 1 }

local function Int(v)
	return math.max(0, math.floor(tonumber(v) or 0))
end

-- Nothing to earn nor to spend: a beta past its day, an update missed, a collection suspended or banned.
local function Closed()
	return ns.Beta ~= nil and ns.Beta:Over()
end

local function Db()
	local db = ns.db
	if not db then
		return nil
	end
	if type(db.diamond) ~= "table" then
		db.diamond = {}
	end
	return db
end

local function Week()
	return ns.Quests and ns.Quests.ResetKey and ns.Quests:ResetKey("week") or nil
end

-- (what was won this week: kept for the week of the quests, made anew for the next one)
local function WeekState()
	local db = Db()
	if not db then
		return nil
	end
	local d = db.diamond
	local w = Week()
	if d.w ~= w then
		d.w, d.dun, d.bg, d.raids = w, 0, 0, {}
	end
	d.dun, d.bg = Int(d.dun), Int(d.bg)
	if type(d.raids) ~= "table" then
		d.raids = {}
	end
	return d
end

-- How many diamonds the collection has.
function DM:Balance()
	local db = ns.db
	return db and Int(db.diamonds) or 0
end

function DM:Has(n)
	return self:Balance() >= Int(n)
end

-- This week: the diamonds of the dungeons, of the battlegrounds, and the raids finished ({ key = true }).
function DM:Week()
	local d = WeekState()
	if not d then
		return 0, 0, {}
	end
	return d.dun, d.bg, d.raids
end

-- Diamonds earned (why: "dungeon", "raid", "bg", "quest", "auto", "start", "admin", "gift"). How many came (0: none).
function DM:Gain(n, why)
	n = Int(n)
	local db = Db()
	if not self.ON or not db or n <= 0 or Closed() then
		return 0
	end
	-- (the cards changed by another addon this session: nothing earned; Guard.lua)
	if ns.Guard and not ns.Guard:Allow() then
		return 0
	end
	db.diamonds = self:Balance() + n
	local st = ns.Stats()
	st.diamondEarned = (tonumber(st.diamondEarned) or 0) + n
	self:Log(n, why)
	ns.Fire("DIAMONDS_CHANGED", n, why)
	return n
end

-- Diamonds spent (why: "display", "mastercase"). False and why: "guard", "closed", "diamonds" (not enough of them).
function DM:Spend(n, why)
	if not self.ON then
		return false, "closed"
	end
	if (tonumber(n) or 0) > 0 and ns.Guard and not ns.Guard:AllowAll() then
		return false, "guard"
	end
	n = math.floor(tonumber(n) or 0)
	local db = Db()
	if not db or Closed() then
		return false, "closed"
	end
	if n < 0 or self:Balance() < n then
		return false, "diamonds"
	end
	if n == 0 then
		return true
	end
	db.diamonds = self:Balance() - n
	local st = ns.Stats()
	st.diamondSpent = (tonumber(st.diamondSpent) or 0) + n
	self:Log(-n, why)
	ns.Fire("DIAMONDS_CHANGED", -n, why)
	return true
end

-- The ledger: the last comings and goings, the latest last ({ t = when, n = how many: less than 0 spent, w = why }).
function DM:Log(n, why)
	local db = Db()
	if not db then
		return
	end
	local log = db.diamond.log
	if type(log) ~= "table" then
		log = {}
		db.diamond.log = log
	end
	log[CuratorOctoFull.Length(log) + 1] = { t = CuratorOctoFull.ServerTime(), n = n, w = type(why) == "string" and why or "?" }
	while CuratorOctoFull.Length(log) > self.LOG_MAX do
		CuratorOctoFull.Remove(log, 1)
	end
end

function DM:Ledger()
	local db = ns.db
	local log = db and type(db.diamond) == "table" and db.diamond.log
	return type(log) == "table" and log or {}
end

-- A price in diamonds after the talents (what: "display": Rebate, a talent of the Smuggler, Talents.lua: TL:RubyDiscount);
-- a price above 0 stays at 1 at least.
function DM:Price(base, what)
	base = Int(base)
	if base == 0 then
		return 0
	end
	local TL = ns.Talents
	local k = (TL and TL.RubyDiscount) and TL:RubyDiscount(what) or 0
	k = math.max(0, math.min(0.9, tonumber(k) or 0))
	return math.max(1, math.floor(base * (1 - k) + 0.5))
end

-------------------------------------------------------------------------------
-- Their words
-------------------------------------------------------------------------------
-- The diamond alone, for a text.
function DM.Icon(size)
	size = size or 14
	return string.format(("|T%s:%d:%d:0:0:64:64:2:62:2:62|t"), DM.ICON, size, size)
end

-- A count of diamonds with their diamond, for a text ("|T...|t 20").
function DM.Text(n, size)
	return DM.Icon(size) .. " " .. ns.Num(n)
end

-- "+2 diamonds" as a reward says it (icon: the diamond before it, of that size).
function DM.Plus(n, size, icon)
	n = Int(n)
	local s = n == 1 and L["+1 diamond"] or string.format(L["+%s diamonds"], ns.Num(n))
	return icon and (DM.Icon(size) .. " " .. s) or s
end

-- (a gain said in the chat, with the coins of the game: what it came from, what is left of the week)
local function Say(n, what, week, cap)
	ns.Play(ns.SND.coins)
	local s = string.format(("|cff9edbff%s|r"), string.format(L["Diamonds: +%s (%s)."], ns.Num(n), what))
	if week then
		s = s .. " " .. string.format(week, cap.got, cap.max)
	end
	ns.Print(s)
end

-------------------------------------------------------------------------------
-- What they come from
-------------------------------------------------------------------------------
-- (what this character does by playing counts: never a reroll, Reroll.lua: RR:Counts)
local function Counts()
	return not (ns.Reroll and ns.Reroll.Counts and not ns.Reroll:Counts())
end

local function Name(s)
	if type(s) ~= "table" then
		return nil
	end
	local C = ns.Collection
	local ok, n = pcall(function()
		return (C and C.SeriesName and C:SeriesName(s)) or s.name
	end)
	return ok and type(n) == "string" and n ~= "?" and n or nil
end

-- (1.15.0, Rewards.lua: R:OnNewKill) A dungeon or a raid of WoW Forever this version has no album of: at the level of the
-- player when its creatures gave him experience this visit (Rewards.lua: R.newXP, R.XP_KEEP), as the albums say it
-- (R:TooLow). nd: where he is (R:NewInstance), or nil.
local function NewAtLevel(nd)
	local R = ns.Rewards
	local x = R and R.newXP
	return nd ~= nil and x ~= nil and x.id == nd.id and GetTime() - x.t < (R.XP_KEEP or 7200)
end

local function NewHere()
	local R = ns.Rewards
	local ok, nd = pcall(function()
		return R and R.NewInstance and R:NewInstance()
	end)
	return ok and type(nd) == "table" and nd or nil
end

-- A dungeon finished (its last boss, at the level of the player: Rewards.lua; s: its album, nil for a dungeon of WoW
-- Forever this version has none of). The diamonds it gave (0: none).
function DM:OnDungeon(s)
	if not DM.ON or not Counts() then
		return 0
	end
	local nd
	if type(s) ~= "table" then
		nd = NewHere()
		if not NewAtLevel(nd) then
			return 0
		end
	end
	local d = WeekState()
	if not d then
		return 0
	end
	local left = self.DUNGEON_WEEK - d.dun
	if left <= 0 then
		return 0
	end
	-- (1.15.1, Diamond Hunter, a talent of the Bounty Hunter: a diamond more now and then, within the cap of the week)
	local TL = ns.Talents
	local more = (TL and TL.DiamondMore) and TL:DiamondMore() or 0
	local n = self:Gain(math.min(self.DUNGEON + more, left), "dungeon")
	if n <= 0 then
		return 0
	end
	d.dun = d.dun + n
	local what = Name(s) or (nd and nd.name) or L["A dungeon finished"]
	if more > 0 and n > self.DUNGEON then
		what = what .. ", " .. TL:Name("diamond")
	end
	Say(n, what, L["This week, from the dungeons: %d / %d."], { got = d.dun, max = self.DUNGEON_WEEK })
	if d.dun >= self.DUNGEON_WEEK then
		ns.Print(L["The diamonds of the dungeons of this week are all won: more from the weekly reset (Wednesday, 5:00 in Paris)."])
	end
	return n
end

-- A raid finished (its last boss): once a raid and a week. The diamonds it gave (0: none).
function DM:OnRaid(s)
	if not DM.ON or not Counts() then
		return 0
	end
	local d = WeekState()
	if not d then
		return 0
	end
	local key, nd = (type(s) == "table" and type(s.key) == "string") and s.key or nil, nil
	if not key then
		-- (a raid of WoW Forever this version has no album of: by its instance, at the level of the player)
		nd = NewHere()
		if not NewAtLevel(nd) then
			return 0
		end
		key = "i" .. tostring(nd.id)
	end
	if d.raids[key] then
		ns.Print(L["This raid gave its diamonds this week already: more from the weekly reset (Wednesday, 5:00 in Paris)."])
		return 0
	end
	local n = self:Gain(self.FORTY[key] and self.RAID_FORTY or self.RAID, "raid")
	if n <= 0 then
		return 0
	end
	d.raids[key] = true
	Say(n, Name(s) or (nd and nd.name) or L["A raid finished"])
	return n
end

-- A battleground finished (won or lost; part: the player took part in it). The diamonds it gave (0: none).
function DM:OnBattleground(won, part)
	if not DM.ON or not Counts() or part == false then
		return 0
	end
	local d = WeekState()
	if not d then
		return 0
	end
	local left = self.BG_WEEK - d.bg
	if left <= 0 then
		return 0
	end
	-- (1.15.1, Diamond Hunter: a battleground won, a diamond more now and then, within the cap of the week)
	local TL = ns.Talents
	local more = (won and TL and TL.DiamondMore) and TL:DiamondMore() or 0
	local base = won and self.BG_WIN or self.BG_LOSS
	local n = self:Gain(math.min(base + more, left), "bg")
	if n <= 0 then
		return 0
	end
	d.bg = d.bg + n
	local what = won and L["A battleground won"] or L["A battleground lost"]
	if more > 0 and n > base then
		what = what .. ", " .. TL:Name("diamond")
	end
	Say(n, what, L["This week, from the battlegrounds: %d / %d."], { got = d.bg, max = self.BG_WEEK })
	if d.bg >= self.BG_WEEK then
		ns.Print(L["The diamonds of the battlegrounds of this week are all won: more from the weekly reset (Wednesday, 5:00 in Paris)."])
	end
	return n
end

-- (1.15.1, his choice of November 19: « Dotation de 5 diamants à la sortie ») Their first ones, once for a collection.
function DM:Start()
	local db = Db()
	if not self.ON or not db or db.diamond.start then
		return 0
	end
	local n = self:Gain(self.START, "start")
	if n > 0 then
		db.diamond.start = CuratorOctoFull.ServerTime()
		Say(n, L["To start, with 1.15.1"])
	end
	return n
end

ns.On("ACTIVITY", function(kind, _, s)
	if kind == "dungeonDone" then
		DM:OnDungeon(s)
	elseif kind == "raidDone" then
		DM:OnRaid(s)
	end
end)

ns.On("BG_DONE", function(_, won, part)
	DM:OnBattleground(won and true or false, part)
end)

-- (their first ones a little after the login, as the catch-up of the rubies: Rubies.lua)
ns.On("LOGIN", function()
	ns.Delay(4, function()
		DM:Start()
	end, DM)
end)

-- (Core.lua: the collection emptied) its diamonds go with it; what the week gave stays counted, the first ones given.
ns.On("COLLECTION_EMPTIED", function(db)
	if type(db) == "table" then
		db.diamonds = 0
		if type(db.diamond) == "table" then
			db.diamond.log = nil
		end
	end
end)
