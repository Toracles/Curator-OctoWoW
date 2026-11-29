-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-- (1.15.1, his words of November 19, 15 h 20: « Il faudra rework tout les talents ... Je ne veux que 3 spé maintenant ...
-- 7 Paliers max, Que les arbres de talents soit comme dans wow forever, Mecanique du "Dépenser 5 points de talents de
-- plus dans [Spé] pour débloquer une nouvelle ligne", Les trois spé sont utilisable en même temps comme dans wow
-- classic/forever », then his word on the list of the trees, 15 h 41: « Ca me va! ») The talents of the collector, redone
-- once more: three trees, used at the same time, as the talents of the game. The Explorator (the Cartographer of before:
-- the places, the gathering and the professions fill the booster bar of the world faster), the Bounty Hunter (the
-- dungeons, the raids, the battlegrounds: the bosses, the elites, the enemy players and the diamonds) and the Gambler (a
-- bet everywhere: the boosters, the innkeepers, the cases, the reseller, the expert); the Smuggler and the Archivist gone,
-- three of their ideas with the Gambler. The points as before: the first at collector level TL.CHOOSE (5), one more with
-- each level up to the legend (56 at level 60), then one every two levels (76 at level 100). Seven tiers of four columns
-- in each tree: a tier opens once TL.TIER_NEED points more are spent in its tree (5 for the second, 30 for the summit);
-- a talent under an arrow waits for the one above it learned whole. Points are placed, then applied: applied, they stay;
-- to place them again, the contract of reconversion paid in rubies (TL.RESPEC_BASE, twice as much each time after, a
-- step less for each TL.RESPEC_DECAY without one), the first one after the trees of 1.15.1 offered. The trees of before
-- given back to everyone at the first login of 1.15.1 (TL.VERSION), their points free to place. The state is the
-- account's (db.talents, sealed with the rest of the save).
local TL = {}
ns.Talents = TL

TL.VERSION = 2
TL.CHOOSE = 5
TL.TIERS = 7
TL.TIER_NEED = 5
TL.COLS = 4
TL.RESPEC_BASE = 16000
TL.RESPEC_DECAY = 30 * 86400
TL.RESPEC_STEPS = 5             -- the price doubles five times at most (512 000)
TL.DAY, TL.HOUR, TL.MIN = 86400, 3600, 60
-- (Atlas: the parts of an album of a zone that pay, and the last one)
TL.ATLAS = { 0.25, 0.5, 0.75, 1 }
-- (Nomad: a zone not played for so long)
TL.NOMAD_AFTER = 3 * 86400
-- (Morning Dew: the first hour of play of the day)
TL.DEW_TIME = 3600
-- (the hours of the night on the clock of the player)
TL.NIGHT_FROM, TL.NIGHT_TO = 22, 6
-- (the Darkmoon Wheel: its parts, in hundredths)
TL.WHEEL = { { "nothing", 40 }, { "rubies", 30 }, { "zone", 22 }, { "zone2", 6 }, { "dungeon", 2 } }
TL.WHEEL_RUBIES = 1500
-- (1.15.1) Survey and Price on its Head: how long they hold before the talents that lengthen them
TL.SURVEY_BASE = 30 * 60
TL.MARK_BASE = 10 * 60
-- (Craftsman, Hot Blood: so many a day at most; Spoils of War: a booster every so many honorable kills of the week)
TL.CRAFTS_A_DAY = 50
TL.HK_A_DAY = 50
TL.SPOILS_EVERY = 50
-- (Master Craftsman: the steps of a profession)
TL.MASTER_STEPS = { 75, 150, 225, 300 }
-- (Gold Rush: how long, how many times)
TL.RUSH_TIME = 30 * 60
TL.RUSH_K = 3
-- (Price on its Head on an enemy player: his rubies)
TL.MARK_PLAYER_RUBIES = 500
-- (Scratch Card: its prizes, in hundredths: rubies, or a booster of a zone to choose)
TL.SCRATCH = { { 500, 60 }, { 2000, 30 }, { 10000, 9 }, { "zone", 1 } }
-- (Side Bet: the stake, what an epic card or better brings)
TL.SIDE_STAKE, TL.SIDE_WIN = 1000, 7000
-- (Mystery Box: its price, the odds of its rarities, common to legendary, in hundredths)
TL.MYSTERY_PRICE = 10000
TL.MYSTERY_ODDS = { 50, 28, 15, 6, 1 }
-- (All In: the share of the rubies held it can bet, at most, and its odds)
TL.ALLIN_SHARE, TL.ALLIN_MAX, TL.ALLIN_WIN = 0.1, 50000, 0.45
-- (Expert's Wager: the grade that wins)
TL.WAGER_GRADE = 8

-- (key "carto": the Explorator is the Cartographer of before; his key stays, in the saves and on the website)
TL.SPECS = {
	{ key = "carto", name = "Explorator", icon = "Interface\\Icons\\INV_Misc_Map_01", color = { 0.42, 0.88, 0.56 }, art = "DruidRestoration",
		desc = "The surveyor of the Explorers' League: the places, the gathering and the professions fill your booster bar of the world faster." },
	{ key = "hunter", name = "Bounty Hunter", icon = "Interface\\Icons\\Ability_Hunter_SniperShot", color = { 1, 0.45, 0.32 }, art = "HunterMarksmanship",
		-- (18 h 33: the diamonds kept for a later version, Core.lua: ns.DIAMONDS)
		desc = ns.DIAMONDS and "The hunter of the dungeons, the raids and the battlegrounds: the bosses, the elites, the enemy players and the diamonds. Every head has its price."
			or "The hunter of the dungeons, the raids and the battlegrounds: the bosses, the elites and the enemy players. Every head has its price." },
	{ key = "gambler", name = "Gambler", icon = "Interface\\Icons\\INV_Misc_Ticket_Darkmoon_01", color = { 0.8, 0.52, 1 }, art = "MageArcane",
		desc = "The player of the Darkmoon Faire: a bet everywhere, on the boosters, the innkeepers, the cases, the reseller and the expert. The house always keeps a little." },
}
TL.SPEC_BY = {}
for i, s in ipairs(TL.SPECS) do
	s.index = i
	TL.SPEC_BY[s.key] = s
end

-------------------------------------------------------------------------------
-- The trees. A talent: its place (tier 1 to 7, column 1 to 4), its ranks, its name, its icon, what it does (desc: its
-- text, %s the value of the rank; val(rank): the values of a text of several), its value (per: by rank; vals: for each
-- rank; fixed: one rank), how the value reads (fmt), what it needs (req: this talent learned whole, the arrow above it),
-- an active one (active; cd: its recharge) or one of each day or week (limit; uses: so many times in it, once when not
-- said), one armed for what comes next (toggle), the summit of its tree (capstone), a first time that is an achievement
-- and a title of prestige (ach).
-------------------------------------------------------------------------------
TL.LIST = {}
TL.BY = {}
local function Def(spec, tier, col, id, ranks, name, icon, desc, t)
	t = t or {}
	t.spec, t.tier, t.col, t.id, t.ranks, t.name, t.desc = spec, tier, col, id, ranks, name, desc
	t.icon = string.find(icon, "\\", 1, true) and icon or ("Interface\\Icons\\" .. icon)
	t.index = CuratorOctoFull.Length(TL.LIST) + 1
	TL.LIST[t.index] = t
	TL.BY[id] = t
	return t
end
TL.Def = Def

local H = 3600
-- the Explorator
Def("carto", 1, 1, "fieldbook", 5, "Field Notebook", "INV_Misc_Book_04", "The places discovered, the steps of quests and the quests turned in fill your booster bar of the world %s more.", { per = 0.05, fmt = "pct" })
Def("carto", 1, 2, "forage", 5, "Learned Foraging", "Trade_Herbalism", "Each herb, ore, skin or fish you gather gives %s points to your booster bar of the world (a creature gives 2).", { per = 0.4, fmt = "dec" })
Def("carto", 1, 3, "apprentice", 3, "Apprentice", "INV_Misc_Note_04", "Each profession point you gain (the professions, cooking, first aid, fishing) gives %s points to your booster bar of the world.", { per = 1, fmt = "num" })
Def("carto", 1, 4, "compass", 1, "Compass", "INV_Misc_Spyglass_02", "Entering a zone, you are told how many cards of its album you are missing, and the rarest of them.")
Def("carto", 2, 1, "finds", 5, "Finds", "INV_Box_01", "Something gathered has a %s chance to give you a common or uncommon card of the place that you are missing.", { per = 0.003, fmt = "pct" })
Def("carto", 2, 2, "craftsman", 5, "Craftsman", "Trade_BlackSmithing", "Each item you make gives %s points to your booster bar of the world (50 items a day at most).", { per = 0.4, fmt = "dec" })
Def("carto", 2, 3, "trails", 3, "Forgotten Trails", "Ability_Hunter_Pathfinding", "Your booster bar of the world fills %s faster in the zones where you have less than half of the cards.", { per = 0.05, fmt = "pct" })
Def("carto", 2, 4, "wordofmouth", 1, "Word of Mouth", "INV_Drink_04", "The innkeepers you are a regular of tell you two rumors a day instead of one.")
Def("carto", 3, 1, "bountiful", 3, "Bountiful Harvest", "INV_Misc_Herb_07", "Something gathered has a %s chance to count twice: its points, Finds and Rich Veins.", { per = 0.05, fmt = "pct" })
Def("carto", 3, 2, "survey", 1, "Survey", "INV_Misc_Map_01", "Active: for %s, in your zone, the creatures whose card you are missing wear a mark in their tooltip and give their card twice as often. Recharges in %s.", { cd = 20 * H, active = true })
Def("carto", 3, 3, "passport", 3, "Stamped Passport", "INV_Misc_Note_02", "Each new visa of your travel passport gives you %s rubies and %s experience.", { val = function(r) return 250 * r, 150 * r end })
Def("carto", 4, 1, "veins", 3, "Rich Veins", "INV_Misc_Gem_Ruby_02", "Each thing gathered has a %s chance to give you 250 rubies.", { per = 0.01, fmt = "pct" })
Def("carto", 4, 2, "survey2", 3, "Thorough Survey", "INV_Misc_Spyglass_01", "Survey lasts %s more.", { per = 600, fmt = "dur", req = { "survey" } })
Def("carto", 4, 3, "seasoned", 5, "Seasoned Traveler", "Ability_Warrior_Charge", "The creatures of your level or above fill your booster bar of the world %s more.", { per = 0.04, fmt = "pct" })
Def("carto", 4, 4, "homeland", 1, "Homeland", "INV_Misc_Bag_10", "Your booster bar of the world fills %s faster in the zone of your hearthstone.", { fixed = 0.15, fmt = "pct" })
Def("carto", 5, 1, "mastercraft", 3, "Master Craftsman", "Trade_Engineering", "Each step of a profession you reach (75, 150, 225, 300) fills your booster bar of the world with %s points.", { per = 25, fmt = "num" })
Def("carto", 5, 2, "survey3", 3, "Great Survey", "Ability_Hunter_EagleEye", "Survey recharges in %s.", { vals = { 16 * H, 12 * H, 8 * H }, fmt = "dur", req = { "survey2" } })
Def("carto", 5, 3, "atlas", 3, "Atlas", "INV_Misc_Book_06", "An album of a zone that reaches 25 %%, 50 %% or 75 %% of its cards gives you %s rubies; %s at 100 %%.", { val = function(r) return 400 * r, 1200 * r end })
Def("carto", 5, 4, "nomad", 1, "Nomad", "Ability_Druid_Dash", "Your booster bar of the world fills %s faster in a zone you have not played in for 3 days.", { fixed = 0.15, fmt = "pct" })
Def("carto", 6, 1, "roadbook", 3, "Road Book", "INV_Scroll_04", "Each day, your first quest turned in in each zone fills its bar with %s more points.", { per = 8, fmt = "num" })
Def("carto", 6, 3, "terra", 1, "Terra Incognita", "Spell_Nature_SpiritArmor", "Each day, your first victory over a creature whose card you are missing (rare at most), in a zone where you have less than three quarters of the cards, gives you its card. The first time: an achievement and a title of prestige.", { limit = "day", ach = "tTerra" })
Def("carto", 6, 4, "dew", 1, "Morning Dew", "Spell_Nature_Rejuvenation", "Your first hour of play of the day, your booster bar of the world fills %s faster.", { fixed = 0.25, fmt = "pct" })
Def("carto", 7, 2, "rush", 1, "Gold Rush", "INV_Misc_Coin_02", "Active, once a day: for 30 minutes, what you gather, the items you make and your profession points fill your bar three times as much. The first time a Gold Rush gives you a booster: an achievement and a title of prestige.", { limit = "day", active = true, capstone = true, ach = "tRush" })

-- the Bounty Hunter
Def("hunter", 1, 1, "deep", 5, "Regular of the Depths", "INV_Misc_Key_14", "The elites of the dungeons and the raids give %s more points to their booster bar (0.5 without it).", { per = 0.1, fmt = "dec" })
Def("hunter", 1, 2, "hotblood", 5, "Hot Blood", "Ability_Warrior_BattleShout", "Each honorable kill fills your booster bar of the world with %s points (50 a day at most).", { per = 0.4, fmt = "dec" })
Def("hunter", 1, 3, "wanted", 3, "Wanted Poster", "INV_Misc_Note_02", "The quests of the collector of dungeons, of raids and of PvP give %s more experience and rubies.", { per = 0.05, fmt = "pct" })
Def("hunter", 2, 1, "tally", 5, "Hunting Tally", "INV_Misc_Bone_HumanSkull_01", "The bosses of the dungeons and the raids give %s more points to their booster bar.", { per = 2, fmt = "num" })
Def("hunter", 2, 2, "honor", 3, "Honor Bounty", "INV_BannerPVP_02", "Each battleground finished that you took part in gives you %s rubies, twice as many when it is won.", { per = 100, fmt = "num" })
-- (1.15.1, the thunderforged ones gone, his words of November 20: titanforged, at half its share, as the Jackpot)
Def("hunter", 2, 3, "teeth", 3, "Necklace of Teeth", "INV_Misc_Head_Tiger_01", "The cards found on bosses come titanforged %s of the time.", { per = 0.015, fmt = "pct" })
Def("hunter", 2, 4, "scout", 1, "Scout", "Ability_Hunter_EagleEye", "Entering a dungeon or a raid, you are told its bosses whose card you are missing.")
Def("hunter", 3, 1, "trophies", 3, "Trophy Room", "INV_Misc_Head_Orc_01", "Each boss of a dungeon or a raid you defeat gives you %s rubies.", { per = 100, fmt = "num" })
Def("hunter", 3, 2, "mark", 1, "Price on its Head", "INV_Misc_Head_Human_01", "Active: mark your target. A boss or an elite of a dungeon, or any creature that has a card: defeat it within %s and your chance to find its card is tripled. An enemy player: defeat him within that time and you earn 500 rubies. Recharges in %s.", { cd = 8 * H, active = true })
Def("hunter", 3, 3, "gladiator", 5, "Gladiator", "INV_Sword_48", "Each battleground finished that you took part in fills your booster bar of the world with %s points, three times as many when it is won.", { per = 2, fmt = "num" })
Def("hunter", 4, 1, "beat", 3, "Beat", "Spell_Nature_SpiritWolf", "In a group, the elites and the bosses you defeat fill your booster bar %s more.", { per = 0.05, fmt = "pct" })
Def("hunter", 4, 2, "mark2", 3, "Hot Trail", "Ability_Druid_Dash", "Price on its Head lasts %s more.", { per = 300, fmt = "dur", req = { "mark" } })
-- (18 h 33, his words: « retirons de la 1.15.1 les diamants »: with them, for a later version; Core.lua: ns.DIAMONDS)
if ns.DIAMONDS then
	Def("hunter", 4, 3, "diamond", 2, "Diamond Hunter", "INV_Misc_Gem_Diamond_01", "A dungeon finished at your level or a battleground won: a %s chance of one more diamond (the cap of the week still counts).", { per = 0.1, fmt = "pct" })
end
Def("hunter", 4, 4, "halali", 1, "Death Halloo", "Ability_Warrior_DecisiveStrike", "The last boss of a dungeon draws its card a second time when it did not give it.")
Def("hunter", 5, 1, "biggame", 5, "Big Game", "Ability_Mount_JungleTiger", "The bosses of the dungeons and the raids: your chance to find their card +%s.", { per = 0.06, fmt = "pct" })
Def("hunter", 5, 2, "mark3", 3, "Endless Hunt", "Ability_Hunter_RunningShot", "Price on its Head recharges in %s.", { vals = { 6 * H, 4 * H, 3 * H }, fmt = "dur", req = { "mark2" } })
Def("hunter", 5, 3, "mounted", 3, "Mounted Heads", "INV_Misc_Head_Dragon_01", "The cards you find on elites and bosses come forged %s more often.", { per = 0.05, fmt = "pct" })
Def("hunter", 5, 4, "contractw", 1, "Contract of the Week", "INV_Scroll_03", "Each week, the first last boss of a dungeon or boss of a raid you defeat gives you one more booster of its album.", { limit = "week" })
Def("hunter", 6, 1, "spoils", 3, "Spoils of War", "INV_Misc_Bag_10_Red", "Each week, every 50 honorable kills: a booster of a zone to choose, %s a week at most.", { per = 1, fmt = "num" })
Def("hunter", 6, 3, "relics", 3, "Raid Relics", "INV_Enchant_ShardPrismaticLarge", "The cards found on the bosses of the raids come titanforged %s of the time.", { per = 0.03, fmt = "pct" })
Def("hunter", 6, 4, "plunder", 1, "Dungeon Raider", "INV_Misc_Key_10", "The dungeons give you 5 more boosters a week (50 instead of 45), the raids one more (6 instead of 5).")
Def("hunter", 7, 2, "legendhead", 1, "Legendary Head", "INV_Misc_Head_Dragon_Red", "Once a week, your first Price on its Head is legendary: on a creature whose card is epic at most, its card is given to you for sure; on an enemy player, a booster of a dungeon to choose. The first time: an achievement and a title of prestige.", { limit = "week", capstone = true, ach = "tLegend", req = { "mark3" } })

-- the Gambler
Def("gambler", 1, 1, "stake", 5, "Opening Stake", "INV_Misc_Coin_01", "Your first booster of the day: a %s chance that one of its cards goes up a rarity (epic at most).", { per = 0.04, fmt = "pct" })
Def("gambler", 1, 2, "scratch", 5, "Scratch Card", "INV_Misc_Ticket_Tarot_Portal_01", "Each booster you open has a %s chance to hide a scratch card: 500 rubies (60 %%), 2 000 (30 %%), 10 000 (9 %%) or a booster of a zone (1 %%).", { per = 0.01, fmt = "pct" })
Def("gambler", 1, 3, "eye", 1, "Gambler's Eye", "INV_Misc_Eye_01", "At the innkeeper's bet, you see the rarity of one of the cards face down before you choose.")
Def("gambler", 2, 1, "cratenose", 5, "Nose for Cases", "INV_Crate_05", "The cases come %s more often.", { per = 0.06, fmt = "pct" })
Def("gambler", 2, 2, "sore", 3, "Sore Loser", "Spell_Shadow_Curse", "When you lose the innkeeper's bet, a %s chance that he gives your stake back.", { per = 0.1, fmt = "pct" })
Def("gambler", 2, 3, "martingale", 3, "Martingale", "INV_Misc_Coin_03", "Each bet lost in a row at an innkeeper adds %s to your chance to win the next one, until you win.", { per = 0.05, fmt = "pct" })
Def("gambler", 2, 4, "sidebet", 1, "Side Bet", "INV_Misc_Coin_17", "Before you open a booster of a zone, you can bet 1 000 rubies: an epic card or better in it, and you win 7 000.", { active = true, toggle = true })
-- (1.15.1, his words of November 20: « remplacer forgé par la foudre par forgé par les titans (Mais baisse les pourcentage
-- de 1% à 0.5%) »)
Def("gambler", 3, 1, "jackpot", 5, "Jackpot", "INV_Misc_Gem_Ruby_01", "When a legendary or mythic card comes out of your booster, a %s chance that the whole booster becomes titanforged.", { per = 0.005, fmt = "pct" })
Def("gambler", 3, 2, "double", 1, "Double or Nothing", "INV_Misc_Dice_02", "Active: bet your next booster: an even chance that it holds two more cards, or two fewer (one for a booster of a dungeon or a raid). Recharges in %s.", { cd = 12 * H, active = true, toggle = true })
Def("gambler", 3, 3, "mystery", 1, "Mystery Box", "INV_Box_01", "Once a day, the reseller sells you a mystery card for 10 000 rubies: common (50 %%), uncommon (28 %%), rare (15 %%), epic (6 %%) or legendary (1 %%), of an album drawn by chance.", { limit = "day" })
-- (1.15.3, his words of November 23: « genre il active puis il ouvre sa caisse si ça lui plaît pas il peut relancer une nouvelle
-- fois ? (Utilisable 1/2/3 fois en fonction des talents et une fois toutes les 6h) », then « Je suis 100% d'accord ») A talent to
-- use: a button under the card a case gave (UI/Crate.lua), its uses by its ranks, each back 6 hours after (charges, back)
Def("gambler", 4, 1, "second", 3, "Second Chance", "INV_Crate_04", "After you open a case, draw its card again: a new card in its place (its rank, its card, its finish, its frost, its wear), and you keep the new one. Uses: %s, each back 6 hours after it is used.", { per = 1, fmt = "num", active = true, charges = true, back = 6 * H })
Def("gambler", 4, 2, "relance", 3, "Raise", "INV_Misc_Dice_01", "Double or Nothing leans your way: one more card won (rank 1), one card fewer lost (rank 2), a 60 %% chance to win (rank 3).", { req = { "double" } })
Def("gambler", 4, 3, "croupier", 3, "Croupier", "INV_Misc_Coin_06", "A bet won at an innkeeper: a %s chance of a second bet offered the same day.", { per = 0.15, fmt = "pct" })
Def("gambler", 4, 4, "coinflip", 1, "Coin Flip", "INV_Misc_Coin_05", "Once a day at a reseller: sell a copy on the toss of a coin, twice its price or nothing.", { limit = "day" })
Def("gambler", 5, 1, "masterkey", 1, "Master Key", "INV_Misc_Key_15", "Twice a day, a case opens without a key.", { limit = "day", uses = 2 })
Def("gambler", 5, 2, "flambe", 3, "Flambé", "Spell_Arcane_Blink", "Double or Nothing recharges in %s.", { vals = { 10 * H, 8 * H, 6 * H }, fmt = "dur", req = { "relance" } })
Def("gambler", 5, 3, "wager", 1, "Expert's Wager", "INV_Misc_Spyglass_03", "Before an appraisal, bet on its grade: 8 or better, it costs you nothing; under 8, it costs you twice its price.", { toggle = true })
Def("gambler", 6, 1, "allin", 1, "All In", "INV_Misc_Coin_09", "Once a week, bet up to 10 %% of your rubies (50 000 at most): a 45 %% chance to double your stake, else you lose it.", { limit = "week", active = true })
Def("gambler", 6, 2, "doublewin", 3, "Double Win", "Spell_Holy_SurgeOfLight", "Double or Nothing won: a %s chance to win a second time, two more cards again.", { per = 0.1, fmt = "pct", req = { "flambe" } })
Def("gambler", 7, 2, "wheel", 1, "Darkmoon Wheel", "INV_Misc_Ticket_Tarot_Stack_01", "Each day, spin the wheel: nothing (40 %%), 1 500 rubies (30 %%), a booster of a zone (22 %%), two boosters of a zone (6 %%) or a booster of a dungeon (2 %%). The first time it stops on the booster of a dungeon: an achievement and a title of prestige.", { limit = "day", active = true, capstone = true, ach = "tWheel" })

-- the talents of each tree, in their order; (1.15.1: no choice between two talents any more, as in the game)
TL.TREE = {}
TL.CHOICES = {}
TL.AT = {}
for _, t in ipairs(TL.LIST) do
	TL.TREE[t.spec] = TL.TREE[t.spec] or {}
	CuratorOctoFull.Insert(TL.TREE[t.spec], t)
	TL.AT[t.spec .. ":" .. t.tier .. ":" .. t.col] = t
end

function TL.ChoiceOf()
	return nil
end

-- The most points each tier of a tree holds, and the ranks of each tree.
TL.HOLD = {}
TL.RANKS = {}
for _, t in ipairs(TL.LIST) do
	local hold = TL.HOLD[t.spec] or {}
	TL.HOLD[t.spec] = hold
	hold[t.tier] = (hold[t.tier] or 0) + t.ranks
	TL.RANKS[t.spec] = (TL.RANKS[t.spec] or 0) + t.ranks
end

-- The points a tier asks, spent in its tree in the tiers above it: TL.TIER_NEED more for each tier (0, 5, 10... 30).
function TL.Gate(tier)
	return math.max(0, (math.floor(tonumber(tier) or 1) - 1) * TL.TIER_NEED)
end

-------------------------------------------------------------------------------
-- The state of the account
-------------------------------------------------------------------------------
local function Now()
	return (GetServerTime and CuratorOctoFull.ServerTime()) or time()
end
TL.Now = Now

local function State()
	local db = ns.db
	if not db then
		return nil
	end
	local t = db.talents
	if type(t) ~= "table" then
		t = { v = TL.VERSION }
		db.talents = t
	end
	if type(t.ranks) ~= "table" then
		t.ranks = {}
	end
	if type(t.cd) ~= "table" then
		t.cd = {}
	end
	return t
end
TL.State = State

-- The ranks applied (a copy can be passed to the functions that take ranks).
function TL:Ranks()
	local t = ns.db and ns.db.talents
	return (type(t) == "table" and type(t.ranks) == "table") and t.ranks or {}
end

-- The points spent in a tree (in a table of ranks; the ranks applied by default).
function TL:TreeSpent(spec, ranks)
	local n = 0
	for id, r in pairs(ranks or self:Ranks()) do
		local d = self.BY[id]
		if d and d.spec == spec then
			n = n + (tonumber(r) or 0)
		end
	end
	return n
end

-- (1.15.1: the three trees at once) The tree a collector is known by, the one he spent the most in (the first of them
-- when two are even); nil while nothing is spent. Said on his profile, under his name, in the tooltips of the players.
function TL:Spec(ranks)
	local best, most = nil, 0
	for _, s in ipairs(self.SPECS) do
		local n = self:TreeSpent(s.key, ranks)
		if n > most then
			best, most = s.key, n
		end
	end
	return best
end

function TL:SpecDef(key)
	return self.SPEC_BY[key or self:Spec() or ""]
end

-- Its name (female: the name of a female character, in the languages that make one).
function TL:SpecName(key, female)
	local s = self.SPEC_BY[key or ""]
	if not s then
		return nil
	end
	if female then
		local fk = s.name .. "#f"
		local v = L[fk]
		if v ~= fk then
			return v
		end
	end
	return L[s.name]
end

function TL:Female()
	return ns.Achievements and ns.Achievements:Female() or false
end

-- The level of the collector.
function TL:Level()
	return ns.Level and ns.Level:Level() or 1
end

-- The points: the first at collector level TL.CHOOSE, then one for each level up to the legend (56 at level 60), then
-- one every two levels (76 at level 100).
function TL:Points(level)
	level = level or self:Level()
	if level < self.CHOOSE then
		return 0
	end
	local legend = (ns.Level and ns.Level.LEGEND) or 60
	if level <= legend then
		return level - self.CHOOSE + 1
	end
	return legend - self.CHOOSE + 1 + math.floor((level - legend) / 2)
end

-- (no specialization to choose any more: the trees are open from the first point)
function TL:CanChoose()
	return false
end

function TL:Choose()
	return false
end

function TL:PastLegend()
	local LV = ns.Level
	return self:Level() > ((LV and LV.LEGEND) or 60)
end

function TL:LegendLevel()
	local LV = ns.Level
	return ((LV and LV.LEGEND) or 60) + 1
end

-- The points spent (in a table of ranks; the ranks applied by default).
function TL:Spent(ranks)
	local n = 0
	for id, r in pairs(ranks or self:Ranks()) do
		if self.BY[id] then
			n = n + (tonumber(r) or 0)
		end
	end
	return n
end

-- The rank of a talent, applied (0 else).
function TL:Rank(id)
	local d = self.BY[id]
	if not d then
		return 0
	end
	return math.max(0, math.min(d.ranks, math.floor(tonumber(self:Ranks()[id]) or 0)))
end

function TL:Has(id)
	return self:Rank(id) > 0
end

-- The value of a talent at a rank (the rank it has by default; 0 without it).
function TL:Value(id, rank)
	local d = self.BY[id]
	rank = rank or self:Rank(id)
	if not d or rank <= 0 then
		return 0
	end
	if d.vals then
		return d.vals[math.min(rank, CuratorOctoFull.Length(d.vals))]
	elseif d.fixed then
		return d.fixed
	elseif d.per then
		return (d.base or 0) + d.per * rank
	end
	return 1
end

function TL:V(id)
	return self:Value(id)
end

-- (the talents of the Archivist and the Smuggler gone: a grade and a contract as they come)
function TL:Sleeves(g)
	return tonumber(g)
end

function TL:FinePrint()
	return false
end

-- "+15 %", "1,4", "30 min": a value as a talent writes it.
function TL:Format(d, v)
	if d.fmt == "pct" then
		return ns.Pct(v)
	elseif d.fmt == "dec" then
		v = math.floor(v * 10 + 0.5) / 10
		local s = (v == math.floor(v)) and tostring(math.floor(v)) or string.format(("%.1f"), v)
		return (string.gsub(s, "%.", L["."]))
	elseif d.fmt == "dur" then
		return ns.Duration(v)
	end
	return ns.Num(v)
end

-- What a talent does at a rank (0: as it is at its first rank). An active one: its time and its recharge.
function TL:Text(id, rank)
	local d = self.BY[id]
	if not d then
		return ""
	end
	rank = math.max(1, rank or 1)
	if id == "survey" then
		return string.format(L[d.desc], ns.Duration(self:SurveyTime()), ns.Duration(self:Cooldown(id)))
	elseif id == "mark" then
		return string.format(L[d.desc], ns.Duration(self:MarkTime()), ns.Duration(self:Cooldown(id)))
	elseif d.cd then
		return string.format(L[d.desc], ns.Duration(self:Cooldown(id)))
	end
	if d.val then
		local a, b = d.val(rank)
		return string.format(L[d.desc], ns.Num(a), ns.Num(b))
	end
	if d.fmt then
		return string.format(L[d.desc], self:Format(d, self:Value(id, rank)))
	end
	return (string.gsub(L[d.desc], "%%%%", "%%"))
end

function TL:Name(id)
	local d = self.BY[id]
	return d and L[d.name] or "?"
end

-- The icon of a talent (one the game may not have: a question mark).
function TL:Icon(d)
	local icon = d and d.icon
	if icon and GetFileIDFromPath then
		local ok, id = pcall(GetFileIDFromPath, icon)
		if ok and not id then
			return "Interface\\Icons\\INV_Misc_QuestionMark"
		end
	end
	return icon or "Interface\\Icons\\INV_Misc_QuestionMark"
end

-------------------------------------------------------------------------------
-- The rules of a placement of points
-------------------------------------------------------------------------------
-- The points spent in a tree in the tiers above a tier.
local function Below(ranks, spec, tier)
	local n = 0
	for id, r in pairs(ranks) do
		local d = TL.BY[id]
		if d and d.spec == spec and d.tier < tier then
			n = n + (tonumber(r) or 0)
		end
	end
	return n
end
TL.Below = Below

-- The points spent in a tier.
local function InTier(ranks, spec, tier)
	local n = 0
	for id, r in pairs(ranks) do
		local d = TL.BY[id]
		if d and d.spec == spec and d.tier == tier then
			n = n + (tonumber(r) or 0)
		end
	end
	return n
end
TL.InTier = InTier

-- Is a tier of a tree open with these ranks? false, "tier" and the points it still asks.
function TL:TierOpen(ranks, spec, tier)
	local need = self.Gate(tier)
	local have = Below(ranks, spec, tier)
	if have < need then
		return false, "tier", need - have
	end
	return true
end

-- The talent a talent waits for, learned whole (nil: none), and whether it is.
function TL:Needs(d, ranks)
	local id = d and d.req and d.req[1]
	local need = id and self.BY[id]
	if not need then
		return nil, true
	end
	return need, (tonumber((ranks or self:Ranks())[id]) or 0) >= need.ranks
end

-- Can these ranks be a placement with these points? false and why ("talent", "rank", "tier", "req", "points").
function TL:Valid(ranks, points)
	points = points or self:Points()
	local total = 0
	for id, r in pairs(ranks) do
		local d = self.BY[id]
		if type(r) ~= "number" or r < 0 or r ~= math.floor(r) then
			return false, "rank"
		end
		if r > 0 then
			if not d then
				return false, "talent"
			end
			if r > d.ranks then
				return false, "rank"
			end
			total = total + r
			if not self:TierOpen(ranks, d.spec, d.tier) then
				return false, "tier"
			end
			local _, ok = self:Needs(d, ranks)
			if not ok then
				return false, "req"
			end
		end
	end
	if total > points then
		return false, "points"
	end
	return true
end

local function Copy(t)
	local out = {}
	for k, v in pairs(t or {}) do
		out[k] = v
	end
	return out
end
TL.Copy = Copy

-- One point more in a talent (in a placement being made): false and why it cannot be.
function TL:CanAdd(ranks, id)
	local d = self.BY[id]
	if not d then
		return false, "talent"
	end
	if (ranks[id] or 0) >= d.ranks then
		return false, "max"
	end
	local try = Copy(ranks)
	try[id] = (try[id] or 0) + 1
	return self:Valid(try)
end

-- One point less (only a point placed and not applied yet comes off, and only when what stands under it still holds).
function TL:CanRemove(ranks, id, base)
	local r = ranks[id] or 0
	if r <= ((base or self:Ranks())[id] or 0) then
		return false, "applied"
	end
	local try = Copy(ranks)
	try[id] = r - 1
	if try[id] == 0 then
		try[id] = nil
	end
	return self:Valid(try)
end

-------------------------------------------------------------------------------
-- The placement being made (the talent page): points added and taken back before they are applied
-------------------------------------------------------------------------------
function TL:Pending()
	if not self.pending then
		self.pending = Copy(self:Ranks())
	end
	return self.pending
end

-- Points placed and not applied yet.
function TL:PendingCount()
	if not self.pending then
		return 0
	end
	return self:Spent(self.pending) - self:Spent()
end

function TL:AddPoint(id)
	local p = self:Pending()
	local ok, why = self:CanAdd(p, id)
	if not ok then
		return false, why
	end
	p[id] = (p[id] or 0) + 1
	ns.Fire("TALENTS_PENDING")
	return true
end

function TL:RemovePoint(id)
	local p = self:Pending()
	local ok, why = self:CanRemove(p, id)
	if not ok then
		return false, why
	end
	p[id] = p[id] - 1
	if p[id] == 0 then
		p[id] = nil
	end
	ns.Fire("TALENTS_PENDING")
	return true
end

function TL:Cancel()
	self.pending = nil
	ns.Fire("TALENTS_PENDING")
end

-- The points placed become the talents of the account (for good, until a reconversion).
function TL:Apply()
	local t = State()
	local p = self.pending
	if not (t and p) or self:PendingCount() <= 0 then
		return false
	end
	if not self:Valid(p) then
		return false
	end
	for id, r in pairs(t.ranks) do
		if (p[id] or 0) < r then
			-- (an applied point never comes off here)
			return false
		end
	end
	t.ranks = Copy(p)
	t.v = self.VERSION
	self.pending = nil
	ns.Fire("TALENTS_CHANGED")
	ns.Fire("CHANGED")
	return true
end

-------------------------------------------------------------------------------
-- The contract of reconversion
-------------------------------------------------------------------------------
-- The step of the price: the reconversions made, less one for each month without one.
function TL:RespecStep()
	local t = State()
	if not t then
		return 0
	end
	local n = tonumber(t.respecs) or 0
	local since = Now() - (tonumber(t.respecAt) or 0)
	n = n - math.floor(math.max(0, since) / self.RESPEC_DECAY)
	return math.max(0, math.min(self.RESPEC_STEPS, n))
end

-- Its price (the first one after the trees of 1.15.1 offered: nothing; step given: the price of that step).
function TL:RespecCost(step)
	if step == nil and self:FreeRespec() then
		return 0
	end
	local base = self.RESPEC_BASE * 2 ^ (step or self:RespecStep())
	return ns.Rubies and ns.Rubies:Price(base, "respec") or base
end

-- (1.15.1) The first reconversion after the trees of 1.15.1: offered (every tree is new). It does not raise the price of
-- the next one.
TL.FREE_RESPEC = "1.15.1"
function TL:FreeRespec()
	local t = ns.db and ns.db.talents
	return type(t) == "table" and t.freeRespec ~= self.FREE_RESPEC
end

-- When the price comes down a step (nil: it is as low as it goes).
function TL:RespecDown()
	local t = State()
	local step = self:RespecStep()
	if not t or step <= 0 then
		return nil
	end
	local since = Now() - (tonumber(t.respecAt) or 0)
	return self.RESPEC_DECAY - CuratorOctoFull.Mod(math.max(0, since) , self.RESPEC_DECAY)
end

-- A reconversion: its rubies paid, every point free again. True and the rubies paid, or false and why ("none": no point
-- applied, "rubies", "closed").
function TL:Respec()
	local t = State()
	if not t then
		return false, "closed"
	end
	if self:Spent() <= 0 then
		return false, "none"
	end
	local free = self:FreeRespec()
	local total = self:RespecCost()
	if not ns.Rubies then
		return false, "rubies"
	end
	local paid, why = ns.Rubies:Spend(total, "respec")
	if not paid then
		return false, why
	end
	if free then
		t.freeRespec = self.FREE_RESPEC
	else
		local step = self:RespecStep()
		t.respecs = math.min(self.RESPEC_STEPS, step + 1)
		t.respecAt = Now()
		t.paid = (tonumber(t.paid) or 0) + total
	end
	local before = self:Spec()
	t.ranks = {}
	t.armed = nil
	t.survey, t.rush, t.mark = nil, nil, nil
	self.pending = nil
	ns.Fire("TALENTS_CHANGED")
	ns.Fire("TALENTS_RESPEC", before, nil, total)
	ns.Fire("CHANGED")
	return true, total
end

-------------------------------------------------------------------------------
-- What is counted by day and by week (the day and the week of the server), the recharges
-------------------------------------------------------------------------------
-- The seconds until the daily reset, as the server tells them (nil: it does not).
local function ServerDayLeft()
	local D = C_DateAndTime
	if D and D.GetSecondsUntilDailyReset then
		local ok, left = pcall(D.GetSecondsUntilDailyReset)
		if ok and type(left) == "number" and not (issecretvalue and issecretvalue(left)) and left > 0 and left <= 86400 then
			return left
		end
	end
	return nil
end

-- A period of the talents (the day, the week): a table with its end (e). The end the server tells: a period further
-- on by more than half of one is a new one. When it tells none, the end kept holds until it is past, then the next one
-- comes in the same rhythm.
local function Period(t, field, told, span)
	local now = Now()
	local p = t[field]
	if type(p) ~= "table" or type(p.e) ~= "number" then
		p = { e = told or ((math.floor(now / span) + 1) * span) }
		t[field] = p
	elseif told then
		if told > p.e + span / 2 then
			p = { e = told }
			t[field] = p
		end
	elseif now >= p.e then
		p = { e = p.e + span * (math.floor((now - p.e) / span) + 1) }
		t[field] = p
	end
	return p
end

-- The seconds until the day of the talents ends.
function TL:UntilDay()
	local left = ServerDayLeft()
	if left then
		return left
	end
	local d = self:Day()
	return math.max(1, d.e - Now())
end

function TL:Day()
	local left = ServerDayLeft()
	return Period(State(), "day", left and (Now() + left) or nil, 86400)
end

-- The week: its end as the quests know it.
function TL:Week()
	return Period(State(), "week", ns.Quests and ns.Quests:Key("week") or nil, 604800)
end

-- The recharge of an active talent (with the talents that shorten it).
function TL:Cooldown(id)
	local d = self.BY[id]
	if not (d and d.cd) then
		return 0
	end
	local shorter = { survey = "survey3", mark = "mark3", double = "flambe" }
	local by = shorter[id]
	if by and self:Has(by) then
		return self:V(by)
	end
	return d.cd
end

-- (1.15.0) The times a talent of the day or of the week was used in it (true before: once).
local function Times(v)
	if v == true then
		return 1
	end
	return math.max(0, math.floor(tonumber(v) or 0))
end

-- (1.15.0) The times a talent of the day or of the week can still be used in it (nil: not one of those).
function TL:UsesLeft(id)
	local d = self.BY[id]
	if not (d and State() and (d.limit == "day" or d.limit == "week")) then
		return nil
	end
	if not self:Has(id) then
		return 0
	end
	local p = d.limit == "day" and self:Day() or self:Week()
	return math.max(0, (d.uses or 1) - Times(p[id]))
end

-- Seconds before an active talent (or one of the day or of the week) can be used again (0: now).
-- (1.15.3, Second Chance) A talent of uses (charges): as many as its value at its rank, each back d.back seconds after it
-- was used. The moments of its uses kept with the talents (t.used[id]), those older than d.back forgotten.
local function Used(id)
	local t = State()
	local d = TL.BY[id]
	if not (t and d and d.charges) then
		return nil
	end
	if type(t.used) ~= "table" then
		t.used = {}
	end
	local now, keep = Now(), {}
	for _, at in ipairs(type(t.used[id]) == "table" and t.used[id] or {}) do
		at = tonumber(at)
		if at and at > now - (d.back or 0) then
			keep[CuratorOctoFull.Length(keep) + 1] = at
		end
	end
	table.sort(keep)
	t.used[id] = keep
	return keep
end

-- Its uses left, how many its rank gives, and the seconds before the next one comes back (0: none away).
function TL:Charges(id)
	local d = self.BY[id]
	local most = (d and d.charges) and math.floor(self:Value(id)) or 0
	if most <= 0 then
		return 0, 0, 0
	end
	local used = Used(id) or {}
	local left = math.max(0, most - CuratorOctoFull.Length(used))
	local back = 0
	if CuratorOctoFull.Length(used) > 0 then
		-- (the one whose coming back leaves one more to use: the first when none is over the rank, after ranks taken back)
		local at = used[math.max(1, CuratorOctoFull.Length(used) - most + 1)]
		back = math.max(1, at + (d.back or 0) - Now())
	end
	return left, most, back
end

-- One of its uses spent: true, else false (none left).
function TL:Charge(id)
	if not self:Has(id) or self:Charges(id) <= 0 then
		return false
	end
	local used = Used(id)
	used[CuratorOctoFull.Length(used) + 1] = Now()
	ns.Fire("TALENT_USED", id)
	return true
end

function TL:Left(id)
	local d = self.BY[id]
	local t = State()
	if not (d and t) then
		return 0
	end
	if d.charges then
		-- (1.15.3: none left, the time before one comes back)
		local left, _, back = self:Charges(id)
		return left > 0 and 0 or back
	elseif d.cd then
		return math.max(0, (tonumber(t.cd[id]) or 0) - Now())
	elseif d.limit == "day" then
		return Times(self:Day()[id]) >= (d.uses or 1) and math.max(1, self:UntilDay()) or 0
	elseif d.limit == "week" then
		return Times(self:Week()[id]) >= (d.uses or 1) and math.max(1, self:Week().e - Now()) or 0
	end
	return 0
end

-- Learned and ready.
function TL:Ready(id)
	return self:Has(id) and self:Left(id) <= 0
end

-- Used: its recharge starts (of the day, of the week: until the next one).
function TL:Use(id)
	local d = self.BY[id]
	local t = State()
	if not (d and t) or not self:Ready(id) then
		return false
	end
	-- (1.15.3: a talent of uses, one of them)
	if d.charges then
		return self:Charge(id)
	end
	if d.cd then
		t.cd[id] = Now() + self:Cooldown(id)
	elseif d.limit == "day" or d.limit == "week" then
		local p = d.limit == "day" and self:Day() or self:Week()
		if (d.uses or 1) > 1 then
			p[id] = Times(p[id]) + 1
		else
			p[id] = true
		end
	end
	if t.armed then
		t.armed[id] = nil
	end
	ns.Fire("TALENT_USED", id)
	return true
end

-- Armed for what comes next (Double or Nothing and Side Bet on the next booster, Expert's Wager on the next appraisal).
function TL:Armed(id)
	local t = ns.db and ns.db.talents
	return type(t) == "table" and type(t.armed) == "table" and t.armed[id] == true and self:Ready(id)
end

function TL:Arm(id, on)
	local t = State()
	if not t or (on and not self:Ready(id)) then
		return false
	end
	t.armed = t.armed or {}
	t.armed[id] = on and true or nil
	ns.Fire("TALENT_ARMED", id, on)
	return true
end

-- A first time that is an achievement (its count in the stats, Achievements.lua).
function TL:Summit(id)
	local d = self.BY[id]
	if not (d and d.ach and ns.db) then
		return
	end
	local st = ns.Stats()
	if not st[d.ach] then
		st[d.ach] = true
		if ns.Achievements and ns.Achievements.Queue then
			ns.Achievements:Queue()
		end
	end
end

-- Rubies from a talent (id: its key, told to the ones who listen). A reroll: in its chest (Reroll.lua).
function TL:Rubies(n, id)
	n = math.floor(tonumber(n) or 0)
	if n <= 0 or not ns.Rubies then
		return 0
	end
	local got = ns.Rubies:Gain(n, "talent", { talent = id })
	if got > 0 then
		ns.Fire("TALENT_RUBIES", id, got)
	end
	return got
end

-- (1.15.1) Rubies of what the player does with a talent: on a reroll, in its chest (Reroll.lua: RR:Rubies).
function TL:PlayRubies(n, id)
	local RR = ns.Reroll
	if RR and RR.Rubies then
		return RR:Rubies(n, id)
	end
	return self:Rubies(n, id)
end

-- Experience from a talent.
function TL:XP(n)
	n = math.floor(tonumber(n) or 0)
	if n > 0 and ns.Level then
		return ns.Level:Gain(n, "talent")
	end
	return 0
end

-- (1.15.1) Points of a talent on the booster bar of the world, wherever the player is (no album here: a booster of a zone
-- to choose when it fills); on a reroll, as what it earns by playing (a quarter, in its chest: Rewards.lua, R:Fill).
function TL:WorldPoints(points, reason)
	local R = ns.Rewards
	points = tonumber(points) or 0
	if not R or points <= 0 then
		return 0
	end
	return R:Fill(R:WorldSeries(), points, reason, false, nil)
end

-- What follows, once nothing that is being shown would be told by it (a booster whose cards are saved before they are
-- shown, an appraisal before its verdict).
function TL:Later(fn)
	local B, XU = ns.Booster, ns.ExpertiseUI
	if (B and B.frame and B.frame:IsShown() and B.state ~= "done") or (XU and (XU.cer or XU.busy)) then
		ns.Delay(1, function()
			TL:Later(fn)
		end, TL)
		return
	end
	fn()
end

function TL:CountKeys(t)
	local n = 0
	for _ in pairs(t or {}) do
		n = n + 1
	end
	return n
end

-- The hours of the night on the clock of the player.
function TL:Night()
	local h = tonumber(date and date("%H") or nil)
	if not h then
		return false
	end
	return h >= self.NIGHT_FROM or h < self.NIGHT_TO
end

local function Roll()
	return (TL.random or math.random)()
end
TL.Roll = Roll

local function InGroup()
	if IsInGroup then
		local ok, yes = pcall(IsInGroup)
		return ok and yes == true
	end
	return false
end
TL.InGroup = InGroup

-- Inside a dungeon, a raid or a battleground.
local function InInstance()
	if IsInInstance then
		local ok, inside = pcall(IsInInstance)
		return ok and inside == true
	end
	return false
end
TL.InInstance = InInstance

-- The share of the cards of an album the collection has.
local function Share(s)
	if not (s and s.list and CuratorOctoFull.Length(s.list) > 0) then
		return 0
	end
	local owned = ns.Collection:Progress(s)
	return owned / (s.official or CuratorOctoFull.Length(s.list))
end
TL.Share = Share

-- A card the collection is missing (and not waiting in the chest of this reroll).
local function Missing(card)
	if not card or ns.Collection:Owned(card) then
		return false
	end
	local RR = ns.Reroll
	return not (RR and RR:IsReroll() and RR:Holds(card))
end
TL.Missing = Missing

-- A colour of a rarity around a name, as the chat writes it.
local function Tint(card, text)
	local r = ns.RARITY[math.min(CuratorOctoFull.Length(ns.RARITY), card and card.rarity or 1)]
	local c = r and r.text or { 1, 1, 1 }
	return string.format(("|cff%02x%02x%02x%s|r"), c[1] * 255, c[2] * 255, c[3] * 255, text)
end

-------------------------------------------------------------------------------
-- The bars of the boosters (Rewards.lua)
-------------------------------------------------------------------------------
-- (the points of what the player does: the talents of the bars count them, not those of the quests of the collector or
-- of other talents)
local PLAY = { kill = true, objective = true, quest = true, explore = true, level = true, boss = true, dungeon = true, raid = true, gather = true }
TL.PLAY = PLAY
-- (the points of the world the Field Notebook counts)
local NOTEBOOK = { explore = true, objective = true, quest = true }

-- The points of a bar: the world ("world") or the dungeons and the raids ("dungeon"). ctx: { s (the album of the
-- place), level (the level of the creature defeated, for a kill), elite, boss, raid, group, hour (the first hour of the
-- day of play) } (the page of the statistics gives a situation; nil: as it is now).
function TL:BarPoints(points, reason, kind, ctx)
	if not PLAY[reason or ""] then
		return points
	end
	ctx = ctx or {}
	local k = 1
	if kind == "world" then
		if NOTEBOOK[reason] then
			k = k + self:V("fieldbook")
		end
		local s = ctx.s
		if s == nil and ns.Rewards then
			s = ns.Rewards:WorldSeries()
		end
		if s and not s.dungeon then
			if self:Has("trails") and Share(s) < 0.5 then
				k = k + self:V("trails")
			end
			if self:Has("homeland") and self:Homeland(s) then
				k = k + self:V("homeland")
			end
			if self:Has("nomad") and self.nomad == s.key then
				k = k + self:V("nomad")
			end
		end
		if reason == "kill" and self:Has("seasoned") then
			local lv = ctx.level
			local me = UnitLevel and UnitLevel("player")
			if type(lv) == "number" and type(me) == "number" and (lv < 0 or lv >= me) then
				k = k + self:V("seasoned")
			end
		end
		local hour = ctx.hour
		if hour == nil then
			hour = self:FirstHour()
		end
		if self:Has("dew") and hour then
			k = k + self:V("dew")
		end
	end
	if self:Has("beat") and (ctx.elite or ctx.boss) then
		local group = ctx.group
		if group == nil then
			group = InGroup()
		end
		if group then
			k = k + self:V("beat")
		end
	end
	return points * k
end

-- An elite of a dungeon or a raid: its points (Regular of the Depths).
function TL:ElitePoints(points, dungeon)
	if dungeon and self:Has("deep") then
		return points + self:V("deep")
	end
	return points
end

-- A boss of a dungeon or a raid: its points (Hunting Tally).
function TL:BossPoints(points)
	return points + self:V("tally")
end

-- (the last boss: its points, the bosses' rule)
function TL:FinalPoints(points)
	return points
end

-- A quest turned in, in the album of the place: its points (Road Book: the first of the day there).
function TL:QuestPoints(points, s)
	if not (s and self:Has("roadbook")) then
		return points
	end
	local d = self:Day()
	d.road = type(d.road) == "table" and d.road or {}
	if d.road[s.key] then
		return points
	end
	d.road[s.key] = true
	return points + self:V("roadbook")
end

-- (1.15.1, his words of November 19, 20 h 57: « 45 donjon par semaines, 5 raid par semaine ») The boosters a week of a
-- kind of place ("dungeon", "raid": Rewards.lua, R:WeekMax); Dungeon Raider: 5 more in the dungeons, one more in the
-- raids (before: one more a day for both).
TL.PLUNDER = { dungeon = 5, raid = 1 }
function TL:WeekMax(kind, base)
	return base + (self:Has("plunder") and (self.PLUNDER[kind] or 0) or 0)
end

function TL:FirstClearBoosters()
	return 1
end

-- The boosters of the world just earned (Rewards.lua: R:Fill): Gold Rush, its first booster.
function TL:WorldBoosters(earned)
	if (tonumber(earned) or 0) > 0 and self:RushLeft() > 0 then
		self:Summit("rush")
	end
end

-- The hearthstone of this character: in the album of this zone. Its home inn known (Tavern.lua: the innkeeper it was
-- bound at), the album of that inn; else the name the game gives the place it is bound to, seen in the zone.
function TL:Homeland(s)
	if not s then
		return false
	end
	local T, I = ns.Tavern, ns.Inns
	local c = ns.Rewards and ns.Rewards:Char()
	local npc = c and tonumber(c.home)
	if npc and I and I.Album then
		local home = I:Album(npc)
		if home then
			return home == s
		end
	end
	return c ~= nil and c.hearth == s.key
end

-- A zone entered (Rewards.lua: PLACE_CHANGED): the hearthstone seen, the zones not played in for a while (Nomad), what
-- the album misses (Compass), the bosses of a dungeon whose card the collection misses (Scout).
function TL:Entered(s)
	local t = State()
	if not t then
		return
	end
	local now = Now()
	-- (the zone left: its time kept)
	if self.here then
		t.seen = type(t.seen) == "table" and t.seen or {}
		t.seen[self.here] = now
	end
	self.here = s and s.key or nil
	self.nomad = nil
	if not s then
		return
	end
	if s.dungeon then
		if self:Has("scout") then
			self:Scout(s)
		end
		return
	end
	t.seen = type(t.seen) == "table" and t.seen or {}
	local last = tonumber(t.seen[s.key])
	if not last or now - last >= self.NOMAD_AFTER then
		self.nomad = s.key
	end
	t.seen[s.key] = now
	-- (the hearthstone: its place named as the zone or one of its parts)
	local bind = GetBindLocation and GetBindLocation()
	if type(bind) == "string" and bind ~= "" then
		local names = {}
		for _, fn in ipairs({ GetZoneText, GetRealZoneText, GetSubZoneText, GetMinimapZoneText }) do
			if fn then
				local ok, n = pcall(fn)
				if ok and type(n) == "string" and n ~= "" then
					names[n] = true
				end
			end
		end
		if names[bind] and ns.Rewards then
			ns.Rewards:Char().hearth = s.key
		end
	end
	if self:Has("compass") then
		self:Compass(s)
	end
end

-- Compass: how many cards the album of the zone misses, and the rarest of them (once a zone and a session).
function TL:Compass(s)
	self.told = self.told or {}
	if self.told[s.key] or not s.list then
		return
	end
	self.told[s.key] = true
	local n, rarest = 0, nil
	for _, card in ipairs(s.list) do
		if Missing(card) then
			n = n + 1
			if not rarest or card.rarity > rarest.rarity then
				rarest = card
			end
		end
	end
	local C = ns.Collection
	if n == 0 then
		ns.Print(string.format(L["Compass: %s, every card found."], C:SeriesName(s)))
		return
	end
	ns.Print(string.format(L["Compass: %s, %d cards missing; the rarest: %s."], C:SeriesName(s), n, Tint(rarest, C:Name(rarest))))
end

-- (1.15.1) Scout: the bosses of a dungeon or a raid whose card the collection misses (once a place and a session).
function TL:Scout(s)
	self.scouted = self.scouted or {}
	if self.scouted[s.key] or not s.list then
		return
	end
	self.scouted[s.key] = true
	local C = ns.Collection
	local boss = {}
	for _, id in ipairs(s.bosses or {}) do
		boss[id] = true
	end
	local names = {}
	for _, card in ipairs(s.list) do
		if boss[card.npc] and Missing(card) then
			names[CuratorOctoFull.Length(names) + 1] = Tint(card, C:Name(card))
		end
	end
	if CuratorOctoFull.Length(names) == 0 then
		ns.Print(string.format(L["Scout: %s, the card of every boss found."], C:SeriesName(s)))
		return
	end
	ns.Print(string.format(L["Scout: %s, the bosses whose card you are missing: %s."], C:SeriesName(s), table.concat(names, ", ")))
end

-- Morning Dew: the first hour of play of the day (counted while the game runs).
function TL:FirstHour()
	local t = ns.db and ns.db.talents
	if type(t) ~= "table" then
		return false
	end
	local d = self:Day()
	return (tonumber(d.play) or 0) < self.DEW_TIME
end

-------------------------------------------------------------------------------
-- The cards found on the creatures (Rewards.lua)
-------------------------------------------------------------------------------
-- The chance to find the card of a creature: ctx = { elite, boss, raid, rare (the game says so), guid, gift (a talent
-- gives it), group, survey, mark } (the page of the statistics gives a situation; nil: as now).
function TL:FindChance(chance, card, ctx)
	if not card then
		return chance
	end
	ctx = ctx or {}
	if ctx.gift then
		return 1
	end
	local k = 1
	if ctx.boss then
		k = k + self:V("biggame")
	end
	local survey = ctx.survey
	if survey == nil then
		local zone = ns.Rewards and ns.Rewards:ZoneSeries()
		survey = self:SurveyLeft() > 0 and zone ~= nil and card.series == zone and Missing(card)
	end
	if survey then
		k = k * 2
	end
	local marked = ctx.mark
	if marked == nil then
		marked = self:MarkedOn(card, ctx)
		-- (a boss marked by a Legendary Head: its card given, as on any creature, Rewards.lua: R:Find reads it after)
		if marked and ctx.boss and ctx.gift == nil then
			ctx.gift = self:GiftFor(card, ctx)
			if ctx.gift then
				return 1
			end
		end
	end
	if marked then
		k = k * 3
	end
	return math.min(1, chance * k)
end

-- After the roll: the creature marked defeated, its mark ends, told when its card came.
function TL:Found(got, card, ctx)
	if ctx and ctx.mark ~= false and self:MarkedOn(card, ctx) then
		local t = State()
		t.mark = nil
		ns.Fire("TALENT_RUNNING", "mark", false)
		if got and not ctx.gift then
			self.cardProc = { id = "mark", card = card }
			ns.Fire("TALENT_PROC", "mark", card)
		end
	end
end

-- The finishes of a card found (thunderforged: second, titanforged: top): ctx as for TL:FindChance. (1.15.1: the
-- Necklace of Teeth, titanforged)
function TL:FoundFinish(top, second, ctx)
	if not ctx then
		return top, second
	end
	if ctx.elite or ctx.boss then
		local k = 1 + self:V("mounted")
		top, second = top * k, second * k
	end
	if ctx.boss then
		top = top + self:V("teeth")
		if ctx.raid then
			top = top + self:V("relics")
		end
	end
	return top, second
end

function TL:WildFinish(_, finish)
	return finish
end

-- A card a talent gives on a creature (Terra Incognita, a Legendary Head): its key, else nil. card: the card of the
-- creature, ctx as for TL:FindChance (guid, elite, rare, boss).
function TL:GiftFor(card, ctx)
	if not (card and ns.db) then
		return nil
	end
	ctx = ctx or {}
	local t = State()
	local m = t and t.mark
	-- (a Legendary Head: its card for sure, missing or not, epic at most)
	if type(m) == "table" and m.legend and not m.p and card.rarity <= 4 and self:MarkedOn(card, ctx) then
		return "legendhead"
	end
	if not Missing(card) then
		return nil
	end
	if self:Ready("terra") and card.rarity <= 3 and not ctx.boss then
		local s = ns.Rewards and ns.Rewards:ZoneSeries()
		if s and not s.dungeon and card.series == s and Share(s) < 0.75 then
			return "terra"
		end
	end
	return nil
end

-- The card given: the talent used, its achievement the first time (the toast of the card says the talent).
function TL:GiftTaken(id, card)
	self.cardProc = { id = id, card = card }
	if id == "legendhead" then
		local t = State()
		t.mark = nil
		ns.Fire("TALENT_RUNNING", "mark", false)
		self:Summit(id)
	elseif id == "terra" then
		self:Use(id)
		self:Summit(id)
	end
	ns.Fire("TALENT_PROC", id, card)
end

-- (a card already owned found on a creature: as it is, no talent changes it any more)
function TL:Blank(card)
	return card
end

function TL:OnFound()
end

-------------------------------------------------------------------------------
-- The active talents of the trees
-------------------------------------------------------------------------------
-- Survey: how long it lasts, how long it still runs.
function TL:SurveyTime()
	return self.SURVEY_BASE + self:V("survey2")
end

function TL:SurveyLeft()
	local t = ns.db and ns.db.talents
	if type(t) ~= "table" or not self:Has("survey") then
		return 0
	end
	return math.max(0, (tonumber(t.survey) or 0) - Now())
end

function TL:StartSurvey()
	if not self:Use("survey") then
		return false
	end
	local t = State()
	t.survey = Now() + self:SurveyTime()
	ns.PlayFor(ns.SND.charge, 1.5)
	ns.Print(string.format(L["Survey: for %s, the creatures of your zone whose card you are missing give it twice as often."], ns.Duration(self:SurveyTime())))
	self:Ends("survey", self:SurveyTime())
	return true
end

-- (1.15.1) Gold Rush: once a day, half an hour.
function TL:RushLeft()
	local t = ns.db and ns.db.talents
	if type(t) ~= "table" or not self:Has("rush") then
		return 0
	end
	return math.max(0, (tonumber(t.rush) or 0) - Now())
end

function TL:StartRush()
	if not self:Use("rush") then
		return false
	end
	local t = State()
	t.rush = Now() + self.RUSH_TIME
	ns.PlayFor(ns.SND.charge, 1.5)
	ns.Print(string.format(L["Gold Rush: for %s, what you gather, the items you make and your profession points fill your bar three times as much."], ns.Duration(self.RUSH_TIME)))
	self:Ends("rush", self.RUSH_TIME)
	return true
end

-- What a Gold Rush makes of the points of the professions and the gathering.
function TL:Rushed(points)
	if self:RushLeft() > 0 then
		return points * self.RUSH_K
	end
	return points
end

-- (the Expedition of the Cartographer: gone)
function TL:ExpeditionLeft()
	return 0
end

function TL:StartExpedition()
	return false
end

-- The end of a talent that runs, told (its event: the bar and the page follow).
function TL:Ends(id, left)
	ns.Fire("TALENT_RUNNING", id, true)
	if ns.Delay then
		ns.Delay(left + 0.5, function()
			ns.Fire("TALENT_RUNNING", id, false)
		end, TL)
	end
end

-- Price on its Head: how long the mark holds, the creature marked.
function TL:MarkTime()
	return self.MARK_BASE + self:V("mark2")
end

function TL:Marked(guid)
	local t = ns.db and ns.db.talents
	local m = type(t) == "table" and t.mark
	if type(m) ~= "table" or not guid or m.g ~= guid then
		return false
	end
	return (tonumber(m.u) or 0) > Now()
end

-- The creature of a card defeated is the one marked: by its GUID; a boss (the game gives no GUID of it where its card
-- is drawn, Rewards.lua: R:OnBoss), by its card. (1.15.3) A mark made in a dungeon or a raid, where the game hides the
-- GUID of the target (TL:MarkBlind): by its card, or the next boss of its place.
function TL:MarkedOn(card, ctx)
	ctx = ctx or {}
	local t = ns.db and ns.db.talents
	local m = type(t) == "table" and t.mark
	if type(m) ~= "table" or (tonumber(m.u) or 0) <= Now() then
		return false
	end
	if ctx.guid and m.g ~= nil then
		return self:Marked(ctx.guid)
	end
	if card == nil then
		return false
	end
	if m.boss and m.s ~= nil then
		return ctx.boss == true and type(card.series) == "table" and card.series.key == m.s
	end
	return m.k ~= nil and m.k == card.key and (ctx.boss == true or m.g == nil)
end

function TL:MarkLeft()
	local t = ns.db and ns.db.talents
	local m = type(t) == "table" and t.mark
	if type(m) ~= "table" then
		return 0
	end
	return math.max(0, (tonumber(m.u) or 0) - Now())
end

-- (the name of a player without his realm)
local function Bare(name)
	if type(name) ~= "string" then
		return nil
	end
	return (CuratorOctoFull.Match(name, "^([^%-]+)") or name)
end

-- The target marked: a creature whose card is known, or (1.15.1) an enemy player (its unit, "target" by default). True;
-- false and why ("card": no creature with a card nor enemy player targeted, "ready").
function TL:MarkTarget(unit)
	unit = unit or "target"
	if not self:Ready("mark") then
		return false, "ready"
	end
	local ok, guid = pcall(UnitGUID, unit)
	-- (1.15.3, a player's ticket: « Price on its Head » on Drakkisath, in Stratholme: in the dungeons and the raids the
	-- game hides the GUID of the target, a secret value; there, TL:MarkBlind)
	if ok and issecretvalue and issecretvalue(guid) then
		return self:MarkBlind(unit)
	end
	if not ok or type(guid) ~= "string" then
		return false, "card"
	end
	local dead = UnitIsDead and CuratorOctoFull.Select(2, pcall(UnitIsDead, unit))
	if dead == true then
		return false, "card"
	end
	local kind, _, _, _, _, id = strsplit("-", guid)
	local player, name = false, nil
	if kind == "Player" then
		local okE, enemy = false, false
		if UnitIsEnemy then
			okE, enemy = pcall(UnitIsEnemy, "player", unit)
		end
		local okN, n = pcall(UnitName, unit)
		name = okN and Bare(n) or nil
		if not (okE and enemy == true and name and not (issecretvalue and issecretvalue(name))) then
			return false, "card"
		end
		player = true
	end
	local npc = (kind == "Creature" or kind == "Vehicle") and tonumber(id) or nil
	local card = npc and ns.Cards["c" .. npc]
	if not (card or player) then
		return false, "card"
	end
	self:Use("mark")
	local t = State()
	-- (Legendary Head: the first mark of the week that can pay it, an enemy player or a creature whose card is epic at
	-- most)
	local legend = false
	if self:Ready("legendhead") and (player or (card and card.rarity <= 4)) then
		self:Use("legendhead")
		legend = true
	end
	t.mark = { g = guid, k = card and card.key or nil, p = player and name or nil, u = Now() + self:MarkTime(), legend = legend or nil }
	ns.Play(ns.SND.stamp)
	if player then
		if legend then
			ns.Print(string.format(L["Legendary Head: %s is marked; defeat him within %s and a booster of a dungeon is yours."], name, ns.Duration(self:MarkTime())))
		else
			ns.Print(string.format(L["Price on its Head: %s is marked; defeat him within %s and 500 rubies are yours."], name, ns.Duration(self:MarkTime())))
		end
	elseif legend then
		ns.Print(string.format(L["Legendary Head: %s is marked; defeat it within %s and its card is yours (epic at most)."], ns.Collection:Name(card), ns.Duration(self:MarkTime())))
	else
		ns.Print(string.format(L["Price on its Head: %s is marked; defeat it within %s and your chance to find its card is tripled."], ns.Collection:Name(card), ns.Duration(self:MarkTime())))
	end
	self:Ends("mark", self:MarkTime())
	return true
end

-- (1.15.3, a player's ticket: « Price on its Head » on Drakkisath, in Stratholme) The target marked in a dungeon or a raid
-- of an album, where the game hides its GUID (a secret value): its card by its name, when the game says the name, among
-- the cards of the place; the game hiding its name too, the next boss of the place defeated within the time
-- (TL:MarkedOn). Anywhere else (no album here): no mark, as before. True; false and why, as TL:MarkTarget.
local function Plain(v)
	return not (issecretvalue and issecretvalue(v))
end

function TL:MarkBlind(unit)
	local R = ns.Rewards
	local s = R and R.ZoneSeries and R:ZoneSeries()
	if not (type(s) == "table" and s.dungeon) then
		return false, "card"
	end
	if UnitIsDead then
		local okD, dead = pcall(UnitIsDead, unit)
		if okD and Plain(dead) and dead == true then
			return false, "card"
		end
	end
	local card
	local okN, name = pcall(UnitName, unit)
	if okN and type(name) == "string" and Plain(name) and name ~= "" then
		card = R.BossByName and R:BossByName(s, name) or nil
		if not card and R.NpcByName then
			local npc = R:NpcByName(s, name)
			card = npc and ns.Cards["c" .. npc] or nil
		end
		-- (a name the game says, of no card of the place: a player, a creature without a card)
		if not card then
			return false, "card"
		end
	end
	self:Use("mark")
	local t = State()
	local legend = false
	if card and self:Ready("legendhead") and card.rarity <= 4 then
		self:Use("legendhead")
		legend = true
	end
	t.mark = { k = card and card.key or nil, s = (not card) and s.key or nil, boss = (not card) or nil, u = Now() + self:MarkTime(),
		legend = legend or nil }
	ns.Play(ns.SND.stamp)
	local time = ns.Duration(self:MarkTime())
	if not card then
		ns.Print(string.format(L["Price on its Head: the next boss of %s you defeat within %s is marked; your chance to find its card is tripled."],
			ns.Collection:SeriesName(s), time))
	elseif legend then
		ns.Print(string.format(L["Legendary Head: %s is marked; defeat it within %s and its card is yours (epic at most)."], ns.Collection:Name(card), time))
	else
		ns.Print(string.format(L["Price on its Head: %s is marked; defeat it within %s and your chance to find its card is tripled."], ns.Collection:Name(card), time))
	end
	self:Ends("mark", self:MarkTime())
	return true
end

-- Double or Nothing: armed on the next booster.
function TL:ArmDouble(on)
	if on == nil then
		on = not self:Armed("double")
	end
	return self:Arm("double", on)
end

-- What a bet on a booster does (s: its album): its cards more (or fewer), won or lost (twice won: Double Win). nil when
-- nothing is bet. Used then.
function TL:Bet(s)
	if not self:Armed("double") or (s and s.event) then
		return nil
	end
	local lair = s and s.dungeon
	local r = self:Rank("relance")
	local win = Roll() < ((r >= 3) and 0.6 or 0.5)
	local delta, twice
	if win then
		delta = (lair and 1 or 2) + ((r >= 1) and 1 or 0)
		if self:Has("doublewin") and Roll() < self:V("doublewin") then
			delta, twice = delta * 2, true
		end
	else
		delta = -((lair and 1 or 2) - ((r >= 2) and 1 or 0))
	end
	self:Use("double")
	return { win = win, delta = delta, twice = twice or nil }
end

-- (High Roller gone: a display is never bet)
function TL:BetDisplay()
	return nil
end

-- (the Black Market and the Special Order of the Smuggler: gone)
function TL:BlackMarketOff()
	return 0
end

function TL:BlackMarket()
	return nil
end

function TL:OpenBlackMarket()
	return nil, "ready"
end

function TL:BuyBlackMarket()
	return false, "none"
end

function TL:OrderPrice()
	return 0
end

function TL:CanOrder()
	return false, "ready"
end

function TL:Order()
	return false, "ready"
end

-- The Darkmoon Wheel: its parts.
function TL:WheelParts()
	local out = {}
	for _, p in ipairs(self.WHEEL) do
		out[CuratorOctoFull.Length(out) + 1] = { p[1], p[2] }
	end
	return out
end

-- The wheel spun (once a day): where it stops, what it gives. The part ("nothing", "rubies", "zone", "zone2",
-- "dungeon"), or nil and why ("ready").
function TL:Spin()
	if not self:Ready("wheel") then
		return nil, "ready"
	end
	if ns.Guard and not ns.Guard:AllowAll() then
		return nil, "guard"
	end
	self:Use("wheel")
	local x = Roll() * 100
	local got = "nothing"
	for _, p in ipairs(self:WheelParts()) do
		if x < p[2] then
			got = p[1]
			break
		end
		x = x - p[2]
	end
	local LV = ns.Level
	if got == "rubies" then
		self:Rubies(self.WHEEL_RUBIES, "wheel")
	elseif got == "zone" and LV then
		LV:AddChoice("zone", 1)
	elseif got == "zone2" and LV then
		LV:AddChoice("zone", 2)
	elseif got == "dungeon" and LV then
		LV:AddChoice("dungeon", 1)
		self:Summit("wheel")
	end
	self:Day().wheelGot = got
	ns.Fire("TALENT_PROC", "wheel", got)
	ns.Fire("CHANGED")
	return got
end

-- (Glance of the Archivist: gone)
function TL:CanGlance()
	return false
end

-- (1.15.1) All In: the most it can bet now (0: not now).
function TL:AllInMax()
	if not (self:Ready("allin") and ns.Rubies) then
		return 0
	end
	local have = ns.Rubies:Balance()
	return math.max(0, math.min(self.ALLIN_MAX, math.floor(have * self.ALLIN_SHARE)))
end

-- All In played: the stake (1 to TL:AllInMax()) bet, doubled or lost. True and won, the stake; false and why ("ready",
-- "stake", "rubies", "guard").
function TL:AllIn(stake)
	local most = self:AllInMax()
	if most <= 0 then
		return false, "ready"
	end
	stake = math.floor(tonumber(stake) or 0)
	if stake < 1 or stake > most then
		return false, "stake"
	end
	if ns.Guard and not ns.Guard:AllowAll() then
		return false, "guard"
	end
	local paid, why = ns.Rubies:Spend(stake, "allin")
	if not paid then
		return false, why or "rubies"
	end
	self:Use("allin")
	local won = Roll() < self.ALLIN_WIN
	if won then
		self:Rubies(stake * 2, "allin")
	end
	local st = ns.Stats()
	st.allIn = (tonumber(st.allIn) or 0) + 1
	ns.Fire("TALENT_PROC", "allin", won, stake)
	ns.Fire("CHANGED")
	return true, won, stake
end

-- (1.15.1) Side Bet: armed, the next booster of a zone (not of an event, nor of a dungeon) is the bet.
function TL:ArmSide(on)
	if on == nil then
		on = not self:Armed("sidebet")
	end
	if on and not (ns.Rubies and ns.Rubies:Has(self.SIDE_STAKE)) then
		return false, "rubies"
	end
	return self:Arm("sidebet", on)
end

-- (1.15.1) Expert's Wager: the next appraisal is a wager.
function TL:ArmWager(on)
	if on == nil then
		on = not self:Armed("wager")
	end
	return self:Arm("wager", on)
end

-- An appraisal made (Expertise.lua): its wager, when it was armed and the collection holds its price a second time
-- (price: what it cost, grade: the grade it got). "won" (its price given back), "lost" (its price paid again) or nil.
function TL:Wager(price, grade)
	if not self:Armed("wager") then
		return nil
	end
	local t = State()
	t.armed.wager = nil
	ns.Fire("TALENT_ARMED", "wager", false)
	price = math.floor(tonumber(price) or 0)
	if price <= 0 or not ns.Rubies then
		return nil
	end
	if (tonumber(grade) or 0) >= self.WAGER_GRADE then
		ns.Rubies:Gain(price, "back")
		ns.Fire("TALENT_PROC", "wager", true, price)
		return "won"
	end
	if not ns.Rubies:Spend(price, "expertise") then
		return nil
	end
	ns.Fire("TALENT_PROC", "wager", false, price)
	return "lost"
end

-- Whether an appraisal can be a wager now (its price twice in the purse).
function TL:CanWager(price)
	return self:Ready("wager") and ns.Rubies ~= nil and ns.Rubies:Has(2 * math.max(0, math.floor(tonumber(price) or 0)))
end

-- (1.15.1) Mystery Box: a card drawn at a reseller, once a day. The card and its price; nil and why ("ready", "here",
-- "rubies", "guard", "none").
function TL:MysteryPool(rarity)
	local out = {}
	local RV = ns.Reseller
	for _, card in ipairs(RV and RV:Pool() or {}) do
		if card.rarity == rarity then
			out[CuratorOctoFull.Length(out) + 1] = card
		end
	end
	return out
end

function TL:OpenMystery()
	if not self:Ready("mystery") then
		return nil, "ready"
	end
	local RV = ns.Reseller
	if not (RV and RV.here) then
		return nil, "here"
	end
	if not (ns.Rubies and ns.Rubies:Has(self.MYSTERY_PRICE)) then
		return nil, "rubies"
	end
	local x = Roll() * 100
	local rarity = 1
	for r, p in ipairs(self.MYSTERY_ODDS) do
		if x < p then
			rarity = r
			break
		end
		x = x - p
	end
	local pool = self:MysteryPool(rarity)
	while CuratorOctoFull.Length(pool) == 0 and rarity > 1 do
		rarity = rarity - 1
		pool = self:MysteryPool(rarity)
	end
	if CuratorOctoFull.Length(pool) == 0 then
		return nil, "none"
	end
	local card = pool[math.random(CuratorOctoFull.Length(pool))]
	if ns.Guard and not ns.Guard:Allow(card.series, card) then
		return nil, "guard"
	end
	local paid, why = ns.Rubies:Spend(self.MYSTERY_PRICE, "resell")
	if not paid then
		return nil, why or "rubies"
	end
	self:Use("mystery")
	self:Day().mysteryCard = card.key
	local new = ns.Collection:Grant(card, nil, "r")
	local st = ns.Stats()
	st.mysteryBoxes = (tonumber(st.mysteryBoxes) or 0) + 1
	ns.Fire("RESELL_BOUGHT", card, self.MYSTERY_PRICE, new)
	ns.Fire("TALENT_PROC", "mystery", card)
	ns.Fire("CHANGED")
	return card, self.MYSTERY_PRICE
end

-- (1.15.1) Coin Flip: the toss of the coin of a copy sold (Reseller.lua: RV:FlipSell), heads (true) or tails.
function TL:Toss()
	return Roll() < 0.5
end

-- (1.15.1) Diamond Hunter: a diamond more (kind: "dungeon", "bg"), 0 or 1 (Diamonds.lua).
function TL:DiamondMore()
	if self:Has("diamond") and Roll() < self:V("diamond") then
		return 1
	end
	return 0
end

-- (1.15.1) The innkeeper's bet (Tavern.lua): Martingale, a bet lost turned now and then, the bets lost in a row; the
-- Croupier, a second bet offered.
function TL:MartingaleChance()
	local t = ns.db and ns.db.talents
	local lost = type(t) == "table" and tonumber(t.lostRow) or 0
	return math.min(0.95, lost * self:V("martingale"))
end

-- A bet made (won or not; offered: the second bet of the day offered already): the bets lost in a row counted; true when
-- the Croupier offers a second bet today (Tavern.lua keeps it).
function TL:BetDone(won, offered)
	local t = State()
	if not t then
		return false
	end
	if not won then
		t.lostRow = (tonumber(t.lostRow) or 0) + 1
		return false
	end
	t.lostRow = nil
	if not offered and self:Has("croupier") and Roll() < self:V("croupier") then
		local st = ns.Stats()
		st.croupier = (tonumber(st.croupier) or 0) + 1
		ns.Fire("TALENT_PROC", "croupier")
		return true
	end
	return false
end

-- The active talents on the bar of the boosters (UI/BoosterBar.lua), in their order: those learned.
TL.BAR_ACTIVES = { "survey", "rush", "mark", "double", "sidebet", "wheel", "allin" }
function TL:BarActives()
	local out = {}
	for _, id in ipairs(self.BAR_ACTIVES) do
		if self:Has(id) then
			out[CuratorOctoFull.Length(out) + 1] = id
		end
	end
	return out
end

-- The state of a talent to use: "running" and its time left (Survey, Gold Rush, a mark), "armed" (Double or Nothing
-- and Side Bet on the next booster, Expert's Wager on the next appraisal), "cooldown" and the time before it is ready,
-- "ready".
function TL:ActiveState(id)
	if id == "survey" and self:SurveyLeft() > 0 then
		return "running", self:SurveyLeft()
	elseif id == "rush" and self:RushLeft() > 0 then
		return "running", self:RushLeft()
	elseif id == "mark" and self:MarkLeft() > 0 then
		return "running", self:MarkLeft()
	elseif (id == "double" or id == "sidebet" or id == "wager") and self:Armed(id) then
		return "armed", 0
	end
	local left = self:Left(id)
	if left > 0 then
		return "cooldown", left
	end
	return "ready", 0
end

-- A talent to use, used where it can be (the bar of the boosters, the page of the talents, /curator active): true; false
-- and why ("ready": not ready, "card": no creature with a card nor enemy player targeted, "rubies", "where": used
-- elsewhere, its words said). What it does is said in the chat.
function TL:Activate(id)
	if not self:Has(id) then
		return false, "talent"
	end
	if ns.Beta and ns.Beta.Blocked and ns.Beta:Blocked() then
		return false, "closed"
	end
	local state, left = self:ActiveState(id)
	if id == "survey" or id == "rush" then
		if state == "running" then
			ns.Print(string.format((id == "survey" and L["Survey runs: %s left."] or L["Gold Rush runs: %s left."]), ns.Duration(left)))
			return false, "running"
		end
		if (id == "survey" and self:StartSurvey()) or (id == "rush" and self:StartRush()) then
			return true
		end
		return false, "ready"
	elseif id == "mark" then
		local ok, why = self:MarkTarget("target")
		if not ok and why == "card" then
			ns.Print(L["Price on its Head: target a creature that has a Curator card, or an enemy player, first."])
		end
		return ok, why
	elseif id == "double" then
		if not self:Armed("double") and not self:Ready("double") then
			return false, "ready"
		end
		local on = not self:Armed("double")
		self:ArmDouble(on)
		ns.Print(on and L["Double or Nothing: your next booster is the bet."] or L["Double or Nothing: the bet is taken back."])
		return true, on and "armed" or "unarmed"
	elseif id == "sidebet" then
		local on = not self:Armed("sidebet")
		local ok, why = self:ArmSide(on)
		if not ok then
			if why == "rubies" then
				ns.Print(string.format(L["Side Bet: you need %s to bet."], ns.Rubies and ns.Rubies.Text(self.SIDE_STAKE) or tostring(self.SIDE_STAKE)))
			end
			return false, why or "ready"
		end
		ns.Print(on and L["Side Bet: 1 000 rubies on your next booster of a zone; an epic card or better in it, and you win 7 000."]
			or L["Side Bet: the bet is taken back."])
		return true, on and "armed" or "unarmed"
	elseif id == "wager" then
		local on = not self:Armed("wager")
		self:ArmWager(on)
		ns.Print(on and L["Expert's Wager: your next appraisal is a wager."] or L["Expert's Wager: the wager is taken back."])
		return true, on and "armed" or "unarmed"
	elseif id == "wheel" then
		if not self:Ready("wheel") then
			return false, "ready"
		end
		if ns.WheelUI then
			ns.WheelUI:Open()
			return true
		end
		if self:Spin() ~= nil then
			return true
		end
		return false, "ready"
	elseif id == "allin" then
		if not self:Ready("allin") then
			return false, "ready"
		end
		if ns.AllInUI then
			ns.AllInUI:Open()
			return true
		end
		return false, "where"
	elseif id == "mystery" or id == "coinflip" then
		ns.Print(string.format(L["%s: at a reseller (a vendor of general goods or of trade supplies), the tab Under the counter of his window."], self:Name(id)))
		return false, "where"
	end
	return false, "where"
end

-- (the Contract of the Day: gone)
function TL:DailyTarget()
	return nil
end

-------------------------------------------------------------------------------
-- The quests of the collector, the achievements, the experience, the rubies
-------------------------------------------------------------------------------
-- (the kinds of quests of Wanted Poster: the dungeons, the raids and the PvP)
local WANTED = { dungeonBoss = true, dungeonDone = true, dungeonElite = true, raidBoss = true, raidDone = true, hk = true, bgWin = true,
	bgPlay = true, bgWinIn = true, bgHk = true, worldHk = true, pvpClass = true, pvpRace = true, pvpRank = true, pvp60 = true }
TL.EXPLORER_KINDS, TL.WANTED_KINDS = {}, WANTED

-- The experience of a quest of the collector (its kind).
function TL:QuestXP(xp, kind)
	if WANTED[kind or ""] and self:Has("wanted") then
		return math.floor(xp * (1 + self:V("wanted")) + 0.5)
	end
	return xp
end

function TL.OfAch()
	return false
end

-- (no talent adds to the achievements any more)
function TL:AchBonus()
	return 1
end

function TL:GainXP(n)
	return n
end

-- The rubies earned with the talents (why: what they come from, Rubies.lua; ctx: the quest they come from, { kind,
-- period, section }): Wanted Poster, the quests of the dungeons, of the raids and of PvP.
function TL:RubyGain(n, why, ctx)
	if why == "talent" or why == "back" or why == "gift" then
		return n
	end
	if (why == "quest" or why == "auto") and type(ctx) == "table" and self:Has("wanted")
		and (ctx.section == "dungeon" or ctx.section == "raid" or ctx.section == "pvp") then
		return n * (1 + self:V("wanted"))
	end
	return n
end

-- (no talent lowers a price any more)
function TL:RubyDiscount()
	return 0
end

-- (the talents of before that changed these: none any more)
function TL:PackWeekBonus()
	return 0
end

function TL:FreePack()
	return false
end

function TL:UseFreePack()
	return false
end

function TL:FreeReroll()
	return false
end

function TL:UseFreeReroll()
	return false
end

function TL:FreeRumor()
	return false
end

function TL:UseFreeRumor()
	return false
end

function TL:RumorFind(base)
	return base
end

function TL:Twins()
	return 0
end

function TL:WishMax(base)
	return base
end

function TL:ContractMax(base)
	return base
end

function TL:ContractSize(base)
	return base
end

function TL:Network()
end

function TL:GuardBonus()
	return 0
end

-------------------------------------------------------------------------------
-- The boosters (Collection.lua): the Gambler
-------------------------------------------------------------------------------
-- What the talents change in a booster of an album (nil: nothing). ctx: a situation given (the page of the
-- statistics: { first }; nil: as it is now).
function TL:BoosterMods(s, ctx)
	if not s then
		return nil
	end
	ctx = ctx or {}
	local stake, jackpot = self:Has("stake"), self:Has("jackpot")
	if not (stake or jackpot) then
		return nil
	end
	local m = { rar = {}, shiny = 1, holo = 1, raise = {} }
	-- (Opening Stake: the first booster of the day)
	local first = ctx.first
	if first == nil then
		first = (tonumber(self:Day().opened) or 0) == 0
	end
	if first and stake then
		m.raise[CuratorOctoFull.Length(m.raise) + 1] = { "stake", self:V("stake") }
	end
	m.jackpot = self:V("jackpot")
	return m
end

-- The weight of a card in the draw (no talent changes it any more).
function TL:Weight()
	return 1
end

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 17 h 10: « Ha mais c'est nul, moi je veux vraiment UNE vrai carte a gratter ! »)
-- The tickets of the Scratch Card, to scratch with the mouse (UI/Scratch.lua): the prize drawn as its booster is kept,
-- the ticket kept in the save until it is scratched (one left when the game closes comes back at the login). Nine boxes:
-- the prize three times, each other prize twice. The prize paid once, as the ticket is scratched.
-------------------------------------------------------------------------------
TL.TICKET = { 500, 2000, 10000, "zone" }
TL.TICKETS_MAX = 20

function TL:Tickets()
	local t = State()
	if not t then
		return {}
	end
	if type(t.tickets) ~= "table" then
		t.tickets = {}
	end
	return t.tickets
end

-- The prize of a scratch card, drawn as the game draws it.
function TL:ScratchPrize()
	local x = Roll() * 100
	for _, p in ipairs(self.SCRATCH) do
		if x < p[2] then
			return p[1]
		end
		x = x - p[2]
	end
	return self.SCRATCH[CuratorOctoFull.Length(self.SCRATCH)][1]
end

-- A ticket made for its prize: its nine boxes shuffled, its number (the scratch cards found before it).
function TL:NewTicket(prize)
	local known = false
	for _, s in ipairs(self.TICKET) do
		known = known or s == prize
	end
	if not known then
		prize = self.TICKET[1]
	end
	local boxes = {}
	for _, s in ipairs(self.TICKET) do
		for _ = 1, (s == prize) and 3 or 2 do
			boxes[CuratorOctoFull.Length(boxes) + 1] = s
		end
	end
	for i = CuratorOctoFull.Length(boxes), 2, -1 do
		local j = math.min(i, math.floor(Roll() * i) + 1)
		boxes[i], boxes[j] = boxes[j], boxes[i]
	end
	local st = ns.Stats()
	local tk = { p = prize, b = boxes, n = tonumber(st.scratch) or 0, t = Now() }
	local list = self:Tickets()
	list[CuratorOctoFull.Length(list) + 1] = tk
	-- (too many of them waiting: the oldest scratched at once)
	while CuratorOctoFull.Length(list) > self.TICKETS_MAX do
		self:CashTicket(list[1])
	end
	return tk
end

-- A ticket scratched: its prize paid, once, the ticket gone. Its prize (nil: it was paid already).
function TL:CashTicket(tk)
	local list = self:Tickets()
	local at
	for i, x in ipairs(list) do
		if x == tk then
			at = i
			break
		end
	end
	if not at then
		return nil
	end
	CuratorOctoFull.Remove(list, at)
	local prize = tk.p
	if prize == "zone" then
		if ns.Level then
			ns.Level:AddChoice("zone", 1)
		end
		ns.Print(L["Scratch Card: a booster of a zone to choose!"])
	else
		prize = math.max(0, math.floor(tonumber(prize) or 0))
		self:Rubies(prize, "scratch")
		ns.Print(string.format(L["Scratch Card: %s!"], ns.Rubies and ns.Rubies.Text(prize) or tostring(prize)))
	end
	ns.Fire("TALENT_PROC", "scratch", prize)
	return prize
end

-- A booster kept: the boosters of the day counted (Opening Stake); Scratch Card; the Side Bet on it.
function TL:Kept(s, picks)
	if not (picks and ns.db) then
		return
	end
	local d = self:Day()
	d.opened = (tonumber(d.opened) or 0) + 1
	-- (Scratch Card: its prize drawn. 1.15.1, his words of November 19: « Je veux pouvoir tester ca »: the test of his
	-- build, UI/Admin.lua, /curator test grattage: one in every booster, its prize the one he said, else drawn)
	-- (17 h 10, his words: « moi je veux vraiment UNE vrai carte a gratter ! »: the ticket kept, to scratch after the cards
	-- of the booster, UI/Scratch.lua; its prize paid once it is scratched)
	local test = self.testScratch
	if test or (self:Has("scratch") and Roll() < self:V("scratch")) then
		local prize = test ~= true and test or self:ScratchPrize()
		local st = ns.Stats()
		st.scratch = (tonumber(st.scratch) or 0) + 1
		local tk = self:NewTicket(prize)
		self:Later(function()
			local SU = ns.ScratchUI
			if not (SU and SU.Open and SU:Open()) then
				TL:CashTicket(tk)
			end
		end)
	end
	-- (Side Bet: a booster of a zone, not of an event nor of a dungeon; its stake paid now, its win told after its cards)
	if s and not s.event and not s.dungeon and self:Armed("sidebet") then
		local t = State()
		t.armed.sidebet = nil
		ns.Fire("TALENT_ARMED", "sidebet", false)
		local paid = ns.Rubies and ns.Rubies:Spend(self.SIDE_STAKE, "sidebet")
		if not paid then
			-- (1.15.3, the tickets of players: the bet gone without a word) not enough rubies any more as it opened: said
			self:Later(function()
				ns.Print(string.format(L["Side Bet: not enough rubies as the booster opened (%s), the bet is taken back."],
					ns.Rubies and ns.Rubies.Text(TL.SIDE_STAKE) or tostring(TL.SIDE_STAKE)))
			end)
		end
		if paid then
			-- (1.15.3: told under the pack as it opens, its result after its cards, UI/Booster.lua: B:GambleNote)
			picks.sidebet = true
			local best = 1
			for _, p in ipairs(picks) do
				best = math.max(best, p.card and p.card.rarity or 1)
			end
			local won = best >= 4
			self:Later(function()
				if won then
					TL:Rubies(TL.SIDE_WIN, "sidebet")
					ns.Print(string.format(L["Side Bet won: an epic card or better, %s!"], ns.Rubies.Text(TL.SIDE_WIN)))
				else
					ns.Print(L["Side Bet lost: no epic card in this booster."])
				end
				ns.Fire("TALENT_PROC", "sidebet", won)
			end)
		end
	end
end

-- The experience of a card of a booster (no talent changes it any more).
function TL:CardXP(xp)
	return xp
end

-------------------------------------------------------------------------------
-- The trades, the contracts, the bosses, the reseller, the expertise
-------------------------------------------------------------------------------
-- A player I traded with.
function TL:Partner(name)
	local st = ns.db and ns.db.stats
	return name ~= nil and type(st) == "table" and type(st.partners) == "table" and st.partners[name] == true
end

-- A player of my guild.
function TL:Guildmate(name)
	local T = ns.Trade
	if T and T.roster and T.roster[name] ~= nil then
		return true
	end
	return ns.db and ns.db.guild and ns.db.guild[name] ~= nil or false
end

-- (the talents of the trades and the contracts, the Smuggler's: gone)
function TL:TradeConfirmed()
end

function TL:Signed()
end

-- A boss of a dungeon or a raid defeated (final: the last boss of the place): Contract of the Week.
function TL:BossDone(s, card, final)
	if not (s and ns.Rewards) then
		return
	end
	if self:Ready("contractw") and ((final and not s.raid) or s.raid) then
		self:Use("contractw")
		ns.Rewards:Give(s, 1, "contractw", false)
		ns.Fire("TALENT_PROC", "contractw", s)
	end
end

function TL:Explored()
end

function TL:InstinctLeft()
	return 0
end

function TL:StartInstinct()
	return false
end

-- What a copy of a card is worth (the value of the trades).
function TL:CopyValue(card, finish)
	local T = ns.Trade
	local v = (T and T.VALUE and T.VALUE[card.rarity]) or 1
	local x = T and T.FINISH_X and T.FINISH_X[finish or ""] or nil
	return v * (x or 1)
end

-- (the reseller and the expert as they are: no talent changes them any more)
function TL:ResellBonus()
	return 0
end

function TL:ResellOffer()
	return 1
end

function TL:ResellPrice()
	return 1
end

function TL:GradeLuck()
	return 0
end

function TL:GradeDraws()
	return 0
end

function TL:GradeAfter(g)
	return g
end

function TL:Renamed()
end

function TL:FenceLine()
	return false
end

function TL:Sniff()
	return false
end

function TL:Visitor()
end

function TL:Weekly()
end

-------------------------------------------------------------------------------
-- The gathering and the professions (Quests.lua, Rewards.lua): the Explorator
-------------------------------------------------------------------------------
-- Something gathered (Quests.lua): Learned Foraging, Finds, Rich Veins; Bountiful Harvest, twice now and then; Gold
-- Rush, three times as many points. what: "node" or "fish"; kind: "herb", "ore", "skin", "fish".
function TL:Gathered(what, kind)
	if not ns.Rewards then
		return
	end
	local k = (self:Has("bountiful") and Roll() < self:V("bountiful")) and 2 or 1
	local R = ns.Rewards
	local s = R:WorldSeries()
	if self:Has("forage") and s then
		R:Add(s, self:Rushed(self:V("forage") * k), "gather")
	end
	-- (a reroll: a quarter of the chance, its card in its chest)
	local RR = ns.Reroll
	local reroll = RR ~= nil and RR:IsReroll()
	if self:Has("finds") and s then
		local chance = self:V("finds") * k
		if reroll then
			chance = RR:Points(chance)
		end
		if Roll() < chance then
			local out = {}
			for _, card in ipairs(s.list or {}) do
				if card.rarity <= 2 and Missing(card) then
					out[CuratorOctoFull.Length(out) + 1] = card
				end
			end
			if CuratorOctoFull.Length(out) > 0 then
				local card = out[math.random(CuratorOctoFull.Length(out))]
				if ns.Guard and not ns.Guard:Allow(s, card) then
					return
				end
				if reroll then
					RR:StashCard(card, nil, nil, "e")
					ns.Fire("TALENT_CARD", "finds", card, true)
				elseif ns.Collection:Grant(card, nil, "e") ~= nil then
					ns.Fire("TALENT_CARD", "finds", card)
				end
			end
		end
	end
	if self:Has("veins") and Roll() < self:V("veins") * k then
		self:PlayRubies(250, "veins")
	end
end

ns.On("GATHERED", function(what, kind)
	TL:Gathered(what, kind)
end)

-- (1.15.1) Profession points gained (Rewards.lua: R:ScanSkills, one profession, from before to after): Apprentice;
-- Master Craftsman, its steps reached; Gold Rush, three times as many points.
function TL:Profession(before, after)
	before, after = math.floor(tonumber(before) or 0), math.floor(tonumber(after) or 0)
	if after <= before or not ns.Rewards then
		return
	end
	local pts = 0
	if self:Has("apprentice") then
		pts = pts + (after - before) * self:V("apprentice")
	end
	if self:Has("mastercraft") then
		for _, step in ipairs(self.MASTER_STEPS) do
			if before < step and after >= step then
				pts = pts + self:V("mastercraft")
			end
		end
	end
	if pts > 0 then
		self:WorldPoints(self:Rushed(pts), "profession")
	end
end

ns.On("PROFESSION_RANK", function(_, before, after)
	TL:Profession(before, after)
end)

-- (1.15.1) Items made (the line of the loot of the game: "You create: %s.", "You create: %sx%d."): Craftsman, 50 a day
-- at most; Gold Rush.
function TL:Crafted(n)
	if not (self:Has("craftsman") and ns.Rewards and ns.db) then
		return false
	end
	n = math.max(1, math.floor(tonumber(n) or 1))
	local d = self:Day()
	local done = tonumber(d.craft) or 0
	local k = math.min(n, self.CRAFTS_A_DAY - done)
	if k <= 0 then
		return false
	end
	d.craft = done + k
	self:WorldPoints(self:Rushed(self:V("craftsman") * k), "craft")
	return true
end

-- (the lines of the game that say items are made, in the language of the client: several at once first, their number
-- in them)
local created
local function CreatedPatterns()
	if created and CuratorOctoFull.Length(created) > 0 then
		return created
	end
	created = {}
	for _, g in ipairs({ "LOOT_ITEM_CREATED_SELF_MULTIPLE", "LOOT_ITEM_CREATED_SELF" }) do
		local v = rawget(_G, g)
		if type(v) == "string" and v ~= "" then
			local p = string.gsub(string.gsub(string.gsub(v, "([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"), "%%s", "(.+)"), "%%d", "(%%d+)")
			created[CuratorOctoFull.Length(created) + 1] = { p = "^" .. p .. "$", multi = g == "LOOT_ITEM_CREATED_SELF_MULTIPLE" }
		end
	end
	return created
end
TL.CreatedPatterns = CreatedPatterns

function TL:OnLoot(text)
	if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then
		return false
	end
	for _, c in ipairs(CreatedPatterns()) do
		local a, _, _, n = string.find(text, c.p)
		if a then
			return self:Crafted(c.multi and tonumber(n) or 1)
		end
	end
	return false
end

-------------------------------------------------------------------------------
-- The battlegrounds and the honorable kills (Pvp.lua, Quests.lua): the Bounty Hunter
-------------------------------------------------------------------------------
-- An honorable kill (Pvp.lua: PVP_KILL, t: { n = his name, ... }): Hot Blood, 50 a day; Spoils of War, a booster every 50
-- of the week; Price on its Head, the enemy player marked.
function TL:OnHonorKill(t)
	if not (ns.db and type(t) == "table") then
		return
	end
	if self:Has("hotblood") and ns.Rewards then
		local d = self:Day()
		local n = tonumber(d.hk) or 0
		if n < self.HK_A_DAY then
			d.hk = n + 1
			self:WorldPoints(self:V("hotblood"), "hotblood")
		end
	end
	if self:Has("spoils") then
		local w = self:Week()
		w.hk = (tonumber(w.hk) or 0) + 1
		local got = tonumber(w.spoils) or 0
		if CuratorOctoFull.Mod(w.hk , self.SPOILS_EVERY) == 0 and got < self:Rank("spoils") and ns.Level then
			w.spoils = got + 1
			ns.Level:AddChoice("zone", 1)
			ns.Print(string.format(L["Spoils of War: %d honorable kills this week, a booster of a zone to choose."], w.hk))
			ns.Fire("TALENT_PROC", "spoils")
		end
	end
	local st = State()
	local m = st and st.mark
	if type(m) == "table" and m.p and (tonumber(m.u) or 0) > Now() and Bare(t.n) == m.p then
		st.mark = nil
		ns.Fire("TALENT_RUNNING", "mark", false)
		if m.legend then
			if ns.Level then
				ns.Level:AddChoice("dungeon", 1)
			end
			self:Summit("legendhead")
			ns.Print(string.format(L["Legendary Head: %s defeated, a booster of a dungeon to choose."], m.p))
			ns.Fire("TALENT_PROC", "legendhead")
		else
			self:PlayRubies(self.MARK_PLAYER_RUBIES, "mark")
			ns.Print(string.format(L["Price on its Head: %s defeated, %s."], m.p, ns.Rubies and ns.Rubies.Text(self.MARK_PLAYER_RUBIES) or tostring(self.MARK_PLAYER_RUBIES)))
			ns.Fire("TALENT_PROC", "mark")
		end
	end
end

ns.On("PVP_KILL", function(t)
	TL:OnHonorKill(t)
end)

-- A battleground finished (Quests.lua: BG_DONE; part: the player took part in it, nil when the score does not say):
-- Honor Bounty, Gladiator.
function TL:OnBattleground(won, part)
	if part == false or not ns.db then
		return
	end
	if self:Has("honor") then
		self:PlayRubies(self:V("honor") * (won and 2 or 1), "honor")
	end
	if self:Has("gladiator") then
		self:WorldPoints(self:V("gladiator") * (won and 3 or 1), "gladiator")
	end
end

ns.On("BG_DONE", function(_, won, part)
	TL:OnBattleground(won and true or false, part)
end)

-------------------------------------------------------------------------------
-- Wiring
-------------------------------------------------------------------------------
ns.On("LOADED", function()
	local t = ns.db and ns.db.talents
	if type(t) ~= "table" then
		return
	end
	-- (1.15.1: the trees of before given back, every point free, said at the login; a collection that never placed one
	-- only takes the mark of the new trees)
	if t.v ~= TL.VERSION then
		local had = t.spec ~= nil
		for _, r in pairs(type(t.ranks) == "table" and t.ranks or {}) do
			if (tonumber(r) or 0) > 0 then
				had = true
			end
		end
		t.ranks, t.spec, t.chosen = {}, nil, nil
		t.armed, t.mark, t.survey, t.expedition, t.bm, t.rush = nil, nil, nil, nil, nil, nil
		t.cd, t.lostRow = {}, nil
		t.v = TL.VERSION
		TL.pending = nil
		if had then
			TL.reworked = true
		end
		return
	end
	-- (18 h 33: a talent kept for a later version, Diamond Hunter with the diamonds: its points free, the others kept)
	if type(t.ranks) == "table" then
		for id in pairs(t.ranks) do
			if not TL.BY[id] then
				t.ranks[id] = nil
			end
		end
	end
	if type(t.ranks) == "table" and next(t.ranks) and not TL:Valid(t.ranks, TL:Points()) then
		TL.refunded = TL:Spent(t.ranks)
		t.ranks = {}
	end
end)

-- A placement given back at login: said once, the points to place again (free).
ns.On("LOGIN", function()
	if not ns.Delay then
		return
	end
	if TL.reworked then
		TL.reworked = nil
		ns.Delay(8, function()
			ns.Print(string.format(L["The talents are new: three trees used at the same time, as in the game. Your %d points are free again: place them as you like (/curator talents)."], TL:Points()))
		end, TL)
		return
	end
	local n = TL.refunded
	if not n or n <= 0 then
		return
	end
	TL.refunded = nil
	ns.Delay(8, function()
		ns.Print(string.format(L["Your talents were given back: %d points to place again as you like, free of charge (/curator talents)."], TL:Points()))
	end, TL)
end)

-- A zone entered.
ns.On("PLACE_CHANGED", function(s)
	TL:Entered(s)
end)

-- The talents that run, told again at the login.
ns.On("LOGIN", function()
	for _, id in ipairs({ "survey", "rush", "mark" }) do
		local left = (id == "survey" and TL:SurveyLeft()) or (id == "rush" and TL:RushLeft()) or TL:MarkLeft()
		if left > 0 then
			TL:Ends(id, left)
		end
	end
end)

-------------------------------------------------------------------------------
-- What the other modules tell (their events): the talents that follow them
-------------------------------------------------------------------------------
-- A new card in an album (Collection.lua: its first copy): Atlas (the albums of the zones).
function TL:NewCard(card)
	local s = card and card.series
	-- (the parts reached are kept whatever the tree: a part reached before the talent pays nothing)
	if not (s and ns.db) or s.dungeon or s.event or s.limited or not s.list or CuratorOctoFull.Length(s.list) == 0 then
		return
	end
	local share = Share(s)
	local t = State()
	t.atlas = type(t.atlas) == "table" and t.atlas or {}
	local got = tonumber(t.atlas[s.key]) or 0
	for i, part in ipairs(self.ATLAS) do
		if share >= part - 1e-9 and got < i then
			got = i
			if self:Has("atlas") then
				local r = self:Rank("atlas")
				if self:Rubies((part >= 1 and 1200 or 400) * r, "atlas") > 0 then
					ns.Fire("TALENT_PROC", "atlas", s, part)
				end
			end
		end
	end
	t.atlas[s.key] = got
end

-- A visa of the passport (Inns.lua): Stamped Passport.
ns.On("INN_VISA", function()
	if TL:Has("passport") then
		local r = TL:Rank("passport")
		TL:Rubies(250 * r, "passport")
		TL:XP(150 * r)
	end
end)

-- A boss of a dungeon or a raid defeated, where it counts (Rewards.lua: not too low): Trophy Room.
ns.On("BOSS_DEFEATED", function(s)
	local R = ns.Rewards
	if TL:Has("trophies") and s and not (R and R.TooLow and R:TooLow(s)) then
		TL:PlayRubies(TL:V("trophies"), "trophies")
	end
end)

-- (the lines of the loot of the game: an item made, Craftsman)
local loot = CreateFrame and CreateFrame("Frame")
if loot then
	pcall(loot.RegisterEvent, loot, "CHAT_MSG_LOOT")
	CuratorOctoFull.SetScript(loot, "OnEvent", function(_, _, text)
		TL:OnLoot(text)
	end)
end

-- (the first hour of play of the day: counted while the game runs, Morning Dew)
local tick = CreateFrame and CreateFrame("Frame")
if tick then
	local acc = 0
	CuratorOctoFull.SetScript(tick, "OnUpdate", function(_, elapsed)
		acc = acc + (elapsed or 0)
		if acc < 30 then
			return
		end
		local add = acc
		acc = 0
		if ns.db and TL:Has("dew") then
			local d = TL:Day()
			d.play = math.min(TL.DEW_TIME + 60, (tonumber(d.play) or 0) + add)
		end
	end)
end
