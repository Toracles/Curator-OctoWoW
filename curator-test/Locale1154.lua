-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull

-- (1.15.4, his words of November 23: « Créer un "Souvenir Packages" ouvrable sans clé ! ») The words of 1.15.4: the
-- souvenir packages of the lives of Hudson (Souvenirs.lua, UI/CrateSouvenir.lua, UI/SouvenirAlbum.lua), their grades, their cards, their contracts,
-- the card of the streamer, the line of a gift code (Gifts.lua). They go into the tables of Locale.lua (English keys; a
-- missing one falls back to English).
local T = ns.LocaleTables

local function Add(locale, words)
	local dst = T and T[locale]
	if not dst then
		return
	end
	for k, v in pairs(words) do
		if dst[k] == nil then
			dst[k] = v
		end
	end
end

local INTRO = "The drops of the lives of Hudson on Twitch: a package of the month of the live, opened without a key. One card in it, titanforged, the date of its live on it."
local NONE = "No souvenir package to open. They come with the drops of the lives of Hudson on Twitch: claim yours on curator-wow.com/drops, then paste its code in the game."
local LENS = "A lenticular card: turn it, or move the mouse over it, and the streamer makes another face."
local TEN = "Ten souvenirs of a grade for one of the next, up to Covert. The new card: of the collection and the live of one of the ten."
local VERSION = "This package holds a collection this version does not know: update Curator."
local GUARD = "Another addon changed your cards this session: reload the game."
local HELP = "/curator souvenirs: your souvenirs in the album; /curator packages: open your souvenir packages"
-- (the lines of its news, UI/Mandatory.lua: N.NEWS)
local NS1 = "Souvenir Packages: the drops of the lives of Hudson on Twitch give a package of the month of the live (its code on curator-wow.com/drops). It opens as a case, without a key: its souvenir case of black lacquer and gold, its band of cards that rolls and stops on one, titanforged, the date of its live on it."
local NS2 = "Six grades, from Consumer to Covert, from the collections Hudson chooses each month; in every package, in Covert, the card of the streamer, whose face changes as you turn it."
local NS4 = "Your packages wait in the Inventory; your souvenirs have their tab in the album, next to Cases: /curator souvenirs."
-- (November 24, 0 h 20: the bonus roll of a package, UI/CrateSouvenir.lua)
local NS5 = "Bonus roll: at the end of each package, beside its card, a reel rolls: 6 500 to 68 000 rubies (80 %), a buff of rubies of +150 to +400 % for 1 to 4 hours of play (19 %), or a buff of luck in the boosters and the cases of +150 to +400 % for 1 to 4 hours, on 10 to 40 of them (1 %)."
-- (November 24, 1 h 27: the souvenirs that go, Trade.lua, Market.lua)
local NS6 = "The souvenirs go everywhere: their cards and their packages not opened are traded between players and sold at the Exchange, with no price of reference: their seller sets it."
ns.NEWS_1154 = { NS1, NS2, NS4, NS5, NS6 }

Add("frFR", {
	["1 package to open"] = "1 paquet à ouvrir",
	["%d packages to open"] = "%d paquets à ouvrir",
	["Click: open them."] = "Clic : les ouvrir.",
	["Open my souvenir packages"] = "Ouvrir mes paquets souvenir",
	["%s %d"] = "%s %d",
	["January"] = "Janvier", ["February"] = "Février", ["March"] = "Mars", ["April"] = "Avril", ["May"] = "Mai",
	["June"] = "Juin", ["July"] = "Juillet", ["August"] = "Août", ["September"] = "Septembre", ["October"] = "Octobre",
	["November"] = "Novembre", ["December"] = "Décembre",
	["Consumer"] = "Commun",
	["Streamer"] = "Streameur",
	["Hudson, the streamer"] = "Hudson, le streameur",
	["Souvenir Package · %s"] = "Paquet souvenir · %s",
	["Souvenir Packages"] = "Paquets souvenir",
	[INTRO] = "Les drops des lives de Hudson sur Twitch : un paquet du mois du live, ouvert sans clé. Une carte dedans, forgée par les Titans, la date de son live dessus.",
	["Packages"] = "Paquets",
	["Souvenirs"] = "Souvenirs",
	["Packages (%d)"] = "Paquets (%d)",
	["Souvenirs (%d)"] = "Souvenirs (%d)",
	[NONE] = "Aucun paquet souvenir à ouvrir. Ils viennent avec les drops des lives de Hudson sur Twitch : réclame les tiens sur curator-wow.com/drops, puis colle leur code dans le jeu.",
	["Its collections"] = "Ses collections",
	["What it can give"] = "Ce qu'il peut donner",
	["No key needed."] = "Pas besoin de clé.",
	["The live of %s"] = "Le live du %s",
	["Souvenir of the live of %s · %d to open"] = "Souvenir du live du %s · %d à ouvrir",
	["The card of the streamer, Hudson (Covert)"] = "La carte du streameur, Hudson (Secret)",
	["none"] = "aucune",
	["Souvenir of the live of %s"] = "Souvenir du live du %s",
	["From a souvenir package"] = "D'un paquet souvenir",
	["No souvenir yet: open a souvenir package."] = "Aucun souvenir pour l'instant : ouvre un paquet souvenir.",
	["None of this grade."] = "Aucun de ce grade.",
	["Collection: %s"] = "Collection : %s",
	[LENS] = "Une carte lenticulaire : tourne-la, ou passe la souris dessus, et le streameur fait une autre tête.",
	["Drag it to turn it; the wheel brings it closer."] = "Fais-la glisser pour la tourner ; la molette la rapproche.",
	[TEN] = "Dix souvenirs d'un grade pour un du grade suivant, jusqu'à Secret. La nouvelle carte : de la collection et du live de l'une des dix.",
	["Empty it"] = "Vider",
	["Fill it"] = "Remplir",
	["A Covert souvenir is the finest: no contract takes it."] = "Un souvenir Secret est le plus beau : aucun contrat ne le prend.",
	["A contract takes ten souvenirs of one grade."] = "Un contrat prend dix souvenirs d'un même grade.",
	["It gives a %s souvenir:"] = "Il donne un souvenir %s :",
	["These ten cannot make a contract."] = "Ces dix-là ne peuvent pas faire un contrat.",
	["%d / %d souvenirs"] = "%d / %d souvenirs",
	["No souvenir to put in a contract here."] = "Aucun souvenir à mettre dans un contrat ici.",
	["Contract signed"] = "Contrat signé",
	["Curator is closed for now."] = "Curator est fermé pour le moment.",
	["A reroll opens no package: open it on your main."] = "Un reroll n'ouvre aucun paquet : ouvre-le sur ton main.",
	["Your souvenirs are full: sign a contract first."] = "Tes souvenirs sont pleins : signe d'abord un contrat.",
	[VERSION] = "Ce paquet contient une collection que cette version ne connaît pas : mets Curator à jour.",
	[GUARD] = "Un autre addon a changé tes cartes pendant cette session : recharge le jeu.",
	["No such package."] = "Ce paquet n'existe pas.",
	["It cannot be opened now."] = "Il ne peut pas être ouvert maintenant.",
	[HELP] = "/curator souvenirs : tes souvenirs dans l'album ; /curator paquets : ouvrir tes paquets souvenir",
	["%s (the live of %s)"] = "%s (le live du %s)",
	["%s x%d (the live of %s)"] = "%s x%d (le live du %s)",
	[NS1] = "Paquets souvenir : les drops des lives de Hudson sur Twitch donnent un paquet du mois du live (son code sur curator-wow.com/drops). Il s'ouvre comme une caisse, sans clé : sa caisse souvenir de laque noire et d'or, sa bande de cartes qui défile et s'arrête sur une, forgée par les Titans, la date de son live dessus.",
	[NS2] = "Six grades, de Commun à Secret, tirés des collections que Hudson choisit chaque mois ; dans chaque paquet, en Secret, la carte du streameur, dont le visage change quand tu la tournes.",
	[NS4] = "Tes paquets t'attendent dans l'Inventaire ; tes souvenirs ont leur onglet dans l'album, à côté des Caisses : /curator souvenirs.",
})

Add("deDE", {
	["1 package to open"] = "1 Paket zu öffnen",
	["%d packages to open"] = "%d Pakete zu öffnen",
	["Click: open them."] = "Klick: sie öffnen.",
	["Open my souvenir packages"] = "Meine Souvenirpakete öffnen",
	["%s %d"] = "%s %d",
	["January"] = "Januar", ["February"] = "Februar", ["March"] = "März", ["April"] = "April", ["May"] = "Mai",
	["June"] = "Juni", ["July"] = "Juli", ["August"] = "August", ["September"] = "September", ["October"] = "Oktober",
	["November"] = "November", ["December"] = "Dezember",
	["Consumer"] = "Verbraucher",
	["Streamer"] = "Streamer",
	["Hudson, the streamer"] = "Hudson, der Streamer",
	["Souvenir Package · %s"] = "Souvenirpaket · %s",
	["Souvenir Packages"] = "Souvenirpakete",
	[INTRO] = "Die Drops der Livestreams von Hudson auf Twitch: ein Paket des Monats des Livestreams, ohne Schlüssel geöffnet. Darin eine Karte, von den Titanen geschmiedet, mit dem Datum ihres Livestreams.",
	["Packages"] = "Pakete",
	["Souvenirs"] = "Souvenirs",
	["Packages (%d)"] = "Pakete (%d)",
	["Souvenirs (%d)"] = "Souvenirs (%d)",
	[NONE] = "Kein Souvenirpaket zu öffnen. Sie kommen mit den Drops der Livestreams von Hudson auf Twitch: Hol dir deine auf curator-wow.com/drops und füge ihren Code im Spiel ein.",
	["Its collections"] = "Seine Sammlungen",
	["What it can give"] = "Was es geben kann",
	["No key needed."] = "Kein Schlüssel nötig.",
	["The live of %s"] = "Livestream vom %s",
	["Souvenir of the live of %s · %d to open"] = "Souvenir des Livestreams vom %s · %d zu öffnen",
	["The card of the streamer, Hudson (Covert)"] = "Die Karte des Streamers, Hudson (Verdeckt)",
	["none"] = "keine",
	["Souvenir of the live of %s"] = "Souvenir des Livestreams vom %s",
	["From a souvenir package"] = "Aus einem Souvenirpaket",
	["No souvenir yet: open a souvenir package."] = "Noch kein Souvenir: Öffne ein Souvenirpaket.",
	["None of this grade."] = "Keins dieser Stufe.",
	["Collection: %s"] = "Sammlung: %s",
	[LENS] = "Eine Wackelbildkarte: Dreh sie oder fahr mit der Maus darüber, und der Streamer zieht ein anderes Gesicht.",
	["Drag it to turn it; the wheel brings it closer."] = "Zieh sie, um sie zu drehen; das Mausrad bringt sie näher.",
	[TEN] = "Zehn Souvenirs einer Stufe für eines der nächsten, bis Verdeckt. Die neue Karte: aus der Sammlung und dem Livestream einer der zehn.",
	["Empty it"] = "Leeren",
	["Fill it"] = "Füllen",
	["A Covert souvenir is the finest: no contract takes it."] = "Ein verdecktes Souvenir ist das feinste: Kein Vertrag nimmt es.",
	["A contract takes ten souvenirs of one grade."] = "Ein Vertrag nimmt zehn Souvenirs derselben Stufe.",
	["It gives a %s souvenir:"] = "Er ergibt ein Souvenir der Stufe %s:",
	["These ten cannot make a contract."] = "Diese zehn ergeben keinen Vertrag.",
	["%d / %d souvenirs"] = "%d / %d Souvenirs",
	["No souvenir to put in a contract here."] = "Hier gibt es kein Souvenir für einen Vertrag.",
	["Contract signed"] = "Vertrag unterzeichnet",
	["Curator is closed for now."] = "Curator ist vorerst geschlossen.",
	["A reroll opens no package: open it on your main."] = "Ein Reroll öffnet kein Paket: Öffne es auf deinem Hauptcharakter.",
	["Your souvenirs are full: sign a contract first."] = "Deine Souvenirs sind voll: Unterzeichne zuerst einen Vertrag.",
	[VERSION] = "Dieses Paket enthält eine Sammlung, die diese Version nicht kennt: Aktualisiere Curator.",
	[GUARD] = "Ein anderes Addon hat deine Karten in dieser Sitzung geändert: Lade das Spiel neu.",
	["No such package."] = "Dieses Paket gibt es nicht.",
	["It cannot be opened now."] = "Es kann jetzt nicht geöffnet werden.",
	[HELP] = "/curator souvenirs: deine Souvenirs im Album; /curator packages: deine Souvenirpakete öffnen",
	["%s (the live of %s)"] = "%s (Livestream vom %s)",
	["%s x%d (the live of %s)"] = "%s x%d (Livestream vom %s)",
	[NS1] = "Souvenirpakete: Die Drops der Livestreams von Hudson auf Twitch geben ein Paket des Monats des Livestreams (sein Code auf curator-wow.com/drops). Es öffnet sich wie eine Kiste, ohne Schlüssel: seine Souvenirkiste aus schwarzem Lack und Gold, sein Kartenband, das rollt und bei einer anhält, von den Titanen geschmiedet, mit dem Datum ihres Livestreams.",
	[NS2] = "Sechs Stufen, von Verbraucher bis Verdeckt, aus den Sammlungen, die Hudson jeden Monat wählt; in jedem Paket, als Verdeckt, die Karte des Streamers, dessen Gesicht sich ändert, wenn du sie drehst.",
	[NS4] = "Deine Pakete warten im Inventar; deine Souvenirs haben ihren Reiter im Album, neben den Kisten: /curator souvenirs.",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["1 package to open"] = "1 paquete por abrir",
		["%d packages to open"] = "%d paquetes por abrir",
		["Click: open them."] = "Clic: abrirlos.",
		["Open my souvenir packages"] = "Abrir mis paquetes de recuerdo",
		["%s %d"] = "%s de %d",
		["January"] = "Enero", ["February"] = "Febrero", ["March"] = "Marzo", ["April"] = "Abril", ["May"] = "Mayo",
		["June"] = "Junio", ["July"] = "Julio", ["August"] = "Agosto", ["September"] = "Septiembre", ["October"] = "Octubre",
		["November"] = "Noviembre", ["December"] = "Diciembre",
		["Consumer"] = "Consumo",
		["Streamer"] = "Streamer",
		["Hudson, the streamer"] = "Hudson, el streamer",
		["Souvenir Package · %s"] = "Paquete de recuerdo · %s",
		["Souvenir Packages"] = "Paquetes de recuerdo",
		[INTRO] = "Los drops de los directos de Hudson en Twitch: un paquete del mes del directo, que se abre sin llave. Dentro, una carta forjada por los titanes, con la fecha de su directo.",
		["Packages"] = "Paquetes",
		["Souvenirs"] = "Recuerdos",
		["Packages (%d)"] = "Paquetes (%d)",
		["Souvenirs (%d)"] = "Recuerdos (%d)",
		[NONE] = "Ningún paquete de recuerdo por abrir. Llegan con los drops de los directos de Hudson en Twitch: reclama los tuyos en curator-wow.com/drops y pega su código en el juego.",
		["Its collections"] = "Sus colecciones",
		["What it can give"] = "Lo que puede dar",
		["No key needed."] = "No hace falta llave.",
		["The live of %s"] = "El directo del %s",
		["Souvenir of the live of %s · %d to open"] = "Recuerdo del directo del %s · %d por abrir",
		["The card of the streamer, Hudson (Covert)"] = "La carta del streamer, Hudson (Encubierto)",
		["none"] = "ninguna",
		["Souvenir of the live of %s"] = "Recuerdo del directo del %s",
		["From a souvenir package"] = "De un paquete de recuerdo",
		["No souvenir yet: open a souvenir package."] = "Aún no tienes recuerdos: abre un paquete de recuerdo.",
		["None of this grade."] = "Ninguno de este grado.",
		["Collection: %s"] = "Colección: %s",
		[LENS] = "Una carta lenticular: gírala, o pasa el ratón por encima, y el streamer pone otra cara.",
		["Drag it to turn it; the wheel brings it closer."] = "Arrástrala para girarla; la rueda la acerca.",
		[TEN] = "Diez recuerdos de un grado por uno del siguiente, hasta Encubierto. La carta nueva: de la colección y del directo de uno de los diez.",
		["Empty it"] = "Vaciar",
		["Fill it"] = "Llenar",
		["A Covert souvenir is the finest: no contract takes it."] = "Un recuerdo Encubierto es el mejor: ningún contrato lo acepta.",
		["A contract takes ten souvenirs of one grade."] = "Un contrato acepta diez recuerdos de un mismo grado.",
		["It gives a %s souvenir:"] = "Da un recuerdo %s:",
		["These ten cannot make a contract."] = "Estos diez no pueden formar un contrato.",
		["%d / %d souvenirs"] = "%d / %d recuerdos",
		["No souvenir to put in a contract here."] = "Aquí no hay ningún recuerdo para un contrato.",
		["Contract signed"] = "Contrato firmado",
		["Curator is closed for now."] = "Curator está cerrado por ahora.",
		["A reroll opens no package: open it on your main."] = "Un reroll no abre paquetes: ábrelo con tu personaje principal.",
		["Your souvenirs are full: sign a contract first."] = "Tus recuerdos están llenos: firma primero un contrato.",
		[VERSION] = "Este paquete contiene una colección que esta versión no conoce: actualiza Curator.",
		[GUARD] = "Otro addon ha cambiado tus cartas en esta sesión: recarga el juego.",
		["No such package."] = "Ese paquete no existe.",
		["It cannot be opened now."] = "No se puede abrir ahora.",
		[HELP] = "/curator souvenirs: tus recuerdos en el álbum; /curator packages: abrir tus paquetes de recuerdo",
		["%s (the live of %s)"] = "%s (el directo del %s)",
		["%s x%d (the live of %s)"] = "%s x%d (el directo del %s)",
		[NS1] = "Paquetes de recuerdo: los drops de los directos de Hudson en Twitch dan un paquete del mes del directo (su código en curator-wow.com/drops). Se abre como una caja, sin llave: su caja de recuerdo de laca negra y oro, su cinta de cartas que gira y se detiene en una, forjada por los titanes, con la fecha de su directo.",
		[NS2] = "Seis grados, de Consumo a Encubierto, de las colecciones que Hudson elige cada mes; en cada paquete, en Encubierto, la carta del streamer, cuya cara cambia al girarla.",
		[NS4] = "Tus paquetes te esperan en el Inventario; tus recuerdos tienen su pestaña en el álbum, junto a las Cajas: /curator souvenirs.",
	})
end

Add("ptBR", {
	["1 package to open"] = "1 pacote para abrir",
	["%d packages to open"] = "%d pacotes para abrir",
	["Click: open them."] = "Clique: abri-los.",
	["Open my souvenir packages"] = "Abrir meus pacotes de lembrança",
	["%s %d"] = "%s de %d",
	["January"] = "Janeiro", ["February"] = "Fevereiro", ["March"] = "Março", ["April"] = "Abril", ["May"] = "Maio",
	["June"] = "Junho", ["July"] = "Julho", ["August"] = "Agosto", ["September"] = "Setembro", ["October"] = "Outubro",
	["November"] = "Novembro", ["December"] = "Dezembro",
	["Consumer"] = "Consumidor",
	["Streamer"] = "Streamer",
	["Hudson, the streamer"] = "Hudson, o streamer",
	["Souvenir Package · %s"] = "Pacote de lembrança · %s",
	["Souvenir Packages"] = "Pacotes de lembrança",
	[INTRO] = "Os drops das lives do Hudson na Twitch: um pacote do mês da live, aberto sem chave. Dentro, uma carta forjada pelos titãs, com a data da live.",
	["Packages"] = "Pacotes",
	["Souvenirs"] = "Lembranças",
	["Packages (%d)"] = "Pacotes (%d)",
	["Souvenirs (%d)"] = "Lembranças (%d)",
	[NONE] = "Nenhum pacote de lembrança para abrir. Eles vêm com os drops das lives do Hudson na Twitch: resgate os seus em curator-wow.com/drops e cole o código no jogo.",
	["Its collections"] = "Suas coleções",
	["What it can give"] = "O que ele pode dar",
	["No key needed."] = "Não precisa de chave.",
	["The live of %s"] = "A live de %s",
	["Souvenir of the live of %s · %d to open"] = "Lembrança da live de %s · %d para abrir",
	["The card of the streamer, Hudson (Covert)"] = "A carta do streamer, Hudson (Secreto)",
	["none"] = "nenhuma",
	["Souvenir of the live of %s"] = "Lembrança da live de %s",
	["From a souvenir package"] = "De um pacote de lembrança",
	["No souvenir yet: open a souvenir package."] = "Nenhuma lembrança ainda: abra um pacote de lembrança.",
	["None of this grade."] = "Nenhuma desse grau.",
	["Collection: %s"] = "Coleção: %s",
	[LENS] = "Uma carta lenticular: gire-a, ou passe o mouse sobre ela, e o streamer faz outra cara.",
	["Drag it to turn it; the wheel brings it closer."] = "Arraste-a para girá-la; a rodinha do mouse a aproxima.",
	[TEN] = "Dez lembranças de um grau por uma do grau seguinte, até Secreto. A carta nova: da coleção e da live de uma das dez.",
	["Empty it"] = "Esvaziar",
	["Fill it"] = "Preencher",
	["A Covert souvenir is the finest: no contract takes it."] = "Uma lembrança Secreta é a melhor: nenhum contrato a aceita.",
	["A contract takes ten souvenirs of one grade."] = "Um contrato aceita dez lembranças de um mesmo grau.",
	["It gives a %s souvenir:"] = "Ele dá uma lembrança %s:",
	["These ten cannot make a contract."] = "Estas dez não podem formar um contrato.",
	["%d / %d souvenirs"] = "%d / %d lembranças",
	["No souvenir to put in a contract here."] = "Nenhuma lembrança para colocar num contrato aqui.",
	["Contract signed"] = "Contrato assinado",
	["Curator is closed for now."] = "O Curator está fechado por enquanto.",
	["A reroll opens no package: open it on your main."] = "Um reroll não abre pacotes: abra-o no seu personagem principal.",
	["Your souvenirs are full: sign a contract first."] = "Suas lembranças estão cheias: assine um contrato primeiro.",
	[VERSION] = "Este pacote contém uma coleção que esta versão não conhece: atualize o Curator.",
	[GUARD] = "Outro addon mudou suas cartas nesta sessão: recarregue o jogo.",
	["No such package."] = "Esse pacote não existe.",
	["It cannot be opened now."] = "Não pode ser aberto agora.",
	[HELP] = "/curator souvenirs: suas lembranças no álbum; /curator packages: abrir seus pacotes de lembrança",
	["%s (the live of %s)"] = "%s (a live de %s)",
	["%s x%d (the live of %s)"] = "%s x%d (a live de %s)",
	[NS1] = "Pacotes de lembrança: os drops das lives do Hudson na Twitch dão um pacote do mês da live (seu código em curator-wow.com/drops). Ele abre como uma caixa, sem chave: sua caixa de lembrança de laca preta e ouro, sua faixa de cartas que gira e para em uma, forjada pelos titãs, com a data da live.",
	[NS2] = "Seis graus, de Consumidor a Secreto, das coleções que o Hudson escolhe a cada mês; em cada pacote, em Secreto, a carta do streamer, cuja cara muda quando você a gira.",
	[NS4] = "Seus pacotes esperam no Inventário; suas lembranças têm sua aba no álbum, ao lado das Caixas: /curator souvenirs.",
})

Add("ruRU", {
	["1 package to open"] = "1 набор для открытия",
	["%d packages to open"] = "Наборов для открытия: %d",
	["Click: open them."] = "Щелчок: открыть их.",
	["Open my souvenir packages"] = "Открыть мои сувенирные наборы",
	["%s %d"] = "%s %d",
	["January"] = "Январь", ["February"] = "Февраль", ["March"] = "Март", ["April"] = "Апрель", ["May"] = "Май",
	["June"] = "Июнь", ["July"] = "Июль", ["August"] = "Август", ["September"] = "Сентябрь", ["October"] = "Октябрь",
	["November"] = "Ноябрь", ["December"] = "Декабрь",
	["Consumer"] = "Ширпотреб",
	["Streamer"] = "Стример",
	["Hudson, the streamer"] = "Hudson, стример",
	["Souvenir Package · %s"] = "Сувенирный набор · %s",
	["Souvenir Packages"] = "Сувенирные наборы",
	[INTRO] = "Дропы стримов Hudson на Twitch: набор месяца стрима, открывается без ключа. Внутри одна карта, выкованная титанами, с датой её стрима.",
	["Packages"] = "Наборы",
	["Souvenirs"] = "Сувениры",
	["Packages (%d)"] = "Наборы (%d)",
	["Souvenirs (%d)"] = "Сувениры (%d)",
	[NONE] = "Нет сувенирных наборов для открытия. Они приходят с дропами стримов Hudson на Twitch: забери свои на curator-wow.com/drops и вставь их код в игре.",
	["Its collections"] = "Его коллекции",
	["What it can give"] = "Что он может дать",
	["No key needed."] = "Ключ не нужен.",
	["The live of %s"] = "Стрим от %s",
	["Souvenir of the live of %s · %d to open"] = "Сувенир стрима от %s · открыть: %d",
	["The card of the streamer, Hudson (Covert)"] = "Карта стримера, Hudson (Тайное)",
	["none"] = "нет",
	["Souvenir of the live of %s"] = "Сувенир стрима от %s",
	["From a souvenir package"] = "Из сувенирного набора",
	["No souvenir yet: open a souvenir package."] = "Сувениров пока нет: открой сувенирный набор.",
	["None of this grade."] = "Нет карт этого класса.",
	["Collection: %s"] = "Коллекция: %s",
	[LENS] = "Лентикулярная карта: поверни её или проведи по ней мышью, и стример состроит другую рожицу.",
	["Drag it to turn it; the wheel brings it closer."] = "Перетащи, чтобы повернуть; колесо мыши приближает.",
	[TEN] = "Десять сувениров одного класса за один следующего, вплоть до Тайного. Новая карта: из коллекции и стрима одного из десяти.",
	["Empty it"] = "Очистить",
	["Fill it"] = "Заполнить",
	["A Covert souvenir is the finest: no contract takes it."] = "Тайный сувенир лучший: ни один контракт его не берёт.",
	["A contract takes ten souvenirs of one grade."] = "Контракт берёт десять сувениров одного класса.",
	["It gives a %s souvenir:"] = "Он даёт сувенир класса %s:",
	["These ten cannot make a contract."] = "Эти десять не могут составить контракт.",
	["%d / %d souvenirs"] = "%d / %d сувениров",
	["No souvenir to put in a contract here."] = "Здесь нет сувениров для контракта.",
	["Contract signed"] = "Контракт подписан",
	["Curator is closed for now."] = "Curator пока закрыт.",
	["A reroll opens no package: open it on your main."] = "Реролл не открывает наборы: открой его на основном персонаже.",
	["Your souvenirs are full: sign a contract first."] = "Сувениров слишком много: сначала подпиши контракт.",
	[VERSION] = "В этом наборе коллекция, которую эта версия не знает: обнови Curator.",
	[GUARD] = "Другой аддон изменил твои карты в этой сессии: перезагрузи игру.",
	["No such package."] = "Такого набора нет.",
	["It cannot be opened now."] = "Сейчас его нельзя открыть.",
	[HELP] = "/curator souvenirs: твои сувениры в альбоме; /curator packages: открыть сувенирные наборы",
	["%s (the live of %s)"] = "%s (стрим от %s)",
	["%s x%d (the live of %s)"] = "%s x%d (стрим от %s)",
	[NS1] = "Сувенирные наборы: дропы стримов Hudson на Twitch дают набор месяца стрима (его код на curator-wow.com/drops). Он открывается как ящик, без ключа: сувенирный ящик из чёрного лака и золота, лента карт, которая крутится и останавливается на одной, выкованной титанами, с датой её стрима.",
	[NS2] = "Шесть классов, от Ширпотреба до Тайного, из коллекций, которые Hudson выбирает каждый месяц; в каждом наборе, среди Тайных, карта стримера: поверни её, и он сменит выражение лица.",
	[NS4] = "Твои наборы ждут в Инвентаре; у твоих сувениров своя вкладка в альбоме, рядом с Ящиками: /curator souvenirs.",
})

Add("koKR", {
	["1 package to open"] = "열 패키지 1개",
	["%d packages to open"] = "열 패키지 %d개",
	["Click: open them."] = "클릭: 열기.",
	["Open my souvenir packages"] = "기념품 패키지 열기",
	["%s %d"] = "%s %d",
	["January"] = "1월", ["February"] = "2월", ["March"] = "3월", ["April"] = "4월", ["May"] = "5월", ["June"] = "6월",
	["July"] = "7월", ["August"] = "8월", ["September"] = "9월", ["October"] = "10월", ["November"] = "11월", ["December"] = "12월",
	["Consumer"] = "일반",
	["Streamer"] = "스트리머",
	["Hudson, the streamer"] = "스트리머 Hudson",
	["Souvenir Package · %s"] = "기념품 패키지 · %s",
	["Souvenir Packages"] = "기념품 패키지",
	[INTRO] = "Twitch에서 Hudson 방송의 드롭: 방송한 달의 패키지로, 열쇠 없이 엽니다. 안에는 티탄벼림 카드 한 장이 있고, 방송 날짜가 새겨져 있습니다.",
	["Packages"] = "패키지",
	["Souvenirs"] = "기념품",
	["Packages (%d)"] = "패키지 (%d)",
	["Souvenirs (%d)"] = "기념품 (%d)",
	[NONE] = "열 기념품 패키지가 없습니다. Twitch에서 Hudson 방송의 드롭으로 받을 수 있습니다: curator-wow.com/drops에서 받은 뒤 게임에 코드를 붙여넣으세요.",
	["Its collections"] = "수집품",
	["What it can give"] = "나올 수 있는 것",
	["No key needed."] = "열쇠가 필요 없습니다.",
	["The live of %s"] = "%s 방송",
	["Souvenir of the live of %s · %d to open"] = "%s 방송의 기념품 · 열 수 있는 패키지: %d",
	["The card of the streamer, Hudson (Covert)"] = "스트리머 카드, Hudson (은밀)",
	["none"] = "없음",
	["Souvenir of the live of %s"] = "%s 방송의 기념품",
	["From a souvenir package"] = "기념품 패키지에서",
	["No souvenir yet: open a souvenir package."] = "아직 기념품이 없습니다: 기념품 패키지를 여세요.",
	["None of this grade."] = "이 등급의 카드가 없습니다.",
	["Collection: %s"] = "수집품: %s",
	[LENS] = "렌티큘러 카드: 돌리거나 마우스를 올리면 스트리머가 다른 표정을 짓습니다.",
	["Drag it to turn it; the wheel brings it closer."] = "끌어서 돌리고, 휠로 가까이 봅니다.",
	[TEN] = "같은 등급의 기념품 10장으로 다음 등급 1장을 얻습니다 (은밀까지). 새 카드는 10장 중 한 장의 수집품과 방송을 따릅니다.",
	["Empty it"] = "비우기",
	["Fill it"] = "채우기",
	["A Covert souvenir is the finest: no contract takes it."] = "은밀 기념품은 최고 등급입니다: 어떤 계약에도 넣을 수 없습니다.",
	["A contract takes ten souvenirs of one grade."] = "계약에는 같은 등급의 기념품 10장이 필요합니다.",
	["It gives a %s souvenir:"] = "%s 기념품을 줍니다:",
	["These ten cannot make a contract."] = "이 10장으로는 계약할 수 없습니다.",
	["%d / %d souvenirs"] = "기념품 %d / %d",
	["No souvenir to put in a contract here."] = "계약에 넣을 기념품이 없습니다.",
	["Contract signed"] = "계약 체결",
	["Curator is closed for now."] = "Curator가 잠시 닫혀 있습니다.",
	["A reroll opens no package: open it on your main."] = "부캐릭터는 패키지를 열 수 없습니다: 본캐릭터로 여세요.",
	["Your souvenirs are full: sign a contract first."] = "기념품이 가득 찼습니다: 먼저 계약을 체결하세요.",
	[VERSION] = "이 패키지에는 이 버전이 모르는 수집품이 있습니다: Curator를 업데이트하세요.",
	[GUARD] = "이번 세션에 다른 애드온이 카드를 바꿨습니다: 게임을 다시 불러오세요.",
	["No such package."] = "그런 패키지가 없습니다.",
	["It cannot be opened now."] = "지금은 열 수 없습니다.",
	[HELP] = "/curator souvenirs: 앨범의 기념품; /curator packages: 기념품 패키지 열기",
	["%s (the live of %s)"] = "%s (%s 방송)",
	["%s x%d (the live of %s)"] = "%s x%d (%s 방송)",
	[NS1] = "기념품 패키지: Twitch에서 Hudson 방송의 드롭으로 방송한 달의 패키지를 받습니다(코드는 curator-wow.com/drops). 상자처럼 열쇠 없이 열립니다: 검은 옻칠과 금으로 된 기념품 상자, 돌아가다 한 장에서 멈추는 카드 띠, 티탄벼림 카드에 방송 날짜가 새겨져 있습니다.",
	[NS2] = "일반부터 은밀까지 여섯 등급이 Hudson이 매달 고르는 수집품에서 나옵니다. 모든 패키지의 은밀 등급에는 스트리머 카드가 있으며, 돌리면 표정이 바뀝니다.",
	[NS4] = "패키지는 보관함에서 기다립니다. 기념품은 앨범의 상자 옆 탭에 있습니다: /curator souvenirs.",
})

Add("zhCN", {
	["1 package to open"] = "待打开 1 个卡包",
	["%d packages to open"] = "待打开 %d 个卡包",
	["Click: open them."] = "点击：打开。",
	["Open my souvenir packages"] = "打开我的纪念品包",
	["%s %d"] = "%s %d",
	["January"] = "1月", ["February"] = "2月", ["March"] = "3月", ["April"] = "4月", ["May"] = "5月", ["June"] = "6月",
	["July"] = "7月", ["August"] = "8月", ["September"] = "9月", ["October"] = "10月", ["November"] = "11月", ["December"] = "12月",
	["Consumer"] = "消费级",
	["Streamer"] = "主播",
	["Hudson, the streamer"] = "主播 Hudson",
	["Souvenir Package · %s"] = "纪念品包 · %s",
	["Souvenir Packages"] = "纪念品包",
	[INTRO] = "Hudson 在 Twitch 直播的掉落：直播当月的纪念品包，无需钥匙即可打开。内含一张泰坦锻造卡牌，印有直播日期。",
	["Packages"] = "卡包",
	["Souvenirs"] = "纪念品",
	["Packages (%d)"] = "卡包 (%d)",
	["Souvenirs (%d)"] = "纪念品 (%d)",
	[NONE] = "没有可打开的纪念品包。它们来自 Hudson 在 Twitch 直播的掉落：在 curator-wow.com/drops 领取后，把代码粘贴到游戏中。",
	["Its collections"] = "包含的收藏",
	["What it can give"] = "可能获得",
	["No key needed."] = "无需钥匙。",
	["The live of %s"] = "%s 的直播",
	["Souvenir of the live of %s · %d to open"] = "%s 的直播纪念 · 待打开 %d 个",
	["The card of the streamer, Hudson (Covert)"] = "主播卡牌 Hudson（隐秘）",
	["none"] = "无",
	["Souvenir of the live of %s"] = "%s 的直播纪念",
	["From a souvenir package"] = "来自纪念品包",
	["No souvenir yet: open a souvenir package."] = "还没有纪念品：打开一个纪念品包吧。",
	["None of this grade."] = "没有该品级的卡牌。",
	["Collection: %s"] = "收藏：%s",
	[LENS] = "光栅卡：转动它或把鼠标移到上面，主播会换一个表情。",
	["Drag it to turn it; the wheel brings it closer."] = "拖动以转动，滚轮可拉近。",
	[TEN] = "十张同品级的纪念品换一张更高品级的，最高至隐秘。新卡牌来自十张之一的收藏和直播。",
	["Empty it"] = "清空",
	["Fill it"] = "填满",
	["A Covert souvenir is the finest: no contract takes it."] = "隐秘纪念品已是最高品级：任何合约都不接受。",
	["A contract takes ten souvenirs of one grade."] = "合约需要十张同品级的纪念品。",
	["It gives a %s souvenir:"] = "将获得一张%s纪念品：",
	["These ten cannot make a contract."] = "这十张无法组成合约。",
	["%d / %d souvenirs"] = "%d / %d 张纪念品",
	["No souvenir to put in a contract here."] = "这里没有可放入合约的纪念品。",
	["Contract signed"] = "合约已签署",
	["Curator is closed for now."] = "Curator 暂时关闭。",
	["A reroll opens no package: open it on your main."] = "小号无法打开卡包：请用主角色打开。",
	["Your souvenirs are full: sign a contract first."] = "纪念品已满：请先签署合约。",
	[VERSION] = "此卡包含有当前版本不认识的收藏：请更新 Curator。",
	[GUARD] = "本次会话中另一个插件修改了你的卡牌：请重新载入游戏。",
	["No such package."] = "没有这个卡包。",
	["It cannot be opened now."] = "现在无法打开。",
	[HELP] = "/curator souvenirs：相册中的纪念品；/curator packages：打开你的纪念品包",
	["%s (the live of %s)"] = "%s（%s 的直播）",
	["%s x%d (the live of %s)"] = "%s x%d（%s 的直播）",
	[NS1] = "纪念品包：Hudson 在 Twitch 直播的掉落会给出直播当月的纪念品包（代码在 curator-wow.com/drops 领取）。它像箱子一样无需钥匙打开：黑漆描金的纪念品箱，卡牌带滚动后停在一张上：泰坦锻造，印有直播日期。",
	[NS2] = "从消费级到隐秘共六个品级，来自 Hudson 每月挑选的收藏；每个包的隐秘品级中都有主播卡牌，转动它会换一个表情。",
	[NS4] = "你的纪念品包在库存中等你；你的纪念品在相册中有自己的标签页，就在箱子旁边：/curator souvenirs。",
})

Add("zhTW", {
	["1 package to open"] = "待打開 1 個卡包",
	["%d packages to open"] = "待打開 %d 個卡包",
	["Click: open them."] = "點擊：打開。",
	["Open my souvenir packages"] = "打開我的紀念品包",
	["%s %d"] = "%s %d",
	["January"] = "1月", ["February"] = "2月", ["March"] = "3月", ["April"] = "4月", ["May"] = "5月", ["June"] = "6月",
	["July"] = "7月", ["August"] = "8月", ["September"] = "9月", ["October"] = "10月", ["November"] = "11月", ["December"] = "12月",
	["Consumer"] = "消費級",
	["Streamer"] = "實況主",
	["Hudson, the streamer"] = "實況主 Hudson",
	["Souvenir Package · %s"] = "紀念品包 · %s",
	["Souvenir Packages"] = "紀念品包",
	[INTRO] = "Hudson 在 Twitch 實況的掉落：實況當月的紀念品包，無需鑰匙即可打開。內含一張泰坦鍛造卡牌，印有實況日期。",
	["Packages"] = "卡包",
	["Souvenirs"] = "紀念品",
	["Packages (%d)"] = "卡包 (%d)",
	["Souvenirs (%d)"] = "紀念品 (%d)",
	[NONE] = "沒有可打開的紀念品包。它們來自 Hudson 在 Twitch 實況的掉落：在 curator-wow.com/drops 領取後，把代碼貼到遊戲中。",
	["Its collections"] = "包含的收藏",
	["What it can give"] = "可能獲得",
	["No key needed."] = "無需鑰匙。",
	["The live of %s"] = "%s 的實況",
	["Souvenir of the live of %s · %d to open"] = "%s 的實況紀念 · 待打開 %d 個",
	["The card of the streamer, Hudson (Covert)"] = "實況主卡牌 Hudson（隱密）",
	["none"] = "無",
	["Souvenir of the live of %s"] = "%s 的實況紀念",
	["From a souvenir package"] = "來自紀念品包",
	["No souvenir yet: open a souvenir package."] = "還沒有紀念品：打開一個紀念品包吧。",
	["None of this grade."] = "沒有該品級的卡牌。",
	["Collection: %s"] = "收藏：%s",
	[LENS] = "光柵卡：轉動它或把滑鼠移到上面，實況主會換一個表情。",
	["Drag it to turn it; the wheel brings it closer."] = "拖曳以轉動，滾輪可拉近。",
	[TEN] = "十張同品級的紀念品換一張更高品級的，最高至隱密。新卡牌來自十張之一的收藏和實況。",
	["Empty it"] = "清空",
	["Fill it"] = "填滿",
	["A Covert souvenir is the finest: no contract takes it."] = "隱密紀念品已是最高品級：任何合約都不接受。",
	["A contract takes ten souvenirs of one grade."] = "合約需要十張同品級的紀念品。",
	["It gives a %s souvenir:"] = "將獲得一張%s紀念品：",
	["These ten cannot make a contract."] = "這十張無法組成合約。",
	["%d / %d souvenirs"] = "%d / %d 張紀念品",
	["No souvenir to put in a contract here."] = "這裡沒有可放入合約的紀念品。",
	["Contract signed"] = "合約已簽署",
	["Curator is closed for now."] = "Curator 暫時關閉。",
	["A reroll opens no package: open it on your main."] = "分身無法打開卡包：請用主角色打開。",
	["Your souvenirs are full: sign a contract first."] = "紀念品已滿：請先簽署合約。",
	[VERSION] = "此卡包含有目前版本不認識的收藏：請更新 Curator。",
	[GUARD] = "本次登入中另一個插件修改了你的卡牌：請重新載入遊戲。",
	["No such package."] = "沒有這個卡包。",
	["It cannot be opened now."] = "現在無法打開。",
	[HELP] = "/curator souvenirs：相簿中的紀念品；/curator packages：打開你的紀念品包",
	["%s (the live of %s)"] = "%s（%s 的實況）",
	["%s x%d (the live of %s)"] = "%s x%d（%s 的實況）",
	[NS1] = "紀念品包：Hudson 在 Twitch 實況的掉落會給出實況當月的紀念品包（代碼在 curator-wow.com/drops 領取）。它像箱子一樣無需鑰匙打開：黑漆描金的紀念品箱，卡牌帶滾動後停在一張上：泰坦鍛造，印有實況日期。",
	[NS2] = "從消費級到隱密共六個品級，來自 Hudson 每月挑選的收藏；每個包的隱密品級中都有實況主卡牌，轉動它會換一個表情。",
	[NS4] = "你的紀念品包在庫存中等你；你的紀念品在相簿中有自己的分頁，就在箱子旁邊：/curator souvenirs。",
})

-- (1.15.4, after his test of November 23, 23 h 06: « Il faut créer une parti "Souvenir" (a côté de caisse) », « l'ouverture
-- c'est comme une caisse ») The words of the souvenirs in the album (UI/SouvenirAlbum.lua) and of their packages opened as the
-- cases are (UI/CrateSouvenir.lua).
local WORDS = {
	{ "Contains a card of one of these collections:", { "Contient une carte de l'une de ces collections :", "Enthält eine Karte aus einer dieser Sammlungen:", "Contiene una carta de una de estas colecciones:", "Contém uma carta de uma destas coleções:", "Содержит карту из одной из этих коллекций:", "다음 수집품 중 하나의 카드가 들어 있습니다:", "包含以下收藏之一的一张卡牌：", "包含以下收藏之一的一張卡牌：" } },
	{ "No souvenir package of this month left to open.", { "Plus aucun paquet souvenir de ce mois à ouvrir.", "Kein Souvenirpaket dieses Monats mehr zu öffnen.", "No queda ningún paquete de recuerdo de este mes por abrir.", "Não resta nenhum pacote de lembrança deste mês para abrir.", "Сувенирных наборов этого месяца больше не осталось.", "이번 달에 열 기념품 패키지가 더 없습니다.", "本月已没有可打开的纪念品包。", "本月已沒有可打開的紀念品包。" } },
	{ "Your souvenirs are full: open no more before some go into contracts.", { "Tes souvenirs sont pleins : n'en ouvre plus avant d'en mettre dans des contrats.", "Deine Souvenirs sind voll: Öffne keine weiteren, bevor einige in Verträge gehen.", "Tus recuerdos están llenos: no abras más antes de poner algunos en contratos.", "Suas lembranças estão cheias: não abra mais antes de colocar algumas em contratos.", "Сувениров слишком много: сначала отдай часть в контракты.", "기념품이 가득 찼습니다: 일부를 계약에 넣기 전에는 더 열 수 없습니다.", "你的纪念品已满：先把一些放进合约再打开。", "你的紀念品已滿：先把一些放進合約再打開。" } },
	{ "Packages to open: %d", { "Paquets à ouvrir : %d", "Pakete zu öffnen: %d", "Paquetes por abrir: %d", "Pacotes para abrir: %d", "Наборов к открытию: %d", "열 패키지: %d", "待打开的卡包：%d", "待打開的卡包：%d" } },
	{ "Open another package", { "Ouvrir un autre paquet", "Ein weiteres Paket öffnen", "Abrir otro paquete", "Abrir outro pacote", "Открыть ещё один набор", "다른 패키지 열기", "再打开一个卡包", "再打開一個卡包" } },
	{ "Back to the package", { "Retour au paquet", "Zurück zum Paket", "Volver al paquete", "Voltar ao pacote", "Назад к набору", "패키지로 돌아가기", "返回卡包", "返回卡包" } },
	{ "Your souvenirs: %d", { "Tes souvenirs : %d", "Deine Souvenirs: %d", "Tus recuerdos: %d", "Suas lembranças: %d", "Твои сувениры: %d", "내 기념품: %d", "你的纪念品：%d", "你的紀念品：%d" } },
	{ "Open the package", { "Ouvrir le paquet", "Das Paket öffnen", "Abrir el paquete", "Abrir o pacote", "Открыть набор", "패키지 열기", "打开卡包", "打開卡包" } },
	{ "Out of the souvenir package: %s (%s, %s).", { "Sorti du paquet souvenir : %s (%s, %s).", "Aus dem Souvenirpaket: %s (%s, %s).", "Del paquete de recuerdo: %s (%s, %s).", "Do pacote de lembrança: %s (%s, %s).", "Из сувенирного набора: %s (%s, %s).", "기념품 패키지에서: %s (%s, %s).", "纪念品包开出：%s（%s，%s）。", "紀念品包開出：%s（%s，%s）。" } },
	{ "The card of the streamer, in every package: a lenticular card, his face changes as you turn it.", { "La carte du streameur, dans chaque paquet : une carte lenticulaire, son visage change quand tu la tournes.", "Die Karte des Streamers, in jedem Paket: eine Wackelbildkarte, sein Gesicht ändert sich, wenn du sie drehst.", "La carta del streamer, en cada paquete: una carta lenticular, su cara cambia cuando la giras.", "A carta do streamer, em cada pacote: uma carta lenticular, seu rosto muda quando você a gira.", "Карта стримера, в каждом наборе: лентикулярная карта, его лицо меняется, когда ты её поворачиваешь.", "모든 패키지에 들어 있는 스트리머의 카드: 렌티큘러 카드로, 돌리면 표정이 바뀝니다.", "主播的卡牌，每个卡包都有：光栅卡，转动时他的表情会变化。", "實況主的卡牌，每個卡包都有：光柵卡，轉動時他的表情會變化。" } },
	{ "One of its cards can come out of this package: titanforged, the date of its live on it.", { "Une de ses cartes peut sortir de ce paquet : forgée par les Titans, la date de son live dessus.", "Eine ihrer Karten kann aus diesem Paket kommen: von den Titanen geschmiedet, mit dem Datum ihres Livestreams.", "Una de sus cartas puede salir de este paquete: forjada por los titanes, con la fecha de su directo.", "Uma de suas cartas pode sair deste pacote: forjada pelos titãs, com a data da live.", "Одна из её карт может выпасть из этого набора: выкованная титанами, с датой её стрима.", "이 수집품의 카드 한 장이 이 패키지에서 나올 수 있습니다: 티탄벼림, 방송 날짜가 새겨져 있습니다.", "此收藏的一张卡牌可能从这个卡包中开出：泰坦锻造，印有直播日期。", "此收藏的一張卡牌可能從這個卡包中開出：泰坦鍛造，印有實況日期。" } },
	{ "Your souvenirs of it: %d", { "Tes souvenirs de celle-ci : %d", "Deine Souvenirs daraus: %d", "Tus recuerdos de ella: %d", "Suas lembranças dela: %d", "Твои сувениры из неё: %d", "이 수집품의 내 기념품: %d", "你拥有的此收藏纪念品：%d", "你擁有的此收藏紀念品：%d" } },
	{ "No souvenir of it yet.", { "Aucun souvenir de celle-ci pour l'instant.", "Noch kein Souvenir daraus.", "Aún no tienes ningún recuerdo de ella.", "Nenhuma lembrança dela ainda.", "Сувениров из неё пока нет.", "아직 이 수집품의 기념품이 없습니다.", "尚无此收藏的纪念品。", "尚無此收藏的紀念品。" } },
	{ "1 souvenir", { "1 souvenir", "1 Souvenir", "1 recuerdo", "1 lembrança", "1 сувенир", "기념품 1개", "1 个纪念品", "1 個紀念品" } },
	{ "%d souvenirs", { "%d souvenirs", "%d Souvenirs", "%d recuerdos", "%d lembranças", "Сувениров: %d", "기념품 %d개", "%d 个纪念品", "%d 個紀念品" } },
	{ "No souvenir yet: the souvenir packages come with the drops of the lives of Hudson on Twitch.", { "Aucun souvenir pour l'instant : les paquets souvenir viennent avec les drops des lives de Hudson sur Twitch.", "Noch kein Souvenir: Die Souvenirpakete kommen mit den Drops der Livestreams von Hudson auf Twitch.", "Aún no hay recuerdos: los paquetes de recuerdo llegan con los drops de los directos de Hudson en Twitch.", "Nenhuma lembrança ainda: os pacotes de lembrança vêm com os drops das lives do Hudson na Twitch.", "Сувениров пока нет: сувенирные наборы приходят с дропами стримов Hudson на Twitch.", "아직 기념품이 없습니다: 기념품 패키지는 Twitch에서 Hudson 방송의 드롭으로 받습니다.", "尚无纪念品：纪念品包来自 Hudson 在 Twitch 直播的掉落。", "尚無紀念品：紀念品包來自 Hudson 在 Twitch 實況的掉落。" } },
	{ "Open a package", { "Ouvrir un paquet", "Ein Paket öffnen", "Abrir un paquete", "Abrir um pacote", "Открыть набор", "패키지 열기", "打开一个卡包", "打開一個卡包" } },
	{ "No souvenir of this month yet: open one of its packages.", { "Aucun souvenir de ce mois pour l'instant : ouvre un de ses paquets.", "Noch kein Souvenir dieses Monats: Öffne eines seiner Pakete.", "Aún no hay recuerdos de este mes: abre uno de sus paquetes.", "Nenhuma lembrança deste mês ainda: abra um de seus pacotes.", "Сувениров этого месяца пока нет: открой один из его наборов.", "이번 달 기념품이 아직 없습니다: 이 달의 패키지를 열어 보세요.", "本月尚无纪念品：打开一个本月的卡包吧。", "本月尚無紀念品：打開一個本月的卡包吧。" } },
	{ "Open a package (%d)", { "Ouvrir un paquet (%d)", "Ein Paket öffnen (%d)", "Abrir un paquete (%d)", "Abrir um pacote (%d)", "Открыть набор (%d)", "패키지 열기 (%d)", "打开一个卡包（%d）", "打開一個卡包（%d）" } },
	{ "See the package", { "Voir le paquet", "Das Paket ansehen", "Ver el paquete", "Ver o pacote", "Посмотреть набор", "패키지 보기", "查看卡包", "查看卡包" } },
	{ "Souvenir", { "Souvenir", "Souvenir", "Recuerdo", "Lembrança", "Сувенир", "기념품", "纪念品", "紀念品" } },
	{ "Right click: your souvenirs", { "Clic droit : tes souvenirs", "Rechtsklick: deine Souvenirs", "Clic derecho: tus recuerdos", "Clique direito: suas lembranças", "ПКМ: твои сувениры", "오른쪽 클릭: 내 기념품", "右键：你的纪念品", "右鍵：你的紀念品" } },
	{ "The souvenirs of the lives of Hudson on Twitch: a package of the month of the live, one titanforged card in it, the date of its live on it.", { "Les souvenirs des lives de Hudson sur Twitch : un paquet du mois du live, une carte forgée par les Titans dedans, la date de son live dessus.", "Die Souvenirs der Livestreams von Hudson auf Twitch: ein Paket des Monats des Livestreams, darin eine von den Titanen geschmiedete Karte mit dem Datum ihres Livestreams.", "Los recuerdos de los directos de Hudson en Twitch: un paquete del mes del directo, dentro una carta forjada por los titanes, con la fecha de su directo.", "As lembranças das lives do Hudson na Twitch: um pacote do mês da live, dentro uma carta forjada pelos titãs, com a data da live.", "Сувениры стримов Hudson на Twitch: набор месяца стрима, внутри одна карта, выкованная титанами, с датой её стрима.", "Twitch에서 Hudson 방송의 기념품: 방송한 달의 패키지, 안에 티탄벼림 카드 한 장, 방송 날짜가 새겨져 있습니다.", "Hudson 在 Twitch 直播的纪念品：直播当月的纪念品包，内含一张泰坦锻造卡牌，印有直播日期。", "Hudson 在 Twitch 實況的紀念品：實況當月的紀念品包，內含一張泰坦鍛造卡牌，印有實況日期。" } },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(WORDS) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end

-- (1.15.4, his words of November 24, 0 h 20: « y'a un roll bonus ultra satisfaisant ») The words of the bonus roll of a
-- package (UI/CrateSouvenir.lua: SC:BonusRoll; Souvenirs.lua: SV.BonusText), of its buffs (UI/Lodging.lua, UI/Rates.lua) and
-- of its rubies in the ledger (UI/Rubies.lua), the line of its news.
local BONUS_WORDS = {
	{ "Bonus roll", { "Jet bonus", "Bonuswurf", "Tirada de bonificación", "Rolagem bônus", "Бонусный бросок", "보너스 굴림", "奖励掷骰", "獎勵擲骰" } },
	{ "Luck bonus", { "Bonus de chance", "Glücksbonus", "Bonificación de suerte", "Bônus de sorte", "Бонус удачи", "행운 보너스", "幸运加成", "幸運加成" } },
	{ "%s to %s", { "%s à %s", "%s bis %s", "%s a %s", "%s a %s", "от %s до %s", "%s ~ %s", "%s 至 %s", "%s 至 %s" } },
	{ "For %s of play.", { "Pendant %s de jeu.", "Für %s Spielzeit.", "Durante %s de juego.", "Por %s de jogo.", "На %s игрового времени.", "플레이 시간 %s 동안.", "持续 %s 游戏时间。", "持續 %s 遊戲時間。" } },
	{ "It waits its turn behind the one under way.", { "Il attend son tour derrière celui en cours.", "Er wartet, bis der laufende vorbei ist.", "Espera su turno detrás del que está en curso.", "Espera a vez atrás do que está em andamento.", "Ждёт своей очереди за действующим.", "진행 중인 효과 뒤에서 차례를 기다립니다.", "排在进行中的加成之后等待。", "排在進行中的加成之後等待。" } },
	{ "Bonus of the package: %s", { "Bonus du paquet : %s", "Bonus des Pakets: %s", "Bonificación del paquete: %s", "Bônus do pacote: %s", "Бонус набора: %s", "패키지 보너스: %s", "卡包奖励：%s", "卡包獎勵：%s" } },
	{ "A bonus of a souvenir package.", { "Un bonus d'un paquet souvenir.", "Ein Bonus aus einem Souvenirpaket.", "Una bonificación de un paquete de recuerdo.", "Um bônus de um pacote de lembrança.", "Бонус из сувенирного набора.", "기념품 패키지의 보너스입니다.", "来自纪念品包的奖励。", "來自紀念品包的獎勵。" } },
	{ "+%d%%: waits its turn (%s of play), from a souvenir package.", { "+%d%% : attend son tour (%s de jeu), d'un paquet souvenir.", "+%d%%: wartet, bis er dran ist (%s Spielzeit), aus einem Souvenirpaket.", "+%d%%: espera su turno (%s de juego), de un paquete de recuerdo.", "+%d%%: espera a vez (%s de jogo), de um pacote de lembrança.", "+%d%%: ждёт своей очереди (%s игры), из сувенирного набора.", "+%d%%: 차례를 기다리는 중 (플레이 %s), 기념품 패키지 보너스.", "+%d%%：等待生效（%s 游戏时间），来自纪念品包。", "+%d%%：等待生效（%s 遊戲時間），來自紀念品包。" } },
	{ "A bonus of a souvenir package under way, counted above: %s.", { "Un bonus d'un paquet souvenir en cours, compté ci-dessus : %s.", "Ein Bonus aus einem Souvenirpaket läuft, oben mitgezählt: %s.", "Una bonificación de un paquete de recuerdo activa, contada arriba: %s.", "Um bônus de um pacote de lembrança ativo, contado acima: %s.", "Действует бонус из сувенирного набора, учтён выше: %s.", "기념품 패키지 보너스 적용 중, 위에 반영됨: %s.", "纪念品包奖励生效中，已计入上方：%s。", "紀念品包獎勵生效中，已計入上方：%s。" } },
	{ "A souvenir package", { "Un paquet souvenir", "Ein Souvenirpaket", "Un paquete de recuerdo", "Um pacote de lembrança", "Сувенирный набор", "기념품 패키지", "纪念品包", "紀念品包" } },
	{ NS5, {
		"Jet bonus : à la fin de chaque paquet, à côté de sa carte, un rouleau tourne : de 6 500 à 68 000 rubis (80 %), un buff de rubis de +150 à +400 % pendant 1 à 4 heures de jeu (19 %), ou un buff de chance dans les boosters et les caisses de +150 à +400 % pendant 1 à 4 heures, sur 10 à 40 d'entre eux (1 %).",
		"Bonuswurf: Am Ende jedes Pakets dreht sich neben seiner Karte eine Walze: 6 500 bis 68 000 Rubine (80 %), ein Rubinbuff von +150 bis +400 % für 1 bis 4 Stunden Spielzeit (19 %) oder ein Glücksbuff in den Boostern und Kisten von +150 bis +400 % für 1 bis 4 Stunden, für 10 bis 40 davon (1 %).",
		"Tirada de bonificación: al final de cada paquete, junto a su carta, gira un rodillo: de 6 500 a 68 000 rubíes (80 %), una bonificación de rubíes de +150 a +400 % durante 1 a 4 horas de juego (19 %), o una bonificación de suerte en los sobres y las cajas de +150 a +400 % durante 1 a 4 horas, en 10 a 40 de ellos (1 %).",
		"Rolagem bônus: no fim de cada pacote, ao lado da carta, um rolo gira: de 6 500 a 68 000 rubis (80 %), um bônus de rubis de +150 a +400 % por 1 a 4 horas de jogo (19 %), ou um bônus de sorte nos boosters e nas caixas de +150 a +400 % por 1 a 4 horas, em 10 a 40 deles (1 %).",
		"Бонусный бросок: в конце каждого набора рядом с его картой крутится барабан: от 6 500 до 68 000 рубинов (80 %), бафф рубинов от +150 до +400 % на срок от 1 до 4 часов игры (19 %) или бафф удачи в бустерах и ящиках от +150 до +400 % на срок от 1 до 4 часов, на открытие от 10 до 40 из них (1 %).",
		"보너스 굴림: 각 패키지가 끝나면 카드 옆에서 릴이 돌아갑니다: 루비 6 500~68 000개 (80 %), 플레이 시간 1~4시간 동안 루비 +150~+400 % 버프 (19 %), 또는 1~4시간 동안 부스터와 상자 10~40개에 행운 +150~+400 % 버프 (1 %).",
		"奖励掷骰：每个卡包结束时，在卡牌旁边转动一个卷轴：6 500 至 68 000 红宝石（80 %），1 至 4 小时游戏时间内红宝石 +150 至 +400 % 增益（19 %），或 1 至 4 小时内补充包和箱子的幸运 +150 至 +400 % 增益，最多 10 至 40 个（1 %）。",
		"獎勵擲骰：每個卡包結束時，在卡牌旁邊轉動一個捲軸：6 500 至 68 000 紅寶石（80 %），1 至 4 小時遊戲時間內紅寶石 +150 至 +400 % 增益（19 %），或 1 至 4 小時內補充包和箱子的幸運 +150 至 +400 % 增益，最多 10 至 40 個（1 %）。",
	} },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(BONUS_WORDS) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end

-- (1.15.4, his words of November 24, 1 h 27: « Les cartes souvenir peuvent etre échangeable et aller à l'HV! Par contre y'a
-- pas d'estimation niveau prix! ») The words of the souvenirs that go: in the trades (UI/Social.lua) and at the Bourse
-- (UI/Market.lua).
local TRADE_WORDS = {
	{ "Souvenir cards", { "Cartes souvenir", "Souvenirkarten", "Cartas de recuerdo", "Cartas de lembrança", "Сувенирные карты", "기념품 카드", "纪念品卡牌", "紀念品卡牌" } },
	{ "Souvenir packages", { "Paquets souvenir", "Souvenirpakete", "Paquetes de recuerdo", "Pacotes de lembrança", "Сувенирные наборы", "기념품 패키지", "纪念品包", "紀念品包" } },
	{ "No price of reference: its seller sets it.", { "Aucun prix de référence : c'est son vendeur qui fixe le prix.", "Kein Referenzpreis: Der Verkäufer legt ihn fest.", "Sin precio de referencia: lo fija su vendedor.", "Sem preço de referência: quem define é o vendedor.", "Нет справочной цены: её назначает продавец.", "기준 가격 없음: 판매자가 가격을 정합니다.", "无参考价：由卖家定价。", "無參考價：由賣家定價。" } },
	{ "No souvenir to give.", { "Aucun souvenir à donner.", "Kein Souvenir zum Geben.", "No hay recuerdos para dar.", "Nenhuma lembrança para dar.", "Нет сувениров, которые можно отдать.", "줄 수 있는 기념품이 없습니다.", "没有可给出的纪念品。", "沒有可給出的紀念品。" } },
	{ "%s adds their souvenirs to the trade themselves: in their answer, with Change.", { "C'est %s qui ajoute ses souvenirs à l'échange : dans sa réponse, avec « Modifier ».", "Souvenirs fügt %s selbst zum Tausch hinzu: in der Antwort, mit „Ändern“.", "%s añade sus propios recuerdos al intercambio: en su respuesta, con «Cambiar».", "%s adiciona as próprias lembranças à troca: na resposta, com “Alterar”.", "Сувениры добавляет в обмен их владелец, %s: в своём ответе, кнопкой «Изменить».", "기념품은 %s 님이 직접 교환에 추가합니다: 답변에서 '변경'으로.", "纪念品由 %s 自己加入交换：在其回复中，点击“修改”。", "紀念品由 %s 自己加入交換：在其回覆中，點擊「修改」。" } },
	{ NS6, {
		"Les souvenirs circulent : leurs cartes et leurs paquets pas encore ouverts s'échangent entre joueurs et se vendent à la Bourse, sans prix de référence : c'est le vendeur qui fixe le prix.",
		"Souvenirs wechseln den Besitzer: Ihre Karten und ungeöffneten Pakete lassen sich zwischen Spielern tauschen und an der Börse verkaufen, ohne Referenzpreis: Den Preis legt der Verkäufer fest.",
		"Los recuerdos circulan: sus cartas y sus paquetes sin abrir se intercambian entre jugadores y se venden en la Bolsa, sin precio de referencia: lo fija el vendedor.",
		"As lembranças circulam: suas cartas e seus pacotes ainda fechados são trocados entre jogadores e vendidos na Bolsa, sem preço de referência: quem define é o vendedor.",
		"Сувениры теперь в обороте: их карты и неоткрытые наборы можно обменивать между игроками и продавать на Бирже, без справочной цены: её назначает продавец.",
		"기념품이 오갑니다: 기념품 카드와 열지 않은 패키지를 플레이어끼리 교환하고 거래소에서 판매할 수 있으며, 기준 가격은 없습니다: 판매자가 가격을 정합니다.",
		"纪念品可以流通了：纪念品卡牌和未打开的纪念品包可在玩家之间交换，也可在交易所出售，没有参考价：由卖家定价。",
		"紀念品可以流通了：紀念品卡牌和未打開的紀念品包可在玩家之間交換，也可在交易所出售，沒有參考價：由賣家定價。",
	} },
	{ "A souvenir package to open, without a key: one titanforged card of these collections, the date of its live on it.", { "Un paquet souvenir à ouvrir sans clé : une carte forgée par les Titans de ces collections, la date de son live dessus.", "Ein Souvenirpaket, ohne Schlüssel zu öffnen: eine von den Titanen geschmiedete Karte dieser Sammlungen, mit dem Datum ihres Livestreams.", "Un paquete de recuerdo para abrir sin llave: una carta forjada por los titanes de estas colecciones, con la fecha de su directo.", "Um pacote de lembrança para abrir sem chave: uma carta forjada pelos titãs destas coleções, com a data da live.", "Сувенирный набор, открывается без ключа: одна карта этих коллекций, выкованная титанами, с датой её стрима.", "열쇠 없이 여는 기념품 패키지: 이 수집품들의 티탄벼림 카드 한 장, 방송 날짜가 새겨져 있습니다.", "无需钥匙即可打开的纪念品包：内含这些收藏中的一张泰坦锻造卡牌，印有直播日期。", "無需鑰匙即可打開的紀念品包：內含這些收藏中的一張泰坦鍛造卡牌，印有實況日期。" } },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(TRADE_WORDS) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end

-- (1.15.4, his words of November 24, 3 h 27: « Il faut ajouter le float! (L'usure) sur ces cartes là aussi! Car elles seront
-- gradable via la banque! », « elles sont déjà certifié par un mage », « Elles ne peuvent pas etre aussi restauré »,
-- « Les cartes souvenir ne peuvent pas etre dans le contrat d'échange ») The words of their condition, their certificate,
-- the enchanter who says no (Souvenirs.lua: SV.SAY_NO_RESTORE), the line of the news in the place of the contracts.
local NS7 = "Each souvenir comes in its own condition, worn as the other cards are, and certified at once by a master of the mages: have it appraised at a banker. Never restored, never in a contract."
local NO1 = "A souvenir? Its runes are woven into the very day of its live: touch one, and the memory fades with it. No, I won't."
local NO2 = "Every scratch on a souvenir tells a moment of its live. Mend them, and I would be mending your memory away."
local NO3 = "The Titans forged it, a master of the mages sealed it: my runes would quarrel with theirs, and the card would pay for it. Keep it as it is."
CuratorOctoFull.Insert(ns.NEWS_1154, 3, NS7)
local WEAR_WORDS = {
	{ "Signed by %s, master of the mages", { "Signé par %s, maître des mages", "Unterzeichnet von %s, Magielehrer", "Firmado por %s, instructor de magos", "Assinado por %s, instrutor de magos", "Подписано: %s, наставник магов", "상급 마법사 %s 서명", "由法师训练师%s签发", "由法師訓練師%s簽發" } },
	{ "Your souvenirs are full: trade or sell some before you open another package.", { "Tes souvenirs sont pleins : échange ou vends-en quelques-uns avant d'ouvrir un autre paquet.", "Deine Souvenirs sind voll: Tausche oder verkaufe einige, bevor du ein weiteres Paket öffnest.", "Tus recuerdos están llenos: intercambia o vende algunos antes de abrir otro paquete.", "Suas lembranças estão cheias: troque ou venda algumas antes de abrir outro pacote.", "Сувениров слишком много: обменяй или продай часть, прежде чем открывать новый набор.", "기념품이 가득 찼습니다: 다른 패키지를 열기 전에 일부를 교환하거나 판매하세요.", "你的纪念品已满：先交换或出售一些，再打开新的卡包。", "你的紀念品已滿：先交換或出售一些，再打開新的卡包。" } },
	{ NO1, {
		"Un souvenir ? Ses runes sont tissées dans le jour même de son live : j'en touche une, et le souvenir s'efface avec. Non, je ne le ferai pas.",
		"Ein Souvenir? Seine Runen sind mit genau dem Tag seines Livestreams verwoben: Berühre ich eine, verblasst die Erinnerung mit ihr. Nein, das mache ich nicht.",
		"¿Un recuerdo? Sus runas están tejidas en el mismo día de su directo: si toco una, el recuerdo se desvanece con ella. No, no lo haré.",
		"Uma lembrança? As runas dela estão tecidas no próprio dia da live: se eu tocar em uma, a memória se apaga junto. Não, não vou fazer isso.",
		"Сувенир? Его руны вплетены в сам день стрима: трону одну, и воспоминание угаснет вместе с ней. Нет, не стану.",
		"기념품이라고? 그 룬은 방송 당일에 엮여 있네. 하나라도 건드리면 추억도 함께 바래지. 안 되네, 하지 않겠네.",
		"纪念品？它的符文与那场直播的日子交织在一起：我只要碰一个，回忆就会随之消散。不，我不会做的。",
		"紀念品？它的符文與那場實況的日子交織在一起：我只要碰一個，回憶就會隨之消散。不，我不會做的。",
	} },
	{ NO2, {
		"Chaque éraflure d'un souvenir raconte un moment de son live. Les effacer, ce serait effacer ton souvenir.",
		"Jeder Kratzer auf einem Souvenir erzählt von einem Moment seines Livestreams. Würde ich sie ausbessern, würde ich deine Erinnerung gleich mit wegpolieren.",
		"Cada rasguño de un recuerdo cuenta un momento de su directo. Si los reparo, estaría borrando tu recuerdo.",
		"Cada arranhão de uma lembrança conta um momento da live. Se eu os consertar, estarei apagando a sua memória.",
		"Каждая царапина на сувенире хранит мгновение его стрима. Залатаю их, и сотру твоё воспоминание.",
		"기념품의 긁힌 자국 하나하나가 그 방송의 순간을 들려주지. 그걸 고치면 자네의 추억을 지우는 셈일세.",
		"纪念品上的每一道划痕都记录着那场直播的一个瞬间。把它们修好，就等于把你的回忆抹去。",
		"紀念品上的每一道刮痕都記錄著那場實況的一個瞬間。把它們修好，就等於把你的回憶抹去。",
	} },
	{ NO3, {
		"Les Titans l'ont forgée, un maître des mages l'a scellée : mes runes se disputeraient avec les leurs, et c'est la carte qui paierait. Garde-la telle qu'elle est.",
		"Die Titanen haben sie geschmiedet, ein Magielehrer hat sie versiegelt: Meine Runen würden mit ihren streiten, und die Karte müsste dafür bezahlen. Lass sie, wie sie ist.",
		"Los titanes la forjaron y un instructor de magos la selló: mis runas discutirían con las suyas, y la carta pagaría las consecuencias. Déjala como está.",
		"Os titãs a forjaram, um instrutor de magos a selou: minhas runas brigariam com as deles, e quem pagaria seria a carta. Deixe-a como está.",
		"Её выковали титаны, а наставник магов скрепил печатью: мои руны поссорятся с их рунами, и расплачиваться будет карта. Оставь её как есть.",
		"티탄이 벼려 내고 상급 마법사가 봉인한 카드일세. 내 룬이 그들의 룬과 다투면 카드만 상하지. 그대로 간직하게.",
		"泰坦锻造了它，法师训练师封印了它：我的符文会与他们的符文冲突，到头来受损的是卡牌。就让它保持原样吧。",
		"泰坦鍛造了它，法師訓練師封印了它：我的符文會與他們的符文衝突，到頭來受損的是卡牌。就讓它保持原樣吧。",
	} },
	{ NS7, {
		"Chaque souvenir arrive dans son propre état, usé comme les autres cartes, et déjà certifié par un maître des mages : fais-le expertiser chez un banquier. Jamais restauré, jamais dans un contrat.",
		"Jedes Souvenir kommt in seinem eigenen Zustand, abgenutzt wie die anderen Karten, und sofort von einem Magielehrer beglaubigt: Lass es bei einem Bankier begutachten. Nie restauriert, nie in einem Vertrag.",
		"Cada recuerdo llega en su propio estado, desgastado como las demás cartas, y certificado al instante por un instructor de magos: hazlo tasar con un banquero. Nunca restaurado, nunca en un contrato.",
		"Cada lembrança chega em seu próprio estado, desgastada como as outras cartas, e já certificada por um instrutor de magos: mande avaliá-la com um banqueiro. Nunca restaurada, nunca em um contrato.",
		"Каждый сувенир приходит в своём собственном состоянии, потёртый, как и другие карты, и сразу заверен наставником магов: отнеси его на оценку к банкиру. Никогда не реставрируется и не идёт в контракты.",
		"기념품은 저마다 다른 상태로, 다른 카드처럼 닳은 채 들어오며, 상급 마법사의 인증이 바로 붙어 있습니다: 은행원에게 감정을 받아 보세요. 복원도 계약도 할 수 없습니다.",
		"每张纪念品都有自己的品相，像其他卡牌一样有磨损，并且立即由法师训练师认证：去银行职员那里鉴定吧。不可修复，也不能放进合约。",
		"每張紀念品都有自己的品相，像其他卡牌一樣有磨損，並且立即由法師訓練師認證：去銀行職員那裡鑑定吧。不可修復，也不能放進合約。",
	} },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(WEAR_WORDS) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end

-- (1.15.5, his words of November 24, 15 h 08: « pourquoi tu n'as pas mis le chat qu'on pouvait partager les cartes
-- souvenirs et idem quand on regarde les collections des autres joueurs », 15 h 09: « que ça reprenne bien les
-- titanforged et tout ») The lines of the news of 1.15.5 (UI/Mandatory.lua: N.NEWS): the souvenirs in the chat
-- (UI/SouvenirAlbum.lua: K:InsertSouv), in the inventory of the other players (Comm.lua).
local NV1 = "Souvenirs in the chat: shift-click one (album, Inventory, trade, the card out of its package). A click on its link opens the very card: titanforged, its pattern, its wear, its case and its grade once appraised, its certificate of the mages."
local NV2 = "The souvenirs of the other players in their inventory, each one as it is: a click inspects it."
ns.NEWS_1155 = { NV1, NV2 }
local SHOWN_WORDS = {
	{ NV1, {
		"Les souvenirs dans le chat : Maj-clic sur l'un d'eux (album, Inventaire, échange). Son lien ouvre la carte elle-même : forgée par les Titans, pattern, usure, boîtier, note, certificat des mages.",
		"Souvenirs im Chat: Umschalt-Klick auf eines (Album, Inventar, Tausch). Sein Link öffnet genau diese Karte: titanengeschmiedet, Pattern, Abnutzung, Hülle, Note, Zertifikat der Magier.",
		"Recuerdos en el chat: Mayús-clic en uno (álbum, Inventario, intercambio, la carta que sale de su paquete). Un clic en su enlace abre esa misma carta: forjada por los titanes, su pattern, su desgaste, su cápsula y su nota una vez tasada, su certificado de los magos.",
		"Lembranças no chat: Shift-clique em uma (álbum, Inventário, troca, a carta que sai do pacote). Um clique no link abre a própria carta: forjada pelos titãs, seu pattern, seu desgaste, seu estojo e sua nota depois de avaliada, seu certificado dos magos.",
		"Сувениры в чате: Shift-клик по сувениру (альбом, Инвентарь, обмен, карта из набора). Щелчок по ссылке открывает ту самую карту: выкованная титанами, её паттерн, износ, кейс и оценка после экспертизы, сертификат магов.",
		"채팅 속 기념품: 기념품을 Shift-클릭하세요(앨범, 보관함, 교환, 패키지에서 나온 카드). 링크를 클릭하면 바로 그 카드가 열립니다: 티탄벼림, 패턴, 마모, 감정 후의 케이스와 등급, 마법사 인증서.",
		"聊天中的纪念品：Shift+点击一张纪念品（收藏册、库存、交易、刚开出的卡牌）。点击其链接即可打开这张卡牌本身：泰坦造物、图案、磨损、鉴定后的评级盒与评级、法师证书。",
		"聊天中的紀念品：Shift+點擊一張紀念品（收藏冊、庫存、交易、剛開出的卡牌）。點擊其連結即可打開這張卡牌本身：泰坦鑄造、圖案、磨損、鑑定後的評級盒與評級、法師證書。",
	} },
	{ NV2, {
		"Les souvenirs des autres joueurs dans leur inventaire, chacun tel qu'il est : un clic l'inspecte.",
		"Die Souvenirs der anderen Spieler in ihrem Inventar, jedes so, wie es ist: Ein Klick sieht es sich an.",
		"Los recuerdos de los demás jugadores en su inventario, cada uno tal como es: un clic lo inspecciona.",
		"As lembranças dos outros jogadores no inventário deles, cada uma como é: um clique a inspeciona.",
		"Сувениры других игроков в их инвентаре, каждый такой, какой есть: щелчок, чтобы осмотреть.",
		"다른 플레이어의 기념품을 그들의 보관함에서 있는 그대로 볼 수 있으며, 클릭하면 살펴볼 수 있습니다.",
		"其他玩家库存中的纪念品，每张都原样呈现：点击即可查看。",
		"其他玩家庫存中的紀念品，每張都原樣呈現：點擊即可查看。",
	} },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(SHOWN_WORDS) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end

-- (1.15.5, his words of November 24, 15 h 28: « ajout dans tour de force des haut fait concernant les cartes souvenir »)
-- The feats of the souvenirs (Achievements.lua: after1155), their names, their words, the titles of their lines, and the
-- line of the news of 1.15.5 that tells them.
local NV3 = "Nine feats of the souvenirs: packages opened, lives, a Classified souvenir, the card of the streamer, a souvenir appraised 10, the luck of the bonus roll."
CuratorOctoFull.Insert(ns.NEWS_1155, NV3)
local FEAT_WORDS = {
	{ "Front Row", { "Au premier rang", "Erste Reihe", "Primera fila", "Primeira fila", "Первый ряд", "맨 앞줄", "前排观众", "前排觀眾" } },
	{ "Season Ticket", { "Abonné", "Dauerkarte", "Abono de temporada", "Ingresso de temporada", "Абонемент", "시즌권", "季票", "季票" } },
	{ "Superfan", { "Super fan", "Superfan", "Superfan", "Superfã", "Суперфанат", "열혈 팬", "铁杆粉丝", "鐵桿粉絲" } },
	{ "Regular Viewer", { "Spectateur régulier", "Stammzuschauer", "Espectador habitual", "Espectador assíduo", "Постоянный зритель", "단골 시청자", "常驻观众", "常駐觀眾" } },
	{ "Faithful Viewer", { "Spectateur fidèle", "Treuer Zuschauer", "Espectador fiel", "Espectador fiel", "Верный зритель", "충실한 시청자", "忠实观众", "忠實觀眾" } },
	{ "Classified Memory", { "Souvenir classifié", "Klassifizierte Erinnerung", "Recuerdo clasificado", "Lembrança confidencial", "Засекреченное воспоминание", "기밀 기념품", "保密回忆", "保密回憶" } },
	{ "The Streamer's Own", { "La carte du streameur", "Die Karte des Streamers", "La carta del streamer", "A carta do streamer", "Карта стримера", "스트리머의 카드", "主播本人", "主播本人" } },
	{ "Untouched Memory", { "Souvenir intact", "Unberührte Erinnerung", "Recuerdo intacto", "Lembrança intacta", "Нетронутое воспоминание", "흠 없는 기념품", "完美回忆", "完美回憶" } },
	{ "The Lucky Reel", { "Le rouleau de la chance", "Die Glückswalze", "El rodillo de la suerte", "O rolo da sorte", "Барабан удачи", "행운의 릴", "幸运卷轴", "幸運捲軸" } },
	{ "A souvenir package opened.", { "Un paquet souvenir ouvert.", "Ein Souvenirpaket geöffnet.", "Un paquete de recuerdo abierto.", "Um pacote de lembrança aberto.", "Открыт сувенирный набор.", "기념품 패키지를 열었습니다.", "打开了一个纪念品包。", "打開了一個紀念品包。" } },
	{ "Souvenir packages opened: %d", { "Paquets souvenir ouverts : %d", "Geöffnete Souvenirpakete: %d", "Paquetes de recuerdo abiertos: %d", "Pacotes de lembrança abertos: %d", "Открыто сувенирных наборов: %d", "연 기념품 패키지: %d", "已打开的纪念品包：%d", "已打開的紀念品包：%d" } },
	{ "Souvenir packages opened", { "Paquets souvenir ouverts", "Geöffnete Souvenirpakete", "Paquetes de recuerdo abiertos", "Pacotes de lembrança abertos", "Открытые сувенирные наборы", "연 기념품 패키지", "已打开的纪念品包", "已打開的紀念品包" } },
	{ "Souvenirs of %d different lives.", { "Des souvenirs de %d lives différents.", "Souvenirs von %d verschiedenen Livestreams.", "Recuerdos de %d directos diferentes.", "Lembranças de %d lives diferentes.", "Сувениры с %d разных стримов.", "서로 다른 방송 %d회의 기념품.", "来自 %d 场不同直播的纪念品。", "來自 %d 場不同實況的紀念品。" } },
	{ "Lives of your souvenirs", { "Les lives de tes souvenirs", "Livestreams deiner Souvenirs", "Directos de tus recuerdos", "Lives das suas lembranças", "Стримы твоих сувениров", "기념품의 방송", "纪念品的直播", "紀念品的實況" } },
	{ "A Classified souvenir or better, out of a souvenir package.", { "Un souvenir Classifié ou mieux, sorti d'un paquet souvenir.", "Ein klassifiziertes Souvenir oder besser, aus einem Souvenirpaket.", "Un recuerdo Clasificado o mejor, salido de un paquete de recuerdo.", "Uma lembrança Confidencial ou melhor, saída de um pacote de lembrança.", "Засекреченный сувенир или лучше из сувенирного набора.", "기념품 패키지에서 나온 기밀 등급 이상의 기념품.", "从纪念品包中开出保密或更高品级的纪念品。", "從紀念品包中開出保密或更高品級的紀念品。" } },
	{ "The card of the streamer, out of a souvenir package.", { "La carte du streameur, sortie d'un paquet souvenir.", "Die Karte des Streamers, aus einem Souvenirpaket.", "La carta del streamer, salida de un paquete de recuerdo.", "A carta do streamer, saída de um pacote de lembrança.", "Карта стримера из сувенирного набора.", "기념품 패키지에서 나온 스트리머 카드.", "从纪念品包中开出主播卡牌。", "從紀念品包中開出主播卡牌。" } },
	{ "A souvenir appraised 10 at a banker.", { "Un souvenir expertisé 10 chez un banquier.", "Ein Souvenir, bei einem Bankier mit 10 begutachtet.", "Un recuerdo tasado con un 10 con un banquero.", "Uma lembrança avaliada com 10 por um banqueiro.", "Сувенир, оценённый банкиром на 10.", "은행원에게 10등급으로 감정받은 기념품.", "在银行职员处鉴定为 10 的纪念品。", "在銀行職員處鑑定為 10 的紀念品。" } },
	{ "The rarest bonus roll of a souvenir package: a buff of luck in the boosters and the cases.", { "Le jet bonus le plus rare d'un paquet souvenir : un buff de chance dans les boosters et les caisses.", "Der seltenste Bonuswurf eines Souvenirpakets: ein Glücksbuff in den Boostern und Kisten.", "La tirada de bonificación más rara de un paquete de recuerdo: una bonificación de suerte en los sobres y las cajas.", "A rolagem bônus mais rara de um pacote de lembrança: um bônus de sorte nos boosters e nas caixas.", "Самый редкий бонусный бросок сувенирного набора: бафф удачи в бустерах и ящиках.", "기념품 패키지의 가장 드문 보너스 굴림: 부스터와 상자의 행운 버프.", "纪念品包最稀有的奖励掷骰：补充包和箱子的幸运增益。", "紀念品包最稀有的獎勵擲骰：補充包和箱子的幸運增益。" } },
	{ NV3, {
		"Neuf tours de force des souvenirs : paquets ouverts, lives, souvenir Classifié, carte du streameur, note de 10, chance au jet bonus.",
		"Neun Heldentaten der Souvenirs: geöffnete Pakete, Livestreams, klassifiziertes Souvenir, Karte des Streamers, Note 10, Glück beim Bonuswurf.",
		"Nueve proezas de los recuerdos: paquetes abiertos, directos, un recuerdo Clasificado, la carta del streamer, un recuerdo tasado con un 10, la suerte de la tirada de bonificación.",
		"Nove façanhas das lembranças: pacotes abertos, lives, uma lembrança Confidencial, a carta do streamer, uma lembrança avaliada com 10, a sorte da rolagem bônus.",
		"Девять подвигов сувениров: открытые наборы, стримы, засекреченный сувенир, карта стримера, сувенир с оценкой 10, удача бонусного броска.",
		"기념품 위업 9개: 연 패키지, 방송, 기밀 기념품, 스트리머 카드, 10등급 감정 기념품, 보너스 굴림의 행운.",
		"九项纪念品壮举：打开的卡包、直播、保密纪念品、主播卡牌、鉴定为 10 的纪念品、奖励掷骰的好运。",
		"九項紀念品壯舉：打開的卡包、實況、保密紀念品、主播卡牌、鑑定為 10 的紀念品、獎勵擲骰的好運。",
	} },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(FEAT_WORDS) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end

-- (1.15.6, his words of November 24, 19 h 32: « garder les souvenir package [...] ne pas faire de la pub dessus », « retirer
-- l'album », « que ça s'affiche juste dans l'inventaire et c'est tout », « réduire les gains des bonus dans les rolls ») The
-- words of 1.15.6: what a package is, nothing of where it comes from (UI/CaseInventory.lua), the help of the souvenirs
-- without their album (Core.lua), and the lines of its news (UI/Mandatory.lua: N.NEWS). (His words of 20 h 52: « je ne
-- veux plus l'animation qui défile », « on ne fait aucun call/info/annonce concernant ça, et idem dans les patch note,
-- juste dans les patch note on dit qu'on a supprimé ça »: what a package gives told nowhere, its news the band gone only;
-- the words of its rolls in the scene, UI/CrateSouvenir.lua, Souvenirs.lua: SV.ItemWords.)
-- (His words of 22 h 46: « dit que la 1.15.6 règle des petit problème pour rendre l'experience curator meilleur, pas de mot
-- sur les souvenir twitch (et dire que j'avais pris une mauvaise décision) »: its news two lines, nothing of the souvenirs;
-- the site says the same, its notes of version.)
local NW1 = "Small problems fixed, to make the Curator experience better."
local NW2 = "I had made a bad decision: I went back on it."
ns.NEWS_1156 = { NW1, NW2 }
local WORDS_1156 = {
	{ "A souvenir package: opened without a key.", {
		"Un paquet souvenir : il s'ouvre sans clé.",
		"Ein Souvenirpaket: Es öffnet sich ohne Schlüssel.",
		"Un paquete de recuerdo: se abre sin llave.",
		"Um pacote de lembrança: abre sem chave.",
		"Сувенирный набор: открывается без ключа.",
		"기념품 패키지: 열쇠 없이 열립니다.",
		"纪念品包：无需钥匙即可打开。",
		"紀念品包：無需鑰匙即可打開。",
	} },
	-- (the rolls of a package, in its scene: the kinds of its item, its line in the chat)
	{ "Case key", { "Clé de caisse", "Kistenschlüssel", "Llave de caja", "Chave de caixa", "Ключ от ящика", "상자 열쇠", "箱子钥匙", "箱子鑰匙" } },
	{ "Zone display", { "Display de zone", "Gebiets-Display", "Caja de sobres de zona", "Caixa de pacotes de zona", "Коробка бустеров зоны",
		"지역 디스플레이", "地区补充包盒", "地區補充包盒" } },
	{ "Dungeon display", { "Display de donjon", "Dungeon-Display", "Caja de sobres de mazmorra", "Caixa de pacotes de masmorra",
		"Коробка бустеров подземелья", "던전 디스플레이", "地下城补充包盒", "地城補充包盒" } },
	{ "Case pallet", { "Palette de caisses", "Kistenpalette", "Palé de cajas", "Palete de caixas", "Поддон ящиков", "상자 팔레트", "箱子货盘",
		"箱子貨盤" } },
	{ "Item of the package: %s", { "Objet du paquet : %s", "Gegenstand des Pakets: %s", "Objeto del paquete: %s", "Item do pacote: %s",
		"Предмет из набора: %s", "패키지 아이템: %s", "卡包物品：%s", "卡包物品：%s" } },
	-- (his words of 22 h 07: « quand j'ai déjà un bonus il faut que le nouveau soit en file d'attente avant que l'autre
	-- s'expire »: the buffs in one line, Gifts.lua: G:AddBoost; those that wait over the one under way, UI/Lodging.lua; the
	-- next under way, its toast; the shop of the Winter Veil, UI/DiscoveryPage.lua)
	{ "Waits its turn: %s, from a souvenir package.", { "Attend son tour : %s, d'un paquet souvenir.",
		"Wartet, bis er dran ist: %s, aus einem Souvenirpaket.", "Espera su turno: %s, de un paquete de recuerdo.",
		"Espera a vez: %s, de um pacote de lembrança.", "Ждёт своей очереди: %s, из сувенирного набора.",
		"차례를 기다리는 중: %s, 기념품 패키지 보너스.", "等待生效：%s，来自纪念品包。", "等待生效：%s，來自紀念品包。" } },
	{ "Waits its turn: %s, from %s.", { "Attend son tour : %s, de la part de %s.", "Wartet, bis er dran ist: %s, von %s.",
		"Espera su turno: %s, de parte de %s.", "Espera a vez: %s, de %s.", "Ждёт своей очереди: %s, от %s.",
		"차례를 기다리는 중: %s, %s님의 선물.", "等待生效：%s，来自 %s。", "等待生效：%s，來自 %s。" } },
	{ "Next bonus under way", { "Bonus suivant en cours", "Nächster Bonus läuft", "Siguiente bonificación activa", "Próximo bônus ativo",
		"Следующий бонус действует", "다음 보너스 적용 중", "下一个加成生效中", "下一個加成生效中" } },
	{ "One buff at a time: the next waits its turn, whatever its kind.", {
		"Un buff à la fois : le suivant attend son tour, quelle que soit sa sorte.",
		"Ein Buff nach dem anderen: Der nächste wartet, bis er dran ist, egal welcher Art.",
		"Una bonificación a la vez: la siguiente espera su turno, sea del tipo que sea.",
		"Um bônus por vez: o próximo espera a vez, seja qual for o tipo.",
		"Один бафф за раз: следующий ждёт своей очереди, какого бы вида он ни был.",
		"버프는 한 번에 하나씩: 종류와 상관없이 다음 버프는 차례를 기다립니다.",
		"一次一个增益：下一个等待轮到它，无论种类。",
		"一次一個增益：下一個等待輪到它，無論種類。",
	} },
	{ "/curator packages: open your souvenir packages", {
		"/curator paquets : ouvrir tes paquets souvenir",
		"/curator packages: deine Souvenirpakete öffnen",
		"/curator packages: abrir tus paquetes de recuerdo",
		"/curator packages: abrir seus pacotes de lembrança",
		"/curator packages: открыть сувенирные наборы",
		"/curator packages: 기념품 패키지 열기",
		"/curator packages：打开你的纪念品包",
		"/curator packages：打開你的紀念品包",
	} },
	{ NW1, {
		"De petits problèmes réglés, pour rendre l'expérience de Curator meilleure.",
		"Kleine Probleme behoben, damit das Curator-Erlebnis besser wird.",
		"Pequeños problemas corregidos, para mejorar la experiencia de Curator.",
		"Pequenos problemas corrigidos, para deixar a experiência do Curator melhor.",
		"Небольшие проблемы исправлены, чтобы Curator стал лучше.",
		"Curator 경험을 더 좋게 하기 위해 작은 문제들을 고쳤습니다.",
		"修复了一些小问题，让 Curator 的体验更好。",
		"修正了一些小問題，讓 Curator 的體驗更好。",
	} },
	{ NW2, {
		"J'avais pris une mauvaise décision : je suis revenu dessus.",
		"Ich hatte eine schlechte Entscheidung getroffen: Ich habe sie rückgängig gemacht.",
		"Había tomado una mala decisión: di marcha atrás.",
		"Eu tinha tomado uma decisão ruim: voltei atrás.",
		"Я принял неудачное решение и отменил его.",
		"제가 잘못된 결정을 내렸었는데, 되돌렸습니다.",
		"我之前做了一个错误的决定，现在已经撤回。",
		"我之前做了一個錯誤的決定，現在已經撤回。",
	} },
}
for i, locale in ipairs({ "frFR", "deDE", "esES", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" }) do
	local words = {}
	for _, w in ipairs(WORDS_1156) do
		words[w[1]] = w[2][i]
	end
	Add(locale, words)
	if locale == "esES" then
		Add("esMX", words)
	end
end
