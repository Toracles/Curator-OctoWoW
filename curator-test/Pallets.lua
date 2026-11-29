-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 19 h 09: « n'oublie pas d'ajouter le display du voile d'hiver! », then: « Faut
-- trouver un mot pour ça .. je dirais une cargaison de 16 caisses ou palette de 16 caisses ? Faut faire la modélisation
-- 3D et la prévisualisation et aussi l'animation quand on débale la cargaisons/palette ») The pallets of the cases: the
-- display of an edition of the cases, its sixteen cases stacked on a pallet of wood, tied with the ribbon of its feast.
-- * Where they come from: the reseller, while the event of its edition lasts (the Winter Veil: from December 1 to
--   January 2, Discovery.lua: V.WINDOWS), at the price of a display of an event (Displays.lua: D.RUBIES.event); the
--   Bourse (Market.lua: p.<edition>), where it goes and comes as it is.
-- * In 3D (UI/Pallet.lua): seen at the reseller, inspected in the inventory (turned with the mouse, brought closer with
--   its wheel), unpacked: its ribbon untied, its sixteen cases fly off it one by one among the cases to open (Cases.lua:
--   CS:Add), their keys apart. A reroll unpacks none (Reroll.lua), as it opens no display.
-- What is kept, under the seal of the save: db.pallets ([edition] = how many); the counters of ns.Stats: pallets
-- (earned), palletsBought, palletsOpened.
-------------------------------------------------------------------------------
local PL = { test = nil }
ns.Pallets = PL

PL.SIZE = 16
-- The editions that have their pallet: when the reseller sells it (its windows: from, to), its kind of display (its
-- price, Displays.lua: D.RUBIES), its art (the cases on it: Media/<art>Front, Side, Top).
PL.EDITIONS = {
	veil1 = {
		windows = function()
			return ns.Veil and ns.Veil.WINDOWS or {}
		end,
		kind = "event",
		art = "CrateVeil1",
		name = "Winter Veil Pallet",
	},
	-- (1.15.3, his words of November 23, 13 h 09: « Palette il faut la version paladin et aussi la version carme classic »)
	-- the pallets of the Christmas Market only (Discovery.lua: V:MarketGood), tied with the ribbon of the Winter Veil: never
	-- at the reseller, nor at the Bourse or in a trade (PL.ORDER), while the Winter Veil lasts
	paladin1 = {
		windows = function()
			return ns.Veil and ns.Veil.WINDOWS or {}
		end,
		kind = "event",
		art = "CratePal1",
		name = "Paladin Collection Pallet",
		market = true,
	},
	arms1 = {
		windows = function()
			return ns.Veil and ns.Veil.WINDOWS or {}
		end,
		kind = "event",
		art = "CrateArms1",
		name = "Weapon Case Classic Pallet",
		market = true,
	},
}
-- (the editions the reseller sells, the Bourse and the trades take; 1.15.3: every edition that has its pallet, those of the
-- Christmas Market too: the inventory, the unpacking)
PL.ORDER = { "veil1" }
PL.ALL = { "veil1", "paladin1", "arms1" }
PL.MAX_GIFT = 20

local function Int(v)
	return math.max(0, math.floor(tonumber(v) or 0))
end

local function Closed()
	return ns.Beta ~= nil and ns.Beta:Over()
end

-- What the save keeps (made when something is put there).
local function Db(make)
	local db = ns.db
	if not db then
		return nil
	end
	if make and type(db.pallets) ~= "table" then
		db.pallets = {}
	end
	return type(db.pallets) == "table" and db.pallets or nil
end
PL.Db = Db

local function Changed()
	ns.Fire("PALLETS_CHANGED")
end

-- An edition that has its pallet.
function PL:Known(ed)
	return type(ed) == "string" and self.EDITIONS[ed] ~= nil and ns.Cases ~= nil and ns.Cases:Known(ed)
end

-- Its name (as the player reads it): « Winter Veil Pallet » (1.15.3: each its own).
function PL:Name(ed)
	local def = self.EDITIONS[ed or ""]
	if def and def.name then
		return L[def.name]
	end
	return def and L["Pallet"] or "?"
end

-- The pallets of an edition waiting to be unpacked; of every edition.
function PL:Count(ed)
	local t = Db()
	return t and Int(t[ed or ""]) or 0
end

function PL:Total()
	local n = 0
	for _, v in pairs(Db() or {}) do
		n = n + Int(v)
	end
	return n
end

-- Every edition with pallets, in their order: { { ed, n } } (1.15.3: those of the Christmas Market too).
function PL:All()
	local out = {}
	for _, ed in ipairs(self.ALL or self.ORDER) do
		local n = self:Count(ed)
		if n > 0 then
			out[CuratorOctoFull.Length(out) + 1] = { ed = ed, n = n }
		end
	end
	return out
end

-- n pallets of an edition come (why: "reseller", "gift", "test"). How many came.
function PL:Add(ed, n, why)
	n = Int(n)
	if n <= 0 or not self:Known(ed) or Closed() then
		return 0
	end
	if ns.Guard and not ns.Guard:Allow() then
		return 0
	end
	local t = Db(true)
	t[ed] = Int(t[ed]) + n
	local st = ns.Stats()
	st.pallets = Int(st.pallets) + n
	Changed()
	ns.Fire("PALLET_EARNED", ed, n, why)
	return n
end

-- (the Bourse, Market.lua) n pallets out (n below 0) or in, as they are: nothing counted. False when there are not so
-- many to take.
function PL:Move(ed, n)
	n = math.floor(tonumber(n) or 0)
	if n == 0 or not self:Known(ed) then
		return false
	end
	local t = Db(true)
	if n < 0 and Int(t[ed]) < -n then
		return false
	end
	local v = Int(t[ed]) + n
	t[ed] = v > 0 and v or nil
	Changed()
	return true
end

-------------------------------------------------------------------------------
-- At the reseller
-------------------------------------------------------------------------------
-- What it costs: the price of a display of its kind (Displays.lua: D.RUBIES).
function PL:Price(ed)
	local def = self.EDITIONS[ed or ""]
	local D = ns.Displays
	local base = (D and D.RUBIES and def and D.RUBIES[def.kind]) or 120000
	return ns.Rubies and ns.Rubies:Price(base, "pallet") or base
end

-- Whether its event lasts now (the moment of the cases: the test of the Winter Veil of the author in it already).
function PL:OnSale(ed)
	local def = self.EDITIONS[ed or ""]
	if not (def and self:Known(ed)) then
		return false
	end
	if self.test then
		return true
	end
	local CS = ns.Cases
	local now = (CS and CS.Moment) and CS:Moment() or ((GetServerTime and CuratorOctoFull.ServerTime()) or time())
	for _, w in ipairs(def.windows() or {}) do
		if now >= (w[1] or 0) and now < (w[2] or 0) then
			return true
		end
	end
	return false
end

-- The editions whose pallet he sells now.
function PL:ForSale()
	local out = {}
	for _, ed in ipairs(self.ORDER) do
		if self:OnSale(ed) then
			out[CuratorOctoFull.Length(out) + 1] = ed
		end
	end
	return out
end

-- Whether a pallet can be bought now: true, or false and why ("closed", "pallet": none of this edition, "event": its
-- event does not last, "here": not at the reseller, "rubies").
function PL:CanBuy(ed)
	if Closed() then
		return false, "closed"
	end
	if not self:Known(ed) then
		return false, "pallet"
	end
	if not self:OnSale(ed) then
		return false, "event"
	end
	if not (ns.Reseller and ns.Reseller.here) then
		return false, "here"
	end
	if not (ns.Rubies and ns.Rubies:Has(self:Price(ed))) then
		return false, "rubies"
	end
	return true
end

-- A pallet bought: its rubies paid, it waits to be unpacked. True and the price; or false and why.
function PL:Buy(ed)
	local ok, why = self:CanBuy(ed)
	if not ok then
		return false, why
	end
	local price = self:Price(ed)
	local paid, err = ns.Rubies:Spend(price, "pallet")
	if not paid then
		return false, err
	end
	local st = ns.Stats()
	st.palletsBought = Int(st.palletsBought) + 1
	self:Add(ed, 1, "reseller")
	return true, price
end

-------------------------------------------------------------------------------
-- Unpacked
-------------------------------------------------------------------------------
-- Whether a pallet of an edition can be unpacked now: true, or false and why ("closed", "none", "reroll").
function PL:CanOpen(ed)
	if Closed() then
		return false, "closed"
	end
	if ns.Reroll and ns.Reroll.NoOpening and ns.Reroll:NoOpening() then
		return false, "reroll"
	end
	if not self:Known(ed) or self:Count(ed) <= 0 then
		return false, "none"
	end
	return true
end

-- A pallet unpacked: its sixteen cases among those to open (saved at once: closing its ceremony early loses nothing).
-- True and how many cases; or false and why.
function PL:Open(ed)
	local ok, why = self:CanOpen(ed)
	if not ok then
		return false, why
	end
	if ns.Guard and not ns.Guard:Allow() then
		return false, "guard"
	end
	local t = Db(true)
	local v = Int(t[ed]) - 1
	t[ed] = v > 0 and v or nil
	local CS = ns.Cases
	CS:Add(ed, self.SIZE)
	local st = ns.Stats()
	st.palletsOpened = Int(st.palletsOpened) + 1
	ns.Fire("PALLET_OPENED", ed, self.SIZE)
	ns.Fire("CASES_CHANGED")
	Changed()
	return true, self.SIZE
end

-- (his word: /curator reset confirm empties all of it: its pallets go with its displays and its cases)
ns.On("COLLECTION_EMPTIED", function(db, full)
	if type(db) == "table" and full then
		db.pallets = nil
	end
end)
