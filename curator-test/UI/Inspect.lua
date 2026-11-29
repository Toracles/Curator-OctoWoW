-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local Ease = ns.Ease
local S = ns.Skin
local C = ns.Collection

-------------------------------------------------------------------------------
-- A card looked at closely, as a card held in the hand (1.3; in 3D, 1.3.1: UI/Card.lua). Drag it to
-- turn it: all the way round, its back showing past a quarter turn, and up and down (dragged up, its
-- top goes away); let go, it keeps turning a moment, slows down and settles on the side it shows, and
-- comes back upright; the mouse over it, it leans a little toward it; a click turns it over; the
-- mouse wheel brings it closer or farther. While it moves, its creature stands still in it, as a
-- figure set in the card. In the booster scene (a card turned over, clicked: B:Inspect, with what
-- there is to know of it beside it), in the detail of a card of the album (UI/Album.lua) and in the
-- window of a card shown in the chat (UI/Links.lua). The legendary and mythic cards can play their
-- entrance again from there (I:Replay).
-------------------------------------------------------------------------------
local I = {}
ns.Inspect = I

local PER_POINT = 0.011  -- radians a point dragged turns it
local PITCH_MAX = 1.05   -- how far it tilts up or down (a client that cannot draw it in 3D: 0.3)
local FRICTION = 2.4     -- how fast a card let go slows down
local KEEP = 0.9         -- under this speed (radians a second) it settles on a side
local SETTLE = 7         -- how fast it settles
local CLICK = 5          -- points moved at most for a click
local HOVER = 0.16       -- how far it leans toward the mouse over it
local STILL = 0.02       -- nearer than this to its rest (radians): still, its creature lives again

-- The nearest side: a multiple of a half turn.
local function Nearest(yaw)
	return math.floor(yaw / math.pi + 0.5) * math.pi
end
I.Nearest = Nearest

-- card: a card of UI/Card.lua (1.14.0: or of a case, UI/CrateCard.lua). holder: the frame it sits in, scaled for the
-- zoom (anchored without an offset, so that it stays where it is). opts: zoom = { least, most, at first }; lean =
-- false: it does not lean toward the mouse (a card of a case: flat at rest, all that moves on it alive).
-- (1.15.0, his word: a card looked at as closely as one wants) opts.deep: the wheel brings it closer toward the point
-- under the mouse, as far as its most; the left button held moves it, the right one turns it (a right click turns it
-- over); a double click: the whole card again, in its place (I:Whole). The holder then moves in the frame it was
-- anchored to (its spot).
function I:Attach(card, holder, opts)
	opts = opts or {}
	local z = opts.zoom or { 0.8, 1.6, 1 }
	local t = { yaw = 0, pitch = 0, vy = 0, hy = 0, hp = 0, zoom = z[3] or 1, zoomTo = z[3] or 1, min = z[1], max = z[2], holder = holder,
		lean = opts.lean ~= false }
	if opts.deep then
		local _, spot = holder:GetPoint(1)
		t.deep, t.spot, t.px, t.py, t.pxTo, t.pyTo = true, spot or holder:GetParent(), 0, 0, 0, 0
	end
	card.turn = t
	-- (its creature turns with it: framed whatever its facing)
	card.spin = true
	-- (31 October, his idea: the creatures in 2D) A card of a portrait (UI/Card.lua): its creature in 3D on asking. The card
	-- faces you and stays still, the hand turns its creature in it; asked again, its portrait back (I:Live3D).
	if card.art and card.art.portrait and not card.see3D then
		local b = S.Button(card, L["See in 3D"], 130, 22)
		b:SetPoint("TOP", card, "BOTTOM", 0, -12)
		CuratorOctoFull.SetScript(b, "OnClick", function()
			I:Live3D(card, not card.live3D)
		end)
		b:Hide()
		card.see3D = b
	end
	card:EnableMouse(true)
	if card.RegisterForClicks then
		card:RegisterForClicks()
	end
	CuratorOctoFull.SetScript(card, "OnMouseDown", function(_, button)
		I:Grab(card, button)
	end)
	CuratorOctoFull.SetScript(card, "OnMouseUp", function(_, button)
		I:Release(card, button)
	end)
	return t
end

-- A button pressed on the card (or, deep, anywhere around it: its scene asks): it is taken in the hand to be turned
-- (deep: the left button moves it; a double click shows it whole).
function I:Grab(card, button)
	local t = card and card.turn
	if not t then
		return
	end
	local x, y = GetCursorPosition()
	if t.deep then
		if button == "LeftButton" then
			local now = GetTime()
			if t.downAt and now - t.downAt < 0.32 then
				t.downAt = nil
				self:Whole(card)
				return
			end
			t.downAt = now
			t.panning, t.lx, t.ly, t.moved, t.anchor = true, x, y, 0, nil
			return
		elseif button ~= "RightButton" then
			return
		end
	elseif button ~= "LeftButton" then
		return
	end
	t.dragging, t.lx, t.ly, t.moved, t.target, t.vy, t.button = true, x, y, 0, nil, 0, button
end

function I:Release(card, button)
	local t = card and card.turn
	if not t then
		return
	end
	if t.panning and button == "LeftButton" then
		t.panning = false
		return
	end
	if not t.dragging or button ~= (t.button or "LeftButton") then
		return
	end
	t.dragging = false
	if t.moved <= CLICK and not card.live3D then
		-- a click: it turns over
		self:Flip(card)
	end
end

-- It turns over, eased.
function I:Flip(card)
	local t = card and card.turn
	if not t then
		return
	end
	t.vy = 0
	t.target = Nearest(t.target or t.yaw) + math.pi
	ns.Play(ns.SND.cardFlip)
end

-- (1.15.0) The whole card again, in its place (deep).
function I:Whole(card)
	local t = card and card.turn
	if not t then
		return
	end
	t.zoomTo, t.anchor, t.pxTo, t.pyTo = 1, nil, 0, 0
	t.whole = true
end

-- Where the mouse is in the frame the holder moves in (points from its middle), deep.
local function CursorIn(t)
	local spot = t.spot
	if not spot then
		return 0, 0
	end
	local s = CuratorOctoFull.GetEffectiveScale(spot)
	local cx, cy = spot:GetCenter()
	if not (s and s > 0 and cx and cy) then
		return 0, 0
	end
	local x, y = GetCursorPosition()
	return x / s - cx, y / s - cy
end

-- Closer (delta > 0) or farther (deep: toward the point under the mouse, a notch a little larger).
function I:Zoom(card, delta)
	local t = card.turn
	if not t then
		return
	end
	local step = t.deep and 1.2 or 1.12
	local to = math.max(t.min, math.min(t.max, t.zoomTo * ((delta > 0) and step or (1 / step))))
	if t.deep then
		if to <= 1.0001 then
			-- (back to the whole card: in its place)
			t.zoomTo, t.anchor, t.pxTo, t.pyTo = to, nil, 0, 0
			t.whole = true
			return
		end
		local mx, my = CursorIn(t)
		t.anchor = { mx, my, (mx - t.px) / t.zoom, (my - t.py) / t.zoom }
		t.whole = nil
	end
	t.zoomTo = to
end

-- (deep) The holder where its move puts it, the card never further from the middle than its half.
local function Place(card, t)
	local wx = (card.W or 200) * t.zoom * 0.5
	local wy = (card.H or 280) * t.zoom * 0.5
	t.px = math.max(-wx, math.min(wx, t.px))
	t.py = math.max(-wy, math.min(wy, t.py))
	t.holder:ClearAllPoints()
	t.holder:SetPoint("CENTER", t.spot, "CENTER", t.px / t.zoom, t.py / t.zoom)
end

-- The card as it is turned, tilted and leaning: in 3D, or squeezed (a client that cannot draw it so).
local function Pose(card, t)
	if ns.Can3D() and not (card.model and card.model.artworkWindow) then
		card:SetPose(t.yaw + t.hy, t.pitch + t.hp)
	else
		card:SetTurn(t.yaw, t.pitch)
	end
end

-- (31 October, his idea) Its creature in 3D (on), or its portrait again: the card comes to face you; its creature loaded
-- for it alone (UI/Card.lua: SetCard keeps it for this card).
function I:Live3D(card, on)
	local t = card.turn
	local m = card.model
	if not (t and m and card.card and card.portraitOn) then
		return
	end
	card.live3D = on and true or nil
	card.liveCard = on and card.card or nil
	if on then
		-- (its face toward you, upright, still)
		t.yaw = math.floor(t.yaw / (2 * math.pi) + 0.5) * 2 * math.pi
		t.pitch, t.vy, t.target, t.hy, t.hp = 0, 0, nil, 0, 0
		card.liveYaw = 0
		card.turnFacing = 0.4
	end
	CuratorOctoFull.SetShown(card.art.portrait, not on)
	m.display = on and card.card.display or nil
	m.facing = 0.4
	card:ReloadModel()
	if card.see3D then
		card.see3D:SetText(L[on and "See the card" or "See in 3D"])
	end
	if card.held then
		card:HeldSync()
	end
	Pose(card, t)
end

-- Faces you at once (yaw: turned that much at first, to come round).
function I:Reset(card, yaw, zoom)
	local t = card.turn
	t.yaw, t.pitch, t.vy, t.target, t.dragging = yaw or 0, 0, 0, nil, false
	t.hy, t.hp = 0, 0
	if zoom then
		t.zoom, t.zoomTo = zoom, zoom
	end
	t.holder:SetScale(t.zoom)
	if t.deep then
		t.px, t.py, t.pxTo, t.pyTo, t.anchor, t.panning, t.whole, t.downAt = 0, 0, 0, 0, nil, false, nil, nil
		Place(card, t)
	end
	t.side = nil
	card.turnFacing = 0.4
	Pose(card, t)
end

-- Is it moving (turned by the hand, turning on, settling, coming back upright)?
function I:Moving(card)
	local t = card.turn
	return t and (t.dragging or t.target ~= nil or t.vy ~= 0 or math.abs(t.pitch) > STILL or math.abs(t.yaw - Nearest(t.yaw)) > STILL) or false
end

-- Every frame (from its owner): it follows the hand, or turns on and settles; the zoom eases.
function I:Update(card, elapsed)
	local t = card.turn
	if not t then
		return
	end
	elapsed = math.min(elapsed or 0, 0.1)
	local in3D = ns.Can3D()
	local most = in3D and PITCH_MAX or 0.3
	-- (1.11.0) held still by a scene (the appraisal of a card, UI/Expertise.lua): its pose is the scene's,
	-- the hand has no hold on it meanwhile; the zoom still eases
	local hold = t.hold
	if hold then
		t.dragging, t.target, t.vy, t.hy, t.hp = false, nil, 0, 0, 0
		t.yaw, t.pitch = hold.yaw or 0, math.max(-most, math.min(most, hold.pitch or 0))
		t.side = math.cos(t.yaw) >= 0
		if math.abs(t.zoomTo - t.zoom) > 0.0005 then
			t.zoom = t.zoom + (t.zoomTo - t.zoom) * math.min(1, elapsed * 10)
			t.holder:SetScale(t.zoom)
		end
		card:Freeze(false)
		Pose(card, t)
		return
	end
	-- (1.15.0, deep: moved by the hand, brought closer toward a point kept under the mouse, or back in its place)
	if t.deep then
		if t.panning then
			local x, y = GetCursorPosition()
			local k = CuratorOctoFull.GetEffectiveScale(t.spot)
			if not k or k <= 0 then
				k = 1
			end
			local dx, dy = (x - t.lx) / k, (y - t.ly) / k
			t.lx, t.ly = x, y
			t.moved = (t.moved or 0) + math.abs(dx) + math.abs(dy)
			if t.moved > CLICK then
				t.downAt = nil
			end
			t.px, t.py, t.anchor, t.whole = t.px + dx, t.py + dy, nil, nil
		end
		local moved = false
		if math.abs(t.zoomTo - t.zoom) > 0.0005 then
			t.zoom = t.zoom + (t.zoomTo - t.zoom) * math.min(1, elapsed * 12)
			t.holder:SetScale(t.zoom)
			moved = true
		end
		local a = t.anchor
		if a then
			t.px, t.py = a[1] - a[3] * t.zoom, a[2] - a[4] * t.zoom
			moved = true
			if math.abs(t.zoomTo - t.zoom) <= 0.0005 then
				t.anchor = nil
			end
		elseif t.whole then
			local e = math.min(1, elapsed * 12)
			t.px, t.py = t.px + (0 - t.px) * e, t.py + (0 - t.py) * e
			moved = true
			if math.abs(t.px) < 0.3 and math.abs(t.py) < 0.3 and math.abs(t.zoomTo - t.zoom) <= 0.0005 then
				t.px, t.py, t.whole = 0, 0, nil
			end
		end
		if moved or t.panning then
			Place(card, t)
		end
	end
	if t.dragging then
		local x, y = GetCursorPosition()
		-- (points of the place it is in: closer, it does not turn slower)
		local k = CuratorOctoFull.GetEffectiveScale((t.holder:GetParent() or UIParent))
		if not k or k <= 0 then
			k = 1
		end
		local dx, dy = (x - t.lx) / k, (y - t.ly) / k
		t.lx, t.ly = x, y
		t.moved = t.moved + math.abs(dx) + math.abs(dy)
		if card.live3D then
			-- (its creature in 3D: the hand turns it, the card stays as it is)
			card.liveYaw = (card.liveYaw or 0) + dx * PER_POINT
			card.turnFacing = 0.4 + card.liveYaw
			card.model.facing = card.turnFacing
		else
			t.yaw = t.yaw + dx * PER_POINT
			-- (dragged up: its top goes away, as a card pushed up by the finger)
			t.pitch = math.max(-most, math.min(most, t.pitch - dy * PER_POINT))
			local v = dx * PER_POINT / math.max(elapsed, 1 / 120)
			t.vy = t.vy + (v - t.vy) * math.min(1, elapsed * 14)
		end
	else
		if t.target then
			local d = t.target - t.yaw
			if math.abs(d) < 0.004 then
				t.yaw, t.target = t.target, nil
			else
				t.yaw = t.yaw + d * math.min(1, elapsed * 9)
			end
		elseif math.abs(t.vy) > KEEP then
			t.yaw = t.yaw + t.vy * elapsed
			t.vy = t.vy * math.exp(-FRICTION * elapsed)
		else
			t.vy = 0
			local goal = Nearest(t.yaw)
			local d = goal - t.yaw
			t.yaw = (math.abs(d) < 0.001) and goal or (t.yaw + d * math.min(1, elapsed * SETTLE))
		end
		t.pitch = t.pitch * math.max(0, 1 - elapsed * 6)
	end
	-- (the paper sound as it goes edge on and shows its other side)
	local side = math.cos(t.yaw) >= 0
	if t.side ~= nil and side ~= t.side then
		ns.Play(ns.SND.cardFlip)
	end
	t.side = side
	if not t.deep and math.abs(t.zoomTo - t.zoom) > 0.0005 then
		t.zoom = t.zoom + (t.zoomTo - t.zoom) * math.min(1, elapsed * 10)
		t.holder:SetScale(t.zoom)
	end
	-- the mouse over it (not held): it leans a little toward it, the point under the mouse pressed down
	local hy, hp = 0, 0
	if in3D and t.lean and not t.dragging and not card.live3D and card:IsMouseOver() then
		local x, y = GetCursorPosition()
		local s = CuratorOctoFull.GetEffectiveScale(card)
		local cx, cy = card:GetCenter()
		if s and s > 0 and cx and cy then
			hy = HOVER * math.max(-1, math.min(1, (x / s - cx) / (card.W / 2)))
			hp = -HOVER * math.max(-1, math.min(1, (y / s - cy) / (card.H / 2)))
		end
	end
	local e = math.min(1, elapsed * 8)
	t.hy = t.hy + (hy - t.hy) * e
	t.hp = t.hp + (hp - t.hp) * e
	-- while it moves, its creature stands still in it
	card:Freeze(self:Moving(card))
	Pose(card, t)
end

-- Its entrance played again (a legendary or mythic card; the button waits for its end). full: over the
-- whole screen, even with the boosters open in their small window (from the album, from the chat).
-- False if it cannot play now.
function I:Replay(card, finish, button, full)
	local cin = ns.Cinematic
	if not (cin and card and card.rarity >= 5) or cin:IsPlaying() then
		return false
	end
	local B = ns.Booster
	if B and B.frame and B.frame:IsShown() and B.StopMusic then
		-- (the entrance has its own music)
		B:StopMusic(900)
	end
	if button then
		button:Disable()
	end
	local ok = cin:Play(card, { finish = finish, full = full }, nil, function()
		if button then
			button:Enable()
		end
	end)
	if not ok and button then
		button:Enable()
	end
	return ok and true or false
end

-------------------------------------------------------------------------------
-- In the booster scene: a card turned over, clicked
-------------------------------------------------------------------------------
local B = ns.Booster
local GOLD = { 1, 0.82, 0 }
local INFO_W = 330

-- The creatures of the other cards of the scene: the client draws the models of a strata after its
-- textures, so theirs would come through the card held and its words. Hidden while it is held; back
-- (their creature loaded again) when it is put back. (As during an entrance: UI/Cinematic.lua.)
local function Within(frame, root)
	local p = frame
	while p do
		if p == root then
			return true
		end
		p = p:GetParent()
	end
	return false
end

function B:HideOthers(keep)
	self:ShowOthers()
	local hidden = {}
	for c in pairs(ns.AllCards or {}) do
		local m = c.model
		if c ~= keep and m and m:IsShown() and m:IsVisible() and Within(c, self.frame) then
			m:Hide()
			hidden[CuratorOctoFull.Length(hidden) + 1] = c
		end
	end
	self.heldHidden = hidden
end

-- The buttons in the corner of the scene (the small window, its closing) step aside while a card is held:
-- its own cross takes their place.
function B:CornerAside(on)
	local s = self.frame
	if not s then
		return
	end
	for _, b in ipairs({ s.size, s.shut }) do
		if b then
			b:SetAlpha(on and 0 or 1)
		end
	end
end

-- A card turned over while one is held: its creature waits too.
function B:HideWhileHeld(c)
	if self.inspecting and self.heldHidden and c.model and c.model:IsShown() then
		c.model:Hide()
		CuratorOctoFull.Insert(self.heldHidden, c)
	end
end

function B:ShowOthers()
	local hidden = self.heldHidden
	self.heldHidden = nil
	-- (an entrance playing: they come back with its last flash)
	local cin = ns.Cinematic
	local wait = cin and cin.playing and cin.hiddenCards
	for _, c in ipairs(hidden or {}) do
		if wait then
			CuratorOctoFull.Insert(wait, c)
		else
			c.model:Show()
			if c.front:IsShown() and c.model.display then
				c:ReloadModel()
			end
		end
	end
end

function B:BuildInspect()
	local s = self.frame
	if s.inspect then
		return s.inspect
	end
	-- over the whole scene: the place dark, the card held up in its light, what there is to know of it
	local o = CreateFrame("Button", nil, s)
	o:SetAllPoints()
	o:SetFrameLevel(s:GetFrameLevel() + 100)
	o:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	-- (1 November, his word: « si on appuie sur un endroit où y'a pas de bouton, ça ferme le sous menu. J'aimerai un
	-- "Retour" »: a click beside the card does nothing any more; Back under it, o.back)
	o.dim = o:CreateTexture(nil, "BACKGROUND")
	o.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(o.dim, 0.01, 0.01, 0.02, 0.8)
	-- where the card is held, where its words are (frames without an offset in them: scaled in place)
	o.spot = CreateFrame("Frame", nil, o)
	CuratorOctoFull.SetSize(o.spot, 1, 1)
	o.spot:SetPoint("CENTER", o, "CENTER", -175, 10)
	o.halo = o:CreateTexture(nil, "BORDER")
	o.halo:SetTexture(MEDIA .. "Glow")
	o.halo:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(o.halo, 620, 700)
	o.halo:SetPoint("CENTER", o.spot, "CENTER")
	o.rays = o:CreateTexture(nil, "BORDER", nil, 1)
	o.rays:SetTexture(MEDIA .. "Rays")
	o.rays:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(o.rays, 760, 760)
	o.rays:SetPoint("CENTER", o.spot, "CENTER")
	o.holder = CreateFrame("Frame", nil, o)
	CuratorOctoFull.SetSize(o.holder, 1, 1)
	o.holder:SetPoint("CENTER", o.spot, "CENTER")
	local card = ns.NewCard(o.holder, "huge")
	card:SetPoint("CENTER", o.holder, "CENTER")
	o.card = card
	ns.Inspect:Attach(card, o.holder, { zoom = { 0.8, 1.7, 1.1 } })
	-- (1.15.0, his word: brought closer only when inspected, ns.Viewer; the wheel stops here, the scene under it keeps its size)
	o:EnableMouseWheel(true)
	CuratorOctoFull.SetScript(o, "OnMouseWheel", function() end)
	-- Escape: back to the cards, not out of the scene (when the client lets the key stop there)
	CuratorOctoFull.SetScript(o, "OnKeyDown", function(self, key)
		local mine = key == "ESCAPE"
		if not (InCombatLockdown and InCombatLockdown()) and self.SetPropagateKeyboardInput then
			pcall(self.SetPropagateKeyboardInput, self, not mine)
		end
		if mine then
			B:CloseInspect()
		end
	end)

	-- what there is to know of it
	o.infoSpot = CreateFrame("Frame", nil, o)
	CuratorOctoFull.SetSize(o.infoSpot, 1, 1)
	o.infoSpot:SetPoint("CENTER", o, "CENTER", 40, 175)
	local f = CreateFrame("Frame", nil, o)
	CuratorOctoFull.SetSize(f, INFO_W, 360)
	f:SetPoint("TOPLEFT", o.infoSpot, "CENTER")
	o.info = f
	f.name = S.Text(f, "GameFontNormalHuge", "LEFT")
	f.name:SetPoint("TOPLEFT", 0, 0)
	f.name:SetWidth(INFO_W)
	CuratorOctoFull.SetWordWrap(f.name, true)
	f.gem = f:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(f.gem, 22, 22)
	f.gem:SetPoint("TOPLEFT", f.name, "BOTTOMLEFT", -2, -10)
	f.rar = S.Text(f, "GameFontNormalLarge", "LEFT")
	f.rar:SetPoint("LEFT", f.gem, "RIGHT", 5, 0)
	f.line = S.Text(f, "GameFontHighlight", "LEFT")
	f.line:SetPoint("TOPLEFT", f.gem, "BOTTOMLEFT", 2, -10)
	f.rule = S.Divider(f, INFO_W, 0.9)
	f.rule:SetPoint("TOPLEFT", f.line, "BOTTOMLEFT", 0, -12)
	f.set = f:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(f.set, 22, 22)
	f.set:SetPoint("TOPLEFT", f.rule, "BOTTOMLEFT", -2, -12)
	f.album = S.Text(f, "GameFontHighlight", "LEFT")
	f.album:SetPoint("LEFT", f.set, "RIGHT", 6, 0)
	f.album:SetWidth(INFO_W - 30)
	CuratorOctoFull.SetWordWrap(f.album, false)
	f.copies = S.Text(f, "GameFontHighlight", "LEFT")
	f.copies:SetPoint("TOPLEFT", f.set, "BOTTOMLEFT", 2, -12)
	f.copies:SetWidth(INFO_W)
	CuratorOctoFull.SetWordWrap(f.copies, true)
	f.new = S.Text(f, "GameFontNormal", "LEFT")
	f.new:SetPoint("TOPLEFT", f.copies, "BOTTOMLEFT", 0, -8)
	f.new:SetTextColor(1, 0.82, 0.25)
	f.new:SetText(L["New!"])
	f.link = S.Button(f, L["Show in the chat"], 160, 24)
	f.link:SetPoint("TOPLEFT", f.new, "BOTTOMLEFT", -2, -16)
	CuratorOctoFull.SetScript(f.link, "OnClick", function()
		local p = o.pick
		if p and ns.Links then
			-- (1.14.3: the copy that came, its very card: UI/Links.lua)
			ns.Links:Insert(p.card, p.finish, p.pt, nil, p.ci and ns.Copies and ns.Copies:Get(p.card.key, p.ci) or nil)
		end
	end)
	f.replay = S.Button(f, L["Replay its entrance"], 190, 24)
	f.replay:SetPoint("LEFT", f.link, "RIGHT", 10, 0)
	CuratorOctoFull.SetScript(f.replay, "OnClick", function(self)
		local p = o.pick
		if p then
			ns.Inspect:Replay(p.card, p.finish, self)
		end
	end)
	-- (in the corner of the scene, where its own buttons step aside meanwhile)
	o.close = S.CloseButton(o)
	o.close:SetPoint("TOPRIGHT", -12, -12)
	CuratorOctoFull.SetScript(o.close, "OnClick", function()
		B:CloseInspect()
	end)
	o.hintSpot = CreateFrame("Frame", nil, o)
	CuratorOctoFull.SetSize(o.hintSpot, 1, 1)
	o.hintSpot:SetPoint("CENTER", o, "CENTER", 0, -300)
	o.hint = S.Text(o, "GameFontDisable")
	o.hint:SetPoint("CENTER", o.hintSpot, "CENTER")
	o.hint:SetText(L["Drag to turn the card"])
	-- (1 November: back to the cards, the one way; the cross of its corner no more)
	o.back = S.Button(o, L["Back"], 150, 26)
	o.back:SetPoint("TOP", o.hint, "BOTTOM", 0, -10)
	o.back:SetFrameLevel(o:GetFrameLevel() + 30)
	CuratorOctoFull.SetScript(o.back, "OnClick", function()
		B:CloseInspect()
	end)
	-- (1.15.0, his word: Inspect, the card alone on the screen, as close as one wants: ns.Viewer)
	o.deep = S.Button(o, L["Inspect"], 150, 26)
	o.deep:SetPoint("RIGHT", o.back, "LEFT", -12, 0)
	o.deep:SetFrameLevel(o:GetFrameLevel() + 30)
	CuratorOctoFull.SetScript(o.deep, "OnClick", function()
		if ns.Viewer then
			ns.Viewer:OpenFrom(card)
		end
	end)
	o.close:Hide()

	CuratorOctoFull.SetScript(o, "OnUpdate", function(_, elapsed)
		o.t = (o.t or 0) + elapsed
		ns.Inspect:Update(card, elapsed)
		card:Tick(o.t)
		CuratorOctoFull.SetRotation(o.rays, o.t * 0.08)
		-- brought closer: it comes to the middle, its words step aside
		local k = math.max(0, math.min(1, (card.turn.zoom - 1.15) / 0.4))
		if k ~= o.focus then
			B:FocusInspect(k)
		end
	end)
	o:Hide()
	s.inspect = o
	return o
end

-- k: 0 the card on the left and its words beside it, 1 the card brought close, in the middle, alone.
function B:FocusInspect(k)
	local o = self.frame.inspect
	o.focus = k
	o.spot:ClearAllPoints()
	o.spot:SetPoint("CENTER", o, "CENTER", (o.x0 or -175) * (1 - k), 10)
	o.info:SetAlpha(1 - k)
	CuratorOctoFull.SetShown(o.info, k < 0.99)
	o.hint:SetAlpha(1 - k)
end

-- What there is to know of it, at the scale of the words of the scene (larger in the small window).
function B:PaintInspect(pick)
	local o = self.frame.inspect
	local f = o.info
	local card = pick.card
	local r = ns.RARITY[card.rarity]
	local s = card.series
	-- (the small window: its words larger, the card to the left to leave them room)
	local small = self.Small and self:Small()
	local ui = math.min(self.uiK or 1, 1.5)
	o.x0 = small and -250 or -175
	self:FocusInspect(0)
	o.infoSpot:ClearAllPoints()
	o.infoSpot:SetPoint("CENTER", o, "CENTER", small and -80 or 40, small and 205 or 175)
	o.hintSpot:ClearAllPoints()
	o.hintSpot:SetPoint("CENTER", o, "CENTER", 0, small and -330 or -300)
	for _, x in ipairs({ f, o.hint, o.close, o.back }) do
		if x.SetScale then
			x:SetScale(ui)
		end
	end
	local k = (o.close.GetScale and o.close:GetScale()) or 1
	o.close:ClearAllPoints()
	o.close:SetPoint("TOPRIGHT", o, "TOPRIGHT", -12 / k, -12 / k)
	S.SetFontObject(f.name, "GameFontNormalHuge")
	f.name:SetText(C:Name(card))
	if ns.TextWidth(f.name) > INFO_W * 0.98 then
		S.Fit(f.name, C:Name(card), INFO_W * 0.98, 19, 15)
	end
	f.name:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	f.gem:SetTexture(MEDIA .. "Gem" .. card.rarity)
	local fin = C:FinishName(card, pick.finish)
	-- (1 November, his word: the pattern of a titanforged card told by the masters of the mages only, Mages.lua; a card
	-- just found is never certified yet)
	f.rar:SetText(L[r.label] .. (fin and ("  ·  " .. fin) or ""))
	f.rar:SetTextColor(r.text[1], r.text[2], r.text[3])
	f.line:SetText(C:Line(card))
	f.set:SetTexture(MEDIA .. (s.set or "SetElwynn"))
	local g = s.glow or GOLD
	f.set:SetVertexColor(0.55 + 0.45 * g[1], 0.55 + 0.45 * g[2], 0.55 + 0.45 * g[3])
	f.album:SetText(string.format(("%s · %d/%d"), C:SeriesName(s), card.num, s.official or CuratorOctoFull.Length(s.list)))
	-- (a preview keeps nothing: what the collection has of it)
	local e = C:Entry(card)
	local parts = { string.format(L["Copies: %d"], e and e.n or 0) }
	if e and (e.s or 0) > 0 then
		parts[CuratorOctoFull.Length(parts) + 1] = C:CopiesLine(card, "shiny", e.s)
	end
	if e and (e.h or 0) > 0 then
		parts[CuratorOctoFull.Length(parts) + 1] = C:CopiesLine(card, "holo", e.h)
	end
	f.copies:SetText(table.concat(parts, "   ·   "))
	local new = pick.new and not (self.opts and self.opts.test)
	CuratorOctoFull.SetShown(f.new, new and true or false)
	f.link:ClearAllPoints()
	f.link:SetPoint("TOPLEFT", new and f.new or f.copies, "BOTTOMLEFT", -2, -16)
	-- (1.13.0: a card of a picture, the Hardcup Saison 3, has no entrance to play again)
	CuratorOctoFull.SetShown(f.replay, card.rarity >= 5 and not (card.art and card.art.fill))
	CuratorOctoFull.SetEnabled(f.replay, not (ns.Cinematic and ns.Cinematic:IsPlaying()))
	o.halo:SetVertexColor(r.glow[1], r.glow[2], r.glow[3])
	o.rays:SetVertexColor(r.glow[1], r.glow[2], r.glow[3])
end

-- A card turned over, clicked: it comes up close, turning to face you.
function B:Inspect(c)
	local pick = c and c.pick
	if not (pick and c.revealed) or (ns.Cinematic and ns.Cinematic:IsPlaying()) then
		return
	end
	local o = self:BuildInspect()
	ns.CancelOwner(o)
	o.pick = pick
	self.inspecting = c
	self:HideOthers(o.card)
	self:CornerAside(true)
	GameTooltip:Hide()
	local card = o.card
	o:SetAlpha(0)
	o:Show()
	-- (31 October, his word: the very copy that came out, its wear and its corruption on it, as in the scene)
	card:SetCard(pick.card, { owned = true, opening3D = c.openingModel, finish = pick.finish, count = pick.count, new = pick.new and not (self.opts and self.opts.test), facing = 0.4,
		pattern = pick.pt, corrupt = pick.corrupt, wear = pick.wear })
	card:ShowSide("front")
	card.phase = c.phase
	ns.Inspect:Reset(card, -1.3, 0.8)
	card.turn.zoomTo = 1.1
	self:PaintInspect(pick)
	local r = pick.card.rarity
	o.halo:SetAlpha(0.18 + 0.05 * r)
	o.rays:SetAlpha(r >= 3 and (0.1 + 0.06 * (r - 3)) or 0)
	if not (InCombatLockdown and InCombatLockdown()) then
		o:EnableKeyboard(true)
		if o.SetPropagateKeyboardInput then
			pcall(o.SetPropagateKeyboardInput, o, true)
		end
	end
	ns.Play(ns.SND.cardFlip)
	ns.Tween(0.2, function(e)
		o:SetAlpha(e)
	end, nil, Ease.outQuad, o)
	-- (once it has come round to face you: its creature, still while the card turned, plays)
	ns.Delay(0.55, function()
		if o:IsShown() and o.pick == pick then
			card:Animate(o)
			card:PlayVoice()
		end
	end, o)
end

-- Back to the cards (quick: at once, the scene resets or closes).
function B:CloseInspect(quick)
	local o = self.frame and self.frame.inspect
	local function gone()
		if o then
			o:Hide()
			o:SetAlpha(1)
		end
		self.inspecting = nil
		self:ShowOthers()
		self:CornerAside(false)
	end
	if not (o and o:IsShown()) then
		gone()
		return
	end
	o.card.turn.dragging = false
	if not (InCombatLockdown and InCombatLockdown()) then
		o:EnableKeyboard(false)
	end
	ns.CancelOwner(o)
	if quick then
		gone()
		return
	end
	ns.Play(ns.SND.close)
	local from = o:GetAlpha()
	ns.Tween(0.15, function(e)
		o:SetAlpha(from * (1 - e))
	end, gone, Ease.outQuad, o)
end

-------------------------------------------------------------------------------
-- (1.15.0, his word) Inspect: any card (of an album, of a case; a copy of mine or of another player's, one shown in the
-- chat) alone in the middle of the screen, on the room of the cases in the dark and the blur; the wheel brings it as
-- close as one wants toward the point under the mouse, the left button held moves it, the right one turns it (a right
-- click turns it over), a double click shows it whole again. Back, or Escape: it goes. The windows of the cards bring
-- them closer no more (UI/Album.lua, UI/CaseDetail.lua, the scene of the boosters): this is where a card is looked at
-- closely. ns.Viewer:Open({ card, opts } or { pick, back, slab }, words: name, line, extra).
-------------------------------------------------------------------------------
local V = {}
ns.Viewer = V
V.FIT = 0.72   -- the card at first: this part of the height of the screen
V.MOST = 5     -- as close as this at most (times the card at first)

local function VText(parent, size, flags)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	ns.SetFont(fs, size, flags)
	fs:SetShadowOffset(1, -1)
	fs:SetShadowColor(0, 0, 0, 1)
	return fs
end

function V:Build()
	if self.frame then
		return self.frame
	end
	local f = CreateFrame("Frame", "CuratorViewer", UIParent)
	f:SetAllPoints(UIParent)
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:SetFrameLevel(3000)
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:EnableMouseWheel(true)
	f:Hide()
	tinsert(UISpecialFrames, "CuratorViewer")
	self.frame = f
	-- the room of the cases, in the blur, darker, its edges in the shade; the light of the card behind it
	f.room = f:CreateTexture(nil, "BACKGROUND", nil, -8)
	f.room:SetAllPoints()
	f.room:SetTexture(MEDIA .. "CrateRoom")
	f.dim = f:CreateTexture(nil, "BACKGROUND", nil, -7)
	f.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(f.dim, 0, 0, 0, 0.6)
	f.vig = f:CreateTexture(nil, "BACKGROUND", nil, -6)
	f.vig:SetAllPoints()
	f.vig:SetTexture(MEDIA .. "Vignette")
	f.vig:SetVertexColor(0, 0, 0, 1)
	f.glow = f:CreateTexture(nil, "BORDER")
	f.glow:SetTexture(MEDIA .. "Glow")
	f.glow:SetBlendMode("ADD")
	f.rays = f:CreateTexture(nil, "BORDER", nil, 1)
	f.rays:SetTexture(MEDIA .. "Rays")
	f.rays:SetBlendMode("ADD")
	-- where the card is: a frame scaled so that it fills the screen as it should, the holder moved and brought closer in it
	f.spot = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(f.spot, 1, 1)
	f.spot:SetPoint("CENTER", f, "CENTER", 0, 6)
	f.holder = CreateFrame("Frame", nil, f.spot)
	CuratorOctoFull.SetSize(f.holder, 1, 1)
	f.holder:SetPoint("CENTER", f.spot, "CENTER")
	f.glow:SetPoint("CENTER", f.spot, "CENTER")
	f.rays:SetPoint("CENTER", f.spot, "CENTER")
	-- its words at the top, the way to use it and the buttons at the foot
	local top = CreateFrame("Frame", nil, f)
	top:SetAllPoints()
	top:SetFrameLevel(f:GetFrameLevel() + 60)
	f.words = top
	f.name = VText(top, 24, "OUTLINE")
	f.name:SetPoint("TOP", f, "TOP", 0, -26)
	f.line = VText(top, 14, "OUTLINE")
	f.line:SetPoint("TOP", f.name, "BOTTOM", 0, -6)
	f.extra = VText(top, 13, "OUTLINE")
	f.extra:SetPoint("TOP", f.line, "BOTTOM", 0, -6)
	f.hint = VText(top, 12)
	f.hint:SetTextColor(0.66, 0.66, 0.7)
	f.hint:SetText(L["Wheel: closer · Left button: move it · Right button: turn it · Double click: the whole card"])
	-- (the buttons on a frame of their own: the words step aside as it comes closer, never them)
	local bar = CreateFrame("Frame", nil, f)
	bar:SetAllPoints()
	bar:SetFrameLevel(f:GetFrameLevel() + 70)
	bar:EnableMouse(false)
	f.bar = bar
	f.back = S.Button(bar, L["Back"], 150, 26)
	f.back:SetPoint("BOTTOM", f, "BOTTOM", 0, 22)
	CuratorOctoFull.SetScript(f.back, "OnClick", function()
		V:Close()
	end)
	f.flip = S.Button(bar, L["Turn it over"], 150, 26)
	f.flip:SetPoint("RIGHT", f.back, "LEFT", -12, 0)
	CuratorOctoFull.SetScript(f.flip, "OnClick", function()
		if V.card then
			I:Flip(V.card)
		end
	end)
	f.whole = S.Button(bar, L["The whole card"], 150, 26)
	f.whole:SetPoint("LEFT", f.back, "RIGHT", 12, 0)
	CuratorOctoFull.SetScript(f.whole, "OnClick", function()
		if V.card then
			I:Whole(V.card)
		end
	end)
	f.hint:SetPoint("BOTTOM", f.back, "TOP", 0, 12)
	-- the hand: on the whole screen (on the card, its own scripts say the same: I:Grab)
	CuratorOctoFull.SetScript(f, "OnMouseDown", function(_, button)
		I:Grab(V.card, button)
	end)
	CuratorOctoFull.SetScript(f, "OnMouseUp", function(_, button)
		I:Release(V.card, button)
	end)
	CuratorOctoFull.SetScript(f, "OnMouseWheel", function(_, delta)
		if V.card then
			I:Zoom(V.card, delta)
		end
	end)
	CuratorOctoFull.SetScript(f, "OnUpdate", function(_, elapsed)
		V.t = (V.t or 0) + elapsed
		local card = V.card
		if not card then
			return
		end
		I:Update(card, elapsed)
		if card.Tick then
			card:Tick(V.t)
		end
		CuratorOctoFull.SetRotation(f.rays, V.t * 0.06)
		-- (brought close, its words step aside)
		local z = card.turn and card.turn.zoom or 1
		f.words:SetAlpha(1 - 0.75 * math.max(0, math.min(1, (z - 1.4) / 0.6)))
	end)
	CuratorOctoFull.SetScript(f, "OnHide", function()
		local card = V.card
		if card and card.turn then
			card.turn.dragging, card.turn.panning = false, false
		end
		local done = V.onClose
		V.onClose = nil
		if done then
			done()
		end
	end)
	return f
end

-- Its card of a kind (made the first time): one of the boosters, or of a case.
function V:Card(kind)
	local f = self:Build()
	if kind == "case" then
		if not f.caseCard and ns.CrateCard then
			local c = ns.CrateCard.New(f.holder, 300)
			c:SetPoint("CENTER", f.holder, "CENTER")
			c:SetFrameLevel(f:GetFrameLevel() + 10)
			I:Attach(c, f.holder, { zoom = { 1, self.MOST, 1 }, lean = false, deep = true })
			c:Hide()
			f.caseCard = c
		end
		return f.caseCard
	end
	if not f.albumCard then
		local c = ns.NewCard(f.holder, "huge")
		c:SetPoint("CENTER", f.holder, "CENTER")
		c:SetFrameLevel(f:GetFrameLevel() + 10)
		I:Attach(c, f.holder, { zoom = { 1, self.MOST, 1 }, lean = false, deep = true })
		c:Hide()
		f.albumCard = c
	end
	return f.albumCard
end

-- A card looked at closely. spec: { card = a card of an album, opts = what its card shows (UI/Card.lua: SetCard) } or
-- { pick = a card of a case (UI/CrateCard.lua: Set), back = the art of its back, slab = its case of the expert };
-- name, line, extra: its words (else its own); owner: the short name of the player whose copy it is (another player's
-- collection: said under its finish, 1.15.0); color: its light; onClose: when it goes.
function V:Open(spec)
	if not (spec and (spec.card or spec.pick)) then
		return false
	end
	local f = self:Build()
	local card, col
	if spec.pick then
		card = self:Card("case")
		if not card then
			return false
		end
		local CR = ns.CrateUI
		local pick = spec.pick
		card:Set(pick, CR.RANKS)
		if card.SetSlab then
			card:SetSlab(spec.slab)
		end
		card:SetLive(true)
		card:SetBack(spec.back)
		local rank = CR.RANKS[pick.tier] or CR.RANKS[1]
		col = rank.color
		if not spec.name then
			local CC, CI = ns.CrateCard, ns.CrateItems
			if pick.weapon then
				spec.name = CC.WeaponName(pick.weapon) or L["Priceless card"]
			elseif pick.secret then
				spec.name = L["Priceless card"]
			elseif pick.entry and CI then
				spec.name = CI:Name(pick.entry)
			end
			spec.nameColor = rank.text or rank.color
			spec.line = spec.line or L[rank.label]
			spec.lineColor = rank.color
			-- (1.15.0: frosted by Jaina, its share, first)
			local fin = CR.FinishWords and CR:FinishWords(pick.finish, pick.frost)
			if fin then
				spec.extra = spec.extra or fin
			end
		end
		if f.albumCard then
			f.albumCard:Hide()
		end
	else
		card = self:Card("album")
		local c = spec.card
		card:SetCard(c, spec.opts or { owned = true })
		card:ShowSide("front")
		if card.SetSlab then
			card:SetSlab(spec.slab)
		end
		local r = ns.RARITY[c.rarity] or ns.RARITY[1]
		col = r.glow
		if not spec.name then
			spec.name = C:Name(c)
			spec.nameColor = r.text
			spec.line = spec.line or (L[r.label] .. "  ·  " .. C:SeriesName(c.series))
			spec.lineColor = { 0.82, 0.82, 0.86 }
			spec.extra = spec.extra or C:FinishName(c, spec.opts and spec.opts.finish)
		end
		if f.caseCard then
			f.caseCard:Hide()
		end
	end
	-- (1.15.0, his word of November 10: another player's copy, inspected from their collection: said whose)
	if type(spec.owner) == "string" and spec.owner ~= "" then
		local whose = string.format(L["%s's copy"], spec.owner)
		spec.extra = (spec.extra and spec.extra ~= "") and (spec.extra .. "  ·  " .. whose) or whose
	end
	self.card = card
	self.onClose = spec.onClose
	card:Show()
	-- (as tall as the screen allows, the words over it and the buttons under it)
	local sh = UIParent:GetHeight() or 768
	f.spot:SetScale(math.max(0.4, sh * self.FIT / (card.H or 370)))
	I:Reset(card, 0, 1)
	local tint = spec.color or col or { 1, 0.82, 0.4 }
	f.glow:SetVertexColor(tint[1], tint[2], tint[3])
	CuratorOctoFull.SetSize(f.glow, (card.W or 264) * 2.6, (card.H or 370) * 2)
	f.glow:SetAlpha(0.42)
	f.rays:SetVertexColor(tint[1], tint[2], tint[3])
	CuratorOctoFull.SetSize(f.rays, (card.H or 370) * 2.4, (card.H or 370) * 2.4)
	f.rays:SetAlpha(0.22)
	f.name:SetText(spec.name or "")
	local nc = spec.nameColor or { 1, 0.82, 0.3 }
	f.name:SetTextColor(nc[1], nc[2], nc[3])
	f.line:SetText(spec.line or "")
	local lc = spec.lineColor or { 0.82, 0.82, 0.86 }
	f.line:SetTextColor(lc[1], lc[2], lc[3])
	f.extra:SetText(spec.extra or "")
	f.extra:SetTextColor(0.92, 0.84, 0.62)
	f.words:SetAlpha(1)
	f:SetAlpha(0)
	f:Show()
	f:Raise()
	GameTooltip:Hide()
	ns.Play(ns.SND.cardFlip)
	ns.Tween(0.2, function(e)
		f:SetAlpha(e)
	end, nil, Ease.outQuad, V)
	if spec.card and card.Animate then
		ns.Delay(0.3, function()
			if f:IsShown() and V.card == card then
				card:Animate(V)
			end
		end, V)
	end
	return true
end

-- A card shown somewhere (a card of UI/Card.lua or of UI/CrateCard.lua: what it shows now), looked at closely.
function V:OpenFrom(src, extra)
	if not src then
		return false
	end
	local spec = extra or {}
	if src.pick then
		spec.pick, spec.back, spec.slab = src.pick, src.backArt, src.slabInfo
	elseif src.card then
		spec.card, spec.opts, spec.slab = src.card, src.opts, src.slabInfo
	else
		return false
	end
	return self:Open(spec)
end

function V:Close()
	local f = self.frame
	if not (f and f:IsShown()) then
		return
	end
	ns.CancelOwner(V)
	ns.Play(ns.SND.close)
	ns.Tween(0.15, function(e)
		f:SetAlpha(1 - e)
	end, function()
		f:Hide()
		f:SetAlpha(1)
	end, Ease.outQuad, V)
end

function V:Showing()
	return self.frame ~= nil and self.frame:IsShown()
end
