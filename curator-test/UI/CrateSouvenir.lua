-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local Ease = ns.Ease

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 23, 23 h 06: « Et l'ouverture c'est comme une caisse qu'on a déjà fait TROIS FOIS! »;
-- 23 h 14, a souvenir package of CS2 his model for its case) A souvenir package (Souvenirs.lua) opened as a case is: the
-- scene of the cases (UI/Crate.lua), its moves, its lights, its sounds, all of them.
-- * Its case: long and low, of black lacquer and gold, its latches at both ends, its handle on its top, the medallion
--   SOUVENIR on its front (UI/CrateBox.lua: the shape of CrateSouv1); it falls before the eye, turns in its light, and
--   goes in a blaze once it gave its card; another falls while a package of its month is left, else its ghost stays.
-- * Under it what it holds: its collections, a tile each, and the card of the streamer; never how many cards they hold
--   (his word: « sinon ça tuerait l'envie d'avoir des souvenir »).
-- * Opened without a key: its card drawn and kept first (Souvenirs.lua: SV:Open), the band then runs to it, blind (the
--   colours of the grades only; the consumer one, grey, under the industrial one: the rank -1 of the cases).
-- * Out of the band: the card of the souvenir (UI/Card.lua), large, titanforged, the date of its live on it; inspected as
--   any card (UI/Inspect.lua: ns.Viewer), the card of the streamer lenticular there.
-- * One month at a time (the oldest one first): the packages of that month, the next one opened.
-- * (November 24, 0 h 20) Its bonus rolled beside the card once it is out (SC:BonusRoll, below), its buttons after it.
-- * The test of the author (/curator test souvenir): a package of the collections of the month, nothing kept.
-- (1.15.6 had put an opening of its own in its place, rolls and no card; 28 November, his words: « Je veux que l'ouverture
-- soit comme avant avec le défilement! », « Chaque souvenir cases à une carte et un jet bonus »: this one again.)
-------------------------------------------------------------------------------
local CR = ns.CrateUI
local SC = {}
ns.SouvenirCrate = SC
SC.ART = "CrateSouv1"
-- (the default collections of a test: those of the Atelier, UI/Admin.lua: CO.SOUVENIR_KEYS)
SC.TEST_KEYS = "tanaris,paladin1,barrens,needles,burning"

-- the consumer grade of the souvenirs (Souvenirs.lua: SV.GRADES[1]), grey, under the industrial rank of the cases
-- (28 November, his words: « Common = Basic »)
CR.RANKS[-1] = { key = "consumer", label = "Basic", color = { 176 / 255, 195 / 255, 217 / 255 } }

local function SV()
	return ns.Souvenirs
end

-- The rank of the cases of a grade of the souvenirs (1 to 6: -1 to 4), and back.
local function TierOf(g)
	return math.max(1, math.min(6, tonumber(g) or 1)) - 2
end
SC.TierOf = TierOf

local function Hex(c)
	return string.format(("%02x%02x%02x"), math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

-- The options of the card of a souvenir as UI/Card.lua takes them: titanforged, its pattern, its grade and its live; (November
-- 24, 3 h 27, his word: « Il faut ajouter le float! (L'usure) sur ces cartes là aussi! ») its wear, as its condition gives
-- it (Souvenirs.lua: SV.WearOf; UI/Wear.lua draws it).
function SC.CardOpts(w)
	local sv = SV()
	return { owned = true, finish = "holo", pattern = w.pt, souvenir = { g = w.g, d = w.d }, wear = sv and sv.WearOf and sv.WearOf(w) or nil }
end

-------------------------------------------------------------------------------
-- The packages of a month
-------------------------------------------------------------------------------
-- The packages of a month waiting to be opened (all: nil), the oldest first.
function SC:Packs(month)
	local sv = SV()
	local out = {}
	for _, p in ipairs(sv and sv:Packs() or {}) do
		if not month or sv.Month(p.d) == month then
			out[CuratorOctoFull.Length(out) + 1] = p
		end
	end
	return out
end

-- The month of the oldest package waiting (nil: none).
function SC:FirstMonth()
	local sv = SV()
	local best
	for _, p in ipairs(sv and sv:Packs() or {}) do
		local m = sv.Month(p.d)
		if not best or m < best then
			best = m
		end
	end
	return best
end

-- The collections of a test: those the Atelier chose for this month (the news of the market say them: his words of
-- November 24, « depuis l'atelier j'ai bien mis les collections pour Novembre 2026 mais quand je fais /curator test
-- souvenir je vois une toute autre collection »), else those of the packages of this month, else those of the Atelier by
-- default. (One of them this version does not know: those it knows.)
function SC:TestKeys()
	local sv = SV()
	local now = sv.Month(sv.DayOf())
	local keys = sv.KnownOf(sv.AtelierWord(now))
	if keys then
		return keys
	end
	for _, p in ipairs(self:Packs(now)) do
		keys = sv.Recipe(p.c)
		if keys then
			return keys
		end
	end
	return sv.KnownOf(self.TEST_KEYS) or {}
end

-------------------------------------------------------------------------------
-- The card that comes out: a card of the souvenirs (UI/Card.lua) where the card of a case would be (UI/CrateCard.lua),
-- as large, doing what it does (its pick set, its light swept over it)
-------------------------------------------------------------------------------
local M = {}

function M:Set(pick)
	local w = (pick and pick.souv) or (CR.win and CR.win.souv)
	self.w = w
	local card = w and SV():CardOf(w)
	if card then
		self.card:SetCard(card, SC.CardOpts(w))
		self.card:ShowSide("front")
		self.card:Show()
	else
		self.card:Hide()
	end
end

function M:SetLive(on)
	self.live = on and true or false
	if on and self.card.Animate then
		self.card:Animate(self)
	end
end

function M:SetBack()
end

-- (titanforged as it comes: the light of the prism flashes over it, UI/Crate.lua: CR:PrismStrike)
function M:Flourish()
	local hot = self.card.hot
	if not hot then
		return
	end
	hot:SetVertexColor(1, 1, 1)
	ns.Tween(0.5, function(e)
		hot:SetAlpha(0.55 * (1 - e))
	end, function()
		hot:SetAlpha(0)
	end, Ease.outQuad, self)
end

-- (a band of light across it, from its top left to its bottom right)
function M:Sweep(dur)
	local c = self.card
	local g = c.Glare and c:Glare()
	if not g then
		return
	end
	local reach = (c.W + c.H) * 0.5
	ns.Tween(dur or 1.2, function(_, raw)
		local d = (-1 + 2 * raw) * reach
		g:ClearAllPoints()
		g:SetPoint("CENTER", c, "CENTER", d * 0.7071, -d * 0.7071)
		g:SetAlpha(math.sin(raw * math.pi) * 0.75)
	end, function()
		g:SetAlpha(0)
	end, Ease.linear, self)
end

-- A card of the souvenirs as wide as a card of a case (w points), held where that one is.
function SC.NewCard(parent, w)
	local h = w * 717 / 512
	local f = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(f, w, h)
	f.W, f.H = w, h
	f:SetFrameLevel(parent:GetFrameLevel() + 5)
	local cw, ch = ns.CARD_SIZES.huge[1], ns.CARD_SIZES.huge[2]
	local hold = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(hold, cw, ch)
	hold:SetScale(w / cw)
	hold:SetPoint("CENTER", f, "CENTER", 0, 0)
	hold:SetFrameLevel(f:GetFrameLevel() + 1)
	f.hold = hold
	local card = ns.NewCard(hold, "huge")
	card:SetPoint("CENTER", hold, "CENTER")
	card:EnableMouse(false)
	f.card = card
	for k, fn in pairs(M) do
		f[k] = fn
	end
	-- (a click on it inspects it, as on the card of a case; 1.15.5, a shift-click puts it in the chat, the very card that
	-- came out: never the card of a test, nothing kept of it)
	f:EnableMouse(true)
	CuratorOctoFull.SetScript(f, "OnMouseUp", function(self, button)
		local rv = CR.frame and CR.frame.reveal
		local K, sv, w = ns.Links, SV(), self.w
		if button == "LeftButton" and K and K.InsertSouv and K:Modified() then
			if w and sv and not w.test and (tonumber(w.i) or 0) > 0 then
				K:InsertSouv(sv:Card(w.i) or w)
			end
			return
		end
		if button == "LeftButton" and rv and rv.inspect:IsVisible() and rv.inspect:GetAlpha() > 0.5 then
			CR:Inspect(CR.win)
		end
	end)
	-- (alive: its lights, its foil)
	CuratorOctoFull.SetScript(f, "OnUpdate", function(self, elapsed)
		self.t = (self.t or 0) + elapsed
		if self.live and card.Tick then
			card:Tick(self.t)
		end
	end)
	f:Hide()
	return f
end

-------------------------------------------------------------------------------
-- The card of the streamer, lenticular (« Fait un effet holographique pour ma carte genre quand on la bouge on voit
-- différentes expressions de ma mascotte ! »): turned, held, it shows another of his six faces.
-------------------------------------------------------------------------------
SC.FACES = { "Neutre", "Triste", "Enerve", "Content", "Surpris", "Endormi" }
local REST_FACE = 4
local FACE_SPAN = 0.42

function SC.FaceAt(yaw, lean)
	local a = (yaw or 0) + (lean or 0) * 2.6
	local i = math.floor(a / FACE_SPAN + 0.5) + REST_FACE
	return math.max(1, math.min(CuratorOctoFull.Length(SC.FACES), i))
end

-- (each frame, a card held in the hand: UI/Inspect.lua)
function SC.Lenticular(c)
	if not (c and c.card and c.card.streamer and c.art and c.art.pic) then
		if c then
			c.svCard, c.svFace = nil, nil
		end
		return
	end
	if c.svCard ~= c.card then
		c.svCard, c.svFace = c.card, nil
	end
	local t = c.turn
	local I = ns.Inspect
	local yaw = t and ((t.yaw or 0) - ((I and I.Nearest) and I.Nearest(t.yaw or 0) or 0)) or 0
	local face = SC.FaceAt(yaw, t and t.hy or 0)
	if face ~= c.svFace then
		local first = c.svFace == nil
		c.svFace = face
		c.art.pic:SetTexture(MEDIA .. "SouvHudson" .. SC.FACES[face])
		if c.held and c.HeldSync then
			c:HeldSync()
		end
		if not first then
			ns.Play(1204)
		end
	end
end

-- A souvenir looked at closely, as any card (UI/Inspect.lua: ns.Viewer): its words, its grade, its live, (1.15.5) in its
-- case once appraised. onClose: then; owner: the short name of the player whose souvenir it is (shown in the chat, their
-- inventory: said under its words).
function SC:View(w, onClose, owner)
	local sv = SV()
	local card = sv and sv:CardOf(w)
	if not (card and ns.Viewer) then
		return false
	end
	-- (the lenticular card of the streamer in the hand of the viewer)
	local V = ns.Viewer
	local vf = V:Build()
	if not self.viewHooked then
		self.viewHooked = true
		CuratorOctoFull.HookScript(vf, "OnUpdate", function()
			if V.card then
				SC.Lenticular(V.card)
			end
		end)
	end
	local col = sv.GradeColor(w.g)
	local extra = string.format(L["Souvenir of the live of %s"], sv.DateText(w.d)) .. "  ·  " .. string.format(L["Collection: %s"], sv.CollectionName(w.s))
	return V:Open({ card = card, opts = self.CardOpts(w), slab = sv.Appraised(w) and sv:LabelOf(w) or nil, name = sv:Name(w), nameColor = col,
		line = sv.GradeName(w.g) .. "  ·  " .. L["Titanforged"] .. "  ·  " .. string.format(L["Pattern No. %s"], w.pt or "?"),
		lineColor = { 0.86, 0.84, 0.8 }, extra = extra, color = col, onClose = onClose, owner = owner })
end

-------------------------------------------------------------------------------
-- The scene of the cases, for a souvenir package
-------------------------------------------------------------------------------
-- Why a package cannot be opened now, said under the buttons.
SC.WHY = {
	none = "No souvenir package of this month left to open.",
	-- (November 24, 3 h 27: no contract of the souvenirs any more: traded or sold, some make room)
	full = "Your souvenirs are full: trade or sell some before you open another package.",
	version = "This package holds a collection this version does not know: update Curator.",
	damaged = "This package holds a collection this version does not know: update Curator.",
	closed = "Curator is closed: no case can be opened.",
}

-- The scene in the mode of the souvenirs (st: { month, test, keys, force, streamer, day }): the card of the reveal, its
-- words, its buttons.
function SC:Enter(st)
	local f = CR:Build()
	CR.souv = st
	CR.real, CR.edition, CR.souvPending = nil, nil, nil
	if not self.hooked then
		self.hooked = true
		-- (the scene closed: the scene of the cases as it was, after what it says as it closes, CR:Told)
		CuratorOctoFull.HookScript(f, "OnHide", function()
			SC:Leave()
		end)
	end
	local rv = f.reveal
	if not self.card then
		self.card = SC.NewCard(rv, CR.CARD_W)
	end
	if rv.card ~= self.card then
		self.crateCard = rv.card
		rv.card:Hide()
		rv.card = self.card
	end
	self.card:Show()
	f.panel.head:SetText(L["Contains a card of one of these collections:"])
	f.key:Hide()
	f.less:Hide()
	f.more:Hide()
end

function SC:Leave()
	if not CR.souv then
		return
	end
	self:BonusStop()
	CR.souv, CR.souvPending = nil, nil
	local f = CR.frame
	if not f then
		return
	end
	local rv = f.reveal
	if self.crateCard and rv.card == self.card then
		self.card:Hide()
		self.card.live = false
		rv.card = self.crateCard
		rv.card:Show()
	end
	f.panel.head:SetText(L["Contains one of the following:"])
	f.less:Show()
	f.more:Show()
	-- (the case of always again: its art and its shape set by the next case shown, CR:MakeCase)
end

-- The case of the souvenirs and what it holds: its collections (those of the next package of its month; a test, its own),
-- a tile each, the card of the streamer last.
function CR:SouvMake()
	local sv = SV()
	local st = self.souv
	local f = self.frame
	if f and f.case then
		f.case:SetArt(SC.ART)
	end
	self:Room(nil)
	self.own = nil
	if not st.test then
		local p = SC:Packs(st.month)[1]
		st.next = p
		st.keys = (p and sv.Recipe(p.c)) or st.keys or SC:TestKeys()
	end
	st.pools = sv.Pools(st.keys)
	local list = {}
	for _, k in ipairs(st.keys or {}) do
		list[CuratorOctoFull.Length(list) + 1] = { tier = -1, coll = k }
	end
	list[CuratorOctoFull.Length(list) + 1] = { tier = TierOf(sv.TOP), streamer = true }
	self.case, self.caseList = {}, list
	return list
end

-- Its words at the top: the package of its month, how many wait, the live of the next one.
function SC:Titles()
	local f = CR.frame
	local sv = SV()
	local st = CR.souv
	if not (f and st) then
		return
	end
	local p = st.next or { d = st.day or (st.month * 100 + 1) }
	f.title:SetText(sv.PackTitle(p))
	if st.test then
		f.sub:SetText(L["A preview of the opening: nothing is kept."])
		return
	end
	local n = CuratorOctoFull.Length(self:Packs(st.month))
	local words = string.format(L["Packages to open: %d"], n)
	if st.next then
		words = words .. "  ·  " .. string.format(L["The live of %s"], sv.DateText(st.next.d))
	end
	f.sub:SetText(words)
end

-- A package of the month of the oldest one waiting (month: that one, YYYYMM), for real: its case falls before the eye.
-- An opening that runs is left as it is.
function CR:ShowSouvenir(month)
	local sv = SV()
	if not sv then
		return
	end
	local f = self:Build()
	if f:IsShown() and self.souv and self.state and self.state ~= "case" then
		return
	end
	month = tonumber(month) or SC:FirstMonth() or sv.Month(sv.DayOf())
	self:Stop()
	self:CloseInspect(true)
	self:Told()
	f.key.armed = nil
	SC:Enter({ month = month })
	self.forced = nil
	self:SouvMake()
	self.scroll = 0
	f:Show()
	self:Layout()
	SC:Titles()
	self:ShowCase("fall")
	-- (no theme of a case of its own: the one that played goes quiet)
	self:Theme(true)
end

-- /curator test souvenir: a package of the collections of the month opened, nothing kept (grade: the grade of its card,
-- 1 to 6; streamer: the card of the streamer; bonus: the kind of its bonus, Souvenirs.lua: SV.BONUS).
function CR:TestSouvenir(grade, streamer, bonus)
	local sv = SV()
	if not sv then
		return
	end
	local f = self:Build()
	self:Stop()
	self:CloseInspect(true)
	self:Told()
	local day = sv.DayOf()
	SC:Enter({ test = true, keys = SC:TestKeys(), force = grade, streamer = streamer, bonus = bonus, month = sv.Month(day), day = day })
	self.forced = nil
	self:SouvMake()
	self.scroll = 0
	f:Show()
	self:Layout()
	SC:Titles()
	self:ShowCase("fall")
	self:Theme(true)
end

-- The words of the button under the card that came out: another package while one of its month is left.
function CR:SouvAgain()
	local st = self.souv
	if st and (st.test or CuratorOctoFull.Length(SC:Packs(st.month)) > 0) then
		return L["Open another package"]
	end
	return L["Back to the package"]
end

-- The note under the card that came out: its live, its collection.
function SC:Note(w)
	local sv = SV()
	return string.format(L["Souvenir of the live of %s"], sv.DateText(w.d)) .. "\n" .. string.format(L["Collection: %s"], sv.CollectionName(w.s))
		.. "  ·  " .. string.format(L["Pattern No. %s"], w.pt or "?")
end

-------------------------------------------------------------------------------
-- What the scene of the cases does, for a souvenir package (each of them as it was for a case)
-------------------------------------------------------------------------------
local base = {}
for _, k in ipairs({ "Roll", "Pick", "PickName", "PaintReal", "PaintCount", "IsGhost", "Told", "Open", "AtOnceCap", "Inspect",
	"Show", "Test", "Alone", "Reveal", "DressItem", "ItemTip", "ShowCase", "Stop" }) do
	base[k] = CR[k]
end
SC.base = base

-- A rank drawn as a package draws its grade (a grade its collections have no card of: the nearest under it, else over it).
function CR:Roll()
	local st = self.souv
	if not st then
		return base.Roll(self)
	end
	local sv = SV()
	local g = sv.Landing(st.pools or sv.Pools(st.keys), sv.DrawGrade()) or 1
	return TierOf(g)
end

-- A card of the band: its grade only (the band is blind); the one it stops on, the souvenir drawn.
function CR:Pick(tier, forced)
	if not self.souv then
		return base.Pick(self, tier, forced)
	end
	local f = forced or {}
	if f.souv and f.tier == tier then
		return { tier = tier, souv = f.souv }
	end
	return { tier = tier }
end

function CR:PickName(pick)
	if self.souv and pick and pick.souv then
		return SV():Name(pick.souv)
	end
	return base.PickName(self, pick)
end

-- (one package at a time)
function CR:AtOnceCap()
	if self.souv then
		return 1
	end
	return base.AtOnceCap(self)
end

-- Its ghost: no package of its month left (a test never).
function CR:IsGhost()
	local st = self.souv
	if st then
		return not st.test and CuratorOctoFull.Length(SC:Packs(st.month)) == 0
	end
	return base.IsGhost(self)
end

-- (the next package of its month: what it holds, the case shown again after one gave its card)
function CR:ShowCase(how)
	if self.souv and how == "vanish" then
		local before = CuratorOctoFull.Length((self.caseList or {}))
		self:SouvMake()
		if CuratorOctoFull.Length(self.caseList) ~= before then
			self:Layout()
		end
		SC:Titles()
	end
	return base.ShowCase(self, how)
end

-- What it can do now: the packages of its month, the souvenirs of the player, the button that opens one (no key); why
-- it cannot, under the buttons.
function CR:PaintReal(why)
	local st = self.souv
	if not st then
		return base.PaintReal(self, why)
	end
	local f = self.frame
	if not f then
		return
	end
	local sv = SV()
	f.key:Hide()
	f.less:Hide()
	f.more:Hide()
	f.buttons:SetWidth(396)
	f.panel.inspect:SetText(string.format(L["Your souvenirs: %d"], CuratorOctoFull.Length(sv:Won())))
	self:PlaceItems()
	local busy = self.state ~= nil and self.state ~= "case" and self.state ~= "shutting"
	local ok, lack = true, nil
	if not st.test then
		local p = SC:Packs(st.month)[1]
		if p then
			ok, lack = sv:CanOpen(p.i)
		else
			ok, lack = false, "none"
		end
	end
	CuratorOctoFull.SetEnabled(f.open, (ok and not busy) and true or false)
	local say = why or (not ok and lack) or nil
	local text
	if say == "reroll" and ns.Reroll then
		text = ns.Reroll:Why()
	elseif say == "guard" and ns.Guard then
		text = ns.Guard.SHORT
	elseif say and SC.WHY[say] then
		text = L[SC.WHY[say]]
	end
	if text then
		f.why:SetText(text)
		if why then
			f.why:SetTextColor(1, 0.45, 0.4)
		else
			f.why:SetTextColor(0.78, 0.74, 0.62)
		end
		f.why:Show()
	else
		f.why:Hide()
	end
	self:PaintCount()
end

function CR:PaintCount()
	base.PaintCount(self)
	local f = self.frame
	if self.souv and f and f.open then
		f.open:SetText(L["Open the package"])
	end
end

-- Opened: the next package of its month goes, its card drawn and kept (Souvenirs.lua) before anything is shown; the
-- band then runs to it, as a case. A test: its card drawn here, nothing kept.
function CR:Open()
	local st = self.souv
	if not st then
		return base.Open(self)
	end
	local f = self.frame
	if not (f and f:IsShown()) or self.state ~= "case" then
		return
	end
	local sv = SV()
	local w
	if st.test then
		if st.streamer then
			-- (28 November: the new card of the streamer, the Covert one: Souvenirs.lua, SV.HUDSON_SECRET)
			w = { i = 0, d = st.day, s = sv.HUDSON, e = sv.HUDSON_SECRET, g = sv.TOP, pt = math.random(1, (ns.Patterns and ns.Patterns.MAX) or 19683), test = true,
				bonus = sv.DrawBonus(st.bonus) }
		else
			w = sv.TestDraw(st.keys, st.force, st.day, st.bonus)
		end
		if not w then
			ns.Play(ns.SND.close)
			self:PaintReal("version")
			return
		end
	else
		local p = SC:Packs(st.month)[1]
		if not p then
			ns.Play(ns.SND.close)
			self:PaintReal("none")
			return
		end
		-- (as a case for real: the scene opening already as it is kept, so that what it tells paints nothing again)
		self.state = "opening"
		local why
		w, why = sv:Open(p.i)
		self.state = "case"
		if not w then
			ns.Play(ns.SND.close)
			self:PaintReal(why or "closed")
			return
		end
		self.souvPending = w
	end
	self.forced = { real = true, tier = TierOf(w.g), finish = "titan", pt = w.pt, souv = w }
	return base.Open(self)
end

-- The card that came out, said in the chat once (as it comes out, or as the scene closes before); its bonus once its roll
-- told it (SC:BonusTold), or at once when the scene is closing.
function CR:Told()
	local w = self.souvPending
	if w then
		self.souvPending = nil
		local sv = SV()
		local ink = sv.GradeColor(w.g)
		ns.Print(L["Out of the souvenir package: %s (%s, %s)."], "|cff" .. Hex(ink) .. sv:Name(w) .. "|r", sv.GradeName(w.g), L["Titanforged"])
		if w.bonus then
			SC.bonusPending = w.bonus
			if not (self.frame and self.frame:IsShown()) then
				SC:BonusSay()
			end
		end
	end
	return base.Told(self)
end

-- Out of the band: the card of the souvenir, its live and its collection under it; the consumer grade with the sound of
-- the commonest of the cases.
function CR:Reveal()
	local st = self.souv
	if not st then
		return base.Reveal(self)
	end
	local rv = self.frame.reveal
	if SC.card and rv.card ~= SC.card then
		SC:Enter(st)
	end
	SC:BonusStop()
	base.Reveal(self)
	local w = self.win and self.win.souv
	if w then
		rv.note:SetText(SC:Note(w))
		if (self.win.tier or 0) < 0 then
			ns.Play(ns.SND.reveal[2])
		end
	end
end

-- The card that came out looked at closely, as any card; the tiles of what it holds, their words only.
function CR:Inspect(pick)
	if self.souv and pick then
		if pick.souv then
			if not (self.state == "out" and pick == self.win) then
				return
			end
			local card = self.frame.reveal.card
			GameTooltip:Hide()
			card:Hide()
			SC:View(pick.souv, function()
				if CR.souv and CR.frame:IsShown() and CR.frame.reveal:IsShown() then
					card:Show()
				end
			end)
			return
		end
		if pick.coll or pick.streamer then
			return
		end
	end
	return base.Inspect(self, pick)
end

-- (another scene of the cases: the mode of the souvenirs left first)
function CR:Show(...)
	SC:Leave()
	return base.Show(self, unpack(arg, 1, arg.n))
end

function CR:Test(...)
	SC:Leave()
	return base.Test(self, unpack(arg, 1, arg.n))
end

function CR:Alone(...)
	SC:Leave()
	return base.Alone(self, unpack(arg, 1, arg.n))
end

-- (the scene stopped, closed: its bonus roll with it, said in the chat if it was not yet)
function CR:Stop(...)
	SC:BonusStop()
	return base.Stop(self, unpack(arg, 1, arg.n))
end

-------------------------------------------------------------------------------
-- What it holds: its collections, a tile each (the photo of the album, the room or the lid of the case), the card of the
-- streamer; how many souvenirs of each the player has
-------------------------------------------------------------------------------
-- The photo of a collection (its texture, its coordinates: twice as wide as tall).
function SC.Photo(key)
	local sv = SV()
	if key == sv.HUDSON then
		return MEDIA .. "SouvHudsonContent", 0, 1, 0.18, 0.68
	end
	local s = sv.Album(key)
	if s then
		return MEDIA .. (s.tile or s.studio or "StudioElwynn"), 0, 1, 0, 1
	end
	local def = ns.Crates and ns.Crates[key]
	local art = type(def) == "table" and def.art or nil
	if art and art.room then
		return MEDIA .. art.room, 0, 1, 0, 1
	end
	if art and art.box then
		return MEDIA .. ns.CaseTexture(art.box .. "Top"), 0, 1, 42 / 1024, 554 / 1024
	end
	return MEDIA .. "StudioElwynn", 0, 1, 0, 1
end

-- How many souvenirs of a collection the player has.
function SC:OwnedOf(key)
	local n = 0
	local sv = SV()
	for _, w in ipairs(sv:Won()) do
		-- (28 November: the streamer's, the new one, Covert, alone: the one of before is no more in a package)
		if w.s == key and (key ~= sv.HUDSON or w.e == sv.HUDSON_SECRET) then
			n = n + 1
		end
	end
	return n
end

local GOLD = { 1, 0.78, 0.26 }

-- (the words of a name under a tile: smaller to fit, UI/Skin.lua)
local function S_Fit(fs, text, w, size, least)
	ns.Skin.Fit(fs, text, w, size, least)
end

function CR:DressItem(it, pick)
	if not (self.souv and pick and (pick.coll or pick.streamer)) then
		return base.DressItem(self, it, pick)
	end
	local sv = SV()
	it.pick = pick
	local iw, ih = self.itemW, self.itemH
	CuratorOctoFull.SetSize(it, iw, ih)
	for _, k in ipairs({ "gold", "medal", "q", "blind", "pic", "icon", "ring", "halo", "arm" }) do
		if it[k] then
			it[k]:Hide()
		end
	end
	local key = pick.streamer and sv.HUDSON or pick.coll
	local col = pick.streamer and CR.RANKS[TierOf(sv.TOP)].color or GOLD
	-- (its photo, cut to the tile: the middle of it)
	local file, u0, u1, v0, v1 = SC.Photo(key)
	local k = (iw / ih) / 2
	local du = (u1 - u0) * (1 - math.min(1, k)) / 2
	it.art:SetTexture(file)
	it.art:SetTexCoord(u0 + du, u1 - du, v0, v1)
	CuratorOctoFull.SetDesaturated(it.art, false)
	it.art:SetAlpha(1)
	it.art:Show()
	it.light:Show()
	it.light:SetVertexColor(col[1], col[2], col[3], pick.streamer and 0.7 or 0.45)
	it.light:SetAlpha(1)
	CuratorOctoFull.ColorTexture(it.bar, col[1], col[2], col[3], 1)
	it.bar:SetHeight(math.max(3, math.floor(ih / 32)))
	it.name:SetWidth(iw)
	it.sub:SetWidth(iw)
	if pick.streamer then
		local ink = col
		it.name:SetTextColor(math.min(1, ink[1] + 0.1), ink[2] + 0.15, ink[3] + 0.15)
		S_Fit(it.name, L["Hudson, the streamer"], iw, 11, 8.5)
		S_Fit(it.sub, sv.GradeName(sv.TOP), iw, 10, 7.5)
	else
		it.name:SetTextColor(0.95, 0.95, 0.96)
		S_Fit(it.name, sv.CollectionName(key), iw, 11, 8.5)
		S_Fit(it.sub, sv.Album(key) and L["Album"] or L["Case"], iw, 10, 7.5)
	end
	local n = SC:OwnedOf(key)
	CuratorOctoFull.SetShown(it.badge, n > 0)
	if n > 0 then
		it.badge:SetText("x" .. ns.Num(n))
	end
	it:Show()
end

function CR:ItemTip(it)
	local pick = it.pick
	if not (self.souv and pick and (pick.coll or pick.streamer)) then
		return base.ItemTip(self, it)
	end
	local sv = SV()
	it.hl:Show()
	GameTooltip:SetOwner(it, "ANCHOR_TOP")
	if pick.streamer then
		local col = CR.RANKS[TierOf(sv.TOP)].color
		GameTooltip:AddLine(L["Hudson, the streamer"], col[1], col[2], col[3])
		GameTooltip:AddLine(sv.GradeName(sv.TOP), col[1], col[2], col[3])
		GameTooltip:AddLine(L["The card of the streamer, in every package: a lenticular card, his face changes as you turn it."], 1, 1, 1, true)
	else
		GameTooltip:AddLine(sv.CollectionName(pick.coll), GOLD[1], GOLD[2], GOLD[3])
		GameTooltip:AddLine(L["One of its cards can come out of this package: titanforged, the date of its live on it."], 1, 1, 1, true)
	end
	local n = SC:OwnedOf(pick.streamer and sv.HUDSON or pick.coll)
	GameTooltip:AddLine(" ")
	if n > 0 then
		GameTooltip:AddLine(string.format(L["Your souvenirs of it: %d"], n), 1, 0.86, 0.4)
	else
		GameTooltip:AddLine(L["No souvenir of it yet."], 0.6, 0.6, 0.64)
	end
	GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- (1.15.4, his words of November 24, 0 h 20: « quand le user ouvre le souvenir case à la fin quand il reçois la carte, y'a
-- un roll bonus ultra satisfaisant ») The bonus roll of a package (Souvenirs.lua: SV.BONUS, drawn and given with its
-- card), where its buttons would come once its card is out: beside the card, a reel of black lacquer and gold as its
-- case, its three bonuses in a column (the rubies, the buff of rubies, the buff of luck; inked as CS2 inks its chances,
-- the blue of the commonest, the pink, the gold of the rarest), that runs to the one drawn as the bonus roll of the game
-- does (its start, its whirr, its stop; a tick at each that passes the mark), slower and slower, stops on it and sets it
-- in its place; then what it gives counts up under it and bursts: the rubies with the coins of the loot and rubies
-- flying out, a buff of rubies with the chime of a reputation, the buff of luck with the toast of a legendary item and the
-- rays of the gold. A click on it: told at once. The buttons of the card come once it is told (UI/Crate.lua:
-- CR:HoldButtons, CR:ShowButtons). The sounds of the game only (his word).
-------------------------------------------------------------------------------
local BO = {}
SC.BO = BO
local BONUS_W, BONUS_H, BONUS_GAP = 250, 396, 44
local REEL_W, ROW_H, ROWS = 216, 64, 3
local REEL_TOP = 50
-- (the middle of its amount, from its top)
local AMOUNT_TOP = REEL_TOP + ROW_H * ROWS + 34
-- its times (seconds), and those of the quick opening: coming in, its run, set in its place, counted up (the rubies, a
-- buff), resting before the buttons
SC.BONUS_TIME = { come = 0.35, spin = 2.7, settle = 0.22, count = 1.5, countBuff = 0.9, rest = 0.45 }
SC.BONUS_FAST = { come = 0.2, spin = 1.15, settle = 0.14, count = 0.6, countBuff = 0.45, rest = 0.2 }
local GOLD_B, GOLD_DARK = { 1, 0.78, 0.26 }, { 0.6, 0.45, 0.16 }
-- the bonuses: their colour (their chance as CS2 inks it), their words
local BONUS_LOOK = {
	rubies = { color = { 75 / 255, 105 / 255, 1 }, name = "Rubies" },
	ruby = { color = { 211 / 255, 44 / 255, 230 / 255 }, name = "Ruby bonus" },
	luck = { color = { 1, 0.78, 0.26 }, name = "Luck bonus" },
}
SC.BONUS_LOOK = BONUS_LOOK
-- the sounds of the game: the bonus roll of the game (its start, its whirr, its stop), the tick of the band, the coins of
-- the loot, gems picked up, a box opened and its coins, the toast of an epic item, the chime of a reputation, the toast
-- of a legendary item
local SND_B = {
	start = { 31579, 7080 }, loop = { 31580 }, stop = { 31581, 1201 }, tick = { 856, 1115 }, coin = { 120 }, gem = { 1221 },
	claim = { 64329, 120 }, big = { 31578, 888 }, chime = { 8473, 1642 }, jackpot = { 63971, 31578, 888 },
}
SC.BONUS_SND = SND_B
-- (the rubies of a bonus from so many on: the toast of an epic item over the coins)
SC.BONUS_BIG = 50000

local function BText(parent, size, flags)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	ns.SetFont(fs, size, flags)
	fs:SetShadowOffset(1, -1)
	fs:SetShadowColor(0, 0, 0, 1)
	return fs
end

-- The picture of a bonus: the heap of rubies (the scratch card's), the icon of its buff (Gifts.lua: G.BOOST_ICON); the
-- icons of the game cut to their inside.
local function BonusIcon(tex, k)
	local G = ns.Gifts
	if k == "rubies" then
		tex:SetTexture(MEDIA .. "ScratchHeapRed")
		tex:SetTexCoord(0, 1, 0, 1)
	else
		tex:SetTexture((G and G.BOOST_ICON and G.BOOST_ICON[k]) or "Interface\\Icons\\INV_Misc_Gem_Ruby_02")
		tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	end
end

-- What a bonus can give, in its tile: from its least to its most.
local function BonusRange(k)
	for _, d in ipairs(SV().BONUS or {}) do
		if d.k == k then
			if d.n then
				return string.format(L["%s to %s"], ns.Num(d.n[1]), ns.Num(d.n[2]))
			end
			return string.format(L["%s to %s"], string.format(L["+%d%%"], d.p[1]), string.format(L["+%d%%"], d.p[2]))
		end
	end
	return ""
end

local function Edge(b, inset, size, c, a, sub)
	local t = {}
	for i = 1, 4 do
		t[i] = b:CreateTexture(nil, "BORDER", nil, sub)
		CuratorOctoFull.ColorTexture(t[i], c[1], c[2], c[3], a)
	end
	t[1]:SetPoint("TOPLEFT", inset, -inset)
	t[1]:SetPoint("TOPRIGHT", -inset, -inset)
	t[1]:SetHeight(size)
	t[2]:SetPoint("BOTTOMLEFT", inset, inset)
	t[2]:SetPoint("BOTTOMRIGHT", -inset, inset)
	t[2]:SetHeight(size)
	t[3]:SetPoint("TOPLEFT", inset, -inset)
	t[3]:SetPoint("BOTTOMLEFT", inset, inset)
	t[3]:SetWidth(size)
	t[4]:SetPoint("TOPRIGHT", -inset, -inset)
	t[4]:SetPoint("BOTTOMRIGHT", -inset, inset)
	t[4]:SetWidth(size)
end

local function Gem(parent, layer, sub, size)
	local g = parent:CreateTexture(nil, layer, nil, sub)
	CuratorOctoFull.ColorTexture(g, GOLD_B[1], GOLD_B[2], GOLD_B[3], 1)
	CuratorOctoFull.SetSize(g, size, size)
	CuratorOctoFull.SetRotation(g, math.pi / 4)
	return g
end

-- Its pieces, made once, over the reveal of the scene.
function SC:BonusBuild()
	if self.bonus then
		return self.bonus
	end
	local rv = CR.frame and CR.frame.reveal
	if not rv then
		return nil
	end
	local b = CreateFrame("Frame", nil, rv)
	CuratorOctoFull.SetSize(b, BONUS_W, BONUS_H)
	b:SetFrameLevel(rv:GetFrameLevel() + 46)
	b:EnableMouse(true)
	b:Hide()
	self.bonus = b
	-- its light behind it, in the colour of what it gave; the rays of the gold one
	b.glow = b:CreateTexture(nil, "BACKGROUND", nil, -3)
	b.glow:SetTexture(MEDIA .. "Glow")
	b.glow:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(b.glow, BONUS_W * 2.4, BONUS_H * 1.8)
	b.glow:SetPoint("CENTER")
	b.glow:SetAlpha(0)
	b.rays = b:CreateTexture(nil, "BACKGROUND", nil, -2)
	b.rays:SetTexture(MEDIA .. "Rays")
	b.rays:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(b.rays, BONUS_H * 1.7, BONUS_H * 1.7)
	b.rays:SetPoint("CENTER")
	b.rays:SetVertexColor(GOLD_B[1], GOLD_B[2], GOLD_B[3])
	b.rays:SetAlpha(0)
	-- its black lacquer, a breath of light on its top
	local bg = b:CreateTexture(nil, "BACKGROUND", nil, 0)
	bg:SetAllPoints()
	CuratorOctoFull.ColorTexture(bg, 0.024, 0.022, 0.03, 0.96)
	local sheen = b:CreateTexture(nil, "BACKGROUND", nil, 1)
	sheen:SetPoint("TOPLEFT", 3, -3)
	sheen:SetPoint("TOPRIGHT", -3, -3)
	sheen:SetHeight(math.floor(BONUS_H * 0.28))
	CuratorOctoFull.ColorTexture(sheen, 1, 0.92, 0.75, 0.04)
	-- its gold: its edge, a finer line inside it, a gem at each corner
	Edge(b, 0, 2, GOLD_B, 1, 0)
	Edge(b, 6, 1, GOLD_DARK, 0.9, 1)
	for _, pt in ipairs({ "TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" }) do
		Gem(b, "ARTWORK", 2, 9):SetPoint("CENTER", b, pt, 0, 0)
	end
	-- its title, a line of gold under it
	b.title = BText(b, 16, "OUTLINE")
	b.title:SetPoint("TOP", b, "TOP", 0, -15)
	b.title:SetTextColor(GOLD_B[1], GOLD_B[2], GOLD_B[3])
	b.title:SetText(L["Bonus roll"])
	local rule = b:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.ColorTexture(rule, GOLD_B[1], GOLD_B[2], GOLD_B[3], 0.5)
	CuratorOctoFull.SetSize(rule, BONUS_W - 80, 1)
	rule:SetPoint("TOP", b, "TOP", 0, -39)
	-- the reel: its window, its tiles running in it
	local reel = CreateFrame("Frame", nil, b)
	CuratorOctoFull.SetSize(reel, REEL_W, ROW_H * ROWS)
	reel:SetPoint("TOP", b, "TOP", 0, -REEL_TOP)
	reel:SetFrameLevel(b:GetFrameLevel() + 2)
	if reel.SetClipsChildren then
		CuratorOctoFull.SetClipsChildren(reel, true)
	end
	b.reel = reel
	local rbg = reel:CreateTexture(nil, "BACKGROUND")
	rbg:SetAllPoints()
	CuratorOctoFull.ColorTexture(rbg, 0, 0, 0, 0.92)
	b.tiles = {}
	for j = 1, 5 do
		local t = CreateFrame("Frame", nil, reel)
		CuratorOctoFull.SetSize(t, REEL_W - 12, ROW_H - 8)
		t:SetFrameLevel(reel:GetFrameLevel() + 1)
		t.bg = t:CreateTexture(nil, "BACKGROUND")
		t.bg:SetAllPoints()
		CuratorOctoFull.ColorTexture(t.bg, 0.085, 0.08, 0.095, 1)
		t.bar = t:CreateTexture(nil, "BORDER")
		t.bar:SetPoint("TOPLEFT")
		t.bar:SetPoint("BOTTOMLEFT")
		t.bar:SetWidth(4)
		t.light = t:CreateTexture(nil, "BORDER", nil, 1)
		t.light:SetTexture(MEDIA .. "Glow")
		t.light:SetBlendMode("ADD")
		CuratorOctoFull.SetSize(t.light, 86, 86)
		t.light:SetPoint("CENTER", t, "LEFT", 34, 0)
		t.light:SetAlpha(0.4)
		t.icon = t:CreateTexture(nil, "ARTWORK")
		CuratorOctoFull.SetSize(t.icon, 42, 42)
		t.icon:SetPoint("CENTER", t, "LEFT", 34, 0)
		t.name = BText(t, 13)
		t.name:SetPoint("TOPLEFT", t, "TOPLEFT", 64, -12)
		t.name:SetJustifyH("LEFT")
		t.name:SetWidth(REEL_W - 12 - 70)
		t.sub = BText(t, 10)
		t.sub:SetPoint("TOPLEFT", t.name, "BOTTOMLEFT", 0, -4)
		t.sub:SetJustifyH("LEFT")
		t.sub:SetTextColor(0.6, 0.6, 0.64)
		b.tiles[j] = t
	end
	-- over the tiles: the dark of its two ends, the light of the one it stops on, its mark (a line of gold over and under
	-- the middle row, a gem at each end of it, their sparks)
	local over = CreateFrame("Frame", nil, b)
	over:SetAllPoints(reel)
	over:SetFrameLevel(reel:GetFrameLevel() + 10)
	b.over = over
	local band = ROW_H / 4
	for i, a in ipairs({ 0.66, 0.46, 0.27, 0.11 }) do
		for _, side in ipairs({ "TOP", "BOTTOM" }) do
			local t = over:CreateTexture(nil, "ARTWORK")
			CuratorOctoFull.ColorTexture(t, 0, 0, 0, a)
			local dy = (i - 1) * band * (side == "TOP" and -1 or 1)
			t:SetPoint(side .. "LEFT", over, side .. "LEFT", 0, dy)
			t:SetPoint(side .. "RIGHT", over, side .. "RIGHT", 0, dy)
			t:SetHeight(band)
		end
	end
	b.hit = over:CreateTexture(nil, "ARTWORK", nil, 2)
	CuratorOctoFull.ColorTexture(b.hit, 1, 1, 1, 1)
	b.hit:SetBlendMode("ADD")
	b.hit:SetPoint("LEFT", over, "LEFT", 6, 0)
	b.hit:SetPoint("RIGHT", over, "RIGHT", -6, 0)
	b.hit:SetHeight(ROW_H - 8)
	b.hit:SetAlpha(0)
	for _, dy in ipairs({ ROW_H / 2, -ROW_H / 2 }) do
		local l = over:CreateTexture(nil, "OVERLAY")
		CuratorOctoFull.ColorTexture(l, GOLD_B[1], GOLD_B[2], GOLD_B[3], 0.95)
		l:SetHeight(2)
		l:SetPoint("LEFT", over, "LEFT", -4, dy)
		l:SetPoint("RIGHT", over, "RIGHT", 4, dy)
	end
	b.marks = {}
	for _, side in ipairs({ "LEFT", "RIGHT" }) do
		local g = Gem(over, "OVERLAY", 2, 12)
		g:SetPoint("CENTER", over, side, side == "LEFT" and -4 or 4, 0)
		local sp = over:CreateTexture(nil, "OVERLAY", nil, 3)
		sp:SetTexture(MEDIA .. "Twinkle")
		sp:SetBlendMode("ADD")
		CuratorOctoFull.SetSize(sp, 38, 38)
		sp:SetPoint("CENTER", g, "CENTER")
		sp:SetVertexColor(1, 0.9, 0.6)
		sp:SetAlpha(0)
		b.marks[CuratorOctoFull.Length(b.marks) + 1] = sp
	end
	-- what it gives, under the reel: its amount (its light behind it), its words; what bursts out of it
	local fx = CreateFrame("Frame", nil, b)
	fx:SetAllPoints()
	fx:SetFrameLevel(b:GetFrameLevel() + 30)
	b.fx = fx
	b.ay = BONUS_H / 2 - AMOUNT_TOP
	b.amountGlow = b:CreateTexture(nil, "ARTWORK", nil, 1)
	b.amountGlow:SetTexture(MEDIA .. "Glow")
	b.amountGlow:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(b.amountGlow, 240, 110)
	b.amountGlow:SetPoint("CENTER", b, "CENTER", 0, b.ay)
	b.amountGlow:SetAlpha(0)
	b.amount = BText(fx, 26, "OUTLINE")
	b.amount:SetPoint("CENTER", b, "CENTER", 0, b.ay)
	b.line1 = BText(fx, 13, "OUTLINE")
	b.line1:SetPoint("TOP", b.amount, "BOTTOM", 0, -7)
	b.line2 = BText(fx, 11)
	b.line2:SetPoint("TOP", b.line1, "BOTTOM", 0, -5)
	b.line2:SetTextColor(0.78, 0.78, 0.82)
	b.line3 = BText(fx, 10)
	b.line3:SetPoint("TOP", b.line2, "BOTTOM", 0, -4)
	b.line3:SetWidth(BONUS_W - 26)
	CuratorOctoFull.SetWordWrap(b.line3, true)
	b.line3:SetTextColor(0.64, 0.64, 0.7)
	if ns.Particles then
		b.sparks = ns.Particles:New(fx, 40)
		b.stars = ns.Particles:New(fx, 16, "Twinkle")
		b.rubies = ns.Particles:New(fx, 18, "Ruby", "BLEND", 5)
	end
	-- (its rays turn, the sparks of its mark die away)
	CuratorOctoFull.SetScript(b, "OnUpdate", function(_, elapsed)
		b.spin = (b.spin or 0) + elapsed * 0.3
		CuratorOctoFull.SetRotation(b.rays, b.spin)
		for _, sp in ipairs(b.marks) do
			local a = sp:GetAlpha()
			if a > 0 then
				sp:SetAlpha(math.max(0, a - elapsed * 5))
			end
		end
	end)
	-- (a click on it: told at once)
	CuratorOctoFull.SetScript(b, "OnMouseUp", function(_, button)
		if button == "LeftButton" then
			SC:BonusSkip()
		end
	end)
	return b
end

-- A tile dressed as a bonus.
function SC:BonusDress(t, k)
	local look = BONUS_LOOK[k] or BONUS_LOOK.rubies
	local c = look.color
	t.kind = k
	CuratorOctoFull.ColorTexture(t.bar, c[1], c[2], c[3], 1)
	t.light:SetVertexColor(c[1], c[2], c[3])
	BonusIcon(t.icon, k)
	t.name:SetText(L[look.name])
	t.name:SetTextColor(math.min(1, 0.55 + 0.45 * c[1]), math.min(1, 0.55 + 0.45 * c[2]), math.min(1, 0.55 + 0.45 * c[3]))
	t.sub:SetText(BonusRange(k))
end

-- The reel at a place (pos: the row at its mark, in rows of its run; the later ones over it, coming down): its tiles
-- where they are; a tick and the sparks of its mark at each row that passes it.
function SC:BonusPlace(pos)
	local b = self.bonus
	b.pos = pos
	local base = math.floor(pos)
	for j, t in ipairs(b.tiles) do
		local idx = base + j - 3
		if t.idx ~= idx then
			t.idx = idx
			self:BonusDress(t, b.items[idx] or "rubies")
		end
		t:ClearAllPoints()
		t:SetPoint("CENTER", b.reel, "CENTER", 0, (idx - pos) * ROW_H)
		-- (out of its window: hidden; the window cuts the others, SetClipsChildren)
		CuratorOctoFull.SetShown(t, math.abs(idx - pos) < 2)
	end
	local row = math.floor(pos + 0.5)
	if b.row ~= row then
		if b.row ~= nil then
			local now = GetTime()
			if now - (b.tickAt or 0) >= 0.045 then
				b.tickAt = now
				ns.Play(SND_B.tick)
			end
			for _, sp in ipairs(b.marks) do
				sp:SetAlpha(1)
			end
		end
		b.row = row
	end
end

-- Its whirr stopped (fade: in so many milliseconds).
function SC:BonusQuiet(fade)
	local b = self.bonus
	if b and b.loop and StopSound then
		StopSound(b.loop, fade or 0)
	end
	if b then
		b.loop = nil
	end
end

-- Its bonus in the chat, once (Souvenirs.lua: SV.BonusText), as it is told or as the scene closes before.
function SC:BonusSay()
	local bonus = self.bonusPending
	if not bonus then
		return
	end
	self.bonusPending = nil
	local text = SV().BonusText(bonus)
	if bonus.waits then
		text = text .. " " .. L["It waits its turn behind the one under way."]
	end
	ns.Print(L["Bonus of the package: %s"], text)
end

-- Stopped: its moves, its whirr, out of sight; its bonus said if it was not yet.
function SC:BonusStop()
	ns.CancelOwner(BO)
	self:BonusQuiet(0)
	self:BonusSay()
	local b = self.bonus
	if b then
		b:Hide()
		b.told, b.data = nil, nil
		for _, t in ipairs(b.tiles) do
			t:SetAlpha(1)
			t:SetScale(1)
		end
	end
end

-- (UI/Crate.lua: the buttons of the card that came out) A souvenir package: its bonus rolled first, its buttons once it is
-- told. Whether it holds them.
function CR:HoldButtons()
	local w = self.souv and self.win and self.win.souv
	if not (w and w.bonus) then
		return false
	end
	return SC:BonusRoll(w.bonus)
end

-- Its bonus rolled, beside the card that came out. False: it cannot (its buttons at once).
function SC:BonusRoll(bonus)
	local f = CR.frame
	local b = self:BonusBuild()
	if not (b and f and f.reveal:IsShown()) then
		return false
	end
	ns.CancelOwner(BO)
	self:BonusQuiet(0)
	local T = CR:Fast() and SC.BONUS_FAST or SC.BONUS_TIME
	b.k, b.data, b.T, b.told = bonus.k, bonus, T, nil
	-- its run: mostly rubies, a buff now and then, the gold one seldom (their look, not their chances); the one drawn where
	-- it stops; now and then the gold one just over it, so near
	local land = CR:Fast() and 12 or (22 + math.random(0, 4))
	local items = {}
	for i = -3, land + 4 do
		local r = math.random(1, 20)
		items[i] = (r <= 12 and "rubies") or (r <= 18 and "ruby") or "luck"
	end
	items[land] = bonus.k
	if bonus.k ~= "luck" and math.random() < 0.45 then
		items[land + 1] = "luck"
	end
	b.items, b.land = items, land
	b.off = (math.random() - 0.5) * 0.6
	b.row, b.tickAt = nil, 0
	for _, t in ipairs(b.tiles) do
		t.idx = nil
		t:SetAlpha(1)
		t:SetScale(1)
	end
	self:BonusPlace(0)
	for _, fs in ipairs({ b.amount, b.line1, b.line2, b.line3 }) do
		fs:SetText("")
		fs:SetAlpha(0)
	end
	for _, t in ipairs({ b.glow, b.rays, b.hit, b.amountGlow }) do
		t:SetAlpha(0)
	end
	-- beside the card, on its right; it comes in from a little further
	local x = (CR.cardX or 0) + CR.CARD_W / 2 + BONUS_GAP + BONUS_W / 2
	local y = CR.cardY or 0
	b:ClearAllPoints()
	b:SetPoint("CENTER", f.reveal, "CENTER", x + 30, y)
	b:SetAlpha(0)
	b:Show()
	ns.Play(SND_B.start)
	ns.Tween(T.come, function(e)
		b:SetAlpha(e)
		b:ClearAllPoints()
		b:SetPoint("CENTER", f.reveal, "CENTER", x + 30 * (1 - e), y)
	end, nil, Ease.outCubic, BO)
	ns.Delay(T.come * 0.6, function()
		self:BonusSpin()
	end, BO)
	return true
end

local function OutQuart(t)
	local u = 1 - t
	return 1 - u * u * u * u
end

-- Its run: fast, slower and slower, past its place by a little; then set in it.
function SC:BonusSpin()
	local b = self.bonus
	local T = b.T
	local to = b.land + b.off
	if StopSound and not CR:Fast() then
		local ok, handle = ns.Play(SND_B.loop)
		if ok and handle then
			b.loop = handle
			ns.Delay(T.spin * 0.55, function()
				self:BonusQuiet(1200)
			end, BO)
		end
	end
	ns.Tween(T.spin, function(e)
		self:BonusPlace(to * e)
	end, function()
		self:BonusQuiet(200)
		ns.Play(SND_B.stop)
		local at = b.pos
		ns.Tween(T.settle, function(e)
			self:BonusPlace(at + (b.land - at) * e)
		end, function()
			self:BonusLanded()
		end, Ease.outQuad, BO)
	end, OutQuart, BO)
end

-- The tile of the one it stopped on.
local function Landed(b)
	for _, t in ipairs(b.tiles) do
		if t.idx == b.land then
			return t
		end
	end
end

-- Stopped on it: its tile lit and growing a little, the others dim, its light behind the reel; then what it gives
-- (quick: all of it at once, a click).
function SC:BonusLanded(quick)
	local b = self.bonus
	local k = b.k
	local c = (BONUS_LOOK[k] or BONUS_LOOK.rubies).color
	local tile = Landed(b)
	b.hit:SetVertexColor(c[1], c[2], c[3])
	b.glow:SetVertexColor(c[1], c[2], c[3])
	b.amountGlow:SetVertexColor(c[1], c[2], c[3])
	local function lit(e, raw)
		b.hit:SetAlpha(0.16 + 0.4 * (1 - raw))
		b.glow:SetAlpha(0.5 * e)
		if k == "luck" then
			b.rays:SetAlpha(0.55 * e)
		end
		for _, t in ipairs(b.tiles) do
			if t ~= tile then
				t:SetAlpha(1 - 0.6 * e)
			end
		end
		if tile then
			tile:SetScale(1 + 0.07 * math.sin(math.pi * math.min(1, raw * 1.4)))
		end
	end
	if quick then
		lit(1, 1)
		if tile then
			tile:SetScale(1)
		end
	else
		ns.Tween(0.45, lit, nil, Ease.outQuad, BO)
	end
	self:BonusCount(quick)
end

-- What it gives, counted up under the reel (quick: at once): its rubies, or its buff, its time of play, the boosters or
-- cases it counts for, whether it waits its turn.
function SC:BonusCount(quick)
	local b = self.bonus
	local data, T, k = b.data, b.T, b.k
	local look = BONUS_LOOK[k] or BONUS_LOOK.rubies
	local c = look.color
	local G, RB = ns.Gifts, ns.Rubies
	local words = { b.line1, b.line2, b.line3 }
	local final, count, step, snd
	if k == "rubies" then
		local n = math.max(0, math.floor(tonumber(data.got or data.n) or 0))
		b.amount:SetTextColor(1, 0.9, 0.62)
		b.line1:SetText(L["Rubies"])
		b.line1:SetTextColor(0.9, 0.86, 0.8)
		count = function(e)
			return "+" .. ns.Num(math.floor(n * e + 0.5)) .. " " .. RB.Gem(24)
		end
		final, step, snd = count(1), 0.085, SND_B.coin
	else
		local p = math.max(0, math.floor(tonumber(data.p) or 0))
		b.amount:SetTextColor(math.min(1, 0.45 + 0.55 * c[1]), math.min(1, 0.45 + 0.55 * c[2]), math.min(1, 0.45 + 0.55 * c[3]))
		b.line1:SetText(L[look.name])
		b.line1:SetTextColor(1, 1, 1)
		b.line2:SetText(string.format(L["For %s of play."], G and G.PlayTime((tonumber(data.m) or 0) * 60) or ""))
		local more = {}
		if data.o and G and G.OPENS_MAX and G.OPENS_MAX[k] then
			more[CuratorOctoFull.Length(more) + 1] = string.format(L[G.OPENS_MAX[k]], data.o)
		end
		if data.waits then
			more[CuratorOctoFull.Length(more) + 1] = "|cffffc35a" .. L["It waits its turn behind the one under way."] .. "|r"
		end
		b.line3:SetText(table.concat(more, "\n"))
		count = function(e)
			return string.format(L["+%d%%"], math.floor(p * e + 0.5))
		end
		final, step, snd = count(1), 0.1, SND_B.gem
	end
	if quick then
		b.amount:SetText(final)
		for _, fs in ipairs({ b.amount, b.line1, b.line2, b.line3 }) do
			fs:SetAlpha(1)
		end
		return self:BonusTold()
	end
	b.amount:SetText(count(0))
	ns.Tween(0.25, function(e)
		b.amount:SetAlpha(e)
		b.amountGlow:SetAlpha(0.35 * e)
	end, nil, Ease.outQuad, BO)
	local nextAt = 0
	ns.Tween(k == "rubies" and T.count or T.countBuff, function(e, raw)
		b.amount:SetText(count(e))
		if raw < 0.86 and raw >= nextAt then
			nextAt = raw + step
			ns.Play(snd)
		end
	end, function()
		b.amount:SetText(final)
		self:BonusTold()
	end, Ease.outCubic, BO)
	-- its words after it, one by one
	for i, fs in ipairs(words) do
		local i, fs = i, fs; ns.Tween(0.3, function(e)
			fs:SetAlpha(e)
		end, nil, Ease.outQuad, BO, 0.2 + 0.18 * i)
	end
end

-- Told: its burst (rubies flying out, the sparks of its colour, the stars of the gold one), its sound, its amount pulsing;
-- said in the chat; then the buttons of the card.
function SC:BonusTold()
	local b = self.bonus
	if b.told then
		return
	end
	b.told = true
	local k, data = b.k, b.data
	local c = (BONUS_LOOK[k] or BONUS_LOOK.rubies).color
	local y = b.ay
	if k == "rubies" then
		ns.Play(SND_B.claim)
		if (tonumber(data.got or data.n) or 0) >= SC.BONUS_BIG then
			ns.Play(SND_B.big)
		end
		if b.rubies then
			b.rubies:Burst(0, y, { 1, 1, 1 }, 16, 250, 1.0, 22, 0.9, 0.8)
			b.sparks:Burst(0, y, { 1, 0.4, 0.42 }, 18, 210, 0.7, 14)
		end
	elseif k == "ruby" then
		ns.Play(SND_B.chime)
		if b.sparks then
			b.sparks:Burst(0, y, { c[1] * 0.6 + 0.4, c[2] * 0.6 + 0.4, c[3] * 0.6 + 0.4 }, 22, 230, 0.8, 14)
			b.stars:Burst(0, y, { 1, 0.82, 1 }, 8, 160, 0.9, 18)
		end
	else
		ns.Play(SND_B.jackpot)
		if b.sparks then
			b.sparks:Burst(0, y, GOLD_B, 36, 320, 1.0, 16)
			b.stars:Burst(0, y, { 1, 0.95, 0.7 }, 14, 230, 1.1, 20)
			b.sparks:Burst(0, 0, GOLD_B, 4, 60, 0.6, 12)
		end
	end
	ns.Tween(0.5, function(_, raw)
		b.amountGlow:SetAlpha(0.35 + 0.5 * math.sin(math.pi * raw))
	end, nil, Ease.linear, BO)
	self:BonusSay()
	ns.Delay(b.T.rest, function()
		local f = CR.frame
		if f and f:IsShown() and f.reveal:IsShown() and CR.state == "out" and not f.reveal.again:IsShown() then
			CR:ShowButtons()
		end
	end, BO)
end

-- A click on it while it rolls: stopped on its bonus, told at once.
function SC:BonusSkip()
	local b = self.bonus
	if not (b and b:IsShown() and b.data) or b.told then
		return
	end
	ns.CancelOwner(BO)
	self:BonusQuiet(0)
	b:SetAlpha(1)
	b:ClearAllPoints()
	local x = (CR.cardX or 0) + CR.CARD_W / 2 + BONUS_GAP + BONUS_W / 2
	b:SetPoint("CENTER", CR.frame.reveal, "CENTER", x, CR.cardY or 0)
	self:BonusPlace(b.land)
	self:BonusLanded(true)
end

-------------------------------------------------------------------------------
-- (the packages changed: the scene as it is now, while its case waits)
ns.On("SOUVENIRS_CHANGED", function()
	local f = CR.frame
	if f and f:IsShown() and CR.souv and CR.state == "case" then
		SC:Titles()
		CR:PaintReal()
	end
end)
