local _, ns = "Curator", CuratorOctoFull

-- (1.13.0) The enchanters who restore the copies of the cards (Restore.lua), from QuestieDB (Forever): the trainers of
-- enchanting (the World Enchanting Trainer, 5038, left out). [npc] = its faction (A, H, AH). An enchanter missing here
-- is known by his title, in the language of the game (the titles of the trainers of enchanting, from the same base,
-- and those of the game itself).
ns.ENCHANTERS = {
	[1317] = "A", -- Lucan Cordell (Expert Enchanter)
	[3011] = "H", -- Teg Dawnstrider (Expert Enchanter)
	[3345] = "H", -- Godan (Expert Enchanter)
	[3606] = "A", -- Alanna Raveneye (Journeyman Enchanter)
	[4213] = "A", -- Taladan (Expert Enchanter)
	[4616] = "H", -- Lavinia Crowe (Expert Enchanter)
	[5157] = "A", -- Gimble Thistlefuzz (Expert Enchanter)
	[5695] = "H", -- Vance Undergloom (Journeyman Enchanter)
	[7949] = "A", -- Xylinnia Starshine (Expert Enchanter)
	[11065] = "A", -- Thonys Pillarstone (Journeyman Enchanter)
	[11066] = "H", -- Jhag (Journeyman Enchanter)
	[11067] = "H", -- Malcomb Wynn (Journeyman Enchanter)
	[11068] = "A", -- Betty Quin (Journeyman Enchanter)
	[11070] = "A", -- Lalina Summermoon (Journeyman Enchanter)
	[11071] = "H", -- Mot Dawnstrider (Journeyman Enchanter)
	[11072] = "A", -- Kitta Firewind (Artisan Enchanter)
	[11073] = "AH", -- Annora (Master Enchanter)
	[11074] = "H", -- Hgarth (Artisan Enchanter)
}

ns.ENCHANTER_TITLES = {
	enUS = { "Apprentice Enchanter", "Journeyman Enchanter", "Expert Enchanter", "Artisan Enchanter", "Master Enchanter", "Enchanting Trainer",
		"Enchanter", "Enchantress" },
	frFR = { "Enchanteur - Apprenti", "Enchanteur - Compagnon", "Enchanteur - compagnon", "Enchanteur - Expert", "Enchanteur - Artisan",
		"Enchanteur - Maître", "Maître des enchanteurs", "Maître enchanteur", "Enchanteur", "Enchanteresse", "Enchanteuse", "Entraîneur d'enchantement" },
	deDE = { "Verzauberkunstlehrling", "Verzauberkunstgeselle", "Verzauberkunstgesellin", "Verzauberkunstexperte", "Verzauberkunstexpertin",
		"Verzauberkunstfachmann", "Verzauberkunstfachfrau", "Verzauberkunstmeister", "Verzauberkunstmeisterin", "Verzauberkunstlehrer",
		"Verzauberkunstlehrerin", "Verzauberer", "Verzauberin" },
	esES = { "Aprendiz encantador", "Oficial encantador", "Oficial encantadora", "Experto encantador", "Experta encantadora", "Artesano encantador",
		"Artesana encantadora", "Maestro encantador", "Maestra encantadora", "Instructor de encantamiento", "Instructora de encantamiento", "Encantador",
		"Encantadora" },
	esMX = { "Aprendiz encantador", "Oficial encantador", "Oficial encantadora", "Experto encantador", "Experta encantadora", "Artesano encantador",
		"Artesana encantadora", "Maestro encantador", "Maestra encantadora", "Instructor de encantamiento", "Instructora de encantamiento", "Encantador",
		"Encantadora" },
	ptBR = { "Encantador Aprendiz", "Encantador Profissional", "Encantadora Profissional", "Encantador Perito", "Encantadora Perita",
		"Encantador Artífice", "Encantadora Artífice", "Mestre Encantador", "Mestre Encantadora", "Instrutor de Encantamento",
		"Instrutora de Encantamento", "Encantador", "Encantadora" },
	ruRU = { "Ученик зачаровывателя", "Подмастерье зачаровывателя", "Зачаровыватель-эксперт", "Зачаровыватель-искусник", "Мастер-зачаровыватель",
		"Наставник зачаровывателей", "Зачаровыватель", "Зачаровывательница" },
	koKR = { "견습 마법부여사", "수습 마법부여사", "숙련 마법부여사", "전문 마법부여사", "마법부여의 대가", "마법부여 전문기술 강사", "마법부여사" },
	zhCN = { "初级附魔师", "中级附魔师", "高级附魔师", "专家级附魔师", "大师级附魔师", "附魔训练师", "附魔师" },
	zhTW = { "見習附魔師", "附魔訓練師", "附魔師", "專家級附魔師", "大師級附魔師" },
}

-- (1.15.1, his word of November 17: the enchanters by their rank, as the game names them, Restore.lua: R.RANKS) 1 a
-- journeyman (an apprentice too, and one whose title says no rank), 2 an expert, 3 an artisan, 4 a master.
ns.ENCHANTER_RANKS = {
	[1317] = 2, [3011] = 2, [3345] = 2, [3606] = 1, [4213] = 2, [4616] = 2, [5157] = 2, [5695] = 1, [7949] = 2,
	[11065] = 1, [11066] = 1, [11067] = 1, [11068] = 1, [11070] = 1, [11071] = 1, [11072] = 3, [11073] = 4, [11074] = 3,
}
-- (the same by his title, for an enchanter not in the list: the titles of a rank in each language; « Maître des
-- enchanteurs », in French, is the trainer of the game, of no rank)
ns.ENCHANTER_TITLE_RANKS = {
	["Apprentice Enchanter"] = 1, ["Journeyman Enchanter"] = 1, ["Expert Enchanter"] = 2, ["Artisan Enchanter"] = 3, ["Master Enchanter"] = 4,
	["Enchanteur - Apprenti"] = 1, ["Enchanteur - Compagnon"] = 1, ["Enchanteur - compagnon"] = 1, ["Enchanteur - Expert"] = 2,
	["Enchanteur - Artisan"] = 3, ["Enchanteur - Maître"] = 4, ["Maître enchanteur"] = 4,
	["Verzauberkunstlehrling"] = 1, ["Verzauberkunstgeselle"] = 1, ["Verzauberkunstgesellin"] = 1, ["Verzauberkunstexperte"] = 2,
	["Verzauberkunstexpertin"] = 2, ["Verzauberkunstfachmann"] = 3, ["Verzauberkunstfachfrau"] = 3, ["Verzauberkunstmeister"] = 4,
	["Verzauberkunstmeisterin"] = 4,
	["Aprendiz encantador"] = 1, ["Oficial encantador"] = 1, ["Oficial encantadora"] = 1, ["Experto encantador"] = 2, ["Experta encantadora"] = 2,
	["Artesano encantador"] = 3, ["Artesana encantadora"] = 3, ["Maestro encantador"] = 4, ["Maestra encantadora"] = 4,
	["Encantador Aprendiz"] = 1, ["Encantador Profissional"] = 1, ["Encantadora Profissional"] = 1, ["Encantador Perito"] = 2,
	["Encantadora Perita"] = 2, ["Encantador Artífice"] = 3, ["Encantadora Artífice"] = 3, ["Mestre Encantador"] = 4, ["Mestre Encantadora"] = 4,
	["Ученик зачаровывателя"] = 1, ["Подмастерье зачаровывателя"] = 1, ["Зачаровыватель-эксперт"] = 2, ["Зачаровыватель-искусник"] = 3,
	["Мастер-зачаровыватель"] = 4,
	["견습 마법부여사"] = 1, ["수습 마법부여사"] = 1, ["숙련 마법부여사"] = 2, ["전문 마법부여사"] = 3, ["마법부여의 대가"] = 4,
	["初级附魔师"] = 1, ["中级附魔师"] = 1, ["高级附魔师"] = 2, ["专家级附魔师"] = 3, ["大师级附魔师"] = 4,
	["見習附魔師"] = 1, ["專家級附魔師"] = 3, ["大師級附魔師"] = 4,
}
