-- (1.16.0, his word of November 18: « faisons une grosse caisse d'arme ... une nouvelle rareté comme dans CS, mettre la
-- blue claire, histoire de mettre pleins de d'arme », then « je préfère que je choisisse les armes, et comme ça y'aura
-- pas de type d'armes, ca sera "Weapon Case Classic" ») The Weapon Case Classic: weapons of the game, his choice (his
-- folders of wow.export, one by rank), each a card of its own, its picture the weapon itself rendered in a simple scene
-- (Blender: render_weapon.py, compose_card.py), in the frames of the armoury (UI/CrateCard.lua: CC.STYLES.arms). Its
-- ranks begin one lower than those of the other cases: the industrial rank (0, a light blue, as the industrial grade of
-- CS2), under the rare one. His three twins taken out (« je te laisse retirer les doublons et je te laisse le choix de
-- quel arme on garde »): the Flanged Mace (the Worn Mace kept, with the other worn weapons), the Tunnel Pick (the
-- Kobold Excavation Pick kept), the Veteran Shield (the Warrior's Shield kept). Its weapons: their names, their
-- tooltips, in the language of the game (CrateItems.lua: kind "item"); their pictures: Media/ArmsArt<item>, their tiles
-- (the weapon lying, its tip to the right: the tiles of the case and of its band) Media/ArmsTile<item>.
local _, ns = "Curator", CuratorOctoFull
ns.Crates = ns.Crates or {}

-- (1.16.0, his words of November 18: « des cinématiques 16:9 des 5 cartes, max 5 secondes, je garde la DA des cartes
-- inestimable », then « niveau SFX uniquement des sons et musique et ambiance de world of warcraft ») The films of its
-- priceless cards (UI/CaseFilm.lua): 4 s, 16:9, in the scene of the card, the weapon bursting out of a flash, turning on
-- its length, settling into the pose of its card (film_make.py); Media/ArmsFilm<item>1 to 12, their images 8 to a
-- texture (2 across, 4 down, each 910 x 512 in a cell 1024 wide); into: the part of its last image the card shows (its
-- middle, all its height). Their sounds the game's only (cues: at, its seconds from the first image; the first of its
-- sounds the client has, a file of the game by its number; stop, fade: a music, an ambience faded out then).
local function Film(item, cues)
	return { file = "ArmsFilm" .. item, atlases = 12, frames = 96, fps = 24, cols = 2, rows = 4, cell = 1024, w = 910,
		h = 512, into = { 0.3015, 0.6985, 0, 1 }, cues = cues }
end
-- (the weapon settling onto its card: Thunder Clap, Sound\Spells\Thunderclap; else BoulderImpact3)
local LAND = { at = 2.95, { file = 569222 }, { file = 568472 } }
local FILMS = {
	-- Ashbringer, the cathedral: the music of the Light, Sacred (Sound\Music\Forever\mus_c_sacred_1, else Sound\Music\
	-- Musical Moments\Sacred\Sacred01, else Angelic); the Light gathering, PreCastHolyMagicHigh; its flash,
	-- Holy_ImpactDD_Uber
	[13262] = {
		{ at = 0, { file = 8181301 }, { file = 53250 }, { file = 8181319 }, { file = 53224 }, stop = 4.6, fade = 1500 },
		{ at = 0.05, { file = 568440 }, { file = 568371 } },
		{ at = 0.3, { file = 567966 }, { file = 569211 } },
		LAND,
	},
	-- Shard of the Defiler, Hyjal burning: the music of the battle of Mount Hyjal (mus_c_hyjalextwalk_1, else
	-- CT_HyjalExtWalkUni01, else the summit of Hyjal of WoW Forever, its music); Hyjal at night (HyjalPastNight); its
	-- flash, an infernal striking (InfernalImpactBase); Archimonde (Cav_Arch_Burn01, else his aggro); the two infernals
	-- far off (RainOfFireImpact01, 02)
	[17142] = {
		{ at = 0, { file = 8285919 }, { file = 53407 }, { file = 8158686 }, { file = 8158670 }, stop = 4.6, fade = 1500 },
		{ at = 0, { file = 594366 }, stop = 4.6, fade = 1500 },
		{ at = 0.3, { file = 569601 } },
		{ at = 0.5, { file = 544139 }, { file = 544138 } },
		{ at = 1.55, { file = 569173 } },
		{ at = 2.4, { file = 568351 } },
		LAND,
	},
	-- Atiesh, Karazhan under the moon: Karazhan (KA_FoyerIntroUni01, else the crypts of Karazhan, mus_115_karazhan_crypts_1,
	-- else Magic, its moment); Deadwind Pass at night; its flash, ArcaneExplosion
	[22589] = {
		{ at = 0, { file = 53549 }, { file = 6653571 }, { file = 8180953 }, { file = 53236 }, stop = 4.6, fade = 1500 },
		{ at = 0, { file = 539003 }, stop = 4.6, fade = 1500 },
		{ at = 0.3, { file = 568678 } },
		LAND,
	},
	-- Andonisus, the souls drawn into the blade: the music of the dead (mus_c_ghost_music_3, else GhostMusic03); the
	-- world of the spirits (Sound\Ambience\GhostState); its flash, SoulstoneResurrection; Kael'thas releasing his
	-- weapons (Tempest_Kael_WpnRlse01)
	[22736] = {
		{ at = 0, { file = 8181321 }, { file = 53519 }, stop = 4.6, fade = 1500 },
		{ at = 0, { file = 538967 }, stop = 4.6, fade = 1500 },
		{ at = 0.3, { file = 568859 } },
		{ at = 0.5, { file = 558269 } },
		LAND,
	},
	-- Corrupted Ashbringer, Naxxramas over the Plaguelands: Naxxramas (mus_c_naxxramas_walking_1, else NaxxramasWalking1);
	-- the Plaguelands at night; the shadow gathering, PreCastShadowMagicMedium; its flash, DeathCoilTarget; the sword
	-- whispering (Sound\Creature\Ashbringer\Ash_Speak_03)
	[239301] = {
		{ at = 0, { file = 8180911 }, { file = 53614 }, stop = 4.6, fade = 1500 },
		{ at = 0, { file = 539115 }, stop = 4.6, fade = 1500 },
		{ at = 0.05, { file = 568426 } },
		{ at = 0.3, { file = 568670 } },
		{ at = 0.5, { file = 544420 } },
		LAND,
	},
}

ns.Crates.arms1 = {
	key = "arms1",
	-- its name (Locale116.lua); short, under a case or a key of the inventory
	title = "Weapon Case Classic", short = "Weapon Classic",
	-- the icon of its keys (UI/CaseInventory.lua), of its cases (UI/CaseDetail.lua)
	keyIcon = "Interface\\Icons\\INV_Misc_Key_11", icon = "Interface\\Icons\\INV_Crate_04",
	-- its art: its case (Media/CrateArms1Front, Side, Top), the back of its cards (Media/CrateBackArms1), its room
	-- (Media/CrateRoomArms1, 16:9), the style of its cards (the frames of the armoury)
	-- (1.15.1, his word of November 19, « mets le ingame pour que je puisse voir »: the chest of Warcraft, its emblem in
	-- the middle of its lid, lidMedal: its medallion there, as UI/CaseInventory.lua and UI/DiscoveryPage.lua crop it)
	art = { box = "CrateArms1", back = "CrateBackArms1", room = "CrateRoomArms1", roomAspect = 16 / 9, roomDim = 0.3, style = "arms",
		lidMedal = { 0.3965, 0.6035, 0.0879, 0.2949 } },
	-- (his word of November 18, 20 h 37: « sur cette caisse ne pas voir les "?" mais les items qui défilent ») the cards of
	-- its band shown as they go by, its weapons, as in CS2 (UI/Crate.lua: CR:BandBlind); its golden card as it is
	bandShown = true,
	-- (his word of November 18, 20 h 35: « pour les titanforged, il faut que TOUTES les armes de la caisse il soit au
	-- premier plan du titanforged (avec un effet de lumière autour ou quand on passe la souris) ») titanforged, each
	-- weapon over the foil of its window, its light round it (UI/CrateCard.lua: TitanFig; its fig, its figGlow)
	titanFig = true,
	-- its textures with words on them in each language of the game, Media/<name><suffix> (French: the texture itself): the
	-- plaque of its front, the words of its lid, those of the back of its cards (make_crate_arms_art.py)
	words = {
		CrateArms1Front = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
		CrateArms1Top = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
		CrateBackArms1 = { enUS = "En", deDE = "De", esES = "Es", esMX = "Es", ptBR = "Pt", ruRU = "Ru", koKR = "Ko", zhCN = "Cn", zhTW = "Tw" },
	},
	-- the chances of its ranks (Cases.lua: CS.TiersOf; those of the other cases: UI/Crate.lua, CR.TIERS). His ranks,
	-- one more than the other cases, the three highest as theirs: industrial 66.4 %, rare 22.1 %, restricted 7.4 %,
	-- classified 3.2 %, covert 0.64 %, priceless 0.26 %; each weapon of a rank harder to get than each of the rank under
	-- it (4.7 %, 1.2 %, 0.57 %, 0.4 %, 0.32 %, 0.05 %).
	tiers = { { 0, 0.6640 }, { 1, 0.2210 }, { 2, 0.0740 }, { 3, 0.0320 }, { 4, 0.0064 }, { 5, 0.0026 } },
	-- Its weapons by rank (0 industrial to 4 covert): { item, pic: its picture (Media/<pic>), tilePic: its tile
	-- (Media/<tile>), en: its English name (while the game does not know it) }
	arms = {
		[0] = {
			{ 25, en = "Worn Shortsword" },
			{ 35, en = "Bent Staff" },
			{ 36, en = "Worn Mace" },
			{ 37, en = "Worn Axe" },
			{ 768, en = "Lumberjack Axe" },
			{ 778, en = "Kobold Excavation Pick" },
			{ 781, en = "Stone Gnoll Hammer" },
			{ 1195, en = "Kobold Mining Shovel" },
			{ 1438, en = "Warrior's Shield" },
			{ 2092, en = "Worn Dagger" },
			{ 2491, en = "Large Axe" },
			{ 2504, en = "Worn Shortbow" },
			{ 2508, en = "Old Blunderbuss" },
			{ 5211, en = "Dusk Wand" },
		},
		[1] = {
			{ 727, en = "Notched Shortsword" },
			{ 753, en = "Dragonmaw Shortsword" },
			{ 789, en = "Stout Battlehammer" },
			{ 863, en = "Gloom Reaper" },
			{ 866, en = "Monk's Staff" },
			{ 886, en = "Black Metal Shortsword" },
			{ 899, en = "Venom Web Fang" },
			{ 911, en = "Ironwood Treebranch" },
			{ 1220, en = "Lupine Axe" },
			{ 1276, en = "Fire Hardened Buckler" },
			{ 1387, en = "Ghoulfang" },
			{ 1608, en = "Skullcrusher Mace" },
			{ 3036, en = "Heavy Shortbow" },
			{ 3078, en = "Naga Heartpiercer" },
			{ 3430, en = "Sniper Rifle" },
			{ 4303, en = "Cranial Thumper" },
			{ 4474, en = "Ravenwood Bow" },
			{ 5248, en = "Flash Wand" },
			{ 19118, en = "Nature's Breath" },
		},
		[2] = {
			{ 754, en = "Shortsword of Vengeance" },
			{ 937, en = "Black Duskwood Staff" },
			{ 1318, en = "Night Reaver" },
			{ 1721, en = "Viking Warhammer" },
			{ 2040, en = "Troll Protector" },
			{ 6469, en = "Venomstrike" },
			{ 6831, en = "Black Menace" },
			{ 7513, en = "Ragefire Wand" },
			{ 9456, en = "Glass Shooter" },
			{ 12790, en = "Arcanite Champion" },
			{ 18372, en = "Blade of the New Moon" },
			{ 22208, en = "Lavastone Hammer" },
			{ 227935, en = "Hammer of the Fallen Thane" },
		},
		[3] = {
			{ 647, en = "Destiny" },
			{ 871, en = "Flurry Axe" },
			{ 873, en = "Staff of Jordan" },
			{ 1168, en = "Skullflame Shield" },
			{ 1982, en = "Nightblade" },
			{ 2163, en = "Shadowblade" },
			{ 2824, en = "Hurricane" },
			{ 236288, en = "The Plague Bearer" },
		},
		[4] = {
			{ 18876, en = "Grand Marshal's Claymore" },
			{ 18877, en = "High Warlord's Greatsword" },
		},
	},
	-- Priceless: its own weapons of legend, none of another case (UI/Crate.lua: CR.WEAPONS, their lines); pic, tilePic: as
	-- its other weapons
	priceless = {
		{ 13262, en = "Ashbringer" },
		{ 17142, en = "Shard of the Defiler" },
		{ 22589, en = "Atiesh, Greatstaff of the Guardian" },
		{ 22736, en = "Andonisus, Reaper of Souls" },
		-- (1.15.3, a player's ticket of November 23: « just pulled this, shouldn't it say Corrupted Ashbringer? », and his
		-- word: « J'ai déjà eu ce bug, il faut VRAIMENT régler ce bug ») a number the game of WoW Forever does not know (the
		-- one of Season of Discovery): its name in each language here (nm, those of the game for the Corrupted Ashbringer),
		-- its icon the one of the item of the game that is it (item: the Corrupted Ashbringer of Naxxramas); UI/CrateCard.lua:
		-- CC.WeaponName, CC.WeaponIcon
		{ 239301, en = "Corrupted Ashbringer", item = 22691, nm = { enUS = "Corrupted Ashbringer", frFR = "Porte-cendres corrompue",
			deDE = "Verderbter Aschenbringer", esES = "Crematoria corrupta", esMX = "Crematoria corrupta",
			ptBR = "A Crematória Corrompida", ruRU = "Оскверненный Испепелитель", koKR = "타락한 파멸의 인도자",
			zhCN = "堕落之灰烬使者", zhTW = "墮落的灰燼使者" } },
	},
}

-- (each weapon its picture and its tile, by its item; its figure, the weapon cut out of its picture, and the light
-- round it, for its titanforged card: Media/ArmsFig<item>, Media/ArmsFigGlow<item>, make_arms_figs.py)
for _, list in pairs(ns.Crates.arms1.arms) do
	for _, a in ipairs(list) do
		a.pic, a.tilePic = "ArmsArt" .. a[1], "ArmsTile" .. a[1]
		a.fig, a.figGlow = "ArmsFig" .. a[1], "ArmsFigGlow" .. a[1]
	end
end
for _, a in ipairs(ns.Crates.arms1.priceless) do
	a.pic, a.tilePic = "ArmsArt" .. a[1], "ArmsTile" .. a[1]
	a.fig, a.figGlow = "ArmsFig" .. a[1], "ArmsFigGlow" .. a[1]
	-- (its film, when it has one)
	if FILMS[a[1]] then
		a.film = Film(a[1], FILMS[a[1]])
	end
	-- (his word of November 18, 20 h 33: « il faut un effet de reflet autour de la carte quand on passe la
	-- souris/inspect ») its reflections, as those of Sulfuras and Thunderfury (Media/ArmsShine<item>1 to 4: the light
	-- from the left, from the right, from above, from below; UI/CrateCard.lua: CC.Shine; make_arms_shine.py)
	a.shine = "ArmsShine" .. a[1]
end

-- (its words in each language, for every texture of the addon that shows them: Core.lua, ns.CaseTexture; this file loads
-- after Data/CratePaladin.lua, which gathered those of the cases before it)
ns.CaseWords = ns.CaseWords or {}
for name, langs in pairs(ns.Crates.arms1.words) do
	ns.CaseWords[name] = langs
end
