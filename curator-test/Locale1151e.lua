-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull

-- (1.15.1) The English of Curator, reworded where a player helped (the ticket of Salogeo, a player of the English
-- client): the keys stay the English words of the code, which the tables of the other languages translate; here, the
-- English shown instead for some of them (enUS, and enGB which reads the same). Then the singular of the points of the
-- talents (UI/Talents.lua), in every language.
local T = ns.LocaleTables
if not T then
	return
end

local EN = {
	-- the booster bar (UI/BoosterBar.lua: its tooltip)
	["The next booster goes to: %s"] = "Next booster pack: %s",
	["A creature that gives experience"] = "Non-trivial creature kill",
	["A step of a quest objective"] = "Quest objective progress",
	["A quest turned in"] = "Quest turn-in",
	["A level gained"] = "Level up",
	["A daily quest of the collector"] = "Curator daily quest",
	["A daily dungeon quest of the collector"] = "Curator daily dungeon quest",
	["A daily PvP quest of the collector"] = "Curator daily PvP quest",
	["Each time it is full: a booster of the album of the place where you are."] =
		"When the bar is full, you get a booster pack of the place you are in.",
	["Each time it is full: a booster of the album chosen for the place (its own by default), 5 a day at most."] =
		"When the bar is full, you get a booster pack of the album chosen for the place (its own by default), 5 a day at most.",
	["Each time it is full: a booster of the album chosen for the place (its own by default), %d a day at most."] =
		"When the bar is full, you get a booster pack of the album chosen for the place (its own by default), %d a day at most.",
	-- the talents (UI/Talents.lua: the page of the specializations)
	["Choose your specialization: it is the one of your whole account. Your first talent point comes with it, then one more with each collector level."] =
		"You can choose a specialization once you reach collector level 5. You start with one talent point and gain one more with every collector level. Your specialization is account-wide.",
	["The choice is for good: changing your specialization later asks for a reconversion contract, paid in rubies (the first one is offered)."] =
		"This choice stays until you change it with a Reconversion Contract, bought with rubies (the first one is free).",
	["Some of its talents"] = "Talent preview",
	["See the tree"] = "Preview tree",
	-- some talents (Talents.lua)
	["Each herb, ore, skin or fish you gather gives %s points to your booster bar of the world (a creature gives 2)."] =
		"Each herb, ore, skin or fish you gather gives %s points to your world booster bar (a creature kill gives 2).",
	["Your chance to find the card of an elite or a rare you defeat: +%s."] =
		"Increases your chance to find the card of an elite or rare you defeat by %s.",
	["The cards found on bosses come thunderforged %s of the time."] =
		"Cards found on bosses have a %s chance of being thunderforged.",
	["Active: mark your target (a creature that has a card): defeat it within %s and your chance to find its card is tripled. Recharges in %s."] =
		"Active: mark your target (a creature that has a card) and defeat it within %s to triple your chance of getting its card. Cooldown: %s.",
	["Each day, a target is named to you: an elite or a rare of a zone of your level whose card you are missing. Defeat it and its card is given to you. The first time: an achievement and a title of prestige."] =
		"Each day, you get a target: an elite or rare creature from a zone of your level whose card you are missing. Defeat it to get its card. The first time: an achievement and a title of prestige.",
	["Once a week, a Price on its Head becomes legendary: the card of your target is given to you for sure when you defeat it (epic at most). The first time: an achievement and a title of prestige."] =
		"Once a week, Price on its Head becomes legendary: the card of your target is guaranteed when you defeat it (up to epic). The first time: an achievement and a title of prestige.",
	["The cards of your boosters give %s more experience, twice as much for an epic card or better."] =
		"Cards from your boosters give %s more experience, doubled for epic cards or better.",
	["Active: bet your next booster: an even chance that it holds two more cards, or two fewer (one for a booster of a dungeon or a raid). Recharges in %s."] =
		"Active: bet your next booster pack for a 50/50 chance to get two more cards or two fewer (one for dungeon and raid boosters). Cooldown: %s.",
	["When a legendary or mythic card comes out of your booster, a %s chance that the whole booster becomes thunderforged."] =
		"When you pull a legendary or mythic card, you have a %s chance to make the whole booster thunderforged.",
	["Each day, spin the wheel: nothing (40 %%), 1 500 rubies (30 %%), a booster of a zone (22 %%), two boosters of a zone (6 %%) or a booster of a dungeon (2 %%). The first time it stops on the booster of a dungeon: an achievement and a title of prestige."] =
		"Once a day, spin the wheel for a prize: nothing (40%%), 1,500 rubies (30%%), a zone booster (22%%), two zone boosters (6%%) or a dungeon booster (2%%). The first time it lands on the dungeon booster: an achievement and a title of prestige.",
	["Each week, your first booster opened has one chance in ten to become a booster of legend: 5 cards epic or better, one of them legendary. The first time: an achievement and a title of prestige."] =
		"Each week, your first opened booster has a 10%% chance to become a legendary booster: 5 cards epic or better, one of them legendary. The first time: an achievement and a title of prestige.",
	-- the cases (UI/Crate.lua, UI/DiscoveryPage.lua)
	["Open the case"] = "Open case",
	-- the singular of the points of the talents
	["Collector level %d: 1 point"] = "Collector level %d: 1 point",
}
T.enUS = T.enUS or {}
for k, v in pairs(EN) do
	T.enUS[k] = v
end
T.enGB = T.enUS

local ONE = {
	frFR = "Niveau de collectionneur %d : 1 point",
	deDE = "Sammlerstufe %d: 1 Punkt",
	esES = "Nivel de coleccionista %d: 1 punto",
	esMX = "Nivel de coleccionista %d: 1 punto",
	ptBR = "Nível de colecionador %d: 1 ponto",
	ruRU = "Уровень коллекционера %d, очков: 1",
	koKR = "수집가 %d 레벨: 1포인트",
	zhCN = "收藏家等级 %d：1 点",
	zhTW = "收藏家等級 %d：1 點",
}
for locale, v in pairs(ONE) do
	if T[locale] then
		T[locale]["Collector level %d: 1 point"] = v
	end
end

-- (1.15.1, his word of November 18) the button of the cards of several boosters that turns over the commons and the
-- uncommons alone (UI/OpenAll.lua), in every language (in English, its key)
local PLAIN = "Reveal commons and uncommons"
local PLAIN_IN = {
	frFR = "Retourner les communes et peu communes",
	deDE = "Gewöhnliche und ungewöhnliche aufdecken",
	esES = "Revelar comunes y poco comunes",
	ptBR = "Revelar comuns e incomuns",
	ruRU = "Открыть обычные и необычные",
	koKR = "일반 및 고급 카드 공개",
	zhCN = "翻开普通和优秀卡牌",
	zhTW = "翻開普通和優秀卡牌",
}
for locale, v in pairs(PLAIN_IN) do
	if T[locale] then
		T[locale][PLAIN] = v
	end
end

-- the line of the fixes in the window of the news of 1.15.1 (UI/Mandatory.lua), in every language
local FIXED = "Fixes: warlock seals no longer vanish at login, no more errors in the dungeons of WoW Forever, and the automatic turning of the cards can be switched off again (in the options too)."
local FIXED_IN = {
	frFR = "Corrections : les sceaux des démonistes ne disparaissent plus à la connexion, plus d'erreur dans les donjons de WoW Forever, et le retournement automatique des cartes se désactive de nouveau (aussi dans les options).",
	deDE = "Behoben: Hexenmeistersiegel verschwinden nicht mehr beim Einloggen, keine Fehler mehr in den Dungeons von WoW Forever, und das automatische Aufdecken lässt sich wieder abschalten (auch in den Optionen).",
	esES = "Correcciones: los sellos de los brujos ya no desaparecen al conectarse, no más errores en las mazmorras de WoW Forever, y la revelación automática de cartas se puede volver a desactivar (también en las opciones).",
	ptBR = "Correções: os selos dos bruxos não somem mais ao entrar, sem erros nas masmorras do WoW Forever, e a revelação automática das cartas pode ser desligada de novo (também nas opções).",
	ruRU = "Исправления: печати чернокнижников больше не исчезают при входе, больше нет ошибок в подземельях WoW Forever, а автоматический переворот карт снова можно отключить (и в настройках).",
	koKR = "수정: 흑마법사 봉인이 접속 시 더 이상 사라지지 않고, WoW Forever 던전 오류가 사라졌으며, 카드 자동 공개를 다시 끌 수 있습니다(설정에서도).",
	zhCN = "修复：术士封印不会再在登录时消失，WoW Forever 地下城不再出错，自动翻开卡牌可以再次关闭（设置中也可以）。",
	zhTW = "修正：術士封印不會再於登入時消失，WoW Forever 地城不再出錯，自動翻開卡牌可以再次關閉（設定中也可以）。",
}
for locale, v in pairs(FIXED_IN) do
	if T[locale] then
		T[locale][FIXED] = v
	end
end

-- (the words of the game already chosen at the end of Locale.lua: chosen again, with the English of here)
if ns.SetLocale and (ns.locale == "enUS" or ns.locale == "enGB") then
	ns.SetLocale(ns.locale)
end
