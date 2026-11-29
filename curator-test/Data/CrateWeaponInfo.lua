-- (1.16.0, his word of November 18: « je pense que le tooltip est génant, et il faut mettre peut etre un bouton ou genre on
-- peut voir les info de cet armes (Comment le drop, combien ça se vend au pnj, ou il se trouve etc etc) ») Where each weapon
-- of the Weapon Case Classic comes from in the world, for its sheet (UI/WeaponSheet.lua): the loot of the world database of
-- the game (CMaNGOS classic-db: its creatures, its chances, its chests, its merchants, its quests, its crafts) and the
-- places of WoW Forever (QuestieDB, Forever: where its creatures and its merchants stand, its quests). The names of the
-- creatures come from the albums (Data/*.lua) in the language of the game; those of no album here (NAMES), with the titles
-- of the quests (QUESTS) and the places of no album (PLACES, when the game cannot say them: C_Map.GetAreaInfo).
--   start: a weapon of a new character; drops: { { creature, chance in 100, place }, ... }; world: { from, to, 4 for an epic }
--   the levels of the creatures of the world that drop it, zones: where most of them live (chests, boxes: in the treasure chests, in the lockboxes too); dungeon: the place
--   whose creatures and bosses drop it; quest: { quest, place or class, side, its level }; craft: { skill, rank, the creature of its
--   plans, its place }; sold: { { merchant, place }, ... } (more than two: their places alone); pvp: { rank, merchant,
--   place, side }; none: no source known on WoW Forever. ilvl, req, sell: as the game has them (the game's own first, when
--   it knows the item).
local _, ns = "Curator", CuratorOctoFull
local A = ns.Crates and ns.Crates.arms1
if not A then
	return
end

A.info = {
	-- industrial
	[25] = { start = true, ilvl = 2, req = 1, sell = 7 },
	[35] = { start = true, ilvl = 2, req = 1, sell = 9 },
	[36] = { start = true, ilvl = 2, req = 1, sell = 7 },
	[37] = { start = true, ilvl = 2, req = 1, sell = 7 },
	[768] = { world = { 6, 11 }, zones = { 14, 141, 85 }, chests = true, ilvl = 9, req = 4, sell = 113 },
	[778] = { drops = { { 476, 6, 12 } }, ilvl = 7, req = 2, sell = 55 },
	[781] = { drops = { { 478, 7.9, 12 }, { 97, 7.8, 12 } }, ilvl = 9, req = 4, sell = 110 },
	[1195] = { drops = { { 475, 7.9, 12 } }, ilvl = 6, req = 3, sell = 47 },
	[1438] = { world = { 6, 11 }, zones = { 14, 141, 85 }, chests = true, ilvl = 9, req = 4, sell = 70 },
	[2092] = { start = true, ilvl = 2, req = 1, sell = 7 },
	[2491] = { sold = { { 5102, 1537 }, { 3177, 1 }, { 4231, 1657 }, { 3314, 1637 }, { 10369, 14 }, { 2997, 1638 }, { 4556, 1497 } },
		drops = { { 2265, 2, 267 } }, ilvl = 8, req = 3, sell = 96 },
	[2504] = { start = true, sold = { { 1297, 1519 }, { 1459, 11 }, { 14301, 16 }, { 12029, 493 } }, ilvl = 2, req = 1, sell = 5 },
	[2508] = { start = true, sold = { { 5510, 1519 } }, ilvl = 2, req = 1, sell = 5 },
	[5211] = { sold = { { 1312, 1519 }, { 5133, 1537 }, { 5754, 1497 }, { 5816, 1637 } }, ilvl = 25, req = 20, sell = 1166 },
	-- rare
	[727] = { world = { 7, 11 }, zones = { 14, 85, 141 }, chests = true, ilvl = 10, req = 5, sell = 244 },
	[753] = { drops = { { 1036, 1, 11 } }, ilvl = 28, req = 23, sell = 3842 },
	[789] = { world = { 18, 24 }, zones = { 331, 17, 406 }, chests = true, boxes = true, ilvl = 22, req = 17, sell = 1969 },
	[863] = { world = { 34, 39 }, zones = { 405, 33, 45 }, chests = true, boxes = true, ilvl = 37, req = 32, sell = 8964 },
	[866] = { world = { 38, 44 }, zones = { 33, 405, 3 }, chests = true, boxes = true, ilvl = 42, req = 37, sell = 16640 },
	[886] = { drops = { { 210, 0.8, 10 } }, ilvl = 26, req = 21, sell = 2949 },
	[899] = { drops = { { 217, 0.8, 10 } }, ilvl = 19, req = 14, sell = 1248 },
	[911] = { drops = { { 889, 1.5, 10 } }, ilvl = 25, req = 20, sell = 3324 },
	[1220] = { drops = { { 580, 1.4, 44 } }, ilvl = 20, req = 15, sell = 1807 },
	[1276] = { quest = { 19, 44, "A", 25 }, ilvl = 27, req = 0, sell = 2220 },
	[1387] = { drops = { { 572, 25, 40 } }, ilvl = 19, req = 14, sell = 1578 },
	[1608] = { world = { 43, 48 }, zones = { 357, 440, 47 }, chests = true, boxes = true, ilvl = 47, req = 42, sell = 18940 },
	[3036] = { world = { 12, 17 }, zones = { 17, 130, 40 }, chests = true, ilvl = 15, req = 10, sell = 515 },
	[3078] = { drops = { { 4831, 20, 719 } }, ilvl = 26, req = 21, sell = 2314 },
	[3430] = { world = { 40, 46 }, zones = { 33, 357, 440 }, chests = true, boxes = true, ilvl = 44, req = 39, sell = 11026 },
	[4303] = { drops = { { 1911, 25, 85 } }, ilvl = 12, req = 7, sell = 398 },
	[4474] = { drops = { { 507, 75, 10 } }, ilvl = 32, req = 27, sell = 4207 },
	[5248] = { quest = { 705, 3, nil, 37 }, ilvl = 37, req = 0, sell = 6849 },
	[19118] = { quest = { 7850, 47, "H", 50 }, ilvl = 50, req = 0, sell = 17344 },
	-- restricted
	[754] = { world = { 43, 50 }, zones = { 357, 440, 47 }, chests = true, ilvl = 47, req = 42, sell = 23556 },
	[937] = { world = { 35, 41 }, zones = { 33, 405, 45 }, chests = true, boxes = true, ilvl = 38, req = 33, sell = 14577 },
	[1318] = { dungeon = 209, ilvl = 23, req = 18, sell = 3066 },
	[1721] = { world = { 51, 58 }, zones = { 139, 28, 361 }, chests = true, boxes = true, ilvl = 54, req = 49, sell = 35815 },
	[2040] = { dungeon = 1176, ilvl = 48, req = 43, sell = 15296 },
	[6469] = { drops = { { 3673, 25, 718 } }, ilvl = 24, req = 19, sell = 2240 },
	[6831] = { quest = { 1053, 796, "A", 40 }, ilvl = 44, req = 0, sell = 17522 },
	[7513] = { quest = { 1952, "MAGE", nil, 40 }, ilvl = 40, req = 0, sell = 9805 },
	[9456] = { drops = { { 6228, 33, 721 } }, ilvl = 35, req = 30, sell = 6652 },
	[12790] = { craft = { "Blacksmithing", 300, 10899, 1583 }, ilvl = 63, req = 58, sell = 74619 },
	[18372] = { drops = { { 11496, 20, 2557 } }, ilvl = 62, req = 57, sell = 56716 },
	[22208] = { drops = { { 9938, 20, 1585 } }, ilvl = 58, req = 53, sell = 57079 },
	[227935] = { none = true },
	-- classified
	[647] = { world = { 53, 60, 4 }, zones = { 139, 618, 28 }, ilvl = 57, req = 52, sell = 70024 },
	[871] = { world = { 44, 51, 4 }, zones = { 440, 357, 47 }, ilvl = 47, req = 42, sell = 29627 },
	[873] = { world = { 39, 43, 4 }, zones = { 33, 405, 357 }, ilvl = 40, req = 35, sell = 21770 },
	[1168] = { world = { 55, 62, 4 }, zones = { 139, 618, 1377 }, ilvl = 59, req = 54, sell = 42296 },
	[1982] = { world = { 41, 47, 4 }, zones = { 357, 33, 440 }, ilvl = 44, req = 39, sell = 29513 },
	[2163] = { world = { 49, 56, 4 }, zones = { 16, 361, 28 }, boxes = true, ilvl = 53, req = 48, sell = 46710 },
	[2824] = { world = { 49, 56, 4 }, zones = { 16, 361, 28 }, ilvl = 53, req = 48, sell = 32032 },
	[236288] = { none = true },
	-- covert
	[18876] = { pvp = { 14, 12784, 2918, "A" }, ilvl = 78, req = 60, sell = 60118 },
	[18877] = { pvp = { 14, 14581, 2917, "H" }, ilvl = 78, req = 60, sell = 60339 },
}

-- the merchants of no album (QuestieDB, Forever: lookupNpcs)
A.infoNames = {
	[12784] = { enUS = "Lieutenant Jackspring", frFR = "Lieutenant Jackspring", deDE = "Lieutenant Jackspring", esES = "Teniente Jackspring",
		ptBR = "Tenente Pinomola", ruRU = "Лейтенант Штекерз", koKR = "부관 잭스프링", zhCN = "加克斯宾中尉", zhTW = "加克斯賓中尉" },
	[14581] = { enUS = "Sergeant Thunderhorn", frFR = "Sergent Thunderhorn", deDE = "Sergeant Thunderhorn", esES = "Sargento Tronacuerno",
		ptBR = "Sargento Chifre Troante", ruRU = "Сержант Громовой Рог", koKR = "하사관 썬더혼", zhCN = "军士霍斯·雷角", zhTW = "雷角中士" },
	[12029] = { enUS = "Narianna", frFR = "Narianna", deDE = "Narianna", esES = "Narianna", ptBR = "Narianna", ruRU = "Нарианна",
		koKR = "나리안나", zhCN = "娜利安", zhTW = "娜利安" },
}

-- the titles of its quests (QuestieDB, Forever: lookupQuests)
A.infoQuests = {
	[19] = { enUS = "Tharil'zun", frFR = "Tharil'zun", deDE = "Tharil'zun", esES = "Tharil'zun", ptBR = "Tharil'zun", ruRU = "Тарил'зун",
		koKR = "타릴준", zhCN = "萨瑞尔祖恩", zhTW = "薩瑞爾祖恩" },
	[705] = { enUS = "Pearl Diving", frFR = "Pêche aux perles", deDE = "Perlentauchen", esES = "La pesca de perlas", ptBR = "Pescando pérolas",
		ruRU = "В поисках жемчуга", koKR = "진주잡이", zhCN = "潜水采珍珠", zhTW = "潛水采珍珠" },
	[7850] = { enUS = "Dark Vessels", frFR = "Les calices ténébreux", deDE = "Dunkle Gefäße", esES = "Vasijas oscuras", ptBR = "Recipientes negros",
		ruRU = "Темные сосуды", koKR = "어둠의 용기", zhCN = "黑暗之瓶", zhTW = "黑暗之瓶" },
	[1053] = { enUS = "In the Name of the Light", frFR = "Au nom de la Lumière", deDE = "Im Namen des Lichts", esES = "En el nombre de la Luz",
		ptBR = "Em nome da Luz", ruRU = "Во имя Света!", koKR = "빛의 이름으로!", zhCN = "以圣光之名", zhTW = "以聖光之名" },
	[1952] = { enUS = "Mage's Wand", frFR = "La baguette du mage", deDE = "Der Zauberstab des Magiers", esES = "Varitas de mago",
		ptBR = "Varinha do Mago", ruRU = "Магический жезл", koKR = "마법사의 마법봉", zhCN = "法师的魔杖", zhTW = "法師的魔杖" },
}

-- the places of no album, when the game cannot name them (its cities, the halls of the ranks of honor, Moonglade)
A.infoPlaces = {
	[1519] = { enUS = "Stormwind City", frFR = "Hurlevent", deDE = "Sturmwind", esES = "Ventormenta", ptBR = "Ventobravo", ruRU = "Штормград",
		koKR = "스톰윈드", zhCN = "暴风城", zhTW = "暴風城" },
	[1537] = { enUS = "Ironforge", frFR = "Forgefer", deDE = "Eisenschmiede", esES = "Forjaz", ptBR = "Altaforja", ruRU = "Стальгорн",
		koKR = "아이언포지", zhCN = "铁炉堡", zhTW = "鐵爐堡" },
	[1497] = { enUS = "Undercity", frFR = "Fossoyeuse", deDE = "Unterstadt", esES = "Entrañas", ptBR = "Cidade Baixa", ruRU = "Подгород",
		koKR = "언더시티", zhCN = "幽暗城", zhTW = "幽暗城" },
	[1637] = { enUS = "Orgrimmar", frFR = "Orgrimmar", deDE = "Orgrimmar", esES = "Orgrimmar", ptBR = "Orgrimmar", ruRU = "Оргриммар",
		koKR = "오그리마", zhCN = "奥格瑞玛", zhTW = "奧格瑪" },
	[1638] = { enUS = "Thunder Bluff", frFR = "Les Pitons-du-Tonnerre", deDE = "Donnerfels", esES = "Cima del Trueno", ptBR = "Penhasco do Trovão",
		ruRU = "Громовой Утес", koKR = "썬더 블러프", zhCN = "雷霆崖", zhTW = "雷霆崖" },
	[1657] = { enUS = "Darnassus", frFR = "Darnassus", deDE = "Darnassus", esES = "Darnassus", ptBR = "Darnassus", ruRU = "Дарнас",
		koKR = "다르나서스", zhCN = "达纳苏斯", zhTW = "達納蘇斯" },
	[493] = { enUS = "Moonglade", frFR = "Reflet-de-Lune", deDE = "Mondlichtung", esES = "Claro de la Luna", ptBR = "Clareira da Lua",
		ruRU = "Лунная поляна", koKR = "달의 숲", zhCN = "月光林地", zhTW = "月光林地" },
	[2918] = { enUS = "Champions' Hall", frFR = "Hall des Champions", deDE = "Halle der Champions", esES = "Sala de los Campeones",
		ptBR = "Salão dos Campeões", ruRU = "Чертог Защитников", koKR = "용사의 전당", zhCN = "勇士大厅", zhTW = "勇士大廳" },
	[2917] = { enUS = "Hall of Legends", frFR = "Hall des Légendes", deDE = "Halle der Legenden", esES = "Sala de las Leyendas",
		ptBR = "Salão das Lendas", ruRU = "Зал Легенд", koKR = "전설의 전당", zhCN = "传说大厅", zhTW = "傳說大廳" },
}
