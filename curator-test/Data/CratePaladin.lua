-- Spells: the client data of WoW Forever (1.60.1.70245). Creatures and names: QuestieDB (Forever build); the figures of
-- another time of the game: their names in each language of the game. Pictures: the collection of Clément Hudson.
-- (1.15.0) The case of the Winter Veil Collection too (ns.Crates.veil1, below).
local _, ns = "Curator", CuratorOctoFull
ns.Crates = ns.Crates or {}

-- (1.14.0) The case of the Paladin Collection, its first edition (UI/Crate.lua, CrateItems.lua). (1.14.0, the Paladin
-- collection redone by its author: 22 cards, each its picture over all of the card, in the frames of the Silver Hand.)
ns.Crates.paladin1 = {
	key = "paladin1", class = "PALADIN",
	-- its name (Locale114c.lua); short, under a case or a key of the inventory (Locale114n.lua)
	title = "Paladin Collection Case No. 1", short = "Paladin No. 1",
	-- the icon of its keys (UI/CaseInventory.lua)
	keyIcon = "Interface\\Icons\\INV_Misc_Key_04",
	-- its art: the textures of its case (Media/CratePal1Front, Side, Top: UI/CrateBox.lua), the back of its cards
	-- (Media/CrateBackPal1: UI/CrateCard.lua), the room of its case (Media/CrateRoomPal1: the banner of the paladins in
	-- the cathedral of Stormwind, 16:9; how dark it is made under what is shown over it), the style of its cards (the
	-- frames of the Silver Hand: UI/CrateCard.lua, CC.STYLES)
	art = { box = "CratePal1", back = "CrateBackPal1", room = "CrateRoomPal1", roomAspect = 16 / 9, roomDim = 0.28, style = "pal" },
	-- (1.14.0, his word: the words of its case in each language) its textures with words on them in each language of the
	-- game, Media/<name><suffix> (French: the texture itself; Core.lua, ns.CaseTexture): the plaque of its front (PALADIN,
	-- English and German alike), the words and the number of its lid, those of the back of its cards (drawn by
	-- make_crate_pal_loc.py)
	words = {
		CratePal1Front = { esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
		CratePal1Top = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
		CrateBackPal1 = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
	},
	-- Rare: the spells of the paladin, one card each (its last rank), its picture: { spell, tree (1 Holy, 2 Protection,
	-- 3 Retribution), the sound of its cast, the sound of what it does (0: none), its English name (while the game does
	-- not know it); pic: its picture (Media/<pic>); tile: the part of it the tiles of the case show (its middle from its
	-- top, how much of its width) }
	spells = {
		{ 25292, 1, 2562, 1430, "Holy Light", pic = "PalArtHolyLight" },
		{ 10310, 1, 2562, 1431, "Lay on Hands", pic = "PalArtLayOnHands" },
		{ 20924, 1, 2562, 3077, "Consecration", pic = "PalArtConsecration", tile = { 0.42 } },
		{ 23214, 1, 2562, 5436, "Summon Charger", pic = "PalArtCharger" },
		{ 1020, 2, 2562, 39, "Divine Shield", pic = "PalArtDivineShield", tile = { 0.42 } },
		{ 10308, 2, 2562, 3329, "Hammer of Justice", pic = "PalArtHammer", tile = { 0.42 } },
		{ 20217, 2, 2562, 1455, "Blessing of Kings", pic = "PalArtKings", tile = { 0.45 } },
		{ 20928, 2, 2562, 0, "Holy Shield", pic = "PalArtHolyShield", tile = { 0.45 } },
		{ 20271, 3, 2562, 1270, "Judgement", pic = "PalArtJudgement" },
		{ 20920, 3, 0, 3314, "Seal of Command", pic = "PalArtCommand", tile = { 0.42 } },
		{ 20066, 3, 2562, 1270, "Repentance", pic = "PalArtRepentance", tile = { 0.36 } },
		{ 10301, 3, 1505, 3322, "Retribution Aura", pic = "PalArtRetribution" },
	},
	-- Restricted: the masters of the paladins of the capitals: { npc, displayID, sound kit, the uiMap of its city }
	masters = {
		{ 928, 1499, 5971, 1453, pic = "PalArtGrayson", tile = { 0.22, 0.7 } }, -- Lord Grayson Shadowbreaker
		{ 5491, 3284, 5971, 1453, pic = "PalArtArthur", tile = { 0.42, 0.8 } }, -- Arthur the Faithful
		{ 5492, 3289, 5983, 1453, pic = "PalArtKatherine", tile = { 0.30, 0.7 } }, -- Katherine the Pure
		{ 5147, 3089, 5910, 1455, pic = "PalArtValgar", tile = { 0.50, 0.7 } }, -- Valgar Highforge
	},
	-- Classified: the great figures of the paladins: { npc, displayID, sound kit (its voice), where (map: a uiMap) };
	-- a figure of another time of the game: a number of its own (from 900001), no creature, a voice of the game
	heroes = {
		{ 900001, nil, 5971, pic = "PalArtTuralyon", tile = { 0.50, 0.7 } }, -- High Exarch Turalyon
		{ 1748, 5566, 5971, map = 1453, pic = "PalArtBolvar", tile = { 0.23, 0.7 } }, -- Highlord Bolvar Fordragon
		{ 900002, nil, 5983, pic = "PalArtLiadrin", tile = { 0.31, 0.7 } }, -- Lady Liadrin
	},
	-- Covert: the prince of Lordaeron, in the streets of Stratholme burning; film: his entrance, the film of the author
	-- (UI/CaseFilm.lua: Media/<file>1 to <atlases>, its images 28 to a texture, 7 across and 4 down, each w x h in a
	-- cell of its width; so many images shown (its black at its end left out: its last image the prince in the street,
	-- as his card shows him), so many a second; into: the part of its last image his card shows, from 0 to 1 across it
	-- and down it; its sound, as it is)
	covert = {
		{ 900003, nil, 5971, pic = "PalArtArthas", tile = { 0.32, 0.7 }, film = { file = "PalFilmArthas", atlases = 25,
			frames = 685, fps = 24, cols = 7, rows = 4, cell = 292, w = 288, h = 512, into = { 0, 0.91, 0.254, 0.979 },
			sound = "PalFilmArthas.ogg" } }, -- Arthas Menethil
	},
	-- Priceless: its own weapons of legend, none of another case (UI/Crate.lua: CR.WEAPONS, their lines): { item, pic: its
	-- picture, all of it, still; shine: its reflections as on a holographic card (Media/<shine>1 to 4: the light from the
	-- left, from the right, from above, from below; UI/CrateCard.lua: CC.Shine); film: its entrance, the film of the
	-- author, as the one of Arthas (its last image his picture, Thunderfury with a little more on its sides: the card
	-- shows its sides drawn on past it, its top cut, Thunderfury its foot drawn on too) }
	priceless = {
		{ 17182, pic = "PalArtSulfuras", shine = "PalShineSulfuras", film = { file = "PalFilmSulfuras", atlases = 22,
			frames = 696, fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { -0.1543, 1.1553, 0.0723, 1 },
			sound = "PalFilmSulfuras.ogg" } },
		{ 19019, pic = "PalArtThunderfury", shine = "PalShineThunderfury", film = { file = "PalFilmThunderfury", atlases = 26,
			frames = 717, fps = 24, cols = 7, rows = 4, cell = 292, w = 288, h = 512, into = { -0.1386, 1.1728, 0.0347, 1.0808 },
			sound = "PalFilmThunderfury.ogg" } },
	},
	names = {
		enUS = { [928] = "Lord Grayson Shadowbreaker", [5491] = "Arthur the Faithful", [5492] = "Katherine the Pure", [5147] = "Valgar Highforge", [1748] = "Highlord Bolvar Fordragon", [900001] = "High Exarch Turalyon", [900002] = "Lady Liadrin", [900003] = "Arthas Menethil" },
		frFR = { [928] = "Seigneur Grayson Shadowbreaker", [5491] = "Arthur le Fidèle", [5492] = "Katherine la Pure", [5147] = "Valgar Highforge", [1748] = "Généralissime Bolvar Fordragon", [900001] = "Haut exarque Turalyon", [900002] = "Dame Liadrin", [900003] = "Arthas Menethil" },
		deDE = { [928] = "Lord Grayson Shadowbreaker", [5491] = "Arthur der Treue", [5492] = "Katharina die Reine", [5147] = "Valgar Highforge", [1748] = "Hochlord Bolvar Fordragon", [900001] = "Hochexarch Turalyon", [900002] = "Lady Liadrin", [900003] = "Arthas Menethil" },
		esES = { [928] = "Lord Grisillo Quiebrasombras", [5491] = "Arthur el Leal", [5492] = "Katherine la Pura", [5147] = "Valgar Forjalta", [1748] = "Alto Señor Bolvar Fordragon", [900001] = "Alto exarca Turalyon", [900002] = "Lady Liadrin", [900003] = "Arthas Menethil" },
		esMX = { [928] = "Lord Grisillo Quiebrasombras", [5491] = "Arthur el Leal", [5492] = "Katherine la Pura", [5147] = "Valgar Forjalta", [1748] = "Alto señor Bolvar Fordragón", [900001] = "Alto exarca Turalyon", [900002] = "Lady Liadrin", [900003] = "Arthas Menethil" },
		ptBR = { [928] = "Lorde Grayson Quebrassombra", [5491] = "Artur, o Fiel", [5492] = "Katherine, a Pura", [5147] = "Valgar Sumaforja", [1748] = "Grão-lorde Bolvar Fordragon", [900001] = "Alto Exarca Turalyon", [900002] = "Lady Liadrin", [900003] = "Arthas Menethil" },
		ruRU = { [928] = "Лорд Грейсон Тенелом", [5491] = "Артур Верный", [5492] = "Катерина Чистая", [5147] = "Вальгар Высшая Кузня", [1748] = "Верховный лорд Болвар Фордрагон", [900001] = "Верховный экзарх Туралион", [900002] = "Леди Лиадрин", [900003] = "Артас Менетил" },
		koKR = { [928] = "그레이슨 섀도브레이커 경", [5491] = "성기사 아서", [5492] = "성기사 캐서린", [5147] = "발가르 하이포지", [1748] = "대영주 볼바르 폴드라곤", [900001] = "투랄리온", [900002] = "여군주 리아드린", [900003] = "아서스 메네실" },
		zhCN = { [928] = "格雷森·沙东布瑞克公爵", [5491] = "虔诚的亚瑟", [5492] = "纯洁的凯瑟琳", [5147] = "瓦尔加·高炉", [1748] = "伯瓦尔·弗塔根公爵", [900001] = "大主教图拉扬", [900002] = "女伯爵莉亚德琳", [900003] = "阿尔萨斯·米奈希尔" },
		zhTW = { [928] = "格雷森·破影者領主", [5491] = "虔誠的亞瑟", [5492] = "純潔的凱薩琳", [5147] = "瓦爾加·高爐", [1748] = "大領主伯瓦爾·弗塔根", [900001] = "圖拉揚", [900002] = "女伯爵莉亞德琳", [900003] = "阿薩斯·米奈希爾" },
	},
	subs = {
		enUS = { [928] = "Paladin Trainer", [5491] = "Paladin Trainer", [5492] = "Paladin Trainer", [5147] = "Paladin Trainer", [900001] = "Army of the Light", [900002] = "Blood Knights", [900003] = "Prince of Lordaeron" },
		frFR = { [928] = "Maître des paladins", [5491] = "Maître des paladins", [5492] = "Maître des paladins", [5147] = "Maître des paladins", [900001] = "Armée de la Lumière", [900002] = "Chevaliers de sang", [900003] = "Prince de Lordaeron" },
		deDE = { [928] = "Paladinlehrer", [5491] = "Paladinlehrer", [5492] = "Paladinlehrerin", [5147] = "Paladinlehrer", [900001] = "Armee des Lichts", [900002] = "Blutritter", [900003] = "Prinz von Lordaeron" },
		esES = { [928] = "Instructor de paladines", [5491] = "Instructor de paladines", [5492] = "Instructor de paladines", [5147] = "Instructor de paladines", [900001] = "Ejército de la Luz", [900002] = "Caballeros de sangre", [900003] = "Príncipe de Lordaeron" },
		esMX = { [928] = "Instructor de paladines", [5491] = "Instructor de paladines", [5492] = "Instructora de paladines", [5147] = "Instructor de paladines", [900001] = "Ejército de la Luz", [900002] = "Caballeros de sangre", [900003] = "Príncipe de Lordaeron" },
		ptBR = { [928] = "Treinamento de Paladinos", [5491] = "Treinamento de Paladinos", [5492] = "Treinamento de Paladinos", [5147] = "Treinamento de Paladinos", [900001] = "Exército da Luz", [900002] = "Cavaleiros Sangrentos", [900003] = "Príncipe de Lordaeron" },
		ruRU = { [928] = "Наставник паладинов", [5491] = "Наставник паладинов", [5492] = "Наставница паладинов", [5147] = "Наставник паладинов", [900001] = "Армия Света", [900002] = "Рыцари крови", [900003] = "Принц Лордерона" },
		koKR = { [928] = "상급 성기사", [5491] = "상급 성기사", [5492] = "상급 성기사", [5147] = "상급 성기사", [900001] = "빛의 군대", [900002] = "피의 기사단", [900003] = "로데론의 왕자" },
		zhCN = { [928] = "圣骑士训练师", [5491] = "圣骑士训练师", [5492] = "圣骑士训练师", [5147] = "圣骑士训练师", [900001] = "圣光军团", [900002] = "血骑士", [900003] = "洛丹伦王子" },
		zhTW = { [928] = "聖騎士訓練師", [5491] = "聖騎士訓練師", [5492] = "聖騎士訓練師", [5147] = "聖騎士訓練師", [900001] = "聖光軍團", [900002] = "血騎士", [900003] = "羅德隆王子" },
	},
}


-- (1.15.0, his word of November 11: « j'ai fini toutes les vidéos d'entrée pour la prochaine caisse voile d'hiver ») The
-- case of the Winter Veil Collection, its first edition: 19 cards of his, each its picture over all of the card, in the
-- frames of the frost (UI/CrateCard.lua: CC.STYLES.veil); the snow of the Winter Veil falling where it is opened
-- (art.fx: UI/Crate.lua, CR:Winter). Its figures are all of another time of the game (a number of their own, from
-- 900101; no creature of theirs: their names and their titles here, their voices the game's: the creatures, the
-- characters of the albums), each with its film (his entrance, as the ones of Arthas, Sulfuras and Thunderfury):
-- filmOnce, his word: « les entrées en scène jouées qu'une fois : si le joueur a déjà la carte, l'entrée ne se joue
-- pas » (UI/Crate.lua: CR:FilmOf). Their names: those of the game where it has them (QuestieDB, the Forever build:
-- Great-father Winter, the Greench, the Winter Reindeer, Drek'Thar, Kel'Thuzad, Lady Jaina Proudmoore, the frost
-- wolves, the Frostmaul, the helpers of Great-father Winter), the others in each language. Pictures and films: the
-- collection of Clément Hudson.
ns.Crates.veil1 = {
	key = "veil1",
	-- its name (Locale115s.lua); short, under a case or a key of the inventory
	title = "Winter Veil Collection Case No. 1", short = "Winter Veil No. 1",
	-- the icon of its keys (UI/CaseInventory.lua), of its cases (UI/CaseDetail.lua: a present of the Winter Veil)
	keyIcon = "Interface\\Icons\\INV_Misc_Key_03", icon = "Interface\\Icons\\INV_Holiday_Christmas_Present_01",
	-- its art: its case of crimson lacquer, its ribbons of gold, its silver frosted (Media/CrateVeil1Front, Side, Top);
	-- the back of its cards (Media/CrateBackVeil1); its room (Media/CrateRoomVeil1: the frozen hall of his picture of
	-- Frostmourne, 16:9); the style of its cards (the frames of the frost); fx: the effects of the Winter Veil where it is
	-- opened (the snow falling, its gusts as the lid rises, the frost of its light, its bells)
	art = { box = "CrateVeil1", back = "CrateBackVeil1", room = "CrateRoomVeil1", roomAspect = 16 / 9, roomDim = 0.3, style = "veil", fx = "winter",
		-- (his word of November 11, 21 h 59: « ajoute le thème musical ») his theme of the Winter Veil, played while its case
		-- is opened (UI/Crate.lua: CR:Theme; Media/VeilTheme.ogg, from his winter theme.mp3, 3 dB lower; its seconds);
		-- (November 12, 0 h 04: « Winter theme 2, c'est une seconde musique pour l'ouverture des caisses ») his second one,
		-- Media/VeilTheme2.ogg (from his Winter theme 2.mp3, 3 dB lower as the first): the two in turn
		music = { "VeilTheme.ogg", "VeilTheme2.ogg" }, musicLength = { 186.2, 189.1 } },
	-- its textures with words on them in each language of the game, Media/<name><suffix> (French: the texture itself):
	-- the plaque of its front, the words of its lid, those of the back of its cards (make_crate_veil_art.py)
	words = {
		CrateVeil1Front = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
		CrateVeil1Top = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
		CrateBackVeil1 = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
	},
	-- (his word: the entrance of a card played once, the first time it comes: UI/Crate.lua, CR:FilmOf)
	filmOnce = true,
	-- (1.15.0, his word of November 11: « une finition spéciale qui drop à 10 % des cas, Givrée par Jaina ») The frost of
	-- Jaina: one card of this case in ten comes frosted, 1 to 100 % of it (the more the rarer), whatever its forged finish
	-- (Cases.lua: DrawFrost; UI/CrateCard.lua: SetFrost, its frost over all of it)
	frost = { chance = 0.10 },
	-- Rare (rares), Restricted (restricted), Classified (heroes), Secret (covert): its figures, { number, nil, the sound of
	-- its voice (a sound kit of the game) }; pic: its picture; fig: its figure cut out of it, over the frost of Jaina
	-- (his word of November 11, 20 h 54: « personnage en premier plan pour cette caisse »; make_veil_figs.py); tile: the
	-- part of it the tiles of the case show (its middle from its top, how much of its width); film: its entrance
	-- (UI/CaseFilm.lua, as the one of Arthas: its last image his picture; into, the part of it the card shows; its sound,
	-- as it is)
	rares = {
		{ 900101, nil, 428, pic = "VeilArtFrosty", fig = "VeilFigFrosty", tile = { 0.62, 0.7 }, film = { file = "VeilFilmFrosty", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0586, 0.7671 }, sound = "VeilFilmFrosty.ogg" } },
		{ 900102, nil, 390, pic = "VeilArtWolf", fig = "VeilFigWolf", tile = { 0.52, 0.8 }, film = { file = "VeilFilmWolf", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0293, 0.7378 }, sound = "VeilFilmWolf.ogg" } },
		{ 900103, nil, 478, pic = "VeilArtFrostmaul", fig = "VeilFigFrostmaul", tile = { 0.6, 0.7 }, film = { file = "VeilFilmFrostmaul", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0977, 0.8062 }, sound = "VeilFilmFrostmaul.ogg" } },
		{ 900104, nil, 379, pic = "VeilArtBoar", fig = "VeilFigBoar", tile = { 0.62, 0.9 }, film = { file = "VeilFilmBoar", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0391, 0.7476 }, sound = "VeilFilmBoar.ogg" } },
		{ 900105, nil, 5928, pic = "VeilArtRotten", fig = "VeilFigRotten", tile = { 0.45, 0.8 }, film = { file = "VeilFilmRotten", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0732, 0.7817 }, sound = "VeilFilmRotten.ogg" } },
		{ 900106, nil, 5922, pic = "VeilArtHelper", fig = "VeilFigHelper", tile = { 0.52, 0.8 }, film = { file = "VeilFilmHelper", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0732, 0.7817 }, sound = "VeilFilmHelper.ogg" } },
		{ 900107, nil, 4040, pic = "VeilArtFamiliar", fig = "VeilFigFamiliar", tile = { 0.66, 0.85 }, film = { file = "VeilFilmFamiliar", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0732, 0.7817 }, sound = "VeilFilmFamiliar.ogg" } },
		{ 900108, nil, 5937, pic = "VeilArtKinndy", fig = "VeilFigKinndy", tile = { 0.55, 0.8 }, film = { file = "VeilFilmKinndy", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.1123, 0.8208 }, sound = "VeilFilmKinndy.ogg" } },
		{ 900109, nil, 1408, pic = "VeilArtTide", fig = "VeilFigTide", tile = { 0.62, 0.85 }, film = { file = "VeilFilmTide", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0391, 0.7476 }, sound = "VeilFilmTide.ogg" } },
		{ 900110, nil, 1243, pic = "VeilArtJyrra", fig = "VeilFigJyrra", tile = { 0.5, 0.8 }, film = { file = "VeilFilmJyrra", atlases = 3, frames = 96,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0732, 0.7817 }, sound = "VeilFilmJyrra.ogg" } },
	},
	restricted = {
		{ 900111, nil, 6021, pic = "VeilArtWinter", fig = "VeilFigWinter", tile = { 0.65, 0.8 }, film = { file = "VeilFilmWinter", atlases = 4, frames = 120,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0635, 0.772 }, sound = "VeilFilmWinter.ogg" } },
		{ 900112, nil, 729, pic = "VeilArtReindeer", fig = "VeilFigReindeer", tile = { 0.55, 0.9 }, film = { file = "VeilFilmReindeer", atlases = 4, frames = 120,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0488, 0.7573 }, sound = "VeilFilmReindeer.ogg" } },
		{ 900113, nil, 3685, pic = "VeilArtGreench", fig = "VeilFigGreench", tile = { 0.57, 0.85 }, film = { file = "VeilFilmGreench", atlases = 4, frames = 120,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0488, 0.7573 }, sound = "VeilFilmGreench.ogg" } },
		{ 900114, nil, 6629, pic = "VeilArtTrixxy", fig = "VeilFigTrixxy", tile = { 0.5, 0.8 }, film = { file = "VeilFilmTrixxy", atlases = 4, frames = 120,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.1123, 0.8208 }, sound = "VeilFilmTrixxy.ogg" } },
	},
	heroes = {
		{ 900115, nil, 3525, pic = "VeilArtKalecgos", fig = "VeilFigKalecgos", tile = { 0.57, 0.75 }, film = { file = "VeilFilmKalecgos", atlases = 5, frames = 144,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.1123, 0.8208 }, sound = "VeilFilmKalecgos.ogg" } },
		{ 900116, nil, 14475, pic = "VeilArtKelthuzad", fig = "VeilFigKelthuzad", tile = { 0.45, 0.8 }, film = { file = "VeilFilmKelthuzad", atlases = 7, frames = 180,
			fps = 30, cols = 7, rows = 4, cell = 292, w = 288, h = 512, into = { 0.0588, 0.9438, 0.1478, 0.8532 }, sound = "VeilFilmKelthuzad.ogg" } },
		{ 900117, nil, 6018, pic = "VeilArtDrekthar", fig = "VeilFigDrekthar", tile = { 0.55, 0.75 }, film = { file = "VeilFilmDrekthar", atlases = 5, frames = 144,
			fps = 24, cols = 8, rows = 4, cell = 256, w = 256, h = 512, into = { 0, 1, 0.0977, 0.8062 }, sound = "VeilFilmDrekthar.ogg" } },
	},
	covert = {
		{ 900118, nil, 7216, pic = "VeilArtJaina", fig = "VeilFigJaina", tile = { 0.48, 0.8 }, film = { file = "VeilFilmJaina", atlases = 17, frames = 450,
			fps = 30, cols = 7, rows = 4, cell = 292, w = 288, h = 512, into = { 0.0588, 0.9438, 0.1624, 0.8678 }, sound = "VeilFilmJaina.ogg" } },
	},
	-- Priceless: Frostmourne, the blade of the Lich King, a weapon of its own (no item of the game: its number, its name in
	-- each language, its icon here; UI/Crate.lua: CR.WEAPONS, its line); its picture (his layers of Frostmourne, the card
	-- wider than his picture: its sides drawn on), its reflections as on a holographic card (Media/VeilShineFrostmourne1
	-- to 4, make_veil_shine.py: as those of Sulfuras and Thunderfury), its blade over the frost of Jaina and its
	-- reflections over its blade only (fig, figShine: make_veil_figs.py), its film (his entrance; the card shows its sides
	-- past it)
	priceless = {
		{ 900201, pic = "VeilArtFrostmourne", shine = "VeilShineFrostmourne", icon = "VeilIconFrostmourne",
			fig = "VeilFigFrostmourne", figShine = "VeilFigShineFrostmourne", film = { file = "VeilFilmFrostmourne", atlases = 17,
			frames = 450, fps = 30, cols = 7, rows = 4, cell = 292, w = 288, h = 512, into = { -0.1271, 1.1227, 0.0019, 0.9976 },
			sound = "VeilFilmFrostmourne.ogg" },
			names = { enUS = "Frostmourne", frFR = "Deuillegivre", deDE = "Frostgram", esES = "Agonía de Escarcha", esMX = "Agonía de Escarcha",
				ptBR = "Gélido Lamento", ruRU = "Ледяная Скорбь", koKR = "서리한", zhCN = "霜之哀伤", zhTW = "霜之哀傷" } },
	},
	names = {
		enUS = { [900101] = "Frosty", [900102] = "Frost Wolf", [900103] = "Frostmaul", [900104] = "Frost Boar", [900105] = "Rotten Little Helper",
			[900106] = "Father Winter's Helper", [900107] = "Archmage's Familiar", [900108] = "Kinndy Sparkshine", [900109] = "Jaina's Tide Elemental",
			[900110] = "Jyrra \"Fuzzy Feet\" Coldsoar", [900111] = "Great-father Winter", [900112] = "Winter Reindeer",
			[900113] = "The Abominable Greench", [900114] = "Stone Cold Trixxy", [900115] = "Kalecgos", [900116] = "Kel'Thuzad",
			[900117] = "Farseer Drek'Thar", [900118] = "Lady Jaina Proudmoore" },
		frFR = { [900101] = "Frosty", [900102] = "Loup des glaces", [900103] = "Cognegivre", [900104] = "Sanglier de givre", [900105] = "Petit assistant infect",
			[900106] = "Assistant de Grand-père Hiver", [900107] = "Familier de l'archimage", [900108] = "Kinndy Sparkshine", [900109] = "Élémentaire des marées de Jaina",
			[900110] = "Jyrra \"Fuzzy Feet\" Coldsoar", [900111] = "Grand-père Hiver", [900112] = "Renne de l'Hiver",
			[900113] = "L'abominable Grinche", [900114] = "Stone Cold Trixxy", [900115] = "Kalecgos", [900116] = "Kel'Thuzad",
			[900117] = "Clairvoyant Drek'Thar", [900118] = "Dame Jaina Proudmoore" },
		deDE = { [900101] = "Frosty", [900102] = "Frostwolf", [900103] = "Frosthagel", [900104] = "Frosteber", [900105] = "Verdorbener kleiner Helfer",
			[900106] = "Altvater Winters Helfer", [900107] = "Vertrauter des Erzmagiers", [900108] = "Kinndy Sparkshine", [900109] = "Jainas Gezeitenelementar",
			[900110] = "Jyrra \"Fuzzy Feet\" Coldsoar", [900111] = "Altvater Winter", [900112] = "Winterrentier",
			[900113] = "Der monströse Griesgram", [900114] = "Stone Cold Trixxy", [900115] = "Kalecgos", [900116] = "Kel'Thuzad",
			[900117] = "Scharfseher Drek'Thar", [900118] = "Lady Jaina Proudmoore" },
		esES = { [900101] = "Frosty", [900102] = "Lobo Gélido", [900103] = "Machacahielo", [900104] = "Jabalí de escarcha", [900105] = "Pequeño ayudante podrido",
			[900106] = "Ayudante del Gran Padre Invierno", [900107] = "Familiar del archimago", [900108] = "Kinndy Sparkshine", [900109] = "Elemental de marea de Jaina",
			[900110] = "Jyrra \"Fuzzy Feet\" Coldsoar", [900111] = "Gran Padre Invierno", [900112] = "Reno invernal",
			[900113] = "Grinch el Abominable", [900114] = "Stone Cold Trixxy", [900115] = "Kalecgos", [900116] = "Kel'Thuzad",
			[900117] = "Clarividente Drek'Thar", [900118] = "Lady Jaina Valiente" },
		esMX = { [900101] = "Frosty", [900102] = "Lobo Gélido", [900103] = "Machacahielo", [900104] = "Jabalí de escarcha", [900105] = "Pequeño ayudante podrido",
			[900106] = "Ayudante del Gran Padre Invierno", [900107] = "Familiar del archimago", [900108] = "Kinndy Sparkshine", [900109] = "Elemental de marea de Jaina",
			[900110] = "Jyrra \"Fuzzy Feet\" Coldsoar", [900111] = "Gran Padre Invierno", [900112] = "Reno invernal",
			[900113] = "Grinch el Abominable", [900114] = "Stone Cold Trixxy", [900115] = "Kalecgos", [900116] = "Kel'Thuzad",
			[900117] = "Clarividente Drek'Thar", [900118] = "Lady Jaina Valiente" },
		ptBR = { [900101] = "Frosty", [900102] = "Lobo do Gelo", [900103] = "Friomalho", [900104] = "Javali Gélido", [900105] = "Ajudantezinho Podre",
			[900106] = "Ajudante do Papai Inverno", [900107] = "Familiar do Arquimago", [900108] = "Kinndy Sparkshine", [900109] = "Elemental da Maré de Jaina",
			[900110] = "Jyrra \"Fuzzy Feet\" Coldsoar", [900111] = "Papai Inverno", [900112] = "Rena-do-inverno",
			[900113] = "O Abominável Greench", [900114] = "Stone Cold Trixxy", [900115] = "Kalecgos", [900116] = "Kel'Thuzad",
			[900117] = "Clarividente Drek'Thar", [900118] = "Grã-senhora Jaina Proudmore" },
		ruRU = { [900101] = "Фрости", [900102] = "Северный волк", [900103] = "Ледяной Молот", [900104] = "Морозный вепрь", [900105] = "Гадкий маленький помощник",
			[900106] = "Помощник дедушки Зимы", [900107] = "Фамильяр верховного мага", [900108] = "Кинди Спаркшайн", [900109] = "Элементаль приливов Джайны",
			[900110] = "Джирра Колдсоар", [900111] = "Дедушка Зима", [900112] = "Северный олень",
			[900113] = "Омерзительный Гринч", [900114] = "Ледяная Трикси", [900115] = "Калесгос", [900116] = "Кел'Тузад",
			[900117] = "Провидец Дрек'Тар", [900118] = "Леди Джайна Праудмур" },
		koKR = { [900101] = "프로스티", [900102] = "서리늑대", [900103] = "서리망치", [900104] = "서리 멧돼지", [900105] = "썩은 꼬마 도우미",
			[900106] = "겨울 할아버지의 도우미", [900107] = "대마법사의 사역마", [900108] = "킨디 스파크샤인", [900109] = "제이나의 조수 정령",
			[900110] = "지라 콜드소어", [900111] = "겨울 할아버지", [900112] = "겨울순록",
			[900113] = "썩은내 그린치", [900114] = "얼음장 트릭시", [900115] = "칼렉고스", [900116] = "켈투자드",
			[900117] = "선견자 드렉타르", [900118] = "여군주 제이나 프라우드무어" },
		zhCN = { [900101] = "霜霜", [900102] = "霜狼", [900103] = "霜槌", [900104] = "冰霜野猪", [900105] = "坏心眼小助手",
			[900106] = "冬天爷爷的助手", [900107] = "大法师的魔宠", [900108] = "金蒂·斯巴克夏恩", [900109] = "吉安娜的潮汐元素",
			[900110] = "吉拉·寒翔", [900111] = "冬天爷爷", [900112] = "冬季驯鹿",
			[900113] = "格林奇", [900114] = "冰冷的特里克茜", [900115] = "卡雷苟斯", [900116] = "克尔苏加德",
			[900117] = "先知德雷克塔尔", [900118] = "吉安娜·普罗德摩尔" },
		zhTW = { [900101] = "霜霜", [900102] = "霜狼", [900103] = "霜槌", [900104] = "冰霜野豬", [900105] = "壞心眼小助手",
			[900106] = "冬天爺爺的助手", [900107] = "大法師的魔寵", [900108] = "金蒂·斯巴克夏恩", [900109] = "珍娜的潮汐元素",
			[900110] = "吉拉·寒翔", [900111] = "冬天爺爺", [900112] = "冬天麋鹿",
			[900113] = "可惡的格林奇", [900114] = "冰冷的特里克茜", [900115] = "卡雷苟斯", [900116] = "科爾蘇加德",
			[900117] = "先知德雷克塔爾", [900118] = "珍娜·普勞德摩爾女士" },
	},
	-- (their titles: the game's where it has them, Drek'Thar and Jaina; else where their picture is, or what they are)
	subs = {
		enUS = { [900101] = "Winterspring", [900102] = "Alterac Valley", [900103] = "Winterspring", [900104] = "Alterac Valley", [900105] = "Winter Veil",
			[900106] = "Winter Veil", [900107] = "Theramore", [900108] = "Jaina's Apprentice", [900109] = "Theramore", [900110] = "Winterspring",
			[900111] = "Winter Veil", [900112] = "Winterspring", [900113] = "Alterac Mountains", [900114] = "Winterspring",
			[900115] = "Aspect of Magic", [900116] = "Lord of Naxxramas", [900117] = "Frostwolf General", [900118] = "Ruler of Theramore" },
		frFR = { [900101] = "Berceau-de-l'Hiver", [900102] = "Vallée d'Alterac", [900103] = "Berceau-de-l'Hiver", [900104] = "Vallée d'Alterac", [900105] = "Voile d'hiver",
			[900106] = "Voile d'hiver", [900107] = "Theramore", [900108] = "Apprentie de Jaina", [900109] = "Theramore", [900110] = "Berceau-de-l'Hiver",
			[900111] = "Voile d'hiver", [900112] = "Berceau-de-l'Hiver", [900113] = "Montagnes d'Alterac", [900114] = "Berceau-de-l'Hiver",
			[900115] = "Aspect de la Magie", [900116] = "Seigneur de Naxxramas", [900117] = "Général Frostwolf", [900118] = "Dirigeante de Theramore" },
		deDE = { [900101] = "Winterquell", [900102] = "Alteractal", [900103] = "Winterquell", [900104] = "Alteractal", [900105] = "Winterhauchfest",
			[900106] = "Winterhauchfest", [900107] = "Theramore", [900108] = "Jainas Schülerin", [900109] = "Theramore", [900110] = "Winterquell",
			[900111] = "Winterhauchfest", [900112] = "Winterquell", [900113] = "Alteracgebirge", [900114] = "Winterquell",
			[900115] = "Aspekt der Magie", [900116] = "Herr von Naxxramas", [900117] = "General der Frostwolf", [900118] = "Herrscherin von Theramore" },
		esES = { [900101] = "Cuna del Invierno", [900102] = "Valle de Alterac", [900103] = "Cuna del Invierno", [900104] = "Valle de Alterac", [900105] = "Festival de Invierno",
			[900106] = "Festival de Invierno", [900107] = "Theramore", [900108] = "Aprendiz de Jaina", [900109] = "Theramore", [900110] = "Cuna del Invierno",
			[900111] = "Festival de Invierno", [900112] = "Cuna del Invierno", [900113] = "Montañas de Alterac", [900114] = "Cuna del Invierno",
			[900115] = "Aspecto de la Magia", [900116] = "Señor de Naxxramas", [900117] = "General Lobo Gélido", [900118] = "Gobernante de Theramore" },
		esMX = { [900101] = "Cuna del Invierno", [900102] = "Valle de Alterac", [900103] = "Cuna del Invierno", [900104] = "Valle de Alterac", [900105] = "Festival de Invierno",
			[900106] = "Festival de Invierno", [900107] = "Theramore", [900108] = "Aprendiz de Jaina", [900109] = "Theramore", [900110] = "Cuna del Invierno",
			[900111] = "Festival de Invierno", [900112] = "Cuna del Invierno", [900113] = "Montañas de Alterac", [900114] = "Cuna del Invierno",
			[900115] = "Aspecto de la Magia", [900116] = "Señor de Naxxramas", [900117] = "General Lobo Gélido", [900118] = "Gobernante de Theramore" },
		ptBR = { [900101] = "Hibérnia", [900102] = "Vale Alterac", [900103] = "Hibérnia", [900104] = "Vale Alterac", [900105] = "Festa do Véu de Inverno",
			[900106] = "Festa do Véu de Inverno", [900107] = "Theramore", [900108] = "Aprendiz de Jaina", [900109] = "Theramore", [900110] = "Hibérnia",
			[900111] = "Festa do Véu de Inverno", [900112] = "Hibérnia", [900113] = "Montanhas de Alterac", [900114] = "Hibérnia",
			[900115] = "Aspecto da Magia", [900116] = "Senhor de Naxxramas", [900117] = "General dos Lobo do Gelo", [900118] = "Governante de Theramore" },
		ruRU = { [900101] = "Зимние Ключи", [900102] = "Альтеракская долина", [900103] = "Зимние Ключи", [900104] = "Альтеракская долина", [900105] = "Зимний Покров",
			[900106] = "Зимний Покров", [900107] = "Терамор", [900108] = "Ученица Джайны", [900109] = "Терамор", [900110] = "Зимние Ключи",
			[900111] = "Зимний Покров", [900112] = "Зимние Ключи", [900113] = "Альтеракские горы", [900114] = "Зимние Ключи",
			[900115] = "Аспект магии", [900116] = "Владыка Наксрамаса", [900117] = "Генерал клана Северного Волка", [900118] = "Правительница Терамора" },
		koKR = { [900101] = "여명의 설원", [900102] = "알터랙 계곡", [900103] = "여명의 설원", [900104] = "알터랙 계곡", [900105] = "겨울맞이 축제",
			[900106] = "겨울맞이 축제", [900107] = "테라모어", [900108] = "제이나의 제자", [900109] = "테라모어", [900110] = "여명의 설원",
			[900111] = "겨울맞이 축제", [900112] = "여명의 설원", [900113] = "알터랙 산맥", [900114] = "여명의 설원",
			[900115] = "마법의 위상", [900116] = "낙스라마스의 군주", [900117] = "서리늑대 사령관", [900118] = "테라모어의 지배자" },
		zhCN = { [900101] = "冬泉谷", [900102] = "奥特兰克山谷", [900103] = "冬泉谷", [900104] = "奥特兰克山谷", [900105] = "冬幕节",
			[900106] = "冬幕节", [900107] = "塞拉摩", [900108] = "吉安娜的学徒", [900109] = "塞拉摩", [900110] = "冬泉谷",
			[900111] = "冬幕节", [900112] = "冬泉谷", [900113] = "奥特兰克山脉", [900114] = "冬泉谷",
			[900115] = "魔法守护者", [900116] = "纳克萨玛斯之主", [900117] = "霜狼将军", [900118] = "塞拉摩的统治者" },
		zhTW = { [900101] = "冬泉谷", [900102] = "奧特蘭克山谷", [900103] = "冬泉谷", [900104] = "奧特蘭克山谷", [900105] = "冬幕節",
			[900106] = "冬幕節", [900107] = "塞拉摩", [900108] = "珍娜的學徒", [900109] = "塞拉摩", [900110] = "冬泉谷",
			[900111] = "冬幕節", [900112] = "冬泉谷", [900113] = "奧特蘭克山脈", [900114] = "冬泉谷",
			[900115] = "魔法守護者", [900116] = "納克薩瑪斯之主", [900117] = "部落將軍", [900118] = "塞拉摩的統治者" },
	},
}

-- (its words in each language, for every texture of the addon that shows them: Core.lua, ns.CaseTexture; 1.15.0: those
-- of every case)
ns.CaseWords = ns.CaseWords or {}
for _, def in pairs(ns.Crates) do
	for name, langs in pairs(type(def) == "table" and type(def.words) == "table" and def.words or {}) do
		ns.CaseWords[name] = langs
	end
end
