-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull

-- (1.16.0) The words of 1.16.0: the Weapon Case Classic (Data/CrateWeapon.lua), its industrial rank (UI/Crate.lua:
-- CR.RANKS[0]). They go into the tables of Locale.lua (English keys; a missing one falls back to English). The names
-- of its weapons, their tooltips: the game's, in its language.
local T = ns.LocaleTables

local function Add(locale, words)
	local dst = T and T[locale]
	if not dst then
		return
	end
	for k, v in pairs(words) do
		dst[k] = v
	end
end

Add("frFR", {
	["Industrial"] = "Industriel",
	["Weapon Case Classic"] = "Caisse d'armes Classic",
	["Weapon Classic"] = "Armes Classic",
	["Weapon Case Classic Collection"] = "Collection Caisse d'armes Classic",
})

Add("deDE", {
	["Industrial"] = "Industriell",
	["Weapon Case Classic"] = "Waffenkiste Classic",
	["Weapon Classic"] = "Waffen Classic",
	["Weapon Case Classic Collection"] = "Kollektion Waffenkiste Classic",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Industrial"] = "Industrial",
		["Weapon Case Classic"] = "Caja de armas Classic",
		["Weapon Classic"] = "Armas Classic",
		["Weapon Case Classic Collection"] = "Colección Caja de armas Classic",
	})
end

Add("ptBR", {
	["Industrial"] = "Industrial",
	["Weapon Case Classic"] = "Caixa de Armas Classic",
	["Weapon Classic"] = "Armas Classic",
	["Weapon Case Classic Collection"] = "Coleção Caixa de Armas Classic",
})

Add("ruRU", {
	["Industrial"] = "Промышленное",
	["Weapon Case Classic"] = "Оружейный ящик Classic",
	["Weapon Classic"] = "Оружие Classic",
	["Weapon Case Classic Collection"] = "Коллекция «Оружейный ящик Classic»",
})

Add("koKR", {
	["Industrial"] = "산업",
	["Weapon Case Classic"] = "무기 상자 Classic",
	["Weapon Classic"] = "무기 Classic",
	["Weapon Case Classic Collection"] = "무기 상자 Classic 컬렉션",
})

Add("zhCN", {
	["Industrial"] = "工业级",
	["Weapon Case Classic"] = "经典武器箱",
	["Weapon Classic"] = "经典武器",
	["Weapon Case Classic Collection"] = "经典武器箱收藏",
})

Add("zhTW", {
	["Industrial"] = "工業級",
	["Weapon Case Classic"] = "經典武器箱",
	["Weapon Classic"] = "經典武器",
	["Weapon Case Classic Collection"] = "經典武器箱收藏",
})

-- (26 November) The words of the lounge of Curator, a chat channel of the game (Channel.lua, UI/Options.lua, Core.lua).
-- ("Later": Locale114l.lua.)
Add("frFR", {
	["The lounge of Curator"] =
		"Le salon Curator",
	["Chat with the other collectors"] =
		"Discute avec les autres collectionneurs",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"Un canal de discussion du jeu pour les joueurs de Curator de ta faction sur ton royaume : parle cartes, échanges et tirages, et montre tes cartes (Maj-clic sur une carte : tous ceux qui ont Curator peuvent l'ouvrir).",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"Tu peux le quitter ou y revenir quand tu veux : dans les options de Curator, ou avec /curator chat.",
	["Join"] =
		"Rejoindre",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"Le salon Curator : un canal de discussion des collectionneurs (ta faction, ton royaume)",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"Tu as rejoint le salon Curator (canal %d). Pour y écrire : /%d puis ton message.",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"Tu as quitté le salon Curator. Pour revenir : /curator chat, ou les options de Curator.",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"Le jeu ne t'a pas laissé rejoindre le salon Curator pour l'instant. Réessaie plus tard : /curator chat.",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"Le salon Curator : rejoins-le quand tu veux avec /curator chat, ou dans les options de Curator.",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat : le salon Curator, un canal de discussion des collectionneurs (/curator chat off pour le quitter)",
})

Add("deDE", {
	["The lounge of Curator"] =
		"Die Curator-Lounge",
	["Chat with the other collectors"] =
		"Chatte mit den anderen Sammlern",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"Ein Chatkanal des Spiels für die Curator-Spieler deiner Fraktion auf deinem Realm: Sprich über Karten, Tausch und Ziehungen und zeig dort deine Karten (Umschalt-Klick auf eine Karte: Alle mit Curator können sie öffnen).",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"Verlass sie oder komm jederzeit zurück: in den Optionen von Curator oder mit /curator chat.",
	["Join"] =
		"Beitreten",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"Die Curator-Lounge: ein Chatkanal der Sammler (deine Fraktion, dein Realm)",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"Du bist der Curator-Lounge beigetreten (Kanal %d). Zum Schreiben: /%d und deine Nachricht.",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"Du hast die Curator-Lounge verlassen. Zurück: /curator chat oder die Optionen von Curator.",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"Das Spiel hat dich der Curator-Lounge gerade nicht beitreten lassen. Versuch es später noch mal: /curator chat.",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"Die Curator-Lounge: Tritt ihr bei, wann du willst, mit /curator chat oder in den Optionen von Curator.",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat: die Curator-Lounge, ein Chatkanal der Sammler (/curator chat off zum Verlassen)",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["The lounge of Curator"] =
			"El salón de Curator",
		["Chat with the other collectors"] =
			"Habla con los demás coleccionistas",
		["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
			"Un canal de chat del juego para los jugadores de Curator de tu facción en tu reino: habla de cartas, intercambios y tiradas, y muestra tus cartas (Mayús-clic en una carta: todos los que tienen Curator pueden abrirla).",
		["Leave it or come back at any time: the options of Curator, or /curator chat."] =
			"Sal o vuelve cuando quieras: en las opciones de Curator o con /curator chat.",
		["Join"] =
			"Unirse",
		["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
			"El salón de Curator: un canal de chat de los coleccionistas (tu facción, tu reino)",
		["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
			"Te has unido al salón de Curator (canal %d). Para escribir: /%d y tu mensaje.",
		["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
			"Has salido del salón de Curator. Para volver: /curator chat o las opciones de Curator.",
		["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
			"El juego no te ha dejado unirte al salón de Curator por ahora. Inténtalo más tarde: /curator chat.",
		["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
			"El salón de Curator: únete cuando quieras con /curator chat o en las opciones de Curator.",
		["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
			"/curator chat: el salón de Curator, un canal de chat de los coleccionistas (/curator chat off para salir)",
	})
end

Add("ptBR", {
	["The lounge of Curator"] =
		"O salão do Curator",
	["Chat with the other collectors"] =
		"Converse com os outros colecionadores",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"Um canal de bate-papo do jogo para os jogadores do Curator da sua facção no seu reino: fale de cartas, trocas e aberturas, e mostre suas cartas (Shift-clique numa carta: todos com o Curator podem abri-la).",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"Saia ou volte quando quiser: nas opções do Curator ou com /curator chat.",
	["Join"] =
		"Entrar",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"O salão do Curator: um canal de bate-papo dos colecionadores (sua facção, seu reino)",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"Você entrou no salão do Curator (canal %d). Para escrever: /%d e sua mensagem.",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"Você saiu do salão do Curator. Para voltar: /curator chat ou as opções do Curator.",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"O jogo não deixou você entrar no salão do Curator por enquanto. Tente mais tarde: /curator chat.",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"O salão do Curator: entre quando quiser com /curator chat ou nas opções do Curator.",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat: o salão do Curator, um canal de bate-papo dos colecionadores (/curator chat off para sair)",
})

Add("ruRU", {
	["The lounge of Curator"] =
		"Гостиная Curator",
	["Chat with the other collectors"] =
		"Общайся с другими коллекционерами",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"Игровой канал чата для игроков Curator твоей фракции в твоём игровом мире: обсуждай карты, обмены и находки и показывай свои карты (Shift-клик по карте: её может открыть любой, у кого есть Curator).",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"Выйти или вернуться можно в любой момент: в настройках Curator или командой /curator chat.",
	["Join"] =
		"Присоединиться",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"Гостиная Curator: канал чата коллекционеров (твоя фракция, твой мир)",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"Ты в гостиной Curator (канал %d). Чтобы писать туда: /%d и твоё сообщение.",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"Ты покинул гостиную Curator. Чтобы вернуться: /curator chat или настройки Curator.",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"Игра пока не пустила тебя в гостиную Curator. Попробуй позже: /curator chat.",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"Гостиная Curator: присоединяйся когда захочешь командой /curator chat или в настройках Curator.",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat: гостиная Curator, канал чата коллекционеров (/curator chat off, чтобы выйти)",
})

Add("koKR", {
	["The lounge of Curator"] =
		"Curator 라운지",
	["Chat with the other collectors"] =
		"다른 수집가들과 대화하세요",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"같은 서버, 같은 진영의 Curator 플레이어를 위한 게임 대화 채널입니다. 카드, 교환, 뽑기 이야기를 나누고 카드를 보여주세요 (카드를 Shift-클릭: Curator가 있는 사람은 누구나 열어볼 수 있습니다).",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"언제든지 나가거나 다시 들어올 수 있습니다: Curator 설정 또는 /curator chat.",
	["Join"] =
		"참여하기",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"Curator 라운지: 수집가 대화 채널 (내 진영, 내 서버)",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"Curator 라운지에 참여했습니다 (채널 %d). 글을 쓰려면: /%d 뒤에 메시지를 입력하세요.",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"Curator 라운지에서 나갔습니다. 돌아오려면: /curator chat 또는 Curator 설정.",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"지금은 게임이 Curator 라운지 참여를 허락하지 않았습니다. 나중에 다시 시도하세요: /curator chat.",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"Curator 라운지: 원할 때 /curator chat 또는 Curator 설정에서 참여하세요.",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat: Curator 라운지, 수집가 대화 채널 (/curator chat off로 나가기)",
})

Add("zhCN", {
	["The lounge of Curator"] =
		"Curator 交流厅",
	["Chat with the other collectors"] =
		"和其他收藏家聊天",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"一个游戏内聊天频道，供你所在服务器、同阵营的 Curator 玩家使用：聊卡牌、交易和开包，并在这里展示你的卡牌（Shift+点击卡牌：所有装有 Curator 的人都能打开它）。",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"你可以随时离开或回来：在 Curator 的设置中，或输入 /curator chat。",
	["Join"] =
		"加入",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"Curator 交流厅：收藏家的聊天频道（你的阵营、你的服务器）",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"你已加入 Curator 交流厅（频道 %d）。发言：输入 /%d 加上你的消息。",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"你已离开 Curator 交流厅。想回来：/curator chat，或 Curator 的设置。",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"游戏暂时没有让你加入 Curator 交流厅。请稍后再试：/curator chat。",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"Curator 交流厅：随时可以通过 /curator chat 或 Curator 的设置加入。",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat：Curator 交流厅，收藏家的聊天频道（/curator chat off 离开）",
})

Add("zhTW", {
	["The lounge of Curator"] =
		"Curator 交流廳",
	["Chat with the other collectors"] =
		"和其他收藏家聊天",
	["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."] =
		"一個遊戲內聊天頻道，供你所在伺服器、同陣營的 Curator 玩家使用：聊卡牌、交易和開包，並在這裡展示你的卡牌（Shift+點擊卡牌：所有裝有 Curator 的人都能打開它）。",
	["Leave it or come back at any time: the options of Curator, or /curator chat."] =
		"你可以隨時離開或回來：在 Curator 的設定中，或輸入 /curator chat。",
	["Join"] =
		"加入",
	["The lounge of Curator: a chat channel of the collectors (your faction, your realm)"] =
		"Curator 交流廳：收藏家的聊天頻道（你的陣營、你的伺服器）",
	["You joined the lounge of Curator (channel %d). To write there: /%d and your message."] =
		"你已加入 Curator 交流廳（頻道 %d）。發言：輸入 /%d 加上你的訊息。",
	["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."] =
		"你已離開 Curator 交流廳。想回來：/curator chat，或 Curator 的設定。",
	["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."] =
		"遊戲暫時沒有讓你加入 Curator 交流廳。請稍後再試：/curator chat。",
	["The lounge of Curator: join it whenever you like with /curator chat, or in the options of Curator."] =
		"Curator 交流廳：隨時可以透過 /curator chat 或 Curator 的設定加入。",
	["/curator chat: the lounge of Curator, a chat channel of the collectors (/curator chat off to leave it)"] =
		"/curator chat：Curator 交流廳，收藏家的聊天頻道（/curator chat off 離開）",
})

-- (26 November) The tab of the lounge on the chat (Channel.lua: CH:Tab), its tooltip.
Add("frFR", {
	["Click: write in the lounge (channel %d)."] =
		"Clic : écrire dans le salon (canal %d).",
	["Click: join the lounge."] =
		"Clic : rejoindre le salon.",
	["To leave it: the options of Curator, or /curator chat off."] =
		"Pour le quitter : les options de Curator, ou /curator chat off.",
})

Add("deDE", {
	["Click: write in the lounge (channel %d)."] =
		"Klick: in der Lounge schreiben (Kanal %d).",
	["Click: join the lounge."] =
		"Klick: der Lounge beitreten.",
	["To leave it: the options of Curator, or /curator chat off."] =
		"Zum Verlassen: die Optionen von Curator oder /curator chat off.",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Click: write in the lounge (channel %d)."] =
			"Clic: escribir en el salón (canal %d).",
		["Click: join the lounge."] =
			"Clic: unirse al salón.",
		["To leave it: the options of Curator, or /curator chat off."] =
			"Para salir: las opciones de Curator o /curator chat off.",
	})
end

Add("ptBR", {
	["Click: write in the lounge (channel %d)."] =
		"Clique: escrever no salão (canal %d).",
	["Click: join the lounge."] =
		"Clique: entrar no salão.",
	["To leave it: the options of Curator, or /curator chat off."] =
		"Para sair: as opções do Curator ou /curator chat off.",
})

Add("ruRU", {
	["Click: write in the lounge (channel %d)."] =
		"Щелчок: написать в гостиную (канал %d).",
	["Click: join the lounge."] =
		"Щелчок: присоединиться к гостиной.",
	["To leave it: the options of Curator, or /curator chat off."] =
		"Чтобы выйти: настройки Curator или /curator chat off.",
})

Add("koKR", {
	["Click: write in the lounge (channel %d)."] =
		"클릭: 라운지에 글쓰기 (채널 %d).",
	["Click: join the lounge."] =
		"클릭: 라운지 참여하기.",
	["To leave it: the options of Curator, or /curator chat off."] =
		"나가려면: Curator 설정 또는 /curator chat off.",
})

Add("zhCN", {
	["Click: write in the lounge (channel %d)."] =
		"点击：在交流厅发言（频道 %d）。",
	["Click: join the lounge."] =
		"点击：加入交流厅。",
	["To leave it: the options of Curator, or /curator chat off."] =
		"想离开：Curator 的设置，或 /curator chat off。",
})

Add("zhTW", {
	["Click: write in the lounge (channel %d)."] =
		"點擊：在交流廳發言（頻道 %d）。",
	["Click: join the lounge."] =
		"點擊：加入交流廳。",
	["To leave it: the options of Curator, or /curator chat off."] =
		"想離開：Curator 的設定，或 /curator chat off。",
})

-- (26 November) The lounge asked at each login until joined or turned off (Channel.lua: its window closed without joining).
Add("frFR", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"Le salon Curator : il te sera redemandé à ta prochaine connexion. Rejoins-le maintenant avec /curator chat ; pour ne plus qu'on te le demande, désactive-le dans les options de Curator.",
})

Add("deDE", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"Die Curator-Lounge: Beim nächsten Login wirst du erneut gefragt. Tritt jetzt mit /curator chat bei; um nicht mehr gefragt zu werden, schalte sie in den Optionen von Curator aus.",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
			"El salón de Curator: se te volverá a preguntar en tu próxima conexión. Únete ahora con /curator chat; para que no se te pregunte más, desactívalo en las opciones de Curator.",
	})
end

Add("ptBR", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"O salão do Curator: vamos perguntar de novo no seu próximo login. Entre agora com /curator chat; para não ser mais perguntado, desative-o nas opções do Curator.",
})

Add("ruRU", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"Гостиная Curator: мы спросим снова при следующем входе. Присоединиться сейчас: /curator chat; чтобы больше не спрашивать, отключи её в настройках Curator.",
})

Add("koKR", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"Curator 라운지: 다음 접속 때 다시 물어봅니다. 지금 참여하려면 /curator chat, 더 이상 묻지 않게 하려면 Curator 설정에서 끄세요.",
})

Add("zhCN", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"Curator 交流厅：下次登录时会再次询问。现在加入：/curator chat；不想再被询问：在 Curator 的设置中关闭它。",
})

Add("zhTW", {
	["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."] =
		"Curator 交流廳：下次登入時會再次詢問。現在加入：/curator chat；不想再被詢問：在 Curator 的設定中關閉它。",
})

-- (26 November, the patch list, bug 4) The Bourse in the game, its filters answered by nothing of its selection (UI/Market.lua).
Add("frFR", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"Rien dans ta sélection ne répond à ces filtres : le jeu ne montre qu'une partie du marché (ce qui te manque et tes favoris d'abord). Toutes les annonces sont sur le site : %s ; une étoile là-bas fait passer une chose en premier ici.",
})

Add("deDE", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"Nichts in deiner Auswahl entspricht diesen Filtern: Das Spiel zeigt nur einen Teil des Marktes (was dir fehlt und deine Favoriten zuerst). Alle Angebote stehen auf der Website: %s; ein Stern dort bringt etwas hier nach vorne.",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
			"Nada de tu selección cumple estos filtros: el juego solo muestra una parte del mercado (lo que te falta y tus favoritos primero). Todos los anuncios están en la web: %s; una estrella allí pone algo primero aquí.",
	})
end

Add("ptBR", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"Nada da sua seleção corresponde a esses filtros: o jogo mostra só uma parte do mercado (o que te falta e seus favoritos primeiro). Todos os anúncios estão no site: %s; uma estrela lá coloca algo em primeiro aqui.",
})

Add("ruRU", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"В твоей подборке нет ничего под эти фильтры: игра показывает только часть рынка (сначала то, чего у тебя нет, и избранное). Все объявления есть на сайте: %s; звезда там поднимает предмет здесь наверх.",
})

Add("koKR", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"선택 목록에 이 필터에 맞는 물품이 없습니다. 게임에는 시장의 일부만 보입니다 (부족한 것과 즐겨찾기 먼저). 모든 판매 목록은 웹사이트에 있습니다: %s. 그곳에서 별표를 달면 여기서 먼저 보입니다.",
})

Add("zhCN", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"你的精选中没有符合这些筛选条件的物品：游戏里只显示市场的一部分（先显示你缺少的和你的收藏）。所有在售物品都在网站上：%s；在那里加星标，它会在这里优先显示。",
})

Add("zhTW", {
	["None of your selection answers these filters: the game shows only a part of the market (what you lack and your favorites first). Every listing is on the website: %s; a star there brings a thing here first."] =
		"你的精選中沒有符合這些篩選條件的物品：遊戲裡只顯示市場的一部分（先顯示你缺少的和你的收藏）。所有在售物品都在網站上：%s；在那裡加星號，它會在這裡優先顯示。",
})

-- (28 November, the patch list, bug 18) The frame that moves the alerts: a right click closes it too (UI/Live.lua).
Add("frFR", {
	["Drag to move them, then Done (or a right click on them)."] =
		"Fais-les glisser, puis Terminé (ou un clic droit dessus).",
})

Add("deDE", {
	["Drag to move them, then Done (or a right click on them)."] =
		"Zieh sie, dann Fertig (oder ein Rechtsklick darauf).",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Drag to move them, then Done (or a right click on them)."] =
			"Arrástralos y luego Listo (o un clic derecho encima).",
	})
end

Add("ptBR", {
	["Drag to move them, then Done (or a right click on them)."] =
		"Arraste-os e depois Pronto (ou um clique com o botão direito neles).",
})

Add("ruRU", {
	["Drag to move them, then Done (or a right click on them)."] =
		"Перетащите их, затем «Готово» (или щелкните по ним правой кнопкой).",
})

Add("koKR", {
	["Drag to move them, then Done (or a right click on them)."] =
		"끌어서 옮긴 뒤 완료를 누르세요 (또는 그 위에서 오른쪽 클릭).",
})

Add("zhCN", {
	["Drag to move them, then Done (or a right click on them)."] =
		"拖动它们，然后点击完成（或在上面点击右键）。",
})

Add("zhTW", {
	["Drag to move them, then Done (or a right click on them)."] =
		"拖動它們，然後點擊完成（或在上面點擊右鍵）。",
})

-- (28 November, his words: « Faut un bouton pour retirer la case de protection avec la note! ») A copy appraised taken out
-- of its case (Expertise.lua: E:Crack; Cases.lua: CS:Crack; UI/Expertise.lua, UI/CaseDetail.lua).
Add("frFR", {
	["Take out of its case"] = "Sortir du boîtier",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"L'exemplaire sort de son boîtier : sa note n'est plus affichée ni certifiée. Expertisé de nouveau chez un banquier (au prix d'une expertise), il retourne dans un boîtier avec la même note.",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"Sorti de son boîtier : expertisé de nouveau chez un banquier, il y retourne avec la même note.",
	["%s: out of its case."] = "%s : sorti de son boîtier.",
})

Add("deDE", {
	["Take out of its case"] = "Aus der Hülle nehmen",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"Das Exemplar verlässt seine Hülle: Seine Note wird nicht mehr angezeigt und ist nicht mehr zertifiziert. Beim Bankier erneut begutachtet (zum Preis einer Begutachtung), kommt es mit derselben Note zurück in eine Hülle.",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"Aus der Hülle genommen: Beim Bankier erneut begutachtet, kommt es mit derselben Note wieder in eine Hülle.",
	["%s: out of its case."] = "%s: aus der Hülle genommen.",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Take out of its case"] = "Sacar de la cápsula",
		["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
			"La copia sale de su cápsula: su nota ya no se muestra ni está certificada. Tasada de nuevo con un banquero (al precio de una tasación), vuelve a una cápsula con la misma nota.",
		["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
			"Fuera de su cápsula: tasada de nuevo con un banquero, vuelve a una con la misma nota.",
		["%s: out of its case."] = "%s: fuera de su cápsula.",
	})
end

Add("ptBR", {
	["Take out of its case"] = "Tirar do estojo",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"A cópia sai do estojo: sua nota não é mais exibida nem certificada. Avaliada de novo com um banqueiro (pelo preço de uma avaliação), ela volta a um estojo com a mesma nota.",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"Fora do estojo: avaliada de novo com um banqueiro, ela volta a um com a mesma nota.",
	["%s: out of its case."] = "%s: fora do estojo.",
})

Add("ruRU", {
	["Take out of its case"] = "Вынуть из кейса",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"Копия покидает кейс: её оценка больше не показывается и не заверена. После новой экспертизы у банкира (по цене экспертизы) она вернётся в кейс с той же оценкой.",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"Вынута из кейса: после новой экспертизы у банкира она вернётся в кейс с той же оценкой.",
	["%s: out of its case."] = "%s: вынута из кейса.",
})

Add("koKR", {
	["Take out of its case"] = "케이스에서 꺼내기",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"카드가 케이스에서 나옵니다. 등급이 더 이상 표시되지 않고 인증되지도 않습니다. 은행원에게서 다시 감정하면(감정 비용) 같은 등급으로 케이스에 다시 들어갑니다.",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"케이스에서 꺼냄: 은행원에게서 다시 감정하면 같은 등급으로 케이스에 다시 들어갑니다.",
	["%s: out of its case."] = "%s: 케이스에서 꺼냈습니다.",
})

Add("zhCN", {
	["Take out of its case"] = "从评级盒中取出",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"这张卡牌会从评级盒中取出：它的等级不再显示，也不再受认证。在银行职员处重新鉴定（需支付鉴定费用）后，它会以相同的等级重新装入评级盒。",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"已从评级盒中取出：在银行职员处重新鉴定后，会以相同的等级重新装入评级盒。",
	["%s: out of its case."] = "%s：已从评级盒中取出。",
})

Add("zhTW", {
	["Take out of its case"] = "從評級盒中取出",
	["The copy leaves its case: its grade is no longer shown nor certified. Appraised again at a banker (the price of an appraisal), it goes back in a case with the same grade."] =
		"這張卡牌會從評級盒中取出：它的等級不再顯示，也不再受認證。在銀行職員處重新鑑定（需支付鑑定費用）後，它會以相同的等級重新裝入評級盒。",
	["Out of its case: appraised again at a banker, it goes back in one with the same grade."] =
		"已從評級盒中取出：在銀行職員處重新鑑定後，會以相同的等級重新裝入評級盒。",
	["%s: out of its case."] = "%s：已從評級盒中取出。",
})

-- (28 November, his words: « En vrai il faut rework ca pour que ça soit mieux quoi »: the guaranteed lead, Tavern.lua: T:Hunt;
-- UI/Lodging.lua, UI/Tavern.lua, UI/Inns.lua)
Add("frFR", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "Vaincues : %d / %d. Au bout, sa carte est à toi à coup sûr.",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"(Une piste pendant %d jours : vaincs-la %d fois et sa carte est à toi. D'ici là, trois fois plus facile à trouver.)",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"Choisis une carte qui manque à cet album : une piste pendant %d jours. Vaincs sa créature assez de fois et sa carte est à toi (une carte mythique : seulement deux fois plus facile à trouver).",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"Les rumeurs des aubergistes dont tu es un habitué : vaincs leur créature assez de fois et sa carte est à toi (trois fois plus facile à trouver d'ici là), pendant des jours.",
	["A lead: %d / %d defeated, %s left."] = "Une piste : %d / %d vaincues, encore %s.",
})

Add("deDE", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "Besiegt: %d / %d. Am Ende gehört dir ihre Karte sicher.",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"(Eine Spur für %d Tage: Besiege sie %d-mal und ihre Karte gehört dir. Bis dahin ist sie dreimal so leicht zu finden.)",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"Wähle eine fehlende Karte dieses Albums: eine Spur für %d Tage. Besiege ihre Kreatur oft genug und ihre Karte gehört dir (eine mythische Karte: nur doppelt so leicht zu finden).",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"Die Gerüchte deiner Stammlokale: Besiege ihre Kreatur oft genug und ihre Karte gehört dir (bis dahin dreimal so leicht zu finden), tagelang.",
	["A lead: %d / %d defeated, %s left."] = "Eine Spur: %d / %d besiegt, noch %s",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Defeated: %d / %d. Full, its card is yours for sure."] = "Derrotadas: %d / %d. Al completarlo, su carta es tuya seguro.",
		["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
			"(Una pista durante %d días: derrótala %d veces y su carta es tuya. Hasta entonces, el triple de fácil de encontrar.)",
		["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
			"Elige una carta que te falte en este álbum: una pista durante %d días. Derrota a su criatura suficientes veces y su carta es tuya (una carta mítica: solo el doble de fácil de encontrar).",
		["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
			"Los rumores de tus posaderos habituales: derrota a su criatura suficientes veces y su carta es tuya (el triple de fácil de encontrar hasta entonces), unos días.",
		["A lead: %d / %d defeated, %s left."] = "Una pista: %d / %d derrotadas, quedan %s.",
	})
end

Add("ptBR", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "Derrotadas: %d / %d. Ao completar, a carta é sua com certeza.",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"(Uma pista por %d dias: derrote-a %d vezes e a carta é sua. Até lá, três vezes mais fácil de encontrar.)",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"Escolha uma carta que falta neste álbum: uma pista por %d dias. Derrote a criatura vezes suficientes e a carta é sua (uma carta mítica: só duas vezes mais fácil de encontrar).",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"Os boatos de quem você é frequentador: derrote a criatura vezes suficientes e a carta é sua (três vezes mais fácil de encontrar até lá), por dias.",
	["A lead: %d / %d defeated, %s left."] = "Uma pista: %d / %d derrotadas, restam %s.",
})

Add("ruRU", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "Побеждено: %d / %d. Когда наберётся, карта точно ваша.",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"(Зацепка на %d дн.: победите это существо %d раз, и его карта ваша. А до тех пор её втрое легче найти.)",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"Выберите недостающую карту этого альбома: зацепка на %d дн. Победите её существо достаточно раз, и карта ваша (мифическую: лишь вдвое легче найти).",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"Слухи хозяев таверн, у которых вы завсегдатай: победите их существо достаточно раз, и его карта ваша (а до тех пор её втрое легче найти), несколько дней.",
	["A lead: %d / %d defeated, %s left."] = "Зацепка: побеждено %d / %d, осталось %s.",
})

Add("koKR", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "처치: %d / %d. 다 채우면 그 카드는 확실히 당신의 것입니다.",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"(%d일 동안의 단서: 그 생물을 %d번 처치하면 카드는 당신의 것입니다. 그때까지는 세 배 쉽게 찾을 수 있습니다.)",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"이 앨범에서 없는 카드를 고르세요: %d일 동안의 단서입니다. 그 생물을 충분히 처치하면 카드는 당신의 것입니다 (신화 카드는 두 배 쉽게 찾을 수 있을 뿐입니다).",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"단골인 여관 주인의 소문: 며칠 동안, 그 생물을 충분히 처치하면 카드는 당신의 것입니다 (그때까지는 세 배 쉽게 찾을 수 있습니다).",
	["A lead: %d / %d defeated, %s left."] = "단서: %d / %d 처치, %s 남음.",
})

Add("zhCN", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "已击败：%d / %d。达到后，其卡牌必定归你。",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"（线索持续 %d 天：击败它 %d 次，其卡牌就归你。在此之前，找到的几率变为三倍。）",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"选择一张这本收藏册中你缺少的卡牌：线索持续 %d 天。击败其生物足够次数，其卡牌就归你（神话卡牌：找到的几率仅变为两倍）。",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"你是常客的旅店老板告诉你的传闻：击败其生物足够次数，其卡牌就归你（在此之前找到的几率变为三倍），持续数天。",
	["A lead: %d / %d defeated, %s left."] = "线索：已击败 %d / %d，剩余 %s。",
})

Add("zhTW", {
	["Defeated: %d / %d. Full, its card is yours for sure."] = "已擊敗：%d / %d。達到後，其卡牌必定歸你。",
	["(A lead for %d days: defeat it %d times and its card is yours. Until then, three times as easy to find.)"] =
		"（線索持續 %d 天：擊敗牠 %d 次，其卡牌就歸你。在此之前，找到的機率變為三倍。）",
	["Choose a card missing from this album: a lead for %d days. Defeat its creature enough times and its card is yours (a mythic card: only twice as easy to find)."] =
		"選擇一張這本收藏冊中你缺少的卡牌：線索持續 %d 天。擊敗其生物足夠次數，其卡牌就歸你（神話卡牌：找到的機率僅變為兩倍）。",
	["The rumors of the innkeepers you are a regular of: defeat their creature enough times and its card is yours (three times as easy to find until then), for days."] =
		"你是常客的旅店老闆告訴你的傳聞：擊敗其生物足夠次數，其卡牌就歸你（在此之前找到的機率變為三倍），持續數天。",
	["A lead: %d / %d defeated, %s left."] = "線索：已擊敗 %d / %d，剩餘 %s。",
})

-- (28 November, the bill of the website) An app of Curator older than 1.3.3, linked here: said in the chat once a day
-- (UI/Site.lua: W:TellAppOld).
Add("frFR", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"Ton appli Curator n'est plus à jour : installe la nouvelle depuis curator-wow.com/download. Sur Windows, celle du Microsoft Store se met à jour toute seule.",
})

Add("deDE", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"Deine Curator-App ist veraltet: Installiere die neue von curator-wow.com/download. Unter Windows aktualisiert sich die Version aus dem Microsoft Store von selbst.",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
			"Tu aplicación de Curator está desactualizada: instala la nueva desde curator-wow.com/download. En Windows, la de Microsoft Store se actualiza sola.",
	})
end

Add("ptBR", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"Seu aplicativo do Curator está desatualizado: instale o novo em curator-wow.com/download. No Windows, o da Microsoft Store se atualiza sozinho.",
})

Add("ruRU", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"Ваше приложение Curator устарело: установите новое с curator-wow.com/download. В Windows версия из Microsoft Store обновляется сама.",
})

Add("koKR", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"Curator 앱이 오래되었습니다: curator-wow.com/download 에서 새 앱을 설치하세요. Windows에서는 Microsoft Store 버전이 자동으로 업데이트됩니다.",
})

Add("zhCN", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"你的 Curator 应用已过时：请从 curator-wow.com/download 安装新版。在 Windows 上，Microsoft Store 版本会自动更新。",
})

Add("zhTW", {
	["Your Curator app is out of date: install the new one from curator-wow.com/download. On Windows, the one from the Microsoft Store updates itself."] =
		"你的 Curator 應用程式已過時：請從 curator-wow.com/download 安裝新版。在 Windows 上，Microsoft Store 版本會自動更新。",
})

-- (28 November, his words: « Common = Basic », « j'aimerai avoir zero restriction de combien d'album et de case je peux
-- mettre de dans ») The souvenir packages: their lowest grade, Basic (Souvenirs.lua: SV.GRADES; Commun before); the
-- collections of a package at the Bourse, the first ten named, the others counted (UI/Market.lua).
Add("frFR", {
	["Basic"] = "Basique",
	["and %d other collections"] = "et %d autres collections",
})

Add("deDE", {
	["Basic"] = "Basis",
	["and %d other collections"] = "und %d weitere Sammlungen",
})

for _, locale in ipairs({ "esES", "esMX" }) do
	Add(locale, {
		["Basic"] = "Básico",
		["and %d other collections"] = "y %d colecciones más",
	})
end

Add("ptBR", {
	["Basic"] = "Básico",
	["and %d other collections"] = "e mais %d coleções",
})

Add("ruRU", {
	["Basic"] = "Базовое",
	["and %d other collections"] = "и ещё коллекций: %d",
})

Add("koKR", {
	["Basic"] = "기본",
	["and %d other collections"] = "외 수집품 %d개",
})

Add("zhCN", {
	["Basic"] = "基础级",
	["and %d other collections"] = "以及另外 %d 个收藏",
})

Add("zhTW", {
	["Basic"] = "基礎級",
	["and %d other collections"] = "以及另外 %d 個收藏",
})
