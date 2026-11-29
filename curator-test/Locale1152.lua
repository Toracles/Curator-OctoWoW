-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull

-- (1.15.2, his words of November 20, 21 h 43 and 21 h 50) The words of 1.15.2: the button of the page of the discoveries
-- when two of them last at once (UI/DiscoveryPage.lua: side.other), and the lines of its news (UI/Mandatory.lua: N.NEWS).
-- They go into the tables of Locale.lua (English keys; a missing one falls back to English).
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

local TIP = "Two discoveries are under way: see the other one."
local N1 = "Rubies written as before again: one number with its ruby, one box for a price at the Exchange. Nobody lost any: 1.15.1 only wrote them in gold, silver and red rubies."
local N0 = "Sorry for 1.15.1: its gold, silver and red rubies confused many of you, and the Paladin Collection ended earlier than announced. Thank you for your patience and your messages."
local N2 = "The discovery of the Paladin Collection is back until December 1 at 5:00 (Paris time): its quests, its achievements, its cases as during the event and its key at 1,500 rubies, on its own tab again, under the one of the Weapon Case Classic."
local N3 = "Each case has its own priceless cards again."
local N4 = "The reseller sells boosters again: of a zone, a dungeon or a raid, from an album drawn at random among those you have unlocked, two a week."
local BOUGHT = "Bought: %s, for %s: a booster of %s."
local RANDOM = "A booster of an album of this kind, drawn at random among those you have unlocked."
local N5 = "Dungeons completed: each side of Stratholme counts, as each wing of the Scarlet Monastery, Dire Maul and Blackrock Spire, and the baron of Stratholme is recognized in every language."
local N6 = "A zone is also found by its name when the map of the game does not match it (the Burning Steppes)."
local N7 = "Trades: rubies, cases, displays and pallets can be traded too (the rubies in the box under each side); what comes arrives once the other player's game has saved the trade."
local RUBIES_N = "%s rubies"
local RUBIES_GIVE = "The rubies you give"
local RUBIES_ASK = "The rubies you ask for"
local RIGHT_ALBUM = "Right click: see their album"
local N8 = "The Social tab is back, under All albums: the trades, the guild, the wanted cards and the Exchange. The finds of your guild show each card as it is, its titanforged pattern and its wear; a click inspects it."
local NONE = "No case, display or pallet to give."
ns.NEWS_1152 = { N0, N1, N2, N7, N4, N8, N3, N5, N6 }

Add("frFR", {
	[N8] = "L'onglet Social revient, sous Tous les albums : les échanges, la guilde, les cartes recherchées et la Bourse. Les trouvailles de ta guilde montrent chaque carte telle qu'elle est, son motif de forgé par les Titans et son usure ; un clic l'inspecte.",
	[RIGHT_ALBUM] = "Clic droit : voir son album",
	[RUBIES_N] = "%s rubis",
	[RUBIES_GIVE] = "Les rubis que tu donnes",
	[RUBIES_ASK] = "Les rubis que tu demandes",
	[BOUGHT] = "Acheté : %s, pour %s : un booster de l'album %s.",
	[RANDOM] = "Un booster d'un album de ce genre, tiré au hasard parmi ceux que tu as débloqués.",
	[N0] = "Désolé pour la 1.15.1 : ses rubis d'or, d'argent et rouges ont semé la confusion chez beaucoup d'entre vous, et la Collection Paladin s'est arrêtée plus tôt qu'annoncé. Merci pour votre patience et vos messages.",
	[N7] = "Échanges : les rubis, les caisses, les displays et les palettes s'échangent aussi (les rubis dans la case sous chaque côté) ; ce qui arrive vient une fois l'échange enregistré par le jeu de l'autre joueur.",
	[NONE] = "Aucune caisse, aucun display ni aucune palette à donner.",
	[TIP] = "Deux découvertes sont en cours : voir l'autre.",
	[N1] = "Les rubis écrits comme avant : un seul nombre avec son rubis, une seule case pour un prix à la Bourse. Personne n'en a perdu : la 1.15.1 les écrivait seulement en rubis d'or, d'argent et rouges.",
	[N2] = "La découverte de la Collection Paladin revient jusqu'au 1er décembre à 5 h (heure de Paris) : ses quêtes, ses hauts faits, ses caisses comme pendant l'événement et sa clé à 1 500 rubis, de nouveau dans son propre onglet, sous celui de la Caisse d'armes Classic.",
	[N3] = "Chaque caisse a de nouveau ses propres cartes inestimables.",
	[N4] = "Le revendeur vend de nouveau des boosters : de zone, de donjon ou de raid, d'un album tiré au hasard parmi ceux que tu as débloqués, deux par semaine.",
	[N5] = "Donjons terminés : chaque côté de Stratholme compte, comme chaque aile du Monastère écarlate, de Hache-tripes et du Pic Blackrock, et le baron de Stratholme est reconnu dans toutes les langues.",
	[N6] = "Une zone se reconnaît aussi à son nom quand la carte du jeu ne lui correspond pas (les Steppes ardentes).",
})
Add("deDE", {
	[N8] = "Der Reiter Soziales ist zurück, unter Alle Alben: der Tausch, die Gilde, die gesuchten Karten und die Börse. Die Funde deiner Gilde zeigen jede Karte, wie sie ist, mit ihrem Titanenmuster und ihrer Abnutzung; ein Klick sieht sie sich genau an.",
	[RIGHT_ALBUM] = "Rechtsklick: Album ansehen",
	[RUBIES_N] = "%s Rubine",
	[RUBIES_GIVE] = "Die Rubine, die du gibst",
	[RUBIES_ASK] = "Die Rubine, die du verlangst",
	[BOUGHT] = "Gekauft: %s für %s: ein Booster des Albums %s.",
	[RANDOM] = "Ein Booster eines Albums dieser Art, zufällig gezogen unter denen, die du freigeschaltet hast.",
	[N0] = "Entschuldigung für 1.15.1: Ihre Gold-, Silber- und roten Rubine haben viele von euch verwirrt, und die Paladin-Kollektion endete früher als angekündigt. Danke für eure Geduld und eure Nachrichten.",
	[N7] = "Tausch: Auch Rubine, Kisten, Displays und Paletten lassen sich tauschen (die Rubine im Feld unter jeder Seite); was kommt, trifft ein, sobald das Spiel des anderen den Tausch gespeichert hat.",
	[NONE] = "Keine Kiste, kein Display und keine Palette zu geben.",
	[TIP] = "Zwei Entdeckungen laufen: die andere ansehen.",
	[N1] = "Rubine wieder wie früher: eine Zahl mit ihrem Rubin, ein Feld für einen Preis an der Börse. Niemand hat welche verloren: 1.15.1 schrieb sie nur in Gold-, Silber- und roten Rubinen.",
	[N2] = "Die Entdeckung der Paladin-Kollektion ist zurück bis zum 1. Dezember, 5:00 Uhr (Pariser Zeit): ihre Quests, ihre Erfolge, ihre Kisten wie während des Ereignisses und ihr Schlüssel für 1.500 Rubine, wieder mit eigenem Reiter, unter dem der Waffenkiste Classic.",
	[N3] = "Jede Kiste hat wieder ihre eigenen unbezahlbaren Karten.",
	[N4] = "Der Wiederverkäufer verkauft wieder Booster: Zone, Dungeon oder Schlachtzug, aus einem zufällig gezogenen Album unter denen, die du freigeschaltet hast, zwei pro Woche.",
	[N5] = "Abgeschlossene Dungeons: jede Seite von Stratholme zählt, ebenso jeder Flügel des Scharlachroten Klosters, von Düsterbruch und der Blackrockspitze, und der Baron von Stratholme wird in jeder Sprache erkannt.",
	[N6] = "Eine Zone wird auch an ihrem Namen erkannt, wenn die Karte des Spiels nicht zu ihr passt (die Brennende Steppe).",
})
local ES = {
	[N8] = "La pestaña Social vuelve, debajo de Todos los álbumes: los intercambios, la hermandad, las cartas buscadas y la Bolsa. Los hallazgos de tu hermandad muestran cada carta tal como es, con su motivo de forjada por los titanes y su desgaste; un clic la inspecciona.",
	[RIGHT_ALBUM] = "Clic derecho: ver su álbum",
	[RUBIES_N] = "%s rubíes",
	[RUBIES_GIVE] = "Los rubíes que das",
	[RUBIES_ASK] = "Los rubíes que pides",
	[BOUGHT] = "Comprado: %s por %s: un sobre del álbum %s.",
	[RANDOM] = "Un sobre de un álbum de este tipo, elegido al azar entre los que has desbloqueado.",
	[N0] = "Perdón por la 1.15.1: sus rubíes de oro, de plata y rojos confundieron a muchos, y la Colección Paladín terminó antes de lo anunciado. Gracias por la paciencia y por los mensajes.",
	[N7] = "Intercambios: los rubíes, las cajas, las cajas de sobres y los palés también se intercambian (los rubíes en la casilla bajo cada lado); lo que llega aparece cuando el juego del otro jugador guarda el intercambio.",
	[NONE] = "No hay cajas, cajas de sobres ni palés para dar.",
	[TIP] = "Hay dos descubrimientos en curso: ver el otro.",
	[N1] = "Los rubíes se escriben como antes: un solo número con su rubí, una sola casilla para un precio en la Bolsa. Nadie perdió ninguno: la 1.15.1 solo los escribía en rubíes de oro, de plata y rojos.",
	[N2] = "El descubrimiento de la Colección Paladín vuelve hasta el 1 de diciembre a las 5:00 (hora de París): sus misiones, sus logros, sus cajas como durante el evento y su llave a 1500 rubíes, de nuevo con su propia pestaña, debajo de la de la Caja de armas Classic.",
	[N3] = "Cada caja vuelve a tener sus propias cartas invaluables.",
	[N4] = "El revendedor vuelve a vender sobres: de zona, de mazmorra o de banda, de un álbum elegido al azar entre los que has desbloqueado, dos por semana.",
	[N5] = "Mazmorras completadas: cada lado de Stratholme cuenta, como cada ala del Monasterio Escarlata, de La Masacre y de la Cumbre de Roca Negra, y el barón de Stratholme se reconoce en todos los idiomas.",
	[N6] = "Una zona también se reconoce por su nombre cuando el mapa del juego no le corresponde (Las Estepas Ardientes).",
}
Add("esES", ES)
Add("esMX", ES)
Add("ptBR", {
	[N8] = "A aba Social volta, abaixo de Todos os álbuns: as trocas, a guilda, as cartas procuradas e a Bolsa. Os achados da sua guilda mostram cada carta como ela é, com o padrão de forjada pelos titãs e o desgaste; um clique a inspeciona.",
	[RIGHT_ALBUM] = "Clique direito: ver o álbum",
	[RUBIES_N] = "%s rubis",
	[RUBIES_GIVE] = "Os rubis que você dá",
	[RUBIES_ASK] = "Os rubis que você pede",
	[BOUGHT] = "Comprado: %s por %s: um pacote do álbum %s.",
	[RANDOM] = "Um pacote de um álbum deste tipo, sorteado entre os que você desbloqueou.",
	[N0] = "Desculpem pela 1.15.1: os rubis de ouro, de prata e vermelhos confundiram muita gente, e a Coleção Paladino terminou antes do anunciado. Obrigado pela paciência e pelas mensagens.",
	[N7] = "Trocas: rubis, caixas, caixas de pacotes e paletes também podem ser trocados (os rubis na caixa embaixo de cada lado); o que chega aparece quando o jogo do outro jogador salva a troca.",
	[NONE] = "Nenhuma caixa, caixa de pacotes nem palete para dar.",
	[TIP] = "Há duas descobertas em andamento: ver a outra.",
	[N1] = "Os rubis escritos como antes: um só número com seu rubi, uma só caixa para um preço na Bolsa. Ninguém perdeu nenhum: a 1.15.1 só os escrevia em rubis de ouro, de prata e vermelhos.",
	[N2] = "A descoberta da Coleção Paladino volta até 1º de dezembro às 5:00 (horário de Paris): suas missões, suas conquistas, suas caixas como durante o evento e sua chave a 1.500 rubis, de novo com sua própria aba, abaixo da aba da Caixa de Armas Classic.",
	[N3] = "Cada caixa volta a ter suas próprias cartas inestimáveis.",
	[N4] = "O revendedor volta a vender pacotes: de zona, de masmorra ou de raide, de um álbum sorteado entre os que você desbloqueou, dois por semana.",
	[N5] = "Masmorras concluídas: cada lado de Stratholme conta, assim como cada ala do Monastério Escarlate, de Gládio Cruel e do Pico da Rocha Negra, e o barão de Stratholme é reconhecido em todos os idiomas.",
	[N6] = "Uma zona também é reconhecida pelo nome quando o mapa do jogo não corresponde a ela (as Estepes Ardentes).",
})
Add("ruRU", {
	[N8] = "Вкладка «Общение» вернулась, под «Все альбомы»: обмен, гильдия, искомые карты и Биржа. Находки твоей гильдии показывают каждую карту такой, какая она есть, с её узором «Выкованная титанами» и износом; щелчок открывает её для осмотра.",
	[RIGHT_ALBUM] = "Правый щелчок: открыть альбом",
	[RUBIES_N] = "%s рубинов",
	[RUBIES_GIVE] = "Рубины, которые ты отдаёшь",
	[RUBIES_ASK] = "Рубины, которые ты просишь",
	[BOUGHT] = "Куплено: %s за %s: бустер альбома %s.",
	[RANDOM] = "Бустер альбома этого типа, выбранного случайно среди открытых тобой.",
	[N0] = "Простите за 1.15.1: золотые, серебряные и красные рубины многих запутали, а «Коллекция паладина» закончилась раньше обещанного. Спасибо за терпение и ваши сообщения.",
	[N7] = "Обмен: рубины, ящики, коробки и поддоны тоже можно обменивать (рубины в поле под каждой стороной); полученное приходит, когда игра другой стороны сохранит обмен.",
	[NONE] = "Нет ящиков, коробок или поддонов, которые можно отдать.",
	[TIP] = "Идут две премьеры: посмотреть другую.",
	[N1] = "Рубины снова пишутся как раньше: одно число со своим рубином, одно поле для цены на Бирже. Никто ничего не потерял: 1.15.1 лишь писала их золотыми, серебряными и красными рубинами.",
	[N2] = "Премьера «Коллекции паладина» вернулась до 1 декабря, 5:00 (по Парижу): её задания, достижения, ящики как во время события и ключ за 1 500 рубинов, снова на своей вкладке, под вкладкой «Оружейного ящика Classic».",
	[N3] = "У каждого ящика снова свои бесценные карты.",
	[N4] = "Перекупщик снова продаёт бустеры: зоны, подземелья или рейда, из альбома, выбранного случайно среди открытых тобой, два в неделю.",
	[N5] = "Пройденные подземелья: каждая сторона Стратхольма засчитывается, как и каждое крыло Монастыря Алого Ордена, Забытого Города и Вершины Черной Горы, а барон Стратхольма распознаётся на всех языках.",
	[N6] = "Зона теперь узнаётся и по названию, если карта игры ей не соответствует (Пылающие степи).",
})
Add("koKR", {
	[N8] = "소셜 탭이 모든 앨범 아래로 돌아왔습니다: 교환, 길드, 찾는 카드, 거래소. 길드의 발견은 각 카드를 있는 그대로, 티탄벼림 무늬와 마모까지 보여 주며, 클릭하면 살펴볼 수 있습니다.",
	[RIGHT_ALBUM] = "우클릭: 앨범 보기",
	[RUBIES_N] = "루비 %s개",
	[RUBIES_GIVE] = "주는 루비",
	[RUBIES_ASK] = "요청하는 루비",
	[BOUGHT] = "구매: %s, %s: %s 앨범의 부스터.",
	[RANDOM] = "이 종류의 앨범 중 잠금 해제한 앨범에서 무작위로 고른 부스터입니다.",
	[N0] = "1.15.1에 대해 사과드립니다: 금, 은, 붉은 루비 표기가 많은 분들을 혼란스럽게 했고, 성기사 컬렉션이 예고보다 일찍 끝났습니다. 기다려 주시고 메시지를 보내 주셔서 감사합니다.",
	[N7] = "교환: 루비, 상자, 디스플레이, 팔레트도 교환할 수 있습니다(루비는 각 쪽 아래의 칸에). 받은 것은 상대의 게임이 교환을 저장하면 도착합니다.",
	[NONE] = "줄 수 있는 상자, 디스플레이, 팔레트가 없습니다.",
	[TIP] = "두 가지 발견이 진행 중입니다: 다른 하나 보기.",
	[N1] = "루비가 다시 예전처럼 표시됩니다: 루비와 함께 숫자 하나, 거래소의 가격 입력 칸 하나. 아무도 잃지 않았습니다: 1.15.1은 금, 은, 붉은 루비로 나누어 썼을 뿐입니다.",
	[N2] = "성기사 컬렉션 발견이 12월 1일 5:00(파리 시간)까지 돌아옵니다: 퀘스트, 업적, 이벤트 기간과 같은 상자 획득, 1,500 루비 열쇠. 다시 자체 탭이 생겼으며, 무기 상자 Classic 탭 아래에 있습니다.",
	[N3] = "각 상자가 다시 고유한 무가지보 카드를 가집니다.",
	[N4] = "재판매상이 다시 부스터를 판매합니다: 지역, 던전 또는 공격대, 잠금 해제한 앨범 중 무작위로 고른 앨범의 부스터, 주당 두 개.",
	[N5] = "던전 완료: 스트라솔룸의 각 구역이 집계되며, 붉은십자군 수도원, 혈투의 전장, 검은바위 첨탑의 각 구역도 마찬가지입니다. 스트라솔룸의 남작은 모든 언어에서 인식됩니다.",
	[N6] = "게임 지도가 맞지 않을 때도 지역 이름으로 인식합니다(불타는 평원).",
})
Add("zhCN", {
	[N8] = "社交标签页回来了，位于所有收藏册下方：交易、公会、寻找的卡牌和交易所。公会的发现会如实显示每张卡牌，包括泰坦造物的图案和磨损；点击即可检视。",
	[RIGHT_ALBUM] = "右键：查看其收藏册",
	[RUBIES_N] = "%s 颗红宝石",
	[RUBIES_GIVE] = "你给出的红宝石",
	[RUBIES_ASK] = "你索要的红宝石",
	[BOUGHT] = "已购买：%s，花费 %s：%s 收藏册的补充包。",
	[RANDOM] = "从你已解锁的此类收藏册中随机抽取一本的补充包。",
	[N0] = "很抱歉 1.15.1 带来的困扰：金、银、红宝石的写法让很多人感到困惑，圣骑士收藏也比预告的更早结束。感谢大家的耐心和留言。",
	[N7] = "交易：红宝石、箱子、补充包盒和货盘也可以交易（红宝石填在每一方下方的输入框中）；对方的游戏保存交易后，收到的物品才会到达。",
	[NONE] = "没有可赠送的箱子、补充包盒或货盘。",
	[TIP] = "两个发现活动正在进行：查看另一个。",
	[N1] = "红宝石恢复以前的写法：一个数字加它的红宝石，交易所的价格只有一个输入框。没有人损失：1.15.1 只是把它们写成金、银、红宝石。",
	[N2] = "圣骑士收藏的发现活动回归，持续到12月1日5:00（巴黎时间）：其任务、成就、与活动期间相同的箱子掉落，以及1500红宝石的钥匙，并重新拥有自己的标签页，位于经典武器箱的标签页下方。",
	[N3] = "每个箱子重新拥有自己的无价卡牌。",
	[N4] = "转卖商重新出售补充包：地区、地下城或团队副本，来自从你已解锁的收藏册中随机抽取的一本，每周两个。",
	[N5] = "完成地下城：斯坦索姆的每一侧都计数，血色修道院、厄运之槌和黑石塔的每个区域也是如此，斯坦索姆的男爵在所有语言中都能识别。",
	[N6] = "当游戏地图不对应时，也可以通过名称识别地区（燃烧平原）。",
})
Add("zhTW", {
	[N8] = "社交分頁回來了，位於所有收藏冊下方：交易、公會、尋找的卡牌和交易所。公會的發現會如實顯示每張卡牌，包括泰坦鑄造的圖案和磨損；點擊即可檢視。",
	[RIGHT_ALBUM] = "右鍵：查看其收藏冊",
	[RUBIES_N] = "%s 顆紅寶石",
	[RUBIES_GIVE] = "你給出的紅寶石",
	[RUBIES_ASK] = "你索要的紅寶石",
	[BOUGHT] = "已購買：%s，花費 %s：%s 收藏冊的補充包。",
	[RANDOM] = "從你已解鎖的此類收藏冊中隨機抽取一本的補充包。",
	[N0] = "很抱歉 1.15.1 帶來的困擾：金、銀、紅寶石的寫法讓很多人感到困惑，聖騎士收藏也比預告的更早結束。感謝大家的耐心和留言。",
	[N7] = "交易：紅寶石、箱子、補充包盒和貨盤也可以交易（紅寶石填在每一方下方的輸入框中）；對方的遊戲儲存交易後，收到的物品才會到達。",
	[NONE] = "沒有可贈送的箱子、補充包盒或貨盤。",
	[TIP] = "兩個發現活動正在進行：查看另一個。",
	[N1] = "紅寶石恢復以前的寫法：一個數字加它的紅寶石，交易所的價格只有一個輸入框。沒有人損失：1.15.1 只是把它們寫成金、銀、紅寶石。",
	[N2] = "聖騎士收藏的發現活動回歸，持續到12月1日5:00（巴黎時間）：其任務、成就、與活動期間相同的箱子掉落，以及1500紅寶石的鑰匙，並重新擁有自己的分頁，位於經典武器箱的分頁下方。",
	[N3] = "每個箱子重新擁有自己的無價卡牌。",
	[N4] = "轉賣商重新出售補充包：地區、地城或團隊副本，來自從你已解鎖的收藏冊中隨機抽取的一本，每週兩個。",
	[N5] = "完成地城：斯坦索姆的每一側都計數，血色修道院、厄運之槌和黑石塔的每個區域也是如此，斯坦索姆的男爵在所有語言中都能識別。",
	[N6] = "當遊戲地圖不對應時，也可以透過名稱識別地區（燃燒平原）。",
})
