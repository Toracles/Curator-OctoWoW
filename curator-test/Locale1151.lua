-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull

-- (1.15.1, his word of November 17: « je trouve ça nul qu'on puisse pas mettre nos prix ») The prices of the Exchange
-- with no bounds (Market.lua: MK:Bounds): the reference of a thing alone, the hint of the form of a sale, their line of
-- the news.
-- (1.15.1, his word of November 17: « On va mettre que trois notes ») The appraisal on three marks, its corners, its
-- edges, its surface (Expertise.lua: E.MARKS): what the expert looks at, said at a banker (UI/Expertise.lua), and its
-- line of the news; a card restored says so on its case and in its details (UI/CaseDetail.lua).
-- (1.15.1, his word of November 17: « Une restauration retire 0.2 à la carte », a 10 without restoration only) What each
-- restoration costs a card, said on the button of the enchanter (UI/Restore.lua) and in the news (Wear.lua: W.COST).
-- (1.15.1, his word of November 17, 17 h 18: the master of the enchanters reworked, Restore.lua: R.RANKS) His ranks,
-- his rate, his odds and his stains in a line, one kind of work at a time, his hours paid; its line of the news.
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

-- (1.15.1, his words of November 19: « 15 Rubis d'or 654 Rubis d'argent 684 Rubis rouge. Avec les logos ») The gems of a
-- price in a line of the news, as RB.Text draws them (Rubies.lua): the number, then its gem, at the height of the letters.
local GEM = {
	s = "|TInterface\\AddOns\\Curator\\Media\\RubySilver:0:0:2:0:64:64:2:62:2:62|t",
	r = "|TInterface\\AddOns\\Curator\\Media\\Ruby:0:0:2:0:64:64:2:62:2:62|t",
}
local REF = "Reference %s"
local HINT = "Choose on the left what you put on sale, at the price you want. The fee of its days is paid now, given back if it sells."
local FREE = "Free prices at the Steamwheedle Exchange: no more bounds, you set the price of your listings and of your buy orders."
local TIP3 = "An expert looks at its corners, its edges and its surface, a mark from 1 to 10 each, and gives it its grade, a 10 rarely. Once, for good: the card is sealed in its case, its label printed, in your album and in your showcase."
local MARKS3 = "Appraisal: three marks now, the corners, the edges and the surface (no more centering). A card restored at an enchanter says so on its case and in its details."
local RCOST = "Restoration: each one takes 0.2 off the grade of the card (never under 8 for it), and a restored card never reaches 10."
local RJ, RE, RA, RM = "Journeyman enchanter", "Expert enchanter", "Artisan enchanter", "Master enchanter"
local RTO = "%s to %s"
local RLINE = "%s: %s an hour, his odds %s, a stain %s of the time."
local RWORK = "He works on one kind of flaws at a time and is paid by the hour: 5 to 45 minutes a flaw, by how bad it is. What he mends is gone for good, what he misses stays, and now and then his work leaves a stain. Its new grade stays hidden until its next appraisal."
local RONE = "One kind of work at a time."
local RHOUR, RSTAIN = "%s an hour", "a stain %s of the time"
local RROW = "Restoration ×%d"
local RNEWS = "The enchanters reworked: one kind of work at a time, paid by the hour; their rank sets their rate, their odds and their stains."

Add("frFR", {
	[REF] = "Référence %s",
	[HINT] = "Choisis à gauche ce que tu mets en vente, au prix que tu veux. Le dépôt de sa durée se paie maintenant, et t'est rendu s'il se vend.",
	[FREE] = "Prix libres à la Bourse Gentepression : plus de bornes, c'est toi qui fixes le prix de tes ventes et de tes ordres d'achat.",
	[TIP3] = "Un expert examine ses coins, ses bords et sa surface, une note de 1 à 10 pour chacun, et lui donne sa note finale, rarement un 10. Une seule fois, pour de bon : la carte est scellée dans son boîtier, son étiquette imprimée, dans ton album et ta vitrine.",
	[MARKS3] = "Expertise : trois notes (les coins, les bords, la surface), plus de centrage. Une carte restaurée le dit sur son boîtier et dans ses infos.",
	[RCOST] = "Restauration : chacune retire 0,2 à la note de la carte (jamais sous 8 à cause d'elles), et une carte restaurée n'atteint jamais 10.",
	[RJ] = "Enchanteur compagnon",
	[RE] = "Enchanteur expert",
	[RA] = "Enchanteur artisan",
	[RM] = "Maître enchanteur",
	[RTO] = "de %s à %s",
	[RLINE] = "%s : %s de l'heure, ses chances %s, une tache %s du temps.",
	[RWORK] = "Il travaille une seule sorte de défauts à la fois, payé à l'heure : 5 à 45 minutes par défaut, selon sa gravité. Ce qu'il répare disparaît pour de bon, ce qu'il rate reste, et parfois son travail laisse une tache. Sa nouvelle note reste cachée jusqu'à sa prochaine expertise.",
	[RONE] = "Une seule sorte de travail à la fois.",
	[RHOUR] = "%s de l'heure",
	[RSTAIN] = "une tache %s du temps",
	[RROW] = "Restauration ×%d",
	[RNEWS] = "Les enchanteurs revus : un seul type de travail à la fois, payé à l'heure ; leur rang fixe leur tarif, leurs chances et leurs taches.",
})
Add("deDE", {
	[REF] = "Referenz %s",
	[HINT] = "Wähle links, was du anbietest, zu dem Preis, den du willst. Die Gebühr seiner Dauer zahlst du jetzt, du bekommst sie zurück, wenn es sich verkauft.",
	[FREE] = "Freie Preise an der Dampfdruck-Börse: keine Grenzen mehr, du legst den Preis deiner Angebote und deiner Kaufaufträge fest.",
	[TIP3] = "Ein Gutachter prüft Ecken, Kanten und Oberfläche, jeweils mit einer Note von 1 bis 10, und gibt ihr ihre Gesamtnote, selten eine 10. Einmal, für immer: Die Karte wird in ihrer Hülle versiegelt und ihr Etikett gedruckt, in deinem Album und in deiner Vitrine.",
	[MARKS3] = "Gutachten: jetzt drei Noten, Ecken, Kanten und Oberfläche (keine Zentrierung mehr). Eine bei einem Verzauberer restaurierte Karte zeigt das auf ihrer Hülle und in ihren Details.",
	[RCOST] = "Restaurierung: Jede zieht 0,2 von der Note der Karte ab (dadurch nie unter 8), und eine restaurierte Karte erreicht nie die 10.",
	[RJ] = "Verzauberkunstgeselle",
	[RE] = "Verzauberkunstexperte",
	[RA] = "Verzauberkunstfachmann",
	[RM] = "Verzauberkunstmeister",
	[RTO] = "%s bis %s",
	[RLINE] = "%s: %s pro Stunde, seine Chancen %s, ein Fleck in %s der Fälle.",
	[RWORK] = "Er arbeitet immer nur an einer Art von Mängeln und wird nach Stunden bezahlt: 5 bis 45 Minuten pro Mangel, je nach Schwere. Was er ausbessert, ist für immer weg, was er verfehlt, bleibt, und manchmal hinterlässt seine Arbeit einen Fleck. Ihre neue Note bleibt bis zum nächsten Gutachten verborgen.",
	[RONE] = "Nur eine Art von Arbeit auf einmal.",
	[RHOUR] = "%s pro Stunde",
	[RSTAIN] = "ein Fleck in %s der Fälle",
	[RROW] = "Restaurierung ×%d",
	[RNEWS] = "Die Verzauberer überarbeitet: eine Art Arbeit nach der anderen, nach Stunden bezahlt; ihr Rang bestimmt Tarif, Chancen und Flecken.",
})
local ES = {
	[REF] = "Referencia %s",
	[HINT] = "Elige a la izquierda lo que pones a la venta, al precio que quieras. El depósito de su duración se paga ahora y se devuelve si se vende.",
	[FREE] = "Precios libres en la Bolsa Bonvapor: ya no hay límites, tú fijas el precio de tus ventas y de tus órdenes de compra.",
	[TIP3] = "Un experto examina sus esquinas, sus bordes y su superficie, con una nota del 1 al 10 cada uno, y le da su nota final, rara vez un 10. Una sola vez, para siempre: la carta queda sellada en su cápsula, con su etiqueta impresa, en tu álbum y en tu vitrina.",
	[MARKS3] = "Tasación: ahora tres notas, las esquinas, los bordes y la superficie (ya no hay centrado). Una carta restaurada por un encantador lo indica en su cápsula y en sus detalles.",
	[RCOST] = "Restauración: cada una resta 0,2 a la nota de la carta (nunca por debajo de 8 por ellas), y una carta restaurada nunca llega a 10.",
	[RJ] = "Oficial encantador",
	[RE] = "Experto encantador",
	[RA] = "Artesano encantador",
	[RM] = "Maestro encantador",
	[RTO] = "del %s al %s",
	[RLINE] = "%s: %s por hora, sus probabilidades %s, una mancha el %s de las veces.",
	[RWORK] = "Trabaja un solo tipo de defectos a la vez y cobra por hora: de 5 a 45 minutos por defecto, según su gravedad. Lo que repara desaparece para siempre, lo que falla se queda y, a veces, su trabajo deja una mancha. Su nueva nota queda oculta hasta su próxima tasación.",
	[RONE] = "Un solo tipo de trabajo a la vez.",
	[RHOUR] = "%s por hora",
	[RSTAIN] = "una mancha el %s de las veces",
	[RROW] = "Restauración ×%d",
	[RNEWS] = "Los encantadores, renovados: un tipo de trabajo a la vez, pagado por hora; su rango fija su tarifa, sus probabilidades y sus manchas.",
}
Add("esES", ES)
Add("esMX", ES)
Add("ptBR", {
	[REF] = "Referência %s",
	[HINT] = "Escolha à esquerda o que vai pôr à venda, pelo preço que quiser. A taxa da duração é paga agora e devolvida se vender.",
	[FREE] = "Preços livres na Bolsa do Cartel: sem limites, você define o preço das suas vendas e das suas ordens de compra.",
	[TIP3] = "Um especialista examina os cantos, as bordas e a superfície, com uma nota de 1 a 10 para cada um, e dá a ela a nota final, raramente um 10. Uma única vez, para sempre: a carta é lacrada no seu estojo, com a etiqueta impressa, no seu álbum e na sua vitrine.",
	[MARKS3] = "Avaliação: agora três notas, os cantos, as bordas e a superfície (sem centralização). Uma carta restaurada por um encantador mostra isso no estojo e nos detalhes.",
	[RCOST] = "Restauração: cada uma tira 0,2 da nota da carta (nunca abaixo de 8 por causa delas), e uma carta restaurada nunca chega a 10.",
	[RJ] = "Encantador Profissional",
	[RE] = "Encantador Perito",
	[RA] = "Encantador Artífice",
	[RM] = "Mestre Encantador",
	[RTO] = "de %s a %s",
	[RLINE] = "%s: %s por hora, chances de %s, uma mancha em %s das vezes.",
	[RWORK] = "Ele trabalha um só tipo de defeito por vez e cobra por hora: de 5 a 45 minutos por defeito, conforme a gravidade. O que ele conserta some para sempre, o que ele erra fica e, às vezes, o trabalho deixa uma mancha. A nova nota fica escondida até a próxima avaliação.",
	[RONE] = "Um só tipo de trabalho por vez.",
	[RHOUR] = "%s por hora",
	[RSTAIN] = "uma mancha em %s das vezes",
	[RROW] = "Restauração ×%d",
	[RNEWS] = "Os encantadores reformulados: um tipo de trabalho por vez, pago por hora; o nível define a tarifa, as chances e as manchas.",
})
Add("ruRU", {
	[REF] = "Справочно %s",
	[HINT] = "Выберите слева, что выставить, по любой цене. Взнос за срок платится сейчас и возвращается при продаже.",
	[FREE] = "Свободные цены на Бирже Хитрой Шестеренки: никаких пределов, цену своих лотов и заявок назначаете вы.",
	[TIP3] = "Эксперт оценивает углы, края и поверхность, каждое от 1 до 10, и выставляет итоговую оценку, десятку редко. Один раз и навсегда: карта запечатывается в кейс с напечатанной этикеткой, в вашем альбоме и на витрине.",
	[MARKS3] = "Оценка: теперь три отметки, углы, края и поверхность (центровки больше нет). Карта, восстановленная у зачарователя, сообщает об этом на кейсе и в своих сведениях.",
	[RCOST] = "Восстановление: каждое снимает 0,2 с оценки карты (из-за них никогда ниже 8), и восстановленная карта никогда не получает 10.",
	[RJ] = "Подмастерье зачаровывателя",
	[RE] = "Зачаровыватель-эксперт",
	[RA] = "Зачаровыватель-искусник",
	[RM] = "Мастер-зачаровыватель",
	[RTO] = "от %s до %s",
	[RLINE] = "%s: %s в час, его шансы %s, пятно в %s случаев.",
	[RWORK] = "Он работает только с одним видом дефектов за раз, с почасовой оплатой: от 5 до 45 минут на дефект, в зависимости от тяжести. Исправленное исчезает навсегда, пропущенное остаётся, а иногда его работа оставляет пятно. Новая оценка скрыта до следующей оценки.",
	[RONE] = "Только один вид работы за раз.",
	[RHOUR] = "%s в час",
	[RSTAIN] = "пятно в %s случаев",
	[RROW] = "Восстановление ×%d",
	[RNEWS] = "Зачарователи переработаны: один вид работы за раз, оплата по часам; ранг определяет тариф, шансы и пятна.",
})
Add("koKR", {
	[REF] = "기준 %s",
	[HINT] = "왼쪽에서 판매할 물품을 고르세요. 가격은 원하는 대로 정할 수 있으며, 기간 수수료는 지금 내고 팔리면 돌려받습니다.",
	[FREE] = "스팀휘들 거래소 자유 가격: 이제 가격 제한이 없습니다. 판매와 구매 주문의 가격을 직접 정하세요.",
	[TIP3] = "감정사가 모서리, 테두리, 표면을 각각 1~10점으로 살펴보고 최종 등급을 매깁니다. 10은 드뭅니다. 단 한 번, 영구적으로: 카드는 케이스에 봉인되고 라벨이 인쇄되어 앨범과 진열장에 표시됩니다.",
	[MARKS3] = "감정: 이제 모서리, 테두리, 표면의 세 가지 점수만 봅니다(센터링 없음). 마법부여사에게 복원된 카드는 케이스와 상세 정보에 그 사실이 표시됩니다.",
	[RCOST] = "복원: 복원할 때마다 카드 등급이 0.2 내려가며(복원 때문에 8 아래로는 내려가지 않음), 복원된 카드는 절대 10이 되지 않습니다.",
	[RJ] = "수습 마법부여사",
	[RE] = "숙련 마법부여사",
	[RA] = "전문 마법부여사",
	[RM] = "마법부여의 대가",
	[RTO] = "%s~%s",
	[RLINE] = "%s: 시간당 %s, 성공 확률 %s, 얼룩 확률 %s.",
	[RWORK] = "한 번에 한 종류의 흠만 작업하며 시간당 요금을 받습니다. 흠 하나에 심한 정도에 따라 5~45분이 걸립니다. 고친 흠은 영원히 사라지고, 놓친 흠은 남으며, 가끔 작업 중에 얼룩이 생깁니다. 새 등급은 다음 감정 때까지 숨겨집니다.",
	[RONE] = "한 번에 한 종류의 작업만 할 수 있습니다.",
	[RHOUR] = "시간당 %s",
	[RSTAIN] = "얼룩 확률 %s",
	[RROW] = "복원 ×%d",
	[RNEWS] = "마법부여사 개편: 한 번에 한 종류의 작업, 시간당 지불. 등급에 따라 요금, 성공률, 얼룩이 정해집니다.",
})
Add("zhCN", {
	[REF] = "参考 %s",
	[HINT] = "在左边选择要上架的物品，价格由你决定；时长的手续费现在支付，售出后返还。",
	[FREE] = "热砂交易所自由定价：不再有价格范围，出售和求购单的价格都由你决定。",
	[TIP3] = "鉴定师会检查它的边角、边缘和表面，各打 1 到 10 分，然后给出最终评分，很少能拿到 10。仅此一次，永久有效：卡牌会被封入评级盒并印上标签，展示在你的收藏册和展示柜中。",
	[MARKS3] = "鉴定：现在只评三项，边角、边缘和表面（不再有居中度）。在附魔师处修复过的卡牌会在评级盒和详情中注明。",
	[RCOST] = "修复：每次修复都会让卡牌的评分减少 0.2（不会因此低于 8），修复过的卡牌永远达不到 10 分。",
	[RJ] = "中级附魔师",
	[RE] = "高级附魔师",
	[RA] = "专家级附魔师",
	[RM] = "大师级附魔师",
	[RTO] = "%s 至 %s",
	[RLINE] = "%s：每小时 %s，成功率 %s，留下污渍的几率 %s。",
	[RWORK] = "他一次只处理一种瑕疵，按小时收费：每处瑕疵 5 到 45 分钟，视严重程度而定。修好的瑕疵永久消失，没修好的会留下，偶尔他的工作还会留下一块污渍。新的评分在下次鉴定前保持隐藏。",
	[RONE] = "一次只能选一种工作。",
	[RHOUR] = "每小时 %s",
	[RSTAIN] = "留下污渍的几率 %s",
	[RROW] = "修复 ×%d",
	[RNEWS] = "附魔师重做：一次只做一类工作，按小时付费；等级决定其费率、成功率和污渍。",
})
Add("zhTW", {
	[REF] = "參考 %s",
	[HINT] = "在左邊選擇要上架的物品，價格由你決定；時長的手續費現在支付，售出後返還。",
	[FREE] = "熱砂交易所自由定價：不再有價格範圍，出售和求購單的價格都由你決定。",
	[TIP3] = "鑑定師會檢查它的邊角、邊緣和表面，各打 1 到 10 分，然後給出最終評分，很少能拿到 10。僅此一次，永久有效：卡牌會被封入評級盒並印上標籤，展示在你的收藏冊和展示櫃中。",
	[MARKS3] = "鑑定：現在只評三項，邊角、邊緣和表面（不再有置中度）。在附魔師處修復過的卡牌會在評級盒和詳情中註明。",
	[RCOST] = "修復：每次修復都會讓卡牌的評分減少 0.2（不會因此低於 8），修復過的卡牌永遠達不到 10 分。",
	[RJ] = "中級附魔師",
	[RE] = "高級附魔師",
	[RA] = "專家級附魔師",
	[RM] = "大師級附魔師",
	[RTO] = "%s 至 %s",
	[RLINE] = "%s：每小時 %s，成功率 %s，留下污漬的機率 %s。",
	[RWORK] = "他一次只處理一種瑕疵，按小時收費：每處瑕疵 5 到 45 分鐘，視嚴重程度而定。修好的瑕疵永久消失，沒修好的會留下，偶爾他的工作還會留下一塊污漬。新的評分在下次鑑定前保持隱藏。",
	[RONE] = "一次只能選一種工作。",
	[RHOUR] = "每小時 %s",
	[RSTAIN] = "留下污漬的機率 %s",
	[RROW] = "修復 ×%d",
	[RNEWS] = "附魔師重做：一次只做一類工作，按小時付費；等級決定其費率、成功率和污漬。",
})

-- (1.15.1, his words of November 18, 22 h 12) The cases over time: the Winter Veil seen and won before it begins, opened
-- from December 1 (Cases.lua: CS.ERAS, CS.OPENS; Discovery.lua: V:Soon; its page, UI/DiscoveryPage.lua; the case window,
-- UI/Crate.lua), its achievements a case each (Achievements.lua: AC:CaseOf); the Paladin Collection, its discovery over,
-- sold by the masters of the rogues (UI/Crate.lua: the role "rogue"); the chance of a case among the rewards of a level
-- (Level.lua); the weapons of legend of every case (Cases.lua: DrawWeapon); the statistics (UI/Rates.lua) and the news.
local C1 = "And %s in 100 to be among the three rewards of a level."
local C2 = "The masters of the rogues sell them: %s diamonds each."
local C3 = "The cases of the Winter Veil open on December 1: keep them until then."
local C4 = "They open later: keep them until then."
local C5 = "The Winter Veil begins in %s"
local C6 = "The Winter Veil begins on December 1"
local C7 = "in %s"
local C8 = "Then come its quests of the day and of the week, a case of the Winter Veil each, its achievements, a case of the Winter Veil each, its keys, its shop and its gifts. Its cases already drop: keep them, they open on December 1."
local C9 = "Keys from December 1"
local C10 = "Gifts from December 1"
local C11 = "Earned from December 1, each with a case of the Winter Veil."
local C12 = "Each achievement of the Winter Veil gives a case of the Winter Veil."
local C13 = "The shop of the Winter Veil opens on December 1: until then, look at what it sells."
local C14 = "The Winter Veil begins on December 1."
local C15 = "Cases to keep: %d  ·  They open on December 1."
local C16 = "Confirm: a %s for %s"
local C17 = "Buy a %s (%s)"
local C18 = "A %s? %s, and it is yours. Ask again to buy it."
local C19 = "Not enough rubies. Come back when your purse is heavier."
local C20 = "A %s, for %s."
local C21 = "Here. Keep it out of sight: a %s is worth more than it looks."
local C22 = "A case of a master of the rogues"
local C23 = "A case: %s"
local C24 = "Among the rewards of a level"
local C25 = "A master of the rogues sells one"
local C26 = "%s rubies"
local C27 = "Its keys, from then: %s rubies."
local N1 = "Winter Veil, a Limited Edition: its cases drop until January 2 and open from December 1."
local N2 = "Paladin Collection: event over, key 5" .. GEM.s .. "; its cases for 20 diamonds at the masters of the rogues."
local N3 = "The golden “?”: the weapons of legend of all the cases."

Add("frFR", {
	[C1] = "Et %s sur 100 d'être parmi les trois récompenses d'un niveau.",
	[C2] = "Les maîtres des voleurs les vendent : %s diamants l'une.",
	[C3] = "Les caisses du Voile d'hiver s'ouvrent le 1er décembre : garde-les jusque-là.",
	[C4] = "Elles s'ouvrent plus tard : garde-les jusque-là.",
	[C5] = "Le Voile d'hiver commence dans %s",
	[C6] = "Le Voile d'hiver commence le 1er décembre",
	[C7] = "dans %s",
	[C8] = "Viendront alors ses quêtes du jour et de la semaine, une caisse du Voile d'hiver chacune, ses hauts faits, une caisse du Voile d'hiver chacun, ses clés, sa boutique et ses cadeaux. Ses caisses tombent déjà : garde-les, elles s'ouvrent le 1er décembre.",
	[C9] = "Clés dès le 1er décembre",
	[C10] = "Cadeaux dès le 1er décembre",
	[C11] = "À gagner dès le 1er décembre, chacun avec une caisse du Voile d'hiver.",
	[C12] = "Chaque haut fait du Voile d'hiver donne une caisse du Voile d'hiver.",
	[C13] = "La boutique du Voile d'hiver ouvre le 1er décembre : d'ici là, regarde ce qu'elle vend.",
	[C14] = "Le Voile d'hiver commence le 1er décembre.",
	[C15] = "Caisses à garder : %d  ·  Elles s'ouvrent le 1er décembre.",
	[C16] = "Confirmer : une %s pour %s",
	[C17] = "Acheter une %s (%s)",
	[C18] = "Une %s ? %s, et elle est à toi. Redemande pour l'acheter.",
	[C19] = "Pas assez de rubis. Reviens quand ta bourse sera plus lourde.",
	[C20] = "Une %s, pour %s.",
	[C21] = "Tiens. Garde-la à l'abri des regards : une %s vaut plus qu'elle n'en a l'air.",
	[C22] = "Une caisse d'un maître des voleurs",
	[C23] = "Une caisse : %s",
	[C24] = "Parmi les récompenses d'un niveau",
	[C25] = "Un maître des voleurs en vend une",
	[C26] = "%s rubis",
	[C27] = "Ses clés, dès lors : %s rubis.",
	[N1] = "Voile d'hiver, Limited Edition : ses caisses tombent jusqu'au 2 janvier et s'ouvrent dès le 1er décembre.",
	[N2] = "Collection Paladin : événement fini, clé à 5" .. GEM.s .. " ; les maîtres des voleurs vendent ses caisses 20 diamants.",
	[N3] = "Le « ? » doré : les armes de légende de toutes les caisses.",
})
Add("deDE", {
	[C1] = "Und %s von 100, unter den drei Belohnungen einer Stufe zu sein.",
	[C2] = "Die Schurkenlehrer verkaufen sie: %s Diamanten pro Stück.",
	[C3] = "Die Kisten des Winterhauchs öffnen sich am 1. Dezember: Bewahre sie bis dahin auf.",
	[C4] = "Sie öffnen sich später: Bewahre sie bis dahin auf.",
	[C5] = "Der Winterhauch beginnt in %s",
	[C6] = "Der Winterhauch beginnt am 1. Dezember",
	[C7] = "in %s",
	[C8] = "Dann kommen seine Tages- und Wochenquests, je eine Kiste des Winterhauchs, seine Erfolge, je eine Kiste des Winterhauchs, seine Schlüssel, sein Laden und seine Geschenke. Seine Kisten fallen schon: Bewahre sie auf, sie öffnen sich am 1. Dezember.",
	[C9] = "Schlüssel ab dem 1. Dezember",
	[C10] = "Geschenke ab dem 1. Dezember",
	[C11] = "Ab dem 1. Dezember zu verdienen, jeder mit einer Kiste des Winterhauchs.",
	[C12] = "Jeder Erfolg des Winterhauchs gibt eine Kiste des Winterhauchs.",
	[C13] = "Der Laden des Winterhauchs öffnet am 1. Dezember: Bis dahin kannst du dir ansehen, was er verkauft.",
	[C14] = "Der Winterhauch beginnt am 1. Dezember.",
	[C15] = "Kisten zum Aufbewahren: %d  ·  Sie öffnen sich am 1. Dezember.",
	[C16] = "Bestätigen: %s für %s",
	[C17] = "Kaufen: %s (%s)",
	[C18] = "%s? %s, und sie gehört dir. Frag noch einmal, um sie zu kaufen.",
	[C19] = "Nicht genug Rubine. Komm wieder, wenn dein Beutel schwerer ist.",
	[C20] = "%s, für %s.",
	[C21] = "Hier. Halte sie verborgen: %s ist mehr wert, als sie aussieht.",
	[C22] = "Eine Kiste eines Schurkenlehrers",
	[C23] = "Eine Kiste: %s",
	[C24] = "Unter den Belohnungen einer Stufe",
	[C25] = "Ein Schurkenlehrer verkauft eine",
	[C26] = "%s Rubine",
	[C27] = "Ihre Schlüssel ab dann: %s Rubine.",
	[N1] = "Winterhauch, Limited Edition: Seine Kisten fallen bis zum 2. Januar und öffnen sich ab dem 1. Dezember.",
	[N2] = "Paladin-Kollektion: Ereignis vorbei, Schlüssel 5" .. GEM.s .. "; Kisten für 20 Diamanten bei den Schurkenlehrern.",
	[N3] = "Das goldene „?“: die legendären Waffen aller Kisten.",
})
local ES2 = {
	[C1] = "Y %s de cada 100 de estar entre las tres recompensas de un nivel.",
	[C2] = "Los instructores de pícaros las venden: %s diamantes cada una.",
	[C3] = "Las cajas del Festival de Invierno se abren el 1 de diciembre: guárdalas hasta entonces.",
	[C4] = "Se abren más adelante: guárdalas hasta entonces.",
	[C5] = "El Festival de Invierno empieza dentro de %s",
	[C6] = "El Festival de Invierno empieza el 1 de diciembre",
	[C7] = "dentro de %s",
	[C8] = "Entonces llegarán sus misiones del día y de la semana, una caja del Festival de Invierno cada una, sus logros, una caja del Festival de Invierno cada uno, sus llaves, su tienda y sus regalos. Sus cajas ya caen: guárdalas, se abren el 1 de diciembre.",
	[C9] = "Llaves desde el 1 de diciembre",
	[C10] = "Regalos desde el 1 de diciembre",
	[C11] = "Se ganan desde el 1 de diciembre, cada uno con una caja del Festival de Invierno.",
	[C12] = "Cada logro del Festival de Invierno da una caja del Festival de Invierno.",
	[C13] = "La tienda del Festival de Invierno abre el 1 de diciembre: hasta entonces, mira lo que vende.",
	[C14] = "El Festival de Invierno empieza el 1 de diciembre.",
	[C15] = "Cajas por guardar: %d  ·  Se abren el 1 de diciembre.",
	[C16] = "Confirmar: una %s por %s",
	[C17] = "Comprar una %s (%s)",
	[C18] = "¿Una %s? %s, y es tuya. Pídelo otra vez para comprarla.",
	[C19] = "No tienes suficientes rubíes. Vuelve cuando tu bolsa pese más.",
	[C20] = "Una %s, por %s.",
	[C21] = "Toma. Mantenla oculta: una %s vale más de lo que parece.",
	[C22] = "Una caja de un instructor de pícaros",
	[C23] = "Una caja: %s",
	[C24] = "Entre las recompensas de un nivel",
	[C25] = "Un instructor de pícaros vende una",
	[C26] = "%s rubíes",
	[C27] = "Sus llaves, desde entonces: %s rubíes.",
	[N1] = "Festival de Invierno, Limited Edition: sus cajas caen hasta el 2 de enero y se abren desde el 1 de diciembre.",
	[N2] = "Colección Paladín: evento terminado, llave a 5" .. GEM.s .. "; cajas a 20 diamantes con los instructores de pícaros.",
	[N3] = "El «?» dorado: las armas legendarias de todas las cajas.",
}
Add("esES", ES2)
Add("esMX", ES2)
Add("ptBR", {
	[C1] = "E %s em 100 de estar entre as três recompensas de um nível.",
	[C2] = "Os instrutores de ladinos as vendem: %s diamantes cada uma.",
	[C3] = "As caixas do Véu de Inverno se abrem em 1º de dezembro: guarde-as até lá.",
	[C4] = "Elas se abrem mais tarde: guarde-as até lá.",
	[C5] = "O Véu de Inverno começa em %s",
	[C6] = "O Véu de Inverno começa em 1º de dezembro",
	[C7] = "em %s",
	[C8] = "Então virão suas missões do dia e da semana, uma caixa do Véu de Inverno cada, suas conquistas, uma caixa do Véu de Inverno cada, suas chaves, sua loja e seus presentes. Suas caixas já caem: guarde-as, elas se abrem em 1º de dezembro.",
	[C9] = "Chaves a partir de 1º de dezembro",
	[C10] = "Presentes a partir de 1º de dezembro",
	[C11] = "Conquistáveis a partir de 1º de dezembro, cada uma com uma caixa do Véu de Inverno.",
	[C12] = "Cada conquista do Véu de Inverno dá uma caixa do Véu de Inverno.",
	[C13] = "A loja do Véu de Inverno abre em 1º de dezembro: até lá, veja o que ela vende.",
	[C14] = "O Véu de Inverno começa em 1º de dezembro.",
	[C15] = "Caixas para guardar: %d  ·  Elas se abrem em 1º de dezembro.",
	[C16] = "Confirmar: uma %s por %s",
	[C17] = "Comprar uma %s (%s)",
	[C18] = "Uma %s? %s, e ela é sua. Peça de novo para comprá-la.",
	[C19] = "Rubis insuficientes. Volte quando sua bolsa estiver mais pesada.",
	[C20] = "Uma %s, por %s.",
	[C21] = "Tome. Mantenha-a longe dos olhares: uma %s vale mais do que parece.",
	[C22] = "Uma caixa de um instrutor de ladinos",
	[C23] = "Uma caixa: %s",
	[C24] = "Entre as recompensas de um nível",
	[C25] = "Um instrutor de ladinos vende uma",
	[C26] = "%s rubis",
	[C27] = "Suas chaves, a partir de então: %s rubis.",
	[N1] = "Véu de Inverno, Limited Edition: suas caixas caem até 2 de janeiro e abrem a partir de 1º de dezembro.",
	[N2] = "Coleção Paladino: evento encerrado, chave a 5" .. GEM.s .. "; caixas a 20 diamantes com os instrutores de ladinos.",
	[N3] = "O “?” dourado: as armas lendárias de todas as caixas.",
})
Add("ruRU", {
	[C1] = "И %s из 100 оказаться среди трёх наград за уровень.",
	[C2] = "Наставники разбойников продают их: %s алмазов за штуку.",
	[C3] = "Ящики Зимнего Покрова открываются 1 декабря: храните их до тех пор.",
	[C4] = "Они откроются позже: храните их до тех пор.",
	[C5] = "Зимний Покров начнётся через %s",
	[C6] = "Зимний Покров начнётся 1 декабря",
	[C7] = "через %s",
	[C8] = "Тогда придут его задания дня и недели, по ящику Зимнего Покрова за каждое, его достижения, по ящику Зимнего Покрова за каждое, его ключи, его лавка и его подарки. Его ящики уже выпадают: храните их, они откроются 1 декабря.",
	[C9] = "Ключи с 1 декабря",
	[C10] = "Подарки с 1 декабря",
	[C11] = "Можно получить с 1 декабря, каждое с ящиком Зимнего Покрова.",
	[C12] = "Каждое достижение Зимнего Покрова даёт ящик Зимнего Покрова.",
	[C13] = "Лавка Зимнего Покрова откроется 1 декабря: а пока посмотрите, что в ней продаётся.",
	[C14] = "Зимний Покров начнётся 1 декабря.",
	[C15] = "Ящиков на хранении: %d  ·  Они откроются 1 декабря.",
	[C16] = "Подтвердить: %s за %s",
	[C17] = "Купить: %s (%s)",
	[C18] = "%s? %s, и он ваш. Попросите ещё раз, чтобы купить.",
	[C19] = "Недостаточно рубинов. Возвращайтесь, когда кошелёк станет тяжелее.",
	[C20] = "%s за %s.",
	[C21] = "Держите. Спрячьте подальше: %s стоит больше, чем кажется.",
	[C22] = "Ящик наставника разбойников",
	[C23] = "Ящик: %s",
	[C24] = "Среди наград за уровень",
	[C25] = "Наставник разбойников продаёт один",
	[C26] = "%s рубинов",
	[C27] = "Его ключи с того момента: %s рубинов.",
	[N1] = "Зимний Покров, Limited Edition: ящики выпадают до 2 января и открываются с 1 декабря.",
	[N2] = "Коллекция паладина: событие завершено, ключ 5" .. GEM.s .. "; ящики по 20 алмазов у наставников разбойников.",
	[N3] = "Золотой «?»: легендарное оружие всех ящиков.",
})
Add("koKR", {
	[C1] = "레벨 보상 세 가지 중 하나로 나올 확률도 100분의 %s입니다.",
	[C2] = "도적 상급자가 판매합니다: 개당 다이아몬드 %s개.",
	[C3] = "겨울맞이 축제 상자는 12월 1일에 열립니다: 그때까지 보관하세요.",
	[C4] = "나중에 열립니다: 그때까지 보관하세요.",
	[C5] = "겨울맞이 축제 시작까지 %s",
	[C6] = "겨울맞이 축제는 12월 1일에 시작합니다",
	[C7] = "%s 후",
	[C8] = "그때 일일 퀘스트와 주간 퀘스트(각각 겨울맞이 축제 상자 하나), 업적(각각 겨울맞이 축제 상자 하나), 열쇠, 상점, 선물이 열립니다. 상자는 이미 나옵니다: 보관해 두세요, 12월 1일에 열립니다.",
	[C9] = "열쇠는 12월 1일부터",
	[C10] = "선물은 12월 1일부터",
	[C11] = "12월 1일부터 달성 가능하며, 각각 겨울맞이 축제 상자를 줍니다.",
	[C12] = "겨울맞이 축제 업적마다 겨울맞이 축제 상자 하나를 줍니다.",
	[C13] = "겨울맞이 축제 상점은 12월 1일에 엽니다: 그때까지는 판매 물품을 둘러보세요.",
	[C14] = "겨울맞이 축제는 12월 1일에 시작합니다.",
	[C15] = "보관 중인 상자: %d  ·  12월 1일에 열립니다.",
	[C16] = "확인: %s, %s",
	[C17] = "%s 구매 (%s)",
	[C18] = "%s 말인가? %s면 자네 것이지. 사려면 다시 말하게.",
	[C19] = "루비가 부족하군. 지갑이 두둑해지면 다시 오게.",
	[C20] = "%s 구매: %s.",
	[C21] = "여기 있네. 남의 눈에 띄지 않게 하게: %s는 보기보다 값지다네.",
	[C22] = "도적 상급자의 상자",
	[C23] = "상자: %s",
	[C24] = "레벨 보상 중에서",
	[C25] = "도적 상급자가 판매",
	[C26] = "루비 %s개",
	[C27] = "그때부터 열쇠: 루비 %s개.",
	[N1] = "겨울맞이 축제, Limited Edition: 상자는 1월 2일까지 나오며 12월 1일부터 열립니다.",
	[N2] = "성기사 컬렉션: 이벤트 종료, 열쇠 5" .. GEM.s .. ". 도적 상급자가 상자를 다이아몬드 20개에 판매합니다.",
	[N3] = "황금 \"?\": 모든 상자의 전설의 무기.",
})
Add("zhCN", {
	[C1] = "并有 %s/100 的几率出现在等级的三个奖励中。",
	[C2] = "潜行者训练师出售它们：每个 %s 钻石。",
	[C3] = "冬幕节箱子于12月1日开启：在那之前请保留它们。",
	[C4] = "它们稍后才能开启：在那之前请保留它们。",
	[C5] = "冬幕节将在 %s 后开始",
	[C6] = "冬幕节于12月1日开始",
	[C7] = "%s 后",
	[C8] = "届时将开放每日和每周任务（每个任务一个冬幕节箱子）、成就（每个成就一个冬幕节箱子）、钥匙、商店和礼物。它的箱子已经开始掉落：请保留它们，它们将于12月1日开启。",
	[C9] = "钥匙自12月1日起",
	[C10] = "礼物自12月1日起",
	[C11] = "自12月1日起可以获得，每个都附带一个冬幕节箱子。",
	[C12] = "每个冬幕节成就都会给予一个冬幕节箱子。",
	[C13] = "冬幕节商店于12月1日开张：在此之前，看看它出售什么吧。",
	[C14] = "冬幕节于12月1日开始。",
	[C15] = "待保留的箱子：%d  ·  于12月1日开启。",
	[C16] = "确认：%s，价格 %s",
	[C17] = "购买%s（%s）",
	[C18] = "%s？%s，它就是你的了。再说一次即可购买。",
	[C19] = "红宝石不够。等你的钱袋更重了再来吧。",
	[C20] = "%s，花费 %s。",
	[C21] = "拿着。别让人看见：%s比看上去更值钱。",
	[C22] = "潜行者训练师的箱子",
	[C23] = "一个箱子：%s",
	[C24] = "在等级奖励中",
	[C25] = "潜行者训练师出售一个",
	[C26] = "%s 红宝石",
	[C27] = "届时它的钥匙：%s 红宝石。",
	[N1] = "冬幕节，Limited Edition：箱子掉落至1月2日，12月1日起可开启。",
	[N2] = "圣骑士收藏：活动已结束，钥匙 5" .. GEM.s .. "；潜行者训练师以 20 钻石出售箱子。",
	[N3] = "金色“？”：所有箱子的传说武器。",
})
Add("zhTW", {
	[C1] = "並有 %s/100 的機率出現在等級的三個獎勵中。",
	[C2] = "盜賊訓練師出售它們：每個 %s 鑽石。",
	[C3] = "冬幕節箱子於12月1日開啟：在那之前請保留它們。",
	[C4] = "它們稍後才能開啟：在那之前請保留它們。",
	[C5] = "冬幕節將在 %s 後開始",
	[C6] = "冬幕節於12月1日開始",
	[C7] = "%s 後",
	[C8] = "屆時將開放每日和每週任務（每個任務一個冬幕節箱子）、成就（每個成就一個冬幕節箱子）、鑰匙、商店和禮物。它的箱子已經開始掉落：請保留它們，它們將於12月1日開啟。",
	[C9] = "鑰匙自12月1日起",
	[C10] = "禮物自12月1日起",
	[C11] = "自12月1日起可以獲得，每個都附帶一個冬幕節箱子。",
	[C12] = "每個冬幕節成就都會給予一個冬幕節箱子。",
	[C13] = "冬幕節商店於12月1日開張：在此之前，看看它出售什麼吧。",
	[C14] = "冬幕節於12月1日開始。",
	[C15] = "待保留的箱子：%d  ·  於12月1日開啟。",
	[C16] = "確認：%s，價格 %s",
	[C17] = "購買%s（%s）",
	[C18] = "%s？%s，它就是你的了。再說一次即可購買。",
	[C19] = "紅寶石不夠。等你的錢袋更重了再來吧。",
	[C20] = "%s，花費 %s。",
	[C21] = "拿著。別讓人看見：%s比看上去更值錢。",
	[C22] = "盜賊訓練師的箱子",
	[C23] = "一個箱子：%s",
	[C24] = "在等級獎勵中",
	[C25] = "盜賊訓練師出售一個",
	[C26] = "%s 紅寶石",
	[C27] = "屆時它的鑰匙：%s 紅寶石。",
	[N1] = "冬幕節，Limited Edition：箱子掉落至1月2日，12月1日起可開啟。",
	[N2] = "聖騎士收藏：活動已結束，鑰匙 5" .. GEM.s .. "；盜賊訓練師以 20 鑽石出售箱子。",
	[N3] = "金色「？」：所有箱子的傳說武器。",
})

-- (1.15.1, his words of November 18, 22 h 12: « Pour la caisse d'arme : créer un onglet, avec des quêtes, haut fait, etc »;
-- at 22 h 54: « Non tout dans la 1.15.1 ») The discovery of the Weapon Case Classic, until January 2 (Discovery.lua:
-- ns.ArmsDiscovery): its quests of the weapons (Quests.lua), its achievements (Achievements.lua), its page (the tab of the
-- discoveries, UI/DiscoveryPage.lua), the case of a quest by its name (UI/Quests.lua), its command and its test (Core.lua),
-- its line of the news.
local A1 = "Defeat %d humanoids that give experience"
local A2 = "Loot %d weapons"
local A3 = "Loot a weapon"
local A4 = "Loot %d weapons of uncommon quality or better"
local A5 = "Loot a weapon of uncommon quality or better"
local A6 = "Gain %d points in your weapon skills"
local A7 = "Fresh Recruit"
local A8 = "Weapon Bearer"
local A9 = "Man-at-Arms"
local A10 = "Weapon Master"
local A11 = "Lord of the Armory"
local A12 = "Quests of the discovery of the Weapon Case Classic completed: %d"
local A13 = "Quests of the Weapon Case Classic"
local A14 = "First Draw"
local A15 = "Stocked Armory"
local A16 = "Quartermaster"
local A17 = "A Weapon Case Classic opened."
local A18 = "Weapon Cases Classic opened: %d"
local A19 = "Weapon Cases Classic opened"
local A20 = "Weapon Rack"
local A21 = "Arsenal"
local A22 = "The Whole Armory"
local A23 = "%d different cards of the Weapon Case Classic Collection."
local A24 = "Every card of the Weapon Case Classic Collection, the weapons of legend aside."
local A25 = "Covert Operations"
local A26 = "A card of the Covert rank or better, out of a Weapon Case Classic."
local A27 = "Each quest and achievement: a case of its collection; a key of %s opens one."
local A28 = "+1 case: %s"
local A29 = "+%d cases: %s"
local A31 = "The test of the discovery needs the build of the author."
local A32 = "(Test: the discovery of the Weapon Case Classic on a copy of your collection, five million rubies in it; nothing is kept. /curator test armes again: back to your collection.)"
local N4 = "Weapon Case Classic: out now, with its discovery until January 2 (a case for each quest and achievement); key 1" .. GEM.s .. " 750" .. GEM.r .. "."
-- (1.15.1, his words of November 18, 23 h 59: « le voile d'hiver il s'agit d'une édition limité donc plus possible d'avoir des
-- caisses, mais ils peuvent tout de même ouvrir les caisses s'il en reste. bien mettre "Limited édition" ») The Winter Veil a
-- Limited Edition (Cases.lua: CS.LIMITED): its words on its case, in the case window, the inventory, the statistics; the
-- words, as he wrote them, the same in every language.
local L1 = "Limited Edition"
local L2 = "Limited Edition: none of its cases drops after January 2."
local L3 = "Limited Edition: its cases drop no more. A key of its edition still opens those left."

Add("frFR", {
	[A1] = "Vaincs %d humanoïdes qui rapportent de l'expérience",
	[A2] = "Obtiens %d armes en butin",
	[A3] = "Obtiens une arme en butin",
	[A4] = "Obtiens %d armes de qualité Inhabituelle ou mieux en butin",
	[A5] = "Obtiens une arme de qualité Inhabituelle ou mieux en butin",
	[A6] = "Gagne %d points dans tes compétences d'armes",
	[A7] = "Jeune recrue",
	[A8] = "Porteur d'armes",
	[A9] = "Homme d'armes",
	[A10] = "Maître d'armes",
	[A11] = "Seigneur de l'armurerie",
	[A12] = "Quêtes de la découverte de la Caisse d'armes Classic terminées : %d",
	[A13] = "Quêtes de la Caisse d'armes Classic",
	[A14] = "Arme au clair",
	[A15] = "Armurerie bien garnie",
	[A16] = "Intendant",
	[A17] = "Une Caisse d'armes Classic ouverte.",
	[A18] = "Caisses d'armes Classic ouvertes : %d",
	[A19] = "Caisses d'armes Classic ouvertes",
	[A20] = "Râtelier d'armes",
	[A21] = "Arsenal",
	[A22] = "Toute l'armurerie",
	[A23] = "%d cartes différentes de la Collection Caisse d'armes Classic.",
	[A24] = "Toutes les cartes de la Collection Caisse d'armes Classic, hors armes de légende.",
	[A25] = "Opérations secrètes",
	[A26] = "Une carte du rang Secret ou mieux, sortie d'une Caisse d'armes Classic.",
	[A27] = "Chaque quête et haut fait : une caisse de sa collection ; une clé de %s en ouvre une.",
	[A28] = "+1 caisse : %s",
	[A29] = "+%d caisses : %s",
	[A31] = "Le test de la découverte demande la version de l'auteur.",
	[A32] = "(Test : la découverte de la Caisse d'armes Classic sur une copie de ta collection, avec cinq millions de rubis ; rien n'est gardé. /curator test armes à nouveau : retour à ta collection.)",
	[N4] = "Caisse d'armes Classic : dès maintenant, avec sa découverte jusqu'au 2 janvier (une caisse par quête et haut fait) ; clé à 1" .. GEM.s .. " 750" .. GEM.r .. ".",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition : plus aucune de ses caisses ne tombe après le 2 janvier.",
	[L3] = "Limited Edition : ses caisses ne tombent plus. Une clé de son édition ouvre toujours celles qui restent.",
})
Add("deDE", {
	[A1] = "Besiege %d Humanoide, die Erfahrung geben",
	[A2] = "Erbeute %d Waffen",
	[A3] = "Erbeute eine Waffe",
	[A4] = "Erbeute %d Waffen der Qualität Ungewöhnlich oder besser",
	[A5] = "Erbeute eine Waffe der Qualität Ungewöhnlich oder besser",
	[A6] = "Steigere deine Waffenfertigkeiten um %d Punkte",
	[A7] = "Frischer Rekrut",
	[A8] = "Waffenträger",
	[A9] = "Waffenknecht",
	[A10] = "Waffenmeister",
	[A11] = "Herr der Waffenkammer",
	[A12] = "Abgeschlossene Quests der Entdeckung der Waffenkiste Classic: %d",
	[A13] = "Quests der Waffenkiste Classic",
	[A14] = "Blank gezogen",
	[A15] = "Gut bestückte Waffenkammer",
	[A16] = "Rüstmeister",
	[A17] = "Eine Waffenkiste Classic geöffnet.",
	[A18] = "Geöffnete Waffenkisten Classic: %d",
	[A19] = "Geöffnete Waffenkisten Classic",
	[A20] = "Waffenständer",
	[A21] = "Arsenal",
	[A22] = "Die ganze Waffenkammer",
	[A23] = "%d verschiedene Karten der Kollektion Waffenkiste Classic.",
	[A24] = "Alle Karten der Kollektion Waffenkiste Classic, ohne die legendären Waffen.",
	[A25] = "Verdeckte Operationen",
	[A26] = "Eine Karte des Rangs Verdeckt oder besser, aus einer Waffenkiste Classic.",
	[A27] = "Jede Quest und jeder Erfolg: eine Kiste ihrer Sammlung; ein Schlüssel für %s öffnet eine.",
	[A28] = "+1 Kiste: %s",
	[A29] = "+%d Kisten: %s",
	[A31] = "Der Test der Entdeckung braucht die Version des Autors.",
	[A32] = "(Test: die Entdeckung der Waffenkiste Classic auf einer Kopie deiner Sammlung, mit fünf Millionen Rubinen darin; nichts wird behalten. /curator test armes noch einmal: zurück zu deiner Sammlung.)",
	[N4] = "Waffenkiste Classic: ab sofort, mit ihrer Entdeckung bis zum 2. Januar (eine Kiste pro Quest und Erfolg); Schlüssel 1" .. GEM.s .. " 750" .. GEM.r .. ".",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition: Nach dem 2. Januar fällt keine ihrer Kisten mehr.",
	[L3] = "Limited Edition: Ihre Kisten fallen nicht mehr. Ein Schlüssel ihrer Edition öffnet die übrigen weiterhin.",
})
local ES3 = {
	[A1] = "Derrota a %d humanoides que den experiencia",
	[A2] = "Consigue %d armas como botín",
	[A3] = "Consigue un arma como botín",
	[A4] = "Consigue %d armas de calidad poco común o superior como botín",
	[A5] = "Consigue un arma de calidad poco común o superior como botín",
	[A6] = "Gana %d puntos en tus habilidades con armas",
	[A7] = "Recluta novato",
	[A8] = "Portador de armas",
	[A9] = "Hombre de armas",
	[A10] = "Maestro de armas",
	[A11] = "Señor de la armería",
	[A12] = "Misiones del descubrimiento de la Caja de armas Classic completadas: %d",
	[A13] = "Misiones de la Caja de armas Classic",
	[A14] = "Desenvainada",
	[A15] = "Armería surtida",
	[A16] = "Intendente",
	[A17] = "Una Caja de armas Classic abierta.",
	[A18] = "Cajas de armas Classic abiertas: %d",
	[A19] = "Cajas de armas Classic abiertas",
	[A20] = "Armero",
	[A21] = "Arsenal",
	[A22] = "Toda la armería",
	[A23] = "%d cartas distintas de la Colección Caja de armas Classic.",
	[A24] = "Todas las cartas de la Colección Caja de armas Classic, salvo las armas de leyenda.",
	[A25] = "Operaciones encubiertas",
	[A26] = "Una carta del rango Encubierto o superior, salida de una Caja de armas Classic.",
	[A27] = "Cada misión y cada logro: una caja de su colección; una llave de %s abre una.",
	[A28] = "+1 caja: %s",
	[A29] = "+%d cajas: %s",
	[A31] = "La prueba del descubrimiento necesita la versión del autor.",
	[A32] = "(Prueba: el descubrimiento de la Caja de armas Classic en una copia de tu colección, con cinco millones de rubíes; no se guarda nada. /curator test armes otra vez: vuelta a tu colección.)",
	[N4] = "Caja de armas Classic: ya disponible, con su descubrimiento hasta el 2 de enero (una caja por misión y logro); llave a 1" .. GEM.s .. " 750" .. GEM.r .. ".",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition: ninguna de sus cajas cae después del 2 de enero.",
	[L3] = "Limited Edition: sus cajas ya no caen. Una llave de su edición sigue abriendo las que quedan.",
}
Add("esES", ES3)
Add("esMX", ES3)
Add("ptBR", {
	[A1] = "Derrote %d humanoides que dão experiência",
	[A2] = "Saqueie %d armas",
	[A3] = "Saqueie uma arma",
	[A4] = "Saqueie %d armas de qualidade incomum ou melhor",
	[A5] = "Saqueie uma arma de qualidade incomum ou melhor",
	[A6] = "Ganhe %d pontos nas suas perícias com armas",
	[A7] = "Recruta novato",
	[A8] = "Portador de armas",
	[A9] = "Homem de armas",
	[A10] = "Mestre de armas",
	[A11] = "Senhor da armaria",
	[A12] = "Missões da descoberta da Caixa de Armas Classic concluídas: %d",
	[A13] = "Missões da Caixa de Armas Classic",
	[A14] = "Primeiro saque",
	[A15] = "Armaria abastecida",
	[A16] = "Intendente",
	[A17] = "Uma Caixa de Armas Classic aberta.",
	[A18] = "Caixas de Armas Classic abertas: %d",
	[A19] = "Caixas de Armas Classic abertas",
	[A20] = "Suporte de armas",
	[A21] = "Arsenal",
	[A22] = "Toda a armaria",
	[A23] = "%d cartas diferentes da Coleção Caixa de Armas Classic.",
	[A24] = "Todas as cartas da Coleção Caixa de Armas Classic, exceto as armas lendárias.",
	[A25] = "Operações secretas",
	[A26] = "Uma carta do nível Secreto ou melhor, tirada de uma Caixa de Armas Classic.",
	[A27] = "Cada missão e cada conquista: uma caixa da sua coleção; uma chave de %s abre uma.",
	[A28] = "+1 caixa: %s",
	[A29] = "+%d caixas: %s",
	[A31] = "O teste da descoberta precisa da versão do autor.",
	[A32] = "(Teste: a descoberta da Caixa de Armas Classic numa cópia da sua coleção, com cinco milhões de rubis; nada é guardado. /curator test armes de novo: volta à sua coleção.)",
	[N4] = "Caixa de Armas Classic: já disponível, com sua descoberta até 2 de janeiro (uma caixa por missão e conquista); chave a 1" .. GEM.s .. " 750" .. GEM.r .. ".",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition: nenhuma de suas caixas cai depois de 2 de janeiro.",
	[L3] = "Limited Edition: suas caixas não caem mais. Uma chave da sua edição ainda abre as que restam.",
})
Add("ruRU", {
	[A1] = "Победите гуманоидов, дающих опыт: %d",
	[A2] = "Получите оружие в добыче: %d",
	[A3] = "Получите оружие в добыче",
	[A4] = "Получите в добыче оружие необычного качества или лучше: %d",
	[A5] = "Получите в добыче оружие необычного качества или лучше",
	[A6] = "Повысьте оружейные навыки, очков: %d",
	[A7] = "Новобранец",
	[A8] = "Оруженосец",
	[A9] = "Ратник",
	[A10] = "Мастер оружия",
	[A11] = "Владыка оружейной",
	[A12] = "Выполнено заданий премьеры «Оружейного ящика Classic»: %d",
	[A13] = "Задания «Оружейного ящика Classic»",
	[A14] = "Клинок наголо",
	[A15] = "Полная оружейная",
	[A16] = "Интендант",
	[A17] = "Открыт «Оружейный ящик Classic».",
	[A18] = "Открыто «Оружейных ящиков Classic»: %d",
	[A19] = "Открыто «Оружейных ящиков Classic»",
	[A20] = "Оружейная стойка",
	[A21] = "Арсенал",
	[A22] = "Вся оружейная",
	[A23] = "Разные карты коллекции «Оружейный ящик Classic»: %d.",
	[A24] = "Все карты коллекции «Оружейный ящик Classic», кроме легендарного оружия.",
	[A25] = "Тайные операции",
	[A26] = "Карта ранга «Тайное» или выше из «Оружейного ящика Classic».",
	[A27] = "Каждое задание и достижение: ящик её коллекции; ключ за %s открывает один.",
	[A28] = "+1 ящик: %s",
	[A29] = "+%d ящ.: %s",
	[A31] = "Для теста премьеры нужна сборка автора.",
	[A32] = "(Тест: премьера «Оружейного ящика Classic» на копии вашей коллекции, с пятью миллионами рубинов; ничего не сохраняется. /curator test armes ещё раз: возврат к вашей коллекции.)",
	[N4] = "«Оружейный ящик Classic»: уже доступен, премьера до 2 января (ящик за каждое задание и достижение); ключ за 1" .. GEM.s .. " 750" .. GEM.r .. ".",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition: после 2 января ящики больше не выпадают.",
	[L3] = "Limited Edition: ящики больше не выпадают. Ключ этого издания по-прежнему открывает оставшиеся.",
})
Add("koKR", {
	[A1] = "경험치를 주는 인간형 %d마리 처치",
	[A2] = "전리품으로 무기 %d개 획득",
	[A3] = "전리품으로 무기 획득",
	[A4] = "전리품으로 고급 품질 이상의 무기 %d개 획득",
	[A5] = "전리품으로 고급 품질 이상의 무기 획득",
	[A6] = "무기 기술 %d포인트 올리기",
	[A7] = "신병",
	[A8] = "무기 담당병",
	[A9] = "중무장병",
	[A10] = "무기 전문가",
	[A11] = "무기고의 군주",
	[A12] = "무기 상자 Classic 발견 퀘스트 완료: %d",
	[A13] = "무기 상자 Classic 퀘스트",
	[A14] = "첫 발도",
	[A15] = "가득 찬 무기고",
	[A16] = "병참장교",
	[A17] = "무기 상자 Classic을 열었습니다.",
	[A18] = "연 무기 상자 Classic: %d",
	[A19] = "연 무기 상자 Classic",
	[A20] = "무기 거치대",
	[A21] = "병기고",
	[A22] = "무기고 전체",
	[A23] = "무기 상자 Classic 컬렉션의 서로 다른 카드 %d장.",
	[A24] = "전설의 무기를 제외한 무기 상자 Classic 컬렉션의 모든 카드.",
	[A25] = "은밀 작전",
	[A26] = "무기 상자 Classic에서 나온 은밀 등급 이상의 카드.",
	[A27] = "퀘스트와 업적마다 해당 컬렉션의 상자 하나. %s짜리 열쇠로 하나를 엽니다.",
	[A28] = "+상자 1개: %s",
	[A29] = "+상자 %d개: %s",
	[A31] = "발견 테스트에는 제작자 빌드가 필요합니다.",
	[A32] = "(테스트: 수집품 복사본으로 즐기는 무기 상자 Classic 발견, 루비 5백만 개 포함, 아무것도 저장되지 않습니다. /curator test armes 다시 입력: 원래 수집품으로 복귀.)",
	[N4] = "무기 상자 Classic: 지금 바로, 1월 2일까지 발견 이벤트(퀘스트와 업적마다 상자 하나); 열쇠 1" .. GEM.s .. " 750" .. GEM.r .. ".",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition: 1월 2일 이후로는 상자가 더 이상 나오지 않습니다.",
	[L3] = "Limited Edition: 상자가 더 이상 나오지 않습니다. 남은 상자는 해당 에디션의 열쇠로 계속 열 수 있습니다.",
})
Add("zhCN", {
	[A1] = "击败 %d 个能获得经验的人型生物",
	[A2] = "拾取 %d 件武器",
	[A3] = "拾取一件武器",
	[A4] = "拾取 %d 件优秀或更高品质的武器",
	[A5] = "拾取一件优秀或更高品质的武器",
	[A6] = "武器技能提升 %d 点",
	[A7] = "新兵",
	[A8] = "持械者",
	[A9] = "武装卫士",
	[A10] = "武器大师",
	[A11] = "军械库之主",
	[A12] = "完成的经典武器箱发现任务：%d",
	[A13] = "经典武器箱任务",
	[A14] = "首次拔刀",
	[A15] = "武库充盈",
	[A16] = "军需官",
	[A17] = "打开一个经典武器箱。",
	[A18] = "已打开的经典武器箱：%d",
	[A19] = "已打开的经典武器箱",
	[A20] = "武器架",
	[A21] = "军火库",
	[A22] = "整座军械库",
	[A23] = "经典武器箱收藏中的 %d 张不同卡牌。",
	[A24] = "经典武器箱收藏的所有卡牌（传奇武器除外）。",
	[A25] = "隐秘行动",
	[A26] = "从经典武器箱中获得一张隐秘或更高等级的卡牌。",
	[A27] = "每个任务和成就：一个该收藏的箱子；一把 %s 的钥匙打开一个。",
	[A28] = "+1 个箱子：%s",
	[A29] = "+%d 个箱子：%s",
	[A31] = "发现测试需要作者的版本。",
	[A32] = "（测试：在你收藏的副本上体验经典武器箱的发现，内含五百万红宝石；不会保留任何东西。再次输入 /curator test armes：回到你的收藏。）",
	[N4] = "经典武器箱：即刻推出，发现活动持续至1月2日（每个任务和成就一个箱子）；钥匙 1" .. GEM.s .. " 750" .. GEM.r .. "。",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition：1月2日之后不再掉落箱子。",
	[L3] = "Limited Edition：箱子不再掉落。该版本的钥匙仍可打开剩余的箱子。",
})
Add("zhTW", {
	[A1] = "擊敗 %d 個能獲得經驗的人型生物",
	[A2] = "拾取 %d 件武器",
	[A3] = "拾取一件武器",
	[A4] = "拾取 %d 件優秀或更高品質的武器",
	[A5] = "拾取一件優秀或更高品質的武器",
	[A6] = "武器技能提升 %d 點",
	[A7] = "新兵",
	[A8] = "持械者",
	[A9] = "武裝衛士",
	[A10] = "武器大師",
	[A11] = "軍械庫之主",
	[A12] = "完成的經典武器箱發現任務：%d",
	[A13] = "經典武器箱任務",
	[A14] = "首次拔刀",
	[A15] = "武庫充盈",
	[A16] = "軍需官",
	[A17] = "打開一個經典武器箱。",
	[A18] = "已打開的經典武器箱：%d",
	[A19] = "已打開的經典武器箱",
	[A20] = "武器架",
	[A21] = "軍火庫",
	[A22] = "整座軍械庫",
	[A23] = "經典武器箱收藏中的 %d 張不同卡牌。",
	[A24] = "經典武器箱收藏的所有卡牌（傳奇武器除外）。",
	[A25] = "隱密行動",
	[A26] = "從經典武器箱中獲得一張隱密或更高等級的卡牌。",
	[A27] = "每個任務和成就：一個該收藏的箱子；一把 %s 的鑰匙打開一個。",
	[A28] = "+1 個箱子：%s",
	[A29] = "+%d 個箱子：%s",
	[A31] = "發現測試需要作者的版本。",
	[A32] = "（測試：在你收藏的副本上體驗經典武器箱的發現，內含五百萬紅寶石；不會保留任何東西。再次輸入 /curator test armes：回到你的收藏。）",
	[N4] = "經典武器箱：即刻推出，發現活動持續至1月2日（每個任務和成就一個箱子）；鑰匙 1" .. GEM.s .. " 750" .. GEM.r .. "。",
	[L1] = "Limited Edition",
	[L2] = "Limited Edition：1月2日之後不再掉落箱子。",
	[L3] = "Limited Edition：箱子不再掉落。該版本的鑰匙仍可打開剩餘的箱子。",
})

-- (1.15.1, his words of November 19: « Pour le maitre des voleur, j'aimerai que ça soit soit genre "Voir mes
-- marchandises (Curator)" Puis on voit comme pour un vrai vendeur ») The window of a merchant of the masters who sell
-- cases (UI/Merchant.lua): the line of Curator under their options, the question before a good is bought, what a good
-- is.
local M1 = "See my goods (Curator)"
local M2 = "Buy a %s for %s?"
local M3 = "Opened with a key of its edition: %s."

Add("frFR", {
	[M1] = "Voir mes marchandises (Curator)",
	[M2] = "Acheter une %s pour %s ?",
	[M3] = "S'ouvre avec une clé de son édition : %s.",
})
Add("deDE", {
	[M1] = "Meine Waren ansehen (Curator)",
	[M2] = "%s für %s kaufen?",
	[M3] = "Öffnet sich mit einem Schlüssel ihrer Edition: %s.",
})
local ES4 = {
	[M1] = "Ver mis mercancías (Curator)",
	[M2] = "¿Comprar una %s por %s?",
	[M3] = "Se abre con una llave de su edición: %s.",
}
Add("esES", ES4)
Add("esMX", ES4)
Add("ptBR", {
	[M1] = "Ver minhas mercadorias (Curator)",
	[M2] = "Comprar uma %s por %s?",
	[M3] = "Abre com uma chave da sua edição: %s.",
})
Add("ruRU", {
	[M1] = "Посмотреть мои товары (Curator)",
	[M2] = "Купить %s за %s?",
	[M3] = "Открывается ключом своего издания: %s.",
})
Add("koKR", {
	[M1] = "내 물건 보기 (Curator)",
	[M2] = "%s을(를) %s에 구매하시겠습니까?",
	[M3] = "해당 에디션의 열쇠로 열립니다: %s.",
})
Add("zhCN", {
	[M1] = "查看我的货物（Curator）",
	[M2] = "购买%s，价格 %s？",
	[M3] = "用其版本的钥匙打开：%s。",
})
Add("zhTW", {
	[M1] = "查看我的貨物（Curator）",
	[M2] = "購買%s，價格 %s？",
	[M3] = "用其版本的鑰匙打開：%s。",
})

-- (1.15.1, his word of November 19: « Je préférerai que ça soit des "%" car 20 in 100 c'est pas beau ») Where the cases
-- come from, their chances in percent (Cases.lua: CS:WhereFrom, ns.Pct).
local P1 = "The cases come from the creatures that give experience (%s) and the quests turned in (%s)."
local P2 = "And a %s chance to be among the three rewards of a level."

Add("frFR", {
	[P1] = "Les caisses tombent des créatures qui donnent de l'expérience (%s) et des quêtes rendues (%s).",
	[P2] = "Et %s de chances d'être parmi les trois récompenses d'un niveau.",
})
Add("deDE", {
	[P1] = "Kisten fallen von Kreaturen, die Erfahrung geben (%s), und von abgegebenen Quests (%s).",
	[P2] = "Und eine Chance von %s, unter den drei Belohnungen einer Stufe zu sein.",
})
local ES5 = {
	[P1] = "Las cajas caen de las criaturas que dan experiencia (%s) y de las misiones entregadas (%s).",
	[P2] = "Y un %s de probabilidad de estar entre las tres recompensas de un nivel.",
}
Add("esES", ES5)
Add("esMX", ES5)
Add("ptBR", {
	[P1] = "As caixas caem das criaturas que dão experiência (%s) e das missões entregues (%s).",
	[P2] = "E %s de chance de estar entre as três recompensas de um nível.",
})
Add("ruRU", {
	[P1] = "Ящики выпадают из существ, дающих опыт (%s), и за сданные задания (%s).",
	[P2] = "И шанс %s оказаться среди трёх наград за уровень.",
})
Add("koKR", {
	[P1] = "상자는 경험치를 주는 생물(%s)과 완료한 퀘스트(%s)에서 나옵니다.",
	[P2] = "레벨 보상 세 가지 중 하나로 나올 확률도 %s입니다.",
})
Add("zhCN", {
	[P1] = "箱子来自提供经验的生物（%s）和交付的任务（%s）。",
	[P2] = "并有 %s 的几率出现在等级的三个奖励中。",
})
Add("zhTW", {
	[P1] = "箱子來自提供經驗的生物（%s）和交付的任務（%s）。",
	[P2] = "並有 %s 的機率出現在等級的三個獎勵中。",
})

-- (1.15.1, his words of November 19: « gardons cette currency Diamant mais genre ça va être des trucs que tu gagnes en
-- donjon/raid et pvp uniquement », his choices of 9 h 50, the cap of the week) The diamonds (Diamonds.lua): their gains
-- said in the chat, their pill in the album (UI/Rubies.lua), the displays of the reseller and the cases of the masters of
-- the rogues bought with them, the talent Rebate on them, the line of the news of 1.15.1 (UI/Mandatory.lua).
local D1 = "+1 diamond"
local D2 = "+%s diamonds"
local D3 = "Diamonds: +%s (%s)."
local D4 = "A dungeon finished"
local D5 = "This week, from the dungeons: %d / %d."
local D6 = "The diamonds of the dungeons of this week are all won: more from the weekly reset (Wednesday, 5:00 in Paris)."
local D7 = "This raid gave its diamonds this week already: more from the weekly reset (Wednesday, 5:00 in Paris)."
local D8 = "A raid finished"
local D9 = "A battleground won"
local D10 = "A battleground lost"
local D11 = "This week, from the battlegrounds: %d / %d."
local D12 = "The diamonds of the battlegrounds of this week are all won: more from the weekly reset (Wednesday, 5:00 in Paris)."
local D13 = "To start, with 1.15.1"
local D14 = "Diamonds"
local D15 = "Won only in the dungeons, the raids and the battlegrounds."
local D16 = "This week:"
local D17 = "A dungeon finished at your level: %s (%d / %d this week)"
local D18 = "A battleground: %s won, %s lost, if you took part (%d / %d this week)"
local D19 = "A raid of WoW Forever"
local D20 = "A raid finished, once a week each: %s (a raid of forty: %s)"
local D21 = "Done this week: %s"
local D22 = "The quests of the dungeons and of PvP of the week and of the month: theirs besides."
local D23 = "Weekly reset: Wednesday, 5:00 in Paris."
local D24 = "A display of 16 boosters, at the reseller: %s of a zone, %s of an event, %s of a dungeon, %s of a raid"
local D25 = "%s, at a master of the rogues: %s"
local D26 = "Not enough diamonds."
local D27 = "The displays bought with diamonds cost %s less."
local D28 = "%s diamonds"
local N5 = "Diamonds: a new currency of the dungeons, the raids and the battlegrounds; they alone buy the displays and the cases of the masters of the rogues."

Add("frFR", {
	[D1] = "+1 diamant",
	[D2] = "+%s diamants",
	[D3] = "Diamants : +%s (%s).",
	[D4] = "Un donjon terminé",
	[D5] = "Cette semaine, par les donjons : %d / %d.",
	[D6] = "Les diamants des donjons de cette semaine sont tous gagnés : d'autres après la remise à zéro hebdomadaire (mercredi, 5 h à Paris).",
	[D7] = "Ce raid a déjà donné ses diamants cette semaine : d'autres après la remise à zéro hebdomadaire (mercredi, 5 h à Paris).",
	[D8] = "Un raid terminé",
	[D9] = "Un champ de bataille gagné",
	[D10] = "Un champ de bataille perdu",
	[D11] = "Cette semaine, par les champs de bataille : %d / %d.",
	[D12] = "Les diamants des champs de bataille de cette semaine sont tous gagnés : d'autres après la remise à zéro hebdomadaire (mercredi, 5 h à Paris).",
	[D13] = "Pour commencer, avec la 1.15.1",
	[D14] = "Diamants",
	[D15] = "Gagnés uniquement dans les donjons, les raids et les champs de bataille.",
	[D16] = "Cette semaine :",
	[D17] = "Un donjon terminé à ton niveau : %s (%d / %d cette semaine)",
	[D18] = "Un champ de bataille : %s gagné, %s perdu, si tu y as participé (%d / %d cette semaine)",
	[D19] = "Un raid de WoW Forever",
	[D20] = "Un raid terminé, une fois par semaine chacun : %s (un raid à quarante : %s)",
	[D21] = "Faits cette semaine : %s",
	[D22] = "Les quêtes des donjons et de JcJ de la semaine et du mois : les leurs en plus.",
	[D23] = "Remise à zéro hebdomadaire : mercredi, 5 h à Paris.",
	[D24] = "Un display de 16 boosters, chez le revendeur : %s d'une zone, %s d'un événement, %s d'un donjon, %s d'un raid",
	[D25] = "%s, chez un maître des voleurs : %s",
	[D26] = "Pas assez de diamants.",
	[D27] = "Les displays achetés avec des diamants coûtent %s de moins.",
	[D28] = "%s diamants",
	[N5] = "Diamants : une nouvelle monnaie des donjons, des raids et des champs de bataille ; eux seuls achètent les displays et les caisses des maîtres des voleurs.",
})
Add("deDE", {
	[D1] = "+1 Diamant",
	[D2] = "+%s Diamanten",
	[D3] = "Diamanten: +%s (%s).",
	[D4] = "Ein Dungeon abgeschlossen",
	[D5] = "Diese Woche aus Dungeons: %d / %d.",
	[D6] = "Die Diamanten der Dungeons dieser Woche sind alle gewonnen: weitere nach dem wöchentlichen Reset (Mittwoch, 5:00 Uhr Pariser Zeit).",
	[D7] = "Dieser Schlachtzug hat seine Diamanten diese Woche schon gegeben: weitere nach dem wöchentlichen Reset (Mittwoch, 5:00 Uhr Pariser Zeit).",
	[D8] = "Ein Schlachtzug abgeschlossen",
	[D9] = "Ein Schlachtfeld gewonnen",
	[D10] = "Ein Schlachtfeld verloren",
	[D11] = "Diese Woche aus Schlachtfeldern: %d / %d.",
	[D12] = "Die Diamanten der Schlachtfelder dieser Woche sind alle gewonnen: weitere nach dem wöchentlichen Reset (Mittwoch, 5:00 Uhr Pariser Zeit).",
	[D13] = "Zum Start, mit 1.15.1",
	[D14] = "Diamanten",
	[D15] = "Nur in Dungeons, Schlachtzügen und auf Schlachtfeldern zu gewinnen.",
	[D16] = "Diese Woche:",
	[D17] = "Ein Dungeon auf deiner Stufe abgeschlossen: %s (%d / %d diese Woche)",
	[D18] = "Ein Schlachtfeld: %s gewonnen, %s verloren, wenn du teilgenommen hast (%d / %d diese Woche)",
	[D19] = "Ein Schlachtzug von WoW Forever",
	[D20] = "Ein Schlachtzug abgeschlossen, jeder einmal pro Woche: %s (ein Schlachtzug für vierzig: %s)",
	[D21] = "Diese Woche erledigt: %s",
	[D22] = "Die Dungeon- und PvP-Quests der Woche und des Monats: ihre eigenen zusätzlich.",
	[D23] = "Wöchentlicher Reset: Mittwoch, 5:00 Uhr Pariser Zeit.",
	[D24] = "Ein Display mit 16 Boostern beim Wiederverkäufer: %s für eine Zone, %s für ein Ereignis, %s für einen Dungeon, %s für einen Schlachtzug",
	[D25] = "%s, bei einem Schurkenlehrer: %s",
	[D26] = "Nicht genug Diamanten.",
	[D27] = "Mit Diamanten gekaufte Displays kosten %s weniger.",
	[D28] = "%s Diamanten",
	[N5] = "Diamanten: eine neue Währung aus Dungeons, Schlachtzügen und Schlachtfeldern; nur sie kaufen die Displays und die Kisten der Schurkenlehrer.",
})
local ES6 = {
	[D1] = "+1 diamante",
	[D2] = "+%s diamantes",
	[D3] = "Diamantes: +%s (%s).",
	[D4] = "Una mazmorra completada",
	[D5] = "Esta semana, por las mazmorras: %d / %d.",
	[D6] = "Ya ganaste todos los diamantes de las mazmorras de esta semana: más tras el reinicio semanal (miércoles, 5:00 hora de París).",
	[D7] = "Esta banda ya dio sus diamantes esta semana: más tras el reinicio semanal (miércoles, 5:00 hora de París).",
	[D8] = "Una banda completada",
	[D9] = "Un campo de batalla ganado",
	[D10] = "Un campo de batalla perdido",
	[D11] = "Esta semana, por los campos de batalla: %d / %d.",
	[D12] = "Ya ganaste todos los diamantes de los campos de batalla de esta semana: más tras el reinicio semanal (miércoles, 5:00 hora de París).",
	[D13] = "Para empezar, con la 1.15.1",
	[D14] = "Diamantes",
	[D15] = "Se ganan solo en las mazmorras, las bandas y los campos de batalla.",
	[D16] = "Esta semana:",
	[D17] = "Una mazmorra completada a tu nivel: %s (%d / %d esta semana)",
	[D18] = "Un campo de batalla: %s si ganas, %s si pierdes, si participaste (%d / %d esta semana)",
	[D19] = "Una banda de WoW Forever",
	[D20] = "Una banda completada, una vez por semana cada una: %s (una banda de cuarenta: %s)",
	[D21] = "Hechas esta semana: %s",
	[D22] = "Las misiones de mazmorra y de JcJ de la semana y del mes: las suyas además.",
	[D23] = "Reinicio semanal: miércoles, 5:00 hora de París.",
	[D24] = "Una caja de 16 sobres, en el revendedor: %s de una zona, %s de un evento, %s de una mazmorra, %s de una banda",
	[D25] = "%s, con un instructor de pícaros: %s",
	[D26] = "No tienes suficientes diamantes.",
	[D27] = "Las cajas compradas con diamantes cuestan un %s menos.",
	[D28] = "%s diamantes",
	[N5] = "Diamantes: una nueva moneda de las mazmorras, las bandas y los campos de batalla; solo ellos compran las cajas de sobres y las cajas de los instructores de pícaros.",
}
Add("esES", ES6)
Add("esMX", ES6)
Add("ptBR", {
	[D1] = "+1 diamante",
	[D2] = "+%s diamantes",
	[D3] = "Diamantes: +%s (%s).",
	[D4] = "Uma masmorra concluída",
	[D5] = "Esta semana, pelas masmorras: %d / %d.",
	[D6] = "Os diamantes das masmorras desta semana já foram todos ganhos: mais após o reinício semanal (quarta-feira, 5h no horário de Paris).",
	[D7] = "Esta raide já deu seus diamantes esta semana: mais após o reinício semanal (quarta-feira, 5h no horário de Paris).",
	[D8] = "Uma raide concluída",
	[D9] = "Um campo de batalha vencido",
	[D10] = "Um campo de batalha perdido",
	[D11] = "Esta semana, pelos campos de batalha: %d / %d.",
	[D12] = "Os diamantes dos campos de batalha desta semana já foram todos ganhos: mais após o reinício semanal (quarta-feira, 5h no horário de Paris).",
	[D13] = "Para começar, com a 1.15.1",
	[D14] = "Diamantes",
	[D15] = "Ganhos apenas nas masmorras, nas raides e nos campos de batalha.",
	[D16] = "Esta semana:",
	[D17] = "Uma masmorra concluída no seu nível: %s (%d / %d esta semana)",
	[D18] = "Um campo de batalha: %s vencido, %s perdido, se você participou (%d / %d esta semana)",
	[D19] = "Uma raide de WoW Forever",
	[D20] = "Uma raide concluída, uma vez por semana cada: %s (uma raide de quarenta: %s)",
	[D21] = "Feitas esta semana: %s",
	[D22] = "As missões de masmorra e de JxJ da semana e do mês: as delas além disso.",
	[D23] = "Reinício semanal: quarta-feira, 5h no horário de Paris.",
	[D24] = "Uma caixa de 16 pacotes, no revendedor: %s de uma zona, %s de um evento, %s de uma masmorra, %s de uma raide",
	[D25] = "%s, com um instrutor de ladinos: %s",
	[D26] = "Diamantes insuficientes.",
	[D27] = "As caixas compradas com diamantes custam %s menos.",
	[D28] = "%s diamantes",
	[N5] = "Diamantes: uma nova moeda das masmorras, raides e campos de batalha; só eles compram as caixas de pacotes e as caixas dos instrutores de ladinos.",
})
Add("ruRU", {
	[D1] = "+1 алмаз",
	[D2] = "+%s алмазов",
	[D3] = "Алмазы: +%s (%s).",
	[D4] = "Подземелье пройдено",
	[D5] = "На этой неделе за подземелья: %d / %d.",
	[D6] = "Все алмазы подземелий этой недели получены: новые после еженедельного сброса (среда, 5:00 по Парижу).",
	[D7] = "Этот рейд уже дал свои алмазы на этой неделе: новые после еженедельного сброса (среда, 5:00 по Парижу).",
	[D8] = "Рейд пройден",
	[D9] = "Поле боя: победа",
	[D10] = "Поле боя: поражение",
	[D11] = "На этой неделе за поля боя: %d / %d.",
	[D12] = "Все алмазы полей боя этой недели получены: новые после еженедельного сброса (среда, 5:00 по Парижу).",
	[D13] = "Для начала, с версией 1.15.1",
	[D14] = "Алмазы",
	[D15] = "Добываются только в подземельях, рейдах и на полях боя.",
	[D16] = "На этой неделе:",
	[D17] = "Подземелье, пройденное на вашем уровне: %s (%d / %d на этой неделе)",
	[D18] = "Поле боя: %s за победу, %s за поражение, если вы участвовали (%d / %d на этой неделе)",
	[D19] = "Рейд WoW Forever",
	[D20] = "Пройденный рейд, каждый раз в неделю: %s (рейд на сорок человек: %s)",
	[D21] = "Пройдены на этой неделе: %s",
	[D22] = "Задания подземелий и PvP недели и месяца: их алмазы сверх того.",
	[D23] = "Еженедельный сброс: среда, 5:00 по Парижу.",
	[D24] = "Коробка из 16 бустеров у перекупщика: %s для зоны, %s для события, %s для подземелья, %s для рейда",
	[D25] = "%s у наставника разбойников: %s",
	[D26] = "Недостаточно алмазов.",
	[D27] = "Коробки, покупаемые за алмазы, стоят на %s дешевле.",
	[D28] = "%s алмазов",
	[N5] = "Алмазы: новая валюта подземелий, рейдов и полей боя; только на них покупаются коробки и ящики наставников разбойников.",
})
Add("koKR", {
	[D1] = "+1 다이아몬드",
	[D2] = "+%s 다이아몬드",
	[D3] = "다이아몬드: +%s (%s).",
	[D4] = "던전 완료",
	[D5] = "이번 주 던전 획득: %d / %d.",
	[D6] = "이번 주 던전 다이아몬드를 모두 획득했습니다. 주간 초기화(수요일 파리 시각 5시) 후 다시 얻을 수 있습니다.",
	[D7] = "이 공격대는 이번 주에 이미 다이아몬드를 주었습니다. 주간 초기화(수요일 파리 시각 5시) 후 다시 얻을 수 있습니다.",
	[D8] = "공격대 완료",
	[D9] = "전장 승리",
	[D10] = "전장 패배",
	[D11] = "이번 주 전장 획득: %d / %d.",
	[D12] = "이번 주 전장 다이아몬드를 모두 획득했습니다. 주간 초기화(수요일 파리 시각 5시) 후 다시 얻을 수 있습니다.",
	[D13] = "시작 선물, 1.15.1",
	[D14] = "다이아몬드",
	[D15] = "던전, 공격대, 전장에서만 얻을 수 있습니다.",
	[D16] = "이번 주:",
	[D17] = "내 레벨에 맞는 던전 완료: %s (이번 주 %d / %d)",
	[D18] = "전장: 승리 %s, 패배 %s, 참여한 경우 (이번 주 %d / %d)",
	[D19] = "WoW Forever 공격대",
	[D20] = "공격대 완료, 각각 주 1회: %s (40인 공격대: %s)",
	[D21] = "이번 주 완료: %s",
	[D22] = "주간 및 월간 던전·PvP 퀘스트: 별도로 지급.",
	[D23] = "주간 초기화: 수요일 파리 시각 5시.",
	[D24] = "재판매상의 부스터 16개 디스플레이: 지역 %s, 이벤트 %s, 던전 %s, 공격대 %s",
	[D25] = "%s, 도적 상급자에게서: %s",
	[D26] = "다이아몬드가 부족합니다.",
	[D27] = "다이아몬드로 사는 디스플레이의 가격이 %s 줄어듭니다.",
	[D28] = "다이아몬드 %s개",
	[N5] = "다이아몬드: 던전, 공격대, 전장의 새 화폐. 디스플레이와 도적 상급자의 상자는 다이아몬드로만 삽니다.",
})
Add("zhCN", {
	[D1] = "+1 钻石",
	[D2] = "+%s 钻石",
	[D3] = "钻石：+%s（%s）。",
	[D4] = "完成一个地下城",
	[D5] = "本周来自地下城：%d / %d。",
	[D6] = "本周地下城的钻石已全部获得：每周重置后（周三巴黎时间 5:00）可再获得。",
	[D7] = "该团队副本本周已给过钻石：每周重置后（周三巴黎时间 5:00）可再获得。",
	[D8] = "完成一个团队副本",
	[D9] = "战场胜利",
	[D10] = "战场失败",
	[D11] = "本周来自战场：%d / %d。",
	[D12] = "本周战场的钻石已全部获得：每周重置后（周三巴黎时间 5:00）可再获得。",
	[D13] = "开局赠送，随 1.15.1",
	[D14] = "钻石",
	[D15] = "只能在地下城、团队副本和战场中获得。",
	[D16] = "本周：",
	[D17] = "完成一个与你等级相符的地下城：%s（本周 %d / %d）",
	[D18] = "战场：胜利 %s，失败 %s，需有参与（本周 %d / %d）",
	[D19] = "WoW Forever 的团队副本",
	[D20] = "完成团队副本，每个每周一次：%s（四十人团队副本：%s）",
	[D21] = "本周已完成：%s",
	[D22] = "每周和每月的地下城与 PvP 任务：另有其钻石。",
	[D23] = "每周重置：周三巴黎时间 5:00。",
	[D24] = "转卖商处的 16 个补充包的补充包盒：区域 %s，活动 %s，地下城 %s，团队副本 %s",
	[D25] = "%s，潜行者训练师处：%s",
	[D26] = "钻石不足。",
	[D27] = "用钻石购买的补充包盒价格降低%s。",
	[D28] = "%s 钻石",
	[N5] = "钻石：来自地下城、团队副本和战场的新货币；只有钻石能购买补充包盒和潜行者训练师的箱子。",
})
Add("zhTW", {
	[D1] = "+1 鑽石",
	[D2] = "+%s 鑽石",
	[D3] = "鑽石：+%s（%s）。",
	[D4] = "完成一個地城",
	[D5] = "本週來自地城：%d / %d。",
	[D6] = "本週地城的鑽石已全部獲得：每週重置後（週三巴黎時間 5:00）可再獲得。",
	[D7] = "該團隊副本本週已給過鑽石：每週重置後（週三巴黎時間 5:00）可再獲得。",
	[D8] = "完成一個團隊副本",
	[D9] = "戰場勝利",
	[D10] = "戰場失敗",
	[D11] = "本週來自戰場：%d / %d。",
	[D12] = "本週戰場的鑽石已全部獲得：每週重置後（週三巴黎時間 5:00）可再獲得。",
	[D13] = "開局贈送，隨 1.15.1",
	[D14] = "鑽石",
	[D15] = "只能在地城、團隊副本和戰場中獲得。",
	[D16] = "本週：",
	[D17] = "完成一個與你等級相符的地城：%s（本週 %d / %d）",
	[D18] = "戰場：勝利 %s，失敗 %s，需有參與（本週 %d / %d）",
	[D19] = "WoW Forever 的團隊副本",
	[D20] = "完成團隊副本，每個每週一次：%s（四十人團隊副本：%s）",
	[D21] = "本週已完成：%s",
	[D22] = "每週和每月的地城與 PvP 任務：另有其鑽石。",
	[D23] = "每週重置：週三巴黎時間 5:00。",
	[D24] = "轉賣商處的 16 個補充包的補充包盒：區域 %s，活動 %s，地城 %s，團隊副本 %s",
	[D25] = "%s，盜賊訓練師處：%s",
	[D26] = "鑽石不足。",
	[D27] = "用鑽石購買的補充包盒價格降低%s。",
	[D28] = "%s 鑽石",
	[N5] = "鑽石：來自地城、團隊副本和戰場的新貨幣；只有鑽石能購買補充包盒和盜賊訓練師的箱子。",
})

-- (1.15.1, his words of November 19: « je veux la même avec l'autre marchand ») The window of a merchant of the reseller
-- (UI/Merchant.lua): the question before one of his cards or one of his displays is bought, when his cards change.
local M4 = "Buy %s for %s?"
local M5 = "Buy a display of %s for %s?"
local M6 = "Other cards in %s"

Add("frFR", {
	[M4] = "Acheter %s pour %s ?",
	[M5] = "Acheter un display de %s pour %s ?",
	[M6] = "Autres cartes dans %s",
})
Add("deDE", {
	[M4] = "%s für %s kaufen?",
	[M5] = "Ein Display von %s für %s kaufen?",
	[M6] = "Andere Karten in %s",
})
local ES7 = {
	[M4] = "¿Comprar %s por %s?",
	[M5] = "¿Comprar una caja de %s por %s?",
	[M6] = "Otras cartas en %s",
}
Add("esES", ES7)
Add("esMX", ES7)
Add("ptBR", {
	[M4] = "Comprar %s por %s?",
	[M5] = "Comprar uma caixa de %s por %s?",
	[M6] = "Outras cartas em %s",
})
Add("ruRU", {
	[M4] = "Купить «%s» за %s?",
	[M5] = "Купить коробку альбома «%s» за %s?",
	[M6] = "Другие карты через %s",
})
Add("koKR", {
	[M4] = "%s을(를) %s에 구매하시겠습니까?",
	[M5] = "%s 디스플레이를 %s에 구매하시겠습니까?",
	[M6] = "%s 후 다른 카드",
})
Add("zhCN", {
	[M4] = "购买%s，价格 %s？",
	[M5] = "购买%s的补充包盒，价格 %s？",
	[M6] = "%s后有其他卡牌",
})
Add("zhTW", {
	[M4] = "購買%s，價格 %s？",
	[M5] = "購買%s的補充包盒，價格 %s？",
	[M6] = "%s後有其他卡牌",
})

-- (1.15.1, his words of November 19, 12 h 21: « Rubis rouge, Rubis argenté et Rubis en Or », « 1000 Rubis rouge = 1 rubis
-- d'argent, 1000 rubis d'argent = 1 rubis d'or », « c'est la même currency comme pour les Po du jeu ») The rubies written as
-- the gold of the game (Rubies.lua: RB.Text): the line of the purse and of the boxes of a price, the keys of a case, their
-- line of the news of 1.15.1 (UI/Mandatory.lua), and the line of the Bourse made as the auction house of the game.
local G7 = "1,000 red rubies make a silver ruby, 1,000 silver rubies a gold ruby: one currency, written as the gold of the game."
local G13 = "Its keys, from then: %s."
local G14 = "No limit of a day. One key of its edition opens one: %s."
local N6 = "Rubies: written as the gold of the game, in gold (a million), silver (a thousand) and red; the Exchange made as the auction house of the game."

Add("frFR", {
	[G7] = "1 000 rubis rouges font un rubis d'argent, 1 000 rubis d'argent un rubis d'or : une seule monnaie, écrite comme l'or du jeu.",
	[G13] = "Ses clés, dès lors : %s.",
	[G14] = "Aucune limite par jour. Une clé de son édition en ouvre une : %s.",
	[N6] = "Rubis : écrits comme l'or du jeu, en rubis d'or (un million), d'argent (mille) et rouges ; la Bourse faite comme l'hôtel des ventes.",
})
Add("deDE", {
	[G7] = "1.000 rote Rubine ergeben einen Silberrubin, 1.000 Silberrubine einen Goldrubin: eine einzige Währung, geschrieben wie das Gold des Spiels.",
	[G13] = "Ihre Schlüssel ab dann: %s.",
	[G14] = "Kein Tageslimit. Ein Schlüssel ihrer Edition öffnet eine: %s.",
	[N6] = "Rubine: geschrieben wie das Gold des Spiels, Goldrubine (eine Million), Silberrubine (tausend) und rote; die Börse wie das Auktionshaus.",
})
local ES8 = {
	[G7] = "1000 rubíes rojos hacen un rubí de plata, 1000 rubíes de plata un rubí de oro: una sola moneda, escrita como el oro del juego.",
	[G13] = "Sus llaves, desde entonces: %s.",
	[G14] = "Sin límite diario. Una llave de su edición abre una: %s.",
	[N6] = "Rubíes: escritos como el oro del juego, rubíes de oro (un millón), de plata (mil) y rojos; la Bolsa hecha como la casa de subastas.",
}
Add("esES", ES8)
Add("esMX", ES8)
Add("ptBR", {
	[G7] = "1.000 rubis vermelhos fazem um rubi de prata, 1.000 rubis de prata um rubi de ouro: uma só moeda, escrita como o ouro do jogo.",
	[G13] = "Suas chaves, a partir de então: %s.",
	[G14] = "Sem limite diário. Uma chave da sua edição abre uma: %s.",
	[N6] = "Rubis: escritos como o ouro do jogo, rubis de ouro (um milhão), de prata (mil) e vermelhos; a Bolsa feita como a casa de leilões.",
})
Add("ruRU", {
	[G7] = "1000 красных рубинов составляют серебряный рубин, 1000 серебряных рубинов составляют золотой: одна валюта, записанная как золото в игре.",
	[G13] = "Его ключи с этого момента: %s.",
	[G14] = "Без дневного лимита. Один ключ его издания открывает один ящик: %s.",
	[N6] = "Рубины: записываются как золото в игре, золотые (по миллиону), серебряные (по тысяче) и красные; биржа устроена как аукцион игры.",
})
Add("koKR", {
	[G7] = "빨간 루비 1,000개는 은 루비 1개, 은 루비 1,000개는 금 루비 1개입니다. 게임의 골드처럼 표기되는 하나의 화폐입니다.",
	[G13] = "그 이후 열쇠: %s.",
	[G14] = "하루 제한 없음. 해당 에디션의 열쇠 하나로 하나를 엽니다: %s.",
	[N6] = "루비: 게임의 골드처럼 금 루비(각 백만), 은 루비(각 천), 빨간 루비로 표기합니다. 거래소는 게임의 경매장처럼 바뀌었습니다.",
})
Add("zhCN", {
	[G7] = "1000 红宝石为 1 银红宝石，1000 银红宝石为 1 金红宝石：同一种货币，写法如同游戏中的金币。",
	[G13] = "此后其钥匙：%s。",
	[G14] = "每日无上限。其版本的一把钥匙打开一个：%s。",
	[N6] = "红宝石：写法如同游戏中的金币，金红宝石（每颗一百万）、银红宝石（每颗一千）和红宝石；交易所做得如同游戏的拍卖行。",
})
Add("zhTW", {
	[G7] = "1000 紅寶石為 1 銀紅寶石，1000 銀紅寶石為 1 金紅寶石：同一種貨幣，寫法如同遊戲中的金幣。",
	[G13] = "此後其鑰匙：%s。",
	[G14] = "每日無上限。其版本的一把鑰匙打開一個：%s。",
	[N6] = "紅寶石：寫法如同遊戲中的金幣，金紅寶石（每顆一百萬）、銀紅寶石（每顆一千）和紅寶石；交易所做得如同遊戲的拍賣場。",
})

-- (1.15.1, his words of November 19, 12 h 39: « Pour l'HV (la bourse) je veux que ça ressemble à l'identique du HV qu'on
-- connait avec les différentes genre », 12 h 45: « Fait pareil ») The Bourse as the auction house of the game (UI/Market.lua):
-- the words of its pages where the client has none of its own (AUCTION_HOUSE_BUY_TAB and the others: its words, in the
-- language of the client, first), its categories, its filters, its windows that ask before.
local H1 = "Browse Auctions"
local H2 = "Post Auctions"
local H3 = "Auctions"
local H4 = "Bids"
local H5 = "Filter"
local H6 = "Name"
local H7 = "Avail."
local H8 = "Item"
local H9 = "Buyout Price"
local H10 = "per item"
local H11 = "Quantity"
local H12 = "Deposit"
local H13 = "Total Price"
local H14 = "Create Auction"
local H15 = "Buy Out"
local H16 = "Buy Now"
local H17 = "Cancel Auction"
local H18 = "Yes"
local H19 = "No"
local H20 = "OK"
local H21 = "Date"
local H22 = "Details"
local H23 = "Edition"
local H24 = "Every price"
local H25 = "Limited editions"
local H26 = "Median"
local H27 = "Price..."
local H28 = "Rarity"
local H29 = "Since"
local H30 = "State"
local H31 = "What happened"
local H32 = "Withdraw the order"
local H33 = "Withdraw this buy order?"
local H34 = "Cancel this auction?"
local H35 = "%d on sale"
local H36 = "(given back if it sells)"
local H37 = "A star: this thing first in your selection, in the game and on the website. A right click on a line puts it in your favorites."
local H38 = "Barters among them"
local H39 = "Choose a listing (right click: its sheet)."
local H40 = "Choose on the right what you put on sale."
local H41 = "Click: its listings one by one. Right click: in or out of your favorites."
local H42 = "The buy orders of the other players for what you have: choose one on the right, the plainest of your copies that answers it goes."

Add("frFR", {
	[H1] = "Consulter les ventes",
	[H2] = "Mettre en vente",
	[H3] = "Ventes",
	[H4] = "Offres",
	[H5] = "Filtrer",
	[H6] = "Nom",
	[H7] = "Disp.",
	[H8] = "Objet",
	[H9] = "Prix d'achat",
	[H10] = "par objet",
	[H11] = "Quantité",
	[H12] = "Dépôt",
	[H13] = "Prix total",
	[H14] = "Créer une vente",
	[H15] = "Achat immédiat",
	[H16] = "Acheter maintenant",
	[H17] = "Annuler la vente",
	[H18] = "Oui",
	[H19] = "Non",
	[H20] = "OK",
	[H21] = "Date",
	[H22] = "Détails",
	[H23] = "Édition",
	[H24] = "Tous les prix",
	[H25] = "Éditions limitées",
	[H26] = "Médiane",
	[H27] = "Prix...",
	[H28] = "Rareté",
	[H29] = "Depuis",
	[H30] = "État",
	[H31] = "Ce qui s'est passé",
	[H32] = "Retirer l'ordre",
	[H33] = "Retirer cet ordre d'achat ?",
	[H34] = "Annuler cette vente ?",
	[H35] = "%d en vente",
	[H36] = "(rendu si elle se vend)",
	[H37] = "Une étoile : cet objet en tête de ta sélection, dans le jeu et sur le site. Un clic droit sur une ligne le met dans tes favoris.",
	[H38] = "Des trocs parmi elles",
	[H39] = "Choisis une annonce (clic droit : sa fiche).",
	[H40] = "Choisis à droite ce que tu mets en vente.",
	[H41] = "Clic : ses annonces une par une. Clic droit : dans tes favoris, ou hors d'eux.",
	[H42] = "Les ordres d'achat des autres joueurs pour ce que tu as : choisis-en un à droite, la plus simple de tes copies qui y répond part.",
})
Add("deDE", {
	[H1] = "Auktionen durchsuchen",
	[H2] = "Auktionen erstellen",
	[H3] = "Auktionen",
	[H4] = "Gebote",
	[H5] = "Filter",
	[H6] = "Name",
	[H7] = "Verf.",
	[H8] = "Gegenstand",
	[H9] = "Sofortkaufpreis",
	[H10] = "pro Gegenstand",
	[H11] = "Menge",
	[H12] = "Anzahlung",
	[H13] = "Gesamtpreis",
	[H14] = "Auktion erstellen",
	[H15] = "Sofortkauf",
	[H16] = "Jetzt kaufen",
	[H17] = "Auktion abbrechen",
	[H18] = "Ja",
	[H19] = "Nein",
	[H20] = "OK",
	[H21] = "Datum",
	[H22] = "Details",
	[H23] = "Edition",
	[H24] = "Jeder Preis",
	[H25] = "Limitierte Editionen",
	[H26] = "Median",
	[H27] = "Preis...",
	[H28] = "Seltenheit",
	[H29] = "Seit",
	[H30] = "Status",
	[H31] = "Was geschah",
	[H32] = "Auftrag zurückziehen",
	[H33] = "Diesen Kaufauftrag zurückziehen?",
	[H34] = "Diese Auktion abbrechen?",
	[H35] = "%d im Angebot",
	[H36] = "(zurück, wenn sie verkauft wird)",
	[H37] = "Ein Stern: diese Sache zuerst in deiner Auswahl, im Spiel und auf der Website. Ein Rechtsklick auf eine Zeile setzt sie unter deine Favoriten.",
	[H38] = "Tauschangebote darunter",
	[H39] = "Wähle ein Angebot (Rechtsklick: sein Steckbrief).",
	[H40] = "Wähle rechts, was du verkaufst.",
	[H41] = "Klick: ihre Angebote einzeln. Rechtsklick: in deine Favoriten oder heraus.",
	[H42] = "Die Kaufaufträge der anderen Spieler für das, was du hast: wähle rechts einen, die schlichteste deiner Kopien, die ihm entspricht, geht.",
})
local ES9 = {
	[H1] = "Buscar subastas",
	[H2] = "Crear subastas",
	[H3] = "Subastas",
	[H4] = "Pujas",
	[H5] = "Filtrar",
	[H6] = "Nombre",
	[H7] = "Disp.",
	[H8] = "Objeto",
	[H9] = "Precio de compra",
	[H10] = "por objeto",
	[H11] = "Cantidad",
	[H12] = "Depósito",
	[H13] = "Precio total",
	[H14] = "Crear subasta",
	[H15] = "Comprar ya",
	[H16] = "Comprar ahora",
	[H17] = "Cancelar subasta",
	[H18] = "Sí",
	[H19] = "No",
	[H20] = "Aceptar",
	[H21] = "Fecha",
	[H22] = "Detalles",
	[H23] = "Edición",
	[H24] = "Todos los precios",
	[H25] = "Ediciones limitadas",
	[H26] = "Mediana",
	[H27] = "Precio...",
	[H28] = "Rareza",
	[H29] = "Desde",
	[H30] = "Estado",
	[H31] = "Lo que pasó",
	[H32] = "Retirar la orden",
	[H33] = "¿Retirar esta orden de compra?",
	[H34] = "¿Cancelar esta subasta?",
	[H35] = "%d en venta",
	[H36] = "(se devuelve si se vende)",
	[H37] = "Una estrella: este objeto primero en tu selección, en el juego y en la web. Un clic derecho en una línea lo pone en tus favoritos.",
	[H38] = "Hay trueques entre ellas",
	[H39] = "Elige un anuncio (clic derecho: su ficha).",
	[H40] = "Elige a la derecha lo que pones en venta.",
	[H41] = "Clic: sus anuncios uno a uno. Clic derecho: en tus favoritos o fuera de ellos.",
	[H42] = "Las órdenes de compra de los demás jugadores para lo que tienes: elige una a la derecha, se va la más sencilla de tus copias que la cumpla.",
}
Add("esES", ES9)
Add("esMX", ES9)
Add("ptBR", {
	[H1] = "Procurar leilões",
	[H2] = "Criar leilões",
	[H3] = "Leilões",
	[H4] = "Lances",
	[H5] = "Filtrar",
	[H6] = "Nome",
	[H7] = "Disp.",
	[H8] = "Item",
	[H9] = "Preço de arremate",
	[H10] = "por item",
	[H11] = "Quantidade",
	[H12] = "Depósito",
	[H13] = "Preço total",
	[H14] = "Criar leilão",
	[H15] = "Arrematar",
	[H16] = "Comprar agora",
	[H17] = "Cancelar leilão",
	[H18] = "Sim",
	[H19] = "Não",
	[H20] = "OK",
	[H21] = "Data",
	[H22] = "Detalhes",
	[H23] = "Edição",
	[H24] = "Todos os preços",
	[H25] = "Edições limitadas",
	[H26] = "Mediana",
	[H27] = "Preço...",
	[H28] = "Raridade",
	[H29] = "Desde",
	[H30] = "Estado",
	[H31] = "O que aconteceu",
	[H32] = "Retirar a ordem",
	[H33] = "Retirar esta ordem de compra?",
	[H34] = "Cancelar este leilão?",
	[H35] = "%d à venda",
	[H36] = "(devolvido se vender)",
	[H37] = "Uma estrela: este item primeiro na sua seleção, no jogo e no site. Um clique direito numa linha o coloca nos seus favoritos.",
	[H38] = "Há escambos entre eles",
	[H39] = "Escolha um anúncio (clique direito: a ficha).",
	[H40] = "Escolha à direita o que você põe à venda.",
	[H41] = "Clique: seus anúncios um a um. Clique direito: nos favoritos ou fora deles.",
	[H42] = "As ordens de compra dos outros jogadores para o que você tem: escolha uma à direita, vai a mais simples das suas cópias que a atende.",
})
Add("ruRU", {
	[H1] = "Поиск лотов",
	[H2] = "Выставить лоты",
	[H3] = "Аукционы",
	[H4] = "Ставки",
	[H5] = "Фильтр",
	[H6] = "Название",
	[H7] = "Дост.",
	[H8] = "Предмет",
	[H9] = "Цена выкупа",
	[H10] = "за предмет",
	[H11] = "Количество",
	[H12] = "Залог",
	[H13] = "Общая цена",
	[H14] = "Создать лот",
	[H15] = "Выкупить",
	[H16] = "Купить сейчас",
	[H17] = "Отменить лот",
	[H18] = "Да",
	[H19] = "Нет",
	[H20] = "ОК",
	[H21] = "Дата",
	[H22] = "Подробности",
	[H23] = "Издание",
	[H24] = "Любая цена",
	[H25] = "Ограниченные издания",
	[H26] = "Медиана",
	[H27] = "Цена...",
	[H28] = "Редкость",
	[H29] = "Прошло",
	[H30] = "Состояние",
	[H31] = "Что произошло",
	[H32] = "Отозвать заявку",
	[H33] = "Отозвать эту заявку на покупку?",
	[H34] = "Отменить этот лот?",
	[H35] = "%d в продаже",
	[H36] = "(возвращается при продаже)",
	[H37] = "Звезда: этот предмет первым в вашей подборке, в игре и на сайте. Правый щелчок по строке добавляет его в избранное.",
	[H38] = "Среди них есть бартер",
	[H39] = "Выберите лот (правый щелчок: его карточка).",
	[H40] = "Выберите справа, что выставить.",
	[H41] = "Щелчок: его лоты по одному. Правый щелчок: в избранное или из него.",
	[H42] = "Заявки других игроков на то, что у вас есть: выберите одну справа, уйдёт самая простая из ваших копий, которая ей подходит.",
})
Add("koKR", {
	[H1] = "경매 검색",
	[H2] = "경매 등록",
	[H3] = "경매",
	[H4] = "입찰",
	[H5] = "필터",
	[H6] = "이름",
	[H7] = "수량",
	[H8] = "아이템",
	[H9] = "즉시 구매가",
	[H10] = "개당",
	[H11] = "수량",
	[H12] = "보증금",
	[H13] = "총 가격",
	[H14] = "경매 등록",
	[H15] = "즉시 구매",
	[H16] = "지금 구매",
	[H17] = "경매 취소",
	[H18] = "예",
	[H19] = "아니요",
	[H20] = "확인",
	[H21] = "날짜",
	[H22] = "세부 정보",
	[H23] = "에디션",
	[H24] = "모든 가격",
	[H25] = "한정판",
	[H26] = "중앙값",
	[H27] = "가격...",
	[H28] = "희귀도",
	[H29] = "경과",
	[H30] = "상태",
	[H31] = "있었던 일",
	[H32] = "주문 철회",
	[H33] = "이 구매 주문을 철회할까요?",
	[H34] = "이 경매를 취소할까요?",
	[H35] = "%d개 판매 중",
	[H36] = "(판매되면 반환)",
	[H37] = "별표: 이 물품이 선택 목록 맨 앞에 옵니다(게임과 웹사이트). 줄을 우클릭하면 즐겨찾기에 추가됩니다.",
	[H38] = "그중 물물교환 있음",
	[H39] = "판매 항목을 선택하세요(우클릭: 상세 정보).",
	[H40] = "오른쪽에서 판매할 물품을 선택하세요.",
	[H41] = "클릭: 판매 항목을 하나씩. 우클릭: 즐겨찾기 추가 또는 해제.",
	[H42] = "다른 플레이어가 내 물품에 낸 구매 주문: 오른쪽에서 하나를 고르면, 조건에 맞는 가장 평범한 사본이 나갑니다.",
})
Add("zhCN", {
	[H1] = "浏览拍卖",
	[H2] = "发布拍卖",
	[H3] = "拍卖",
	[H4] = "竞标",
	[H5] = "筛选",
	[H6] = "名称",
	[H7] = "数量",
	[H8] = "物品",
	[H9] = "一口价",
	[H10] = "每件",
	[H11] = "数量",
	[H12] = "保证金",
	[H13] = "总价",
	[H14] = "创建拍卖",
	[H15] = "一口价购买",
	[H16] = "立即购买",
	[H17] = "取消拍卖",
	[H18] = "是",
	[H19] = "否",
	[H20] = "确定",
	[H21] = "日期",
	[H22] = "详情",
	[H23] = "版本",
	[H24] = "所有价格",
	[H25] = "限定版",
	[H26] = "中位数",
	[H27] = "价格...",
	[H28] = "稀有度",
	[H29] = "已过",
	[H30] = "状态",
	[H31] = "发生了什么",
	[H32] = "撤回求购单",
	[H33] = "撤回这个求购单？",
	[H34] = "取消这个拍卖？",
	[H35] = "%d件出售中",
	[H36] = "（售出则退还）",
	[H37] = "星标：此物品排在你的选择最前，游戏内与网站皆然。右键点击一行即可加入收藏。",
	[H38] = "其中有以物易物",
	[H39] = "选择一个上架物品（右键：详情）。",
	[H40] = "在右侧选择你要出售的物品。",
	[H41] = "点击：逐一查看上架。右键：加入或移出收藏。",
	[H42] = "其他玩家对你所拥有之物的求购单：在右侧选择一个，你符合条件的最普通的一份会被交出。",
})
Add("zhTW", {
	[H1] = "瀏覽拍賣",
	[H2] = "發佈拍賣",
	[H3] = "拍賣",
	[H4] = "競標",
	[H5] = "篩選",
	[H6] = "名稱",
	[H7] = "數量",
	[H8] = "物品",
	[H9] = "直購價",
	[H10] = "每件",
	[H11] = "數量",
	[H12] = "保證金",
	[H13] = "總價",
	[H14] = "建立拍賣",
	[H15] = "直接購買",
	[H16] = "立即購買",
	[H17] = "取消拍賣",
	[H18] = "是",
	[H19] = "否",
	[H20] = "確定",
	[H21] = "日期",
	[H22] = "詳情",
	[H23] = "版本",
	[H24] = "所有價格",
	[H25] = "限定版",
	[H26] = "中位數",
	[H27] = "價格...",
	[H28] = "稀有度",
	[H29] = "已過",
	[H30] = "狀態",
	[H31] = "發生了什麼",
	[H32] = "撤回求購單",
	[H33] = "撤回這個求購單？",
	[H34] = "取消這個拍賣？",
	[H35] = "%d件出售中",
	[H36] = "（售出則退還）",
	[H37] = "星標：此物品排在你的選擇最前，遊戲內與網站皆然。右鍵點擊一行即可加入收藏。",
	[H38] = "其中有以物易物",
	[H39] = "選擇一個上架物品（右鍵：詳情）。",
	[H40] = "在右側選擇你要出售的物品。",
	[H41] = "點擊：逐一查看上架。右鍵：加入或移出收藏。",
	[H42] = "其他玩家對你所擁有之物的求購單：在右側選擇一個，你符合條件的最普通的一份會被交出。",
})


-- (1.15.1, his words of November 19, 18 h 33: « Hmmm retirons de la 1.15.1 les diamants, on va le faire pour une prochaine maj »)
-- The words of 1.15.1 without its diamonds (Core.lua: ns.DIAMONDS): the cases of the masters of the rogues in rubies,
-- the tree of the Bounty Hunter, the news of the version (UI/Mandatory.lua), its talents and its scratch card. Each line:
-- English, then French, German, Spanish, Portuguese, Russian, Korean, simplified and traditional Chinese.
do
	local W = {
		{ "The masters of the rogues sell them: %s rubies each.", "Les maîtres des voleurs les vendent : %s rubis l'une.", "Die Schurkenlehrer verkaufen sie: %s Rubine pro Stück.", "Los instructores de pícaros las venden: %s rubíes cada una.", "Os instrutores de ladinos as vendem: %s rubis cada uma.", "Наставники разбойников продают их: %s рубинов за штуку.", "도적 상급자가 판매합니다: 개당 루비 %s개.", "潜行者训练师出售它们：每个 %s 红宝石。", "盜賊訓練師出售它們：每個 %s 紅寶石。" },
		{ "The hunter of the dungeons, the raids and the battlegrounds: the bosses, the elites and the enemy players. Every head has its price.", "Le chasseur des donjons, des raids et des champs de bataille : les boss, les élites et les joueurs ennemis. Chaque tête a son prix.", "Der Jäger der Dungeons, der Schlachtzüge und der Schlachtfelder: Bosse, Elitegegner und feindliche Spieler. Jeder Kopf hat seinen Preis.", "El cazador de las mazmorras, las bandas y los campos de batalla: los jefes, los élites y los jugadores enemigos. Cada cabeza tiene su precio.", "O caçador das masmorras, das raides e dos campos de batalha: os chefes, as elites e os jogadores inimigos. Toda cabeça tem seu preço.", "Охотник подземелий, рейдов и полей боя: боссы, элита и вражеские игроки. У каждой головы своя цена.", "던전, 공격대, 전장의 사냥꾼: 우두머리, 정예, 적 플레이어. 모든 머리엔 값이 있습니다.", "地下城、团队副本和战场的猎手：首领、精英和敌对玩家。每颗首级都有它的价码。", "地城、團隊副本和戰場的獵手：首領、精英和敵對玩家。每顆首級都有它的價碼。" },
		{ "Talents redone: three trees used at the same time, your points free again; the Gambler's Scratch Card is a ticket to scratch with the mouse.", "Talents refaits : trois arbres utilisés en même temps, tes points de nouveau libres ; la Carte à gratter du Flambeur est un ticket à gratter à la souris.", "Talente neu: drei Bäume gleichzeitig, deine Punkte wieder frei; das Rubbellos des Glücksspielers ist ein Los zum Freirubbeln mit der Maus.", "Talentos rehechos: tres árboles a la vez, tus puntos libres de nuevo; el Rasca y gana del Apostador es un boleto para rascar con el ratón.", "Talentos refeitos: três árvores ao mesmo tempo, seus pontos livres de novo; a Raspadinha do Apostador é um bilhete para raspar com o mouse.", "Таланты переработаны: три ветки сразу, очки снова свободны; лотерейный билет Азартного игрока теперь стирают мышью.", "특성 개편: 동시에 쓰는 세 트리, 포인트 초기화. 도박사의 긁는 복권은 마우스로 긁는 복권입니다.", "天赋重做：三棵天赋树同时生效，天赋点全部返还；赌徒的刮刮卡是一张用鼠标刮开的彩票。", "天賦重做：三棵天賦樹同時生效，天賦點全部返還；賭徒的刮刮卡是一張用滑鼠刮開的彩券。" },
		{ "Paladin Collection: event over, key 5" .. GEM.s .. "; its cases for 200" .. GEM.s .. " at the masters of the rogues.", "Collection Paladin : événement fini, clé à 5" .. GEM.s .. " ; les maîtres des voleurs vendent ses caisses 200" .. GEM.s .. ".", "Paladin-Kollektion: Ereignis vorbei, Schlüssel 5" .. GEM.s .. "; Kisten für 200" .. GEM.s .. " bei den Schurkenlehrern.", "Colección Paladín: evento terminado, llave a 5" .. GEM.s .. "; cajas a 200" .. GEM.s .. " con los instructores de pícaros.", "Coleção Paladino: evento encerrado, chave a 5" .. GEM.s .. "; caixas a 200" .. GEM.s .. " com os instrutores de ladinos.", "Коллекция паладина: событие завершено, ключ 5" .. GEM.s .. "; ящики по 200" .. GEM.s .. " у наставников разбойников.", "성기사 컬렉션: 이벤트 종료, 열쇠 5" .. GEM.s .. ". 도적 상급자가 상자를 200" .. GEM.s .. "에 판매합니다.", "圣骑士收藏：活动已结束，钥匙 5" .. GEM.s .. "；潜行者训练师以 200" .. GEM.s .. " 出售箱子。", "聖騎士收藏：活動已結束，鑰匙 5" .. GEM.s .. "；盜賊訓練師以 200" .. GEM.s .. " 出售箱子。" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end


-- (1.15.1, his words of November 19, 17 h 10: « Ha mais c'est nul, moi je veux vraiment UNE vrai carte a gratter ! ») The
-- words of the true scratch card (UI/Scratch.lua): its nine boxes, its prizes, its buttons, what it says once scratched.
-- Each line: English, then French, German, Spanish, Portuguese, Russian, Korean, simplified and traditional Chinese.
do
	local W = {
		{ "Scratch the nine boxes with the mouse.", "Gratte les neuf cases à la souris.", "Rubble die neun Felder mit der Maus frei.", "Rasca las nueve casillas con el ratón.", "Raspe as nove casas com o mouse.", "Сотрите мышью защитный слой с девяти клеток.", "마우스로 아홉 칸을 긁으세요.", "用鼠标刮开九个格子。", "用滑鼠刮開九個格子。" },
		{ "Three identical symbols win:", "Trois symboles identiques gagnent :", "Drei gleiche Symbole gewinnen:", "Tres símbolos iguales ganan:", "Três símbolos iguais ganham:", "Три одинаковых символа выигрывают:", "같은 기호 세 개면 당첨:", "三个相同符号即可赢得：", "三個相同符號即可贏得：" },
		{ "Scratch all", "Tout gratter", "Alles freirubbeln", "Rascar todo", "Raspar tudo", "Стереть всё", "모두 긁기", "全部刮开", "全部刮開" },
		{ "Collect", "Récupérer", "Einsammeln", "Cobrar", "Receber", "Забрать", "받기", "领取", "領取" },
		{ "Choose my booster", "Choisir mon booster", "Meinen Booster wählen", "Elegir mi sobre", "Escolher meu pacote", "Выбрать бустер", "부스터 고르기", "选择我的补充包", "選擇我的補充包" },
		{ "You win %s!", "Gagné : %s !", "Gewonnen: %s!", "¡Ganas %s!", "Você ganhou %s!", "Выигрыш: %s!", "당첨: %s!", "赢得 %s！", "贏得 %s！" },
		{ "You win a booster of a zone to choose!", "Gagné : un booster de zone à choisir !", "Gewonnen: ein Zonen-Booster zur Wahl!", "¡Ganas un sobre de zona a elegir!", "Você ganhou um pacote de zona à escolha!", "Выигрыш: бустер зоны на выбор!", "당첨: 선택 지역 부스터!", "赢得一个自选地区补充包！", "贏得一個自選地區補充包！" },
		{ "Jackpot!", "Jackpot !", "Jackpot!", "¡Premio gordo!", "Sorte grande!", "Джекпот!", "잭팟!", "头奖！", "頭獎！" },
		{ "Scratch cards waiting: %d (/curator scratch).", "Cartes à gratter en attente : %d (/curator grattage).", "Wartende Rubbellose: %d (/curator rubbellos).", "Rasca y gana pendientes: %d (/curator rasca).", "Raspadinhas pendentes: %d (/curator raspadinha).", "Лотерейных билетов ждёт: %d (/curator scratch).", "남은 긁는 복권: %d개 (/curator scratch).", "待刮的刮刮卡：%d 张（/curator scratch）。", "待刮的刮刮卡：%d 張（/curator scratch）。" },
		{ "No scratch card waiting.", "Aucune carte à gratter en attente.", "Kein Rubbellos wartet.", "No hay ningún rasca y gana pendiente.", "Nenhuma raspadinha pendente.", "Лотерейных билетов нет.", "남은 긁는 복권이 없습니다.", "没有待刮的刮刮卡。", "沒有待刮的刮刮卡。" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end


-- (1.15.1, his words of November 19, 19 h 09: « Mets plus cher les display stp et fait en sorte que les gens puisse
-- vendre/acheter des display a la bourse et n'oublie pas d'ajouter le display du voile d'hiver! », then « une cargaison de
-- 16 caisses ou palette de 16 caisses ? Faut faire la modélisation 3D et la prévisualisation et aussi l'animation quand on
-- débale ») The words of the pallet of the Winter Veil (Pallets.lua, UI/Pallet.lua): at the reseller, in the inventory, at
-- the Bourse, its ceremony, the news of the version. Each line: English, then French, German, Spanish, Portuguese, Russian,
-- Korean, simplified and traditional Chinese.
do
	local W = {
		{ "Winter Veil Pallet", "Palette du Voile d'hiver", "Winterhauch-Palette", "Palé del Festival de Invierno", "Palete do Véu de Inverno", "Поддон Зимнего Покрова", "겨울맞이 축제 팔레트", "冬幕节货盘", "冬幕節貨盤" },
		{ "Pallet", "Palette", "Palette", "Palé", "Palete", "Поддон", "팔레트", "货盘", "貨盤" },
		{ "Pallets", "Palettes", "Paletten", "Palés", "Paletes", "Поддоны", "팔레트", "货盘", "貨盤" },
		{ "Unpack the pallet", "Déballer la palette", "Palette auspacken", "Desembalar el palé", "Desembalar a palete", "Распаковать поддон", "팔레트 풀기", "拆开货盘", "拆開貨盤" },
		{ "Its 16 cases go among your cases to open.", "Ses 16 caisses rejoignent tes caisses à ouvrir.", "Ihre 16 Kisten kommen zu deinen ungeöffneten Kisten.", "Sus 16 cajas van con tus cajas por abrir.", "Suas 16 caixas vão para as suas caixas para abrir.", "Его 16 ящиков попадут к вашим ящикам к открытию.", "상자 16개가 열 상자에 추가됩니다.", "其中 16 个箱子会加入你的待开箱子。", "其中 16 個箱子會加入你的待開箱子。" },
		{ "16 cases of the Winter Veil, tied with its ribbon", "16 caisses du Voile d'hiver, nouées de son ruban", "16 Winterhauch-Kisten, mit seinem Band verschnürt", "16 cajas del Festival de Invierno, atadas con su cinta", "16 caixas do Véu de Inverno, amarradas com sua fita", "16 ящиков Зимнего Покрова, перевязанных его лентой", "리본으로 묶은 겨울맞이 축제 상자 16개", "16 个冬幕节箱子，系着节日丝带", "16 個冬幕節箱子，繫著節日緞帶" },
		{ "Cases to open", "Caisses à ouvrir", "Ungeöffnete Kisten", "Cajas por abrir", "Caixas para abrir", "Ящики к открытию", "열 상자", "待开箱子", "待開箱子" },
		{ "1 pallet to unpack", "1 palette à déballer", "1 Palette zum Auspacken", "1 palé por desembalar", "1 palete para desembalar", "1 поддон к распаковке", "풀 팔레트 1개", "1 个待拆货盘", "1 個待拆貨盤" },
		{ "%d pallets to unpack", "%d palettes à déballer", "%d Paletten zum Auspacken", "%d palés por desembalar", "%d paletes para desembalar", "Поддонов к распаковке: %d", "풀 팔레트 %d개", "%d 个待拆货盘", "%d 個待拆貨盤" },
		{ "Its 16 cases are among your cases, to open with their keys.", "Ses 16 caisses sont parmi tes caisses, à ouvrir avec leurs clés.", "Ihre 16 Kisten liegen bei deinen Kisten, mit ihren Schlüsseln zu öffnen.", "Sus 16 cajas están con tus cajas, para abrir con sus llaves.", "Suas 16 caixas estão com as suas caixas, para abrir com as chaves.", "Его 16 ящиков среди ваших ящиков: открывайте их ключами.", "상자 16개가 보관함에 들어갔습니다. 열쇠로 여세요.", "其中 16 个箱子已放入你的箱子中，用钥匙打开。", "其中 16 個箱子已放入你的箱子中，用鑰匙打開。" },
		{ "Ctrl-click: look at it closely", "Ctrl-clic : la voir de près", "Strg-Klick: genau ansehen", "Ctrl-clic: verlo de cerca", "Ctrl-clique: ver de perto", "Ctrl-щелчок: рассмотреть поближе", "Ctrl-클릭: 자세히 보기", "Ctrl-点击：近距离查看", "Ctrl-點擊：近距離查看" },
		{ "No pallet of this edition.", "Aucune palette de cette édition.", "Keine Palette dieser Ausgabe.", "No hay palé de esta edición.", "Não há palete desta edição.", "Для этого издания нет поддона.", "이 에디션에는 팔레트가 없습니다.", "此版本没有货盘。", "此版本沒有貨盤。" },
		{ "16 cases of the Winter Veil on a pallet, tied with its ribbon. Unpack it in the inventory: its cases go among your cases to open.", "16 caisses du Voile d'hiver sur une palette, nouées de son ruban. Déballe-la dans l'inventaire : ses caisses rejoignent tes caisses à ouvrir.", "16 Winterhauch-Kisten auf einer Palette, mit seinem Band verschnürt. Pack sie im Inventar aus: Ihre Kisten kommen zu deinen ungeöffneten Kisten.", "16 cajas del Festival de Invierno sobre un palé, atadas con su cinta. Desembálalo en el inventario: sus cajas van con tus cajas por abrir.", "16 caixas do Véu de Inverno numa palete, amarradas com sua fita. Desembale-a no inventário: as caixas vão para as suas caixas para abrir.", "16 ящиков Зимнего Покрова на поддоне, перевязанных его лентой. Распакуйте его в инвентаре: ящики попадут к вашим ящикам к открытию.", "리본으로 묶은 겨울맞이 축제 상자 16개가 실린 팔레트입니다. 보관함에서 풀면 상자가 열 상자에 추가됩니다.", "一个货盘上装着 16 个冬幕节箱子，系着节日丝带。在库存中拆开：箱子会加入你的待开箱子。", "一個貨盤上裝著 16 個冬幕節箱子，繫著節日緞帶。在庫存中拆開：箱子會加入你的待開箱子。" },
		{ "Pallets to unpack: %d  ·  Cases to open: %d", "Palettes à déballer : %d  ·  Caisses à ouvrir : %d", "Paletten zum Auspacken: %d  ·  Ungeöffnete Kisten: %d", "Palés por desembalar: %d  ·  Cajas por abrir: %d", "Paletes para desembalar: %d  ·  Caixas para abrir: %d", "Поддонов к распаковке: %d  ·  Ящиков к открытию: %d", "풀 팔레트: %d  ·  열 상자: %d", "待拆货盘：%d  ·  待开箱子：%d", "待拆貨盤：%d  ·  待開箱子：%d" },
		{ "From the reseller: a %s, for %s. Unpack it in the inventory.", "Du revendeur : une %s, pour %s. Déballe-la dans l'inventaire.", "Vom Wiederverkäufer: eine %s, für %s. Pack sie im Inventar aus.", "Del revendedor: un %s, por %s. Desembálalo en el inventario.", "Do revendedor: uma %s, por %s. Desembale-a no inventário.", "От перекупщика: %s за %s. Распакуйте его в инвентаре.", "재판매상에게서: %s, %s. 보관함에서 푸세요.", "来自转卖商：%s，花费 %s。请在库存中拆开。", "來自轉賣商：%s，花費 %s。請在庫存中拆開。" },
		{ "Buy the %s for %s?", "Acheter la %s pour %s ?", "%s für %s kaufen?", "¿Comprar el %s por %s?", "Comprar a %s por %s?", "Купить «%s» за %s?", "%s을(를) %s에 구매할까요?", "购买%s，花费 %s？", "購買%s，花費 %s？" },
		{ "16 cases of its edition on a pallet, to unpack", "16 caisses de son édition sur une palette, à déballer", "16 Kisten ihrer Ausgabe auf einer Palette, zum Auspacken", "16 cajas de su edición sobre un palé, por desembalar", "16 caixas da sua edição numa palete, para desembalar", "16 ящиков его издания на поддоне, к распаковке", "같은 에디션 상자 16개가 실린 팔레트", "货盘上装着同版本的 16 个箱子，待拆开", "貨盤上裝著同版本的 16 個箱子，待拆開" },
		{ "Unpacked: its 16 cases go among your cases to open, with a key of their edition each.", "Déballée : ses 16 caisses rejoignent tes caisses à ouvrir, chacune avec une clé de son édition.", "Ausgepackt: Ihre 16 Kisten kommen zu deinen ungeöffneten Kisten, jede mit einem Schlüssel ihrer Ausgabe zu öffnen.", "Desembalado: sus 16 cajas van con tus cajas por abrir, cada una con una llave de su edición.", "Desembalada: as 16 caixas vão para as suas caixas para abrir, cada uma com uma chave da sua edição.", "После распаковки 16 ящиков попадут к вашим ящикам к открытию, каждый открывается ключом своего издания.", "풀면 상자 16개가 열 상자에 추가되며, 각 상자는 해당 에디션 열쇠로 엽니다.", "拆开后：16 个箱子加入你的待开箱子，每个都需用同版本的钥匙打开。", "拆開後：16 個箱子加入你的待開箱子，每個都需用同版本的鑰匙打開。" },
		{ "A pallet of the reseller", "Une palette du revendeur", "Eine Palette vom Wiederverkäufer", "Un palé del revendedor", "Uma palete do revendedor", "Поддон перекупщика", "재판매상의 팔레트", "转卖商的货盘", "轉賣商的貨盤" },
		{ "Winter Veil, a Limited Edition: its cases drop until January 2 and open from December 1, when its pallet of 16 cases comes to the reseller; displays twice as dear.", "Voile d'hiver, Limited Edition : ses caisses tombent jusqu'au 2 janvier et s'ouvrent dès le 1er décembre, jour où sa palette de 16 caisses arrive chez le revendeur ; les displays deux fois plus chers.", "Winterhauch, Limited Edition: Seine Kisten fallen bis zum 2. Januar und öffnen sich ab dem 1. Dezember, dann kommt seine Palette mit 16 Kisten zum Wiederverkäufer; Displays doppelt so teuer.", "Festival de Invierno, Limited Edition: sus cajas caen hasta el 2 de enero y se abren desde el 1 de diciembre, cuando su palé de 16 cajas llega al revendedor; las cajas de sobres cuestan el doble.", "Véu de Inverno, Limited Edition: suas caixas caem até 2 de janeiro e abrem a partir de 1º de dezembro, quando sua palete de 16 caixas chega ao revendedor; as caixas de pacotes custam o dobro.", "Зимний Покров, Limited Edition: ящики выпадают до 2 января и открываются с 1 декабря, тогда же у перекупщика появляется его поддон из 16 ящиков; коробки вдвое дороже.", "겨울맞이 축제, Limited Edition: 상자는 1월 2일까지 나오며 12월 1일부터 열립니다. 이날부터 재판매상이 상자 16개 팔레트를 팝니다. 디스플레이 가격 2배.", "冬幕节，Limited Edition：箱子掉落至1月2日，12月1日起可开启，届时转卖商出售装有16个箱子的货盘；补充包盒价格翻倍。", "冬幕節，Limited Edition：箱子掉落至1月2日，12月1日起可開啟，屆時轉賣商出售裝有16個箱子的貨盤；補充包盒價格加倍。" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end


-- (1.15.1, his words of November 19, 20 h 57: « Il faut aussi faire que: 45 donjon par semaines, 5 raid par semaine »)
-- The words of the limits of the week of the bar of the dungeons and the raids (Rewards.lua: R:WeekLeft), each kind of
-- place its own: the bar, its tooltip, the album of a dungeon, the page of the boosters, the statistics, the toast. Each
-- line: English, then French, German, Spanish, Portuguese, Russian, Korean, simplified and traditional Chinese.
do
	local W = {
		{ "limit of the week reached", "limite de la semaine atteinte", "Wochenlimit erreicht", "límite de la semana alcanzado", "limite da semana atingido", "недельный лимит достигнут", "이번 주 한도 도달", "已达本周上限", "已達本週上限" },
		{ "This week: %d / %d boosters from the dungeons", "Cette semaine : %d / %d boosters des donjons", "Diese Woche: %d / %d Booster aus Dungeons", "Esta semana: %d / %d sobres de mazmorras", "Nesta semana: %d / %d pacotes de masmorras", "На этой неделе: %d / %d бустеров из подземелий", "이번 주 던전 부스터: %d / %d", "本周地下城补充包：%d / %d", "本週地城補充包：%d / %d" },
		{ "This week: %d / %d boosters from the raids", "Cette semaine : %d / %d boosters des raids", "Diese Woche: %d / %d Booster aus Schlachtzügen", "Esta semana: %d / %d sobres de bandas", "Nesta semana: %d / %d pacotes de raides", "На этой неделе: %d / %d бустеров из рейдов", "이번 주 공격대 부스터: %d / %d", "本周团队副本补充包：%d / %d", "本週團隊副本補充包：%d / %d" },
		{ "This week: %d / %d", "Cette semaine : %d / %d", "Diese Woche: %d / %d", "Esta semana: %d / %d", "Nesta semana: %d / %d", "На этой неделе: %d / %d", "이번 주: %d / %d", "本周：%d / %d", "本週：%d / %d" },
		{ "Each time it is full: a booster of the album chosen for the place (its own by default), %d a week at most in the dungeons, %d in the raids.", "À chaque fois qu'elle est pleine : un booster de l'album choisi pour le lieu (le sien par défaut), %d par semaine au plus dans les donjons, %d dans les raids.", "Jedes Mal, wenn sie voll ist: ein Booster des für den Ort gewählten Albums (standardmäßig sein eigenes), höchstens %d pro Woche in Dungeons, %d in Schlachtzügen.", "Cada vez que se llena: un sobre del álbum elegido para el lugar (el suyo por defecto), como máximo %d por semana en las mazmorras y %d en las bandas.", "Cada vez que ela enche: um pacote do álbum escolhido para o lugar (o dele por padrão), no máximo %d por semana nas masmorras e %d nas raides.", "Каждый раз, когда она заполнена: бустер альбома, выбранного для этого места (по умолчанию его собственного), не больше %d в неделю в подземельях и %d в рейдах.", "가득 찰 때마다: 이 장소에 선택한 앨범(기본은 그곳의 앨범)의 부스터 1개, 던전에서 주당 최대 %d개, 공격대에서 %d개.", "每次填满：获得为该地选择的收藏册（默认为其自身）补充包一个，地下城每周最多%d个，团队副本最多%d个。", "每次填滿：獲得為該地選擇的收藏冊（預設為其自身）補充包一個，地城每週最多%d個，團隊副本最多%d個。" },
		{ "In the dungeons and the raids, a bar of their own: %d boosters a week at most in the dungeons, %d in the raids, their album yours to choose.", "Dans les donjons et les raids, une barre à part : %d boosters par semaine au plus dans les donjons, %d dans les raids, leur album à ton choix.", "In Dungeons und Schlachtzügen eine eigene Leiste: höchstens %d Booster pro Woche in Dungeons, %d in Schlachtzügen, ihr Album nach deiner Wahl.", "En las mazmorras y las bandas, una barra propia: como máximo %d sobres por semana en las mazmorras y %d en las bandas, y tú eliges su álbum.", "Nas masmorras e raides, uma barra própria: no máximo %d pacotes por semana nas masmorras e %d nas raides, com o álbum à sua escolha.", "В подземельях и рейдах своя шкала: не больше %d бустеров в неделю в подземельях и %d в рейдах, альбом на ваш выбор.", "던전과 공격대에는 별도의 바: 던전에서 주당 최대 부스터 %d개, 공격대에서 %d개, 앨범은 직접 선택합니다.", "地下城和团队副本有自己的进度条：地下城每周最多 %d 个补充包，团队副本最多 %d 个，收藏册由你选择。", "地城和團隊副本有專屬的進度條：地城每週最多 %d 個補充包，團隊副本最多 %d 個，收藏冊由你選擇。" },
		{ "Weekly limit reached", "Limite de la semaine atteinte", "Wochenlimit erreicht", "Límite semanal alcanzado", "Limite semanal atingido", "Недельный лимит достигнут", "주간 한도 도달", "已达每周上限", "已達每週上限" },
		{ "Their boosters come back after the weekly reset.", "Leurs boosters reviennent après la remise à zéro hebdomadaire.", "Ihre Booster gibt es nach dem wöchentlichen Zurücksetzen wieder.", "Sus sobres vuelven tras el reinicio semanal.", "Os pacotes voltam após a renovação semanal.", "Их бустеры вернутся после еженедельного сброса.", "주간 초기화 후 다시 부스터를 얻을 수 있습니다.", "每周重置后可再次获得补充包。", "每週重置後可再次獲得補充包。" },
		{ "Its boosters a week in the dungeons, at most", "Ses boosters par semaine dans les donjons, au plus", "Ihre Booster pro Woche in Dungeons, höchstens", "Sus sobres por semana en las mazmorras, como máximo", "Seus pacotes por semana nas masmorras, no máximo", "Ее бустеров в неделю в подземельях, не больше", "던전 주간 최대 부스터", "地下城每周补充包上限", "地城每週補充包上限" },
		{ "Its boosters a week in the raids, at most", "Ses boosters par semaine dans les raids, au plus", "Ihre Booster pro Woche in Schlachtzügen, höchstens", "Sus sobres por semana en las bandas, como máximo", "Seus pacotes por semana nas raides, no máximo", "Ее бустеров в неделю в рейдах, не больше", "공격대 주간 최대 부스터", "团队副本每周补充包上限", "團隊副本每週補充包上限" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end


-- (1.15.1, his words of November 19, 21 h 53: « Je veux aussi que les joueurs me voit en Admin, idem dans le chat quand
-- j'écris. genre [Admin Curator] ») The tag of the author of Curator (Channel.lua): in the chat before his name, in the
-- tooltip of his character, beside his name on his collection. Each line: English, then French, German, Spanish,
-- Portuguese, Russian, Korean, simplified and traditional Chinese.
do
	local W = {
		{ "Curator Admin", "Admin Curator", "Curator-Admin", "Admin de Curator", "Admin do Curator", "Админ Curator", "Curator 관리자", "Curator 管理员", "Curator 管理員" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end


-- (1.15.1, his words of November 19, 15 h 20: « Il faudra rework tout les talents », then 15 h 41: « Ca me va! ») The words of
-- the three trees used at the same time (Talents.lua, UI/Talents.lua): the Explorator, the Bounty Hunter and the Gambler,
-- their new talents, the games of the Gambler (the counter of the reseller, All In, the wager of the expert, the second
-- bet of the innkeeper), the summit of the Explorator (Achievements.lua: tRush). Each line: English, then French, German,
-- Spanish, Portuguese, Russian, Korean, simplified and traditional Chinese.
do
	local W = {
		{ "Explorator", "Explorateur", "Entdecker", "Explorador", "Explorador", "Исследователь", "탐험가", "探险家", "探險家" },
		{ "Explorator#f", "Exploratrice", "Entdeckerin", "Exploradora", "Exploradora", "Исследовательница", "탐험가", "探险家", "探險家" },
		{ "The surveyor of the Explorers' League: the places, the gathering and the professions fill your booster bar of the world faster.", "L'arpenteur de la Ligue des explorateurs : les lieux, les récoltes et les métiers remplissent plus vite ta barre de booster du monde.", "Der Landvermesser der Forscherliga: Orte, Sammeln und Berufe füllen deine Boosterleiste der Welt schneller.", "El agrimensor de la Liga de Expedicionarios: los lugares, la recolección y las profesiones llenan más rápido tu barra de sobres del mundo.", "O agrimensor da Liga dos Exploradores: os lugares, a coleta e as profissões enchem mais rápido sua barra de pacotes do mundo.", "Землемер Лиги исследователей: места, сбор ресурсов и профессии быстрее заполняют шкалу бустера мира.", "탐험가 연맹의 측량사: 장소, 채집, 전문 기술이 월드 바를 더 빨리 채웁니다.", "探险者协会的勘测员：地点、采集和专业技能让你的世界进度条填充得更快。", "探險者協會的勘測員：地點、採集和專業技能讓你的世界進度條填充得更快。" },
		{ "The hunter of the dungeons, the raids and the battlegrounds: the bosses, the elites, the enemy players and the diamonds. Every head has its price.", "Le chasseur des donjons, des raids et des champs de bataille : les boss, les élites, les joueurs ennemis et les diamants. Chaque tête a son prix.", "Der Jäger der Dungeons, der Schlachtzüge und der Schlachtfelder: Bosse, Elitegegner, feindliche Spieler und Diamanten. Jeder Kopf hat seinen Preis.", "El cazador de las mazmorras, las bandas y los campos de batalla: los jefes, los élites, los jugadores enemigos y los diamantes. Cada cabeza tiene su precio.", "O caçador das masmorras, das raides e dos campos de batalha: os chefes, as elites, os jogadores inimigos e os diamantes. Toda cabeça tem seu preço.", "Охотник подземелий, рейдов и полей боя: боссы, элита, вражеские игроки и алмазы. У каждой головы своя цена.", "던전, 공격대, 전장의 사냥꾼: 우두머리, 정예, 적 플레이어, 다이아몬드. 모든 머리엔 값이 있습니다.", "地下城、团队副本和战场的猎手：首领、精英、敌对玩家和钻石。每颗首级都有它的价码。", "地城、團隊副本和戰場的獵手：首領、精英、敵對玩家和鑽石。每顆首級都有它的價碼。" },
		{ "The player of the Darkmoon Faire: a bet everywhere, on the boosters, the innkeepers, the cases, the reseller and the expert. The house always keeps a little.", "Le joueur de la foire de Sombrelune : un pari partout, sur les boosters, les taverniers, les caisses, le revendeur et l'expert. La maison garde toujours un peu.", "Der Spieler des Dunkelmond-Jahrmarkts: überall eine Wette, auf Booster, Gastwirte, Kisten, Wiederverkäufer und Experten. Die Bank behält immer ein wenig.", "El jugador de la Feria de la Luna Negra: una apuesta en todas partes, en los sobres, los posaderos, las cajas, el revendedor y el experto. La casa siempre se queda un poco.", "O jogador da Feira de Negraluna: uma aposta em tudo, nos pacotes, nos estalajadeiros, nas caixas, no revendedor e no especialista. A casa sempre fica com um pouco.", "Игрок ярмарки Новолуния: ставки повсюду, на бустеры, хозяев таверн, ящики, перекупщика и эксперта. Заведение всегда оставляет себе немного.", "다크문 축제의 도박사: 부스터, 여관 주인, 상자, 재판매상, 감정사, 어디서나 내기를 겁니다. 하우스는 늘 조금 챙깁니다.", "暗月马戏团的赌徒：处处下注，补充包、旅店老板、箱子、转卖商和鉴定师。庄家总会抽一点。", "暗月馬戲團的賭徒：處處下注，補充包、旅店老闆、箱子、轉賣商和鑑定師。莊家總會抽一點。" },
		{ "Apprentice", "Apprenti", "Lehrling", "Aprendiz", "Aprendiz", "Подмастерье", "견습생", "学徒", "學徒" },
		{ "Each profession point you gain (the professions, cooking, first aid, fishing) gives %s points to your booster bar of the world.", "Chaque point de métier gagné (les métiers, la cuisine, le secourisme, la pêche) donne %s points à ta barre de booster du monde.", "Jeder Berufspunkt, den du gewinnst (Berufe, Kochkunst, Erste Hilfe, Angeln), gibt deiner Boosterleiste der Welt %s Punkte.", "Cada punto de profesión que ganes (las profesiones, la cocina, los primeros auxilios, la pesca) da %s puntos a tu barra de sobres del mundo.", "Cada ponto de profissão que você ganha (as profissões, culinária, primeiros socorros, pesca) dá %s pontos à sua barra de pacotes do mundo.", "Каждое полученное очко профессии (профессии, кулинария, первая помощь, рыбная ловля): +%s к шкале бустера мира.", "직업 숙련도를 1 얻을 때마다(전문 기술, 요리, 응급치료, 낚시) 월드 바에 %s점을 줍니다.", "每获得 1 点专业技能（专业、烹饪、急救、钓鱼），为你的世界进度条提供 %s 点。", "每獲得 1 點專業技能（專業、烹飪、急救、釣魚），為你的世界進度條提供 %s 點。" },
		{ "Craftsman", "Artisan", "Handwerker", "Artesano", "Artesão", "Ремесленник", "장인", "工匠", "工匠" },
		{ "Each item you make gives %s points to your booster bar of the world (50 items a day at most).", "Chaque objet que tu fabriques donne %s points à ta barre de booster du monde (50 objets par jour au plus).", "Jeder Gegenstand, den du herstellst, gibt deiner Boosterleiste der Welt %s Punkte (höchstens 50 Gegenstände am Tag).", "Cada objeto que fabriques da %s puntos a tu barra de sobres del mundo (50 objetos al día como mucho).", "Cada item que você fabrica dá %s pontos à sua barra de pacotes do mundo (50 itens por dia no máximo).", "Каждый созданный вами предмет: +%s к шкале бустера мира (не больше 50 предметов в день).", "아이템을 만들 때마다 월드 바에 %s점을 줍니다(하루 최대 50개).", "你每制造一件物品，为你的世界进度条提供 %s 点（每天最多 50 件）。", "你每製造一件物品，為你的世界進度條提供 %s 點（每天最多 50 件）。" },
		{ "Bountiful Harvest", "Récolte abondante", "Reiche Ernte", "Cosecha abundante", "Colheita Farta", "Богатый урожай", "풍성한 수확", "丰收", "豐收" },
		{ "Something gathered has a %s chance to count twice: its points, Finds and Rich Veins.", "Une récolte a %s de chances de compter double : ses points, Trouvailles et Filons riches.", "Etwas Gesammeltes zählt mit einer Chance von %s doppelt: seine Punkte, Fundstücke und Reiche Adern.", "Cada recolección tiene un %s de probabilidad de contar doble: sus puntos, Hallazgos y Vetas ricas.", "Algo coletado tem %s de chance de contar em dobro: seus pontos, Achados e Veios Ricos.", "Собранный ресурс с шансом %s засчитывается дважды: его очки, «Находки» и «Богатые жилы».", "채집 시 %s 확률로 두 번 계산됩니다: 그 점수, 뜻밖의 발견, 풍부한 광맥.", "每次采集有%s的几率计算两次：其点数、意外收获和富矿脉。", "每次採集有%s的機率計算兩次：其點數、拾遺和富礦脈。" },
		{ "Master Craftsman", "Maître artisan", "Handwerksmeister", "Maestro artesano", "Mestre Artesão", "Мастер-ремесленник", "명장", "工匠大师", "工匠大師" },
		{ "Each step of a profession you reach (75, 150, 225, 300) fills your booster bar of the world with %s points.", "Chaque palier de métier atteint (75, 150, 225, 300) remplit ta barre de booster du monde de %s points.", "Jede Berufsstufe, die du erreichst (75, 150, 225, 300), füllt deine Boosterleiste der Welt um %s Punkte.", "Cada nivel de profesión que alcances (75, 150, 225, 300) llena tu barra de sobres del mundo con %s puntos.", "Cada etapa de profissão que você alcança (75, 150, 225, 300) enche sua barra de pacotes do mundo com %s pontos.", "Каждая достигнутая ступень профессии (75, 150, 225, 300): +%s к шкале бустера мира.", "전문 기술 단계(75, 150, 225, 300)에 도달할 때마다 월드 바를 %s점 채웁니다.", "每达到一个专业阶段（75、150、225、300），你的世界进度条填充 %s 点。", "每達到一個專業階段（75、150、225、300），你的世界進度條填充 %s 點。" },
		{ "Active, once a day: for 30 minutes, what you gather, the items you make and your profession points fill your bar three times as much. The first time a Gold Rush gives you a booster: an achievement and a title of prestige.", "Actif, une fois par jour : pendant 30 minutes, tes récoltes, les objets que tu fabriques et tes points de métier remplissent ta barre trois fois plus. La première fois qu'une Ruée vers l'or te donne un booster : un haut fait et un titre de prestige.", "Aktiv, einmal pro Tag: 30 Minuten lang füllen das Gesammelte, deine hergestellten Gegenstände und deine Berufspunkte deine Leiste dreimal so stark. Wenn dir ein Goldrausch zum ersten Mal einen Booster bringt: ein Erfolg und ein Prestigetitel.", "Activo, una vez al día: durante 30 minutos, lo que recolectas, los objetos que fabricas y tus puntos de profesión llenan tu barra el triple. La primera vez que una Fiebre del oro te da un sobre: un logro y un título de prestigio.", "Ativo, uma vez por dia: por 30 minutos, o que você coleta, os itens que fabrica e seus pontos de profissão enchem sua barra três vezes mais. Na primeira vez que uma Corrida do Ouro lhe der um pacote: uma conquista e um título de prestígio.", "Использование, раз в день: 30 минут собранные ресурсы, созданные предметы и очки профессий заполняют шкалу втрое сильнее. Когда «Золотая лихорадка» впервые принесёт вам бустер: достижение и престижное звание.", "사용 효과, 하루 1회: 30분 동안 채집, 제작한 아이템, 전문 기술 숙련도가 바를 3배로 채웁니다. 골드 러시로 처음 부스터를 받으면: 업적과 영예 칭호.", "主动，每天一次：30分钟内，你的采集、制造的物品和专业技能点数为进度条提供三倍填充。首次在淘金热期间获得补充包：获得一个成就和一个尊荣头衔。", "主動，每天一次：30分鐘內，你的採集、製造的物品和專業技能點數為進度條提供三倍填充。首次在淘金熱期間獲得補充包：獲得一個成就和一個尊榮頭銜。" },
		{ "Gold Rush runs: %s left.", "Ruée vers l'or en cours : encore %s.", "Goldrausch läuft: noch %s.", "Fiebre del oro en curso: quedan %s.", "Corrida do Ouro em andamento: faltam %s.", "«Золотая лихорадка» идёт: осталось %s.", "골드 러시 진행 중: %s 남음.", "淘金热进行中：剩余%s。", "淘金熱進行中：剩餘%s。" },
		{ "Gold Rush: for %s, what you gather, the items you make and your profession points fill your bar three times as much.", "Ruée vers l'or : pendant %s, tes récoltes, les objets que tu fabriques et tes points de métier remplissent ta barre trois fois plus.", "Goldrausch: %s lang füllen das Gesammelte, deine hergestellten Gegenstände und deine Berufspunkte deine Leiste dreimal so stark.", "Fiebre del oro: durante %s, lo que recolectas, los objetos que fabricas y tus puntos de profesión llenan tu barra el triple.", "Corrida do Ouro: por %s, o que você coleta, os itens que fabrica e seus pontos de profissão enchem sua barra três vezes mais.", "«Золотая лихорадка»: %s собранные ресурсы, созданные предметы и очки профессий заполняют шкалу втрое сильнее.", "골드 러시: %s 동안 채집, 제작한 아이템, 전문 기술 숙련도가 바를 3배로 채웁니다.", "淘金热：%s内，你的采集、制造的物品和专业技能点数为进度条提供三倍填充。", "淘金熱：%s內，你的採集、製造的物品和專業技能點數為進度條提供三倍填充。" },
		{ "Hot Blood", "Sang chaud", "Heißblut", "Sangre caliente", "Sangue Quente", "Горячая кровь", "뜨거운 피", "热血", "熱血" },
		{ "Each honorable kill fills your booster bar of the world with %s points (50 a day at most).", "Chaque victoire honorable remplit ta barre de booster du monde de %s points (50 par jour au plus).", "Jeder ehrenhafte Sieg füllt deine Boosterleiste der Welt um %s Punkte (höchstens 50 am Tag).", "Cada muerte con honor llena tu barra de sobres del mundo con %s puntos (50 al día como mucho).", "Cada vitória honrosa enche sua barra de pacotes do mundo com %s pontos (50 por dia no máximo).", "Каждая почётная победа: +%s к шкале бустера мира (не больше 50 в день).", "명예 승리마다 월드 바를 %s점 채웁니다(하루 최대 50회).", "每次荣誉击杀为你的世界进度条填充 %s 点（每天最多 50 次）。", "每次榮譽擊殺為你的世界進度條填充 %s 點（每天最多 50 次）。" },
		{ "The quests of the collector of dungeons, of raids and of PvP give %s more experience and rubies.", "Les quêtes du collectionneur de donjons, de raids et de JcJ donnent %s d'expérience et de rubis en plus.", "Die Sammlerquests der Dungeons, der Schlachtzüge und des PvP geben %s mehr Erfahrung und Rubine.", "Las misiones del coleccionista de mazmorras, de bandas y de JcJ dan un %s más de experiencia y de rubíes.", "As missões do colecionador de masmorras, de raides e de JxJ dão %s a mais de experiência e de rubis.", "Задания коллекционера в подземельях, рейдах и PvP дают на %s больше опыта и рубинов.", "던전, 공격대, PvP 수집가 퀘스트가 경험치와 루비를 %s 더 줍니다.", "地下城、团队副本和PvP的收藏家任务额外提供%s的经验和红宝石。", "地城、團隊副本和PvP的收藏家任務額外提供%s的經驗和紅寶石。" },
		{ "Honor Bounty", "Prime d'honneur", "Ehrenprämie", "Recompensa de honor", "Prêmio de Honra", "Награда за честь", "명예 현상금", "荣誉赏金", "榮譽賞金" },
		{ "Each battleground finished that you took part in gives you %s rubies, twice as many when it is won.", "Chaque champ de bataille terminé auquel tu as pris part te donne %s rubis, deux fois plus s'il est gagné.", "Jedes beendete Schlachtfeld, an dem du teilgenommen hast, gibt dir %s Rubine, doppelt so viele bei einem Sieg.", "Cada campo de batalla terminado en el que participaste te da %s rubíes, el doble si se gana.", "Cada campo de batalha terminado do qual você participou lhe dá %s rubis, o dobro se for vencido.", "Каждое завершённое поле боя, в котором вы участвовали, приносит вам %s рубинов, вдвое больше при победе.", "참여한 전장이 끝날 때마다 루비 %s개를 받고, 승리하면 2배를 받습니다.", "每完成一场你参与的战场，获得 %s 红宝石，获胜时翻倍。", "每完成一場你參與的戰場，獲得 %s 紅寶石，獲勝時加倍。" },
		{ "Scout", "Éclaireur", "Späher", "Batidor", "Batedor", "Разведчик", "정찰병", "斥候", "斥候" },
		{ "Entering a dungeon or a raid, you are told its bosses whose card you are missing.", "En entrant dans un donjon ou un raid, on te dit ses boss dont la carte te manque.", "Betrittst du einen Dungeon oder Schlachtzug, erfährst du, von welchen seiner Bosse dir die Karte fehlt.", "Al entrar en una mazmorra o una banda, se te dicen sus jefes cuya carta te falta.", "Ao entrar numa masmorra ou raide, você fica sabendo dos chefes dela cuja carta falta no seu álbum.", "Входя в подземелье или рейд, вы узнаёте, карт каких его боссов у вас нет.", "던전이나 공격대에 들어가면 앨범에 카드가 없는 우두머리를 알려 줍니다.", "进入地下城或团队副本时，告诉你其中哪些首领的卡牌你还缺少。", "進入地城或團隊副本時，告訴你其中哪些首領的卡牌你還缺少。" },
		{ "Scout: %s, the bosses whose card you are missing: %s.", "Éclaireur : %s, les boss dont la carte te manque : %s.", "Späher: %s, die Bosse, deren Karte dir fehlt: %s.", "Batidor: %s, los jefes cuya carta te falta: %s.", "Batedor: %s, os chefes cuja carta falta no seu álbum: %s.", "Разведчик: %s, боссы, чьих карт у вас нет: %s.", "정찰병: %s, 앨범에 카드가 없는 우두머리: %s.", "斥候：%s，你缺少卡牌的首领：%s。", "斥候：%s，你缺少卡牌的首領：%s。" },
		{ "Scout: %s, the card of every boss found.", "Éclaireur : %s, la carte de chaque boss trouvée.", "Späher: %s, die Karte jedes Bosses gefunden.", "Batidor: %s, la carta de cada jefe encontrada.", "Batedor: %s, a carta de cada chefe encontrada.", "Разведчик: %s, карты всех боссов найдены.", "정찰병: %s, 모든 우두머리의 카드를 찾았습니다.", "斥候：%s，所有首领的卡牌都已找到。", "斥候：%s，所有首領的卡牌都已找到。" },
		{ "Active: mark your target. A boss or an elite of a dungeon, or any creature that has a card: defeat it within %s and your chance to find its card is tripled. An enemy player: defeat him within that time and you earn 500 rubies. Recharges in %s.", "Actif : marque ta cible. Un boss ou une élite de donjon, ou toute créature qui a une carte : vaincs-la dans les %s et ta chance de trouver sa carte est triplée. Un joueur ennemi : vaincs-le dans ce délai et tu gagnes 500 rubis. Recharge : %s.", "Aktiv: Markiere dein Ziel. Ein Boss oder Elitegegner eines Dungeons oder jede Kreatur mit einer Karte: Besiege sie innerhalb von %s, und deine Chance, ihre Karte zu finden, verdreifacht sich. Ein feindlicher Spieler: Besiege ihn in dieser Zeit, und du erhältst 500 Rubine. Abklingzeit: %s.", "Activo: marca tu objetivo. Un jefe o un élite de mazmorra, o cualquier criatura que tenga una carta: derrótala en menos de %s y tu probabilidad de encontrar su carta se triplica. Un jugador enemigo: derrótalo en ese tiempo y ganas 500 rubíes. Recarga: %s.", "Ativo: marque seu alvo. Um chefe ou uma elite de masmorra, ou qualquer criatura que tenha uma carta: derrote-a em até %s e sua chance de encontrar a carta dela triplica. Um jogador inimigo: derrote-o nesse tempo e você ganha 500 rubis. Recarga: %s.", "Использование: отметьте цель. Босс или элита подземелья, или любое существо с картой: победите его в течение %s, и ваш шанс найти его карту утроится. Вражеский игрок: победите его за это время и получите 500 рубинов. Восстановление: %s.", "사용 효과: 대상을 지정합니다. 던전 우두머리나 정예, 또는 카드가 있는 모든 생물: %s 안에 처치하면 그 카드를 찾을 확률이 3배가 됩니다. 적 플레이어: 그 시간 안에 처치하면 루비 500개를 얻습니다. 재사용 대기시간: %s.", "主动：标记你的目标。地下城的首领或精英，或任何有卡牌的生物：在%s内击败它，找到其卡牌的几率变为三倍。敌对玩家：在此时间内击败他，获得 500 红宝石。冷却时间：%s。", "主動：標記你的目標。地城的首領或精英，或任何有卡牌的生物：在 %s 內擊敗它，找到其卡牌的機率變為三倍。敵對玩家：在此時間內擊敗他，獲得 500 紅寶石。冷卻時間：%s。" },
		{ "Price on its Head: %s is marked; defeat him within %s and 500 rubies are yours.", "Tête mise à prix : %s est marqué ; vaincs-le dans les %s et 500 rubis sont à toi.", "Kopfpreis: %s ist markiert; besiege ihn innerhalb von %s, und 500 Rubine gehören dir.", "Precio por su cabeza: %s es tu objetivo marcado; derrótalo en menos de %s y 500 rubíes son tuyos.", "Preço pela Cabeça: marca em %s; derrote-o em até %s e 500 rubis são seus.", "«Цена за голову»: цель отмечена (%s); победите её в течение %s, и 500 рубинов ваши.", "현상금 표적: %s 지정. %s 안에 처치하면 루비 500개를 얻습니다.", "悬赏首级：%s已被标记；在%s内击败他，500 红宝石归你。", "懸賞首級：已標記 %s；在 %s 內擊敗他，500 紅寶石歸你。" },
		{ "Price on its Head: %s defeated, %s.", "Tête mise à prix : %s vaincu, %s.", "Kopfpreis: %s besiegt, %s.", "Precio por su cabeza: %s derrotado, %s.", "Preço pela Cabeça: %s derrotado, %s.", "«Цена за голову»: %s побеждён, %s.", "현상금 표적: %s 처치, %s.", "悬赏首级：已击败%s，%s。", "懸賞首級：已擊敗 %s，%s。" },
		{ "Price on its Head: target a creature that has a Curator card, or an enemy player, first.", "Tête mise à prix : cible d'abord une créature qui a une carte Curator, ou un joueur ennemi.", "Kopfpreis: Nimm zuerst eine Kreatur mit einer Curator-Karte oder einen feindlichen Spieler ins Ziel.", "Precio por su cabeza: primero selecciona una criatura que tenga una carta de Curator, o un jugador enemigo.", "Preço pela Cabeça: primeiro selecione uma criatura que tenha uma carta do Curator, ou um jogador inimigo.", "«Цена за голову»: сначала выберите целью существо с картой Curator или вражеского игрока.", "현상금 표적: 먼저 Curator 카드가 있는 생물이나 적 플레이어를 대상으로 지정하세요.", "悬赏首级：请先选中一个拥有 Curator 卡牌的生物或敌对玩家。", "懸賞首級：請先選取一個擁有 Curator 卡牌的生物或敵對玩家。" },
		{ "Each battleground finished that you took part in fills your booster bar of the world with %s points, three times as many when it is won.", "Chaque champ de bataille terminé auquel tu as pris part remplit ta barre de booster du monde de %s points, trois fois plus s'il est gagné.", "Jedes beendete Schlachtfeld, an dem du teilgenommen hast, füllt deine Boosterleiste der Welt um %s Punkte, dreimal so viel bei einem Sieg.", "Cada campo de batalla terminado en el que participaste llena tu barra de sobres del mundo con %s puntos, el triple si se gana.", "Cada campo de batalha terminado do qual você participou enche sua barra de pacotes do mundo com %s pontos, o triplo se for vencido.", "Каждое завершённое поле боя, в котором вы участвовали: +%s к шкале бустера мира, втрое больше при победе.", "참여한 전장이 끝날 때마다 월드 바를 %s점 채우고, 승리하면 3배를 채웁니다.", "每完成一场你参与的战场，为你的世界进度条填充 %s 点，获胜时为三倍。", "每完成一場你參與的戰場，為你的世界進度條填充 %s 點，獲勝時為三倍。" },
		{ "Diamond Hunter", "Chasseur de diamants", "Diamantenjäger", "Cazador de diamantes", "Caçador de Diamantes", "Охотник за алмазами", "다이아몬드 사냥꾼", "钻石猎手", "鑽石獵手" },
		{ "A dungeon finished at your level or a battleground won: a %s chance of one more diamond (the cap of the week still counts).", "Un donjon terminé à ton niveau ou un champ de bataille gagné : %s de chances d'un diamant de plus (le plafond de la semaine compte toujours).", "Ein Dungeon auf deiner Stufe abgeschlossen oder ein Schlachtfeld gewonnen: eine Chance von %s auf einen Diamanten mehr (die Wochengrenze gilt weiterhin).", "Una mazmorra terminada a tu nivel o un campo de batalla ganado: un %s de probabilidad de un diamante más (el límite semanal sigue contando).", "Uma masmorra concluída no seu nível ou um campo de batalha vencido: %s de chance de um diamante a mais (o limite da semana continua valendo).", "Подземелье, пройденное на вашем уровне, или выигранное поле боя: с шансом %s на один алмаз больше (недельный предел сохраняется).", "레벨에 맞는 던전 완료 또는 전장 승리 시: %s 확률로 다이아몬드 1개 추가(주간 한도는 그대로 적용).", "在你的等级完成地下城或赢得战场时：有%s的几率多得一颗钻石（每周上限依然有效）。", "在你的等級完成地城或贏得戰場時：有%s的機率多得一顆鑽石（每週上限依然有效）。" },
		{ "The bosses of the dungeons and the raids: your chance to find their card +%s.", "Les boss des donjons et des raids : ta chance de trouver leur carte +%s.", "Die Bosse der Dungeons und Schlachtzüge: deine Chance, ihre Karte zu finden, +%s.", "Los jefes de las mazmorras y las bandas: tu probabilidad de encontrar su carta +%s.", "Os chefes das masmorras e das raides: sua chance de encontrar a carta deles +%s.", "Боссы подземелий и рейдов: ваш шанс найти их карту +%s.", "던전과 공격대 우두머리: 그 카드를 찾을 확률 +%s.", "地下城和团队副本的首领：找到其卡牌的几率 +%s。", "地城和團隊副本的首領：找到其卡牌的機率 +%s。" },
		{ "Each week, every 50 honorable kills: a booster of a zone to choose, %s a week at most.", "Chaque semaine, toutes les 50 victoires honorables : un booster de zone à choisir, %s par semaine au plus.", "Jede Woche, alle 50 ehrenhaften Siege: ein Zonen-Booster zur Wahl, höchstens %s pro Woche.", "Cada semana, cada 50 muertes con honor: un sobre de zona a elegir, %s por semana como mucho.", "Toda semana, a cada 50 vitórias honrosas: um pacote de zona à escolha, %s por semana no máximo.", "Каждую неделю, за каждые 50 почётных побед: бустер зоны на выбор, не больше %s в неделю.", "매주 명예 승리 50회마다: 선택 지역 부스터 1개, 주당 최대 %s개.", "每周每 50 次荣誉击杀：一个自选地区补充包，每周最多 %s 个。", "每週每 50 次榮譽擊殺：一個自選地區補充包，每週最多 %s 個。" },
		{ "Spoils of War: %d honorable kills this week, a booster of a zone to choose.", "Dépouilles de guerre : %d victoires honorables cette semaine, un booster de zone à choisir.", "Kriegsbeute: %d ehrenhafte Siege diese Woche, ein Zonen-Booster zur Wahl.", "Botín de guerra: %d muertes con honor esta semana, un sobre de zona a elegir.", "Espólios de Guerra: %d vitórias honrosas nesta semana, um pacote de zona à escolha.", "Военная добыча: %d почётных побед за неделю, бустер зоны на выбор.", "전쟁 노획물: 이번 주 명예 승리 %d회, 선택 지역 부스터 1개.", "战争缴获：本周 %d 次荣誉击杀，获得一个自选地区补充包。", "戰爭繳獲：本週 %d 次榮譽擊殺，獲得一個自選地區補充包。" },
		{ "Dungeon Raider", "Pilleur de donjons", "Verliesplünderer", "Saqueador de mazmorras", "Saqueador de Masmorras", "Расхититель подземелий", "던전 약탈자", "地下城掠夺者", "地城掠奪者" },
		{ "The dungeons give you 5 more boosters a week (50 instead of 45), the raids one more (6 instead of 5).", "Les donjons te donnent 5 boosters de plus par semaine (50 au lieu de 45), les raids un de plus (6 au lieu de 5).", "Dungeons geben dir 5 Booster mehr pro Woche (50 statt 45), Schlachtzüge einen mehr (6 statt 5).", "Las mazmorras te dan 5 sobres más por semana (50 en lugar de 45) y las bandas uno más (6 en lugar de 5).", "As masmorras lhe dão 5 pacotes a mais por semana (50 em vez de 45), e as raides um a mais (6 em vez de 5).", "Подземелья дают вам на 5 бустеров в неделю больше (50 вместо 45), рейды на один больше (6 вместо 5).", "던전에서 주당 부스터를 5개 더 받고(45개 대신 50개), 공격대에서 1개 더 받습니다(5개 대신 6개).", "地下城每周多给你 5 个补充包（50 个而不是 45 个），团队副本多给一个（6 个而不是 5 个）。", "地城每週多給你 5 個補充包（50 個而不是 45 個），團隊副本多給一個（6 個而不是 5 個）。" },
		{ "Once a week, your first Price on its Head is legendary: on a creature whose card is epic at most, its card is given to you for sure; on an enemy player, a booster of a dungeon to choose. The first time: an achievement and a title of prestige.", "Une fois par semaine, ta première Tête mise à prix est légendaire : sur une créature dont la carte est épique au plus, sa carte t'est donnée à coup sûr ; sur un joueur ennemi, un booster de donjon à choisir. La première fois : un haut fait et un titre de prestige.", "Einmal pro Woche ist dein erster Kopfpreis legendär: Bei einer Kreatur, deren Karte höchstens episch ist, gehört dir ihre Karte sicher; bei einem feindlichen Spieler ein Dungeon-Booster zur Wahl. Beim ersten Mal: ein Erfolg und ein Prestigetitel.", "Una vez por semana, tu primer Precio por su cabeza es legendario: en una criatura cuya carta sea épica como mucho, su carta es tuya con toda seguridad; en un jugador enemigo, un sobre de mazmorra a elegir. La primera vez: un logro y un título de prestigio.", "Uma vez por semana, seu primeiro Preço pela Cabeça é lendário: numa criatura cuja carta seja épica no máximo, a carta dela é sua com certeza; num jogador inimigo, um pacote de masmorra à escolha. Na primeira vez: uma conquista e um título de prestígio.", "Раз в неделю ваша первая «Цена за голову» становится легендарной: на существе, чья карта не выше эпической, его карта гарантированно ваша; на вражеском игроке: бустер подземелья на выбор. В первый раз: достижение и престижное звание.", "주 1회, 첫 현상금 표적이 전설이 됩니다: 카드가 최대 영웅인 생물이면 그 카드를 반드시 받고, 적 플레이어면 선택 던전 부스터 1개를 받습니다. 첫 달성 시: 업적과 영예 칭호.", "每周一次，你的第一个悬赏首级为传说：目标为卡牌最高史诗的生物时，必定获得它的卡牌；目标为敌对玩家时，获得一个自选地下城补充包。首次触发：获得一个成就和一个尊荣头衔。", "每週一次，你的第一個懸賞首級為傳說：目標為卡牌最高史詩的生物時，必定獲得其卡牌；目標為敵對玩家時，獲得一個自選地城補充包。首次觸發：獲得一個成就和一個尊榮頭銜。" },
		{ "Legendary Head: %s is marked; defeat him within %s and a booster of a dungeon is yours.", "Tête légendaire : %s est marqué ; vaincs-le dans les %s et un booster de donjon est à toi.", "Kopfpreis der Legende: %s ist markiert; besiege ihn innerhalb von %s, und ein Dungeon-Booster gehört dir.", "Cabeza legendaria: %s es tu objetivo marcado; derrótalo en menos de %s y un sobre de mazmorra es tuyo.", "Cabeça Lendária: marca em %s; derrote-o em até %s e um pacote de masmorra é seu.", "«Легендарная голова»: цель отмечена (%s); победите её в течение %s, и бустер подземелья ваш.", "전설의 표적: %s 지정. %s 안에 처치하면 던전 부스터 1개를 얻습니다.", "传说首级：%s已被标记；在%s内击败他，一个地下城补充包归你。", "傳說首級：已標記 %s；在 %s 內擊敗他，一個地城補充包歸你。" },
		{ "Legendary Head: %s defeated, a booster of a dungeon to choose.", "Tête légendaire : %s vaincu, un booster de donjon à choisir.", "Kopfpreis der Legende: %s besiegt, ein Dungeon-Booster zur Wahl.", "Cabeza legendaria: %s derrotado, un sobre de mazmorra a elegir.", "Cabeça Lendária: %s derrotado, um pacote de masmorra à escolha.", "«Легендарная голова»: %s побеждён, бустер подземелья на выбор.", "전설의 표적: %s 처치, 선택 던전 부스터 1개.", "传说首级：已击败%s，获得一个自选地下城补充包。", "傳說首級：已擊敗 %s，獲得一個自選地城補充包。" },
		{ "%s: your next mark is legendary.", "%s : ta prochaine marque est légendaire.", "%s: Deine nächste Markierung ist legendär.", "%s: tu próxima marca es legendaria.", "%s: sua próxima marca é lendária.", "«%s»: ваша следующая метка будет легендарной.", "%s: 다음 표적은 전설입니다.", "%s：你的下一个标记为传说。", "%s：你的下一個標記為傳說。" },
		{ "Scratch Card", "Carte à gratter", "Rubbellos", "Rasca y gana", "Raspadinha", "Лотерейный билет", "긁는 복권", "刮刮卡", "刮刮卡" },
		{ "Each booster you open has a %s chance to hide a scratch card: 500 rubies (60 %%), 2 000 (30 %%), 10 000 (9 %%) or a booster of a zone (1 %%).", "Chaque booster que tu ouvres a %s de chances de cacher une carte à gratter : 500 rubis (60 %%), 2 000 (30 %%), 10 000 (9 %%) ou un booster de zone (1 %%).", "Jeder Booster, den du öffnest, versteckt mit einer Chance von %s ein Rubbellos: 500 Rubine (60 %%), 2 000 (30 %%), 10 000 (9 %%) oder ein Zonen-Booster (1 %%).", "Cada sobre que abres tiene un %s de probabilidad de esconder un rasca y gana: 500 rubíes (60 %%), 2 000 (30 %%), 10 000 (9 %%) o un sobre de zona (1 %%).", "Cada pacote que você abre tem %s de chance de esconder uma raspadinha: 500 rubis (60 %%), 2 000 (30 %%), 10 000 (9 %%) ou um pacote de zona (1 %%).", "Каждый открытый бустер с шансом %s прячет лотерейный билет: 500 рубинов (60 %%), 2 000 (30 %%), 10 000 (9 %%) или бустер зоны (1 %%).", "여는 부스터마다 %s 확률로 긁는 복권이 들어 있습니다: 루비 500개(60 %%), 2 000개(30 %%), 10 000개(9 %%), 또는 지역 부스터(1 %%).", "你打开的每个补充包有%s的几率藏着一张刮刮卡：500 红宝石（60 %%）、2 000（30 %%）、10 000（9 %%）或一个地区补充包（1 %%）。", "你打開的每個補充包有%s的機率藏著一張刮刮卡：500 紅寶石（60 %%）、2 000（30 %%）、10 000（9 %%）或一個地區補充包（1 %%）。" },
		{ "Scratch Card: %s!", "Carte à gratter : %s !", "Rubbellos: %s!", "Rasca y gana: ¡%s!", "Raspadinha: %s!", "Лотерейный билет: %s!", "긁는 복권: %s!", "刮刮卡：%s！", "刮刮卡：%s！" },
		{ "Scratch Card: a booster of a zone to choose!", "Carte à gratter : un booster de zone à choisir !", "Rubbellos: ein Zonen-Booster zur Wahl!", "Rasca y gana: ¡un sobre de zona a elegir!", "Raspadinha: um pacote de zona à escolha!", "Лотерейный билет: бустер зоны на выбор!", "긁는 복권: 선택 지역 부스터 1개!", "刮刮卡：一个自选地区补充包！", "刮刮卡：一個自選地區補充包！" },
		{ "Martingale", "Martingale", "Martingale", "Martingala", "Martingale", "Мартингейл", "마틴게일", "倍投法", "倍投法" },
		{ "Each bet lost in a row at an innkeeper adds %s to your chance to win the next one, until you win.", "Chaque pari perdu d'affilée chez un tavernier ajoute %s à ta chance de gagner le suivant, jusqu'à ce que tu gagnes.", "Jede in Folge verlorene Wette bei einem Gastwirt erhöht deine Chance, die nächste zu gewinnen, um %s, bis du gewinnst.", "Cada apuesta perdida seguida con un posadero añade un %s a tu probabilidad de ganar la siguiente, hasta que ganes.", "Cada aposta perdida em sequência com um estalajadeiro soma %s à sua chance de vencer a próxima, até você vencer.", "Каждое проигранное подряд пари у хозяина таверны добавляет %s к шансу выиграть следующее, пока вы не выиграете.", "여관 주인과의 내기에서 연속으로 질 때마다 다음 내기에서 이길 확률이 %s 오릅니다. 이길 때까지 유지됩니다.", "在旅店老板处每连续输掉一次赌局，下一次获胜的几率增加%s，直到你获胜为止。", "在旅店老闆處每連續輸掉一次賭局，下一次獲勝的機率增加%s，直到你獲勝為止。" },
		{ "(Martingale: the luck turns!)", "(Martingale : la chance tourne !)", "(Martingale: Das Glück wendet sich!)", "(Martingala: ¡la suerte cambia!)", "(Martingale: a sorte vira!)", "(Мартингейл: удача поворачивается!)", "(마틴게일: 운이 돌아왔습니다!)", "（倍投法：时来运转！）", "（倍投法：時來運轉！）" },
		{ "Side Bet", "Pari annexe", "Nebenwette", "Apuesta paralela", "Aposta Paralela", "Побочная ставка", "부가 내기", "边注", "邊注" },
		{ "Before you open a booster of a zone, you can bet 1 000 rubies: an epic card or better in it, and you win 7 000.", "Avant d'ouvrir un booster de zone, tu peux parier 1 000 rubis : une carte épique ou mieux dedans, et tu en gagnes 7 000.", "Bevor du einen Zonen-Booster öffnest, kannst du 1 000 Rubine setzen: eine epische Karte oder besser darin, und du gewinnst 7 000.", "Antes de abrir un sobre de zona, puedes apostar 1 000 rubíes: una carta épica o mejor dentro, y ganas 7 000.", "Antes de abrir um pacote de zona, você pode apostar 1 000 rubis: uma carta épica ou melhor nele, e você ganha 7 000.", "Перед открытием бустера зоны можно поставить 1 000 рубинов: эпическая карта или лучше внутри, и вы выигрываете 7 000.", "지역 부스터를 열기 전에 루비 1 000개를 걸 수 있습니다: 안에 영웅 이상 카드가 있으면 7 000개를 얻습니다.", "打开地区补充包之前，你可以押注 1 000 红宝石：包中有史诗或更好的卡牌，你就赢得 7 000。", "打開地區補充包之前，你可以押注 1 000 紅寶石：包中有史詩或更好的卡牌，你就贏得 7 000。" },
		{ "Side Bet: 1 000 rubies on your next booster of a zone; an epic card or better in it, and you win 7 000.", "Pari annexe : 1 000 rubis sur ton prochain booster de zone ; une carte épique ou mieux dedans, et tu en gagnes 7 000.", "Nebenwette: 1 000 Rubine auf deinen nächsten Zonen-Booster; eine epische Karte oder besser darin, und du gewinnst 7 000.", "Apuesta paralela: 1 000 rubíes a tu próximo sobre de zona; una carta épica o mejor dentro, y ganas 7 000.", "Aposta Paralela: 1 000 rubis no seu próximo pacote de zona; uma carta épica ou melhor nele, e você ganha 7 000.", "Побочная ставка: 1 000 рубинов на следующий бустер зоны; эпическая карта или лучше внутри, и вы выигрываете 7 000.", "부가 내기: 다음 지역 부스터에 루비 1 000개. 안에 영웅 이상 카드가 있으면 7 000개를 얻습니다.", "边注：在你的下一个地区补充包上押注 1 000 红宝石；包中有史诗或更好的卡牌，你就赢得 7 000。", "邊注：在你的下一個地區補充包上押注 1 000 紅寶石；包中有史詩或更好的卡牌，你就贏得 7 000。" },
		{ "Side Bet: the bet is taken back.", "Pari annexe : le pari est repris.", "Nebenwette: Die Wette wird zurückgenommen.", "Apuesta paralela: retiras la apuesta.", "Aposta Paralela: a aposta foi retirada.", "Побочная ставка: ставка отменена.", "부가 내기: 내기를 취소했습니다.", "边注：已收回赌注。", "邊注：已收回賭注。" },
		{ "Side Bet: you need %s to bet.", "Pari annexe : il te faut %s pour parier.", "Nebenwette: Du brauchst %s, um zu wetten.", "Apuesta paralela: necesitas %s para apostar.", "Aposta Paralela: você precisa de %s para apostar.", "Побочная ставка: для ставки нужно %s.", "부가 내기: 내기를 걸려면 %s 필요합니다.", "边注：需要 %s 才能下注。", "邊注：需要 %s 才能下注。" },
		{ "Side Bet won: an epic card or better, %s!", "Pari annexe gagné : une carte épique ou mieux, %s !", "Nebenwette gewonnen: eine epische Karte oder besser, %s!", "Apuesta paralela ganada: una carta épica o mejor, ¡%s!", "Aposta Paralela vencida: uma carta épica ou melhor, %s!", "Побочная ставка выиграна: эпическая карта или лучше, %s!", "부가 내기 승리: 영웅 이상 카드, %s!", "边注获胜：史诗或更好的卡牌，%s！", "邊注獲勝：史詩或更好的卡牌，%s！" },
		{ "Side Bet lost: no epic card in this booster.", "Pari annexe perdu : aucune carte épique dans ce booster.", "Nebenwette verloren: keine epische Karte in diesem Booster.", "Apuesta paralela perdida: ninguna carta épica en este sobre.", "Aposta Paralela perdida: nenhuma carta épica neste pacote.", "Побочная ставка проиграна: в этом бустере нет эпической карты.", "부가 내기 패배: 이 부스터에 영웅 카드가 없습니다.", "边注失败：这个补充包里没有史诗卡牌。", "邊注失敗：這個補充包裡沒有史詩卡牌。" },
		{ "Mystery Box", "Boîte mystère", "Wundertüte", "Caja misteriosa", "Caixa Misteriosa", "Таинственная коробка", "미스터리 상자", "神秘盒子", "神秘盒子" },
		{ "Once a day, the reseller sells you a mystery card for 10 000 rubies: common (50 %%), uncommon (28 %%), rare (15 %%), epic (6 %%) or legendary (1 %%), of an album drawn by chance.", "Une fois par jour, le revendeur te vend une carte mystère pour 10 000 rubis : commune (50 %%), peu commune (28 %%), rare (15 %%), épique (6 %%) ou légendaire (1 %%), d'un album tiré au hasard.", "Einmal pro Tag verkauft dir der Wiederverkäufer eine Wunderkarte für 10 000 Rubine: gewöhnlich (50 %%), ungewöhnlich (28 %%), selten (15 %%), episch (6 %%) oder legendär (1 %%), aus einem zufällig gezogenen Album.", "Una vez al día, el revendedor te vende una carta misteriosa por 10 000 rubíes: común (50 %%), poco común (28 %%), rara (15 %%), épica (6 %%) o legendaria (1 %%), de un álbum elegido al azar.", "Uma vez por dia, o revendedor lhe vende uma carta misteriosa por 10 000 rubis: comum (50 %%), incomum (28 %%), rara (15 %%), épica (6 %%) ou lendária (1 %%), de um álbum sorteado.", "Раз в день перекупщик продаёт вам таинственную карту за 10 000 рубинов: обычную (50 %%), необычную (28 %%), редкую (15 %%), эпическую (6 %%) или легендарную (1 %%), из случайного альбома.", "하루 1회, 재판매상이 루비 10 000개에 미스터리 카드를 팝니다: 일반(50 %%), 고급(28 %%), 희귀(15 %%), 영웅(6 %%), 전설(1 %%), 앨범은 무작위입니다.", "每天一次，转卖商以 10 000 红宝石卖给你一张神秘卡牌：普通（50 %%）、优秀（28 %%）、精良（15 %%）、史诗（6 %%）或传说（1 %%），卡册随机。", "每天一次，轉賣商以 10 000 紅寶石賣給你一張神秘卡牌：普通（50 %%）、優秀（28 %%）、精良（15 %%）、史詩（6 %%）或傳說（1 %%），卡冊隨機。" },
		{ "\"A card of an album I will not tell. Common, most of the time. Legendary, once in a hundred.\"", "« Une carte d'un album que je ne te dirai pas. Commune, la plupart du temps. Légendaire, une fois sur cent. »", "„Eine Karte aus einem Album, das ich nicht verrate. Meist gewöhnlich. Legendär, einmal von hundert.“", "«Una carta de un álbum que no te diré. Común, casi siempre. Legendaria, una vez de cada cien.»", "“Uma carta de um álbum que eu não vou contar. Comum, na maioria das vezes. Lendária, uma vez em cem.”", "«Карта из альбома, которого я не назову. Чаще всего обычная. Легендарная: одна из ста.»", "\"어느 앨범의 카드인지는 말 못 해. 대개는 일반이지. 전설은 백 번에 한 번이고.\"", "“哪个卡册的卡牌，我可不说。大多是普通的，传说的百里挑一。”", "「哪個卡冊的卡牌，我可不說。大多是普通的，傳說的百裡挑一。」" },
		{ "Mystery Box: %s!", "Boîte mystère : %s !", "Wundertüte: %s!", "Caja misteriosa: ¡%s!", "Caixa Misteriosa: %s!", "Таинственная коробка: %s!", "미스터리 상자: %s!", "神秘盒子：%s！", "神秘盒子：%s！" },
		{ "Mystery Box: not enough rubies (%s).", "Boîte mystère : pas assez de rubis (%s).", "Wundertüte: nicht genug Rubine (%s).", "Caja misteriosa: no tienes suficientes rubíes (%s).", "Caixa Misteriosa: rubis insuficientes (%s).", "Таинственная коробка: не хватает рубинов (%s).", "미스터리 상자: 루비가 부족합니다(%s).", "神秘盒子：红宝石不足（%s）。", "神秘盒子：紅寶石不足（%s）。" },
		{ "Today's mystery card: %s.", "La carte mystère du jour : %s.", "Die Wunderkarte des Tages: %s.", "La carta misteriosa del día: %s.", "A carta misteriosa do dia: %s.", "Таинственная карта дня: %s.", "오늘의 미스터리 카드: %s.", "今天的神秘卡牌：%s。", "今天的神秘卡牌：%s。" },
		{ "The box of the day is opened.", "La boîte du jour est ouverte.", "Die Tüte des Tages ist geöffnet.", "La caja del día ya está abierta.", "A caixa do dia já foi aberta.", "Коробка дня уже открыта.", "오늘의 상자는 이미 열었습니다.", "今天的盒子已经打开了。", "今天的盒子已經打開了。" },
		{ "A talent of the Gambler, at the third tier of his tree.", "Un talent du Flambeur, au troisième palier de son arbre.", "Ein Talent des Glücksspielers, auf der dritten Stufe seines Baums.", "Un talento del Apostador, en el tercer nivel de su árbol.", "Um talento do Apostador, no terceiro nível da árvore dele.", "Талант азартного игрока, на третьем уровне его древа.", "도박사의 특성, 특성 트리 3단계.", "赌徒的天赋，位于其天赋树第三层。", "賭徒的天賦，位於其天賦樹第三層。" },
		{ "A talent of the Gambler, at the fourth tier of his tree.", "Un talent du Flambeur, au quatrième palier de son arbre.", "Ein Talent des Glücksspielers, auf der vierten Stufe seines Baums.", "Un talento del Apostador, en el cuarto nivel de su árbol.", "Um talento do Apostador, no quarto nível da árvore dele.", "Талант азартного игрока, на четвёртом уровне его древа.", "도박사의 특성, 특성 트리 4단계.", "赌徒的天赋，位于其天赋树第四层。", "賭徒的天賦，位於其天賦樹第四層。" },
		{ "A case that gives a card of its lowest rank: a %s chance to draw again, and you keep the better card.", "Une caisse qui donne une carte de son rang le plus bas : %s de chances de tirer à nouveau, et tu gardes la meilleure carte.", "Eine Kiste, die eine Karte ihres niedrigsten Rangs gibt: eine Chance von %s, erneut zu ziehen, und du behältst die bessere Karte.", "Una caja que da una carta de su rango más bajo: un %s de probabilidad de volver a sacar, y te quedas con la mejor carta.", "Uma caixa que dá uma carta da sua classe mais baixa: %s de chance de sortear de novo, e você fica com a melhor carta.", "Ящик, выдавший карту низшего ранга: с шансом %s выбор повторяется, и вы оставляете лучшую карту.", "상자에서 가장 낮은 등급의 카드가 나오면: %s 확률로 다시 뽑고, 더 좋은 카드를 가집니다.", "箱子开出最低等级的卡牌时：有%s的几率重新抽取，并保留较好的那张卡牌。", "箱子開出最低等級的卡牌時：有%s的機率重新抽取，並保留較好的那張卡牌。" },
		{ "Croupier", "Croupier", "Croupier", "Crupier", "Crupiê", "Крупье", "딜러", "荷官", "荷官" },
		{ "A bet won at an innkeeper: a %s chance of a second bet offered the same day.", "Un pari gagné chez un tavernier : %s de chances qu'un second pari te soit offert le même jour.", "Eine gewonnene Wette bei einem Gastwirt: eine Chance von %s auf eine zweite Wette am selben Tag.", "Una apuesta ganada con un posadero: un %s de probabilidad de que te ofrezca una segunda apuesta el mismo día.", "Uma aposta vencida com um estalajadeiro: %s de chance de uma segunda aposta oferecida no mesmo dia.", "Выигранное пари у хозяина таверны: с шансом %s в тот же день вам предлагают второе пари.", "여관 주인과의 내기에서 이기면: %s 확률로 같은 날 두 번째 내기를 제안받습니다.", "在旅店老板处赢得赌局：有%s的几率在同一天获得第二次赌局。", "在旅店老闆處贏得賭局：有%s的機率在同一天獲得第二次賭局。" },
		{ "Croupier: the innkeeper offers you a second bet today.", "Croupier : le tavernier t'offre un second pari aujourd'hui.", "Croupier: Der Gastwirt bietet dir heute eine zweite Wette an.", "Crupier: el posadero te ofrece una segunda apuesta hoy.", "Crupiê: o estalajadeiro lhe oferece uma segunda aposta hoje.", "Крупье: хозяин таверны предлагает вам сегодня второе пари.", "딜러: 여관 주인이 오늘 두 번째 내기를 제안합니다.", "荷官：旅店老板今天再给你一次赌局。", "荷官：旅店老闆今天再給你一次賭局。" },
		{ "Another round? The house offers you a second bet today.", "Une autre manche ? La maison t'offre un second pari aujourd'hui.", "Noch eine Runde? Das Haus bietet dir heute eine zweite Wette an.", "¿Otra ronda? La casa te ofrece una segunda apuesta hoy.", "Mais uma rodada? A casa lhe oferece uma segunda aposta hoje.", "Ещё партию? Заведение предлагает вам сегодня второе пари.", "한 판 더? 하우스가 오늘 두 번째 내기를 제안합니다.", "再来一局？本店今天再给你一次赌局。", "再來一局？本店今天再給你一次賭局。" },
		{ "Coin Flip", "Pile ou face", "Münzwurf", "Cara o cruz", "Cara ou Coroa", "Орёл или решка", "동전 던지기", "抛硬币", "擲硬幣" },
		{ "Once a day at a reseller: sell a copy on the toss of a coin, twice its price or nothing.", "Une fois par jour chez un revendeur : vends un exemplaire à pile ou face, deux fois son prix ou rien.", "Einmal pro Tag bei einem Wiederverkäufer: Verkaufe ein Exemplar per Münzwurf, doppelter Preis oder nichts.", "Una vez al día en un revendedor: vende una copia a cara o cruz, el doble de su precio o nada.", "Uma vez por dia num revendedor: venda uma cópia no cara ou coroa, o dobro do preço ou nada.", "Раз в день у перекупщика: продайте экземпляр на орла или решку, вдвое дороже или даром.", "하루 1회 재판매상에서: 동전 던지기로 사본을 팝니다. 가격의 2배 또는 0입니다.", "每天一次，在转卖商处：用抛硬币卖出一张副本，双倍价格或一无所获。", "每天一次，在轉賣商處：用擲硬幣賣出一張副本，雙倍價格或一無所獲。" },
		{ "Heads, he pays twice its price; tails, he keeps it for nothing. Once a day.", "Pile, il paie deux fois son prix ; face, il le garde pour rien. Une fois par jour.", "Kopf: Er zahlt den doppelten Preis; Zahl: Er behält es umsonst. Einmal pro Tag.", "Cara, te paga el doble de su precio; cruz, se la queda por nada. Una vez al día.", "Cara, ele paga o dobro do preço; coroa, fica com ela de graça. Uma vez por dia.", "Орёл: он платит вдвое; решка: забирает даром. Раз в день.", "앞면이면 가격의 2배를 주고, 뒷면이면 공짜로 가져갑니다. 하루 1회.", "正面，他付双倍价钱；反面，他白拿。每天一次。", "正面，他付雙倍價錢；反面，他白拿。每天一次。" },
		{ "Heads: %s · tails: nothing", "Pile : %s · face : rien", "Kopf: %s · Zahl: nichts", "Cara: %s · cruz: nada", "Cara: %s · coroa: nada", "Орёл: %s · решка: ничего", "앞면: %s · 뒷면: 없음", "正面：%s · 反面：无", "正面：%s · 反面：無" },
		{ "Click again to toss the coin.", "Clique encore pour lancer la pièce.", "Klicke erneut, um die Münze zu werfen.", "Haz clic otra vez para lanzar la moneda.", "Clique de novo para jogar a moeda.", "Щёлкните ещё раз, чтобы подбросить монету.", "한 번 더 클릭하면 동전을 던집니다.", "再点击一次抛出硬币。", "再點擊一次擲出硬幣。" },
		{ "Click, then click again to toss the coin.", "Clique, puis clique encore pour lancer la pièce.", "Klicke und dann erneut, um die Münze zu werfen.", "Haz clic y luego otra vez para lanzar la moneda.", "Clique e depois clique de novo para jogar a moeda.", "Щёлкните, затем ещё раз, чтобы подбросить монету.", "클릭한 다음 한 번 더 클릭하면 동전을 던집니다.", "点击，然后再点击一次抛出硬币。", "點擊，然後再點擊一次擲出硬幣。" },
		{ "Coin Flip: heads! %s, sold for %s.", "Pile ou face : pile ! %s, vendu pour %s.", "Münzwurf: Kopf! %s, verkauft für %s.", "Cara o cruz: ¡cara! %s, vendida por %s.", "Cara ou Coroa: cara! %s, vendida por %s.", "Орёл или решка: орёл! %s продано за %s.", "동전 던지기: 앞면! %s, %s에 판매.", "抛硬币：正面！%s以%s卖出。", "擲硬幣：正面！%s以%s賣出。" },
		{ "Coin Flip: tails... %s leaves for nothing.", "Pile ou face : face... %s part pour rien.", "Münzwurf: Zahl... %s geht für nichts weg.", "Cara o cruz: cruz... %s se va por nada.", "Cara ou Coroa: coroa... %s se vai por nada.", "Орёл или решка: решка... %s уходит даром.", "동전 던지기: 뒷면... %s, 공짜로 넘어갑니다.", "抛硬币：反面……%s白白送出。", "擲硬幣：反面……%s白白送出。" },
		{ "Heads! %s: %s.", "Pile ! %s : %s.", "Kopf! %s: %s.", "¡Cara! %s: %s.", "Cara! %s: %s.", "Орёл! %s: %s.", "앞면! %s: %s.", "正面！%s：%s。", "正面！%s：%s。" },
		{ "Tails... %s: he keeps it for nothing.", "Face... %s : il le garde pour rien.", "Zahl... %s: Er behält es umsonst.", "Cruz... %s: se la queda por nada.", "Coroa... %s: ele fica com ela de graça.", "Решка... %s: он забирает даром.", "뒷면... %s: 공짜로 가져갔습니다.", "反面……%s：他白拿了。", "反面……%s：他白拿了。" },
		{ "The coin of the day is tossed.", "La pièce du jour est lancée.", "Die Münze des Tages ist geworfen.", "La moneda del día ya se lanzó.", "A moeda do dia já foi jogada.", "Монета дня уже подброшена.", "오늘의 동전은 이미 던졌습니다.", "今天的硬币已经抛过了。", "今天的硬幣已經擲過了。" },
		{ "No copy he takes: nothing to bet.", "Aucun exemplaire qu'il prenne : rien à parier.", "Kein Exemplar, das er nimmt: nichts zu setzen.", "Ninguna copia que acepte: nada que apostar.", "Nenhuma cópia que ele aceite: nada para apostar.", "Нет экземпляров, которые он берёт: ставить нечего.", "재판매상이 받는 사본이 없습니다: 걸 것이 없습니다.", "没有他收的副本：无可下注。", "沒有他收的副本：無可下注。" },
		{ "\"Feeling lucky? Under my counter, a little game or two. The house always keeps a little.\"", "« Tu te sens chanceux ? Sous mon comptoir, un petit jeu ou deux. La maison garde toujours un peu. »", "„Glück gehabt heute? Unter meiner Theke ein, zwei kleine Spiele. Das Haus behält immer ein wenig.“", "«¿Te sientes con suerte? Bajo mi mostrador, un jueguito o dos. La casa siempre se queda un poco.»", "“Está com sorte? Sob o meu balcão, um joguinho ou dois. A casa sempre fica com um pouco.”", "«Чувствуете удачу? Из-под прилавка: пара маленьких игр. Заведение всегда оставляет себе немного.»", "\"운이 좋은 것 같아? 카운터 밑에 작은 게임이 한두 개 있지. 하우스는 늘 조금 챙기고.\"", "“觉得手气不错？柜台下有一两个小游戏。庄家总会抽一点。”", "「覺得手氣不錯？櫃檯底下有一兩個小遊戲。莊家總會抽一點。」" },
		{ "The talents of the Gambler: Mystery Box, Coin Flip.", "Les talents du Flambeur : Boîte mystère, Pile ou face.", "Die Talente des Glücksspielers: Wundertüte, Münzwurf.", "Los talentos del Apostador: Caja misteriosa, Cara o cruz.", "Os talentos do Apostador: Caixa Misteriosa, Cara ou Coroa.", "Таланты азартного игрока: «Таинственная коробка», «Орёл или решка».", "도박사의 특성: 미스터리 상자, 동전 던지기.", "赌徒的天赋：神秘盒子、抛硬币。", "賭徒的天賦：神秘盒子、擲硬幣。" },
		{ "%s: at a reseller (a vendor of general goods or of trade supplies), the tab Under the counter of his window.", "%s : chez un revendeur (un marchand de fournitures générales ou d'artisanat), l'onglet Sous le comptoir de sa fenêtre.", "%s: bei einem Wiederverkäufer (ein Gemischtwaren- oder Handwerkswarenhändler), der Reiter Unter der Theke seines Fensters.", "%s: en un revendedor (un vendedor de suministros generales o de comercio), la pestaña Bajo el mostrador de su ventana.", "%s: num revendedor (um vendedor de mercadorias gerais ou de suprimentos comerciais), a aba Sob o balcão da janela dele.", "«%s»: у перекупщика (торговца товарами или ремесленными принадлежностями), вкладка «Из-под прилавка» его окна.", "%s: 재판매상(잡화 상인 또는 직업용품 상인) 창의 카운터 밑 탭.", "%s：在转卖商处（杂货商或商业用品商），其窗口的“柜台下”标签页。", "%s：在轉賣商處（雜貨商或商業用品商），其視窗的「櫃檯底下」分頁。" },
		{ "Double Win", "Double gain", "Doppelgewinn", "Doble premio", "Vitória Dupla", "Двойной выигрыш", "이중 승리", "双重胜利", "雙重勝利" },
		{ "Double or Nothing won: a %s chance to win a second time, two more cards again.", "Quitte ou double gagné : %s de chances de gagner une seconde fois, deux cartes de plus encore.", "Doppelt oder nichts gewonnen: eine Chance von %s, ein zweites Mal zu gewinnen, wieder zwei Karten mehr.", "Doble o nada ganado: un %s de probabilidad de ganar una segunda vez, otras dos cartas más.", "Dobro ou Nada vencido: %s de chance de vencer uma segunda vez, mais duas cartas de novo.", "«Всё или ничего» выиграно: с шансом %s вы выигрываете второй раз, ещё две карты сверху.", "모 아니면 도 승리 시: %s 확률로 한 번 더 이겨 카드 2장을 또 받습니다.", "翻倍或归零获胜时：有%s的几率再赢一次，再多两张卡牌。", "雙倍或歸零獲勝時：有%s的機率再贏一次，再多兩張卡牌。" },
		{ "Expert's Wager", "Pari de l'expert", "Wette des Experten", "Apuesta del experto", "Aposta do Especialista", "Пари эксперта", "감정사의 내기", "鉴定师的赌注", "鑑定師的賭注" },
		{ "Before an appraisal, bet on its grade: 8 or better, it costs you nothing; under 8, it costs you twice its price.", "Avant une expertise, parie sur sa note : 8 ou mieux, elle ne te coûte rien ; sous 8, elle te coûte deux fois son prix.", "Wette vor einer Begutachtung auf ihre Note: 8 oder besser, sie kostet dich nichts; unter 8 kostet sie dich das Doppelte.", "Antes de una tasación, apuesta por su nota: 8 o más, no te cuesta nada; menos de 8, te cuesta el doble de su precio.", "Antes de uma avaliação, aposte na nota dela: 8 ou mais, não lhe custa nada; abaixo de 8, custa o dobro do preço.", "Перед оценкой сделайте ставку на её балл: 8 или выше, и она бесплатна; ниже 8, и она стоит вдвое дороже.", "감정 전에 등급에 내기를 겁니다: 8 이상이면 무료, 8 미만이면 가격의 2배를 냅니다.", "鉴定之前，赌它的评分：8 分或更高，鉴定免费；低于 8 分，鉴定费翻倍。", "鑑定之前，賭它的評分：8 分或更高，鑑定免費；低於 8 分，鑑定費加倍。" },
		{ "Wager", "Parier", "Wetten", "Apostar", "Apostar", "Пари", "내기", "下注", "下注" },
		{ "Wager: 8 or better, this appraisal costs you nothing; under 8, twice its price.", "Pari : 8 ou mieux, cette expertise ne te coûte rien ; sous 8, deux fois son prix.", "Wette: 8 oder besser, diese Begutachtung kostet dich nichts; unter 8 das Doppelte.", "Apuesta: 8 o más, esta tasación no te cuesta nada; menos de 8, el doble de su precio.", "Aposta: 8 ou mais, esta avaliação não lhe custa nada; abaixo de 8, o dobro do preço.", "Пари: 8 или выше, эта оценка бесплатна; ниже 8, вдвое дороже.", "내기: 8 이상이면 이번 감정은 무료, 8 미만이면 가격의 2배입니다.", "赌注：8 分或更高，本次鉴定免费；低于 8 分，鉴定费翻倍。", "賭注：8 分或更高，本次鑑定免費；低於 8 分，鑑定費加倍。" },
		{ "Armed: your next appraisal is a wager. Click: take it back.", "Armé : ta prochaine expertise est un pari. Clic : le reprendre.", "Gesetzt: Deine nächste Begutachtung ist eine Wette. Klick: zurücknehmen.", "En juego: tu próxima tasación es una apuesta. Clic: retirarla.", "Aposta feita: sua próxima avaliação é uma aposta. Clique: retirar.", "На кону: ваша следующая оценка будет пари. Щелчок: отменить.", "베팅됨: 다음 감정은 내기입니다. 클릭: 취소.", "已押注：你的下一次鉴定是一场赌注。点击：收回。", "已押注：你的下一次鑑定是一場賭注。點擊：收回。" },
		{ "A wager needs twice the price of the appraisal in your purse.", "Un pari demande deux fois le prix de l'expertise dans ta bourse.", "Eine Wette braucht den doppelten Preis der Begutachtung in deiner Börse.", "Una apuesta necesita el doble del precio de la tasación en tu bolsa.", "Uma aposta exige o dobro do preço da avaliação na sua bolsa.", "Для пари нужна сумма вдвое больше цены оценки.", "내기를 하려면 감정 가격의 2배가 지갑에 있어야 합니다.", "下注需要你钱包里有两倍的鉴定价格。", "下注需要你錢包裡有兩倍的鑑定價格。" },
		{ "Click: bet on the grade of this appraisal.", "Clic : parier sur la note de cette expertise.", "Klick: auf die Note dieser Begutachtung wetten.", "Clic: apostar por la nota de esta tasación.", "Clique: apostar na nota desta avaliação.", "Щелчок: поставить на балл этой оценки.", "클릭: 이번 감정 등급에 내기를 겁니다.", "点击：为本次鉴定的评分下注。", "點擊：為本次鑑定的評分下注。" },
		{ "Expert's Wager: your next appraisal is a wager.", "Pari de l'expert : ta prochaine expertise est un pari.", "Wette des Experten: Deine nächste Begutachtung ist eine Wette.", "Apuesta del experto: tu próxima tasación es una apuesta.", "Aposta do Especialista: sua próxima avaliação é uma aposta.", "Пари эксперта: ваша следующая оценка будет пари.", "감정사의 내기: 다음 감정은 내기입니다.", "鉴定师的赌注：你的下一次鉴定是一场赌注。", "鑑定師的賭注：你的下一次鑑定是一場賭注。" },
		{ "Expert's Wager: the wager is taken back.", "Pari de l'expert : le pari est repris.", "Wette des Experten: Die Wette wird zurückgenommen.", "Apuesta del experto: retiras la apuesta.", "Aposta do Especialista: a aposta foi retirada.", "Пари эксперта: пари отменено.", "감정사의 내기: 내기를 취소했습니다.", "鉴定师的赌注：已收回赌注。", "鑑定師的賭注：已收回賭注。" },
		{ "Expert's Wager won: %s given back.", "Pari de l'expert gagné : %s rendus.", "Wette des Experten gewonnen: %s zurückerstattet.", "Apuesta del experto ganada: te devuelven %s.", "Aposta do Especialista vencida: %s devolvidos.", "Пари эксперта выиграно: %s возвращено.", "감정사의 내기 승리: %s 돌려받았습니다.", "鉴定师的赌注获胜：退还 %s。", "鑑定師的賭注獲勝：退還 %s。" },
		{ "Expert's Wager lost: %s paid a second time.", "Pari de l'expert perdu : %s payés une seconde fois.", "Wette des Experten verloren: %s ein zweites Mal bezahlt.", "Apuesta del experto perdida: pagas %s una segunda vez.", "Aposta do Especialista perdida: %s pagos uma segunda vez.", "Пари эксперта проиграно: %s уплачено второй раз.", "감정사의 내기 패배: %s 한 번 더 지불했습니다.", "鉴定师的赌注失败：再次支付 %s。", "鑑定師的賭注失敗：再次支付 %s。" },
		{ "All In", "Tapis", "All-in", "Órdago", "All-in", "Ва-банк", "올인", "全押", "全押" },
		{ "Once a week, bet up to 10 %% of your rubies (50 000 at most): a 45 %% chance to double your stake, else you lose it.", "Une fois par semaine, mise jusqu'à 10 %% de tes rubis (50 000 au plus) : 45 %% de chances de doubler ta mise, sinon tu la perds.", "Einmal pro Woche setzt du bis zu 10 %% deiner Rubine (höchstens 50 000): eine Chance von 45 %%, deinen Einsatz zu verdoppeln, sonst verlierst du ihn.", "Una vez por semana, apuesta hasta el 10 %% de tus rubíes (50 000 como mucho): un 45 %% de probabilidad de doblar tu apuesta; si no, la pierdes.", "Uma vez por semana, aposte até 10 %% dos seus rubis (50 000 no máximo): 45 %% de chance de dobrar sua aposta, senão você a perde.", "Раз в неделю поставьте до 10 %% своих рубинов (не больше 50 000): с шансом 45 %% ставка удваивается, иначе вы её теряете.", "주 1회, 루비의 최대 10 %%(최대 50 000개)를 겁니다: 45 %% 확률로 건 금액이 2배가 되고, 아니면 잃습니다.", "每周一次，押上最多 10 %% 的红宝石（最多 50 000）：有 45 %% 的几率使赌注翻倍，否则输掉。", "每週一次，押上最多 10 %% 的紅寶石（最多 50 000）：有 45 %% 的機率使賭注加倍，否則輸掉。" },
		{ "Once a week, all in: up to a tenth of your rubies, 50 000 at most. 45 % to double your stake; else, it is lost.", "Une fois par semaine, tapis : jusqu'à un dixième de tes rubis, 50 000 au plus. 45 % de chances de doubler ta mise ; sinon, elle est perdue.", "Einmal pro Woche all-in: bis zu einem Zehntel deiner Rubine, höchstens 50 000. 45 %, deinen Einsatz zu verdoppeln; sonst ist er verloren.", "Una vez por semana, órdago: hasta una décima parte de tus rubíes, 50 000 como mucho. Un 45 % de doblar tu apuesta; si no, se pierde.", "Uma vez por semana, all-in: até um décimo dos seus rubis, 50 000 no máximo. 45 % de chance de dobrar sua aposta; senão, ela se perde.", "Раз в неделю ва-банк: до десятой части ваших рубинов, не больше 50 000. 45 %, что ставка удвоится; иначе она потеряна.", "주 1회 올인: 루비의 10분의 1까지, 최대 50 000개. 45 % 확률로 2배, 아니면 잃습니다.", "每周一次，全押：最多你红宝石的十分之一，最多 50 000。45 % 的几率使赌注翻倍；否则输掉。", "每週一次，全押：最多你紅寶石的十分之一，最多 50 000。45 % 的機率使賭注加倍；否則輸掉。" },
		{ "All in!", "Tapis !", "All-in!", "¡Órdago!", "All-in!", "Ва-банк!", "올인!", "全押！", "全押！" },
		{ "Not a ruby to bet.", "Pas un rubis à miser.", "Kein Rubin zum Setzen.", "Ni un rubí que apostar.", "Nenhum rubi para apostar.", "Ни одного рубина для ставки.", "걸 루비가 없습니다.", "没有可押的红宝石。", "沒有可押的紅寶石。" },
		{ "Won! Your stake doubled: %s.", "Gagné ! Ta mise doublée : %s.", "Gewonnen! Dein Einsatz verdoppelt: %s.", "¡Ganado! Tu apuesta doblada: %s.", "Vitória! Sua aposta dobrou: %s.", "Выигрыш! Ставка удвоена: %s.", "승리! 건 금액이 2배가 되었습니다: %s.", "赢了！赌注翻倍：%s。", "贏了！賭注加倍：%s。" },
		{ "Lost: %s stay with the house.", "Perdu : %s restent à la maison.", "Verloren: %s bleiben beim Haus.", "Perdido: %s se quedan con la casa.", "Perdeu: %s ficam com a casa.", "Проигрыш: %s остаются у заведения.", "패배: %s 하우스가 가져갔습니다.", "输了：%s归庄家。", "輸了：%s歸莊家。" },
		{ "All In: won! %s.", "Tapis : gagné ! %s.", "All-in: gewonnen! %s.", "Órdago: ¡ganado! %s.", "All-in: vitória! %s.", "Ва-банк: выигрыш! %s.", "올인: 승리! %s.", "全押：赢了！%s。", "全押：贏了！%s。" },
		{ "All In: lost, %s.", "Tapis : perdu, %s.", "All-in: verloren, %s.", "Órdago: perdido, %s.", "All-in: perdeu, %s.", "Ва-банк: проигрыш, %s.", "올인: 패배, %s.", "全押：输了，%s。", "全押：輸了，%s。" },
		{ "talent points", "points de talent", "Talentpunkte", "puntos de talento", "pontos de talento", "очков талантов", "특성 포인트", "天赋点", "天賦點" },
		{ "Your first talent point comes at collector level %d, then one more with each level.", "Ton premier point de talent arrive au niveau de collectionneur %d, puis un de plus à chaque niveau.", "Dein erster Talentpunkt kommt mit Sammlerstufe %d, dann einer mehr mit jeder Stufe.", "Tu primer punto de talento llega en el nivel de coleccionista %d, y luego uno más con cada nivel.", "Seu primeiro ponto de talento chega no nível de colecionador %d, depois mais um a cada nível.", "Первое очко таланта приходит на %d-м уровне коллекционера, затем ещё по одному с каждым уровнем.", "첫 특성 포인트는 수집가 레벨 %d에 얻고, 이후 레벨마다 하나씩 더 얻습니다.", "你的第一个天赋点在收藏家等级 %d 获得，之后每升一级再获得一点。", "你的第一個天賦點在收藏家等級 %d 獲得，之後每升一級再獲得一點。" },
		{ "Spend %d more talent points in %s to unlock a new row.", "Dépense %d points de talent de plus dans %s pour débloquer une nouvelle ligne.", "Gib %d weitere Talentpunkte in %s aus, um eine neue Reihe freizuschalten.", "Gasta %d puntos de talento más en %s para desbloquear una nueva fila.", "Gaste mais %d pontos de talento em %s para desbloquear uma nova fileira.", "Потратьте ещё %d очк. талантов в ветке «%s», чтобы открыть новый ряд.", "새 줄을 열려면 %d 특성 포인트를 %s에 더 쓰세요.", "再投入 %d 个天赋点到%s以解锁新的一行。", "再投入 %d 個天賦點到%s以解鎖新的一列。" },
		{ "Spend 1 more talent point in %s to unlock a new row.", "Dépense 1 point de talent de plus dans %s pour débloquer une nouvelle ligne.", "Gib 1 weiteren Talentpunkt in %s aus, um eine neue Reihe freizuschalten.", "Gasta 1 punto de talento más en %s para desbloquear una nueva fila.", "Gaste mais 1 ponto de talento em %s para desbloquear uma nova fileira.", "Потратьте ещё 1 очко таланта в ветке «%s», чтобы открыть новый ряд.", "새 줄을 열려면 특성 포인트 1개를 %s에 더 쓰세요.", "在%s中再投入 1 个天赋点以解锁新的一行。", "在%s中再投入 1 個天賦點以解鎖新的一列。" },
		{ "Every row of %s is unlocked.", "Toutes les lignes de %s sont débloquées.", "Alle Reihen von %s sind freigeschaltet.", "Todas las filas de %s están desbloqueadas.", "Todas as fileiras de %s estão desbloqueadas.", "Все ряды ветки «%s» открыты.", "%s의 모든 줄이 열렸습니다.", "%s的所有行都已解锁。", "%s的所有列都已解鎖。" },
		{ "%d points spent in this tree, of %d ranks", "%d points dépensés dans cet arbre, sur %d rangs", "%d Punkte in diesem Baum ausgegeben, von %d Rängen", "%d puntos gastados en este árbol, de %d rangos", "%d pontos gastos nesta árvore, de %d níveis", "Потрачено в этой ветке: %d очк. из %d рангов", "이 트리에 쓴 포인트 %d / 랭크 %d", "此天赋树已投入 %d 点，共 %d 级", "此天賦樹已投入 %d 點，共 %d 級" },
		{ "Requires %d points in %s talents.", "Nécessite %d points en talents %s.", "Benötigt %d Punkte in %s-Talenten.", "Requiere %d puntos en talentos de %s.", "Requer %d pontos em talentos de %s.", "Требуется %d очк. в талантах «%s».", "%d 포인트를 %s 특성에 써야 합니다.", "需要投入 %d 点到%s天赋。", "需要投入 %d 點到%s天賦。" },
		{ "Requires %d points in %s.", "Nécessite %d points dans %s.", "Benötigt %d Punkte in %s.", "Requiere %d puntos en %s.", "Requer %d pontos em %s.", "Требуется %d очк. в «%s».", "%d 포인트를 %s에 써야 합니다.", "需要投入 %d 点到%s。", "需要投入 %d 點到%s。" },
		{ "Requires 1 point in %s.", "Nécessite 1 point dans %s.", "Benötigt 1 Punkt in %s.", "Requiere 1 punto en %s.", "Requer 1 ponto em %s.", "Требуется 1 очко в «%s».", "포인트 1개를 %s에 써야 합니다.", "需要在%s中投入 1 点。", "需要在%s中投入 1 點。" },
		{ "Every point free again, to place anew in the three trees: paid in rubies.", "Chaque point de nouveau libre, à replacer dans les trois arbres : payé en rubis.", "Jeder Punkt wieder frei, neu in den drei Bäumen zu verteilen: bezahlt in Rubinen.", "Cada punto libre de nuevo, para colocarlo otra vez en los tres árboles: se paga en rubíes.", "Todos os pontos livres de novo, para distribuir outra vez nas três árvores: pago em rubis.", "Все очки снова свободны, их можно заново распределить по трём веткам: оплата рубинами.", "모든 포인트를 다시 비워 세 트리에 새로 배분합니다: 루비로 지불.", "所有天赋点重新释放，可在三棵天赋树中重新分配：以红宝石支付。", "所有天賦點重新釋放，可在三棵天賦樹中重新分配：以紅寶石支付。" },
		{ "Every point you applied is free again, to place anew in the three trees. It is paid in rubies, earned with your quests, your achievements and your levels. Its price doubles with each reconversion and comes down a step for each month without one.", "Chaque point que tu as appliqué est de nouveau libre, à replacer dans les trois arbres. Il se paie en rubis, gagnés avec tes quêtes, tes hauts faits et tes niveaux. Son prix double à chaque reconversion et redescend d'un cran par mois sans reconversion.", "Jeder Punkt, den du übernommen hast, wird wieder frei und kann neu in den drei Bäumen verteilt werden. Bezahlt wird in Rubinen, die du mit Quests, Erfolgen und Stufen verdienst. Der Preis verdoppelt sich mit jeder Umschulung und sinkt um eine Stufe für jeden Monat ohne eine.", "Cada punto que aplicaste queda libre de nuevo, para colocarlo otra vez en los tres árboles. Se paga en rubíes, ganados con tus misiones, tus logros y tus niveles. Su precio se dobla con cada reconversión y baja un escalón por cada mes sin una.", "Todos os pontos que você aplicou ficam livres de novo, para distribuir outra vez nas três árvores. É pago em rubis, ganhos com suas missões, conquistas e níveis. O preço dobra a cada requalificação e cai um degrau a cada mês sem nenhuma.", "Все применённые очки снова свободны, их можно заново распределить по трём веткам. Оплата рубинами, которые вы получаете за задания, достижения и уровни. Цена удваивается с каждой переквалификацией и снижается на ступень за каждый месяц без неё.", "적용한 모든 포인트를 다시 비워 세 트리에 새로 배분합니다. 퀘스트, 업적, 레벨로 얻는 루비로 지불합니다. 전직할 때마다 가격이 2배가 되고, 전직하지 않은 달마다 한 단계씩 내려갑니다.", "你已应用的所有天赋点重新释放，可在三棵天赋树中重新分配。以红宝石支付，红宝石来自任务、成就和等级。每次转职价格翻倍，每个月不转职则降低一档。", "你已套用的所有天賦點重新釋放，可在三棵天賦樹中重新分配。以紅寶石支付，紅寶石來自任務、成就和等級。每次轉職價格加倍，每個月不轉職則降低一檔。" },
		{ "After it: your %d points to place again, as you like.", "Ensuite : tes %d points à replacer, comme tu veux.", "Danach: deine %d Punkte neu zu verteilen, wie du willst.", "Después: tus %d puntos para colocar de nuevo, como quieras.", "Depois: seus %d pontos para distribuir de novo, como quiser.", "После этого: ваши %d очк. можно распределить заново, как угодно.", "그 후: %d 포인트를 원하는 대로 다시 배분합니다.", "之后：你的 %d 个天赋点可随意重新分配。", "之後：你的 %d 個天賦點可隨意重新分配。" },
		{ "Reconversion contract signed (%s): your %d points are free again.", "Contrat de reconversion signé (%s) : tes %d points sont de nouveau libres.", "Umschulungsvertrag unterschrieben (%s): Deine %d Punkte sind wieder frei.", "Contrato de reconversión firmado (%s): tus %d puntos vuelven a estar libres.", "Contrato de requalificação assinado (%s): seus %d pontos estão livres de novo.", "Договор переквалификации подписан (%s): ваши %d очк. снова свободны.", "전직 계약서 서명 (%s): %d 포인트가 다시 비었습니다.", "转职契约已签署（%s）：你的 %d 个天赋点已重新释放。", "轉職契約已簽署（%s）：你的 %d 個天賦點已重新釋放。" },
		{ "Level %d: your first talent point, to place in the three trees (/curator talents).", "Niveau %d : ton premier point de talent, à placer dans les trois arbres (/curator talents).", "Stufe %d: dein erster Talentpunkt, in den drei Bäumen zu verteilen (/curator talents).", "Nivel %d: tu primer punto de talento, para asignar en los tres árboles (/curator talents).", "Nível %d: seu primeiro ponto de talento, para distribuir nas três árvores (/curator talents).", "Уровень %d: ваше первое очко таланта, его можно вложить в три ветки (/curator talents).", "레벨 %d: 첫 특성 포인트를 세 트리에 배분하세요 (/curator talents).", "等级 %d：你的第一个天赋点，可分配到三棵天赋树（/curator talents）。", "等級 %d：你的第一個天賦點，可分配到三棵天賦樹（/curator talents）。" },
		{ "The talents are new: three trees used at the same time, as in the game. Your %d points are free again: place them as you like (/curator talents).", "Les talents sont nouveaux : trois arbres utilisés en même temps, comme dans le jeu. Tes %d points sont de nouveau libres : place-les comme tu veux (/curator talents).", "Die Talente sind neu: drei Bäume gleichzeitig, wie im Spiel. Deine %d Punkte sind wieder frei: Verteile sie, wie du willst (/curator talents).", "Los talentos son nuevos: tres árboles a la vez, como en el juego. Tus %d puntos vuelven a estar libres: colócalos como quieras (/curator talents).", "Os talentos são novos: três árvores usadas ao mesmo tempo, como no jogo. Seus %d pontos estão livres de novo: distribua-os como quiser (/curator talents).", "Таланты обновлены: три ветки одновременно, как в игре. Ваши %d очк. снова свободны: распределите их как угодно (/curator talents).", "특성이 새로워졌습니다: 게임처럼 세 트리를 동시에 사용합니다. %d 포인트가 다시 비었으니 원하는 대로 배분하세요 (/curator talents).", "天赋已全新改版：三棵天赋树同时使用，与游戏一致。你的 %d 个天赋点已重新释放：随意分配吧（/curator talents）。", "天賦已全新改版：三棵天賦樹同時使用，與遊戲一致。你的 %d 個天賦點已重新釋放：隨意分配吧（/curator talents）。" },
		{ "Armed: your next booster of a zone is the bet.", "Armé : ton prochain booster de zone est le pari.", "Gesetzt: Dein nächster Zonen-Booster ist die Wette.", "En juego: tu próximo sobre de zona es la apuesta.", "Aposta feita: seu próximo pacote de zona está em jogo.", "На кону: ваш следующий бустер зоны.", "베팅됨: 다음 지역 부스터에 내기를 걸었습니다.", "已押注：你的下一个地区补充包就是赌注。", "已押注：你的下一個地區補充包就是賭注。" },
		{ "Gold Seeker", "Chercheur d'or", "Goldsucher", "Buscador de oro", "Garimpeiro", "Золотоискатель", "황금 탐색자", "淘金者", "淘金者" },
		{ "Gold Seeker#f", "Chercheuse d'or", "Goldsucherin", "Buscadora de oro", "Garimpeira", "Золотоискательница", "황금 탐색자", "淘金者", "淘金者" },
		{ "A booster earned during a Gold Rush, a summit of the Explorator.", "Un booster gagné pendant une Ruée vers l'or, un sommet de l'Explorateur.", "Ein Booster, verdient während eines Goldrauschs, ein Gipfel des Entdeckers.", "Un sobre ganado durante una Fiebre del oro, una cima del Explorador.", "Um pacote ganho durante uma Corrida do Ouro, um ápice do Explorador.", "Бустер, полученный во время «Золотой лихорадки», вершины Исследователя.", "골드 러시 중에 얻은 부스터, 탐험가의 정점.", "在淘金热期间获得的补充包，探险家的巅峰天赋。", "在淘金熱期間獲得的補充包，探險家的巔峰天賦。" },
		{ "A card from Terra Incognita, a talent of the Explorator.", "Une carte de Terra incognita, un talent de l'Explorateur.", "Eine Karte von Terra Incognita, einem Talent des Entdeckers.", "Una carta de Terra incognita, un talento del Explorador.", "Uma carta de Terra Incógnita, um talento do Explorador.", "Карта от «Терра инкогнита», таланта Исследователя.", "미지의 땅에서 얻은 카드, 탐험가의 특성.", "来自未知之地的卡牌，探险家的天赋。", "來自未知之地的卡牌，探險家的天賦。" },
		{ "A card or a booster of a dungeon from a Legendary Head, a summit of the Bounty Hunter.", "Une carte ou un booster de donjon d'une Tête légendaire, un sommet du Chasseur de primes.", "Eine Karte oder ein Dungeon-Booster von einem Kopfpreis der Legende, einem Gipfel des Kopfgeldjägers.", "Una carta o un sobre de mazmorra de una Cabeza legendaria, una cima del Cazarrecompensas.", "Uma carta ou um pacote de masmorra de uma Cabeça Lendária, um ápice do Caçador de recompensas.", "Карта или бустер подземелья от «Легендарной головы», вершины Охотника за головами.", "전설의 표적으로 얻은 카드나 던전 부스터, 현상금 사냥꾼의 정점.", "来自传说首级的卡牌或地下城补充包，赏金猎人的巅峰天赋。", "來自傳說首級的卡牌或地城補充包，賞金獵人的巔峰天賦。" },
		{ "A side bet", "Un pari annexe", "Eine Nebenwette", "Una apuesta paralela", "Uma aposta paralela", "Побочная ставка", "부가 내기", "边注", "邊注" },
		{ "Click: mark your target (a creature that has a card, or an enemy player).", "Clic : marque ta cible (une créature qui a une carte, ou un joueur ennemi).", "Klick: Markiere dein Ziel (eine Kreatur mit einer Karte oder einen feindlichen Spieler).", "Clic: marca tu objetivo (una criatura que tenga una carta, o un jugador enemigo).", "Clique: marque seu alvo (uma criatura que tenha uma carta, ou um jogador inimigo).", "Щелчок: отметить цель (существо с картой или вражеского игрока).", "클릭: 대상을 지정합니다(카드가 있는 생물 또는 적 플레이어).", "点击：标记你的目标（有卡牌的生物或敌对玩家）。", "點擊：標記你的目標（有卡牌的生物或敵對玩家）。" },
		{ "Click: bet 1 000 rubies on your next booster of a zone (click again: take the bet back).", "Clic : parie 1 000 rubis sur ton prochain booster de zone (clique encore : reprendre le pari).", "Klick: Setz 1 000 Rubine auf deinen nächsten Zonen-Booster (erneuter Klick: Wette zurücknehmen).", "Clic: apuesta 1 000 rubíes a tu próximo sobre de zona (otro clic: retirar la apuesta).", "Clique: aposte 1 000 rubis no seu próximo pacote de zona (clique de novo: retirar a aposta).", "Щелчок: поставить 1 000 рубинов на следующий бустер зоны (ещё щелчок: отменить ставку).", "클릭: 다음 지역 부스터에 루비 1 000개를 겁니다(다시 클릭: 내기 취소).", "点击：在下一个地区补充包上押注 1 000 红宝石（再次点击：收回赌注）。", "點擊：在下一個地區補充包上押注 1 000 紅寶石（再次點擊：收回賭注）。" },
		{ "Click: go all in.", "Clic : faire tapis.", "Klick: all-in gehen.", "Clic: ir de órdago.", "Clique: ir all-in.", "Щелчок: пойти ва-банк.", "클릭: 올인합니다.", "点击：全押。", "點擊：全押。" },
		{ "Click: bet on your next appraisal (click again: take the wager back).", "Clic : parie sur ta prochaine expertise (clique encore : reprendre le pari).", "Klick: Wette auf deine nächste Begutachtung (erneuter Klick: Wette zurücknehmen).", "Clic: apuesta por tu próxima tasación (otro clic: retirar la apuesta).", "Clique: aposte na sua próxima avaliação (clique de novo: retirar a aposta).", "Щелчок: поставить на следующую оценку (ещё щелчок: отменить пари).", "클릭: 다음 감정에 내기를 겁니다(다시 클릭: 내기 취소).", "点击：为你的下一次鉴定下注（再次点击：收回赌注）。", "點擊：為你的下一次鑑定下注（再次點擊：收回賭注）。" },
		{ "The talents of the Explorator and of the Bounty Hunter change these chances.", "Les talents de l'Explorateur et du Chasseur de primes changent ces chances.", "Die Talente des Entdeckers und des Kopfgeldjägers ändern diese Chancen.", "Los talentos del Explorador y del Cazarrecompensas cambian estas probabilidades.", "Os talentos do Explorador e do Caçador de recompensas mudam essas chances.", "Таланты Исследователя и Охотника за головами меняют эти шансы.", "탐험가와 현상금 사냥꾼 특성이 이 확률을 바꿉니다.", "探险家和赏金猎人的天赋会改变这些概率。", "探險家和賞金獵人的天賦會改變這些機率。" },
		{ "From level %d, each collector level gives a talent point to place in the three trees, used at the same time: the Explorator, the Bounty Hunter and the Gambler.", "Dès le niveau %d, chaque niveau de collectionneur donne un point de talent à placer dans les trois arbres, utilisés en même temps : l'Explorateur, le Chasseur de primes et le Flambeur.", "Ab Stufe %d gibt jede Sammlerstufe einen Talentpunkt für die drei Bäume, die gleichzeitig genutzt werden: Entdecker, Kopfgeldjäger und Glücksspieler.", "Desde el nivel %d, cada nivel de coleccionista da un punto de talento para los tres árboles, que se usan a la vez: el Explorador, el Cazarrecompensas y el Apostador.", "A partir do nível %d, cada nível de colecionador dá um ponto de talento para as três árvores, usadas ao mesmo tempo: o Explorador, o Caçador de recompensas e o Apostador.", "С %d-го уровня каждый уровень коллекционера даёт очко таланта для трёх веток, которые действуют одновременно: Исследователь, Охотник за головами и Азартный игрок.", "레벨 %d부터 수집가 레벨마다 특성 포인트를 하나씩 얻어 동시에 쓰는 세 트리에 배분합니다: 탐험가, 현상금 사냥꾼, 도박사.", "从等级 %d 起，每个收藏家等级给予一个天赋点，可分配到同时生效的三棵天赋树：探险家、赏金猎人和赌徒。", "從等級 %d 起，每個收藏家等級給予一個天賦點，可分配到同時生效的三棵天賦樹：探險家、賞金獵人和賭徒。" },
		{ "Talents: %d points, %d spent", "Talents : %d points, %d dépensés", "Talente: %d Punkte, %d ausgegeben", "Talentos: %d puntos, %d gastados", "Talentos: %d pontos, %d gastos", "Таланты: %d очк., потрачено %d", "특성: %d 포인트, %d 사용", "天赋：%d 点，已投入 %d 点", "天賦：%d 點，已投入 %d 點" },
		{ "No talent point yet: the first comes at collector level %d.", "Pas encore de point de talent : le premier arrive au niveau de collectionneur %d.", "Noch kein Talentpunkt: Der erste kommt mit Sammlerstufe %d.", "Todavía ningún punto de talento: el primero llega en el nivel de coleccionista %d.", "Ainda nenhum ponto de talento: o primeiro chega no nível de colecionador %d.", "Очков талантов пока нет: первое придёт на %d-м уровне коллекционера.", "아직 특성 포인트가 없습니다: 첫 포인트는 수집가 레벨 %d에 얻습니다.", "还没有天赋点：第一个在收藏家等级 %d 获得。", "還沒有天賦點：第一個在收藏家等級 %d 獲得。" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end

-- (1.15.1, his words of November 20: the thunderforged cards come no more, the titanforged ones at 2 %; the Jackpot
-- and the Necklace of Teeth titanforged; the masters of the shamans tell why: UI/Gossip.lua)
do
	local W = {
		{ "Get %d titanforged cards", "Obtiens %d cartes forgées par les Titans", "Erhalte %d titanengeschmiedete Karten", "Consigue %d cartas forjadas por los titanes", "Obtenha %d cartas forjadas pelos titãs", "Получите карты, выкованные титанами: %d", "티탄벼림 카드 %d장 획득", "获得 %d 张泰坦造物卡牌", "獲得 %d 張泰坦鑄造卡牌" },
		{ "Get a titanforged card", "Obtiens une carte forgée par les Titans", "Erhalte eine titanengeschmiedete Karte", "Consigue una carta forjada por los titanes", "Obtenha uma carta forjada pelos titãs", "Получите карту, выкованную титанами", "티탄벼림 카드 1장 획득", "获得一张泰坦造物卡牌", "獲得一張泰坦鑄造卡牌" },
		{ "When a legendary or mythic card comes out of your booster, a %s chance that the whole booster becomes titanforged.", "Quand une carte légendaire ou mythique sort de ton booster, %s de chances que tout le booster soit forgé par les Titans.", "Kommt eine legendäre oder mythische Karte aus deinem Booster, eine Chance von %s, dass der ganze Booster titanengeschmiedet wird.", "Cuando sale una carta legendaria o mítica de tu sobre, un %s de probabilidad de que todo el sobre se vuelva forjado por los titanes.", "Quando uma carta lendária ou mítica sai do seu pacote, %s de chance de o pacote inteiro ficar forjado pelos titãs.", "Когда из вашего бустера выпадает легендарная или мифическая карта, с шансом %s весь бустер становится выкованным титанами.", "부스터에서 전설 또는 신화 카드가 나오면 %s 확률로 부스터 전체가 티탄벼림이 됩니다.", "当你的补充包开出传说或神话卡牌时，有%s的几率使整个补充包成为泰坦造物。", "你的補充包開出傳說或神話卡牌時，有%s的機率使整個補充包都成為泰坦鑄造。" },
		{ "The cards found on bosses come titanforged %s of the time.", "Les cartes trouvées sur les boss sont forgées par les Titans dans %s des cas.", "Bei Bossen gefundene Karten sind in %s der Fälle titanengeschmiedet.", "Las cartas encontradas en jefes salen forjadas por los titanes en el %s de los casos.", "As cartas encontradas em chefes vêm forjadas pelos titãs em %s das vezes.", "Карты, найденные на боссах, с шансом %s оказываются выкованными титанами.", "우두머리에게서 찾은 카드가 %s 확률로 티탄벼림으로 나옵니다.", "在首领身上找到的卡牌有%s的几率成为泰坦造物。", "在首領身上找到的卡牌有%s的機率成為泰坦鑄造。" },
		{ "Two cards with a finish (titanforged, corrupted) in the same booster.", "Deux cartes à finition (Forgé par les Titans, Corrompue) dans le même booster.", "Zwei veredelte Karten (titanengeschmiedet, verderbt) im selben Booster.", "Dos cartas con acabado (forjada por los titanes, corrupta) en el mismo sobre.", "Duas cartas com acabamento (forjada pelos titãs, corrompida) no mesmo pacote.", "Две карты с отделкой (выкованная титанами, оскверненная) в одном бустере.", "한 부스터에 티탄벼림·타락 카드 2장.", "同一个补充包中出现两张特殊版本卡牌（泰坦造物、腐化）。", "同一個補充包中出現兩張特殊版本卡牌（泰坦鑄造、腐化）。" },
		{ "A legendary card or better with a finish (titanforged, corrupted), in a booster.", "Une carte légendaire ou mieux, à finition (Forgé par les Titans, Corrompue), dans un booster.", "Eine veredelte legendäre Karte oder besser (titanengeschmiedet, verderbt) in einem Booster.", "Una carta legendaria o mejor, con acabado (forjada por los titanes, corrupta), en un sobre.", "Uma carta lendária ou melhor, com acabamento (forjada pelos titãs, corrompida), em um pacote.", "Легендарная карта или лучше с отделкой (выкованная титанами, оскверненная) в бустере.", "부스터에서 티탄벼림·타락 전설 이상 카드.", "在补充包中获得特殊版本（泰坦造物、腐化）的传说或更好卡牌。", "在補充包中獲得特殊版本（泰坦鑄造、腐化）的傳說或更好卡牌。" },
		{ "Its finish, drawn as a case draws it: titanforged %s.", "Sa finition, tirée comme dans une caisse : Forgé par les Titans %s.", "Ihre Veredelung, gezogen wie in einer Kiste: titanengeschmiedet %s.", "Su acabado, sorteado como en una caja: forjada por los titanes %s.", "Seu acabamento, sorteado como numa caixa: forjada pelos titãs %s.", "Её отделка разыгрывается как в ящике: выкованная титанами %s.", "마감은 상자처럼 뽑힙니다: 티탄벼림 %s.", "其工艺与开箱相同抽取：泰坦造物 %s。", "其工藝與開箱相同抽取：泰坦鑄造 %s。" },
		{ "I can't find any thunderforged cards anymore. Why?", "Je ne trouve plus de cartes forgées par la Foudre. Pourquoi ?", "Ich finde keine donnergeschmiedeten Karten mehr. Warum?", "Ya no encuentro cartas forjadas por el trueno. ¿Por qué?", "Não encontro mais cartas forjadas pelo trovão. Por quê?", "Я больше не нахожу карт, выкованных громом. Почему?", "더 이상 천둥벼림 카드를 찾을 수가 없어요. 왜 그렇죠?", "我再也找不到雷霆铸造的卡牌了。为什么？", "我再也找不到雷霆鑄造的卡牌了。為什麼？" },
		{ "Ah, you felt it too. The spirits of the air have gone mad. In Silithus, the Twilight's Hammer keeps tormenting the elementals of the wind, and Prince Thunderaan is so angry that he has called back every bolt of his storms. The lightning still strikes the trees, the murlocs and the same poor gnome three times a week, but never a card any more. Keep your thunderforged cards safe: no more will come while the winds are angry. The titans, though, answer to no elemental: their cards come to you twice as often now.", "Ah, tu l'as senti aussi. Les esprits de l'air sont devenus fous. En Silithus, le Marteau du crépuscule ne cesse de tourmenter les élémentaires du vent, et le prince Thunderaan est si furieux qu'il a rappelé chaque éclair de ses orages. La foudre tombe toujours sur les arbres, sur les murlocs et sur le même pauvre gnome trois fois par semaine, mais plus jamais sur une carte. Garde bien tes cartes forgées par la Foudre : il n'en viendra plus tant que les vents seront en colère. Les titans, eux, ne répondent à aucun élémentaire : leurs cartes te viennent deux fois plus souvent désormais.", "Ah, du hast es also auch gespürt. Die Geister der Luft sind außer sich. In Silithus quält der Twilight-Hammer unablässig die Elementare des Windes, und Prinz Donneraan ist so zornig, dass er jeden Blitz seiner Stürme zurückgerufen hat. Der Blitz schlägt noch immer in Bäume, in Murlocs und dreimal die Woche in denselben armen Gnom ein, aber in keine Karte mehr. Hüte deine donnergeschmiedeten Karten gut: Solange die Winde zürnen, kommen keine neuen. Die Titanen dagegen gehorchen keinem Elementar: Ihre Karten kommen jetzt doppelt so oft zu dir.", "Ah, tú también lo has notado. Los espíritus del aire han enloquecido. En Silithus, el Martillo Crepuscular no deja de atormentar a los elementales del viento, y el Príncipe Thunderaan está tan furioso que ha retirado cada rayo de sus tormentas. Los rayos siguen cayendo sobre los árboles, sobre los múrlocs y sobre el mismo pobre gnomo tres veces por semana, pero ya nunca sobre una carta. Guarda bien tus cartas forjadas por el trueno: no llegarán más mientras los vientos sigan furiosos. Los titanes, en cambio, no obedecen a ningún elemental: sus cartas te llegan el doble de a menudo ahora.", "Ah, você também sentiu. Os espíritos do ar enlouqueceram. Em Silithus, o Martelo do Crepúsculo não para de atormentar os elementais do vento, e o Príncipe Trovejardus está tão furioso que chamou de volta cada raio de suas tempestades. Os raios ainda caem nas árvores, nos murlocs e no mesmo pobre gnomo três vezes por semana, mas nunca mais numa carta. Guarde bem suas cartas forjadas pelo trovão: não virão mais enquanto os ventos estiverem furiosos. Os titãs, por outro lado, não obedecem a elemental nenhum: as cartas deles chegam a você duas vezes mais agora.", "А, ты тоже это почувствовал. Духи воздуха обезумели. В Силитусе культ Сумеречного Молота без конца терзает элементалей ветра, и принц Громораан так разгневан, что отозвал каждую молнию своих бурь. Молнии всё так же бьют в деревья, в мурлоков и трижды в неделю в одного и того же бедного гнома, но больше никогда в карту. Береги свои карты, выкованные громом: пока ветра в гневе, новых не будет. А вот титаны не подчиняются ни одному элементалю: их карты теперь приходят к тебе вдвое чаще.", "아, 당신도 느꼈군요. 대기의 정령들이 미쳐 버렸습니다. 실리더스에서 황혼의 망치단이 바람의 정령들을 끊임없이 괴롭히는 바람에, 왕자 썬더란이 크게 노하여 자기 폭풍의 번개를 모두 거두어들였지요. 번개는 여전히 나무와 멀록, 그리고 일주일에 세 번씩 같은 불쌍한 노움에게 떨어지지만, 이제 카드에는 절대 떨어지지 않습니다. 가지고 있는 천둥벼림 카드는 잘 간직하세요. 바람이 노여워하는 동안에는 더 이상 오지 않을 겁니다. 하지만 티탄은 어떤 정령에게도 따르지 않지요. 이제 티탄벼림 카드가 두 배나 자주 찾아올 겁니다.", "啊，你也感觉到了。空气之灵都疯了。在希利苏斯，暮光之锤不停地折磨风之元素，桑德兰王子怒不可遏，收回了他风暴中的每一道闪电。闪电依然会劈中树木、鱼人，还有每周三次劈中同一个可怜的侏儒，但再也不会落在卡牌上了。好好保管你的雷霆铸造卡牌吧：只要风还在发怒，就不会再有新的了。至于泰坦，他们不听命于任何元素：如今泰坦造物卡牌来到你身边的次数是以前的两倍。", "啊，你也感覺到了。空氣之靈都瘋了。在希利蘇斯，暮光之錘不停地折磨風之元素，桑德蘭王子怒不可遏，收回了他風暴中的每一道閃電。閃電依然會劈中樹木、魚人，還有每週三次劈中同一個可憐的地精，但再也不會落在卡牌上了。好好保管你的雷霆鑄造卡牌吧：只要風還在發怒，就不會再有新的了。至於泰坦，他們不聽命於任何元素：如今泰坦鑄造卡牌來到你身邊的次數是以前的兩倍。" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
	-- (the displays of the boosters: their count, in German too)
	Add("deDE", { ["Displays: %d"] = "Displays: %d" })
	-- (the tabs of the inventory in short words, a line too long: UI/Inventory.lua, IU:PaintChips)
	local SHORT = {
		{ "Thunder", "Foudre", "Donner", "Trueno", "Trovão", "Гром", "천둥", "雷霆", "雷霆" },
		{ "Certified", "Certifié", "Beglaubigt", "Certificadas", "Certificadas", "Заверенные", "인증", "已认证", "已認證" },
	}
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(SHORT) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end

-- (1.15.1, his words of November 20, 1 h 54 and 1 h 59: the potions of experience of the masters of the alchemists,
-- Gifts.lua: ns.Potions; UI/Merchant.lua, UI/CaseInventory.lua, UI/Lodging.lua, UI/Rates.lua)
do
	local W = {
		{ "Minor Experience Potion", "Potion d'expérience mineure", "Schwacher Erfahrungstrank", "Poción de experiencia menor", "Poção de Experiência Menor", "Малое зелье опыта", "하급 경험치 물약", "初级经验药水", "初級經驗藥水" },
		{ "Major Experience Potion", "Potion d'expérience majeure", "Großer Erfahrungstrank", "Poción de experiencia mayor", "Poção de Experiência Maior", "Большое зелье опыта", "상급 경험치 물약", "特效经验药水", "特效經驗藥水" },
		{ "Infinite Experience Potion", "Potion d'expérience infinie", "Unendlicher Erfahrungstrank", "Poción de experiencia infinita", "Poção de Experiência Infinita", "Бесконечное зелье опыта", "무한의 경험치 물약", "无尽经验药水", "無盡經驗藥水" },
		{ "Minor Potion", "Potion mineure", "Schwacher Trank", "Poción menor", "Poção Menor", "Малое зелье", "하급 물약", "初级药水", "初級藥水" },
		{ "Major Potion", "Potion majeure", "Großer Trank", "Poción mayor", "Poção Maior", "Большое зелье", "상급 물약", "特效药水", "特效藥水" },
		{ "Infinite Potion", "Potion infinie", "Unendlicher Trank", "Poción infinita", "Poção Infinita", "Бесконечное зелье", "무한의 물약", "无尽药水", "無盡藥水" },
		{ "A more powerful spell is already active", "Un sort plus puissant est déjà actif", "Ein stärkerer Zauber ist bereits aktiv", "Ya hay activo un hechizo más poderoso", "Um feitiço mais poderoso já está ativo", "Уже действует более сильное заклинание", "더 강력한 주문이 이미 활성화되어 있습니다", "已经有一个更强大的法术在生效", "已經有一個更強大的法術在作用中" },
		{ "Your collector level is too low.", "Ton niveau de collectionneur est trop bas.", "Deine Sammlerstufe ist zu niedrig.", "Tu nivel de coleccionista es demasiado bajo.", "Seu nível de colecionador é baixo demais.", "Ваш уровень коллекционера слишком низок.", "수집가 레벨이 너무 낮습니다.", "你的收藏家等级太低。", "你的收藏家等級太低。" },
		{ "You can't carry any more of those items.", "Tu ne peux pas en porter davantage.", "Du kannst nicht mehr davon tragen.", "No puedes llevar más objetos de ese tipo.", "Você não pode carregar mais desses itens.", "Вы не можете нести больше таких предметов.", "그 아이템은 더 가질 수 없습니다.", "你无法携带更多此类物品。", "你無法攜帶更多此類物品。" },
		{ "Requires collector level %d", "Niveau de collectionneur %d requis", "Benötigt Sammlerstufe %d", "Requiere nivel de coleccionista %d", "Requer nível de colecionador %d", "Требуется уровень коллекционера: %d", "수집가 레벨 %d 필요", "需要收藏家等级 %d", "需要收藏家等級 %d" },
		{ "Use:", "Utiliser :", "Benutzen:", "Uso:", "Uso:", "Использование:", "사용 효과:", "使用：", "使用：" },
		{ "One potion at a time: the same one again starts its time over, a stronger one takes the place of a weaker one.", "Une potion à la fois : boire la même remet son temps au plein, une plus forte remplace une plus faible.", "Ein Trank zur Zeit: Derselbe noch einmal startet seine Zeit neu, ein stärkerer ersetzt einen schwächeren.", "Una poción a la vez: la misma otra vez reinicia su tiempo, una más fuerte sustituye a una más débil.", "Uma poção por vez: a mesma de novo reinicia o tempo dela, uma mais forte substitui uma mais fraca.", "Одно зелье за раз: то же самое снова начинает своё время заново, более сильное заменяет более слабое.", "물약은 한 번에 하나만: 같은 물약을 다시 마시면 시간이 처음부터 다시 시작되고, 더 강한 물약은 더 약한 물약을 대신합니다.", "一次只能有一种药水：再喝同一种会重新计时，更强的会取代更弱的。", "一次只能有一種藥水：再喝同一種會重新計時，更強的會取代更弱的。" },
		{ "Under way: %s, %s left.", "En cours : %s, encore %s.", "Aktiv: %s, noch %s.", "En curso: %s, quedan %s.", "Em andamento: %s, restam %s.", "Действует: %s, осталось %s.", "진행 중: %s, %s 남음.", "生效中：%s，剩余 %s。", "生效中：%s，剩餘 %s。" },
		{ "In your inventory: %d", "Dans ton inventaire : %d", "In deinem Inventar: %d", "En tu inventario: %d", "No seu inventário: %d", "В инвентаре: %d", "보관함에 %d개", "库存中：%d", "庫存中：%d" },
		{ "Bought: %s, for %s.", "Acheté : %s, pour %s.", "Gekauft: %s, für %s.", "Comprado: %s, por %s.", "Comprado: %s, por %s.", "Куплено: %s за %s.", "구매함: %s, %s.", "已购买：%s，花费 %s。", "已購買：%s，花費 %s。" },
		{ "Buy: %s, for %s?", "Acheter : %s, pour %s ?", "Kaufen: %s, für %s?", "¿Comprar: %s, por %s?", "Comprar: %s, por %s?", "Купить: %s за %s?", "구매: %s, %s?", "购买：%s，价格 %s？", "購買：%s，價格 %s？" },
		{ "Potions: %d", "Potions : %d", "Tränke: %d", "Pociones: %d", "Poções: %d", "Зелья: %d", "물약: %d", "药水：%d", "藥水：%d" },
		{ "Under way: %s", "En cours : %s", "Aktiv: %s", "En curso: %s", "Em andamento: %s", "Действует: %s", "진행 중: %s", "生效中：%s", "生效中：%s" },
		{ "Right click: drink it", "Clic droit : la boire", "Rechtsklick: trinken", "Clic derecho: bebértela", "Botão direito: bebê-la", "Правый щелчок: выпить", "오른쪽 클릭: 마시기", "右键：喝下", "右鍵：喝下" },
		{ "You have none left.", "Tu n'en as plus.", "Du hast keinen mehr.", "No te queda ninguna.", "Você não tem mais nenhuma.", "У вас их больше нет.", "남은 물약이 없습니다.", "你已经没有了。", "你已經沒有了。" },
		{ "Your main character drinks it: on a reroll, its time would wait.", "Ton personnage principal la boit : sur un reroll, son temps attendrait.", "Dein Hauptcharakter trinkt ihn: Auf einem Nebencharakter würde seine Zeit warten.", "Se la bebe tu personaje principal: en un secundario, su tiempo esperaría.", "Seu personagem principal a bebe: num secundário, o tempo dela ficaria em pausa.", "Его пьёт ваш основной персонаж: на твинке его время стояло бы на паузе.", "본캐릭터가 마십니다. 부캐릭터에서는 시간이 멈춰 있습니다.", "由你的主角色来喝：在小号上，它的时间会暂停。", "由你的主角色來喝：在分身上，它的時間會暫停。" },
		{ "Curator is closed.", "Curator est fermé.", "Curator ist geschlossen.", "Curator está cerrado.", "O Curator está fechado.", "Curator закрыт.", "Curator가 닫혀 있습니다.", "Curator 已关闭。", "Curator 已關閉。" },
		{ "A potion of a master of the alchemists.", "Une potion d'un maître des alchimistes.", "Ein Trank eines Alchemielehrers.", "Una poción de un instructor de alquimia.", "Uma poção de um instrutor de alquimia.", "Зелье наставника алхимиков.", "연금술 상급자의 물약입니다.", "炼金术训练师的药水。", "鍊金術訓練師的藥水。" },
		{ "The potion wears off", "La potion se dissipe", "Der Trank lässt nach", "La poción se disipa", "A poção se dissipa", "Действие зелья закончилось", "물약 효과가 끝났습니다", "药水效果消失了", "藥水效果消失了" },
		{ "A potion under way, counted above: %s (%s).", "Une potion en cours, comptée ci-dessus : %s (%s).", "Ein aktiver Trank, oben eingerechnet: %s (%s).", "Una poción en curso, contada arriba: %s (%s).", "Uma poção em andamento, contada acima: %s (%s).", "Действующее зелье, учтено выше: %s (%s).", "진행 중인 물약, 위에 반영됨: %s (%s).", "生效中的药水，已计入上方：%s（%s）。", "生效中的藥水，已計入上方：%s（%s）。" },
		{ "Your potion", "Ta potion", "Dein Trank", "Tu poción", "Sua poção", "Ваше зелье", "내 물약", "你的药水", "你的藥水" },
		{ "A potion of the alchemists", "Une potion des alchimistes", "Ein Trank der Alchemisten", "Una poción de los alquimistas", "Uma poção dos alquimistas", "Зелье алхимиков", "연금술사의 물약", "炼金术士的药水", "鍊金術士的藥水" },
		{ "%s: %s.", "%s : %s.", "%s: %s.", "%s: %s.", "%s: %s.", "%s: %s.", "%s: %s.", "%s：%s。", "%s：%s。" },
		-- (his words of November 20, 3 h 02: Better Than New, a feat of strength now, Restore.lua)
		-- (the window of the news of 1.15.1, UI/Mandatory.lua: the Thunderforged, the potions, the tabs, the fixes of November 20)
		{ "Thunderforged cards drop no more (yours stay yours), Titanforged ones twice as often: a master of the shamans knows why.", "Les cartes Forgé par la Foudre ne tombent plus (les tiennes restent à toi), les Forgé par les Titans deux fois plus souvent : un maître des chamans sait pourquoi.", "Donnergeschmiedete Karten fallen nicht mehr (deine bleiben dir), Titanengeschmiedete doppelt so oft: Ein Schamanenlehrer weiß, warum.", "Las cartas Forjadas por el trueno ya no caen (las tuyas siguen siendo tuyas), las Forjadas por los titanes el doble de a menudo: un instructor de chamanes sabe por qué.", "As cartas Forjadas pelo trovão não caem mais (as suas continuam suas), as Forjadas pelos titãs duas vezes mais: um instrutor de xamãs sabe por quê.", "Карты «Выкованная громом» больше не выпадают (ваши остаются у вас), «Выкованная титанами» выпадают вдвое чаще: наставник шаманов знает почему.", "천둥벼림 카드는 더 이상 나오지 않고(보유한 카드는 그대로), 티탄벼림 카드는 두 배로 자주 나옵니다. 이유는 주술사 상급자가 알고 있습니다.", "雷霆铸造卡牌不再掉落（已有的仍归你），泰坦造物的出现率翻倍：萨满训练师知道原因。", "雷霆鑄造卡牌不再掉落（已有的仍歸你），泰坦鑄造的出現率加倍：薩滿訓練師知道原因。" },
		{ "Potions of experience at the masters of the alchemists: up to +300 %.", "Des potions d'expérience chez les maîtres des alchimistes : jusqu'à +300 %.", "Erfahrungstränke bei den Alchemielehrern: bis zu +300 %.", "Pociones de experiencia en los instructores de alquimia: hasta +300 %.", "Poções de experiência com os instrutores de alquimia: até +300%.", "Зелья опыта у наставников алхимиков: до +300 %.", "연금술 상급자의 경험치 물약: 최대 +300%.", "炼金术训练师出售经验药水：最多 +300%。", "鍊金術訓練師販售經驗藥水：最多 +300%。" },
		{ "Inventory: a Boosters tab, and a tab each for the Titanforged and the Thunderforged cards.", "Inventaire : un onglet Boosters, et un onglet chacun pour les Forgé par les Titans et les Forgé par la Foudre.", "Inventar: ein Reiter Booster und je einer für die titanengeschmiedeten und die donnergeschmiedeten Karten.", "Inventario: una pestaña Sobres, y una pestaña para las Forjadas por los titanes y otra para las Forjadas por el trueno.", "Inventário: uma aba Pacotes, e uma aba para as Forjadas pelos titãs e outra para as Forjadas pelo trovão.", "Инвентарь: вкладка «Бустеры» и по вкладке для карт «Выкованная титанами» и «Выкованная громом».", "보관함: 부스터 탭, 그리고 티탄벼림 카드와 천둥벼림 카드 탭이 각각 생겼습니다.", "库存：新增补充包标签，泰坦造物与雷霆铸造卡牌各有一个标签。", "庫存：新增補充包分頁，泰坦鑄造與雷霆鑄造卡牌各有一個分頁。" },
		{ "Also fixed: the rest of the inns counts again after a logout in a city or an inn, and Dialogue UI no longer covers the window of the innkeepers.", "Corrigé aussi : le repos des auberges compte de nouveau après une déconnexion en ville ou dans une auberge, et Dialogue UI ne cache plus la fenêtre des aubergistes.", "Ebenfalls behoben: Die Erholung der Gasthäuser zählt wieder nach einem Ausloggen in einer Stadt oder einem Gasthaus, und Dialogue UI verdeckt das Fenster der Gastwirte nicht mehr.", "También corregido: el descanso de las posadas vuelve a contar al desconectarse en una ciudad o una posada, y Dialogue UI ya no tapa la ventana de los posaderos.", "Também corrigido: o descanso das estalagens volta a contar ao sair do jogo numa cidade ou estalagem, e o Dialogue UI não cobre mais a janela dos estalajadeiros.", "Также исправлено: отдых в тавернах снова засчитывается после выхода из игры в городе или таверне, а Dialogue UI больше не закрывает окно трактирщиков.", "추가 수정: 도시나 여관에서 접속을 종료하면 여관 휴식이 다시 적용되고, Dialogue UI가 더 이상 여관 주인 창을 가리지 않습니다.", "另外修复：在城市或旅店下线后，旅店休息重新计入；Dialogue UI 不再遮挡旅店老板的窗口。", "另外修正：在城市或旅店登出後，旅店休息重新計入；Dialogue UI 不再遮住旅店老闆的視窗。" },
		-- (his words of November 20, 11 h 58: the rewards to choose, an item of Everything in the inventory, UI/CaseInventory.lua)
		{ "Click: choose", "Clic : choisir", "Klick: wählen", "Clic: elegir", "Clique: escolher", "Щелчок: выбрать", "클릭: 선택", "点击：选择", "點擊：選擇" },
		{ "A restored copy appraised 10. Could only be earned before 1.15.1.", "Un exemplaire restauré expertisé 10. Ne pouvait s'obtenir qu'avant la 1.15.1.", "Ein restauriertes Exemplar mit 10 bewertet. Nur vor 1.15.1 erhältlich.", "Una copia restaurada tasada con un 10. Solo se podía conseguir antes de la 1.15.1.", "Uma cópia restaurada avaliada com 10. Só podia ser obtida antes da 1.15.1.", "Восстановленный экземпляр с оценкой 10. Это можно было получить только до версии 1.15.1.", "복원한 카드가 10점으로 감정됨. 1.15.1 이전에만 얻을 수 있었습니다.", "一张修复过的卡牌被鉴定为10分。只能在 1.15.1 之前获得。", "一張修復過的卡牌被鑑定為10分。只能在 1.15.1 之前獲得。" },
	}
	local AT = { frFR = 2, deDE = 3, esES = 4, esMX = 4, ptBR = 5, ruRU = 6, koKR = 7, zhCN = 8, zhTW = 9 }
	for locale, i in pairs(AT) do
		local words = {}
		for _, w in ipairs(W) do
			words[w[1]] = w[i]
		end
		Add(locale, words)
	end
end
