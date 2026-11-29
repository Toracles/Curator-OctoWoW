-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local C = ns.Collection
local Ease = ns.Ease
local S = ns.Skin

-------------------------------------------------------------------------------
-- (1.14.0, its first test) The opening of a case, as the case openings of CS2 make it, with ranks of its own: nothing of
-- the rarities of the boosters and of the albums.
-- * The ranks of a case, their colours and their chances (those of CS2): rare (blue), restricted (purple), classified
--   (pink), covert (red), and priceless (gold), hidden behind one golden card with its question mark, never told how
--   many there are.
-- * First the case itself, in the room of the case (a hall blurred behind it): the case in 3D in the light
--   (UI/CrateBox.lua), turning slowly, turned with the mouse; under it what it holds, its cards in their rows by rank,
--   each inspected with a click (the card of the case, large: UI/CrateCard.lua).
-- * Opened: its latches spring, its lid rises, its light pours out and its dust of gold with it; what it holds goes
--   away and a band of its cards comes in its place, which runs past a mark, very fast at first, then slower and
--   slower, a tick each time a card goes under the mark, and it stops on one of them, anywhere in its width (the near
--   misses come from there, never placed on purpose). That card then comes out of the band, large, in its light: its
--   creature alive in its window, its condition on it (its scratches) and under it (the bar of the five conditions), and
--   now and then a forged finish, thunderforged or titanforged (their look on its frame). The sounds of its rank. A weapon
--   of legend makes its entrance first, as the gold of the cases of CS2: out of its golden card bursting in the band,
--   turning, to the middle, then into its card (CR:Entrance).
-- * (1.14.0, after its first test) Shown, the case falls before the eye, as CS2 shows a case taken from the inventory:
--   from over the top of the screen, turning, down onto its shadow, a jolt and a puff of dust; then what it holds and the
--   buttons. Back from the card that came out, the case that gave it goes in a blaze of light, rising into sparks; then
--   another one falls, while the player has one (for real), else the case stays as a ghost of itself, grey.
-- * The priceless cards: weapons of legend, as the knives of the cases of CS2 (CR.WEAPONS): Sulfuras, Thunderfury, the
--   four Atiesh, the Corrupted Ashbringer, Benediction, Anathema, Rhok'delar, Lok'delar, Quel'Serrar, Ashkandi, the
--   Dark Edge of Insanity, the Arcanite Reaper, the weapons of rank 14. A case with weapons of its own (its priceless
--   cards, Data/Crate*.lua) draws those only.
-- * The case of the month (CR.CASE: the case of the Paladin Collection N° 1, Data/CratePaladin.lua, CrateItems.lua; its
--   first edition; its case and the back of its cards in its own art). (1.14.0, the Paladin collection redone by its
--   author: 20 cards and its two weapons, each its picture over all of the card, in the frames of the Silver Hand,
--   UI/CrateCard.lua): spells (rare), the masters of the paladins of the capitals (restricted), great figures of the
--   paladins (classified), the prince of Lordaeron (covert), and its own weapons of legend, Sulfuras and Thunderfury,
--   in their layers. The room of its case: the banner of the paladins in the cathedral of Stormwind. What it holds is
--   shown from the least rare to the rarest, one after another, each tile the part of its picture the case shows,
--   scrolled with the wheel when they are more than the screen has room for.
-- * A card inspected (one of the case, or the card that came out): large, alive, turned in the hand to its back.
-- * (1.14.0) For real (CR:Show: /curator caisses, the inventory, the alert of a case found): the cases of its edition to
--   open and their keys (Cases.lua), a key bought here (CS.KEY_PRICE rubies). Opened, a case and a key go and its card
--   is drawn and kept (Cases.lua) before anything is shown: the band then runs to that card (its rank, its card or its
--   weapon, its condition, its finish), and a window closed before its end loses nothing. What the case holds shows
--   the cards of its collection the player has (how many of each), those he has not yet dimmed.
-- * The test of the author (his build: /curator test caisse [rank] [thunderforged|titanforged] [a card] [weapon]): that
--   case, nothing kept.
-------------------------------------------------------------------------------
local CR = {}
ns.CrateUI = CR

-- the ranks of a case: their words, their colours (those of CS2); the last one of gold, hidden behind its golden card
CR.RANKS = {
	{ key = "rare", label = "Rare", color = { 75 / 255, 105 / 255, 1 } },
	{ key = "restricted", label = "Restricted", color = { 136 / 255, 70 / 255, 1 } },
	{ key = "classified", label = "Classified", color = { 177 / 255, 48 / 255, 193 / 255 } },
	{ key = "covert", label = "Covert", color = { 235 / 255, 75 / 255, 75 / 255 } },
	{ key = "priceless", label = "Priceless", color = { 203 / 255, 172 / 255, 6 / 255 }, text = { 1, 0.84, 0.26 }, golden = true },
}
-- (1.16.0, his word of November 18: « une nouvelle rareté comme dans CS, mettre la blue claire ») The industrial rank,
-- under the rare one, its light blue the one of the industrial grade of CS2: rank 0, the cards of a case that has it
-- only (the Weapon Case Classic, Data/CrateWeapon.lua: its weapons of rank 0); the numbers of the other ranks as they
-- were (the cards kept, the Bourse, the links), CR.TOP still the priceless one.
CR.RANKS[0] = { key = "industrial", label = "Industrial", color = { 94 / 255, 152 / 255, 217 / 255 } }
CR.TOP = CuratorOctoFull.Length(CR.RANKS)
-- their chances (those of CS2); a case with chances of its own: its tiers (CR.TiersOf)
CR.TIERS = { { 1, 0.7992 }, { 2, 0.1598 }, { 3, 0.032 }, { 4, 0.0064 }, { CR.TOP, 0.0026 } }
-- The chances of the ranks of a case (its key; nil: the case shown), its own when it has them, else those of CS2.
function CR.TiersOf(case)
	local def = ns.Crates and ns.Crates[case or CR.edition or CR.CASE]
	return (type(def) == "table" and type(def.tiers) == "table" and CuratorOctoFull.Length(def.tiers) > 0 and def.tiers) or CR.TIERS
end
-- The lowest rank of a case (its key; nil: the case shown): 0 when it has industrial cards, else 1.
function CR.LowOf(case)
	local def = ns.Crates and ns.Crates[case or CR.edition or CR.CASE]
	local arms = type(def) == "table" and type(def.arms) == "table" and def.arms or nil
	return (arms and type(arms[0]) == "table" and CuratorOctoFull.Length(arms[0]) > 0) and 0 or 1
end
-- the case of the month (Data/Crate*.lua: its key; 1.15.0: the one that drops, Cases.lua: the Winter Veil Collection).
-- (1.15.0, his word of November 12, 21 h 44: the case that drops follows its era, Cases.lua: CS.ERAS, CS.EDITION; here
-- the case of the previews of the author: the newest one, the one he prepares.)
CR.CASE = (ns.Cases and (ns.Cases.NEWEST or ns.Cases.EDITION)) or "veil1"
-- (no such case: the cards of the case of the first test, as many of each rank as a case of CS2 holds (the golden card
-- after them), its creatures taken among the cards of these rarities of the albums, the greater ones for the better
-- ranks)
CR.CONTENTS = { { 1, 7 }, { 2, 5 }, { 3, 3 }, { 4, 2 } }
CR.SOURCE = { { 1, 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 6 } }
-- (1.14.0) The priceless cards: weapons of legend, each line as likely as another; one of its versions then (the four
-- of Atiesh, by the class that bears it; the weapons of rank 14, of the grand marshals of the Alliance and of the high
-- warlords of the Horde), among those the game knows. Its words for the test (/curator test caisse sulfuras...).
local RANK14 = {}
for _, side in ipairs({
	{ "Alliance", { 12584, 18827, 18830, 18833, 18836, 18838, 18843, 18847, 18855, 18865, 18867, 18869, 18873, 18876,
		23451, 23454, 23455, 23456, 234570, 235479, 235480, 235481 } },
	{ "Horde", { 16345, 18828, 18831, 18835, 18837, 18840, 18844, 18848, 18860, 18866, 18868, 18871, 18874, 18877,
		23464, 23465, 23466, 23467, 234548, 235476, 235477, 235478 } },
}) do
	for _, id in ipairs(side[2]) do
		RANK14[CuratorOctoFull.Length(RANK14) + 1] = { id = id, faction = side[1] }
	end
end
RANK14.words = { "rang14", "rank14", "r14", "rang", "rank", "14", "pvp", "jcj" }
CR.WEAPONS = {
	{ { id = 17182 }, words = { "sulfuras" } },
	{ { id = 19019 }, words = { "thunderfury", "lamebenie", "cherchevent" } },
	{ { id = 22632, class = "DRUID" }, { id = 22589, class = "MAGE" }, { id = 22631, class = "PRIEST" },
		{ id = 22630, class = "WARLOCK" }, words = { "atiesh" } },
	{ { id = 22691 }, words = { "ashbringer", "portecendres", "corrompu", "corrupted" } },
	{ { id = 18608 }, words = { "benediction" } },
	{ { id = 18609 }, words = { "anathema", "anatheme" } },
	{ { id = 18713 }, words = { "rhokdelar" } },
	{ { id = 18715 }, words = { "lokdelar" } },
	{ { id = 18348 }, words = { "quelserrar" } },
	{ { id = 19364 }, words = { "ashkandi" } },
	{ { id = 21134 }, words = { "darkedge", "insanity", "folie", "demence" } },
	{ { id = 12784 }, words = { "arcanite", "reaper", "faucheuse" } },
	RANK14,
	-- (1.15.0, the Winter Veil Collection: Frostmourne, a weapon of its case of its own, no item of the game: Data/Crate*.lua;
	-- its line the last, those before it as they were)
	{ { id = 900201 }, words = { "frostmourne", "deuillegivre", "frostgram" } },
	-- (1.16.0, the Weapon Case Classic: its weapons of legend that no line had, after those before them, as they were:
	-- the Ashbringer of before its corruption, the Shard of the Defiler, Andonisus, the Corrupted Ashbringer of WoW Forever;
	-- Atiesh, the version of the mage, its line the one of the four)
	{ { id = 13262 }, words = { "lightbringer", "ashbringer13262", "porteurdelumiere" } },
	{ { id = 17142 }, words = { "shard", "defiler", "eclat", "souilleur" } },
	{ { id = 22736 }, words = { "andonisus" } },
	{ { id = 239301 }, words = { "ashbringer239301", "corrupted239301" } },
}
-- (the words of the classes for a version of Atiesh)
CR.WEAPON_CLASSES = {
	druide = "DRUID", druid = "DRUID", mage = "MAGE", pretre = "PRIEST", priest = "PRIEST", demoniste = "WARLOCK",
	warlock = "WARLOCK", hexenmeister = "WARLOCK", priester = "PRIEST", druida = "DRUID", brujo = "WARLOCK",
	sacerdote = "PRIEST",
}
-- (1.14.0, after its second test) The weapons of legend by their item, taken as this file loads (nothing of another
-- addon since): what another player sends (their showcase, a link in the chat) names one of them, or nothing; its
-- class and its side as this list has them, never as they were sent (Comm.lua, UI/CaseShow.lua).
do
	local of = {}
	for _, line in ipairs(CR.WEAPONS) do
		for _, w in ipairs(line) do
			of[w.id] = { id = w.id, class = w.class, faction = w.faction }
		end
	end
	-- A weapon of legend by its item (its number, or its digits as sent: seven at most, no zero first), else nil.
	function CR.WeaponOf(id)
		if type(id) == "string" then
			if not CuratorOctoFull.Match(id, "^[1-9]%d?%d?%d?%d?%d?%d?$") then
				return nil
			end
			id = tonumber(id)
		end
		local w = type(id) == "number" and of[id] or nil
		return w and { id = w.id, class = w.class, faction = w.faction } or nil
	end
end
-- the cards of the band (the one it stops on, and the one under the mark at first, follow the width of the band:
-- cards on both sides of the mark, from its start to its end); their size (as the band of CS2 shows them), the gap
-- between two of them, the band as wide as this at most
CR.CARDS = 60
CR.W, CR.H, CR.GAP, CR.MAX_W = 188, 141, 6, 1100
-- the run: its seconds (a little more or less each time), how it slows down (the power of its easing: from the full
-- speed down to none), and where in its card it stops (as far as this part of its width from its middle, either way:
-- always on the card, never in a gap)
CR.SPIN, CR.SPIN_MORE, CR.SLOW, CR.LAND = 6.5, 0.4, 3, 0.42
-- a tick at most every this many seconds (the fastest of the run brings some twenty-five cards a second)
CR.TICK_GAP = 0.03
-- the forged finishes of a card of a case, as the boosters forge theirs: titanforged one card in fifty, thunderforged
-- one in twelve or so (the rarest first). (1.15.1, his words of November 20: « Les forgés par la foudre ne sont plus
-- dropable nul part »: titanforged only)
CR.FINISHES = { { "titan", 0.02 } }
CR.FINISH_NAME = { thunder = "Thunderforged", titan = "Titanforged" }
-- (1.15.0, his word of November 11: « Givrée par Jaina », a finish of the cards of the Winter Veil, whatever their forged
-- finish: always first, its words before theirs, its strike after theirs, its frost over them; UI/CrateCard.lua, SetFrost)
CR.FROST_NAME = "Frosted by Jaina"
CR.FROST_INK = { 0.72, 0.9, 1 }
-- the condition of a card: a grade of the expert (Expertise.lua), the step of its lowest grade; their colours on the bar
CR.CONDITION = { { 9, "Mint" }, { 7, "Excellent" }, { 5, "Good" }, { 3, "Worn" }, { 1, "Poor" } }
CR.WEAR_COLOURS = { { 0.33, 0.78, 1 }, { 0.42, 0.9, 0.55 }, { 0.98, 0.86, 0.35 }, { 1, 0.56, 0.24 }, { 0.92, 0.28, 0.28 } }
-- the card that comes out (its width), and the seconds of what follows the stop: the card, its words, what it came
-- with, the buttons
CR.CARD_W = 300
CR.AT_CARD, CR.AT_WORDS, CR.AT_EXTRA, CR.AT_BUTTONS = 0.75, 1.35, 1.9, 2.4
-- the screen of the case: the cards it holds in rows of so many at most (their width between these), as many rows
-- shown at once at most (the others scrolled to); the case as wide as this part of the height of the screen (between
-- these, and as the room left allows), drawn this wide and scaled; the room it takes over its middle (its lid open:
-- UI/CrateBox.lua) and under it, in its widths
CR.PER_ROW, CR.ITEM_MIN, CR.ITEM_MAX, CR.ITEM_GAP = 10, 74, 108, 10
-- (fewer cards in a row on a narrower screen, down to 6, until each is that wide: their names on two lines at most)
CR.ITEM_FIT = 96
CR.MAX_ROWS = 3
-- (under each card its name, on two lines when it is long, and its album or what it is)
CR.ITEM_TEXT = 44
CR.CASE_K, CR.CASE_MIN, CR.CASE_MAX, CR.CASE_BASE = 0.70, 420, 760, 520
CR.CASE_UP, CR.CASE_DOWN = 0.36, 0.26
-- the opening, in seconds from the click: its latches, its lid rising, what it holds going, the band coming, its run;
-- and back to the case: its lid coming down
CR.AT_LID, CR.AT_AWAY, CR.AT_BAND, CR.AT_RUN, CR.LID_TIME, CR.SHUT_TIME = 0.12, 0.18, 0.5, 0.85, 0.6, 0.4
-- the dust of gold out of the case open: its specks, the seconds each rises
CR.DUST, CR.DUST_LIFE = 14, 2.6
-- (1.14.0, after its first test) the fall of the case (seconds: its fall, its bounce), its vanishing (seconds; its
-- sparks), its ghost (its alpha), the puffs of dust where it lands
CR.FALL, CR.BOUNCE, CR.VANISH, CR.MOTES, CR.GHOST, CR.PUFFS = 0.62, 0.26, 0.95, 18, 0.36, 7
-- (1.14.0) the entrance of a weapon of legend (CR:Entrance), as CS2 shows the gold of its cases: its flight out of
-- the band, its stay in the middle, its way into its card (seconds); its size in the middle (points: its model drawn
-- as long as the diagonal of its frame, its camera as far as on its card); its turn (radians a second at first, at
-- the end; the seconds it takes to slow down)
CR.ARM_SPIN = { 18, 0.9, 0.45 }
-- (1.15.0, his word: the opening of the cases made far better) The quick opening, an option kept (db.caseFast): the
-- band runs in two seconds from the click, the card out at once; the times that change then (CR:T). And several cases
-- at once, up to CR.AT_ONCE (db.caseAtOnce), a band for each, all running together (CR:OpenMany).
CR.FAST = {
	AT_LID = 0.04, AT_AWAY = 0.06, AT_BAND = 0.14, AT_RUN = 0.22, LID_TIME = 0.32, SPIN = 1.7, SPIN_MORE = 0.08,
	AT_CARD = 0.3, AT_WORDS = 0.55, AT_EXTRA = 0.75, AT_BUTTONS = 0.95, FALL = 0.36, BOUNCE = 0.14, VANISH = 0.42,
}
CR.AT_ONCE = 5
-- the bands of several cases: their cards each, the dark over and under their cards, between two bands; each band stops
-- so many seconds after the one over it (slow, quick); the cards that come out, their width at most, the gap between two
CR.MANY_CARDS, CR.MANY_PAD, CR.MANY_GAP = 44, 14, 10
CR.MANY_STAGGER = { 0.45, 0.16 }
CR.MANY_W, CR.MANY_SPACE = 210, 26
-- (1.15.0, his word: the animations, the effects and the sounds of the openings far better) The band running: its cards
-- smeared by their speed (points a second: nothing under the first, all of it, so bright, from the second); the mark lit
-- each time a card passes under it, dying in so many seconds; the end of the run, the room darker as it slows (from this
-- part of the run on, up to so much of the way from its own dark to black).
CR.BLUR = { 450, 3400, 0.8 }
CR.PULSE = 0.16
CR.FOCUS = { 0.68, 0.6 }

-- Whether the openings are quick (the option), and a time of the scene as they are.
function CR:Fast()
	return ns.db ~= nil and ns.db.caseFast == true
end

function CR:T(key)
	local quick = self:Fast() and self.FAST[key]
	return quick or self[key]
end

-- the gold of the light of the case, the words of the forged finishes, the dark of the band
local GOLD = { 1, 0.78, 0.26 }
local FINISH_INK = { thunder = { 0.62, 0.84, 1 }, titan = { 1, 0.86, 0.46 } }
CR.FINISH_INK = FINISH_INK

-- (1.15.0) The words of the finishes of a card (fin: "thunder", "titan" or nil; fz: its frost, 1 to 100, or nil): its
-- frost and its share first, then its forged finish; inked: each in its colour; nil when it has none.
function CR:FinishWords(fin, fz, inked, sep)
	local parts = {}
	local function Add(text, ink)
		if inked then
			text = string.format(("|cff%02x%02x%02x%s|r"), math.floor(ink[1] * 255 + 0.5), math.floor(ink[2] * 255 + 0.5), math.floor(ink[3] * 255 + 0.5), text)
		end
		parts[CuratorOctoFull.Length(parts) + 1] = text
	end
	if tonumber(fz) then
		Add(string.format(L["Frosted by Jaina: %d %%"], tonumber(fz)), self.FROST_INK)
	end
	if fin and self.FINISH_NAME[fin] then
		Add(L[self.FINISH_NAME[fin]], FINISH_INK[fin] or { 1, 1, 1 })
	end
	return CuratorOctoFull.Length(parts) > 0 and table.concat(parts, sep or "  ·  ") or nil
end
-- whether a card came forged (its strike to come: CR:Extra, CR:RevealMany)
local function IsForged(pick)
	return pick ~= nil and FINISH_INK[pick.finish or ""] ~= nil
end
local BAND = { 0.05, 0.05, 0.07 }
-- the tick of a card under the mark (an option of the game ticked, else the scroll of the chat)
local SND_TICK = { 856, 1115 }
-- the lid rising (a box opened, else a heavy book put down), and coming down
local SND_LID = { 64329, 1201 }
local SND_SHUT = { 1201 }
-- (1.15.0, his word: the animations, the effects and the sounds of the openings far better) The sounds of the game only:
-- those the client of Forever names (Blizzard_SharedXML, SoundKitConstants), an older one after each in case one is
-- missing. The case unlocked (a chest of the command table opened), its gold shimmering out of it, the band coming
-- (a whoosh), starting, whirring as it runs (stopped as it slows down), stopping (the bonus roll of the game).
local SND_UNLOCK = { 44331, 1502, 1206 }
local SND_SHIMMER = { 306261, 1642 }
local SND_WHOOSH = { 7080 }
local SND_ROLL = { 31579, 7080 }
local SND_ROLL_LOOP = { 31580 }
local SND_ROLL_END = { 31581, 1201 }
-- (1.15.0, the Winter Veil Collection: the sounds of the game only, his word) the frost out of its case as its lid rises
-- (a frost nova), a bell of the game for its rarest cards (the secret, the priceless); the snow and the ice of its
-- effects (CR:Winter)
local SND_FROST = { 209, 197 }
local SND_BELL = { 6595, 6594 }
local SNOW_C = { 0.86, 0.93, 1 }
local ICE = { 0.6, 0.84, 1 }

local function Text(parent, size, flags, layer)
	local fs = parent:CreateFontString(nil, layer or "OVERLAY")
	ns.SetFont(fs, size, flags)
	fs:SetShadowOffset(1, -1)
	fs:SetShadowColor(0, 0, 0, 1)
	return fs
end

local function Tex(parent, layer, sub, file, blend)
	local t = parent:CreateTexture(nil, layer, nil, sub)
	if file then
		t:SetTexture(MEDIA .. file)
	end
	if blend then
		t:SetBlendMode(blend)
	end
	return t
end

-- (1.14.0, for real) the seconds a first click arms the button of a key (its rubies: a second click within them buys
-- it, as the other buttons that spend rubies)
CR.ARM = 3
local function Armed(b)
	return b.armed ~= nil and GetTime() - b.armed < CR.ARM
end

-- The colour of a rank, and of its words.
local function Colour(tier)
	return CR.RANKS[tier].color
end
local function Ink(tier)
	local r = CR.RANKS[tier]
	return r.text or r.color
end

-- The sounds of a rank coming out (those of the boosters, louder as it climbs; the priceless one, the gong and the
-- fanfare of the titans).
local function Fanfare(tier)
	local S_ = ns.SND
	local list = ({
		[0] = { S_.reveal[2] },
		{ S_.reveal[3] },
		{ S_.reveal[4] },
		{ S_.reveal[5], S_.impact[4] },
		{ S_.reveal[6], S_.impact[5], S_.rumble },
		{ S_.gong, S_.titanFanfare, S_.impact[6] },
	})[tier] or {}
	for _, snd in ipairs(list) do
		ns.Play(snd)
	end
end

-- The portrait of a creature in a texture, cut to its width and its height, its middle kept (false: the client has
-- none, or the creature none).
local function Portrait(tex, display, w, h)
	if not (display and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, tex, display)) then
		return false
	end
	if w >= h then
		local k = (1 - h / w) / 2
		tex:SetTexCoord(0, 1, k, 1 - k)
	else
		local k = (1 - w / h) / 2
		tex:SetTexCoord(k, 1 - k, 0, 1)
	end
	return true
end

-------------------------------------------------------------------------------
-- The case and the draw
-------------------------------------------------------------------------------
-- The cards of some rarities among all the albums (never the limited edition of no booster, the Hardcup Saison 3).
local pools = {}
local function Pool(rarities)
	local key = table.concat(rarities, ",")
	local p = pools[key]
	if not p then
		p = {}
		for _, s in ipairs(ns.Series or {}) do
			if s.byRarity and not s.limited then
				for _, r in ipairs(rarities) do
					for _, card in ipairs(s.byRarity[r] or {}) do
						p[CuratorOctoFull.Length(p) + 1] = card
					end
				end
			end
		end
		pools[key] = p
	end
	return p
end

-- The case: its cards of each rank, and the list of what it holds. The case of the month (CR.CASE): its own cards,
-- from the least rare to the rarest (the rare ones, the restricted, the classified, the covert, the golden card last),
-- each in the order of its data. Else the case of the first test: creatures drawn among all the albums (none twice by
-- its name), in the order of their names, by rank, the golden card last.
function CR:MakeCase()
	local CI = ns.CrateItems
	-- (the edition shown for real, else the case of the month)
	local own = CI and CI:Case(self.edition or self.CASE)
	-- (the case in the art of its edition, else in the one of the first test)
	local box = self.frame and self.frame.case
	if box and box.SetArt then
		box:SetArt(own and own.def.art and own.def.art.box or nil)
	end
	-- (1.14.0, the Paladin collection redone) the room of its case: its own picture, else the hall
	self:Room(own and own.def.art or nil)
	if own then
		local case, list = {}, {}
		-- (1.16.0: the industrial rank first, a case that has it)
		for r = 0, self.TOP - 1 do
			case[r] = own[r]
			for _, e in ipairs(own[r] or {}) do
				list[CuratorOctoFull.Length(list) + 1] = { tier = r, entry = e }
			end
		end
		-- (the golden card of the secret, in the style of its case)
		list[CuratorOctoFull.Length(list) + 1] = { tier = self.TOP, secret = true, def = own.def }
		self.case, self.caseList, self.own = case, list, own
		return list
	end
	self.own = nil
	local case, list, seen = {}, {}, {}
	for _, c in ipairs(self.CONTENTS) do
		local _, c = _, c; local r, n = c[1], c[2]
		local p = Pool(self.SOURCE[r])
		local got = {}
		local tries = 0
		while CuratorOctoFull.Length(got) < math.min(n, CuratorOctoFull.Length(p)) and tries < n * 60 do
			tries = tries + 1
			local card = p[math.random(CuratorOctoFull.Length(p))]
			local name = C:Name(card)
			if not seen[name] then
				seen[name] = true
				got[CuratorOctoFull.Length(got) + 1] = card
			end
		end
		table.sort(got, function(a, b)
			return C:Name(a) < C:Name(b)
		end)
		case[r] = got
		for _, card in ipairs(got) do
			list[CuratorOctoFull.Length(list) + 1] = { tier = r, card = card }
		end
	end
	list[CuratorOctoFull.Length(list) + 1] = { tier = self.TOP, secret = true }
	self.case, self.caseList = case, list
	return list
end

-------------------------------------------------------------------------------
-- (1.15.0, his word of November 11: « que ça soit le thème de Noël niveau effet ») The snow of the Winter Veil, where a
-- case whose art says so is opened (art.fx "winter", Data/Crate*.lua): its flakes falling over a layer of the window,
-- swaying, the near ones turning; its gusts (flakes thrown up out of the case, falling back). Each layer: its flakes
-- (spec: how many at most, how many a second, their speed down in points a second, their size, their light, how far
-- they sway; near: flakes of six branches, else soft ones, one in five of six branches).
-------------------------------------------------------------------------------
CR.SNOW = {
	far = { n = 120, rate = 7, speed = { 24, 50 }, size = { 3, 7 }, alpha = { 0.3, 0.65 }, sway = 14 },
	near = { n = 40, rate = 2.4, speed = { 70, 120 }, size = { 12, 22 }, alpha = { 0.5, 0.85 }, sway = 30, turn = 1.4 },
	card = { n = 50, rate = 4, speed = { 34, 64 }, size = { 4, 10 }, alpha = { 0.35, 0.75 }, sway = 18 },
}
local Snow = {}
local SNOW_META = { __index = Snow, __metatable = false }

local function NewSnow(parent, level, spec, near)
	local layer = CreateFrame("Frame", nil, parent)
	layer:SetAllPoints()
	layer:SetFrameLevel(level)
	local s = setmetatable({ layer = layer, spec = spec, flakes = {}, acc = 0 }, SNOW_META)
	for i = 1, spec.n do
		local t = layer:CreateTexture(nil, "ARTWORK")
		t:SetTexture(MEDIA .. ((near or CuratorOctoFull.Mod(i , 5) == 0) and "VeilFlake" or "Glow"))
		t:SetBlendMode("ADD")
		t:SetVertexColor(SNOW_C[1], SNOW_C[2], SNOW_C[3])
		t:Hide()
		s.flakes[i] = { tex = t }
	end
	return s
end

-- A flake that comes (x, y: where, from the top left of its layer; nil: anywhere above it; vx, vy: thrown so, falling
-- back under its weight, g), else nil (all of them falling).
function Snow:Spawn(x, y, vx, vy, g)
	for _, fl in ipairs(self.flakes) do
		if not fl.on then
			local sp = self.spec
			fl.on = true
			fl.x = x or math.random() * math.max(1, self.layer:GetWidth())
			fl.y = y or -12
			fl.vx = vx or (math.random() - 0.5) * 12
			fl.vy = vy or (sp.speed[1] + math.random() * (sp.speed[2] - sp.speed[1]))
			fl.fall = sp.speed[1] + math.random() * (sp.speed[2] - sp.speed[1])
			fl.g = g
			fl.t = 0
			fl.size = sp.size[1] + math.random() * (sp.size[2] - sp.size[1])
			fl.a = sp.alpha[1] + math.random() * (sp.alpha[2] - sp.alpha[1])
			fl.ph = math.random() * 6.28
			fl.spin = sp.turn and (math.random() - 0.5) * sp.turn or 0
			CuratorOctoFull.SetSize(fl.tex, fl.size, fl.size)
			fl.tex:SetAlpha(0)
			fl.tex:Show()
			return fl
		end
	end
end

-- Each frame: the flakes falling (on: new ones coming, as many a second as its spec says).
function Snow:Tick(elapsed, on)
	local layer = self.layer
	local w, h = layer:GetWidth(), layer:GetHeight()
	if on then
		self.acc = self.acc + elapsed * self.spec.rate
		while self.acc >= 1 do
			self.acc = self.acc - 1
			self:Spawn()
		end
	end
	local sway = self.spec.sway
	for _, fl in ipairs(self.flakes) do
		if fl.on then
			fl.t = fl.t + elapsed
			-- (a flake of a gust: thrown, slowed by the air, falling back to the speed of the others)
			if fl.g then
				fl.vy = math.min(fl.fall, fl.vy + fl.g * elapsed)
				fl.vx = fl.vx * math.max(0, 1 - elapsed * 1.2)
			end
			-- (1.15.0: the wind of a band running, CR:WinterTick)
			fl.x = fl.x + (fl.vx + (self.wind or 0)) * elapsed
			fl.y = fl.y + fl.vy * elapsed
			if fl.y > h + 24 or fl.x < -40 or fl.x > w + 40 then
				fl.on = nil
				fl.tex:Hide()
			else
				fl.tex:ClearAllPoints()
				fl.tex:SetPoint("CENTER", layer, "TOPLEFT", fl.x + math.sin(fl.t * 1.3 + fl.ph) * sway, -fl.y)
				-- (coming in at once, melting into the ground at the foot of the screen)
				local a = fl.a * math.min(1, fl.t * 2.5) * math.max(0, math.min(1, (h + 24 - fl.y) / 90))
				fl.tex:SetAlpha(a)
				if fl.spin ~= 0 then
					CuratorOctoFull.SetRotation(fl.tex, fl.ph + fl.spin * fl.t)
				end
			end
		end
	end
end

-- As if it had been snowing a while: flakes all down its height.
function Snow:Fill()
	local h = self.layer:GetHeight()
	local sp = self.spec
	local n = math.floor(sp.rate * h / ((sp.speed[1] + sp.speed[2]) / 2))
	for _ = 1, n do
		local fl = self:Spawn(nil, math.random() * h)
		if fl then
			fl.t = 1
		end
	end
end

-- A gust: n flakes thrown up out of a point (x, y from the top left of its layer), falling back.
function Snow:Gust(x, y, n, power)
	for _ = 1, n do
		local ang = -math.pi / 2 + (math.random() - 0.5) * 2.2
		local v = power * (0.4 + math.random() * 0.6)
		self:Spawn(x + (math.random() - 0.5) * 30, y, math.cos(ang) * v, math.sin(ang) * v, 260)
	end
end

function Snow:Clear()
	for _, fl in ipairs(self.flakes) do
		fl.on = nil
		fl.tex:Hide()
	end
	self.acc = 0
end

-- (1.14.0, the Paladin collection redone) The room of a case (art: its art, Data/Crate*.lua; nil: the hall of the
-- first cases): its picture (room; its width over its height: roomAspect), how dark it is made under what is over it
-- (roomDim). (1.15.0: the effects of its case, art.fx: "winter", the Winter Veil, CR:Winter; its edges then in the
-- cold of the night)
function CR:Room(art)
	local f = self.frame
	if not f then
		return
	end
	local file = art and art.room or nil
	f.room:SetTexture(MEDIA .. (file or "CrateRoom"))
	self.roomAspect = (file and tonumber(art.roomAspect)) or 2
	self.roomDim = (file and tonumber(art.roomDim)) or 0.5
	S.Solid(f.bg, 0.01, 0.01, 0.015, math.max(0.62, self.roomDim))
	self.winter = (art and art.fx == "winter") or nil
	if self.winter then
		f.vig:SetVertexColor(0.01, 0.03, 0.09, 1)
	else
		f.vig:SetVertexColor(0, 0, 0, 1)
	end
	-- (1.15.0: its mist, its frost, CR:WinterScene)
	self:WinterScene(self.winter and true or false)
end

-- Each frame: the snow of a case of the Winter Veil (far behind the case, near over it; over the room behind the card
-- that came out while it is there), none for another case.
function CR:Winter(elapsed)
	local f = self.frame
	local sn = f and f.snow
	if not self.winter then
		if sn and sn.on then
			sn.on, sn.cardOn = nil, nil
			sn.far:Clear()
			sn.near:Clear()
			sn.card:Clear()
		end
		return
	end
	if not sn then
		sn = {
			far = NewSnow(f, f:GetFrameLevel() + 1, self.SNOW.far),
			near = NewSnow(f, f:GetFrameLevel() + 20, self.SNOW.near, true),
			card = NewSnow(f.reveal, f.reveal:GetFrameLevel() + 1, self.SNOW.card),
		}
		f.snow = sn
	end
	if not sn.on then
		sn.on = true
		sn.far:Fill()
		sn.near:Fill()
	end
	sn.far:Tick(elapsed, true)
	sn.near:Tick(elapsed, true)
	local out = f.reveal:IsShown()
	if out and not sn.cardOn then
		sn.cardOn = true
		sn.card:Fill()
	elseif not out and sn.cardOn then
		sn.cardOn = nil
		sn.card:Clear()
	end
	if out then
		sn.card:Tick(elapsed, true)
	end
	-- (1.15.0, far more: CR:WinterTick)
	self:WinterTick(elapsed)
end

-- (a gust of snow out of a point of the window: x, y from its middle)
function CR:SnowGust(x, y, n, power)
	local sn = self.winter and self.frame and self.frame.snow
	if not sn then
		return
	end
	local w, h = self.frame:GetWidth(), self.frame:GetHeight()
	sn.near:Gust(w / 2 + x, h / 2 - y, n, power)
	sn.far:Gust(w / 2 + x, h / 2 - y, math.floor(n * 1.5), power * 0.6)
end

-------------------------------------------------------------------------------
-- (1.15.0, his word of November 11, 21 h 59: « je veux que tu améliores les effets dans l'ouverture des caisses de la
-- Voile d'hiver de façon significative ») The effects of the Winter Veil, far more: the cold mist along the ground; the
-- frost over the edges of the screen, coming in as the case opens, as the band runs, as the card comes out, going back
-- after; the star of the Winter Veil out of the case as its lid rises, a ring of needles of ice along the ground, the ice
-- bursting out of it; the snow driven by the wind of the band while it runs, the wind of a blizzard; the card out of the
-- band in a block of ice that cracks and breaks, its pieces flying and falling; the star behind it while it is there.
-- Its textures: make_veil_fx.py. Its sounds: the game's only (his word): files of the game by their number, else its
-- sound kits (CR:WinterSounds: /curator test son voile, each by its number).
-------------------------------------------------------------------------------
-- The first sound of a list this client plays: a number, a sound kit of the game; { file = n }, a file of the game by its
-- number. True, its handle, and the one played (/curator test son voile says which).
local function PlayAny(list)
	if (ns.db and ns.db.mute) or ns.quietTurn or type(list) ~= "table" then
		return false
	end
	for _, x in ipairs(list) do
		if type(x) == "table" then
			if PlaySoundFile then
				local ok, willPlay, handle = pcall(PlaySoundFile, x.file, "SFX")
				if ok and willPlay ~= false then
					return true, handle, x.file
				end
			end
		else
			local ok, handle = ns.Play(x)
			if ok then
				return true, handle, x
			end
		end
	end
	return false
end
CR.PlayAny = PlayAny
-- (the files of the game: Sound\Spells: FrostNova, FrostNovaStateEnd (the ice breaking), the impacts of Blizzard,
-- IceBarrirerImpact, FrostArmor, FrostWardTarget, Cast\IceCast, ConeofColdHand; Sound\Ambience\Weather: SnowHeavy,
-- SnowMedium; a sound kit of the game after them, in case)
local SND_NOVA = { { file = 569378 }, 209, 197 }
local SND_ICE_BREAK = { { file = 569310 }, { file = 569018 }, 197 }
local SND_ICE_CRACK = { { file = 568542 }, { file = 568843 }, 197 }
local SND_ICE_CLINK = { { file = 569145 }, { file = 569304 }, { file = 568493 } }
local SND_ICE_HIT = { { file = 569018 }, { file = 568128 } }
local SND_FROST_SHINE = { { file = 569286 }, { file = 568083 }, 1642 }
local SND_ICE_CAST = { { file = 569765 }, { file = 568982 } }
local SND_BLIZZARD = { { file = 538984 }, { file = 538989 } }
CR.WINTER_SOUNDS = {
	{ "The frost nova (the lid rising, the frost of Jaina striking)", SND_NOVA },
	{ "The ice breaking (the block round the card)", SND_ICE_BREAK },
	{ "The ice cracking", SND_ICE_CRACK },
	{ "Pieces of ice falling", SND_ICE_CLINK },
	{ "The ice struck (a band stopping)", SND_ICE_HIT },
	{ "The shine of the frost (the frost of Jaina)", SND_FROST_SHINE },
	{ "The cold gathering (the circle of Jaina)", SND_ICE_CAST },
	{ "The wind of a blizzard (the band running)", SND_BLIZZARD, true },
	{ "The bell (Jaina, Frostmourne)", SND_BELL },
}
-- (the four pieces of VeilShards, two by two)
local SHARD_TC = { { 0, 0.5, 0, 0.5 }, { 0.5, 1, 0, 0.5 }, { 0, 0.5, 0.5, 1 }, { 0.5, 1, 0.5, 1 } }
-- (how far its frost comes at rest; its mist)
local FROST_REST, MIST_A = 0.28, { 0.5, 0.36 }

-- Its pieces, made the first time a case of the Winter Veil is shown: the mist (over the room, under the band and the
-- case), the frost (over them, under the card that comes out; the title over it), the stars, the pieces of ice (over the
-- cards, under the inspection).
function CR:WinterBuild()
	local f = self.frame
	if f.wfx then
		return f.wfx
	end
	local w = { k = 0, goal = 0, holdT = 0, stars = {}, shards = {} }
	f.wfx = w
	local low = CreateFrame("Frame", nil, f)
	low:SetAllPoints()
	low:SetFrameLevel(f:GetFrameLevel() + 1)
	w.low = low
	w.mist = {}
	for i = 1, 2 do
		local t = low:CreateTexture(nil, "ARTWORK", nil, i)
		t:SetTexture(MEDIA .. "VeilMist", "REPEAT", "CLAMP")
		t:SetAlpha(0)
		w.mist[i] = { tex = t, u = math.random(), speed = (i == 1) and 0.008 or -0.014 }
	end
	local top = CreateFrame("Frame", nil, f)
	top:SetAllPoints()
	top:SetFrameLevel(f:GetFrameLevel() + 21)
	w.top = top
	w.frost = top:CreateTexture(nil, "ARTWORK", nil, 0)
	w.frost:SetTexture(MEDIA .. "VeilScreenFrost")
	w.frost:SetAlpha(0)
	-- (the same over the dark of the card that came out, under it; over the dark of the cards of several, CR:WinterTick)
	w.rvFrost = f.reveal:CreateTexture(nil, "BORDER", nil, -2)
	w.rvFrost:SetTexture(MEDIA .. "VeilScreenFrost")
	w.rvFrost:SetAlpha(0)
	w.frosts = { w.frost, w.rvFrost }
	-- (the title and its line over the frost)
	local head = CreateFrame("Frame", nil, f)
	head:SetAllPoints()
	head:SetFrameLevel(f:GetFrameLevel() + 22)
	f.title:SetParent(head)
	f.sub:SetParent(head)
	-- (the stars of the Winter Veil: two out of the case, over it; one behind the card that came out)
	local sfx = f.stage.fx
	for i = 1, 2 do
		local t = sfx:CreateTexture(nil, "OVERLAY", nil, 1)
		t:SetTexture(MEDIA .. "VeilStar")
		t:SetBlendMode("ADD")
		t:SetAlpha(0)
		w.stars[i] = t
	end
	w.cardStar = f.reveal.behind:CreateTexture(nil, "ARTWORK", nil, 0)
	w.cardStar:SetTexture(MEDIA .. "VeilStar")
	w.cardStar:SetBlendMode("ADD")
	w.cardStar:SetAlpha(0)
	w.cardStar.k = 0
	-- (the pieces of ice)
	local ice = CreateFrame("Frame", nil, f)
	ice:SetAllPoints()
	ice:SetFrameLevel(f:GetFrameLevel() + 79)
	w.iceF = ice
	for i = 1, 80 do
		local t = ice:CreateTexture(nil, "OVERLAY", nil, 2)
		t:SetTexture(MEDIA .. "VeilShards")
		t:Hide()
		w.shards[i] = { tex = t }
	end
	-- (the snow driven by the wind of a band: streaks over everything of the case, under the card that comes out)
	if ns.Particles then
		w.gusts = ns.Particles:New(top, 50, "Streak", "ADD", 1)
	end
	return w
end

-- At rest: its mist, its frost a little over its edges; gone for another case.
function CR:WinterScene(on)
	local w = on and self:WinterBuild() or (self.frame and self.frame.wfx)
	if not w then
		return
	end
	w.on = on or nil
	CuratorOctoFull.SetShown(w.low, on)
	CuratorOctoFull.SetShown(w.top, on)
	CuratorOctoFull.SetShown(w.iceF, on)
	if on then
		w.goal, w.holdT = FROST_REST, 0
	else
		w.k, w.goal, w.drawnK = 0, 0, nil
		for _, t in ipairs(w.frosts) do
			t:SetAlpha(0)
		end
		self:WinterClear()
	end
end

-- Everything of a moment of it gone (a new case; the window closed): its stars, its pieces of ice, its gusts, its
-- wind; its frost back to rest.
function CR:WinterClear()
	local w = self.frame and self.frame.wfx
	if not w then
		return
	end
	for _, t in ipairs(w.stars) do
		ns.CancelTween(t.tw)
		t:SetAlpha(0)
	end
	w.cardStar.k, w.cardStar.goal = 0, 0
	w.cardStar:SetAlpha(0)
	for _, s in ipairs(w.shards) do
		s.on = nil
		s.tex:Hide()
	end
	if w.gusts then
		w.gusts:Clear()
	end
	self.windT, self.windDur = nil, nil
	self:WinterBlizzard(0)
	if w.on then
		w.goal, w.holdT = FROST_REST, 0
	end
	-- (a block of ice left on a card)
	local rv = self.frame.reveal
	self:IceOff(rv and rv.card)
	for _, sl in ipairs((self.frame.lot and self.frame.lot.slots) or {}) do
		self:IceOff(sl.card)
	end
end

-- Its frost coming over the edges of the screen as far as k (0 to 1), for hold seconds, then back to rest.
function CR:WinterFrost(k, hold)
	local w = self.winter and self.frame and self.frame.wfx
	if not (w and w.on) then
		return
	end
	if k >= w.goal or w.holdT <= 0 then
		w.goal = k
	end
	w.holdT = math.max(w.holdT, hold or 1.2)
end

-- The wind of a blizzard while a band runs (dur: its seconds): its sound, faded out as it slows; 0: stopped.
function CR:WinterBlizzard(dur, fade)
	if self.blizzard and StopSound then
		StopSound(self.blizzard, fade or 0)
	end
	self.blizzard = nil
	if not (dur and dur > 0) then
		return
	end
	local ok, handle = PlayAny(SND_BLIZZARD)
	if ok and handle and StopSound then
		self.blizzard = handle
		ns.Delay(dur * 0.55, function()
			if self.blizzard == handle then
				StopSound(handle, 1800)
				self.blizzard = nil
			end
		end, self)
	end
end

-- Pieces of ice flying out of a rectangle (x, y: its middle from the middle of the window; w, h: its size), away from its
-- middle, turning, falling (n: how many; power: how fast; size: how large at most; up: thrown up so much more).
function CR:Shatter(x, y, w, h, n, power, size, up)
	local wf = self.frame and self.frame.wfx
	if not wf then
		return
	end
	local made = 0
	for _, s in ipairs(wf.shards) do
		if made >= n then
			break
		end
		if not s.on then
			made = made + 1
			local px = x + (math.random() - 0.5) * w
			local py = y + (math.random() - 0.5) * h
			local dx, dy = px - x, py - y
			local d = math.max(1, math.sqrt(dx * dx + dy * dy))
			local v = power * (0.45 + math.random() * 0.8)
			s.on, s.t = true, 0
			s.x, s.y = px, py
			s.vx = dx / d * v + (math.random() - 0.5) * power * 0.3
			s.vy = dy / d * v + (up or 0) * (0.5 + math.random())
			s.r, s.vr = math.random() * 6.28, (math.random() - 0.5) * 9
			s.size = size * (0.35 + math.random() * 0.65)
			s.life = 0.9 + math.random() * 0.8
			local tc = SHARD_TC[math.random(4)]
			s.tex:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
			CuratorOctoFull.SetSize(s.tex, s.size, s.size)
			s.tex:SetAlpha(1)
			s.tex:Show()
		end
	end
	if made > 0 and size > 30 then
		ns.Delay(0.55, function()
			PlayAny(SND_ICE_CLINK)
		end, self)
	end
end

-- A card in a block of ice (made the first time, over all of it).
function CR:IceOn(card)
	if not card then
		return
	end
	local ice = card.iceBlock
	if not ice then
		ice = CreateFrame("Frame", nil, card)
		ice:SetAllPoints()
		ice.block = ice:CreateTexture(nil, "ARTWORK", nil, 0)
		ice.block:SetAllPoints()
		ice.block:SetTexture(MEDIA .. "VeilIceBlock")
		ice.cracks = ice:CreateTexture(nil, "ARTWORK", nil, 1)
		ice.cracks:SetAllPoints()
		ice.cracks:SetTexture(MEDIA .. "VeilIceCracks")
		ice.cracks:SetBlendMode("ADD")
		card.iceBlock = ice
	end
	ice:SetFrameLevel(card:GetFrameLevel() + 13)
	ns.CancelOwner(ice)
	ice.block:SetAlpha(1)
	ice.cracks:SetAlpha(0)
	ice:SetAlpha(1)
	ice:Show()
end

function CR:IceOff(card)
	local ice = card and card.iceBlock
	if ice then
		ns.CancelOwner(ice)
		ice:Hide()
	end
end

-- Its ice cracks (dur seconds), then breaks: its pieces fly (tg: the card and where it is on the screen), the light of
-- the frost bursts out of it. quiet: the sounds of another card heard already.
function CR:IceBreak(st, tg, tier, dur, quiet)
	st = st or self.frame.reveal
	local card = tg.card
	local ice = card and card.iceBlock
	if not (ice and ice:IsShown()) then
		return
	end
	local w, h, s = tg.w or card.W, tg.h or card.H, tg.s or 1
	if not quiet then
		PlayAny(SND_ICE_CRACK)
	end
	self:FxShake(dur + 0.1, 3 * s, st, tg)
	ns.Tween(dur, function(_, raw)
		ice.cracks:SetAlpha(math.min(1, raw * 1.3))
	end, function()
		ice:Hide()
		local k = (tier or 1) / self.TOP
		if not quiet then
			PlayAny(SND_ICE_BREAK)
			if (tier or 1) >= 3 then
				PlayAny(SND_NOVA)
			end
		end
		self:Shatter(tg.x, tg.y, w * 0.9, h * 0.9, math.floor((18 + 26 * k) * math.min(1, s * 1.4)), 420 * s + 200 * k * s, 70 * s, 160 * s)
		self:FxRing(tg.x, tg.y, ICE, w * (2.2 + 1.2 * k), 0.6, 0.85, 0, "VeilFrostRing", nil, st)
		self:FxRing(tg.x, tg.y, SNOW_C, w * 1.4, 0.4, 0.6, 0.03, nil, nil, st)
		if st.stars then
			st.stars:Burst(tg.x, tg.y, SNOW_C, math.floor(10 + 14 * k), (260 + 200 * k) * s, 1.0, 16 * s, 0.9)
		end
		if not quiet then
			self:FxFlash({ 0.82, 0.94, 1 }, 0.16 + 0.2 * k, 0.5, st)
			self:WinterFrost(0.55 + 0.35 * k, 1.4)
		end
		self:SnowGust(tg.x, tg.y, math.floor(8 + 14 * k), w * 0.7)
	end, Ease.linear, ice)
end

-- The star of the Winter Veil behind the card that came out (on: there, slowly turning; off: going).
function CR:CardStar(on, tier)
	local w = self.frame and self.frame.wfx
	if not (w and w.on) then
		return
	end
	local cs = w.cardStar
	cs.goal = on and (0.16 + 0.12 * ((tier or 1) / self.TOP)) or 0
	cs.size = (self.CARD_W or 300) * (2.3 + 0.6 * ((tier or 1) / self.TOP))
end

-- The star of the Winter Veil out of the case as its lid rises (x, y: its mouth; cw: how wide the case is): rising,
-- turning, going; another, larger and paler, turning the other way behind it.
function CR:LidStar(x, y, cw)
	local w = self.frame and self.frame.wfx
	if not w then
		return
	end
	local fx = self.frame.stage.fx
	for i, t in ipairs(w.stars) do
		local i, t = i, t; ns.CancelTween(t.tw)
		local a0, turn = math.random() * 6.28, (i == 1) and 0.9 or -0.6
		local size = cw * ((i == 1) and 1.35 or 2.0)
		local peak = (i == 1) and 1 or 0.5
		t:SetVertexColor((i == 1) and 1 or 0.7, (i == 1) and 1 or 0.88, 1)
		t:SetAlpha(0)
		t.tw = ns.Tween((i == 1) and 1.7 or 2.0, function(e, raw)
			t:ClearAllPoints()
			t:SetPoint("CENTER", fx, "CENTER", x, y + cw * 0.6 * e)
			local sz = size * (0.25 + 0.75 * e)
			CuratorOctoFull.SetSize(t, sz, sz)
			CuratorOctoFull.SetRotation(t, a0 + turn * raw)
			t:SetAlpha(peak * math.min(1, raw * 6) * (1 - raw) ^ 1.2)
		end, function()
			t:SetAlpha(0)
		end, Ease.outCubic, fx, (i - 1) * 0.06)
	end
end

-- The circle of the magic of Jaina under a card (st: its stage; x, y: the card; size), coming, turning, going in dur
-- seconds (made as many as there are cards frosted at once on a stage).
function CR:Sigil(st, x, y, size, dur)
	st.sigils = st.sigils or {}
	local t
	for _, o in ipairs(st.sigils) do
		if not o.busy then
			t = o
			break
		end
	end
	if not t then
		if CuratorOctoFull.Length(st.sigils) >= 6 then
			return
		end
		t = st.behind:CreateTexture(nil, "ARTWORK", nil, 3)
		t:SetTexture(MEDIA .. "VeilSigil")
		t:SetBlendMode("ADD")
		st.sigils[CuratorOctoFull.Length(st.sigils) + 1] = t
	end
	t.busy = true
	t:ClearAllPoints()
	t:SetPoint("CENTER", st.behind, "CENTER", x, y)
	t:SetVertexColor(0.8, 0.94, 1)
	local a0 = math.random() * 6.28
	ns.Tween(dur, function(_, raw)
		local grow = Ease.outCubic(math.min(1, raw / 0.25))
		local sz = size * (0.55 + 0.45 * grow) * (1 + 0.1 * raw)
		CuratorOctoFull.SetSize(t, sz, sz)
		CuratorOctoFull.SetRotation(t, a0 + raw * 1.6)
		local a = (raw < 0.2) and (raw / 0.2) or ((raw < 0.4) and 1 or (1 - (raw - 0.4) / 0.6) ^ 1.6)
		t:SetAlpha(0.95 * a)
	end, function()
		t:SetAlpha(0)
		t.busy = false
	end, Ease.linear, st.fx)
end

-- Each frame (the window of a case of the Winter Veil): its mist sliding, its frost coming and going, its stars turning,
-- its pieces of ice flying and falling, the wind of a band driving its snow.
function CR:WinterTick(elapsed)
	local f = self.frame
	local w = f.wfx
	if not (w and w.on) then
		return
	end
	local W, H = f:GetWidth(), f:GetHeight()
	-- (its mist)
	for i, m in ipairs(w.mist) do
		m.u = CuratorOctoFull.Mod((m.u + m.speed * elapsed) , 1)
		local t = m.tex
		t:ClearAllPoints()
		t:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 0, -12 * i)
		t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", 0, -12 * i)
		t:SetHeight(H * (i == 1 and 0.3 or 0.22))
		local span = W / (H * 0.3 * 4)
		t:SetTexCoord(m.u, m.u + span, 0, 1)
		t:SetAlpha(MIST_A[i] * math.min(1, (m.a or 0) + elapsed * 0.6))
		m.a = math.min(1, (m.a or 0) + elapsed * 0.6)
	end
	-- (its frost, as far as it was asked, then back to rest)
	if w.holdT > 0 then
		w.holdT = w.holdT - elapsed
		if w.holdT <= 0 then
			w.goal = FROST_REST
		end
	end
	local speed = (w.goal > w.k) and 2.2 or 0.7
	w.k = w.k + (w.goal - w.k) * math.min(1, elapsed * speed)
	local k = w.k
	if f.lot and not w.lotFrost then
		w.lotFrost = f.lot:CreateTexture(nil, "BORDER", nil, -2)
		w.lotFrost:SetTexture(MEDIA .. "VeilScreenFrost")
		w.frosts[CuratorOctoFull.Length(w.frosts) + 1] = w.lotFrost
		w.drawnK = nil
	end
	if math.abs((w.drawnK or -1) - k) > 0.002 then
		w.drawnK = k
		local inset = 120 * (1 - k)
		for i, t in ipairs(w.frosts) do
			t:ClearAllPoints()
			t:SetPoint("TOPLEFT", f, "TOPLEFT", -inset * 1.6, inset)
			t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", inset * 1.6, -inset)
			t:SetAlpha(math.min(1, 0.1 + 0.66 * k) * (i == 1 and 1 or 0.85))
		end
	end
	-- (the star behind the card out, turning slowly while it is there)
	local cs = w.cardStar
	local out = f.reveal:IsShown() and not self.entering
	local g = out and (cs.goal or 0) or 0
	cs.k = cs.k + (g - cs.k) * math.min(1, elapsed * 2.5)
	if cs.k > 0.003 then
		cs.ang = (cs.ang or 0) + elapsed * 0.12
		local sz = (cs.size or 700) * (0.92 + 0.08 * math.sin(GetTime() * 0.8))
		cs:ClearAllPoints()
		cs:SetPoint("CENTER", f.reveal, "CENTER", self.cardX or 0, self.cardY or 0)
		CuratorOctoFull.SetSize(cs, sz, sz)
		CuratorOctoFull.SetRotation(cs, cs.ang)
		cs:SetAlpha(cs.k)
	elseif cs:GetAlpha() > 0 then
		cs:SetAlpha(0)
	end
	-- (the wind of a band running: its snow driven to the left as the cards go, streaks of it)
	local wind = 0
	if self.windT then
		self.windT = self.windT + elapsed
		local u = math.min(1, self.windT / math.max(0.1, self.windDur or 1))
		wind = (1 - u) ^ 2
		if u >= 1 then
			self.windT = nil
		end
	end
	local sn = f.snow
	if sn then
		sn.near.wind = -520 * wind
		sn.far.wind = -260 * wind
	end
	if wind > 0.05 and w.gusts then
		self.gustAcc = (self.gustAcc or 0) + elapsed * 70 * wind
		while self.gustAcc >= 1 do
			self.gustAcc = self.gustAcc - 1
			local y = (math.random() - 0.5) * H * 0.9
			local len = 40 + 90 * math.random() * wind
			w.gusts:Drift(W / 2 + 40, y, SNOW_C, len, 0.45 + 0.4 * math.random(), -(900 + 900 * math.random()) * (0.4 + 0.6 * wind), (math.random() - 0.5) * 60, 0)
		end
	end
	-- (its pieces of ice)
	for _, s in ipairs(w.shards) do
		if s.on then
			s.t = s.t + elapsed
			if s.t >= s.life then
				s.on = nil
				s.tex:Hide()
			else
				s.vy = s.vy - 980 * elapsed
				s.vx = s.vx * math.max(0, 1 - elapsed * 0.6)
				s.x = s.x + s.vx * elapsed
				s.y = s.y + s.vy * elapsed
				s.r = s.r + s.vr * elapsed
				local t = s.tex
				t:ClearAllPoints()
				t:SetPoint("CENTER", w.iceF, "CENTER", s.x, s.y)
				CuratorOctoFull.SetRotation(t, s.r)
				local fade = s.t / s.life
				t:SetAlpha(fade < 0.6 and 1 or (1 - (fade - 0.6) / 0.4))
			end
		end
	end
end

-------------------------------------------------------------------------------
-- (1.15.0, his word of November 11, 21 h 59: « ajoute le thème musical ») The theme of a case, his (art.music: its file
-- in Media; art.musicLength: its seconds): played while its scene is open (the sounds of Curator on), again at its end;
-- hushed while the film of a card plays, again after it; faded out when the window closes. The sounds of the game and
-- his own only, never one made elsewhere.
-- (his word of November 12, 0 h 04: « Winter theme 2, c'est une seconde musique pour l'ouverture des caisses ») Its
-- themes, when it has several (art.music: their files; art.musicLength: their seconds, in the same order): one after the
-- other, each at the end of the one before; each time they start again (the window opened again, after the film of a
-- card), the next of them in turn: all of them heard.
-------------------------------------------------------------------------------
-- (the last of its themes started, by the art of its case: the next one in turn after it)
CR.themeTurn = CR.themeTurn or {}

local function ThemeList(art)
	local list = art and art.music or nil
	if type(list) == "string" then
		list = { list }
	end
	return (type(list) == "table" and CuratorOctoFull.Length(list) > 0) and list or nil
end

function CR:Theme(on)
	local art = on and self.own and self.own.def and self.own.def.art or nil
	local list = ThemeList(art)
	if list and self.theme and self.themeArt == art then
		return
	end
	self:ThemeQuiet(1200)
	if not list or (ns.db and ns.db.mute) or not PlaySoundFile then
		return
	end
	self.themeArt = art
	self:ThemePlay(art, CuratorOctoFull.Mod((CR.themeTurn[art] or 0) , CuratorOctoFull.Length(list)) + 1)
end

-- (its theme i played, the next one at its end while its window is open: a delay of its own, never cut short by the
-- scene)
function CR:ThemePlay(art, i)
	local list = ThemeList(art)
	local lengths = art.musicLength
	local length = tonumber(type(lengths) == "table" and lengths[i] or lengths) or 180
	CR.themeTurn[art] = i
	local ok, willPlay, handle = pcall(PlaySoundFile, MEDIA .. list[i], "SFX")
	if not (ok and willPlay ~= false and handle) then
		self.theme, self.themeArt = nil, nil
		return
	end
	self.theme = handle
	local token = {}
	self.themeToken = token
	ns.Delay(length, function()
		if self.themeToken == token and self.frame and self.frame:IsShown() then
			self:ThemePlay(art, CuratorOctoFull.Mod(i , CuratorOctoFull.Length(list)) + 1)
		end
	end, token)
end

function CR:ThemeQuiet(fade)
	if self.theme and StopSound then
		StopSound(self.theme, fade or 1000)
	end
	self.theme, self.themeArt, self.themeToken = nil, nil, nil
end

-- A rank drawn with the chances of the case.
function CR:Roll()
	-- (1.16.0: the chances of the case shown, its own when it has them)
	local tiers = self.TiersOf(self.own and self.own.key or nil)
	local x = math.random()
	for _, t in ipairs(tiers) do
		if x < t[2] then
			return t[1]
		end
		x = x - t[2]
	end
	return tiers[1][1]
end

-- A card of a rank, at random: one of the case, of that rank (an entry of the case of the month, a creature of the case
-- of the first test; no case yet, or none of it: one of all the albums, of the rarities that rank takes them from).
function CR:Draw(tier)
	local own = self.case and self.case[tier]
	if own and CuratorOctoFull.Length(own) > 0 then
		return own[math.random(CuratorOctoFull.Length(own))]
	end
	local p = Pool(self.SOURCE[tier] or { 6 })
	return p[math.random(CuratorOctoFull.Length(p))]
end

-- Whether the game has an item (a weapon of another time it does not have is never drawn).
local function Exists(id)
	if C_Item and C_Item.DoesItemExistByID then
		local ok, yes = pcall(C_Item.DoesItemExistByID, id)
		return not ok or yes ~= false
	end
	return true
end

-- A weapon of the priceless cards, at random: a line (each as likely as another; line: that one), then one of its
-- versions the game has (class: that version of Atiesh). A copy, its own.
function CR:DrawWeapon(line, class)
	local lines = self.WEAPONS
	-- (1.14.0, the Paladin collection redone: a case with weapons of its own, one of them, each as likely)
	local own = self.own and self.own.def.priceless
	-- (1.15.0: a weapon of its case of its own the game has no item of, Frostmourne: there all the same)
	local ours = {}
	for _, x in ipairs(own or {}) do
		ours[x[1]] = true
	end
	if own and not line then
		local mine = {}
		for _, x in ipairs(own) do
			for i, l in ipairs(lines) do
				for _, w in ipairs(l) do
					if w.id == x[1] then
						mine[CuratorOctoFull.Length(mine) + 1] = { id = w.id, class = w.class, faction = w.faction, line = i }
					end
				end
			end
		end
		if CuratorOctoFull.Length(mine) > 0 then
			return mine[math.random(CuratorOctoFull.Length(mine))]
		end
	end
	for _ = 1, 40 do
		local i = line or math.random(CuratorOctoFull.Length(lines))
		local known = {}
		for _, w in ipairs(lines[i] or {}) do
			if (ours[w.id] or Exists(w.id)) and (not class or w.class == class) then
				known[CuratorOctoFull.Length(known) + 1] = w
			end
		end
		if CuratorOctoFull.Length(known) == 0 and class then
			class = nil
		elseif CuratorOctoFull.Length(known) > 0 then
			local w = known[math.random(CuratorOctoFull.Length(known))]
			return { id = w.id, class = w.class, faction = w.faction, line = i }
		else
			line = nil
		end
	end
	return { id = lines[1][1].id, line = 1 }
end

-- The line of the weapons a word says (sulfuras, atiesh, rang14...: their words, plain), and a class of Atiesh.
function CR:WeaponWord(word)
	for i, l in ipairs(self.WEAPONS) do
		for _, w in ipairs(l.words or {}) do
			if w == word then
				return i
			end
		end
	end
	return nil, self.WEAPON_CLASSES[word]
end

-- A card of a rank drawn for the band: a card of the case (an entry: a spell, a figure, an armour; a creature for the
-- case of the first test); the priceless one, a weapon (its golden card in the band). The card it stops on: the one
-- asked for, when one was (its weapon, its entry).
function CR:Pick(tier, forced)
	local f = forced or {}
	if tier == self.TOP then
		-- (for real: the weapon Cases.lua drew, that very version)
		local w = f.tier == tier and f.weapon
		if w then
			return { tier = tier, weapon = { id = w.id, class = w.class, faction = w.faction, line = w.line }, secret = true }
		end
		return { tier = tier, weapon = self:DrawWeapon(f.line, f.class), secret = true }
	end
	if f.entry and f.tier == tier then
		return { tier = tier, entry = f.entry }
	end
	local x = self:Draw(tier)
	if type(x) == "table" and x.kind then
		return { tier = tier, entry = x }
	end
	return { tier = tier, card = x }
end

-- The name of a card in the language of the game: its entry, its weapon (nil while the game does not know it), its
-- creature.
function CR:PickName(pick)
	if pick.entry then
		return ns.CrateItems:Name(pick.entry)
	elseif pick.weapon then
		return ns.CrateCard.WeaponName(pick.weapon)
	elseif pick.card then
		return C:Name(pick.card)
	end
	return nil
end

-- The game asked for what the cards of the case need (the spells, the pieces of the armours), as the case is shown.
function CR:AskEntries()
	local own = self.own
	if not own then
		return
	end
	for r = 0, self.TOP - 1 do
		for _, e in ipairs(own[r] or {}) do
			ns.CrateItems:Ask(e)
		end
	end
end

-- The game asked for all the weapons (their names, their models), as the case is shown: known by the time one comes.
function CR:AskWeapons()
	for _, l in ipairs(self.WEAPONS) do
		for _, w in ipairs(l) do
			if Exists(w.id) then
				ns.CrateCard.Ask(w.id)
			end
		end
	end
end

-- The word of the condition of a grade (1 to 10).
function CR:Word(g)
	g = tonumber(g) or 1
	for _, step in ipairs(self.CONDITION) do
		if g >= step[1] then
			return step[2]
		end
	end
	return self.CONDITION[CuratorOctoFull.Length(self.CONDITION)][2]
end

-- What a card comes with (a test: nothing kept): its wear (31 October, his word: as the cards of the boosters, never its
-- condition in words: a grade drawn as a case draws it, its marks and its seed, UI/Wear.lua), and its forged finish
-- ("thunder", "titan"; nil: none; finish: that one, for the test); (1.15.0) its frost (frost: that share, true one drawn,
-- false none; nil: as a case of the edition shown draws it).
function CR:Extras(finish, frost)
	local E, W = ns.Expertise, ns.Wear
	local g = (E and E.Draw) and E:Draw() or math.random(1, 10)
	local seed = math.random(1, 999998)
	local wear = W and { g = g, m = W.MarksFor(g, W.Rng(seed + 77)), seed = seed } or nil
	if not finish then
		local r = math.random()
		for _, f in ipairs(self.FINISHES) do
			if r < f[2] then
				finish = f[1]
				break
			end
			r = r - f[2]
		end
	end
	local CS = ns.Cases
	local fz
	if frost == true then
		fz = CS and CS.FrostShare and CS.FrostShare() or 50
	elseif tonumber(frost) then
		fz = math.max(1, math.min(100, math.floor(tonumber(frost))))
	elseif frost == nil then
		local chance = CS and CS.FrostChance and CS:FrostChance(self.CASE)
		fz = (chance and math.random() < chance and CS.FrostShare) and CS.FrostShare() or nil
	end
	return wear, finish, fz
end

-------------------------------------------------------------------------------
-- A card as the case and its band show it (as CS2 shows what a case holds): its ground and the light of its rank
-- rising from its foot, its creature, its edge and the band of colour of its rank; the golden one of the priceless rank,
-- its medal, its question mark.
-------------------------------------------------------------------------------
local function NewTile(parent)
	local t = CreateFrame("Frame", nil, parent)
	t.ground = Tex(t, "BACKGROUND", 0, "CrateTile")
	t.ground:SetAllPoints()
	t.ground:SetTexCoord(0, 0.5, 0, 96 / 256)
	t.light = Tex(t, "BORDER", 0, "CrateTile")
	t.light:SetAllPoints()
	t.light:SetTexCoord(0.5, 1, 0, 96 / 256)
	t.gold = Tex(t, "BORDER", 1, "CrateTile")
	t.gold:SetAllPoints()
	t.gold:SetTexCoord(0, 0.5, 128 / 256, 224 / 256)
	-- (1.14.0, the Paladin collection redone) a card with its picture: the part of it the case shows, all the tile, the
	-- light of its rank rising over it
	t.art = t:CreateTexture(nil, "BORDER")
	t.art:SetPoint("TOPLEFT", 1, -1)
	t.art:SetPoint("BOTTOMRIGHT", -1, 1)
	t.art:Hide()
	-- (1.16.0, the Weapon Case Classic) a weapon: lying over the ground of the tile and the light of its rank
	t.arm = t:CreateTexture(nil, "ARTWORK", nil, -1)
	t.arm:SetPoint("TOPLEFT", 2, -2)
	t.arm:SetPoint("BOTTOMRIGHT", -2, 2)
	t.arm:Hide()
	-- (its creature in a medallion: its portrait cut round, a halo of its rank behind it, a ring of its rank round it)
	t.halo = Tex(t, "BORDER", 2, "Glow", "ADD")
	t.halo:SetPoint("CENTER", 0, 3)
	t.pic = t:CreateTexture(nil, "ARTWORK", nil, 0)
	t.pic:SetPoint("CENTER", 0, 3)
	t.round = CuratorOctoFull.CreateMaskTexture(t)
	t.round:SetTexture(MEDIA .. "CircleMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
	t.round:SetPoint("CENTER", t.pic, "CENTER")
	CuratorOctoFull.AddMaskTexture(t.pic, t.round)
	t.icon = t:CreateTexture(nil, "ARTWORK", nil, 1)
	t.icon:SetPoint("CENTER", 0, 3)
	t.ring = Tex(t, "ARTWORK", 3, "IconRing")
	t.ring:SetPoint("CENTER", 0, 3)
	CuratorOctoFull.SetDesaturated(t.ring, true)
	t.medal = Tex(t, "ARTWORK", 2, "AchMedal")
	t.medal:SetPoint("CENTER", 0, 1)
	t.q = Text(t, 22, "THICKOUTLINE")
	t.q:SetPoint("CENTER", 0, 1)
	t.q:SetText("?")
	t.q:SetTextColor(1, 0.95, 0.72)
	-- (31 October, his word: in the band, no more the cards to come: their rank only, its colour behind a question mark)
	t.blind = t:CreateTexture(nil, "BACKGROUND", nil, 2)
	t.blind:SetPoint("TOPLEFT", 1, -1)
	t.blind:SetPoint("BOTTOMRIGHT", -1, 1)
	t.blind:Hide()
	t.edge = Tex(t, "OVERLAY", 0, "CrateTile")
	t.edge:SetAllPoints()
	t.edge:SetTexCoord(0.5, 1, 128 / 256, 224 / 256)
	t.bar = t:CreateTexture(nil, "OVERLAY", nil, 1)
	t.bar:SetPoint("BOTTOMLEFT")
	t.bar:SetPoint("BOTTOMRIGHT")
	t.bar:SetHeight(3)
	return t
end

-- (1.15.0, his word: the animations of the openings far better) A card of a band smeared by its speed, as the eye sees
-- a card going by fast: the light of its rank drawn out over the gaps on each side, its question mark doubled on each
-- side, fainter, without its outline (CR:Smear). Nothing of it until the band runs.
local function NewSmear(t)
	t.wash = Tex(t, "OVERLAY", 6, "CardGlow", "ADD")
	t.wash:SetPoint("CENTER")
	t.wash:SetAlpha(0)
	t.ghosts = {}
	for i = 1, 4 do
		local g = t:CreateFontString(nil, "OVERLAY")
		ns.SetFont(g, 22, "")
		g:SetText("?")
		g:SetAlpha(0)
		g:Hide()
		t.ghosts[i] = g
	end
end

-- its question mark doubled (as large, as coloured), when it shows one
local function DressGhosts(t, size, col)
	if not t.ghosts then
		return
	end
	for _, g in ipairs(t.ghosts) do
		if size then
			ns.SetFont(g, size, "")
			g:SetTextColor(col[1], col[2], col[3])
			g:SetAlpha(0)
			g:Show()
		else
			g:Hide()
		end
	end
end

local function DressTile(t, pick, w, h, blind)
	CuratorOctoFull.SetSize(t, w, h)
	t.sw, t.sh, t.haloS = w, h, nil
	local col = Colour(pick.tier)
	if t.wash then
		CuratorOctoFull.SetSize(t.wash, w * 1.75, h * 0.92)
		t.wash:SetVertexColor(col[1] * 0.75 + 0.25, col[2] * 0.75 + 0.25, col[3] * 0.75 + 0.25)
		t.wash:SetAlpha(0)
		t.q:SetAlpha(1)
	end
	CuratorOctoFull.ColorTexture(t.bar, col[1], col[2], col[3], 1)
	t.bar:SetHeight(math.max(3, math.floor(h / 32)))
	local secret = pick.secret and true or false
	t.light:SetDrawLayer("BORDER")
	t.blind:Hide()
	t.q:SetPoint("CENTER", 0, 1)
	t.q:SetTextColor(1, 0.95, 0.72)
	-- (31 October, his word: a card of the band, blind: its rank only, its colour behind, a question mark; more tension.
	-- The priceless one as it was: gold, its medal, its question mark)
	if blind and not secret then
		t.gold:Hide()
		t.medal:Hide()
		t.art:Hide()
		t.arm:Hide()
		t.pic:Hide()
		t.icon:Hide()
		t.ring:Hide()
		CuratorOctoFull.ColorTexture(t.blind, col[1] * 0.42, col[2] * 0.42, col[3] * 0.42, 1)
		t.blind:Show()
		t.light:Show()
		t.light:SetVertexColor(col[1], col[2], col[3], 0.95)
		t.halo:Show()
		CuratorOctoFull.SetSize(t.halo, h * 1.1, h * 1.1)
		t.haloS = h * 1.1
		t.halo:SetVertexColor(col[1], col[2], col[3], 0.55)
		t.q:Show()
		local size = math.max(16, math.floor(h * 0.5))
		ns.SetFont(t.q, size, "THICKOUTLINE")
		t.q:SetPoint("CENTER", 0, 2)
		local ink = { math.min(1, 0.74 + col[1] * 0.26), math.min(1, 0.74 + col[2] * 0.26), math.min(1, 0.74 + col[3] * 0.26) }
		t.q:SetTextColor(ink[1], ink[2], ink[3])
		DressGhosts(t, size, ink)
		return
	end
	CuratorOctoFull.SetShown(t.gold, secret)
	CuratorOctoFull.SetShown(t.medal, secret)
	CuratorOctoFull.SetShown(t.q, secret)
	t.art:Hide()
	t.arm:Hide()
	CuratorOctoFull.SetShown(t.light, not secret)
	CuratorOctoFull.SetShown(t.halo, not secret)
	CuratorOctoFull.SetShown(t.ring, not secret)
	if secret then
		t.pic:Hide()
		t.icon:Hide()
		local m = h * 0.92
		CuratorOctoFull.SetSize(t.medal, m, m)
		ns.SetFont(t.q, math.max(14, h * 0.30), "THICKOUTLINE")
		DressGhosts(t, math.max(14, h * 0.30), { 1, 0.95, 0.72 })
		return
	end
	DressGhosts(t, nil)
	t.light:SetVertexColor(col[1], col[2], col[3], 0.62)
	local s = math.floor(h * 0.74)
	CuratorOctoFull.SetSize(t.pic, s, s)
	CuratorOctoFull.SetSize(t.round, s, s)
	CuratorOctoFull.SetSize(t.halo, s * 1.7, s * 1.7)
	t.halo:SetVertexColor(col[1], col[2], col[3], 0.4)
	CuratorOctoFull.SetSize(t.ring, s * 1.16, s * 1.16)
	t.ring:SetVertexColor(math.min(1, col[1] * 1.25 + 0.15), math.min(1, col[2] * 1.25 + 0.15), math.min(1, col[3] * 1.25 + 0.15), 0.95)
	-- (a card of the case of the month: its picture; a figure, its portrait; a spell, an armour, its icon cut round)
	local e = pick.entry
	if e then
		local CI = ns.CrateItems
		-- (1.16.0: a weapon, lying in the tile)
		if e.tilePic then
			t.arm:SetTexture(MEDIA .. e.tilePic)
			t.arm:SetTexCoord(CI.ArmsTileCoords(w - 4, h - 4))
			t.arm:Show()
			t.pic:Hide()
			t.icon:Hide()
			t.halo:Hide()
			t.ring:Hide()
			t.light:SetVertexColor(col[1], col[2], col[3], 0.7)
			return
		end
		local art = CI:Pic(e)
		if art then
            -- The 1.12 client can draw equal-layer textures in either order.
            t.light:SetDrawLayer("ARTWORK")
			t.art:SetTexture(art)
			t.art:SetTexCoord(CI.TileCoords(e.tile, w, h, e.kind == "spell"))
			t.art:Show()
			t.pic:Hide()
			t.icon:Hide()
			t.halo:Hide()
			t.ring:Hide()
			t.light:SetVertexColor(col[1], col[2], col[3], 0.55)
			return
		end
		if e.kind == "npc" and Portrait(t.pic, e.display, s, s) then
			t.pic:Show()
		else
			-- (a figure without its portrait: the light of the paladins)
			t.pic:SetTexture(ns.CrateItems:Icon(e) or (e.kind == "npc" and "Interface\\Icons\\Spell_Holy_HolyBolt") or "Interface\\Icons\\INV_Misc_QuestionMark")
			t.pic:SetTexCoord(0.07, 0.93, 0.07, 0.93)
			t.pic:Show()
		end
		t.icon:Hide()
		return
	end
	local card = pick.card
	if Portrait(t.pic, card.display, s, s) then
		t.pic:Show()
		t.icon:Hide()
	else
		-- (no creature to show: the emblem of its album)
		t.pic:Hide()
		t.icon:SetTexture(MEDIA .. ((card.series and card.series.set) or "SetElwynn"))
		CuratorOctoFull.SetSize(t.icon, s * 0.78, s * 0.78)
		t.icon:Show()
	end
end

-------------------------------------------------------------------------------
-- The scene
-------------------------------------------------------------------------------
function CR:Build()
	if self.frame then
		return self.frame
	end
	self.STEP = self.W + self.GAP
	local f = CreateFrame("Frame", "CuratorCrate", UIParent)
	f:SetAllPoints(UIParent)
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:Hide()
	tinsert(UISpecialFrames, "CuratorCrate")
	CuratorOctoFull.SetScript(f, "OnHide", function()
		CR:Stop()
		CR:CloseInspect(true)
		-- (1.15.0: the theme of its case, faded out)
		CR:ThemeQuiet(1500)
		CR.state = nil
		-- (for real: a window closed before its card came out, its card said in the chat; it is kept)
		CR:Told()
	end)
	self.frame = f
	f.tiles, f.items = {}, {}
	-- the room: a hall in the blur, darker at its edges, a light falling on the case
	f.room = Tex(f, "BACKGROUND", -8, "CrateRoom")
	f.room:SetAllPoints()
	f.bg = f:CreateTexture(nil, "BACKGROUND", nil, -7)
	f.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(f.bg, 0.01, 0.01, 0.015, 0.5)
	f.vig = Tex(f, "BACKGROUND", -6, "Vignette")
	f.vig:SetAllPoints()
	f.vig:SetVertexColor(0, 0, 0, 1)
	f.spot = Tex(f, "BACKGROUND", -5, "Spotlight", "ADD")
	f.spot:SetVertexColor(1, 0.9, 0.7, 0.16)

	-- the case, its light when it opens, the glints of its latches, the light out of its seam, its dust of gold
	local case = ns.CrateBox.New(f, self.CASE_BASE)
	case:SetFrameLevel(f:GetFrameLevel() + 5)
	case:Paint()
	case:SetIdle(true)
	case:SetDraggable(true)
	f.case = case
	f.halo = Tex(f, "BACKGROUND", -4, "Glow", "ADD")
	f.halo:SetVertexColor(1, 0.82, 0.5, 1)
	f.halo:SetAlpha(0)
	local fx = CreateFrame("Frame", nil, f)
	fx:SetAllPoints()
	fx:SetFrameLevel(f:GetFrameLevel() + 12)
	f.fx = fx
	f.flare = Tex(fx, "OVERLAY", 0, "Flare", "ADD")
	f.flare:SetVertexColor(1, 0.86, 0.55, 1)
	f.flare:SetAlpha(0)
	f.sparks = {}
	for i = 1, 2 do
		local sp = Tex(fx, "OVERLAY", 1, "Twinkle", "ADD")
		sp:SetVertexColor(1, 0.9, 0.6, 1)
		sp:SetAlpha(0)
		f.sparks[i] = sp
	end
	f.dust = {}
	for i = 1, self.DUST do
		local d = Tex(fx, "OVERLAY", 2, (CuratorOctoFull.Mod(i , 3) == 0) and "Twinkle" or "Spark", "ADD")
		d:SetVertexColor(1, 0.84, 0.48, 1)
		d:SetAlpha(0)
		f.dust[i] = { tex = d, phase = (i - 1) / self.DUST, cycle = -1 }
	end
	f.hint = Text(fx, 11)
	f.hint:SetTextColor(0.62, 0.62, 0.66)
	f.hint:SetText(L["Turn it with the mouse."])
	-- (1.14.0, after its first test) the puffs of dust where the case lands; the sparks it goes into as it vanishes
	f.puffs = {}
	for i = 1, self.PUFFS do
		local p = Tex(fx, "ARTWORK", 0, "Puff")
		p:SetVertexColor(0.78, 0.72, 0.62, 1)
		p:SetAlpha(0)
		f.puffs[i] = p
	end
	f.motes = {}
	for i = 1, self.MOTES do
		local m = Tex(fx, "OVERLAY", 3, (CuratorOctoFull.Mod(i , 3) == 0) and "Twinkle" or "Spark", "ADD")
		m:SetVertexColor(1, 0.86, 0.5, 1)
		m:SetAlpha(0)
		f.motes[i] = m
	end
	f.vring = Tex(fx, "OVERLAY", 4, "Ring", "ADD")
	f.vring:SetVertexColor(1, 0.86, 0.5, 1)
	f.vring:SetAlpha(0)

	-- what it holds: a band of the dark of the room, its words, its cards
	local panel = CreateFrame("Frame", nil, f)
	panel:SetFrameLevel(f:GetFrameLevel() + 3)
	f.panel = panel
	panel.bg = panel:CreateTexture(nil, "BACKGROUND")
	panel.bg:SetAllPoints()
	S.Solid(panel.bg, BAND[1], BAND[2], BAND[3], 0.94)
	for _, side in ipairs({ "TOP", "BOTTOM" }) do
		local line = panel:CreateTexture(nil, "BORDER")
		line:SetPoint(side .. "LEFT")
		line:SetPoint(side .. "RIGHT")
		line:SetHeight(1)
		CuratorOctoFull.ColorTexture(line, GOLD[1], GOLD[2], GOLD[3], side == "TOP" and 0.4 or 0.2)
	end
	panel.head = Text(panel, 13)
	panel.head:SetPoint("TOPLEFT", panel, "TOPLEFT", 24, -12)
	panel.head:SetTextColor(0.85, 0.85, 0.88)
	panel.head:SetText(L["Contains one of the following:"])
	panel.inspect = Text(panel, 11)
	panel.inspect:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -24, -14)
	panel.inspect:SetTextColor(0.6, 0.6, 0.64)
	panel.inspect:SetText(L["Click a card to inspect it."])
	-- (its rows scrolled with the wheel, a bar on its right)
	panel.track = panel:CreateTexture(nil, "BORDER")
	CuratorOctoFull.ColorTexture(panel.track, 1, 1, 1, 0.08)
	panel.track:Hide()
	panel.thumb = panel:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.ColorTexture(panel.thumb, GOLD[1], GOLD[2], GOLD[3], 0.7)
	panel.thumb:Hide()
	panel:EnableMouseWheel(true)
	CuratorOctoFull.SetScript(panel, "OnMouseWheel", function(_, delta)
		if CR.state == "case" then
			CR:ScrollItems(delta > 0 and -1 or 1)
		end
	end)

	-- the band, and the window the cards run in
	local band = CreateFrame("Frame", nil, f)
	band:SetFrameLevel(f:GetFrameLevel() + 2)
	band:Hide()
	f.band = band
	band.bg = band:CreateTexture(nil, "BACKGROUND")
	band.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(band.bg, BAND[1], BAND[2], BAND[3], 0.94)
	for _, side in ipairs({ "TOP", "BOTTOM" }) do
		local line = band:CreateTexture(nil, "BORDER")
		line:SetPoint(side .. "LEFT")
		line:SetPoint(side .. "RIGHT")
		line:SetHeight(1)
		CuratorOctoFull.ColorTexture(line, GOLD[1], GOLD[2], GOLD[3], 0.4)
	end
	local clip = CreateFrame("Frame", nil, band)
	clip:SetPoint("TOPLEFT", 0, -1)
	clip:SetPoint("BOTTOMRIGHT", 0, 1)
	CuratorOctoFull.SetClipsChildren(clip, true)
	f.clip = clip
	local strip = CreateFrame("Frame", nil, clip)
	CuratorOctoFull.SetSize(strip, self.CARDS * self.STEP, self.H)
	f.strip = strip

	-- over the cards: the shadows of its two ends, the mark and its light, a gem at each end of it
	local over = CreateFrame("Frame", nil, band)
	over:SetAllPoints(clip)
	over:SetFrameLevel(band:GetFrameLevel() + 40)
	f.over = over
	for _, side in ipairs({ "LEFT", "RIGHT" }) do
		local t = over:CreateTexture(nil, "ARTWORK")
		t:SetTexture(MEDIA .. "FadeMask")
		t:SetVertexColor(BAND[1], BAND[2], BAND[3], 1)
		t:SetPoint("TOP" .. side)
		t:SetPoint("BOTTOM" .. side)
		t:SetWidth(170)
		-- (FadeMask: clear on its left, solid on its right; turned over for the left end)
		if side == "LEFT" then
			t:SetTexCoord(1, 0, 0, 1)
		end
	end
	f.markGlow = Tex(over, "OVERLAY", 0, "Beam", "ADD")
	f.markGlow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 1)
	f.markGlow:SetAlpha(0.75)
	f.markGlow:SetWidth(36)
	f.markGlow:SetPoint("TOP", over, "TOP", 0, 16)
	f.markGlow:SetPoint("BOTTOM", over, "BOTTOM", 0, -16)
	f.mark = over:CreateTexture(nil, "OVERLAY", nil, 1)
	CuratorOctoFull.ColorTexture(f.mark, GOLD[1], GOLD[2], GOLD[3], 0.95)
	f.mark:SetWidth(3)
	f.mark:SetPoint("TOP", over, "TOP", 0, 10)
	f.mark:SetPoint("BOTTOM", over, "BOTTOM", 0, -10)
	f.gems = {}
	for _, side in ipairs({ "TOP", "BOTTOM" }) do
		local g = over:CreateTexture(nil, "OVERLAY", nil, 2)
		CuratorOctoFull.ColorTexture(g, GOLD[1], GOLD[2], GOLD[3], 1)
		CuratorOctoFull.SetSize(g, 11, 11)
		CuratorOctoFull.SetRotation(g, math.pi / 4)
		g:SetPoint("CENTER", f.mark, side, 0, 0)
		-- (1.15.0: a spark on each gem as a card passes under the mark)
		local sp = Tex(over, "OVERLAY", 3, "Twinkle", "ADD")
		sp:SetPoint("CENTER", g, "CENTER")
		CuratorOctoFull.SetSize(sp, 34, 34)
		sp:SetVertexColor(1, 0.9, 0.6)
		sp:SetAlpha(0)
		f.gems[CuratorOctoFull.Length(f.gems) + 1] = sp
	end
	-- (1.15.0, his word: the effects of the openings far better) The pieces of what bursts out over the case and its
	-- bands (CR:BuildFx): its lid opening, the card a band stops on; over the cards of the bands, under the dark of their
	-- ends and their marks, under what comes out of them.
	f.stage = self:BuildFx({}, f, f:GetFrameLevel() + 16, f:GetFrameLevel() + 19, 2)

	-- at the top: its title and what it is
	f.title = Text(f, 28, "OUTLINE")
	f.title:SetTextColor(1, 0.82, 0.3)
	f.sub = Text(f, 13)
	f.sub:SetPoint("TOP", f.title, "BOTTOM", 0, -8)
	f.sub:SetTextColor(0.78, 0.78, 0.82)

	-- at the foot: the button that opens the case, the one that closes the scene
	local bar = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(bar, 396, 30)
	bar:SetFrameLevel(f:GetFrameLevel() + 10)
	f.buttons = bar
	-- (1.15.0, his word: how many cases at once, one to five, the arrows on each side of the button)
	f.less = S.Arrow(bar, -1, 22)
	f.less:SetPoint("LEFT", bar, "LEFT", 0, 0)
	CuratorOctoFull.SetScript(f.less, "OnClick", function()
		CR:StepAtOnce(IsShiftKeyDown() and -CR.AT_ONCE or -1)
	end)
	f.open = S.Button(bar, L["Open the case"], 196, 30)
	f.open:SetPoint("LEFT", f.less, "RIGHT", 2, 0)
	CuratorOctoFull.SetScript(f.open, "OnClick", function()
		CR:Open()
	end)
	f.more = S.Arrow(bar, 1, 22)
	f.more:SetPoint("LEFT", f.open, "RIGHT", 2, 0)
	CuratorOctoFull.SetScript(f.more, "OnClick", function()
		CR:StepAtOnce(IsShiftKeyDown() and CR.AT_ONCE or 1)
	end)
	for _, b in ipairs({ f.less, f.more }) do
		CuratorOctoFull.SetScript(b, "OnEnter", function(self)
			CR:CountTip(self)
		end)
		CuratorOctoFull.SetScript(b, "OnLeave", function()
			GameTooltip:Hide()
		end)
		if b.SetMotionScriptsWhileDisabled then
			CuratorOctoFull.SetMotionScriptsWhileDisabled(b, true)
		end
	end
	-- (1.15.0, his word: the quick opening, two seconds; kept)
	f.fast = S.Check(f, L["Quick opening (2 seconds)"])
	f.fast:SetFrameLevel(f:GetFrameLevel() + 10)
	f.fast:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 28, 26)
	CuratorOctoFull.SetScript(f.fast, "OnClick", function(b)
		if ns.db then
			ns.db.caseFast = b:GetChecked() and true or nil
		end
		ns.Play(ns.SND.click)
	end)
	CuratorOctoFull.SetScript(f.fast, "OnEnter", function(b)
		GameTooltip:SetOwner(b, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Quick opening (2 seconds)"], 1, 1, 1)
		GameTooltip:AddLine(L["The bands run two seconds, the cards come out at once."], 0.85, 0.85, 0.85, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(f.fast, "OnLeave", function()
		GameTooltip:Hide()
	end)
	f.quit = S.Button(bar, L["Close"], 140, 30)
	f.quit:SetPoint("RIGHT", bar, "RIGHT", 0, 0)
	CuratorOctoFull.SetScript(f.quit, "OnClick", function()
		f:Hide()
	end)
	-- (1.14.0, for real) the key of the edition bought (a first click arms it, a second one buys it), between them; what
	-- the case can do now under them; their words under the mouse
	f.key = S.Button(bar, "", 220, 30)
	f.key:SetPoint("LEFT", f.more, "RIGHT", 10, 0)
	CuratorOctoFull.SetScript(f.key, "OnClick", function()
		CR:KeyClick()
	end)
	CuratorOctoFull.SetScript(f.key, "OnEnter", function(b)
		CR:KeyTip(b)
	end)
	CuratorOctoFull.SetScript(f.key, "OnLeave", function()
		GameTooltip:Hide()
	end)
	f.batchButtons = {}
	local previous = f.open
	for _, count in ipairs({ 5, 10, 20 }) do
		local quantity = count
		local b = S.Button(bar, quantity .. "×", 58, 30)
		b:SetPoint("LEFT", previous, "RIGHT", 8, 0)
		CuratorOctoFull.SetScript(b, "OnClick", function() CR:StartBatch(quantity) end)
		CuratorOctoFull.SetScript(b, "OnEnter", function(self) CR:OpenTip(self, quantity) end)
		CuratorOctoFull.SetScript(b, "OnLeave", function() GameTooltip:Hide() end)
		f.batchButtons[quantity] = b
		previous = b
	end
	f.key:ClearAllPoints()
	f.key:SetPoint("LEFT", previous, "RIGHT", 12, 0)
	f.key:SetWidth(174)
	f.key:Hide()
	local status = CreateFrame("Frame", nil, f)
	status:SetAllPoints(f)
	status:SetFrameLevel(f:GetFrameLevel() + 65)
	f.batchStatus = Text(status, 14, "OUTLINE")
	f.batchStatus:SetPoint("TOP", f.sub, "BOTTOM", 0, -5)
	f.batchStatus:SetTextColor(1, 0.84, 0.26)
	f.batchStatus:Hide()
	CuratorOctoFull.SetScript(f.open, "OnEnter", function(b)
		CR:OpenTip(b)
	end)
	CuratorOctoFull.SetScript(f.open, "OnLeave", function()
		GameTooltip:Hide()
	end)
	f.why = Text(bar, 12)
	f.why:SetPoint("TOP", bar, "BOTTOM", 0, -10)
	f.why:SetWidth(640)
	f.why:SetTextColor(0.78, 0.74, 0.62)
	f.why:Hide()

	-- what comes out: the dark over the band, the light behind the card, the card, its words, the bar of its condition,
	-- the buttons
	local rv = CreateFrame("Frame", nil, f)
	rv:SetAllPoints()
	rv:SetFrameLevel(f:GetFrameLevel() + 60)
	rv:Hide()
	f.reveal = rv
	rv.dim = rv:CreateTexture(nil, "BACKGROUND")
	rv.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(rv.dim, 0, 0, 0, 0.78)
	rv.glow = Tex(rv, "BORDER", 0, "Glow", "ADD")
	CuratorOctoFull.SetSize(rv.glow, 760, 760)
	rv.rays = Tex(rv, "BORDER", 1, "Rays", "ADD")
	CuratorOctoFull.SetSize(rv.rays, 680, 680)
	rv.flash = Tex(rv, "OVERLAY", 7, "Glow", "ADD")
	CuratorOctoFull.SetSize(rv.flash, 900, 900)
	rv.ring = Tex(rv, "OVERLAY", 6, "Ring", "ADD")
	rv.card = ns.CrateCard.New(rv, self.CARD_W)
	rv.card:SetFrameLevel(rv:GetFrameLevel() + 5)
	-- (1.14.0) the coming of a forged card, as in the boosters (UI/Booster.lua: Thunderstrike; UI/Forge.lua: TitanStrike):
	-- behind the card, the light of the prism and its pillar; over it, the lightning, its bolts, the waves, the shards,
	-- the sparks; over everything, the flash and the light along the edges of the screen (CR:BuildFx)
	self:BuildFx(rv, rv, rv:GetFrameLevel() + 2, rv:GetFrameLevel() + 30)
	local words = CreateFrame("Frame", nil, rv)
	words:SetAllPoints()
	words:SetFrameLevel(rv:GetFrameLevel() + 40)
	rv.words = words
	rv.name = Text(words, 22, "OUTLINE")
	rv.rank = Text(words, 14, "OUTLINE")
	rv.rank:SetPoint("TOP", rv.name, "BOTTOM", 0, -6)
	rv.extra = Text(words, 15, "OUTLINE")
	rv.extra:SetPoint("TOP", rv.rank, "BOTTOM", 0, -10)
	-- (31 October, his word: no more the bar of the five conditions; its condition shows on the card, its wear)
	rv.note = Text(words, 11)
	rv.note:SetPoint("TOP", rv.extra, "BOTTOM", 0, -12)
	rv.note:SetTextColor(0.66, 0.66, 0.7)
	rv.again = S.Button(words, L["Open another case"], 220, 28)
	rv.again:SetPoint("TOP", rv.note, "BOTTOM", 0, -20)
	CuratorOctoFull.SetScript(rv.again, "OnClick", function()
		CR:Back()
	end)
	-- (1.14.0) the card that came out inspected: large, turned in the hand to its back (a click on it does it too)
	rv.inspect = S.Button(words, L["Inspect"], 140, 28)
	rv.inspect:SetPoint("RIGHT", rv.again, "LEFT", -12, 0)
	CuratorOctoFull.SetScript(rv.inspect, "OnClick", function()
		CR:Inspect(CR.win)
	end)
	rv.close = S.Button(words, L["Close"], 140, 28)
	rv.close:SetPoint("LEFT", rv.again, "RIGHT", 12, 0)
	CuratorOctoFull.SetScript(rv.close, "OnClick", function()
		f:Hide()
	end)
	-- (1.15.3, his words of November 23: Second Chance made a talent to use) under them, while a use of it is left: the card
	-- that came out drawn again, a new one in its place (CR:Second)
	rv.second = S.Button(words, L["Second Chance"], 220, 28)
	rv.second:SetPoint("TOP", rv.again, "BOTTOM", 0, -10)
	CuratorOctoFull.SetScript(rv.second, "OnClick", function()
		CR:Second()
	end)
	CuratorOctoFull.SetScript(rv.second, "OnEnter", function(b)
		CR:SecondTip(b)
	end)
	CuratorOctoFull.SetScript(rv.second, "OnLeave", function()
		GameTooltip:Hide()
	end)
	rv.second:Hide()
	rv.card:EnableMouse(true)
	CuratorOctoFull.SetScript(rv.card, "OnMouseUp", function(_, button)
		if button == "LeftButton" and rv.inspect:IsVisible() and rv.inspect:GetAlpha() > 0.5 then
			CR:Inspect(CR.win)
		end
	end)
	-- (its rays turn; the light of the prism behind a titanforged card turns; the card shakes as lightning strikes it)
	CuratorOctoFull.SetScript(rv, "OnUpdate", function(_, elapsed)
		rv.spin = (rv.spin or 0) + elapsed * 0.22
		CuratorOctoFull.SetRotation(rv.rays, rv.spin)
		CR:FxTick(elapsed)
	end)
	-- a card inspected (of the case, or the one that came out): the dark, its light, the card held in the hand (dragged it
	-- turns all the way round to its back, a click on it turns it over, the wheel brings it closer: UI/Inspect.lua), its
	-- words; Back, and it goes
	local ins = CreateFrame("Frame", nil, f)
	ins:SetAllPoints()
	ins:SetFrameLevel(f:GetFrameLevel() + 80)
	ins:EnableMouse(true)
	ins:Hide()
	f.inspect = ins
	-- (31 October, his word: no words over one another: a room of its own, the hall in the dark, nothing of what is behind
	-- it seen through)
	ins.room = Tex(ins, "BACKGROUND", -8, "CrateRoom")
	ins.room:SetAllPoints()
	ins.dim = ins:CreateTexture(nil, "BACKGROUND", nil, -7)
	ins.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(ins.dim, 0, 0, 0, 0.82)
	ins.vig = Tex(ins, "BACKGROUND", -6, "Vignette")
	ins.vig:SetAllPoints()
	ins.vig:SetVertexColor(0, 0, 0, 1)
	ins.glow = Tex(ins, "BORDER", 0, "Glow", "ADD")
	CuratorOctoFull.SetSize(ins.glow, 700, 700)
	-- (where it is held: a point placed by the layout; on it, without an offset, the frame scaled for the zoom, the card in it)
	ins.spot = CreateFrame("Frame", nil, ins)
	CuratorOctoFull.SetSize(ins.spot, 1, 1)
	ins.holder = CreateFrame("Frame", nil, ins.spot)
	CuratorOctoFull.SetSize(ins.holder, 1, 1)
	ins.holder:SetPoint("CENTER", ins.spot, "CENTER")
	ins.holder:SetFrameLevel(ins:GetFrameLevel() + 2)
	ins.card = ns.CrateCard.New(ins.holder, self.CARD_W)
	ins.card:SetFrameLevel(ins:GetFrameLevel() + 5)
	-- (1.15.0, his word: as close as one wants, toward the point under the mouse; the left button moves it, the right one
	-- turns it, a double click shows it whole: UI/Inspect.lua, deep)
	if ns.Inspect then
		ns.Inspect:Attach(ins.card, ins.holder, { zoom = { 1, 5, 1 }, lean = false, deep = true })
	end
	CuratorOctoFull.SetScript(ins, "OnMouseDown", function(_, button)
		if ns.Inspect and ins.card.turn then
			ns.Inspect:Grab(ins.card, button)
		end
	end)
	CuratorOctoFull.SetScript(ins, "OnMouseUp", function(_, button)
		if ns.Inspect and ins.card.turn then
			ns.Inspect:Release(ins.card, button)
		end
	end)
	local iw = CreateFrame("Frame", nil, ins)
	iw:SetAllPoints()
	iw:SetFrameLevel(ins:GetFrameLevel() + 40)
	ins.words = iw
	ins.name = Text(iw, 22, "OUTLINE")
	ins.rank = Text(iw, 14, "OUTLINE")
	ins.rank:SetPoint("TOP", ins.name, "BOTTOM", 0, -6)
	ins.extra = Text(iw, 14, "OUTLINE")
	ins.extra:SetPoint("TOP", ins.rank, "BOTTOM", 0, -8)
	ins.from = Text(iw, 12)
	ins.from:SetPoint("TOP", ins.extra, "BOTTOM", 0, -8)
	ins.from:SetTextColor(0.7, 0.7, 0.74)
	ins.from:SetWidth(420)
	ins.hint = Text(iw, 11)
	ins.hint:SetPoint("TOP", ins.from, "BOTTOM", 0, -16)
	ins.hint:SetTextColor(0.55, 0.55, 0.6)
	ins.hint:SetText(L["Wheel: closer · Left button: move it · Right button: turn it · Double click: the whole card"])
	-- (1 November, his word: « si on appuie sur un endroit où y'a pas de bouton, ça ferme le sous menu. J'aimerai un
	-- "Retour" »: a click beside the card does nothing any more; Back under its words, the one way back)
	ins.back = S.Button(ins, L["Back"], 150, 26)
	ins.back:SetPoint("TOP", ins.hint, "BOTTOM", 0, -12)
	ins.back:SetFrameLevel(ins:GetFrameLevel() + 45)
	CuratorOctoFull.SetScript(ins.back, "OnClick", function()
		ns.Play(ns.SND.close)
		CR:CloseInspect()
	end)
	ins:EnableMouseWheel(true)
	CuratorOctoFull.SetScript(ins, "OnMouseWheel", function(_, delta)
		if ns.Inspect and ins.card.turn then
			ns.Inspect:Zoom(ins.card, delta)
		end
	end)
	CuratorOctoFull.SetScript(ins, "OnUpdate", function(_, elapsed)
		if ns.Inspect and ins.card.turn then
			ns.Inspect:Update(ins.card, elapsed)
			-- (31 October, his word: no words over one another; the card brought closer, its words step aside under it)
			local z = ins.card.turn.zoom or 1
			ins.words:SetAlpha(1 - math.max(0, math.min(1, (z - 1.02) / 0.12)))
			-- (1.15.0, his word of November 11: « c'est moche »: brought closer, Back goes down to the foot of the screen, out
			-- of the middle of the card; back where it was once the card is at rest)
			local low = z > 1.02
			if low ~= (ins.backLow or false) then
				ins.backLow = low
				local b = ins.back
				if low then
					ins.backHome = { b:GetPoint(1) }
					b:ClearAllPoints()
					b:SetPoint("BOTTOM", ins, "BOTTOM", 0, 28)
				elseif ins.backHome and ins.backHome[1] then
					local h = ins.backHome
					b:ClearAllPoints()
					b:SetPoint(h[1], h[2], h[3], h[4], h[5])
				end
			end
		end
	end)

	-- (the light out of the case, breathing while it is open; its dust. 1.15.0: the marks lit as the cards pass, the
	-- pieces of what bursts out over the case and its bands, the light of a rare card that came out)
	CuratorOctoFull.SetScript(f, "OnUpdate", function(_, elapsed)
		CR:Breathe(elapsed)
		CR:Pulse(elapsed)
		CR:FxTick(elapsed, f.stage)
		-- (1.15.0: the snow of a case of the Winter Veil)
		CR:Winter(elapsed)
	end)
	return f
end

-- The places on this screen. The band as wide as the screen allows, its cards on both sides of the mark (CR.FROM, the
-- one under the mark at first; CR.WIN, the one it stops on: as many after it as before the first); what the case holds
-- as wide, in its place; above them the case, as large as the height of the screen allows; the title at the top, the
-- buttons at the foot.
function CR:Layout()
	local f = self.frame
	-- (a screen lower than 768 points, its interface large: the scene made smaller, laid out as on 768)
	local uw, uh = UIParent:GetWidth() or 1024, UIParent:GetHeight() or 768
	local fs = math.min(1, uh / 768)
	f:SetScale(fs)
	local sw, sh = uw / fs, uh / fs
	local k = math.max(1, math.min(1.4, sh / 768))
	-- (the room the rest takes besides the case and what it holds: 214, the title at the top and its words, the buttons
	-- and the margin at the foot, the least of the gaps; for real, the line under the buttons too)
	local rest = 226 + ((self.real or self.souv) and 62 or 0)
	local bw = math.floor(math.min(self.MAX_W, math.max(600, sw - 160)))
	local bh = self.H + 30
	self.bandW = bw
	-- (the cards needed on one side of the mark to fill half of the band)
	local half = math.ceil((bw / 2 + self.W / 2) / self.STEP)
	self.FROM = half + 1
	self.WIN = self.CARDS - half
	-- (the room: its picture as wide as the screen, its middle kept)
	local aspect = sw / sh
	local ra = self.roomAspect or 2
	if aspect <= ra then
		f.room:SetTexCoord(0.5 - aspect / (2 * ra), 0.5 + aspect / (2 * ra), 0, 1)
	else
		f.room:SetTexCoord(0, 1, 0.5 - ra / (2 * aspect), 0.5 + ra / (2 * aspect))
	end

	-- what the case holds: its cards, their size, the height it takes (as many rows shown as the screen has room for
	-- beside the smallest case, CR.MAX_ROWS at most; the others scrolled to)
	local function Width(n)
		return math.floor((bw - 48 - (n - 1) * self.ITEM_GAP) / n)
	end
	local per = self.PER_ROW
	while per > 6 and Width(per) < self.ITEM_FIT do
		per = per - 1
	end
	self.per = per
	local iw = math.max(self.ITEM_MIN, math.min(self.ITEM_MAX, Width(per)))
	local ih = math.floor(iw * 0.75)
	self.itemW, self.itemH = iw, ih
	local all = self:Slots()
	local rowH = ih + self.ITEM_TEXT
	local function Height(r)
		return 12 + 18 + 12 + r * rowH + (r - 1) * 8 + 8
	end
	local rows = math.max(1, math.min(all, self.MAX_ROWS))
	while rows > 1 and rest + self.CASE_MIN * (self.CASE_UP + self.CASE_DOWN) + Height(rows) > sh do
		rows = rows - 1
	end
	self.visRows = rows
	self.scroll = math.max(0, math.min(self.scroll or 0, all - rows))
	local ph = Height(rows)
	self.panelH = ph

	-- the case: its size (as the room left by the rest allows: 214, the title at the top and its words, the buttons and
	-- the margin at the foot, the least of the gaps), the room it takes (above and under its middle)
	local room = (sh - rest - ph) / (self.CASE_UP + self.CASE_DOWN)
	local cw = math.floor(math.max(self.CASE_MIN, math.min(self.CASE_MAX, sh * self.CASE_K, room)))
	local scale = cw / self.CASE_BASE
	self.caseScale, self.caseW = scale, cw
	self.sceneH = sh
	local up, down = cw * self.CASE_UP, cw * self.CASE_DOWN
	self.caseUp, self.caseDown = up, down

	-- from the top: the title, the case, what it holds (and the band in its place), the buttons; the room left given to
	-- the gaps between them
	local top = sh / 2
	local need = rest + up + down + ph
	local spare = math.max(0, sh - need - 60)
	local g1 = 14 * k + spare * 0.20
	local g2 = 16 * k + spare * 0.16
	local g3 = 20 * k + spare * 0.10
	f.title:ClearAllPoints()
	f.title:SetPoint("TOP", f, "TOP", 0, -32)
	local caseY = top - 34 - 60 - g1 - up
	local panelTop = caseY - down - g2
	local midY = panelTop - ph / 2
	-- (the band in the upper part of the place of what the case held: under the case, as in CS2)
	local bandY = panelTop - bh / 2 - 12
	self.caseY, self.midY, self.bandY = caseY, midY, bandY
	f.case:SetScale(scale)
	f.case:ClearAllPoints()
	f.case:SetPoint("CENTER", f, "CENTER", 0, caseY / scale)
	f.spot:ClearAllPoints()
	CuratorOctoFull.SetSize(f.spot, cw * 1.15, (up + down) * 2.9)
	f.spot:SetPoint("BOTTOM", f, "CENTER", 0, caseY - down * 0.9)
	f.halo:ClearAllPoints()
	CuratorOctoFull.SetSize(f.halo, cw * 1.5, cw * 0.95)
	f.halo:SetPoint("CENTER", f, "CENTER", 0, caseY + cw * 0.04)
	CuratorOctoFull.SetSize(f.flare, cw * 1.25, cw * 0.16)
	for _, sp in ipairs(f.sparks) do
		CuratorOctoFull.SetSize(sp, cw * 0.16, cw * 0.16)
	end
	f.hint:ClearAllPoints()
	f.hint:SetPoint("BOTTOM", f, "CENTER", 0, panelTop + 5)
	f.panel:ClearAllPoints()
	CuratorOctoFull.SetSize(f.panel, bw, ph)
	f.panel:SetPoint("CENTER", f, "CENTER", 0, midY)
	f.band:ClearAllPoints()
	CuratorOctoFull.SetSize(f.band, bw, bh)
	f.band:SetPoint("CENTER", f, "CENTER", 0, bandY)
	f.buttons:ClearAllPoints()
	f.buttons:SetPoint("TOP", f, "CENTER", 0, midY - ph / 2 - g3)
	self:PlaceItems()

	-- the card that comes out, and the one inspected: a little over the middle, their words under them
	local cy = 64
	self.cardX, self.cardY = 0, cy
	local ch = self.CARD_W * 717 / 512
	for _, o in ipairs({ f.reveal, f.inspect }) do
		if o.spot then
			o.spot:ClearAllPoints()
			o.spot:SetPoint("CENTER", o, "CENTER", 0, cy)
			o.card:ClearAllPoints()
			o.card:SetPoint("CENTER", o.holder, "CENTER", 0, 0)
		else
			o.card:ClearAllPoints()
			o.card:SetPoint("CENTER", o, "CENTER", 0, cy)
		end
		o.glow:ClearAllPoints()
		o.glow:SetPoint("CENTER", o, "CENTER", 0, cy)
		o.name:ClearAllPoints()
		o.name:SetPoint("TOP", o, "CENTER", 0, cy - ch / 2 - 16)
	end
	local rv = f.reveal
	for _, t in ipairs({ rv.rays, rv.flash, rv.ring }) do
		t:ClearAllPoints()
		t:SetPoint("CENTER", rv, "CENTER", 0, cy)
	end
end

-------------------------------------------------------------------------------
-- What the case holds
-------------------------------------------------------------------------------
-- The i-th card shown in the case (made the first time): its tile, its highlight, under it its name and its album; a
-- click inspects it.
local PreviewCreature

function CR:Item(i)
	local f = self.frame
	local it = f.items[i]
	if it then
		return it
	end
	it = NewTile(f.panel)
	it:EnableMouse(true)
	it.hl = it:CreateTexture(nil, "OVERLAY", nil, 2)
	it.hl:SetAllPoints()
	CuratorOctoFull.ColorTexture(it.hl, 1, 1, 1, 0.1)
	it.hl:SetBlendMode("ADD")
	it.hl:Hide()
	it.name = Text(it, 11)
	it.name:SetPoint("TOPLEFT", it, "BOTTOMLEFT", 0, -5)
	it.name:SetJustifyH("LEFT")
	CuratorOctoFull.SetWordWrap(it.name, false)
	it.sub = Text(it, 10)
	it.sub:SetPoint("TOPLEFT", it.name, "BOTTOMLEFT", 0, -2)
	it.sub:SetJustifyH("LEFT")
	CuratorOctoFull.SetWordWrap(it.sub, false)
	it.sub:SetTextColor(0.6, 0.6, 0.64)
	-- (1.14.0, for real: how many of it the player has, on its corner)
	it.badge = Text(it, 12, "OUTLINE")
	it.badge:SetDrawLayer("OVERLAY", 7)
	it.badge:SetPoint("TOPRIGHT", it, "TOPRIGHT", -5, -4)
	it.badge:SetTextColor(1, 0.86, 0.4)
	it.badge:Hide()
	CuratorOctoFull.SetScript(it, "OnEnter", function(self)
		CR:ItemTip(self)
	end)
	CuratorOctoFull.SetScript(it, "OnLeave", function(self)
		self.hl:Hide()
		GameTooltip:Hide()
	end)
	CuratorOctoFull.SetScript(it, "OnMouseUp", function(self)
		CR:Inspect(self.pick)
	end)
	CuratorOctoFull.SetScript(it, "OnShow", function(tile)
		PreviewCreature(tile)
	end)
	CuratorOctoFull.SetScript(it, "OnHide", function(tile)
		if tile.creature then
			tile.creature:Hide()
			ns.Creatures.Put(tile.creature, nil)
		end
	end)
	f.items[i] = it
	return it
end

-- The width of a text on one line, whatever the width of its font string.
local function Unbounded(fs)
	local ok, w = pcall(fs.GetUnboundedStringWidth, fs)
	if ok and type(w) == "number" then
		return w
	end
	return S.Width(fs)
end

-- The lines a text takes in that width, its words wrapped as the client wraps them (a language without spaces: by its
-- length).
local function LinesOf(fs, text, w)
	local lines, line = 1, ""
	for word in CuratorOctoFull.Gmatch(text, "%S+") do
		local try = line == "" and word or (line .. " " .. word)
		fs:SetText(try)
		if line ~= "" and Unbounded(fs) > w then
			lines, line = lines + 1, word
		else
			line = try
		end
	end
	fs:SetText(text)
	return math.max(lines, math.ceil(Unbounded(fs) / math.max(1, w)))
end

-- A name under a card of the case, as wide as it: on one line (smaller when it needs), else on two (smaller until it
-- takes no more).
local function Fit2(fs, text, w)
	CuratorOctoFull.SetWordWrap(fs, false)
	if fs.SetMaxLines then
		CuratorOctoFull.SetMaxLines(fs, 1)
	end
	S.Fit(fs, text, w, 11, 9)
	if S.Width(fs) > w then
		local size = 10
		ns.SetFont(fs, size)
		CuratorOctoFull.SetWordWrap(fs, true)
		if fs.SetMaxLines then
			CuratorOctoFull.SetMaxLines(fs, 2)
		end
		fs:SetText(text)
		while size > 8 and LinesOf(fs, text, w) > 2 do
			size = size - 0.5
			ns.SetFont(fs, size)
		end
	end
end

-- A card shown in the case dressed as what it is: { tier, card } (the priceless one: its golden card).
PreviewCreature = function(it)
	local pick = it.pick
	if not pick then return end
	local entry = pick.entry
	local display = entry and entry.kind == "npc" and entry.display or (pick.card and pick.card.display)
	if display and display > 0 and not pick.secret then
		if not it.creature then
			local window = CreateFrame("Frame", nil, it)
			window:SetPoint("TOPLEFT", it, "TOPLEFT", 4, -4)
			window:SetPoint("BOTTOMRIGHT", it, "BOTTOMRIGHT", -4, 6)
			it.creature = ns.Creatures.Stage(window, it:GetFrameLevel() + 1, { live = true, playerModel = true })
		end
		local scene = it.creature
		if scene then
			scene:Show()
			if scene.display == display and scene.loaded or ns.Creatures.Put(scene, display) then
				it.art:Hide()
				it.pic:Hide()
				it.icon:Hide()
			else
				scene:Hide()
			end
		end
	elseif it.creature then
		it.creature:Hide()
		ns.Creatures.Put(it.creature, nil)
	end
end

function CR:DressItem(it, pick)
	it.pick = pick
	local iw, ih = self.itemW, self.itemH
	DressTile(it, pick, iw, ih)
	it.name:SetWidth(iw)
	it.sub:SetWidth(iw)
	CuratorOctoFull.SetWordWrap(it.name, false)
	if it.name.SetMaxLines then
		CuratorOctoFull.SetMaxLines(it.name, 1)
	end
	if pick.secret then
		local ink = Ink(pick.tier)
		it.name:SetTextColor(ink[1], ink[2], ink[3])
		S.Fit(it.name, L["Priceless card"], iw, 11, 8.5)
		it.sub:SetText("")
	elseif pick.entry then
		it.name:SetTextColor(0.95, 0.95, 0.96)
		Fit2(it.name, ns.CrateItems:Name(pick.entry), iw)
		-- (1.15.0: down to 7.5, the long titles of the Winter Veil Collection: Dirigeante de Theramore)
		S.Fit(it.sub, ns.CrateItems:Sub(pick.entry), iw, 10, 7.5)
	else
		it.name:SetTextColor(0.95, 0.95, 0.96)
		S.Fit(it.name, C:Name(pick.card), iw, 11, 8.5)
		S.Fit(it.sub, pick.card.series and C:SeriesName(pick.card.series) or "", iw, 10, 8)
	end
	-- (1.14.0, for real: how many of it the player has (the golden card: his weapons of legend); one he has not yet,
	-- dimmed)
	local o = self:Has(pick)
	local missing = self.real ~= nil and o == nil
	CuratorOctoFull.SetShown(it.badge, o ~= nil)
	if o then
		it.badge:SetText("x" .. ns.Num(o.n))
	end
	CuratorOctoFull.SetDesaturated(it.pic, missing)
	it.pic:SetAlpha(missing and 0.5 or 1)
	CuratorOctoFull.SetDesaturated(it.art, missing)
	it.art:SetAlpha(missing and 0.45 or 1)
	it.light:SetAlpha(missing and 0.4 or 1)
	it.halo:SetAlpha(missing and 0.4 or 1)
	if not pick.secret then
		local c = missing and 0.6 or 0.95
		it.name:SetTextColor(c, c, c + 0.01)
	end
	local visible = it:IsVisible()
	it:Show()
	if visible then PreviewCreature(it) end
end

-- The places of what the case holds: from the left, in its order, so many in a row, one after another (the ranks
-- following each other, the golden card last). self.slots[i] = { row, column }; self.itemRows: its rows.
function CR:Slots()
	local list = self.caseList or {}
	local per = self.per or self.PER_ROW
	local slots = {}
	local row, col = 0, 0
	for i = 1, CuratorOctoFull.Length(list) do
		if i > 1 then
			if col + 1 >= per then
				row, col = row + 1, 0
			else
				col = col + 1
			end
		end
		slots[i] = { row, col }
	end
	self.slots, self.itemRows = slots, CuratorOctoFull.Length(list) > 0 and (row + 1) or 1
	return self.itemRows
end

-- What the case holds, in its rows from the left, in its order: the rows shown (from self.scroll, self.visRows of
-- them), the others hidden; the bar of the scroll on its right when they are not all shown.
function CR:PlaceItems()
	local f = self.frame
	local list = self.caseList or {}
	local iw, ih = self.itemW, self.itemH
	if not self.slots or CuratorOctoFull.Length(self.slots) ~= CuratorOctoFull.Length(list) then
		self:Slots()
	end
	local vis = self.visRows or self.itemRows
	local top = self.scroll or 0
	for i, pick in ipairs(list) do
		local row, col = self.slots[i][1], self.slots[i][2]
		local it = f.items[i]
		if row >= top and row < top + vis then
			it = it or self:Item(i)
			self:DressItem(it, pick)
			it:ClearAllPoints()
			it:SetPoint("TOPLEFT", f.panel, "TOPLEFT", 24 + col * (iw + self.ITEM_GAP), -(12 + 18 + 12) - (row - top) * (ih + self.ITEM_TEXT + 8))
		elseif it then
			it:Hide()
		end
	end
	-- Tiles for unvisited rows have not been allocated yet.
	for i, it in pairs(f.items) do
		if i > CuratorOctoFull.Length(list) then it:Hide() end
	end
	-- (the bar of the scroll: its thumb as long as the rows shown are of them all, where they are)
	local p = f.panel
	local more = self.itemRows > vis
	CuratorOctoFull.SetShown(p.track, more)
	CuratorOctoFull.SetShown(p.thumb, more)
	if more then
		local h = p:GetHeight() - (12 + 18 + 12) - 8
		p.track:ClearAllPoints()
		p.track:SetPoint("TOPRIGHT", p, "TOPRIGHT", -8, -(12 + 18 + 12))
		CuratorOctoFull.SetSize(p.track, 3, h)
		local th = math.max(16, h * vis / self.itemRows)
		p.thumb:ClearAllPoints()
		p.thumb:SetPoint("TOP", p.track, "TOP", 0, -(h - th) * top / math.max(1, self.itemRows - vis))
		CuratorOctoFull.SetSize(p.thumb, 3, th)
	end
end

-- What the case holds scrolled by so many rows (the wheel: up, -1).
function CR:ScrollItems(rows)
	local vis = self.visRows or self.itemRows or 1
	local max = math.max(0, (self.itemRows or 1) - vis)
	local s = math.max(0, math.min(max, (self.scroll or 0) + rows))
	if s ~= (self.scroll or 0) then
		self.scroll = s
		GameTooltip:Hide()
		self:PlaceItems()
		ns.Play(SND_TICK)
	end
end

-- Its words over a card shown in the case: its name, its rank, its album; the golden one, its secret kept.
function CR:ItemTip(it)
	local pick = it.pick
	if not pick then
		return
	end
	it.hl:Show()
	GameTooltip:SetOwner(it, "ANCHOR_TOP")
	local ink, col = Ink(pick.tier), Colour(pick.tier)
	if pick.secret then
		GameTooltip:AddLine(L["Priceless card"], ink[1], ink[2], ink[3])
		GameTooltip:AddLine(L["A weapon of legend. Which one stays a mystery."], 1, 1, 1, true)
	elseif pick.entry then
		-- (a spell: its tooltip of the game; a figure, an armour: its name, its rank, what it is)
		local e = pick.entry
		local CI = ns.CrateItems
		-- (1.16.0, his word of November 18: « je pense que le tooltip est génant »: a weapon, its words alone under the mouse,
		-- no more the tooltip of the game and what it brings with it; its sheet once it is inspected: UI/WeaponSheet.lua)
		local shown = e.kind == "spell" and GameTooltip.SetSpellByID and pcall(GameTooltip.SetSpellByID, GameTooltip, e.id)
		if shown and GameTooltip:NumLines() > 0 then
			GameTooltip:AddLine(" ")
		else
			GameTooltip:ClearLines()
			GameTooltip:AddLine(CI:Name(e), ink[1], ink[2], ink[3])
		end
		GameTooltip:AddLine(L[self.RANKS[pick.tier].label], col[1], col[2], col[3])
		GameTooltip:AddLine(CI:From(e), 0.7, 0.7, 0.74, true)
	else
		GameTooltip:AddLine(C:Name(pick.card), ink[1], ink[2], ink[3])
		GameTooltip:AddLine(L[self.RANKS[pick.tier].label], col[1], col[2], col[3])
		if pick.card.series then
			GameTooltip:AddLine(C:SeriesName(pick.card.series), 0.7, 0.7, 0.74)
		end
	end
	-- (1.14.0, for real: the copies he has of it)
	if self.real then
		local o = self:Has(pick)
		if o then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(string.format(L["Yours: %d"], o.n), 1, 0.86, 0.4)
			if (o.frost or 0) > 0 then
				local fi = self.FROST_INK
				GameTooltip:AddLine(string.format(L["Frosted by Jaina: %d"], o.frost), fi[1], fi[2], fi[3])
			end
			if o.thunder > 0 then
				GameTooltip:AddLine(string.format(L["Thunderforged: %d"], o.thunder), FINISH_INK.thunder[1], FINISH_INK.thunder[2], FINISH_INK.thunder[3])
			end
			if o.titan > 0 then
				GameTooltip:AddLine(string.format(L["Titanforged: %d"], o.titan), FINISH_INK.titan[1], FINISH_INK.titan[2], FINISH_INK.titan[3])
			end
		else
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(L["Not in your collection yet."], 0.6, 0.6, 0.64)
		end
	end
	GameTooltip:AddLine(L["Click a card to inspect it."], 0.55, 0.55, 0.6)
	GameTooltip:Show()
end

-- A card inspected, large, held in the hand: a card of the case (its creature alive; the golden one: its secret kept), or
-- (1.14.0) the card that came out, as it came (its condition, its forged finish, the weapon of a priceless card). Dragged,
-- it turns all the way round to its back (the back of the case); a click on it turns it over; Back closes it (1 November:
-- a click beside it no more).
-- (The card that came out steps aside meanwhile: the client would draw its creature over the one held.)
function CR:Inspect(pick)
	local f = self.frame
	if not (f and f:IsShown() and pick) then
		return
	end
	-- (1.15.0: a card of several cases opened at once, CR:OpenMany)
	local won = pick == self.win or (self.lot ~= nil and self.lot[pick] == true)
	if not ((self.state == "case" and not won) or (self.state == "out" and won)) then
		return
	end
	GameTooltip:Hide()
	if ns.WeaponSheet then
		ns.WeaponSheet:Hide()
	end
	local ins = f.inspect
	ns.CancelOwner(ins)
	ins.pick, ins.won = pick, won
	ins.restorePreview = not won and f.panel:IsShown()
	if ins.restorePreview then
		f.panel:Hide()
	end
	if won then
		f.reveal.card:Hide()
	end
	ins:SetAlpha(0)
	ins:Show()
	if ns.Inspect and ins.card.turn then
		ns.Inspect:Reset(ins.card, 0, 1)
	end
	local col, ink = Colour(pick.tier), Ink(pick.tier)
	local weapon = won and pick.weapon or nil
	ins.card:Set({ opening3D = true, tier = pick.tier, card = pick.card, entry = pick.entry, weapon = weapon, secret = pick.secret and not weapon,
		wear = won and pick.wear or nil, finish = won and pick.finish or nil, pt = won and pick.pt or nil, frost = won and pick.frost or nil,
		def = pick.def or (self.own and self.own.def) }, self.RANKS, true)
	ins.card:SetLive(true)
	ins.card:SetBack(self.own and self.own.def.art and self.own.def.art.back or nil)
	ins.glow:SetVertexColor(col[1], col[2], col[3], 0.5)
	ns.CancelOwner(ins.card)
	local CI = ns.CrateItems
	if weapon then
		ins.name:SetText(ns.CrateCard.WeaponName(weapon) or L["Priceless card"])
		ins.from:SetText(ns.CrateCard.WeaponNote(weapon) or "")
	elseif pick.secret then
		ins.name:SetText(L["Priceless card"])
		ins.from:SetText(L["A weapon of legend. Which one stays a mystery."])
	elseif pick.entry then
		-- (a card of the case of the month: its name, its rank, what it is; its sound)
		ins.name:SetText(CI:Name(pick.entry))
		ins.from:SetText(CI:From(pick.entry))
		ns.Delay(0.2, function()
			CI:Play(pick.entry, ins.card)
		end, ins.card)
		-- (1.16.0, his word of November 18: « mettre peut etre un bouton ou genre on peut voir les info de cet armes »: a
		-- weapon, its sheet beside the card held, while it is inspected, in place of the tooltip of the game)
		if pick.entry.kind == "item" and ns.WeaponSheet then
			local tier = pick.tier
			ns.Delay(0.3, function()
				if ins:IsShown() and ins.pick == pick then
					ns.WeaponSheet:Show(ins.words, ins.card, pick.entry, tier, pick.def or (self.own and self.own.def),
						L[self.RANKS[tier].label], Colour(tier))
				end
			end, ins.card)
		end
	else
		ins.name:SetText(C:Name(pick.card))
		ins.from:SetText(pick.card.series and string.format(L["A creature of %s, for the test."], C:SeriesName(pick.card.series)) or "")
	end
	ins.rank:SetText(L[self.RANKS[pick.tier].label])
	-- (the card that came out: its forged finish; its condition shows on it, never in words: 31 October, his word)
	local extra = won and self:FinishWords(pick.finish, pick.frost, pick.frost ~= nil and pick.finish ~= nil) or nil
	if extra then
		local fi = pick.frost and self.FROST_INK or FINISH_INK[pick.finish]
		ins.extra:SetText(extra)
		ins.extra:SetTextColor(fi[1], fi[2], fi[3])
	else
		ins.extra:SetText("")
	end
	CuratorOctoFull.SetShown(ins.extra, extra ~= nil)
	ins.from:ClearAllPoints()
	ins.from:SetPoint("TOP", extra and ins.extra or ins.rank, "BOTTOM", 0, extra and -8 or -10)
	ins.name:SetTextColor(ink[1], ink[2], ink[3])
	ins.rank:SetTextColor(col[1], col[2], col[3])
	if won then
		f.reveal.card:Hide()
	end
	-- (his word of November 11, 21 h 59: « pour les caisses en général, quand on fait inspecter une carte, c'est moche »)
	-- Nothing of what came out over the card inspected: the words and the buttons of the card that came out, the cards of
	-- several cases opened at once with their words and their buttons (over the dark of the inspection, their creatures
	-- over the card held) fade and go while it is inspected; CloseInspect brings them back.
	local away = {}
	if f.reveal and f.reveal:IsShown() and f.reveal.words then
		away[CuratorOctoFull.Length(away) + 1] = f.reveal.words
	end
	if f.lot and f.lot:IsShown() then
		away[CuratorOctoFull.Length(away) + 1] = f.lot
	end
	ins.away = away
	ins:SetAlpha(0)
	ins:Show()
	ns.Play(ns.SND.cardFlip)
	ns.Tween(0.25, function(e, raw)
		ins:SetAlpha(raw)
		ins.card:SetScale(0.85 + 0.15 * e)
		for _, x in ipairs(away) do
			x:SetAlpha(1 - raw)
		end
	end, function()
		for _, x in ipairs(away) do
			x:Hide()
			x:SetAlpha(1)
		end
	end, Ease.outBack, ins)
end

-- (what went while a card was inspected, back: the words and the buttons of the card that came out; the cards of several
-- cases, each as it is now, its creature loaded again, its finishes and its frost whole, CR:Inspect. now: a new scene
-- follows at once, the cards of several cases stay gone with it)
function CR:InspectBack(ins, now)
	local away = ins.away
	ins.away = nil
	if not away then
		return
	end
	local f = self.frame
	local lot = f and f.lot
	local back = {}
	for _, x in ipairs(away) do
		x:SetAlpha(1)
		if x ~= lot then
			back[CuratorOctoFull.Length(back) + 1] = x
		elseif not now and self.many then
			for _, sl in ipairs(lot.slots) do
				local p = sl.pick
				if p and sl:IsShown() then
					sl.card:Set({ opening3D = true, tier = p.tier, card = p.card, entry = p.entry, weapon = p.weapon, wear = p.wear, finish = p.finish, pt = p.pt,
						frost = p.frost }, self.RANKS)
					sl.card:SetLive(true)
				end
			end
			back[CuratorOctoFull.Length(back) + 1] = x
		end
	end
	for _, x in ipairs(back) do
		x:SetAlpha(now and 1 or 0)
		x:Show()
	end
	-- (a fade of its own, never cut short: they always end whole)
	if not now and CuratorOctoFull.Length(back) > 0 then
		ns.Tween(0.2, function(_, raw)
			for _, x in ipairs(back) do
				x:SetAlpha(raw)
			end
		end, function()
			for _, x in ipairs(back) do
				x:SetAlpha(1)
			end
		end, Ease.linear, {})
	end
end

function CR:CloseInspect(now)
	local f = self.frame
	local ins = f and f.inspect
	if not (ins and ins:IsShown()) then
		return
	end
	ns.CancelOwner(ins)
	ns.CancelOwner(ins.card)
	-- (1.16.0: the tooltip of a weapon inspected goes with it; its sheet too)
	if GameTooltip:GetOwner() == ins.card then
		GameTooltip:Hide()
	end
	if ns.WeaponSheet then
		ns.WeaponSheet:Hide()
	end
	-- (1.15.0: what went while it was inspected, back)
	self:InspectBack(ins, now)
	-- (the card that came out back in its place, its creature, its armour or its weapon loaded again)
	local won = ins.won
	ins.won = nil
	if won then
		local rv, win = f.reveal, self.win
		rv.card:Show()
		if win and not now then
			rv.card:Set({ opening3D = true, tier = win.tier, card = win.card, entry = win.entry, weapon = win.weapon, wear = win.wear, finish = win.finish, pt = win.pt,
				frost = win.frost }, self.RANKS)
			rv.card:SetLive(true)
		end
	end
	local function gone()
		ins:Hide()
		if ins.restorePreview and f:IsShown() and self.state == "case" then f.panel:Show() end
		ins.restorePreview = nil
		ins.card:SetScale(1)
		-- (Back where it was, if it went down to the foot of the screen with the card brought closer)
		if ins.backLow then
			ins.backLow = nil
			local h = ins.backHome
			if h and h[1] then
				ins.back:ClearAllPoints()
				ins.back:SetPoint(h[1], h[2], h[3], h[4], h[5])
			end
		end
		if CR.PaintCertButton then
			CR:PaintCertButton(ins, nil)
		end
		if ns.Inspect and ins.card.turn then
			ns.Inspect:Reset(ins.card, 0, 1)
		end
		-- (1.14.0, after its first test: a card viewed alone, from the inventory or an album: the window goes with it)
		if CR.viewing and not now then
			CR.viewing = nil
			f:Hide()
		end
	end
	if CR.OnInspectClosed then
		CR:OnInspectClosed()
	end
	if now then
		gone()
		return
	end
	ns.Tween(0.15, function(_, raw)
		ins:SetAlpha(1 - raw)
	end, gone, Ease.linear, ins)
end

-------------------------------------------------------------------------------
-- (1.14.0) The cases for real (Cases.lua): their edition, its cases and its keys, the cards of its collection the player
-- has
-------------------------------------------------------------------------------
-- Why a case cannot be opened now, said under the buttons ("key": with the price of a key).
local WHY = {
	-- (1.15.0: and where they come from, edition by edition: Cases.lua, CS:WhereFrom)
	none = "No case of this edition to open.",
	key = "To open it, a key of its edition: %s.",
	-- (1.15.0: several at once, keys lacking; one only)
	keys = "To open %d cases at once: %d keys more.",
	keys1 = "To open %d cases at once: one key more.",
	rubies = "Not enough rubies.",
	closed = "Curator is closed: no case can be opened.",
	case = "Curator is closed: no case can be opened.",
	-- (1.15.0, his word of November 12, 21 h 44: the keys of an edition sold in its era only, Cases.lua: CS:KeyOnSale)
	sale = "The keys of this edition are not on sale now.",
	-- (1.15.1, his words of November 18: an edition whose cases open from a moment to come, Cases.lua: CS.OPENS; its own
	-- words, CS.OPENS_SAY)
	soon = "They open later: keep them until then.",
}
-- (1.14.0, after its test: a reroll opens nothing; its words name the main, Reroll.lua: already in the language of
-- the player, they come back as they are from the table of the words)
setmetatable(WHY, { __index = function(_, k)
	if k == "reroll" and ns.Reroll then
		return ns.Reroll:Why()
	end
end })

-- The case of an edition (nil: the case of the month), for real: its cases, its keys, the cards of its collection the
-- player has. An opening that runs is left as it is.
function CR:Show(case)
	local CS = ns.Cases
	if not CS then
		return
	end
	case = case or CS.EDITION
	if not CS:Known(case) then
		return
	end
	local f = self:Build()
	if f:IsShown() and self.real == case and self.state and self.state ~= "case" then
		return
	end
	self:Stop()
	self:CloseInspect(true)
	self.real, self.edition, self.forced = case, case, nil
	f.key.armed = nil
	self:MakeCase()
	self:AskWeapons()
	self:AskEntries()
	self.scroll = 0
	f:Show()
	self:Layout()
	f.title:SetText(L[(self.own and self.own.def.title) or "Test case"])
	self:ShowCase("fall")
	-- (1.15.0: the theme of its case, when it has one)
	self:Theme(true)
end

-- The copies the player has of a card shown in the case: { n, thunder, titan, step, word: the finest condition among
-- them } (the golden card: his weapons of legend, all of them), else nil (or not for real).
function CR:Has(pick)
	if not (self.real and pick) then
		return nil
	end
	if pick.secret then
		local all
		for _, o in pairs(self.weapons or {}) do
			all = all or { n = 0, thunder = 0, titan = 0, step = 99 }
			all.n, all.thunder, all.titan = all.n + o.n, all.thunder + o.thunder, all.titan + o.titan
			if (o.step or 99) < all.step then
				all.step, all.word = o.step, o.word
			end
		end
		return all
	end
	return pick.entry and self.cards and self.cards[pick.entry.key] or nil
end

-- What a case of the edition shown for real can do now: its words at the top (its cases, its keys), the cards of its
-- collection the player has (the count over what it holds, each card), the buttons (open it, a key); under them why it
-- cannot be opened (why: what was just refused, else what it lacks). Not for real: the buttons of the test.
function CR:PaintReal(why)
	local f = self.frame
	if not f then
		return
	end
	local CS = ns.Cases
	local bar, key = f.buttons, f.key
	if not (self.real and CS) then
		key:Hide()
		f.why:Hide()
		bar:SetWidth(396)
		f.panel.inspect:SetText(L["Click a card to inspect it."])
		self.cards, self.weapons = nil, nil
		self:PaintCount()
		return
	end
	local case = self.real
	local n, keys = CS:Count(case), CS:Keys(case)
	local RB = ns.Rubies
	local words0 = string.format(L["Cases to open: %d  ·  Keys: %d"], n, keys)
	if RB then
		words0 = words0 .. "  ·  " .. string.format(L["Your rubies: %s"], RB.Purse(13))
	end
	-- (1.15.1, his words of November 18, 23 h 59: « bien mettre "Limited édition" »)
	if CS.Limited and CS:Limited(case) then
		words0 = "|cffffc94a" .. L["Limited Edition"] .. "|r  ·  " .. words0
	end
	f.sub:SetText(words0)
	-- (the cards of its collection he has: how many of its cards, his weapons of legend)
	self.cards, self.weapons = CS:Owned(case)
	local have, total = 0, 0
	-- (1.16.0: the industrial rank, 0, of a case that has it)
	for r = 0, self.TOP - 1 do
		for _, e in ipairs((self.own and self.own[r]) or {}) do
			total = total + 1
			if self.cards[e.key] then
				have = have + 1
			end
		end
	end
	local arms = 0
	for _, o in pairs(self.weapons) do
		arms = arms + o.n
	end
	local name = L[(CS.COLLECTION and CS.COLLECTION[case]) or "Paladin Collection 2026"]
	local words = string.format(L["%s: %d / %d cards"], name, have, total)
	if arms > 0 then
		words = words .. "  ·  " .. string.format(L["Weapons of legend: %d"], arms)
	end
	f.panel.inspect:SetText(words)
	self:PlaceItems()
	-- (the buttons: open it, a key between it and the one that closes)
	bar:SetWidth(626)
	key:Show()
	-- (1.15.0: several cases at once; the keys they lack, bought together)
	local count = self:AtOnce()
	local short = self:KeysShort(count)
	local buy = math.max(1, short)
	-- (1.15.0: its keys not sold now: the button without a price, its words under it)
	local onSale = not CS.KeyOnSale or CS:KeyOnSale(case)
	if not onSale then
		key.armed = nil
		key:SetText(L["Buy a key"])
	elseif Armed(key) then
		key:SetText(L["Confirm"])
	elseif buy >= 2 then
		key:SetText(string.format(L["Buy %d keys"], buy) .. "  " .. (RB and RB.Text(CS:KeyPrice(case) * buy, 14) or tostring(CS:KeyPrice(case) * buy)))
	else
		key:SetText(L["Buy a key"] .. "  " .. (RB and RB.Text(CS:KeyPrice(case), 14) or tostring(CS:KeyPrice(case))))
	end
	local ok, lack = CS:CanOpen(case)
	-- (his test of 10 November: several cases asked without a key: the keys they lack said, never the key of one)
	if short > 0 and (ok or (lack == "key" and count >= 2)) then
		ok, lack = false, "keys"
	end
	-- (1.15.0: its keys not sold now, said rather than their price)
	if not onSale and (lack == "key" or lack == "keys") then
		lack = "sale"
	end
	local busy = self.state ~= nil and self.state ~= "case" and self.state ~= "shutting"
	CuratorOctoFull.SetEnabled(f.open, (ok and not busy) and true or false)
	CuratorOctoFull.SetEnabled(key, (onSale and not busy and lack ~= "closed" and lack ~= "case") and true or false)
	-- (under them: what was refused, else what it lacks)
	local say = why or (not ok and lack) or nil
	local text = say and WHY[say]
	if say == "guard" and ns.Guard then
		text = ns.Guard.SHORT
	end
	if text then
		text = L[text]
		if say == "key" then
			text = string.format(text, RB and RB.Text(CS:KeyPrice(case), 12) or tostring(CS:KeyPrice(case)))
		elseif say == "none" then
			-- (1.15.0: where the cases of this edition come from, edition by edition; Cases.lua)
			text = text .. " " .. (CS.WhereFrom and CS:WhereFrom(case) or "")
		elseif say == "soon" and CS.OPENS_SAY and CS.OPENS_SAY[case] then
			text = L[CS.OPENS_SAY[case]]
		elseif say == "keys" then
			if short <= 1 then
				text = string.format(L[WHY.keys1], count)
			else
				text = string.format(text, count, short)
			end
		end
		f.why:SetText(text)
		if why then
			f.why:SetTextColor(1, 0.45, 0.4)
		else
			f.why:SetTextColor(0.78, 0.74, 0.62)
		end
		f.why:Show()
	else
		f.why:Hide()
	end
	self:PaintCount()
end

-- A key of the edition shown, bought: a first click arms the button, a second one within its seconds buys it.
function CR:KeyClick()
	local f = self.frame
	local CS = ns.Cases
	local b = f and f.key
	if not (b and self.real and CS) or (self.state ~= "case" and self.state ~= "shutting") then
		return
	end
	if not Armed(b) then
		b.armed = GetTime()
		ns.Play(ns.SND.click)
		self:PaintReal()
		self:KeyTip(b)
		return
	end
	b.armed = nil
	GameTooltip:Hide()
	-- (1.15.0: as many as the cases asked at once lack, one at least)
	local buy = math.max(1, self:KeysShort(self:AtOnce()))
	local ok, why = CS:BuyKey(self.real, buy)
	if not ok then
		ns.Play(ns.SND.close)
		self:PaintReal(why)
		return
	end
	ns.Play(ns.SND.coins)
	ns.Play(ns.SND.claim)
	f.case:Kick(0.3)
	if buy >= 2 then
		ns.Print(L["%d keys of the %s, for %s."], buy, L[(self.own and self.own.def.title) or "Test case"], ns.Rubies.Text(CS:KeyPrice(self.real) * buy))
	else
		ns.Print(L["A key of the %s, for %s."], L[(self.own and self.own.def.title) or "Test case"], ns.Rubies.Text(CS:KeyPrice(self.real)))
	end
	self:PaintReal()
end

-- The words of the button of a key: what it is, its price, the rubies of the player, how to buy it.
function CR:KeyTip(b)
	local CS = ns.Cases
	if not (self.real and CS) then
		return
	end
	local RB = ns.Rubies
	local buy = math.max(1, self:KeysShort(self:AtOnce()))
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	if buy >= 2 then
		GameTooltip:AddLine(string.format(L["%d keys of the %s"], buy, L[(self.own and self.own.def.title) or "Test case"]), 1, 0.84, 0.26)
	else
		GameTooltip:AddLine(string.format(L["A key of the %s"], L[(self.own and self.own.def.title) or "Test case"]), 1, 0.84, 0.26)
	end
	GameTooltip:AddLine(L["One key opens one case of its edition."], 0.9, 0.9, 0.92, true)
	-- (1.15.0: its keys not sold now, Cases.lua: CS:KeyOnSale)
	if CS.KeyOnSale and not CS:KeyOnSale(self.real) then
		GameTooltip:AddLine(L[WHY.sale], 1, 0.45, 0.4, true)
		GameTooltip:Show()
		return
	end
	if RB then
		GameTooltip:AddLine(string.format(L["Price: %s"], RB.Text(CS:KeyPrice(self.real) * buy, 13)), 1, 0.82, 0.25)
		GameTooltip:AddLine(string.format(L["Your rubies: %s"], RB.Purse(13)), 0.85, 0.85, 0.88)
	end
	if Armed(b) then
		GameTooltip:AddLine(L["Click again to confirm."], 0.3, 1, 0.3)
	else
		GameTooltip:AddLine(L["Click, then click again to confirm."], 0.3, 1, 0.3)
	end
	GameTooltip:Show()
end

-- The words of the button that opens the case, for real: its cases, its keys, where the cases come from.
function CR:OpenTip(b, count)
	local CS = ns.Cases
	if not (self.real and CS) then
		return
	end
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	GameTooltip:AddLine(L[(self.own and self.own.def.title) or "Test case"], 1, 0.84, 0.26)
	GameTooltip:AddLine(string.format(L["Cases to open: %d  ·  Keys: %d"], CS:Count(self.real), CS:Keys(self.real)), 0.9, 0.9, 0.92)
	if count then
		GameTooltip:AddLine(string.format(L["Open %d cases"], count), 1, 1, 1)
	end
	GameTooltip:AddLine(L["A case and a key of its edition: one card, yours."], 0.85, 0.85, 0.88, true)
	GameTooltip:AddLine(CS.WhereFrom and CS:WhereFrom(self.real) or "", 0.6, 0.6, 0.64, true)
	GameTooltip:Show()
end

-- What the band stops on, as Cases.lua drew it (rec: its record): its rank, its card (the entry of the case) or its
-- weapon, its condition, its finish.
function CR:Forced(rec)
	-- (31 October, his word: its wear, as Cases.lua lets it out, never its condition in words)
	local fo = { real = true, tier = rec.r, finish = rec.f, wear = ns.Cases.WearOf(rec), pt = ns.Cases.Pattern(rec),
		frost = ns.Cases.Frost and ns.Cases.Frost(rec) or nil }
	if rec.w then
		fo.tier = self.TOP
		fo.weapon = { id = rec.w, line = rec.l, class = rec.cl, faction = rec.fa }
	elseif rec.e and self.own then
		for r = 0, self.TOP - 1 do
			for _, e in ipairs(self.own[r] or {}) do
				if e.key == rec.e then
					fo.entry, fo.tier = e, r
				end
			end
		end
	end
	return fo
end

-- The card that came out of a case for real, said in the chat once (as it comes out, or as the window closes before).
function CR:Told()
	-- (1.15.0: several at once, each in its line)
	local many = self.pendingMany
	if many then
		self.pendingMany = nil
		for _, one in ipairs(many) do
			self.pending, self.pendingHow = one, nil
			self:Told()
		end
		return
	end
	local rec = self.pending
	if not rec then
		return
	end
	-- (1.14.0, after its first test: a card come out of an exchange contract, UI/CaseView.lua, said as such)
	local how = self.pendingHow
	self.pending, self.pendingHow = nil, nil
	local tier = tonumber(rec.r) or 1
	local rank = self.RANKS[tier] or self.RANKS[1]
	local name
	if rec.w then
		name = ns.CrateCard.WeaponName({ id = rec.w }) or L["Priceless card"]
	else
		local fo = self:Forced(rec)
		name = (fo.entry and ns.CrateItems:Name(fo.entry)) or "?"
	end
	local ink = Ink(tier)
	local what = string.format(("|cff%02x%02x%02x%s|r"), math.floor(ink[1] * 255 + 0.5), math.floor(ink[2] * 255 + 0.5), math.floor(ink[3] * 255 + 0.5), name)
	-- (31 October: its forged finish, never its condition in words; 1.15.0: frosted by Jaina, first)
	local fin = self:FinishWords(rec.f, ns.Cases.Frost and ns.Cases.Frost(rec), true, ", ")
	-- (1.15.3: drawn again by Second Chance, CR:Second)
	if how == "second" then
		ns.Print(fin and L["Second Chance, the new card: %s (%s, %s)."] or L["Second Chance, the new card: %s (%s)."], what, L[rank.label], fin)
		return
	end
	if fin then
		ns.Print(how == "contract" and L["Out of an exchange contract: %s (%s, %s)."] or L["Out of the case: %s (%s, %s)."], what, L[rank.label], fin)
	else
		ns.Print(how == "contract" and L["Out of an exchange contract: %s (%s)."] or L["Out of the case: %s (%s)."], what, L[rank.label])
	end
end

-------------------------------------------------------------------------------
-- The band
-------------------------------------------------------------------------------
-- The i-th card of the band (made the first time): its tile (as CS2 shows them), the light under it when the band stops
-- on it; its tile grows from its middle.
function CR:Tile(i)
	local f = self.frame
	local t = f.tiles[i]
	if t then
		return t
	end
	t = CreateFrame("Frame", nil, f.strip)
	CuratorOctoFull.SetSize(t, self.W, self.H)
	t:SetPoint("LEFT", f.strip, "LEFT", (i - 1) * self.STEP, 0)
	t.glow = Tex(t, "BACKGROUND", -1, "CardGlow", "ADD")
	t.glow:SetPoint("CENTER")
	CuratorOctoFull.SetSize(t.glow, self.W * 1.55, self.H * 1.7)
	t.glow:SetAlpha(0)
	local face = NewTile(t)
	face:SetPoint("CENTER")
	t.face = face
	-- (1.15.0: smeared when the band runs fast)
	NewSmear(face)
	f.tiles[i] = t
	return t
end

-- (1.16.0, his word of November 18, 20 h 37: « sur cette caisse ne pas voir les "?" mais les items qui défilent ») Whether
-- the cards of the band go by blind (their rank only behind a question mark), or shown as they are (a case that says so,
-- Data/Crate*.lua: bandShown; the golden card of the secret as it is, its question mark kept).
function CR:BandBlind()
	local def = self.own and self.own.def
	return not (def and def.bandShown)
end

-- A card of the band dressed as a pick: { tier, card }.
function CR:Dress(t, pick)
	t.pick = pick
	t:SetAlpha(1)
	t.face:SetScale(1)
	t.face:SetAlpha(1)
	t.glow:SetAlpha(0)
	DressTile(t.face, pick, self.W, self.H, self:BandBlind())
end

-- (1.15.0) The cards of a band smeared by its speed (points a second), the faster the more (NewSmear): its question
-- mark drawn out on each side (its copies, nearer and brighter, farther and fainter), its halo drawn out with it; once
-- when it changes.
local GHOSTS = { { -0.5, 0.34 }, { 0.5, 0.34 }, { -1, 0.18 }, { 1, 0.18 } }
function CR:Smear(tiles, speed, holder)
	local b = self.BLUR
	local k = math.max(0, math.min(1, (speed - b[1]) / (b[2] - b[1])))
	k = math.floor(k * 25 + 0.5) / 25
	if holder.smear == k then
		return
	end
	holder.smear = k
	for _, t in ipairs(tiles) do
		local face = t.face
		if face and face.wash then
			face.wash:SetAlpha(b[3] * 0.5 * k)
			face.q:SetAlpha(1 - 0.4 * k)
			local d = (face.sw or self.W) * 0.09 * k
			for i, g in ipairs(face.ghosts) do
				local o = GHOSTS[i]
				g:ClearAllPoints()
				g:SetPoint("CENTER", face.q, "CENTER", o[1] * d, 0)
				g:SetAlpha(o[2] * k)
			end
			if face.haloS then
				CuratorOctoFull.SetSize(face.halo, face.haloS * (1 + 0.9 * k), face.haloS * (1 - 0.15 * k))
			end
		end
	end
end

-- The band filled anew: each card drawn from the case with its chances; the one it stops on, its rank forced or drawn
-- as the others (its weapon too, when one was asked for); the band at its start, the first card under the mark. (The
-- priceless one shows its golden card in the band, its weapon for later.)
function CR:Fill(tier, finish)
	local f = self.frame
	for i = 1, self.CARDS do
		local stop = i == self.WIN
		local r = (stop and tier) or self:Roll()
		self:Dress(self:Tile(i), self:Pick(r, stop and self.forced or nil))
	end
	local win = f.tiles[self.WIN].pick
	local fo = self.forced
	if fo and fo.real then
		-- (for real: as Cases.lua drew them)
		win.wear, win.finish, win.pt, win.frost = fo.wear, fo.finish, fo.pt, fo.frost
	else
		win.wear, win.finish, win.frost = self:Extras(finish, fo and fo.frost)
		-- (1.14.0: a test, titanforged: a pattern to see)
		win.pt = win.finish == "titan" and ns.Cases.DrawPattern() or nil
	end
	self.win = win
	-- (1.14.0, after the test of the Paladin collection by its author: a card with a film of its own that will come,
	-- Arthas, Sulfuras: its film read while the band runs, UI/CaseFilm.lua)
	local film = self:FilmOf(win)
	if film and ns.CaseFilm then
		ns.CaseFilm:Preload(film, f)
	end
	self:MoveTo(self:Center(self.FROM))
	self.under = nil
end

-- The middle of the i-th card on the band, and the band moved so that this point of it is under the mark.
function CR:Center(i)
	return (i - 1) * self.STEP + self.W / 2
end

function CR:MoveTo(p)
	local f = self.frame
	self.at = p
	f.strip:ClearAllPoints()
	f.strip:SetPoint("LEFT", f.clip, "LEFT", self.bandW / 2 - p, 0)
end

-- The card under the mark at this point of the band (a new one each time the mark crosses the middle of a gap).
function CR:Under(p)
	return math.floor((p + self.GAP / 2) / self.STEP) + 1
end

-------------------------------------------------------------------------------
-- The case shown, opened, shown again
-------------------------------------------------------------------------------
-- /curator test caisse: the case of the month (else a case of the first test), shown; tier: the rank of the card it
-- will stop on (nil: drawn), finish: that card forged so ("thunder", "titan"); frost: frosted by Jaina (its share; true:
-- one drawn; false: none; nil: drawn as a case draws it); query: that card (by a word of its name, in that rank
-- when one is given); line, class: its weapon (a priceless card: that line of the weapons, that version of Atiesh),
-- unless the words name a card of the case.
function CR:Test(tier, finish, line, class, query, frost)
	local f = self:Build()
	self:Stop()
	self:CloseInspect(true)
	self:Told()
	self.real, self.edition = nil, nil
	self:MakeCase()
	local entry
	if query and self.own then
		local e, r, exact = ns.CrateItems:Find(self.CASE, query, tier ~= self.TOP and tier or nil)
		if e and (exact or not (line or class)) then
			entry, tier, line, class = e, r, nil, nil
		end
	end
	if (line or class) and not tier then
		tier = self.TOP
	end
	self.forced = { tier = tier, finish = finish, line = line, class = class, entry = entry, frost = frost }
	self:AskWeapons()
	self:AskEntries()
	self.scroll = 0
	f:Show()
	self:Layout()
	-- (1.15.0: the theme of its case, when it has one)
	self:Theme(true)
	if self.own then
		f.title:SetText(L[self.own.def.title or "Test case"])
		f.sub:SetText(L["A preview of the opening: nothing is kept."])
	else
		f.title:SetText(L["Test case"])
		f.sub:SetText(L["A preview of the opening: random cards, nothing is kept."])
	end
	self:ShowCase("fall")
end

-- Whether the case shown is a ghost of itself: for real, the player has none of its edition left.
function CR:IsGhost()
	return self.real ~= nil and ns.Cases ~= nil and ns.Cases:Count(self.real) <= 0
end

-- The case where it rests, as it is (its scale, its place, its colours or its ghost, no fall, no turn).
function CR:Settle(ghost)
	local f = self.frame
	local case = f.case
	local s = self.caseScale or 1
	case:SetScale(s)
	case:ClearAllPoints()
	case:SetPoint("CENTER", f, "CENTER", 0, (self.caseY or 0) / s)
	case.dropLift, case.dropYaw, case.dropPitch, case.moving = nil, nil, nil, nil
	case:SetGhost(ghost)
	case:SetAlpha(ghost and self.GHOST or 1)
	case:Paint()
end

-- The case shown, shut, what it holds under it. how: nil, at once; "fall", it falls before the eye first; "vanish", the
-- case that gave its card goes first, then another falls. (For real, none of its edition left: its ghost, grey, still.)
function CR:ShowCase(how)
	local f = self.frame
	local case = f.case
	if how ~= "vanish" then
		f.reveal:Hide()
		f.band:Hide()
	end
	f.case:Show()
	f.title:Show()
	f.sub:Show()
	self.viewing, self.contract = nil, nil
	-- (1.15.0: the room lit again, as it was before the run)
	local f0 = self.focus or 0
	if f0 > 0 then
		ns.Tween(0.5, function(e)
			self.focus = f0 * (1 - e)
		end, function()
			self.focus = 0
		end, Ease.outQuad, self)
	end
	-- (falling, or going: its buttons off until it rests)
	if how == "vanish" then
		self.state = "vanishing"
	elseif how == "fall" then
		self.state = "falling"
	end
	f.panel:Show()
	f.buttons:Show()
	f.open:Enable()
	-- (for real: its cases, its keys, the cards of its collection the player has; the buttons as they can be used)
	self:PaintReal()
	for _, sp in ipairs(f.sparks) do
		sp:SetAlpha(0)
	end
	CuratorOctoFull.SetShown(f.hint, not case.flat)
	local function Ready()
		self.state = "case"
		self.lidOpen = nil
		case:SetLid(0)
		case:SetPulse(1)
		case:SetDraggable(true)
		f.flare:SetAlpha(0)
		f.halo:SetAlpha(0)
		for _, d in ipairs(f.dust) do
			d.tex:SetAlpha(0)
		end
		f.panel:ClearAllPoints()
		f.panel:SetPoint("CENTER", f, "CENTER", 0, self.midY)
		-- (for real: its buttons usable again)
		self:PaintReal()
		self:ContinueBatch()
	end
	-- (what it holds, the buttons, the words over it: coming in)
	local function Appear()
		ns.Tween(0.35, function(e)
			f.panel:SetAlpha(e)
			f.panel:ClearAllPoints()
			f.panel:SetPoint("CENTER", f, "CENTER", 0, self.midY - 14 * (1 - e))
			f.buttons:SetAlpha(e)
			f.hint:SetAlpha(e)
		end, nil, Ease.outQuad, self)
	end
	-- (the next case: falling; none left, its ghost coming in)
	local function Arrive()
		if self:IsGhost() then
			self:Settle(true)
			local a0 = self.GHOST
			case:SetAlpha(0)
			ns.Tween(0.4, function(e)
				case:SetAlpha(a0 * e)
			end, nil, Ease.outQuad, self)
			Ready()
			Appear()
			return
		end
		self:Fall(function()
			Ready()
			Appear()
		end)
	end
	if how == nil then
		self:Settle(self:IsGhost())
		f.panel:SetAlpha(1)
		f.buttons:SetAlpha(1)
		f.hint:SetAlpha(1)
		Ready()
		return
	end
	f.panel:SetAlpha(0)
	f.buttons:SetAlpha(0)
	f.hint:SetAlpha(0)
	case:SetDraggable(false)
	if how == "vanish" then
		self.state = "vanishing"
		ns.Delay(0.2, function()
			self:Vanish(Arrive)
		end, self)
		return
	end
	self.state = "falling"
	Arrive()
end

-- (1.14.0, after its first test) The case so high over its shadow (in widths of its frame), turned and tilted so much
-- more: painted at once (a case drawn flat paints only when asked).
function CR:Drop(lift, yaw, pitch)
	local case = self.frame.case
	case.dropLift, case.dropYaw, case.dropPitch = lift, yaw, pitch
	if not case.idle then
		case:Paint()
	end
end

-- The case falls before the eye: from over the top of the screen, faster and faster, turning, down onto its shadow;
-- a jolt, a puff of dust where it lands, a small bounce. done: then.
function CR:Fall(done)
	local f = self.frame
	local case = f.case
	self.state = "falling"
	self:Settle(false)
	case:SetLid(0)
	case.moving = true
	-- (from over the top of the screen: its middle as high over its rest as the screen is above it, and its half)
	local cw = self.caseW or self.CASE_BASE
	local high = ((self.sceneH or 768) / 2 - (self.caseY or 0) + (self.caseUp or cw * 0.36) * 1.3) / cw + 0.1
	local turn, tilt = 0.85, -0.14
	self:Drop(high, turn, tilt)
	case:SetAlpha(1)
	ns.Play(ns.SND.whoosh)
	ns.Tween(self:T("FALL"), function(_, raw)
		-- (fallen as far as gravity takes it in that time; its turn and its tilt settling as it comes)
		local left = 1 - raw
		self:Drop(high * (1 - raw * raw), turn * left * left, tilt * left)
	end, function()
		self:Drop(0, 0, 0)
		case:Kick(1)
		ns.Play(ns.SND.packDrop)
		ns.Play(ns.SND.impact[4])
		self:Puff()
		-- (a small bounce, and it rests)
		ns.Tween(self:T("BOUNCE"), function(_, raw)
			self:Drop(0.045 * math.sin(math.pi * raw), 0, 0)
		end, function()
			self:Drop(0, 0, 0)
			case.moving = nil
			if done then
				done()
			end
		end, Ease.linear, self)
	end, Ease.linear, self)
end

-- The puffs of dust where the case lands: out from under it, either way, rising a little, fading.
function CR:Puff()
	local f = self.frame
	local cw = self.caseW or self.CASE_BASE
	local y0 = (self.caseY or 0) - (self.caseDown or cw * 0.26) * 0.55
	for i, p in ipairs(f.puffs) do
		local i, p = i, p; local side = (CuratorOctoFull.Mod(i , 2) == 0) and 1 or -1
		local x0 = side * cw * (0.10 + 0.05 * math.random())
		local dx = side * cw * (0.16 + 0.14 * math.random())
		local s0 = cw * (0.10 + 0.05 * math.random())
		local s1 = s0 * (2.2 + math.random())
		local dy = 6 + math.random() * 22
		local life = 0.55 + math.random() * 0.35
		CuratorOctoFull.SetRotation(p, math.random() * math.pi * 2)
		ns.Tween(life, function(e, raw)
			p:ClearAllPoints()
			p:SetPoint("CENTER", f, "CENTER", x0 + dx * e, y0 + dy * e)
			local s = s0 + (s1 - s0) * e
			CuratorOctoFull.SetSize(p, s, s * 0.62)
			p:SetAlpha(0.42 * (1 - raw) * math.min(1, raw * 6))
		end, function()
			p:SetAlpha(0)
		end, Ease.outQuad, self, (i - 1) * 0.015)
	end
end

-- The case that gave its card goes, as by magic: its light swelling gold, a ring of light, it shrinks and rises as it
-- fades, into sparks of gold that rise and go out. done: then (it is gone, shut again, where it rests).
function CR:Vanish(done)
	local f = self.frame
	local case = f.case
	self.state = "vanishing"
	case:SetDraggable(false)
	case.moving = true
	local s0 = self.caseScale or 1
	local cw = self.caseW or self.CASE_BASE
	local y0 = self.caseY or 0
	ns.Play(ns.SND.holo)
	ns.Play(ns.SND.shiny)
	f.halo:ClearAllPoints()
	f.halo:SetPoint("CENTER", f, "CENTER", 0, y0)
	f.vring:ClearAllPoints()
	f.vring:SetPoint("CENTER", f, "CENTER", 0, y0)
	local a0 = case:GetAlpha()
	local vanish = self:T("VANISH")
	ns.Tween(vanish, function(e, raw)
		local k = 1 - 0.32 * e
		case:SetScale(s0 * k)
		case:ClearAllPoints()
		case:SetPoint("CENTER", f, "CENTER", 0, y0 / (s0 * k))
		self:Drop(0.22 * e, 0.5 * e, 0)
		case:SetAlpha(a0 * (1 - raw) ^ 1.6)
		f.halo:SetAlpha(0.95 * math.sin(math.pi * math.min(1, raw * 1.25)))
		CuratorOctoFull.SetSize(f.halo, cw * (1.2 + 0.6 * raw), cw * (0.85 + 0.45 * raw))
		local rs = cw * (0.3 + 1.3 * raw)
		CuratorOctoFull.SetSize(f.vring, rs, rs)
		f.vring:SetAlpha(0.8 * (1 - raw))
	end, function()
		f.halo:SetAlpha(0)
		-- (the light of the case where the layout puts it again: over it, as wide)
		f.halo:ClearAllPoints()
		CuratorOctoFull.SetSize(f.halo, cw * 1.5, cw * 0.95)
		f.halo:SetPoint("CENTER", f, "CENTER", 0, y0 + cw * 0.04)
		f.vring:SetAlpha(0)
		case:SetAlpha(0)
		case:SetLid(0)
		self:Settle(false)
		case:SetAlpha(0)
		if done then
			done()
		end
	end, Ease.outQuad, self)
	-- (its sparks: out of all of it, rising, drifting, going out)
	for i, m in ipairs(f.motes) do
		local i, m = i, m; local x0 = (math.random() - 0.5) * cw * 0.62
		local yy = y0 + (math.random() - 0.4) * cw * 0.3
		local rise = cw * (0.18 + 0.3 * math.random())
		local drift = (math.random() - 0.5) * cw * 0.2
		local s = 6 + math.random() * 12
		local life = 0.7 + math.random() * 0.6
		ns.Tween(life, function(e, raw)
			m:ClearAllPoints()
			m:SetPoint("CENTER", f, "CENTER", x0 + drift * e, yy + rise * e)
			CuratorOctoFull.SetSize(m, s, s)
			m:SetAlpha(math.sin(math.pi * raw) * 0.95)
		end, function()
			m:SetAlpha(0)
		end, Ease.outQuad, self, 0.05 + (i - 1) * (vanish * 0.6 / self.MOTES))
	end
end

-- Opened: its latches spring, it jolts, its lid rises and its light pours out; what it holds goes away and the band
-- comes in its place, filled from it, and runs. (1.15.0: several at once, CR:OpenMany.)
function CR:Open()
	local f = self.frame
	if not (f and f:IsShown()) or self.state ~= "case" then
		return
	end
	local n = self:AtOnce()
	if n >= 2 then
		return self:OpenMany(n)
	end
	-- (for real: a case and a key go, its card drawn and kept by Cases.lua, before anything is shown; the band then runs
	-- to it. Nothing opened: why, under the buttons)
	if self.real then
		local CS = ns.Cases
		local rec, why
		-- (1.14.2, his word: « on peut voir sur les récompenses la carte qu'il va drop avant de voir le truc qui défile »:
		-- opening already as Cases.lua keeps its card, so that what it tells then (CASES_CHANGED, RUBIES_CHANGED, below)
		-- paints nothing again: what it holds goes away as it was, the count of its cards with it)
		self.state = "opening"
		if CS then
			rec, why = CS:Open(self.real)
		end
		if not rec then
			self.state = "case"
			self:ClearBatch()
			ns.Play(ns.SND.close)
			self:PaintReal(why or "closed")
			return
		end
		self.forced = self:Forced(rec)
		self.pending, self.pendingHow = rec, nil
		-- (1.15.3: the card Second Chance may draw again, CR:Second)
		self.opened = rec
	end
	self:CloseInspect(true)
	GameTooltip:Hide()
	self.state = "opening"
	self.lot = nil
	self:LidOpens()
	-- the band comes, filled (1.15.0: in a whoosh, its cards rushing in under the mark)
	ns.Delay(self:T("AT_BAND"), function()
		self:Fill(self.forced.tier, self.forced.finish)
		f.band:SetAlpha(0)
		f.band:Show()
		ns.Play(SND_WHOOSH)
		ns.Tween(0.25, function(e)
			f.band:SetAlpha(e)
			f.band:ClearAllPoints()
			f.band:SetPoint("CENTER", f, "CENTER", 0, self.bandY - 16 * (1 - e))
		end, nil, Ease.outQuad, self)
		-- (its cards drawn back a little, as a wheel wound up before it is thrown)
		if not self:Fast() then
			local p0 = self:Center(self.FROM)
			local lead = 1.4 * self.STEP
			ns.Tween(0.32, function(e)
				self:MoveTo(p0 + lead * (1 - e))
			end, function()
				self:MoveTo(p0)
			end, Ease.outCubic, self)
		end
	end, self)
	ns.Delay(self:T("AT_RUN"), function()
		self:Spin()
	end, self)
end

-- The case opens (one, or several at once): its latches spring, it jolts, its lid rises and its light pours out; the
-- buttons and what it holds go away.
function CR:LidOpens()
	local f = self.frame
	local case = f.case
	f.open:Disable()
	for _, b in pairs(f.batchButtons) do b:Disable() end
	f.key.armed = nil
	case:SetDraggable(false)
	-- (1.15.0: the case unlocked, as a chest of the game; the sparks of its latches)
	ns.Play(SND_UNLOCK)
	case:Kick(0.85)
	self:FxClear(f.stage)
	-- (a glint on each latch)
	local s = self.caseScale or 1
	for i, sp in ipairs(f.sparks) do
		local i, sp = i, sp; local x, y = case:LatchScreen(i)
		sp:ClearAllPoints()
		sp:SetPoint("CENTER", f, "CENTER", x * s, self.caseY + y * s)
		ns.Tween(0.4, function(_, raw)
			sp:SetAlpha(math.sin(raw * math.pi))
			CuratorOctoFull.SetRotation(sp, raw * 1.2)
		end, nil, Ease.linear, self, (i - 1) * 0.05)
		if f.stage.stars then
			f.stage.stars:Burst(x * s, self.caseY + y * s, { 1, 0.92, 0.7 }, 5, 130, 0.5, 12)
		end
	end
	ns.Tween(0.15, function(e)
		f.buttons:SetAlpha(1 - e)
		f.hint:SetAlpha(1 - e)
		if f.fast then
			f.fast:SetAlpha(1 - 0.6 * e)
		end
	end, function()
		f.buttons:Hide()
		f.hint:Hide()
	end, Ease.outQuad, self)
	-- its lid: up past its stop a little, then back to it; the light out of its seam, flaring then settling
	local atLid = self:T("AT_LID")
	ns.Delay(atLid, function()
		ns.Play(SND_LID)
		ns.Play(SND_SHIMMER)
	end, self)
	-- (1.15.0: its light bursting out as the lid rises)
	ns.Delay(atLid + 0.06, function()
		self:LidBurst()
	end, self)
	ns.Tween(self:T("LID_TIME"), function(e, raw)
		case:SetLid(e)
		local x, y = case:MouthScreen()
		f.flare:ClearAllPoints()
		f.flare:SetPoint("CENTER", f, "CENTER", x * s, self.caseY + y * s)
		f.flare:SetAlpha(0.9 * math.sin(math.min(1, raw * 1.6) * math.pi * 0.5) * (1 - 0.6 * raw))
		f.halo:SetAlpha(0.5 * raw)
	end, function()
		self.lidOpen = true
	end, Ease.outBack, self, atLid)
	-- what it holds goes down and away
	ns.Tween(0.3, function(e)
		f.panel:SetAlpha(1 - e)
		f.panel:ClearAllPoints()
		f.panel:SetPoint("CENTER", f, "CENTER", 0, self.midY - 18 * e)
	end, function()
		f.panel:Hide()
	end, Ease.inQuad, self, self:T("AT_AWAY"))
end

-- (1.14.2) A case being opened, what came not shown yet: its lid, its band (nothing must tell it before them).
function CR:Hiding()
	local f = self.frame
	return f ~= nil and f:IsShown() and (self.state == "opening" or self.state == "spin")
end

-- Back to the case, shut again, what it holds under it (another case of the same): the card and the band going away.
function CR:Back()
	local f = self.frame
	if not (f and f:IsShown()) or self.spinning then
		return
	end
	-- (1.14.0, after its first test: a card come out of a contract, UI/CaseView.lua: back to the contracts)
	if self.contract then
		self.contract = nil
		f:Hide()
		return
	end
	ns.CancelOwner(self)
	-- (1.15.0: several cases: their bands and their cards go, another case falls)
	if self.many then
		return self:BackMany()
	end
	local rv, band = f.reveal, f.band
	local a0, b0 = rv:GetAlpha(), band:GetAlpha()
	rv.again:Hide()
	rv.inspect:Hide()
	rv.close:Hide()
	rv.second:Hide()
	self:CloseInspect(true)
	ns.Tween(0.25, function(e)
		rv:SetAlpha(a0 * (1 - e))
		band:SetAlpha(b0 * (1 - e))
	end, function()
		rv:Hide()
		rv:SetAlpha(1)
		band:Hide()
		band:SetAlpha(1)
		self:ResetBand()
	end, Ease.outQuad, self)
	-- (the case that gave it goes, as by magic; another falls, or its ghost stays)
	self:ShowCase("vanish")
end

-- The light of the case while it is open: breathing, the flare of its seam with it; its dust of gold rising.
function CR:Breathe(elapsed)
	local f = self.frame
	local case = f.case
	-- (the button of a key armed, its seconds gone: its price again)
	if f.key.armed and not Armed(f.key) then
		f.key.armed = nil
		self:PaintReal()
	end
	local open = case:GetLid() > 0 and not (self.state == "opening" and not self.lidOpen)
	self.breath = (self.breath or 0) + elapsed
	if open and (self.state == "spin" or self.state == "out") then
		local p = 0.82 + 0.18 * math.sin(self.breath * 3.2)
		case:SetPulse(p)
		-- (the flare stays on its seam as it turns)
		local s = self.caseScale or 1
		local x, y = case:MouthScreen()
		f.flare:ClearAllPoints()
		f.flare:SetPoint("CENTER", f, "CENTER", x * s, self.caseY + y * s)
		f.flare:SetAlpha(0.32 * p * case:GetLid())
		f.halo:SetAlpha(0.42 * p * case:GetLid())
	end
	-- (its dust: each speck rises from the mouth of the case, drifting, and fades; another in its place)
	local lid = case:GetLid()
	if lid <= 0 or case.flat then
		if self.dusty then
			self.dusty = nil
			for _, d in ipairs(f.dust) do
				d.tex:SetAlpha(0)
			end
		end
		return
	end
	self.dusty = true
	local s = self.caseScale or 1
	local mx, my = case:MouthScreen()
	local life = self.DUST_LIFE
	for _, d in ipairs(f.dust) do
		local age = (self.breath / life + d.phase)
		local cycle = math.floor(age)
		local u = age - cycle
		if cycle ~= d.cycle then
			d.cycle = cycle
			d.x0 = (math.random() - 0.5) * self.caseW * 0.62
			d.drift = (math.random() - 0.5) * 40
			d.size = 6 + math.random() * 10
			d.rise = 70 + math.random() * 70
		end
		local t = d.tex
		t:ClearAllPoints()
		t:SetPoint("CENTER", f, "CENTER", mx * s + d.x0 + d.drift * u, self.caseY + my * s + 10 + d.rise * u)
		CuratorOctoFull.SetSize(t, d.size, d.size)
		-- (1.14.0, after its first test: fading with the case as it vanishes)
		t:SetAlpha(math.sin(u * math.pi) * 0.85 * math.min(1, lid) * case:GetAlpha())
	end
end

-------------------------------------------------------------------------------
-- (1.15.0, his word: the animations, the effects and the sounds of the openings far better) What bursts out, in time:
-- the case bursting open, the marks lit by the cards passing under them, the card a band stops on, the card that comes
-- out (the rarer, the more), the light of a rare card while it is there.
-------------------------------------------------------------------------------
-- Each frame: the marks lit by the cards passing under them, dying away; the room as dark as the end of a run makes it;
-- the motes rising about a rare card that came out.
function CR:Pulse(elapsed)
	local f = self.frame
	local now = GetTime()
	local function Lit(at)
		return at and math.max(0, 1 - (now - at) / self.PULSE) or 0
	end
	local k = Lit(self.markAt)
	if k ~= self.markK then
		self.markK = k
		f.markGlow:SetAlpha(0.75 + 0.25 * k)
		f.markGlow:SetWidth(36 + 22 * k)
		f.mark:SetWidth(3 + 2 * k)
		for _, sp in ipairs(f.gems) do
			sp:SetAlpha(0.95 * k)
		end
	end
	for _, r in ipairs(f.reels or {}) do
		local kr = Lit(r.markAt)
		if kr ~= r.markK then
			r.markK = kr
			r.markGlow:SetAlpha(0.6 + 0.4 * kr)
			r.markGlow:SetWidth(28 + 16 * kr)
		end
	end
	local fo = self.focus or 0
	if fo ~= self.focusShown then
		self.focusShown = fo
		local base = self.roomDim or 0.5
		CuratorOctoFull.ColorTexture(f.bg, 0.01, 0.01, 0.015, base + (1 - base) * self.FOCUS[2] * fo)
		f.spot:SetAlpha(1 - 0.6 * fo)
	end
	self:Ambient(elapsed)
end

-- A rare card that came out (classified and better): motes of the light of its rank rising about it now and then, as
-- long as it is there.
function CR:Ambient(elapsed)
	local f = self.frame
	local rv = f.reveal
	local win = self.win
	if not (rv:IsShown() and self.state == "out" and win and win.tier >= 3 and not self.entering and not self.many and rv.motes) then
		self.ambT = 0
		return
	end
	self.ambT = (self.ambT or 0) + elapsed
	if self.ambT < 0.8 then
		return
	end
	self.ambT = 0
	local tg = self:RevealTarget()
	rv.motes:Rise(tg.x - tg.w * 0.62, tg.x + tg.w * 0.62, tg.y - tg.h * 0.42, Colour(win.tier), 3, 220, 2.2, 11)
end

-- The case bursting open: a light of gold out of its mouth, rising as a pillar edged with gold; a wave about it along
-- the ground; its gold dust bursting out and rising; the room lit for an instant.
function CR:LidBurst()
	local f = self.frame
	local case, st = f.case, f.stage
	local s = self.caseScale or 1
	local cw = self.caseW or self.CASE_BASE
	local mx, my = case:MouthScreen()
	local x, y = mx * s, (self.caseY or 0) + my * s
	local warm, pale = { 1, 0.86, 0.55 }, { 1, 0.95, 0.78 }
	self:FxBeam(1, x, y - cw * 0.02, warm, cw * 0.5, cw * 1.25, 0.9, 0.75, st)
	self:FxBeam(2, x - cw * 0.12, y, GOLD, cw * 0.32, cw * 1.0, 1.0, 0.45, st)
	self:FxBeam(3, x + cw * 0.12, y, GOLD, cw * 0.32, cw * 1.0, 1.0, 0.45, st)
	self:FxRing(x, y, GOLD, cw * 1.5, 0.7, 0.6, 0, "Shock", 0.32, st)
	self:FxFlare(x, y, pale, cw * 1.9, 0.6, 0.8, st)
	self:FxFlash(warm, 0.16, 0.5, st)
	if st.sparks then
		st.sparks:Burst(x, y + 8, GOLD, 22, cw * 0.55, 1.0, 14, 0.9)
		st.stars:Burst(x, y + 8, pale, 8, cw * 0.35, 1.1, 16)
		st.motes:Rise(x - cw * 0.3, x + cw * 0.3, y, GOLD, 10, cw * 0.5, 1.8, 12)
	end
	-- (1.15.0: a case of the Winter Veil: the frost out of it with its light, a frost nova; the glints of its ice; a gust
	-- of its snow thrown up out of it, falling back over the room)
	if self.winter then
		PlayAny(SND_NOVA)
		self:FxRing(x, y, ICE, cw * 1.25, 0.8, 0.5, 0.05, "Shock", 0.3, st)
		-- (1.15.0, far more: a ring of needles of ice along the ground; the star of the Winter Veil out of it; the ice
		-- bursting out of it, falling back; the frost coming over the edges of the screen)
		self:FxRing(x, y - cw * 0.04, ICE, cw * 2.8, 1.0, 0.9, 0.04, "VeilFrostRing", 0.3, st)
		if st.stars then
			st.stars:Burst(x, y + 8, SNOW_C, 16, cw * 0.5, 1.3, 14, 0.9)
			st.motes:Rise(x - cw * 0.35, x + cw * 0.35, y, SNOW_C, 10, cw * 0.6, 2.2, 10)
		end
		self:SnowGust(x, y, 26, cw * 0.8)
		self:LidStar(x, y, cw)
		self:Shatter(x, y + cw * 0.05, cw * 0.5, cw * 0.1, 18, cw * 0.95, cw * 0.11, cw * 1.15)
		self:WinterFrost(0.72, 1.5)
	end
end

-- The card a band stops on (its middle on the screen, its size there): a light of its rank across the band, waves out
-- of it, its sparks; the rarer it is, the more (from the classified ones, the light along the edges of the screen and
-- needles of light).
function CR:LandBurst(st, x, y, tier, w, h)
	local col = Colour(tier)
	local pale = { col[1] * 0.5 + 0.5, col[2] * 0.5 + 0.5, col[3] * 0.5 + 0.5 }
	local k = tier / self.TOP
	local s = h / self.H
	self:FxFlare(x, y, pale, (520 + 520 * k) * s, 0.45, 0.9, st)
	self:FxRing(x, y, col, w * (2.0 + 1.2 * k), 0.5, 0.85, 0, "Shock", 0.62, st)
	self:FxRing(x, y, pale, w * 1.3, 0.35, 0.6, 0.04, nil, 0.7, st)
	if st.sparks then
		st.sparks:Burst(x, y, col, math.floor(8 + 18 * k), (180 + 200 * k) * s, 0.6 + 0.3 * k, (12 + 6 * k) * s, 0.45)
		st.stars:Burst(x, y, pale, math.floor(3 + 7 * k), (120 + 120 * k) * s, 0.7, (14 + 6 * k) * s, 0.5)
	end
	if tier >= 3 then
		self:FxEdge(col, 0.1 + 0.25 * k * k, 0.8, st)
		self:FxSpikes(x, y, pale, w * (2.4 + 1.4 * k), 0.45, 0.6, st)
	end
	-- (1.15.0, a case of the Winter Veil: the ice struck where it stopped, its needles, its pieces)
	if self.winter then
		PlayAny(SND_ICE_HIT)
		self:FxRing(x, y, ICE, w * (2.4 + 1.2 * k), 0.55, 0.8, 0, "VeilFrostRing", nil, st)
		self:Shatter(x, y, w * 0.8, h * 0.6, math.floor(6 + 8 * k), 260 + 160 * s, 34 * math.max(0.6, s), 140)
		self:WinterFrost(0.5 + 0.3 * k, 0.9)
	end
end

-- The card that came out, as rare as its rank, on a stage (tg: the card and where it is; nil: the card of the reveal):
-- the light of its rank bursting out of it, more of it the rarer: its waves, its sparks, its stars; from the restricted
-- ones its streaks; from the classified ones the flash and the light along the edges of the screen, the needles of light
-- and the streak across it; the covert ones and the priceless ones, its pillar of light, a wave along the ground, the
-- card shaking, motes rising. A forged card (forged: true) leaves the flash, the edges, the needles, the streak and the
-- pillars to the strike of its finish (CR:Thunderstrike, CR:PrismStrike), in their colours. Quiet (several cards out at
-- once, not the best of them): no flash, no light along the edges of the screen (those of the best one only).
function CR:RankBurst(st, tg, tier, forged, quiet)
	st = st or self.frame.reveal
	tg = tg or self:RevealTarget()
	local x, y, c = tg.x, tg.y, tg.card
	local w, h, s = tg.w or c.W, tg.h or c.H, tg.s or 1
	local col = Colour(tier)
	local pale = { col[1] * 0.5 + 0.5, col[2] * 0.5 + 0.5, col[3] * 0.5 + 0.5 }
	local k = tier / self.TOP
	self:FxRing(x, y, col, (420 + 260 * k) * s, 0.55 + 0.25 * k, 0.75, 0, "Shock", nil, st)
	self:FxRing(x, y, pale, (260 + 160 * k) * s, 0.45, 0.5, 0.06, nil, nil, st)
	if st.sparks then
		st.sparks:Burst(x, y, col, math.floor(10 + 22 * k), (220 + 260 * k) * s, 0.8 + 0.3 * k, (14 + 8 * k) * s)
		st.stars:Burst(x, y, pale, math.floor(4 + 10 * k), (160 + 160 * k) * s, 0.9 + 0.3 * k, (16 + 8 * k) * s)
		if tier >= 2 then
			st.streaks:Burst(x, y, pale, math.floor(10 + 20 * k), (420 + 300 * k) * s, 0.5, (28 + 14 * k) * s, 0.8)
		end
		-- (1.15.0: a card of the Winter Veil: the glints of the ice in its light)
		if self.winter then
			st.stars:Burst(x, y, SNOW_C, math.floor(6 + 10 * k), (200 + 200 * k) * s, 1.1 + 0.3 * k, (12 + 6 * k) * s, 0.8)
		end
	end
	-- (1.15.0: its bell, the game's, for the rarest cards of the Winter Veil: Jaina, Frostmourne)
	if self.winter and tier >= 4 and not quiet then
		ns.Play(SND_BELL)
	end
	if tier >= 3 and not forged then
		if not quiet then
			-- (the flash nearly white, warmed by its rank; its colour along the edges of the screen)
			self:FxFlash({ col[1] * 0.3 + 0.7, col[2] * 0.3 + 0.7, col[3] * 0.3 + 0.7 }, 0.08 + 0.12 * k, 0.45, st)
			self:FxEdge(col, 0.12 + 0.3 * k * k, 0.9 + 0.5 * k, st)
		end
		self:FxSpikes(x, y, pale, (700 + 300 * k) * s, 0.6, 0.7, st)
		self:FxFlare(x, y, pale, (900 + 500 * k) * s, 0.55, 0.75, st)
	end
	if tier >= 4 then
		local foot = y - h * 0.45
		if not forged then
			local o = self:BeamSet(st)
			self:FxBeam(o + 1, x, foot, pale, 260 * s, 1300, 1.4, 0.9, st)
			self:FxBeam(o + 2, x - 22 * s, foot, col, 200 * s, 1150, 1.5, 0.6, st)
			self:FxBeam(o + 3, x + 22 * s, foot, col, 200 * s, 1150, 1.5, 0.6, st)
		end
		self:FxRing(x, y - h * 0.5, col, 980 * s, 0.8, 0.55, 0.02, "Shock", 0.3, st)
		self:FxShake(0.35, 7 * s, st, tg)
		if st.motes then
			for j = 0, 2 do
				local j = j; ns.Delay(0.12 + 0.3 * j, function()
					st.motes:Rise(x - w * 0.7, x + w * 0.7, y - h * 0.5, (CuratorOctoFull.Mod(j , 2) == 0) and col or pale, 5, 280 * s, 2.0, 13 * s)
				end, st.fx)
			end
		end
	end
end

-------------------------------------------------------------------------------
-- The run
-------------------------------------------------------------------------------
-- The band runs, faster first, then slower down to its stop.
function CR:Spin()
	local f = self.frame
	if not (f and f:IsShown()) or self.spinning then
		return
	end
	self.state = "spin"
	f.reveal:Hide()
	self.spinning = true
	local from = self:Center(self.FROM)
	local land = (math.random() * 2 - 1) * self.LAND * self.W
	local to = self:Center(self.WIN) + land
	self.land = land
	local dist = to - from
	local slow = self.SLOW
	local dur = self:T("SPIN") + (math.random() * 2 - 1) * self:T("SPIN_MORE")
	self.under = self:Under(from)
	self.tickAt = nil
	-- (1.15.0, his word: far better: it starts as the bonus roll of the game, whirring as it runs, the whirr fading as it
	-- slows; its cards smeared by their speed; the mark lit at each card; the room darker at its end)
	self:RollSound(dur)
	local band = f.band
	band.smear = nil
	ns.Tween(dur, function(e, raw)
		local p = from + dist * e
		self:MoveTo(p)
		self:Smear(f.tiles, dist * slow * (1 - raw) ^ (slow - 1) / dur, band)
		self.focus = math.max(0, (raw - self.FOCUS[1]) / (1 - self.FOCUS[1]))
		local u = self:Under(p)
		if u ~= self.under then
			self.under = u
			local now = GetTime()
			self.markAt = now
			if not self.tickAt or now - self.tickAt >= self.TICK_GAP then
				self.tickAt = now
				self.ticks = (self.ticks or 0) + 1
				ns.Play(SND_TICK)
			end
		end
	end, function()
		self:MoveTo(to)
		self:Smear(f.tiles, 0, band)
		self:Landed()
	end, function(t)
		return 1 - (1 - t) ^ slow
	end, self)
end

-- (1.15.0) The sound of a run starting (the bonus roll of the game), its whirr while it is fast (not for a quick one),
-- faded out as it slows down.
function CR:RollSound(dur)
	ns.Play(SND_ROLL)
	self:RollQuiet(0)
	-- (1.15.0, a case of the Winter Veil: the wind of a blizzard while it runs, driving its snow; its frost coming)
	if self.winter then
		self.windT, self.windDur = 0, dur
		self:WinterBlizzard(dur)
		self:WinterFrost(0.62, dur * 0.85)
	end
	if self:Fast() or not StopSound then
		return
	end
	local ok, handle = ns.Play(SND_ROLL_LOOP)
	if ok and handle then
		self.rollLoop = handle
		ns.Delay(dur * 0.5, function()
			self:RollQuiet(1500)
		end, self)
	end
end

function CR:RollQuiet(fade)
	if self.rollLoop and StopSound then
		StopSound(self.rollLoop, fade or 0)
	end
	self.rollLoop = nil
end

-- The band stopped: its card lit, the others dimmed; then the card comes out.
function CR:Landed()
	local f = self.frame
	self.spinning = false
	self.state = "out"
	local t = f.tiles[self.WIN]
	local col = Colour(self.win.tier)
	-- (1.15.0: it stops as the bonus roll of the game does; the light of its rank bursting out of it, the rarer the more)
	self:RollQuiet(250)
	ns.Play(SND_ROLL_END)
	self:LandBurst(f.stage, -(self.land or 0), self.bandY, self.win.tier, self.W, self.H)
	t.glow:SetVertexColor(col[1], col[2], col[3])
	ns.Tween(0.3, function(e)
		t.glow:SetAlpha(0.95 * e)
		t.face:SetScale(1 + 0.12 * e - 0.04 * e * e)
	end, nil, Ease.outBack, self)
	ns.Tween(0.45, function(e)
		for i, o in ipairs(f.tiles) do
			if i ~= self.WIN then
				o:SetAlpha(1 - 0.65 * e)
			end
		end
	end, nil, Ease.outQuad, self)
	ns.Delay(self:T("AT_CARD"), function()
		self:Reveal()
	end, self)
end

-- The card that came out, flying out of the band, large, in its light; its words, then what it came with, then the
-- buttons.
function CR:Reveal()
	local f = self.frame
	local rv = f.reveal
	local win = self.win
	local tier = win.tier
	local top = tier == self.TOP
	local col, ink = Colour(tier), Ink(tier)
	local card = rv.card
	-- (1.15.3: drawn again by Second Chance, said under it, CR:Second)
	local second = self.pending ~= nil and self.pendingHow == "second"
	-- (for real: what came, in the chat too)
	self:Told()
	-- (1.15.0: frosted, its frost comes with its strike: CR:Extra)
	card:Set({ opening3D = true, tier = tier, card = win.card, entry = win.entry, weapon = win.weapon, wear = win.wear, finish = win.finish, pt = win.pt }, self.RANKS)
	card:SetLive(true)
	rv.glow:SetVertexColor(col[1], col[2], col[3])
	rv.rays:SetVertexColor(col[1], col[2], col[3])
	rv.flash:SetVertexColor(col[1], col[2], col[3])
	rv.ring:SetVertexColor(col[1], col[2], col[3])
	for _, w in ipairs({ rv.name, rv.rank, rv.extra, rv.note, rv.again, rv.inspect, rv.close, rv.second }) do
		w:SetAlpha(0)
	end
	rv.again:Hide()
	rv.inspect:Hide()
	rv.close:Hide()
	rv.second:Hide()
	rv.card:SetBack(self.own and self.own.def.art and self.own.def.art.back or nil)
	self:FxClear()
	rv.dim:SetAlpha(0)
	rv.glow:SetAlpha(0)
	rv.rays:SetAlpha(0)
	rv.flash:SetAlpha(0)
	rv.ring:SetAlpha(0)
	card:SetAlpha(0)
	rv:Show()
	-- (the names: the card in the colour of its rank, its rank; the condition it came in on the bar. A weapon the game
	-- does not know yet: its name as soon as it does)
	local wname = win.weapon and ns.CrateCard.WeaponName(win.weapon)
	if win.weapon then
		rv.name:SetText(wname or L["Priceless card"])
	else
		rv.name:SetText(self:PickName(win) or "?")
	end
	if win.weapon and not wname then
		self:NameLater(1)
	end
	rv.name:SetTextColor(ink[1], ink[2], ink[3])
	rv.rank:SetText(L[self.RANKS[tier].label])
	rv.rank:SetTextColor(col[1], col[2], col[3])
	-- (31 October, his word: its condition on the card, its wear, never in words: no more its word nor its bar; its forged
	-- finish)
	-- (1.15.0: frosted by Jaina, its share, before it)
	local words = self:FinishWords(win.finish, win.frost, win.frost ~= nil and win.finish ~= nil)
	if words then
		local ink = win.frost and self.FROST_INK or FINISH_INK[win.finish]
		rv.extra:SetText(words)
		rv.extra:SetTextColor(ink[1], ink[2], ink[3])
	else
		rv.extra:SetText("")
	end
	local note = (win.weapon and ns.CrateCard.WeaponNote(win.weapon)) or (win.entry and ns.CrateItems:From(win.entry)) or ""
	if second then
		note = (note ~= "" and (note .. "\n") or "") .. "|cffcc85ff" .. L["Second Chance: a new card in its place."] .. "|r"
	end
	rv.note:SetText(note)
	-- (1.14.0, after the test of the Paladin collection by its author: a card with a film of its own, Arthas, Sulfuras,
	-- the entrances on: its fanfare when the film is over)
	local film = ns.CaseFilm and ns.CaseFilm:Enabled() and self:FilmOf(win) or nil
	if not film then
		Fanfare(tier)
	end
	-- (out of the band: from the card it stopped on, as large as it, to the middle, large; a weapon of legend makes its
	-- entrance first, its model there)
	local tile = (not self.contract) and f.tiles[self.WIN] or nil
	local x0, y0 = -(self.land or 0), self.bandY
	local x1, y1 = self.cardX, self.cardY
	local b0 = f.band:GetAlpha()
	ns.Tween(0.3, function(e)
		rv.dim:SetAlpha(e)
		f.band:SetAlpha(b0 + (0.15 - b0) * e)
		if tile then
			tile.face:SetAlpha(1 - e)
		end
	end, nil, Ease.outQuad, self)
	if film and self:Film(film, x1, y1, tier, top) then
		return
	else
		if f.arm then
			ns.CrateCard.Arm(f.arm, nil)
		end
		self:CardOut(x0, y0, x1, y1, tier, top)
		-- (1.15.0: out of its ice first)
		if self.winter then
			lead = 0.3
		end
	end
	-- (1.15.0: a weapon of legend of the Winter Veil, the star behind it once it is in its card)
	if self.winter and win.weapon and lead > 0.3 then
		ns.Delay(lead + 0.3, function()
			self:CardStar(true, tier)
		end, self)
	end
	self:CardOut(x0, y0, x1, y1, tier, top)
	self:Words(0)
end

-- The card out of the band, from the card it stopped on (as large as it) to the middle, large, in its light; the flash
-- and the ring of the better ranks.
function CR:CardOut(x0, y0, x1, y1, tier, top)
	local rv = self.frame.reveal
	local card = rv.card
	local ch = self.CARD_W * 717 / 512
	local k0 = self.H / ch
	-- (1.15.0: in a whoosh, streaks of its light where it leaves the band; the light of its rank bursting out of it as it
	-- arrives in its place, the rarer the more: CR:RankBurst)
	ns.Play(SND_WHOOSH)
	local col = Colour(tier)
	if rv.streaks then
		rv.streaks:Burst(x0, y0, { col[1] * 0.5 + 0.5, col[2] * 0.5 + 0.5, col[3] * 0.5 + 0.5 }, 16, 380, 0.45, 30, 0.6)
	end
	-- (1.15.0, a case of the Winter Veil: out of the band in a block of ice that cracks as it comes, then breaks; the light
	-- of its rank bursting out of it then; the star of the Winter Veil behind it)
	local ice = self.winter
	if ice then
		self:IceOn(card)
		ns.Delay(0.56, function()
			self:IceBreak(nil, self:RevealTarget(), tier, 0.26)
		end, self)
		ns.Delay(0.84, function()
			self:CardStar(true, tier)
		end, self)
	end
	ns.Delay(ice and 0.84 or 0.5, function()
		self:RankBurst(nil, nil, tier, IsForged(self.win))
	end, self)
	ns.Tween(0.55, function(e, raw)
		local k = k0 + (1 - k0) * e
		local x = x0 + (x1 - x0) * math.min(1, raw * 1.15)
		local y = y0 + (y1 - y0) * math.min(1, raw * 1.15)
		card:SetScale(k)
		card:ClearAllPoints()
		card:SetPoint("CENTER", rv, "CENTER", x / k, y / k)
		card:SetAlpha(math.min(1, raw * 4))
		card:Show()
		rv.glow:SetAlpha(0.5 * raw)
		rv.rays:SetAlpha(((tier >= 3) and 0.6 or 0.32) * raw)
	end, nil, Ease.outBack, self)
	if tier >= 3 then
		ns.Tween(0.6, function(_, raw)
			rv.flash:SetAlpha((top and 0.95 or 0.6) * (1 - raw))
			local s = 220 + 520 * raw
			CuratorOctoFull.SetSize(rv.ring, s, s)
			rv.ring:SetAlpha(0.8 * (1 - raw))
		end, nil, Ease.linear, self, 0.2)
	end
end

-- (1.14.0) The entrance of a weapon of legend, as CS2 shows the gold of its cases: the golden card bursts in the band,
-- in a flash and a ring of gold; the weapon comes out of it turning fast, flies to the middle growing, turns there
-- slower and slower in its light; then it goes into the window of its card, which comes around it, and becomes the
-- weapon of the card (as large, turned the same way: one takes the place of the other). False: its model is not
-- standing (loaded while the band ran, out of sight: CR:Fill), the card comes out as the others. (Its model shown or
-- hidden, never faded: the client draws a model whatever its alpha.)
function CR:Entrance(x0, y0, x1, y1)
	local f = self.frame
	local rv, arm = f.reveal, f.arm
	local CC = ns.CrateCard
	if not (arm and arm.weapon and arm.weapon == self.win.weapon and CC.ArmTick(arm, 0)) then
		return false
	end
	local card = rv.card
	local OUT, HOLD, IN = self.ARM_OUT, self.ARM_HOLD, self.ARM_IN
	local total = OUT + HOLD + IN
	local S0, S1 = self.H * 1.2, self.ARM_SIZE
	-- (where it goes: the window of its card, a frame as tall as the window: its weapon as long as the one of the card)
	local k = self.CARD_W / 512
	local wx, wy = x1, y1 + (717 / 2 - (24 + 552) / 2) * k
	local S2 = (552 - 24) * k
	self.entering = true
	card:SetScale(1)
	card:ClearAllPoints()
	card:SetPoint("CENTER", rv, "CENTER", x1, y1)
	card:SetAlpha(0)
	if card.arm then
		CC.ArmShow(card.arm, false)
	end
	local function place(x, y, size)
		arm:ClearAllPoints()
		arm:SetPoint("CENTER", f, "CENTER", x, y)
		CuratorOctoFull.SetSize(arm, size, size)
		CC.ArmFit(arm)
	end
	place(x0, y0, S0)
	CC.ArmShow(arm, true)
	-- the golden card bursts: its flash, its ring of gold, where it was
	ns.Play(ns.SND.burst[5])
	ns.Play(ns.SND.whoosh)
	for _, t in ipairs({ rv.flash, rv.ring }) do
		t:ClearAllPoints()
		t:SetPoint("CENTER", rv, "CENTER", x0, y0)
	end
	ns.Tween(0.7, function(_, raw)
		rv.flash:SetAlpha(0.95 * (1 - raw))
		local s = 160 + 820 * raw
		CuratorOctoFull.SetSize(rv.ring, s, s)
		rv.ring:SetAlpha(0.9 * (1 - raw))
	end, function()
		for _, t in ipairs({ rv.flash, rv.ring }) do
			t:ClearAllPoints()
			t:SetPoint("CENTER", rv, "CENTER", x1, y1)
		end
	end, Ease.linear, self)
	-- the weapon out of it, to the middle, growing; its light behind it there
	ns.Tween(OUT, function(e)
		place(x0 + (x1 - x0) * e, y0 + (y1 - y0) * e, S0 + (S1 - S0) * e)
	end, nil, Ease.outCubic, self)
	ns.Tween(HOLD, function(_, raw)
		rv.glow:SetAlpha(0.55 * raw)
		rv.rays:SetAlpha(0.6 * raw)
	end, nil, Ease.outQuad, self, OUT * 0.6)
	-- its turn all along: fast, then slower and slower, ending turned as the weapon of its card will be then
	local pose = arm.pose
	local v0, v1, tau = self.ARM_SPIN[1], self.ARM_SPIN[2], self.ARM_SPIN[3]
	local function turned(t)
		return v1 * t + (v0 - v1) * tau * (1 - math.exp(-t / tau))
	end
	local cardEnd = CC.ARM_FACE + math.sin(total * CC.ARM_SPEED) * CC.ARM_SWING
	local phase = CuratorOctoFull.Mod((cardEnd - turned(total)) , (2 * math.pi))
	ns.Tween(total, function(_, raw)
		CC.ArmFace(arm, pose[3] + phase + turned(raw * total))
	end, nil, Ease.linear, self)
	-- into its card: the card comes around it, the weapon goes into its window and becomes the weapon of the card; a
	-- pulse of gold as it goes in
	ns.Tween(IN, function(e, raw)
		place(x1 + (wx - x1) * e, y1 + (wy - y1) * e, S1 + (S2 - S1) * e)
		card:SetAlpha(math.min(1, raw * 1.6))
		local ks = 0.9 + 0.1 * e
		card:SetScale(ks)
		card:ClearAllPoints()
		card:SetPoint("CENTER", rv, "CENTER", x1 / ks, y1 / ks)
	end, function()
		CC.Arm(arm, nil)
		if card.arm then
			CC.ArmShow(card.arm, true)
		end
		self.entering = nil
	end, Ease.outCubic, self, OUT + HOLD)
	ns.Delay(OUT + HOLD + IN * 0.4, function()
		ns.Play(ns.SND.impact[5])
		ns.Tween(0.5, function(_, raw)
			rv.flash:SetAlpha(0.6 * (1 - raw))
		end, nil, Ease.linear, self)
		-- (1.15.0: all the light of gold of its rank bursting out of its card)
		self:RankBurst(nil, nil, self.TOP, IsForged(self.win))
	end, self)
	return true
end

-- (1.14.0, after the test of the Paladin collection by its author) The film of a card when it has one: the one of its
-- entry (a figure: Arthas), the one of its weapon of legend (Sulfuras), Data/Crate*.lua.
-- (1.15.0, his word of November 11: « les entrées en scène jouées qu'une fois : si le joueur a déjà la carte, lorsqu'il
-- drop une même carte l'entrée en scène ne se joue pas ») The entrances of a case that plays them once (filmOnce,
-- Data/Crate*.lua: the Winter Veil Collection): only for a card the player did not have yet (CR:FirstTime; known once
-- for each card that comes, pick.first).
function CR:FilmOf(pick)
	if not pick then
		return nil
	end
	local film, def
	if pick.entry and pick.entry.film then
		film, def = pick.entry.film, pick.entry.def
	elseif pick.weapon then
		local wart, wdef = ns.CrateCard.WeaponArt(pick.weapon)
		film, def = wart and wart.film or nil, wdef
	end
	if film and def and def.filmOnce then
		if pick.first == nil then
			pick.first = self:FirstTime(pick)
		end
		if not pick.first then
			return nil
		end
	end
	return film
end

-- Whether the card of a pick comes to the player for the first time: for real (a case opened, a contract signed: its
-- card already kept by Cases.lua when it is shown), the only copy of it he has; a test (nothing kept), none of it yet.
-- A card he had and gave away (sold, traded, put in a contract) comes as a first time again. (1.15.1: copies, the copies
-- of it that came at once, several cases opened together: all kept before they are shown, none of them counted as had
-- before.)
function CR:FirstTime(pick, copies)
	local CS = ns.Cases
	local case = self.real or (self.own and self.own.key) or nil
	if not (CS and case and pick) then
		return true
	end
	local cards, weapons = CS:Owned(case)
	local o
	if pick.weapon then
		o = weapons[pick.weapon.id]
	elseif pick.entry then
		o = cards[pick.entry.key]
	end
	return ((o and o.n) or 0) <= (self.real and (copies or 1) or 0)
end

-- (1.15.1, his word of November 19: « quand on ouvert plus d'une caisse à la fois, on ne voit pas la cinématique des
-- carte qui ont une cinématique. C'est un bug ») The films of the cards of several cases opened at once (CR:FilmOf),
-- in the order of their places: each card with a film of its own, its film once (the same card twice: its copies come
-- with it); a case that plays its entrances once (filmOnce): only when the player had none of it before these cases,
-- for its first copy among them. Each: its film, its places (the first, the one its last image goes into), the best
-- rank among them.
function CR:LotFilms(picks)
	local function Key(p)
		if p.weapon then
			return "w" .. tostring(p.weapon.id)
		elseif p.entry then
			return "e" .. tostring(p.entry.key)
		end
		return nil
	end
	local copies = {}
	for _, p in ipairs(picks) do
		local key = Key(p)
		if key then
			copies[key] = (copies[key] or 0) + 1
		end
	end
	local list, of = {}, {}
	for i, p in ipairs(picks) do
		local key = Key(p)
		local x = key and of[key]
		if x then
			x.slots[CuratorOctoFull.Length(x.slots) + 1] = i
			x.tier = math.max(x.tier, p.tier or 0)
		elseif key then
			if p.first == nil then
				p.first = self:FirstTime(p, copies[key])
			end
			x = { film = self:FilmOf(p), slots = { i }, tier = p.tier or 0 }
			of[key] = x
			if x.film then
				list[CuratorOctoFull.Length(list) + 1] = x
			end
		end
	end
	return list
end

-- (1.14.0, after the test of the Paladin collection by its author) The film of a card (CR:FilmOf, UI/CaseFilm.lua)
-- over the scene: its last image goes into the window of the card, which comes around it there (as soon as it is
-- skipped: there, at once), in its light, its fanfare; then its words. False: no film (the entrances off).
function CR:Film(film, x1, y1, tier, top)
	local f = self.frame
	local k = self.CARD_W / 512
	-- (the window of its picture: the middle of the card, 492 x 697 points of it)
	local into = { x = x1, y = y1, w = 492 * k, h = 697 * k }
	local played = ns.CaseFilm:Play(film, f, into, function()
		self.entering = nil
		Fanfare(tier)
		self:FilmOut(x1, y1, tier, top)
		self:Words(0.3)
		-- (1.15.0: the theme of its case again, after its film)
		if f:IsShown() and not self.contract then
			self:Theme(true)
		end
	end)
	if not played then
		return false
	end
	self.entering = true
	-- (1.15.0: the theme of its case hushed while its film plays, its own sound alone)
	self:ThemeQuiet(600)
	if f.arm then
		ns.CrateCard.Arm(f.arm, nil)
	end
	return true
end

-- (the card where the last image of its film went into it: there, coming in its light; the flash and the ring of its
-- rank)
function CR:FilmOut(x1, y1, tier, top)
	local rv = self.frame.reveal
	local card = rv.card
	card:SetScale(1)
	card:ClearAllPoints()
	card:SetPoint("CENTER", rv, "CENTER", x1, y1)
	ns.Tween(0.5, function(_, raw)
		card:SetAlpha(raw)
		if raw > 0 then card:Show() end
		rv.glow:SetAlpha(0.5 * raw)
		rv.rays:SetAlpha(((tier >= 3) and 0.6 or 0.32) * raw)
	end, nil, Ease.outQuad, self)
	if tier >= 3 then
		ns.Tween(0.6, function(_, raw)
			rv.flash:SetAlpha((top and 0.95 or 0.6) * (1 - raw))
			local s = 220 + 520 * raw
			CuratorOctoFull.SetSize(rv.ring, s, s)
			rv.ring:SetAlpha(0.8 * (1 - raw))
		end, nil, Ease.linear, self, 0.45)
	end
	-- (1.15.0: the light of its rank bursting out of it, CR:RankBurst)
	ns.Delay(0.45, function()
		self:RankBurst(nil, nil, tier, IsForged(self.win))
	end, self)
	-- (1.15.0, the Winter Veil: the star behind it)
	if self.winter then
		self:CardStar(true, tier)
	end
end

-- Its words, then what it came with, then the buttons, in their time (lead: so many seconds later, after an entrance);
-- with its words, the sound of a card of the case of the month (a spell, a voice, an armour).
function CR:Words(lead)
	local rv = self.frame.reveal
	ns.Tween(0.3, function(e)
		rv.name:SetAlpha(e)
		rv.rank:SetAlpha(e)
	end, nil, Ease.outQuad, self, lead + self:T("AT_WORDS") - self:T("AT_CARD"))
	local entry = self.win and self.win.entry
	if entry then
		ns.Delay(lead + self:T("AT_WORDS") - self:T("AT_CARD"), function()
			ns.CrateItems:Play(entry, self)
		end, self)
	end
	ns.Delay(lead + self:T("AT_EXTRA") - self:T("AT_CARD"), function()
		self:Extra()
	end, self)
	ns.Delay(lead + self:T("AT_BUTTONS") - self:T("AT_CARD"), function()
		-- (1.15.4: a souvenir package rolls its bonus first, its buttons once it is told: UI/CrateSouvenir.lua)
		if self.HoldButtons and self:HoldButtons() then
			return
		end
		self:ShowButtons()
	end, self)
end

-- The buttons under the card that came out: another case (or back), inspect it, close; Second Chance while it can.
function CR:ShowButtons()
	local rv = self.frame.reveal
	-- (for real: another case while there is one and a key for it, else back to the case: a key to buy, the collection;
	-- a card come out of a contract: back to the contracts)
	if self.contract then
		rv.again:SetText(L["Back to the contracts"])
	elseif self.souv and self.SouvAgain then
		-- (1.15.4: a souvenir package, another of its month, UI/CrateSouvenir.lua)
		rv.again:SetText(self:SouvAgain())
	elseif self.real then
		local CS = ns.Cases
		rv.again:SetText((CS and CS:CanOpen(self.real)) and L["Open another case"] or L["Back to the case"])
	else
		rv.again:SetText(L["Open another case"])
	end
	rv.again:Show()
	rv.inspect:Show()
	rv.close:Show()
	-- (1.15.3: Second Chance, while a use of it is left)
	local second = self:CanSecond()
	if second then
		local left = ns.Talents:Charges("second")
		rv.second:SetText("|T" .. ns.Talents:Icon(ns.Talents.BY.second) .. ":16:16:0:0|t  " .. string.format(L["Second Chance (%d)"], left))
		rv.second:Show()
	end
	ns.Tween(0.25, function(e)
		rv.again:SetAlpha(e)
		rv.inspect:SetAlpha(e)
		rv.close:SetAlpha(e)
		if second then
			rv.second:SetAlpha(e)
		end
	end, nil, Ease.outQuad, self)
end

-- (1.15.3, his words of November 23: Second Chance made a talent to use, Talents.lua) Whether the card that came out can be
-- drawn again: a case opened alone for real (not several at once, not a contract), its card as it came, a use of Second
-- Chance left (Cases.lua: CS:CanRedraw).
function CR:CanSecond()
	if not self.real or self.many or self.contract or self.state ~= "out" or not self.opened then
		return false
	end
	local CS = ns.Cases
	return (CS and CS.CanRedraw and CS:CanRedraw(self.opened.i)) and true or false
end

function CR:SecondTip(b)
	local TL = ns.Talents
	if not TL then
		return
	end
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	GameTooltip:AddLine(TL:Name("second"), 0.8, 0.52, 1)
	GameTooltip:AddLine(L["This card drawn again: a new card in its place (its rank, its card, its finish, its frost, its wear), and you keep the new one, whatever it is."], 1, 1, 1, true)
	local left, most, back = TL:Charges("second")
	GameTooltip:AddLine(string.format(L["Uses left: %d / %d"], left, most), 1, 0.8, 0.32)
	if back > 0 then
		GameTooltip:AddLine(string.format(L["Next one back in %s."], ns.Duration(back)), 0.62, 0.62, 0.68)
	end
	GameTooltip:Show()
end

-- Second Chance: the card that came out drawn again (Cases.lua: CS:Redraw); what shows goes, the band comes back and
-- runs to the new one, as the case opened. A use of it spent.
function CR:Second()
	local f = self.frame
	local rv = f and f.reveal
	if not (rv and rv:IsShown() and rv.again:IsShown()) or self.spinning or not self:CanSecond() then
		return
	end
	local rec, why = ns.Cases:Redraw(self.opened.i)
	if not rec then
		ns.Play(ns.SND.close)
		if why == "talent" then
			ns.Print(L["Second Chance: no use left."])
		end
		return
	end
	ns.Play(ns.SND.click)
	GameTooltip:Hide()
	self:CloseInspect(true)
	ns.CancelOwner(self)
	-- (what the card that went had: its film, its weapon, its lights, the sound of its band)
	self.entering = nil
	if ns.CaseFilm then
		ns.CaseFilm:Stop()
	end
	if f.arm then
		ns.CrateCard.Arm(f.arm, nil)
	end
	self:FxClear()
	self:FxClear(f.stage)
	self:RollQuiet(0)
	self:Smear(f.tiles, 0, f.band)
	if self.winter then
		self:CardStar(false)
	end
	rv:Hide()
	rv:SetAlpha(1)
	self:ResetBand()
	self.opened = rec
	self.forced = self:Forced(rec)
	self.pending, self.pendingHow = rec, "second"
	-- (when it is the last one: said, the time before one comes back)
	local left, _, back = ns.Talents:Charges("second")
	if left <= 0 and back > 0 then
		ns.Print(string.format(L["Second Chance: that was the last one, the next one back in %s."], ns.Duration(back)))
	end
	self.state = "opening"
	-- (the band again, filled, in its whoosh: as the case opened, CR:Open; the case stays open)
	self:Fill(self.forced.tier, self.forced.finish)
	f.band:SetAlpha(0)
	f.band:Show()
	ns.Play(SND_WHOOSH)
	ns.Tween(0.25, function(e)
		f.band:SetAlpha(e)
		f.band:ClearAllPoints()
		f.band:SetPoint("CENTER", f, "CENTER", 0, self.bandY - 16 * (1 - e))
	end, nil, Ease.outQuad, self)
	ns.Delay(self:T("AT_RUN") - self:T("AT_BAND"), function()
		self:Spin()
	end, self)
end

-- The name of the weapon that came out, once the game knows it (asked again a while).
function CR:NameLater(n)
	ns.Delay(0.25, function()
		local w = self.win and self.win.weapon
		local name = w and ns.CrateCard.WeaponName(w)
		if name then
			self.frame.reveal.name:SetText(name)
		elseif w and n < 40 then
			self:NameLater(n + 1)
		end
	end, self)
end

-- What the card came with: its forged finish, the note (what its weapon is); the thunder over it when it came
-- thunderforged, the light of the titans when titanforged.
function CR:Extra()
	local rv = self.frame.reveal
	ns.Tween(0.35, function(e)
		rv.extra:SetAlpha(e)
		rv.note:SetAlpha(e)
	end, nil, Ease.outQuad, self)
	local finish = self.win.finish
	if finish == "thunder" then
		ns.Play(ns.SND.thunder)
		ns.Delay(0.12, function()
			ns.Play(ns.SND.thunderRoll)
		end, self)
		self:Thunderstrike()
	elseif finish == "titan" then
		-- (1.14.0, his word: the toast of a warforged item of the game, at once; no blow, no chime before it)
		ns.Play(ns.SND.titanFanfare)
		self:PrismStrike()
	end
	-- (1.15.0, his word: frosted by Jaina, after its forged finish, its frost over it)
	local fz = self.win.frost
	if fz then
		local win = self.win
		ns.Delay(finish and 0.75 or 0, function()
			if self.win == win and self.frame.reveal:IsShown() then
				self:FrostStrike(nil, nil, fz)
			end
		end, self)
	end
end

-------------------------------------------------------------------------------
-- (1.14.0) The coming of a forged card, as in the boosters: its pieces (UI/Booster.lua: B:Ring, B:Flare, B:Beam,
-- B:Spikes, B:Bolts, B:Flash, B:EdgeGlow, B:Shake), then the lightning that strikes a thunderforged card and the light
-- of the prism through a titanforged one (UI/Booster.lua: B:Thunderstrike; UI/Forge.lua: B:TitanStrike).
-- (1.15.0, his word: the effects of the thunderforged and titanforged cards when several cases are opened at once too)
-- Its pieces stand on a stage (st): the reveal of the card of one case (f.reveal), or the window of the cards of several
-- (f.lot.stage, CR:LotView). A strike falls on a target (tg): its card, its middle on the screen (x, y from the middle of
-- the window), its size there (w, h), how large its pieces are (s: 1 for the card of one case), what holds the card
-- (anchor: its middle there at ax, ay) and the rays of the prism that turn behind it. Without them: the card of the
-- reveal, in its place.
-------------------------------------------------------------------------------
local WHITE, PEARL, CYAN, ROSE = { 1, 1, 1 }, { 1, 0.97, 0.92 }, { 0.55, 0.92, 1 }, { 1, 0.6, 0.92 }
local STORM, STORM_PALE = { 0.55, 0.8, 1 }, { 0.9, 0.97, 1 }
local SPECTRUM = {
	{ 1, 0.35, 0.4 }, { 1, 0.72, 0.3 }, { 1, 0.96, 0.45 }, { 0.42, 1, 0.55 }, { 0.38, 0.85, 1 }, { 0.52, 0.5, 1 }, { 0.92, 0.48, 1 },
}

-- The pieces of a stage, made once: st, the table they go in; owner, the frame they cover; under, over: the levels of
-- what goes behind its cards and over them (the flash and the light along the edges 40 higher); more: so many times the
-- sparks of one card (a stage where several burst at once).
function CR:BuildFx(st, owner, under, over, more)
	local m = more or 1
	local bk = CreateFrame("Frame", nil, owner)
	bk:SetAllPoints()
	bk:SetFrameLevel(under)
	st.behind = bk
	st.prismRays = { Tex(bk, "BORDER", 3, "PrismRays", "ADD"), Tex(bk, "BORDER", 4, "PrismRays", "ADD") }
	-- (its pillars of light three by three: on a stage of several, three for each card, CR:BeamSet)
	st.beams = {}
	for i = 1, 3 * ((m > 1) and self.AT_ONCE or 1) do
		st.beams[i] = Tex(bk, "ARTWORK", 2, "Beam", "ADD")
	end
	st.spikes = Tex(bk, "ARTWORK", 1, "Spikes", "ADD")
	local fx = CreateFrame("Frame", nil, owner)
	fx:SetAllPoints()
	fx:SetFrameLevel(over)
	st.fx = fx
	st.lightning = {}
	for i = 1, 2 do
		local b = Tex(fx, "OVERLAY", 5, "Lightning", "ADD")
		if i == 2 then
			b:SetTexCoord(1, 0, 0, 1)
		end
		st.lightning[i] = b
	end
	st.bolts = {}
	for i = 1, 3 do
		st.bolts[i] = Tex(fx, "OVERLAY", 3, "StrikeBolt", "ADD")
	end
	st.rings = {}
	for i = 1, math.floor(12 * m) do
		st.rings[i] = Tex(fx, "OVERLAY", 2, "Ring", "ADD")
	end
	st.flare = Tex(fx, "OVERLAY", 4, "Flare", "ADD")
	st.prismFlash = Tex(fx, "OVERLAY", 2, "PrismRays", "ADD")
	if ns.Particles then
		st.sparks = ns.Particles:New(fx, math.floor(40 * m))
		st.streaks = ns.Particles:New(fx, math.floor(60 * m), "Streak")
		st.stars = ns.Particles:New(fx, math.floor(40 * m), "Twinkle")
		st.shards = ns.Particles:New(fx, math.floor(30 * m), "PrismShard", "ADD", 4)
		st.shards.spin = true
		st.motes = ns.Particles:New(fx, math.floor(30 * m))
	end
	local top = CreateFrame("Frame", nil, owner)
	top:SetAllPoints()
	top:SetFrameLevel(over + 40)
	st.edge = Tex(top, "OVERLAY", 5, "Edge", "ADD")
	st.edge:SetAllPoints()
	st.white = top:CreateTexture(nil, "OVERLAY", nil, 7)
	st.white:SetAllPoints()
	CuratorOctoFull.ColorTexture(st.white, 1, 1, 1, 1)
	st.prisms, st.shakes = {}, {}
	self:FxClear(st)
	return st
end

-- The card of the reveal, as a strike takes it: in its place, its pieces as large as they were made.
function CR:RevealTarget()
	local rv = self.frame.reveal
	local x, y = self.cardX or 0, self.cardY or 0
	return { card = rv.card, x = x, y = y, w = rv.card.W, h = rv.card.H, s = 1, anchor = rv, ax = x, ay = y, rays = rv.prismRays }
end

-- The first of the three pillars of light of a card on a stage, less one: the three after the last ones given (a stage
-- of one card: always the same three).
function CR:BeamSet(st)
	local sets = math.floor(CuratorOctoFull.Length(st.beams) / 3)
	if sets <= 1 then
		return 0
	end
	st.beamSet = CuratorOctoFull.Mod((st.beamSet or 0) , sets) + 1
	return (st.beamSet - 1) * 3
end

-- Everything of a coming gone at once, on a stage (nil: the reveal; a new card, the scene shown again).
function CR:FxClear(st)
	st = st or (self.frame and self.frame.reveal)
	if not (st and st.fx) then
		return
	end
	ns.CancelOwner(st.fx)
	for _, t in ipairs({ st.flare, st.prismFlash, st.spikes, st.edge, st.white, st.prismRays[1], st.prismRays[2] }) do
		t:SetAlpha(0)
	end
	for _, list in ipairs({ st.beams, st.lightning, st.bolts, st.rings }) do
		for _, t in ipairs(list) do
			t:SetAlpha(0)
			t.busy = false
		end
	end
	for _, p in ipairs({ st.sparks, st.streaks, st.stars, st.shards, st.motes }) do
		if p and p.Clear then
			p:Clear()
		end
	end
	for rays in pairs(st.prisms or {}) do
		rays[1]:SetAlpha(0)
		rays[2]:SetAlpha(0)
	end
	st.prisms, st.prism = {}, nil
	-- (1.15.0: the circles of the magic of Jaina)
	for _, t in ipairs(st.sigils or {}) do
		t:SetAlpha(0)
		t.busy = false
	end
	self:Unshake(st)
end

-- The cards of a stage that shook back where they are (card: that one only).
function CR:Unshake(st, card)
	st = st or (self.frame and self.frame.reveal)
	if not (st and st.shakes) then
		return
	end
	for c, sh in pairs(st.shakes) do
		if not card or c == card then
			if sh.shook then
				local k = c:GetScale()
				c:ClearAllPoints()
				c:SetPoint("CENTER", sh.anchor, "CENTER", sh.ax / k, sh.ay / k)
			end
			st.shakes[c] = nil
		end
	end
	st.shook = next(st.shakes) ~= nil or nil
end

-- Each frame of a stage: the light of the prism turning behind its cards; the cards shaking, dying away.
function CR:FxTick(elapsed, st)
	st = st or self.frame.reveal
	for rays, pr in pairs(st.prisms or {}) do
		pr.ang = pr.ang + pr.spin * elapsed
		pr.k = pr.k + (1 - pr.k) * math.min(1, elapsed * 3)
		local d = pr.size * pr.k
		local a, b = rays[1], rays[2]
		a:ClearAllPoints()
		a:SetPoint("CENTER", st.behind, "CENTER", pr.x, pr.y)
		CuratorOctoFull.SetSize(a, d, d)
		CuratorOctoFull.SetRotation(a, pr.ang)
		b:ClearAllPoints()
		b:SetPoint("CENTER", st.behind, "CENTER", pr.x, pr.y)
		CuratorOctoFull.SetSize(b, d * 0.68, d * 0.68)
		CuratorOctoFull.SetRotation(b, -pr.ang * 1.6 + 0.4)
	end
	-- (the weapon of a priceless card making its entrance over the card of the reveal: it does not shake meanwhile)
	if st.shakes and not (self.entering and st == self.frame.reveal) then
		for c, sh in pairs(st.shakes) do
			sh.t = math.max(0, sh.t - elapsed)
			local amp = sh.amp * sh.t / sh.dur
			local k = c:GetScale()
			c:ClearAllPoints()
			c:SetPoint("CENTER", sh.anchor, "CENTER", (sh.ax + (math.random() * 2 - 1) * amp) / k, (sh.ay + (math.random() * 2 - 1) * amp) / k)
			sh.shook = true
			st.shook = true
			if sh.t <= 0 then
				self:Unshake(st, c)
			end
		end
	end
end

-- A card shakes, dying away (the stronger shake wins), on a stage (tg: the card and where it is held; nil: the reveal).
function CR:FxShake(dur, amp, st, tg)
	st = st or self.frame.reveal
	tg = tg or self:RevealTarget()
	st.shakes = st.shakes or {}
	local c = tg.card
	local sh = st.shakes[c]
	local left = (sh and sh.t > 0) and sh.amp * sh.t / sh.dur or 0
	if amp >= left then
		st.shakes[c] = { t = dur, dur = dur, amp = amp, anchor = tg.anchor, ax = tg.ax or 0, ay = tg.ay or 0, shook = sh and sh.shook }
	end
end

-- A shock wave: a ring that grows from (x, y) to size and fades (file: "Ring", soft, or "Shock", a sharp front; flat: its
-- height for a width of 1, a wave along the ground).
function CR:FxRing(x, y, color, size, dur, alpha, delay, file, flat, st)
	st = st or self.frame.reveal
	local r
	for _, t in ipairs(st.rings) do
		if not t.busy then
			r = t
			break
		end
	end
	if not r then
		return
	end
	r.busy = true
	r:SetTexture(ns.MEDIA .. (file or "Ring"))
	r:ClearAllPoints()
	r:SetPoint("CENTER", st.fx, "CENTER", x, y)
	r:SetVertexColor(color[1], color[2], color[3])
	CuratorOctoFull.SetSize(r, 1, 1)
	r:SetAlpha(0)
	local fl = flat or 1
	ns.Tween(dur or 0.6, function(e, raw)
		local k = (size or 400) * (0.15 + 0.85 * e)
		CuratorOctoFull.SetSize(r, k, k * fl)
		r:SetAlpha((alpha or 0.8) * (1 - raw) * math.min(1, raw * 8))
	end, function()
		r:SetAlpha(0)
		r.busy = false
	end, Ease.outCubic, st.fx, delay)
end

-- The long streak of light of an impact, across (x, y).
function CR:FxFlare(x, y, color, width, dur, alpha, st)
	st = st or self.frame.reveal
	local f = st.flare
	f:ClearAllPoints()
	f:SetPoint("CENTER", st.fx, "CENTER", x, y)
	f:SetVertexColor(color[1], color[2], color[3])
	-- (1.15.0: a piece of which there is one: what it did stopped, never two at once on it)
	ns.CancelTween(f.tw)
	f.tw = ns.Tween(dur or 0.5, function(e, raw)
		CuratorOctoFull.SetSize(f, math.max(1, width * (0.3 + 0.7 * e)), 46 + 34 * (1 - raw))
		f:SetAlpha((alpha or 1) * (1 - raw) ^ 1.3)
	end, function()
		f:SetAlpha(0)
	end, Ease.outCubic, st.fx)
end

-- A pillar of light out of (x, y), up, w wide and h high: it shoots out, then narrows and fades.
function CR:FxBeam(i, x, y, color, w, h, dur, alpha, st)
	st = st or self.frame.reveal
	local b = st.beams[i]
	b:ClearAllPoints()
	b:SetPoint("BOTTOM", st.behind, "CENTER", x, y)
	b:SetVertexColor(color[1], color[2], color[3])
	CuratorOctoFull.SetSize(b, 1, 1)
	ns.CancelTween(b.tw)
	b.tw = ns.Tween(dur, function(_, raw)
		local out = Ease.outCubic(math.min(1, raw / 0.16))
		CuratorOctoFull.SetSize(b, math.max(1, w * (1 - 0.55 * raw)), math.max(1, h * out))
		local fade = raw < 0.16 and 1 or (1 - (raw - 0.16) / 0.84) ^ 1.4
		b:SetAlpha((alpha or 1) * fade)
	end, function()
		b:SetAlpha(0)
	end, Ease.linear, st.fx)
end

-- Needles of light bursting out behind (x, y).
function CR:FxSpikes(x, y, color, size, dur, alpha, st)
	st = st or self.frame.reveal
	local t = st.spikes
	t:ClearAllPoints()
	t:SetPoint("CENTER", st.behind, "CENTER", x, y)
	t:SetVertexColor(color[1], color[2], color[3])
	local turn = (math.random() - 0.5) * 0.6
	ns.CancelTween(t.tw)
	t.tw = ns.Tween(dur or 0.5, function(e, raw)
		local k = size * (0.35 + 0.65 * e)
		CuratorOctoFull.SetSize(t, k, k)
		CuratorOctoFull.SetRotation(t, turn * raw)
		t:SetAlpha((alpha or 1) * (1 - raw) ^ 1.5)
	end, function()
		t:SetAlpha(0)
	end, Ease.outCubic, st.fx)
end

-- Lightning around (x, y) for an instant.
function CR:FxBolts(x, y, size, color, st)
	st = st or self.frame.reveal
	for i, t in ipairs(st.bolts) do
		local i, t = i, t; local a = math.random() * math.pi * 2
		t:ClearAllPoints()
		t:SetPoint("CENTER", st.fx, "CENTER", x + math.cos(a) * size * 0.12, y + math.sin(a) * size * 0.12)
		CuratorOctoFull.SetSize(t, size * (0.8 + 0.3 * math.random()), size * (0.8 + 0.3 * math.random()))
		CuratorOctoFull.SetRotation(t, math.random() * math.pi * 2)
		t:SetVertexColor(color[1], color[2], color[3])
		ns.Tween(0.22, function(_, raw)
			t:SetAlpha((raw < 0.3 and 1 or (1 - raw) / 0.7) * (0.55 + 0.45 * math.random()))
		end, function()
			t:SetAlpha(0)
		end, Ease.linear, st.fx, (i - 1) * 0.04)
	end
	ns.Play(ns.SND.crackle)
end

-- The flash over the whole screen; the light along its edges, swelling at once and dying away.
function CR:FxFlash(color, peak, dur, st)
	st = st or self.frame.reveal
	local f = st.white
	f:SetVertexColor(color[1], color[2], color[3])
	f:SetAlpha(peak)
	ns.CancelTween(f.tw)
	f.tw = ns.Tween(dur, function(e)
		f:SetAlpha(peak * (1 - e))
	end, nil, Ease.outQuad, st.fx)
end

function CR:FxEdge(color, peak, dur, st)
	st = st or self.frame.reveal
	local e = st.edge
	e:SetVertexColor(color[1], color[2], color[3])
	ns.CancelTween(e.tw)
	e.tw = ns.Tween(dur, function(_, raw)
		if raw < 0.12 then
			e:SetAlpha(peak * raw / 0.12)
		else
			e:SetAlpha(peak * (1 - (raw - 0.12) / 0.88) ^ 1.3)
		end
	end, function()
		e:SetAlpha(0)
	end, Ease.linear, st.fx)
end

-- Thunderforged: a bolt of lightning falls from the sky on the card, three times bright; the screen goes white and
-- blue, lightning crackles around it, waves, sparks; the card shakes; its own lightning strikes it at once.
function CR:Thunderstrike(st, tg)
	st = st or self.frame.reveal
	tg = tg or self:RevealTarget()
	local x, y, c = tg.x, tg.y, tg.card
	local h, s = tg.h or c.H, tg.s or 1
	for i, b in ipairs(st.lightning) do
		local i, b = i, b; b:ClearAllPoints()
		b:SetPoint("BOTTOM", st.fx, "CENTER", x + (i - 1.5) * 14 * s, y - 30 * s)
		CuratorOctoFull.SetSize(b, (i == 1 and 190 or 120) * s, 1150)
		ns.Tween(0.55, function(_, raw)
			-- (three strokes, the last one fading)
			local k = (raw < 0.12 and 1) or (raw < 0.2 and 0.25) or (raw < 0.34 and 0.95) or (raw < 0.42 and 0.3) or (1 - raw) / 0.58 * 0.9
			b:SetAlpha(k * (i == 1 and 1 or 0.6))
		end, function()
			b:SetAlpha(0)
		end, Ease.linear, st.fx, (i - 1) * 0.05)
	end
	self:FxFlash({ 0.82, 0.92, 1 }, 0.5, 0.5, st)
	self:FxEdge(STORM, 0.62, 1.1, st)
	self:FxBolts(x, y, 520 * s, STORM_PALE, st)
	ns.Delay(0.2, function()
		self:FxBolts(x, y + 30 * s, 600 * s, STORM, st)
	end, st.fx)
	self:FxRing(x, y, STORM, 640 * s, 0.6, 0.85, 0, "Shock", nil, st)
	self:FxRing(x, y, WHITE, 420 * s, 0.5, 0.5, 0.05, nil, nil, st)
	self:FxRing(x, y - h / 2 + 10 * s, STORM_PALE, 760 * s, 0.6, 0.6, 0.02, "Shock", 0.3, st)
	if st.streaks then
		st.streaks:Burst(x, y, STORM_PALE, 34, 560 * s, 0.6, 40 * s, 0.8)
		st.sparks:Burst(x, y, STORM, 26, 300 * s, 0.9, 20 * s)
		st.stars:Burst(x, y, WHITE, 10, 220 * s, 1.0, 22 * s)
	end
	self:FxShake(0.45, 11 * s, st, tg)
	c:Strike()
end

-- (1.15.0, his word of November 11) Frosted by Jaina: the cold of her magic falls on it: a flash of icy white, waves of
-- frost, shards of ice, flakes and stars bursting out of it, a gust of the snow of the room; its frost spreading over it
-- from its corners as far as its share (card:SetFrost(p, true)); a frost nova and the shimmer of the game.
function CR:FrostStrike(st, tg, p, quiet)
	st = st or self.frame.reveal
	tg = tg or self:RevealTarget()
	local x, y, c = tg.x, tg.y, tg.card
	local w, h, s = tg.w or c.W, tg.h or c.H, tg.s or 1
	-- (his word of November 11, 22 h 03: « améliore aussi les effets et les sound effects de Givrée par Jaina ») The magic
	-- of Jaina: her circle of frost under the card, turning, the cold gathering into it (its sound: the cold gathering);
	-- then it strikes: the frost nova, its light, its waves, a ring of needles of ice, pieces of ice off the card, the
	-- snow thrown up, the frost over the edges of the screen; its frost spreading over the card as its shine rings; the
	-- circle going, turning still.
	if not quiet then
		PlayAny(SND_ICE_CAST)
	end
	self:Sigil(st, x, y, h * 1.35, 2.1)
	if st.stars then
		st.stars:Gather(x, y, ICE, 18, h * 0.85, 0.42, 14 * s)
		st.motes:Gather(x, y, SNOW_C, 14, h * 0.7, 0.42, 10 * s)
	end
	local fx = st.fx
	ns.Delay(0.42, function()
		if not quiet then
			PlayAny(SND_NOVA)
			ns.Delay(0.24, function()
				PlayAny(SND_FROST_SHINE)
			end, fx)
		end
		self:FxFlash({ 0.78, 0.92, 1 }, quiet and 0.18 or 0.42, 0.65, st)
		self:FxEdge(ICE, 0.5, 1.4, st)
		self:FxRing(x, y, ICE, 640 * s, 0.7, 0.8, 0, "Shock", nil, st)
		self:FxRing(x, y, ICE, 980 * s, 0.8, 0.95, 0.02, "VeilFrostRing", nil, st)
		self:FxRing(x, y, SNOW_C, 420 * s, 0.55, 0.55, 0.08, nil, nil, st)
		self:FxRing(x, y - h * 0.45, ICE, 820 * s, 0.75, 0.5, 0.04, "Shock", 0.3, st)
		if st.shards then
			st.shards:Burst(x, y, ICE, 12, 460 * s, 1.15, 30 * s, 1, 0.7)
			st.shards:Burst(x, y, SNOW_C, 8, 320 * s, 1.0, 22 * s, 1, 0.6)
			st.stars:Burst(x, y, WHITE, 10, 240 * s, 1.1, 22 * s)
			st.motes:Burst(x, y, SNOW_C, 16, 200 * s, 1.5, 14 * s)
		end
		self:Shatter(x, y, w * 1.05, h * 1.05, math.floor(16 * math.min(1, s * 1.4)), 320 * s, 48 * s, 130 * s)
		self:FxShake(0.3, 5 * s, st, tg)
		self:SnowGust(x, y, 20, w * 0.9)
		if not quiet then
			self:WinterFrost(0.88, 1.7)
		end
		c:SetFrost(p, true)
	end, fx)
end

-- Titanforged: the light of a prism goes through it: a white light, bursting out of it in all the colours; behind it,
-- wheels of rays of the rainbow that turn and stay; a pillar of white light edged with blue and rose; waves of each
-- colour one after the other; shards of crystal and stars of every colour; motes rising; its colours go once round the
-- rainbow, bright.
function CR:PrismStrike(st, tg)
	st = st or self.frame.reveal
	tg = tg or self:RevealTarget()
	local x, y, c = tg.x, tg.y, tg.card
	local w, h, s = tg.w or c.W, tg.h or c.H, tg.s or 1
	self:FxFlash(PEARL, 0.55, 0.7, st)
	self:FxEdge(PEARL, 0.6, 1.5, st)
	local fl = st.prismFlash
	local turn = (math.random() - 0.5) * 0.5
	fl:ClearAllPoints()
	fl:SetPoint("CENTER", st.fx, "CENTER", x, y)
	ns.CancelTween(fl.tw)
	fl.tw = ns.Tween(0.95, function(e, raw)
		local d = h * (1.2 + 2.4 * e)
		CuratorOctoFull.SetSize(fl, d, d)
		CuratorOctoFull.SetRotation(fl, turn * raw)
		fl:SetAlpha((raw < 0.08) and (raw / 0.08) or (1 - raw) ^ 1.6)
	end, function()
		fl:SetAlpha(0)
	end, Ease.outCubic, st.fx)
	-- (the wheels of rays behind it, its own: they turn as long as the card is there)
	local rays = tg.rays or st.prismRays
	local pr = { size = h * 2.6, k = 0.55, ang = math.random() * 6.28, spin = 0.16, x = x, y = y }
	st.prisms = st.prisms or {}
	st.prisms[rays] = pr
	if rays == st.prismRays then
		st.prism = pr
	end
	for i, t in ipairs(rays) do
		local i, t = i, t; t:SetVertexColor(1, 1, 1)
		local to = (i == 1) and 1 or 0.75
		ns.Tween(0.35, function(e)
			t:SetAlpha(to * e)
		end, nil, Ease.outQuad, st.fx)
		-- (then they stay, softer, as long as the card is there)
		ns.Tween(1.6, function(e)
			t:SetAlpha(to * (1 - 0.5 * e))
		end, nil, Ease.inOutQuad, st.fx, 3.2)
	end
	local foot = y - h * 0.45
	local o = self:BeamSet(st)
	self:FxBeam(o + 1, x, foot, PEARL, 300 * s, 1400, 1.5, 1, st)
	self:FxBeam(o + 2, x - 26 * s, foot, CYAN, 220 * s, 1250, 1.6, 0.55, st)
	self:FxBeam(o + 3, x + 26 * s, foot, ROSE, 220 * s, 1250, 1.6, 0.55, st)
	for i, col in ipairs(SPECTRUM) do
		self:FxRing(x, y, col, (560 + 70 * i) * s, 0.85, 0.7, 0.035 * (i - 1), "Shock", nil, st)
	end
	self:FxRing(x, y, WHITE, 1250 * s, 1.0, 0.45, 0.1, "Shock", nil, st)
	self:FxRing(x, y - h * 0.5, PEARL, 1050 * s, 0.8, 0.55, 0.02, "Shock", 0.3, st)
	self:FxSpikes(x, y, PEARL, 980 * s, 0.7, 0.9, st)
	self:FxFlare(x, y, PEARL, 1400 * s, 0.7, 0.9, st)
	if st.shards then
		for _, col in ipairs(SPECTRUM) do
			st.shards:Burst(x, y, col, 3, 560 * s, 1.15, 34 * s, 1, 0.7)
			st.stars:Burst(x, y, col, 2, 300 * s, 1.1, 22 * s)
		end
		st.streaks:Burst(x, y, PEARL, 30, 620 * s, 0.7, 40 * s, 0.8)
		st.stars:Burst(x, y, WHITE, 8, 220 * s, 1.0, 22 * s)
		ns.Delay(0.24, function()
			self:FxRing(x, y, PEARL, 520 * s, 0.5, 0.6, 0, "Shock", nil, st)
			for i = 1, CuratorOctoFull.Length(SPECTRUM), 2 do
				st.shards:Burst(x, y, SPECTRUM[i], 1, 380 * s, 1.0, 26 * s, 1, 0.6)
			end
			st.stars:Burst(x, y, PEARL, 6, 200 * s, 0.9, 20 * s)
		end, st.fx)
		for k = 0, 2 do
			local k = k; ns.Delay(0.15 + 0.35 * k, function()
				for i = 1 + k, CuratorOctoFull.Length(SPECTRUM), 3 do
					st.motes:Rise(x - w * 0.7, x + w * 0.7, y - h * 0.5, SPECTRUM[i], 4, 300 * s, 2.2, 14 * s)
				end
			end, st.fx)
		end
	end
	self:FxShake(0.4, 8 * s, st, tg)
	c:Flourish()
	c:Sweep(1.2)
end

-- The cards of the band as they were before it stopped: none lit, none dimmed.
function CR:ResetBand()
	for _, t in ipairs(self.frame.tiles) do
		t:SetAlpha(1)
		t.face:SetScale(1)
		t.face:SetAlpha(1)
		t.glow:SetAlpha(0)
	end
end

-- Everything that runs stopped (the scene closed, a new case): its moves, its lights, the band as it stands.
function CR:Stop()
	ns.CancelOwner(self)
	self:ClearBatch()
	self.spinning = false
	self.lidOpen = nil
	-- (1.15.0: the whirr of a run, what bursts over the case and its bands, the room as it was)
	self:RollQuiet(0)
	self.focus, self.markAt = 0, nil
	local f = self.frame
	if not f then
		return
	end
	self:FxClear(f.stage)
	self:Smear(f.tiles, 0, f.band)
	self:ResetBand()
	-- (1.15.0: what bursts of the Winter Veil gone, its frost back to rest)
	self:WinterClear()
	f.reveal:Hide()
	f.reveal:SetAlpha(1)
	-- (1.15.0: the bands of several cases, their cards)
	for _, r in ipairs(f.reels or {}) do
		r:Hide()
		r:SetAlpha(1)
	end
	if f.lot then
		f.lot:Hide()
		f.lot:SetAlpha(1)
		self:FxClear(f.lot.stage)
	end
	self.many, self.lot = nil, nil
	if f.fast then
		f.fast:SetAlpha(1)
	end
	-- (an entrance cut short: its weapon gone, its lights back over the card; a film, stopped, its sound with it)
	self.entering = nil
	if ns.CaseFilm then
		ns.CaseFilm:Stop()
	end
	local rv = f.reveal
	for _, t in ipairs({ rv.flash, rv.ring }) do
		t:ClearAllPoints()
		t:SetPoint("CENTER", rv, "CENTER", self.cardX or 0, self.cardY or 0)
	end
end

-------------------------------------------------------------------------------
-- (1.15.0, his word: the opening of the cases made far better: quick if wanted, two seconds; up to five cases at once,
-- five bands) Several cases at once: their cases and their keys go, their cards drawn and kept (Cases.lua) before
-- anything is shown; the case opens and goes, a band for each card comes in its place, one under the other, and they
-- run together, stopping one after the other from the top; then their cards come out side by side, each inspected with
-- a click. Nothing tells them before the bands stop (CR:Hiding: "opening", "spin").
-------------------------------------------------------------------------------
-- How many cases the button opens now: the number chosen (db.caseAtOnce), never more than CR.AT_ONCE nor, for real,
-- than the cases of the edition (its keys are bought with the button of the keys: CR:KeysShort).
function CR:AtOnceCap()
	local cap = self.AT_ONCE
	local CS = ns.Cases
	if self.real and CS then
		cap = math.min(cap, CS:Count(self.real))
	end
	return math.max(1, cap)
end

function CR:AtOnce()
	local n = math.floor(tonumber(ns.db and ns.db.caseAtOnce) or 1)
	return math.max(1, math.min(n, self:AtOnceCap()))
end

-- The keys n cases at once lack (the keys of the day of Master Key counted, 1.15.0: two a day), 0 when there are enough
-- (or not for real).
function CR:KeysShort(n)
	local CS = ns.Cases
	if not (self.real and CS) then
		return 0
	end
	local TL = ns.Talents
	local free = (TL and TL.UsesLeft and TL:UsesLeft("masterkey")) or ((TL and TL.Ready and TL:Ready("masterkey")) and 1 or 0)
	local have = CS:Keys(self.real) + free
	return math.max(0, (tonumber(n) or 1) - have)
end

function CR:StepAtOnce(d)
	local f = self.frame
	if not (f and ns.db) or self.state ~= "case" then
		return
	end
	local was = self:AtOnce()
	local n = math.max(1, math.min(self:AtOnceCap(), was + (tonumber(d) or 0)))
	if n == was then
		return
	end
	ns.db.caseAtOnce = n
	ns.Play(ns.SND.click)
	f.key.armed = nil
	self:PaintReal()
	local owner = GameTooltip:IsShown() and GameTooltip:GetOwner()
	if owner and (owner == f.less or owner == f.more) then
		self:CountTip(owner)
	end
end

function CR:CountTip(b)
	GameTooltip:SetOwner(b, "ANCHOR_TOP")
	GameTooltip:AddLine(string.format(L["Cases to open at once: %d"], self:AtOnce()), 1, 1, 1)
	GameTooltip:AddLine(L["One to five, a band for each, all running together (Shift: straight to the end)."], 0.85, 0.85, 0.85, true)
	-- (never more than the cases there are: how many, and their keys)
	local CS = ns.Cases
	if self.real and CS then
		GameTooltip:AddLine(string.format(L["Cases to open: %d  ·  Keys: %d"], CS:Count(self.real), CS:Keys(self.real)), 1, 0.82, 0.25)
	end
	GameTooltip:Show()
end

-- The button that opens them, its arrows, the option of the quick opening.
function CR:PaintCount()
	local f = self.frame
	if not (f and f.less) then
		return
	end
	local n = self:AtOnce()
	f.open:SetText(n >= 2 and string.format(L["Open %d cases at once"], n) or L["Open the case"])
	local idle = self.state == "case" or self.state == nil
	CuratorOctoFull.SetEnabled(f.less, idle and n > 1)
	CuratorOctoFull.SetEnabled(f.more, idle and n < self:AtOnceCap())
	f.fast:SetChecked(self:Fast())
	f.fast:SetAlpha(idle and 1 or 0.4)
end

-- The card a band stops on, from what was drawn (fo: CR:Forced for real; a test: its rank, its finish drawn).
function CR:WinOf(fo)
	local win = self:Pick(fo.tier, fo)
	if fo.real then
		win.wear, win.finish, win.pt, win.frost = fo.wear, fo.finish, fo.pt, fo.frost
	else
		win.wear, win.finish, win.frost = self:Extras(fo.finish, fo.frost)
		win.pt = win.finish == "titan" and ns.Cases and ns.Cases.DrawPattern and ns.Cases.DrawPattern() or nil
	end
	return win
end

-- n cases opened at once (for real: as many as Cases.lua opens, n at most; a test: their cards drawn here, nothing kept).
function CR:OpenMany(n)
	local f = self.frame
	local wins = {}
	if self.real then
		local CS = ns.Cases
		if not CS then
			return
		end
		if self:KeysShort(n) > 0 then
			ns.Play(ns.SND.close)
			self:PaintReal("keys")
			return
		end
		self.state = "opening"
		local recs = {}
		-- (1.15.3: several at once, Second Chance draws none of them again)
		self.opened = nil
		for _ = 1, n do
			local rec, why = CS:Open(self.real, true)
			if not rec then
				if CuratorOctoFull.Length(recs) == 0 then
					self.state = "case"
					ns.Play(ns.SND.close)
					self:PaintReal(why or "closed")
					return
				end
				break
			end
			recs[CuratorOctoFull.Length(recs) + 1] = rec
		end
		self.pendingMany = recs
		for i, rec in ipairs(recs) do
			wins[i] = self:WinOf(self:Forced(rec))
		end
	else
		-- (1.15.0: a test asking its cards frosted, « givree »: each of them)
		local fo = self.forced
		local frost = fo and fo.frost
		for i = 1, n do
			wins[i] = self:WinOf({ tier = self:Roll(), frost = frost })
		end
		-- (1.15.1: a test asking a card, a rank, a finish, /curator test caisse sulfuras: the one in the middle so)
		if fo and (fo.tier or fo.entry or fo.finish or fo.line or fo.class) then
			wins[math.ceil(n / 2)] = self:WinOf({ tier = fo.tier or self:Roll(), entry = fo.entry, line = fo.line,
				class = fo.class, finish = fo.finish, frost = frost })
		end
	end
	-- (1.15.1: the film of the first of their cards that has one read while their bands run, UI/CaseFilm.lua; the
	-- others as their turn comes, CR:LotFilm)
	if ns.CaseFilm and ns.CaseFilm:Enabled() then
		local films = self:LotFilms(wins)
		if films[1] then
			ns.CaseFilm:Preload(films[1].film, f)
		end
	end
	self.win, self.forced = nil, nil
	self.lot = {}
	for _, w in ipairs(wins) do
		self.lot[w] = true
	end
	self:CloseInspect(true)
	GameTooltip:Hide()
	self.state = "opening"
	self:LidOpens()
	-- (the case goes as by magic, its bands come in its place)
	ns.Delay(self:T("AT_BAND"), function()
		self:Vanish(nil)
		self.state = "opening"
		local fl = f.flare:GetAlpha()
		ns.Tween(0.3, function(e)
			f.flare:SetAlpha(fl * (1 - e))
		end, nil, Ease.outQuad, self)
		self:LayoutMany(CuratorOctoFull.Length(wins))
		ns.Play(SND_WHOOSH)
		for i, w in ipairs(wins) do
			local i, w = i, w; self:FillReel(i, w)
			local r = f.reels[i]
			r:SetAlpha(0)
			r:Show()
			ns.Tween(0.25, function(e)
				r:SetAlpha(e)
			end, nil, Ease.outQuad, self, (i - 1) * 0.04)
		end
	end, self)
	ns.Delay(self:T("AT_RUN") + 0.08, function()
		self:SpinMany()
	end, self)
end

-- The i-th band of several (made the first time): its dark, the window its cards run in, its strip, its mark.
function CR:Reel(i)
	local f = self.frame
	f.reels = f.reels or {}
	local r = f.reels[i]
	if r then
		return r
	end
	r = CreateFrame("Frame", nil, f)
	r:SetFrameLevel(f:GetFrameLevel() + 8)
	r:Hide()
	r.bg = r:CreateTexture(nil, "BACKGROUND")
	r.bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(r.bg, BAND[1], BAND[2], BAND[3], 0.94)
	for _, side in ipairs({ "TOP", "BOTTOM" }) do
		local line = r:CreateTexture(nil, "BORDER")
		line:SetPoint(side .. "LEFT")
		line:SetPoint(side .. "RIGHT")
		line:SetHeight(1)
		CuratorOctoFull.ColorTexture(line, GOLD[1], GOLD[2], GOLD[3], 0.4)
	end
	r.clip = CreateFrame("Frame", nil, r)
	r.clip:SetPoint("TOPLEFT", 0, -1)
	r.clip:SetPoint("BOTTOMRIGHT", 0, 1)
	CuratorOctoFull.SetClipsChildren(r.clip, true)
	r.strip = CreateFrame("Frame", nil, r.clip)
	r.tiles = {}
	local over = CreateFrame("Frame", nil, r)
	over:SetAllPoints(r.clip)
	over:SetFrameLevel(r:GetFrameLevel() + 40)
	r.over = over
	for _, side in ipairs({ "LEFT", "RIGHT" }) do
		local t = over:CreateTexture(nil, "ARTWORK")
		t:SetTexture(MEDIA .. "FadeMask")
		t:SetVertexColor(BAND[1], BAND[2], BAND[3], 1)
		t:SetPoint("TOP" .. side)
		t:SetPoint("BOTTOM" .. side)
		t:SetWidth(130)
		if side == "LEFT" then
			t:SetTexCoord(1, 0, 0, 1)
		end
	end
	r.markGlow = Tex(over, "OVERLAY", 0, "Beam", "ADD")
	r.markGlow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], 1)
	r.markGlow:SetAlpha(0.6)
	r.markGlow:SetWidth(28)
	r.markGlow:SetPoint("TOP", over, "TOP", 0, 8)
	r.markGlow:SetPoint("BOTTOM", over, "BOTTOM", 0, -8)
	r.mark = over:CreateTexture(nil, "OVERLAY", nil, 1)
	CuratorOctoFull.ColorTexture(r.mark, GOLD[1], GOLD[2], GOLD[3], 0.95)
	r.mark:SetWidth(2)
	r.mark:SetPoint("TOP", over, "TOP", 0, 6)
	r.mark:SetPoint("BOTTOM", over, "BOTTOM", 0, -6)
	f.reels[i] = r
	return r
end

function CR:ReelTile(r, j)
	local t = r.tiles[j]
	if t then
		return t
	end
	t = CreateFrame("Frame", nil, r.strip)
	t.glow = Tex(t, "BACKGROUND", -1, "CardGlow", "ADD")
	t.glow:SetPoint("CENTER")
	t.glow:SetAlpha(0)
	t.face = NewTile(t)
	t.face:SetPoint("CENTER")
	-- (1.15.0: smeared by its speed, as the band of one case)
	NewSmear(t.face)
	r.tiles[j] = t
	return t
end

-- The places of n bands: one under the other between the title and the foot of the screen, their cards smaller as
-- they need (never larger than the band of one case).
function CR:LayoutMany(n)
	local f = self.frame
	local sh = self.sceneH or 768
	local bw = self.bandW or 1000
	local top, bottom = sh / 2 - 104, -sh / 2 + 54
	local pad, gap = self.MANY_PAD, self.MANY_GAP
	local k = math.min(1, (top - bottom - n * pad - (n - 1) * gap) / (n * self.H))
	local w, h = math.floor(self.W * k), math.floor(self.H * k)
	local step = w + math.max(3, math.floor(self.GAP * k + 0.5))
	local bh = h + pad
	local total = n * bh + (n - 1) * gap
	local y0 = (top + bottom) / 2 + total / 2 - bh / 2
	local half = math.ceil((bw / 2 + w / 2) / step)
	self.many = { n = n, w = w, h = h, step = step, bw = bw, from = half + 1, win = self.MANY_CARDS - half, landed = 0 }
	for i = 1, n do
		local r = self:Reel(i)
		r:ClearAllPoints()
		CuratorOctoFull.SetSize(r, bw, bh)
		r:SetPoint("CENTER", f, "CENTER", 0, y0 - (i - 1) * (bh + gap))
		CuratorOctoFull.SetSize(r.strip, self.MANY_CARDS * step, h)
		for j = 1, self.MANY_CARDS do
			local t = self:ReelTile(r, j)
			CuratorOctoFull.SetSize(t, w, h)
			t:ClearAllPoints()
			t:SetPoint("LEFT", r.strip, "LEFT", (j - 1) * step, 0)
			CuratorOctoFull.SetSize(t.glow, w * 1.55, h * 1.7)
		end
		-- (its middle, for what bursts out of the card it stops on)
		r.y = y0 - (i - 1) * (bh + gap)
	end
	for i = n + 1, CuratorOctoFull.Length((f.reels or {})) do
		f.reels[i]:Hide()
	end
end

-- A band of several moved so that this point of it is under its mark.
function CR:ReelTo(r, p)
	r.at = p
	r.strip:ClearAllPoints()
	r.strip:SetPoint("LEFT", r.clip, "LEFT", self.many.bw / 2 - p, 0)
end

-- The i-th band filled: its cards drawn with their chances, blind, the one it stops on (win) in its place; at its start.
function CR:FillReel(i, win)
	local m = self.many
	local r = self:Reel(i)
	local blind = self:BandBlind()
	for j = 1, self.MANY_CARDS do
		local t = self:ReelTile(r, j)
		local pick = (j == m.win) and win or self:Pick(self:Roll())
		t.pick = pick
		t:SetAlpha(1)
		t.face:SetScale(1)
		t.face:SetAlpha(1)
		t.glow:SetAlpha(0)
		DressTile(t.face, pick, m.w, m.h, blind)
	end
	r.win, r.smear = win, nil
	self:ReelTo(r, (m.from - 1) * m.step + m.w / 2)
end

-- They all run, faster first, then slower down to their stops, one after the other from the top.
function CR:SpinMany()
	local f = self.frame
	local m = self.many
	if not (f and f:IsShown() and m) or self.spinning then
		return
	end
	self.state = "spin"
	self.spinning = true
	m.landed = 0
	local fast = self:Fast()
	local base = self:T("SPIN") - (fast and 0.2 or 0.9)
	local stagger = self.MANY_STAGGER[fast and 2 or 1]
	self.tickAt = nil
	-- (1.15.0: as the band of one case: the bonus roll, its whirr, the cards smeared by their speed, each mark lit by its
	-- cards; the room darker as the last one slows)
	local longest = base + (m.n - 1) * stagger
	self:RollSound(longest)
	for i = 1, m.n do
		local i = i; local r = f.reels[i]
		local from = (m.from - 1) * m.step + m.w / 2
		local land = (math.random() * 2 - 1) * self.LAND * m.w
		local to = (m.win - 1) * m.step + m.w / 2 + land
		local dist = to - from
		r.under, r.land, r.smear = nil, land, nil
		local dur = base + (i - 1) * stagger + (math.random() * 2 - 1) * 0.06
		local last = i == m.n
		ns.Tween(dur, function(e, raw)
			local p = from + dist * e
			self:ReelTo(r, p)
			self:Smear(r.tiles, dist * self.SLOW * (1 - raw) ^ (self.SLOW - 1) / dur, r)
			if last then
				self.focus = math.max(0, (raw - self.FOCUS[1]) / (1 - self.FOCUS[1]))
			end
			local u = math.floor((p + self.GAP / 2) / m.step) + 1
			if u ~= r.under then
				r.under = u
				local now = GetTime()
				r.markAt = now
				if not self.tickAt or now - self.tickAt >= self.TICK_GAP * 1.6 then
					self.tickAt = now
					ns.Play(SND_TICK)
				end
			end
		end, function()
			self:ReelTo(r, to)
			self:Smear(r.tiles, 0, r)
			self:ReelLanded(i)
		end, function(t)
			return 1 - (1 - t) ^ self.SLOW
		end, self)
	end
end

-- A band stopped: its card lit, the others dimmed; the last one stopped, their cards come out.
function CR:ReelLanded(i)
	local f = self.frame
	local m = self.many
	if not m then
		return
	end
	local r = f.reels[i]
	local t = r.tiles[m.win]
	local col = Colour(r.win.tier)
	-- (1.15.0: each stops as the bonus roll of the game; the light of its rank bursting out of its card)
	ns.Play(SND_ROLL_END)
	self:LandBurst(f.stage, -(r.land or 0), r.y or 0, r.win.tier, m.w, m.h)
	if m.landed + 1 >= m.n then
		self:RollQuiet(250)
	end
	t.glow:SetVertexColor(col[1], col[2], col[3])
	ns.Tween(0.3, function(e)
		t.glow:SetAlpha(0.95 * e)
		t.face:SetScale(1 + 0.08 * e)
	end, nil, Ease.outBack, self)
	ns.Tween(0.4, function(e)
		for j, o in ipairs(r.tiles) do
			if j ~= m.win then
				o:SetAlpha(1 - 0.65 * e)
			end
		end
	end, nil, Ease.outQuad, self)
	m.landed = m.landed + 1
	if m.landed >= m.n then
		self.spinning = false
		self.state = "out"
		ns.Delay(self:T("AT_CARD"), function()
			self:RevealMany()
		end, self)
	end
end

-- The window of the cards of several cases (made the first time): the dark, the cards side by side, the buttons.
function CR:LotView()
	local f = self.frame
	if f.lot then
		return f.lot
	end
	local lot = CreateFrame("Frame", nil, f)
	lot:SetAllPoints()
	lot:SetFrameLevel(f:GetFrameLevel() + 62)
	lot:EnableMouse(true)
	lot:Hide()
	lot.dim = lot:CreateTexture(nil, "BACKGROUND")
	lot.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(lot.dim, 0, 0, 0, 0.8)
	lot.slots = {}
	-- (1.15.0, his word: the effects of a forged card here too) the pieces of their coming, behind their cards and over
	-- them (CR:BuildFx), their words over them
	lot.stage = self:BuildFx({}, lot, lot:GetFrameLevel() + 1, lot:GetFrameLevel() + 30, 2.5)
	lot.words = CreateFrame("Frame", nil, lot)
	lot.words:SetAllPoints()
	lot.words:SetFrameLevel(lot:GetFrameLevel() + 40)
	CuratorOctoFull.SetScript(lot, "OnUpdate", function(_, elapsed)
		CR:FxTick(elapsed, lot.stage)
	end)
	lot.hint = Text(lot, 11)
	lot.hint:SetTextColor(0.6, 0.6, 0.64)
	lot.hint:SetText(L["Click a card to inspect it."])
	lot.again = S.Button(lot, L["Open another case"], 240, 28)
	lot.again:SetFrameLevel(lot:GetFrameLevel() + 30)
	CuratorOctoFull.SetScript(lot.again, "OnClick", function()
		CR:Back()
	end)
	lot.close = S.Button(lot, L["Close"], 140, 28)
	lot.close:SetFrameLevel(lot:GetFrameLevel() + 30)
	lot.close:SetPoint("LEFT", lot.again, "RIGHT", 12, 0)
	CuratorOctoFull.SetScript(lot.close, "OnClick", function()
		f:Hide()
	end)
	f.lot = lot
	return lot
end

function CR:LotSlot(i)
	local lot = self:LotView()
	local sl = lot.slots[i]
	if sl then
		return sl
	end
	sl = CreateFrame("Frame", nil, lot)
	sl:SetFrameLevel(lot:GetFrameLevel() + 2)
	sl.glow = Tex(sl, "BACKGROUND", 0, "Glow", "ADD")
	sl.glow:SetPoint("CENTER")
	sl.rays = Tex(sl, "BACKGROUND", 1, "Rays", "ADD")
	sl.rays:SetPoint("CENTER")
	sl.card = ns.CrateCard.New(sl, self.MANY_W)
	sl.card:SetFrameLevel(sl:GetFrameLevel() + 3)
	sl.card:SetPoint("CENTER")
	sl.card:EnableMouse(true)
	CuratorOctoFull.SetScript(sl.card, "OnMouseUp", function(_, button)
		if button == "LeftButton" and sl.pick and CR.state == "out" and lot.again:IsShown() then
			CR:Inspect(sl.pick)
		end
	end)
	sl.name = Text(lot.words, 14, "OUTLINE")
	sl.name:SetPoint("TOP", sl, "BOTTOM", 0, -8)
	sl.rank = Text(lot.words, 12, "OUTLINE")
	sl.rank:SetPoint("TOP", sl.name, "BOTTOM", 0, -4)
	sl.extra = Text(lot.words, 12, "OUTLINE")
	sl.extra:SetPoint("TOP", sl.rank, "BOTTOM", 0, -4)
	-- (titanforged: its own wheels of rays of the prism behind it, CR:PrismStrike)
	local bk = lot.stage.behind
	sl.prismRays = { Tex(bk, "BORDER", 3, "PrismRays", "ADD"), Tex(bk, "BORDER", 4, "PrismRays", "ADD") }
	for _, t in ipairs(sl.prismRays) do
		t:SetAlpha(0)
	end
	lot.slots[i] = sl
	return sl
end

-- Their cards come out, side by side, one after another, each in the light of its rank; the fanfare of the best one, the
-- thunder or the light of the titans when one came forged; then the buttons. (1.15.1, his word of November 19: the
-- cards with a film of their own, the entrances on, not with them: their films after them, one after the other, each
-- going into the place of its card, CR:LotFilm; then the buttons.)
function CR:RevealMany()
	local f = self.frame
	local m = self.many
	if not m then
		return
	end
	local lot = self:LotView()
	-- (for real: what came, in the chat too)
	self:Told()
	local n = m.n
	local bw = self.bandW or 1000
	local w = math.min(self.MANY_W, math.floor((bw - (n - 1) * self.MANY_SPACE) / n))
	local k = w / self.MANY_W
	local ch = math.floor(w * 717 / 512)
	local y = 50
	-- (1.15.1: the cards with a film, CR:LotFilms)
	local picks = {}
	for i = 1, n do
		picks[i] = f.reels[i].win
	end
	local films = (ns.CaseFilm and ns.CaseFilm:Enabled()) and self:LotFilms(picks) or {}
	local filmed = {}
	for _, x in ipairs(films) do
		for _, i in ipairs(x.slots) do
			filmed[i] = true
		end
	end
	local best = 1
	for i = 1, n do
		local win = f.reels[i].win
		local sl = self:LotSlot(i)
		sl.pick = win
		if not filmed[i] then
			best = math.max(best, win.tier)
		end
		local col, ink = Colour(win.tier), Ink(win.tier)
		-- (1.15.0: frosted, its frost comes with its strike, below)
		sl.card:Set({ opening3D = true, tier = win.tier, card = win.card, entry = win.entry, weapon = win.weapon, wear = win.wear, finish = win.finish, pt = win.pt }, self.RANKS)
		sl.card:SetLive(true)
		-- (1.15.0, the Winter Veil: each in its block of ice, below; 1.15.1: one with a film comes out of its film, as
		-- when one case is opened)
		if self.winter and not filmed[i] then
			self:IceOn(sl.card)
		else
			self:IceOff(sl.card)
		end
		sl.card:SetBack(self.own and self.own.def.art and self.own.def.art.back or nil)
		sl.card:SetScale(k)
		CuratorOctoFull.SetSize(sl, w, ch)
		sl:ClearAllPoints()
		sl:SetPoint("CENTER", lot, "CENTER", (i - (n + 1) / 2) * (w + self.MANY_SPACE), y)
		CuratorOctoFull.SetSize(sl.glow, w * 2.2, w * 2.2)
		sl.glow:SetVertexColor(col[1], col[2], col[3], 1)
		sl.glow:SetAlpha(win.tier >= 3 and 0.55 or 0.3)
		CuratorOctoFull.SetSize(sl.rays, w * 2.4, w * 2.4)
		sl.rays:SetVertexColor(col[1], col[2], col[3], 1)
		CuratorOctoFull.SetShown(sl.rays, win.tier >= 3)
		sl.rays:SetAlpha(0.45)
		local name = win.weapon and (ns.CrateCard.WeaponName(win.weapon) or L["Priceless card"]) or self:PickName(win) or "?"
		ns.SetFont(sl.name, 14, "OUTLINE")
		sl.name:SetText(name)
		if ns.TextWidth(sl.name) > w + 16 then
			S.Fit(sl.name, name, w + 16, 14, 9)
		end
		sl.name:SetTextColor(ink[1], ink[2], ink[3])
		sl.rank:SetText(L[self.RANKS[win.tier].label])
		sl.rank:SetTextColor(col[1], col[2], col[3])
		local words = self:FinishWords(win.finish, win.frost, win.frost ~= nil and win.finish ~= nil, "  ·  ")
		if words then
			local fi = win.frost and self.FROST_INK or FINISH_INK[win.finish]
			sl.extra:SetText(words)
			sl.extra:SetTextColor(fi[1], fi[2], fi[3])
			if ns.TextWidth(sl.extra) > w + 24 then
				S.Fit(sl.extra, words, w + 24, 12, 8)
			end
		else
			sl.extra:SetText("")
		end
		sl:SetAlpha(0)
		sl:Show()
		for _, fs in ipairs({ sl.name, sl.rank, sl.extra }) do
			fs:SetAlpha(0)
			fs:Show()
		end
	end
	for i = n + 1, CuratorOctoFull.Length(lot.slots) do
		local sl = lot.slots[i]
		sl:Hide()
		sl.pick = nil
		for _, fs in ipairs({ sl.name, sl.rank, sl.extra }) do
			fs:Hide()
		end
	end
	-- (1.15.0: under the words of each card, their finishes too, frosted by Jaina and forged: a line lower)
	local foot = y - ch / 2 - 106
	lot.hint:ClearAllPoints()
	lot.hint:SetPoint("CENTER", lot, "CENTER", 0, foot + 28)
	lot.again:ClearAllPoints()
	lot.again:SetPoint("CENTER", lot, "CENTER", -76, foot)
	for _, b in ipairs({ lot.again, lot.close, lot.hint }) do
		b:Hide()
		b:SetAlpha(0)
	end
	lot:SetAlpha(1)
	lot.dim:SetAlpha(0)
	lot:Show()
	ns.Tween(0.3, function(e)
		lot.dim:SetAlpha(e)
		for i = 1, n do
			f.reels[i]:SetAlpha(1 - 0.85 * e)
		end
	end, nil, Ease.outQuad, self)
	-- (one after another: a pop out of nothing, then its words; 1.15.1: those with a film later, in their films)
	local every = self:Fast() and 0.08 or 0.16
	local at, popped = {}, 0
	for i = 1, n do
		if not filmed[i] then
			at[i] = popped * every
			popped = popped + 1
			self:LotPop(i, k, 0.1 + at[i])
		end
	end
	if popped > 0 then
		Fanfare(best)
	end
	-- (his word: the effects of the thunderforged and titanforged cards too) Each forged card comes as when one case is
	-- opened: the lightning from the sky on a thunderforged one, the light of the prism through a titanforged one, as
	-- it comes out (CR:Thunderstrike, CR:PrismStrike, on the stage of these cards); their sounds once for all.
	self:FxClear(lot.stage)
	ns.Play(SND_WHOOSH)
	local heard = {}
	local full = self.CARD_W * 717 / 512
	-- (where each card is, for what bursts out of it and for the film that goes into it)
	local tgs = {}
	for i = 1, n do
		local sl = lot.slots[i]
		tgs[i] = { card = sl.card, x = (i - (n + 1) / 2) * (w + self.MANY_SPACE), y = y, w = w, h = ch, s = ch / full,
			anchor = sl, ax = 0, ay = 0, rays = sl.prismRays }
	end
	-- (1.15.0, the Winter Veil: each out of its ice first, breaking as it comes; what comes with it after)
	local lag = self.winter and 0.34 or 0
	for i = 1, n do
		local i = i; if at[i] then
			local tg = tgs[i]
			local tier = lot.slots[i].pick and lot.slots[i].pick.tier or 1
			if self.winter then
				ns.Delay(0.42 + at[i], function()
					if lot:IsShown() and self.many then
						self:IceBreak(lot.stage, tg, tier, 0.2, heard.ice and not (tier == best and tier >= 3))
						heard.ice = true
					end
				end, self)
			end
			self:LotStrikes(i, tg, 0.38 + lag + at[i], tier < best, heard)
		end
	end
	local ready = 0.5 + lag + popped * every
	if films[1] then
		-- (1.15.1: their films once what bursts out of the others is over; none came out before: at once)
		m.films, m.tgs, m.cardK, m.every = films, tgs, k, every
		ns.Delay(popped > 0 and ready + 0.9 or 0.35, function()
			if lot:IsShown() and self.many == m then
				self:LotFilm(1)
			end
		end, self)
		return
	end
	ns.Delay(ready, function()
		self:LotButtons()
	end, self)
end

-- (a card of several popping out of nothing at its place, then its words)
function CR:LotPop(i, k, delay)
	local lot = self.frame.lot
	local sl = lot.slots[i]
	ns.Tween(0.4, function(e, raw)
		sl:SetAlpha(math.min(1, raw * 3))
		sl.card:SetScale(k * (0.72 + 0.28 * e))
	end, function()
		sl.card:SetScale(k)
	end, Ease.outBack, self, delay)
	ns.Tween(0.3, function(e)
		sl.name:SetAlpha(e)
		sl.rank:SetAlpha(e)
		sl.extra:SetAlpha(e)
	end, nil, Ease.outQuad, self, delay + 0.25)
end

-- What bursts out of the i-th card of several as it comes out (at: so many seconds later): the light of its rank
-- (CR:RankBurst; quiet: its sound under the one of a better card), the lightning or the light of the prism of its forged
-- finish, the frost of Jaina after it; their sounds once for all (heard).
function CR:LotStrikes(i, tg, at, quiet, heard)
	local lot = self.frame.lot
	local sl = lot.slots[i]
	local fin = sl.pick and sl.pick.finish
	local tier = sl.pick and sl.pick.tier or 1
	-- (1.15.0: the light of its rank bursting out of each, as it comes out: CR:RankBurst)
	ns.Delay(at, function()
		if lot:IsShown() and self.many then
			self:RankBurst(lot.stage, tg, tier, IsForged(sl.pick), quiet)
		end
	end, self)
	if fin == "thunder" or fin == "titan" then
		ns.Delay(at + 0.02, function()
			if not (lot:IsShown() and self.many) then
				return
			end
			if fin == "thunder" then
				if not heard.thunder then
					heard.thunder = true
					ns.Play(ns.SND.thunder)
					ns.Delay(0.12, function()
						ns.Play(ns.SND.thunderRoll)
					end, self)
				end
				self:Thunderstrike(lot.stage, tg)
			else
				if not heard.titan then
					heard.titan = true
					ns.Play(ns.SND.titanFanfare)
				end
				self:PrismStrike(lot.stage, tg)
			end
		end, self)
	end
	-- (1.15.0: frosted by Jaina, after its forged finish; its sounds once for all)
	local fz = sl.pick and sl.pick.frost
	if fz then
		ns.Delay(at + 0.02 + ((fin == "thunder" or fin == "titan") and 0.6 or 0), function()
			if not (lot:IsShown() and self.many) then
				return
			end
			self:FrostStrike(lot.stage, tg, fz, heard.frost)
			heard.frost = true
		end, self)
	end
end

-- The buttons under the cards of several: another lot while there are cases and keys for it (for real), else back to
-- the case; the window closed.
function CR:LotButtons()
	local lot = self.frame.lot
	if self.real then
		local CS = ns.Cases
		lot.again:SetText((CS and CS:CanOpen(self.real)) and L["Open other cases"] or L["Back to the case"])
	else
		lot.again:SetText(L["Open other cases"])
	end
	for _, b in ipairs({ lot.again, lot.close, lot.hint }) do
		b:Show()
	end
	ns.Tween(0.25, function(e)
		lot.again:SetAlpha(e)
		lot.close:SetAlpha(e)
		lot.hint:SetAlpha(e)
	end, nil, Ease.outQuad, self)
end

-- (1.15.1, his word of November 19) The j-th film of the cards of several cases (CR:LotFilms), over them all, as when one
-- case is opened (UI/CaseFilm.lua): the theme of the case hushed while they play, its own sound alone; its last image goes
-- into the place of its card, which comes around it there (skipped: there, at once) in the light of its rank, with its
-- fanfare and its words, its copies popping out with it; then the next one; after the last, the theme of the case again
-- and the buttons.
function CR:LotFilm(j)
	local f = self.frame
	local m = self.many
	local lot = f and f.lot
	local x = m and m.films and m.films[j]
	if not (x and lot) then
		return
	end
	local F = ns.CaseFilm
	local last = j == CuratorOctoFull.Length(m.films)
	local tg = m.tgs[x.slots[1]]
	local kk = tg.w / 512
	-- (the window of its picture: the middle of its card, 492 x 697 points of it)
	local into = { x = tg.x, y = tg.y, w = 492 * kk, h = 697 * kk }
	local came = false
	local function Come()
		if came then
			return
		end
		came = true
		Fanfare(x.tier)
		local heard = {}
		for c, i in ipairs(x.slots) do
			local c, i = c, i; local sl = lot.slots[i]
			local tier = sl.pick and sl.pick.tier or 1
			if c == 1 then
				-- (where its last image went: there, coming in its light)
				sl.card:SetScale(m.cardK)
				ns.Tween(0.5, function(_, raw)
					sl:SetAlpha(raw)
				end, nil, Ease.outQuad, self)
				ns.Tween(0.3, function(e)
					sl.name:SetAlpha(e)
					sl.rank:SetAlpha(e)
					sl.extra:SetAlpha(e)
				end, nil, Ease.outQuad, self, 0.35)
				self:LotStrikes(i, m.tgs[i], 0.45, tier < x.tier, heard)
			else
				local d = 0.3 + (c - 2) * m.every
				self:LotPop(i, m.cardK, d)
				self:LotStrikes(i, m.tgs[i], d + 0.28, true, heard)
			end
		end
		-- (the theme of its case again, after the last of their films)
		if last and f:IsShown() and not self.contract then
			self:Theme(true)
		end
	end
	if not F:Play(x.film, f, into, Come) then
		-- (no film after all: its card at once, the next one)
		Come()
		ns.Delay(0.6, function()
			if lot:IsShown() and self.many == m then
				if last then
					self:LotButtons()
				else
					self:LotFilm(j + 1)
				end
			end
		end, self)
		return
	end
	-- (over the cards that came out, their words, their buttons)
	F:Over(lot:GetFrameLevel() + 60)
	if j == 1 then
		self:ThemeQuiet(600)
	end
	F:Then(function()
		if not (lot:IsShown() and self.many == m) then
			return
		end
		if last then
			ns.Delay(0.6, function()
				if lot:IsShown() and self.many == m then
					self:LotButtons()
				end
			end, self)
			return
		end
		-- (the next film read while its card comes in its light)
		F:Preload(m.films[j + 1].film, f)
		ns.Delay(1.2, function()
			if lot:IsShown() and self.many == m then
				self:LotFilm(j + 1)
			end
		end, self)
	end)
end

-- Back to the case from the cards of several: they go with their bands, another case falls (or its ghost stays).
function CR:BackMany()
	local f = self.frame
	local m = self.many
	local lot = f.lot
	self:CloseInspect(true)
	self.many, self.lot = nil, nil
	local n = m and m.n or 0
	local r0 = {}
	for i = 1, n do
		r0[i] = f.reels[i]:GetAlpha()
	end
	ns.Tween(0.25, function(e)
		if lot then
			lot:SetAlpha(1 - e)
		end
		for i = 1, n do
			f.reels[i]:SetAlpha(r0[i] * (1 - e))
		end
	end, function()
		if lot then
			lot:Hide()
			lot:SetAlpha(1)
			-- (the light of the prism behind a titanforged card goes with it)
			self:FxClear(lot.stage)
		end
		for i = 1, n do
			f.reels[i]:Hide()
			f.reels[i]:SetAlpha(1)
		end
	end, Ease.outQuad, self)
	self:ShowCase("fall")
end

-- (1.14.0) A case found, a key bought, a case opened, rubies earned or spent: the case shown for real painted again,
-- while it waits.
for _, e in ipairs({ "CASES_CHANGED", "RUBIES_CHANGED" }) do
	local _, e = _, e; ns.On(e, function()
		local f = CR.frame
		local st = CR.state
		if f and f:IsShown() and CR.real and (st == "case" or st == "shutting" or st == "falling" or st == "vanishing") then
			-- (a case found while its ghost waits there: it falls)
			if st ~= "falling" and st ~= "vanishing" and f.case.ghost and not CR:IsGhost() then
				return CR:ShowCase("fall")
			end
			-- (while one falls or goes: its words now, its buttons still off until it rests)
			CR:PaintReal()
		end
	end)
end

-- (1.14.0) The alert of a case found (Cases.lua): its name, how many there are to open and their keys (a reroll: in its
-- chest); a click shows it.
ns.On("CASE_DROPPED", function(case, n, how, chest)
	local CS, T = ns.Cases, ns.Toast
	local def = ns.Crates and ns.Crates[case]
	if not (CS and T and def) then
		return
	end
	n = tonumber(n) or 1
	local RR = ns.Reroll
	local line
	if chest then
		line = string.format(L["In this character's chest: it opens at level %d."], RR and RR.LEVEL or 15)
	elseif CS.OpensLater and CS:OpensLater(case) then
		-- (1.15.1, his words of November 18: a case of the Winter Veil won before it begins, opened from December 1)
		line = string.format(L["Cases to keep: %d  ·  They open on December 1."], CS:Count(case))
	else
		line = string.format(L["Cases to open: %d  ·  Keys: %d"], CS:Count(case), CS:Keys(case))
	end
	local art = def.art and def.art.box
	T:Push({
		title = n > 1 and string.format(L["Cases found: %d"], n) or L["A case!"],
		name = L[def.title or "Test case"],
		color = { 1, 0.84, 0.26 },
		line = line,
		tex = { art and (art .. "Top") or "CrateTop", { 0.209, 0.791, 0, 0.582 } },
		sound = ns.SND.packDrop,
		onClick = function()
			if chest then
				if ns.RerollUI and ns.RerollUI.ShowChest then
					ns.RerollUI:ShowChest()
				end
			else
				CR:Show(case)
			end
		end,
	})
end)

local BATCH_SPEED = 5

function CR:StartBatch(count)
    if not self.real or self.batch or not self.frame or not self.frame:IsShown()
        or self.state ~= "case" or not ns.Cases then
        return
    end
    if count > ns.Cases:Openable(self.real) then
        self:PaintReal()
        return
    end
    self.batch = { total = count, opened = 0 }
    ns.SetTimeScale(self, BATCH_SPEED)
    self:Open()
end

function CR:PaintBatch()
    local batch = self.batch
    local status = self.frame.batchStatus
    CuratorOctoFull.SetShown(status, batch ~= nil)
    if batch then
        status:SetText(string.format(L["Cases opened: %d / %d"], batch.opened, batch.total))
    end
end

function CR:ClearBatch()
    if not self.batch then
        return
    end
    self.batch = nil
    ns.SetTimeScale(self, 1)
    self:PaintBatch()
end

function CR:AdvanceBatch()
    local batch = self.batch
    if not batch or batch.opened >= batch.total then
        if batch then ns.SetTimeScale(self, 1) end
        return false
    end
    -- Leave each reward on screen briefly before the next case begins.
    ns.Delay(1.6, function()
        batch.advance = true
        self:Back()
    end, self)
    return true
end

function CR:ContinueBatch()
    local batch = self.batch
    if batch and batch.advance then
        batch.advance = nil
        -- Let the case settle and the panel reappear before opening it.
        ns.Delay(0.45, function()
            if self.batch == batch then self:Open() end
        end, self)
    end
end


-- Preserve the OctoWoW 5/10/20 accelerated queue alongside official parallel opening.
function ns.Cases:Openable(case)
    case = case or self.EDITION
    if not self:CanOpen(case) then return 0 end
    local free = ns.Talents and ns.Talents.Ready and ns.Talents:Ready("masterkey") and 1 or 0
    return math.min(self:Count(case), self:Keys(case) + free)
end
local parallelCount = CR.AtOnce
function CR:AtOnce()
    if self.batch then return 1 end
    return parallelCount(self)
end
local openOne = CR.Open
function CR:Open()
    local batch, edition = self.batch, self.real
    local before = edition and ns.Cases:Opened(edition)
    local result = openOne(self)
    if batch and self.batch == batch and before and ns.Cases:Opened(edition) > before then
        batch.opened = batch.opened + ns.Cases:Opened(edition) - before
        self:PaintBatch()
    end
    return result
end
local words = CR.Words
function CR:Words(lead)
    local result = words(self, lead)
    if self.batch then
        ns.Delay((lead or 0) + 0.4, function()
            if self.batch then self:AdvanceBatch() end
        end, self)
    end
    return result
end
local paintReal = CR.PaintReal
function CR:PaintReal(why)
    local result = paintReal(self, why)
    if self.frame and self.frame.batchButtons then
        local available = self.real and ns.Cases:Openable(self.real) or 0
        for n, button in pairs(self.frame.batchButtons) do
            CuratorOctoFull.SetShown(button, self.real ~= nil)
            CuratorOctoFull.SetEnabled(button, not self.batch and available >= n)
        end
    end
    return result
end

local back = CR.Back
function CR:Back()
    if self.batch and not self.batch.advance then self:ClearBatch() end
    return back(self)
end


-- Parallel count stays with Open; accelerated queues have their own row.
function CR:ArrangeControls()
    local f = self.frame
    if not (f and f.batchButtons) then return end
    local bar = f.buttons
    local x = 10
    local function Place(button, width)
        button:ClearAllPoints()
        button:SetWidth(width)
        button:SetPoint("TOPLEFT", bar, "TOPLEFT", x, -6)
        if button.FitLabel then button:FitLabel() end
        x = x + width + 8
    end
    Place(f.less, 22)
    Place(f.open, 220)
    Place(f.more, 22)
    if self.real then Place(f.key, 240) end
    Place(f.quit, 96)
    bar:SetWidth(x + 2)
    bar:SetHeight(self.real and 70 or 42)
    if not bar.plate then
        bar.plate = bar:CreateTexture(nil, "BACKGROUND")
        bar.plate:SetAllPoints()
        S.Solid(bar.plate, 0.025, 0.025, 0.035, 0.94)
        bar.queueLabel = Text(bar, 11)
        bar.queueLabel:SetPoint("TOPLEFT", bar, "TOPLEFT", 14, -42)
        bar.queueLabel:SetWidth(110)
        bar.queueLabel:SetHeight(20)
    end
    bar.queueLabel:SetText(ns.locale == "frFR" and "À la suite :" or "In sequence:")
    CuratorOctoFull.SetShown(bar.queueLabel, self.real ~= nil)
    local previous
    for _, count in ipairs({ 5, 10, 20 }) do
        local button = f.batchButtons[count]
        button:ClearAllPoints()
        button:SetWidth(64)
        button:SetHeight(26)
        if previous then button:SetPoint("LEFT", previous, "RIGHT", 8, 0)
        else button:SetPoint("TOPLEFT", bar, "TOPLEFT", 132, -38) end
        previous = button
    end
end
local paintReal, layout = CR.PaintReal, CR.Layout
function CR:PaintReal(why)
    local result = paintReal(self, why)
    self:ArrangeControls()
    return result
end
function CR:Layout()
    local result = layout(self)
    self:ArrangeControls()
    return result
end
