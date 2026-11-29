-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })
local MEDIA = ns.MEDIA
local S = ns.Skin
local Hud = ns.Hud
local Ease = ns.Ease

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 19 h 09: « Faut faire la modélisation 3D et la prévisualisation et aussi
-- l'animation quand on débale la cargaisons/palette ») The pallet of the cases (Pallets.lua) on the screen.
-- * In 3D, drawn as the case (UI/CrateBox.lua) and the display (UI/Box3D.lua) are: each face cut in cells whose corners
--   are moved where the eye sees them (SetVertexOffset), in a true perspective, lit by where it faces, those turned away
--   hidden. Its pallet of pine (its deck, its blocks, the snowflake burnt in its middle one), its sixteen cases of the
--   edition (two wide, two deep, four high: their own textures, Media/<art>Front, Side, Top), the snow on them, its
--   ribbon of the Winter Veil round them both ways, crossed on their top, with no bow (his word of 20 h 18: « Le noeux
--   au dessus il est vraiment pas beau, retire le »). Each case drawn after those behind it (a frame each, its level by
--   its depth): it turns all the way round.
-- * Seen at the reseller, by his goods (UI/Merchant.lua: the pallet in the tooltip of its good, turning; a click with
--   Ctrl: inspected), inspected in the inventory (UI/CaseInventory.lua): the room darkens, it comes down turning to face
--   you; a drag turns it all the way round, the wheel brings it closer; Unpack the pallet, or Back.
-- * Unpacked: its ribbon slips off, its snow is blown away; its cases rise off it one by one, from its top, and fly
--   down to the cases to open (Cases.lua: CS:Add, in them already), counted as they land.
-- * Its sounds: the game's only (his word): a gift unwrapped, the snow, the bells of the Winter Veil.
-- * A client that cannot move the corners of a texture: its picture (Media/PalletIcon), flat.
-------------------------------------------------------------------------------
local P3 = {}
ns.Pallet3D = P3
local PU = {}
ns.PalletUI = PU

-- Its sizes, in units (a case: 1024 wide, 480 high, 596 deep, as its textures; its body 352, its lid 128); a frame W wide
-- shows the width of its stack as 0.56 of W.
local CW, CH, CD, BODY, LIDH = 1024, 480, 596, 352, 128
local GAP = 8
local SW, SD = 2 * CW + GAP, 2 * CD + GAP
local SH = 4 * CH
local PW, PD, PH = 2146, 1290, 240
local RW = 160
local TOPY = PH + SH
local K = 0.56 / SW
local MID = TOPY / 2
P3.SIZE = 16
-- the eye, from the middle of the pallet (in widths of its frame); the light of the room (from the upper left, in front)
local EYE = 3.0
local LX, LY, LZ = -0.36, 0.66, 0.66
do
	local n = math.sqrt(LX * LX + LY * LY + LZ * LZ)
	LX, LY, LZ = LX / n, LY / n, LZ / n
end
local AMB, DIF, LIFT = 0.44, 0.64, 1.10
-- At rest: seen from in front and above, turned a little to its left; how far it turns to and fro by itself.
P3.YAW, P3.PITCH = -0.40, 0.34
P3.SWAY = 0.14
local TILT_LO, TILT_HI = -0.16, 0.30
-- the order its cases leave it in: from its top down, the front ones first
P3.ORDER = {}
for lay = 3, 0, -1 do
	for _, rc in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
		P3.ORDER[CuratorOctoFull.Length(P3.ORDER) + 1] = 1 + rc[1] + 2 * rc[2] + 4 * lay
	end
end

local TEX = {
	wood = MEDIA .. "PalletWood", ribbon = MEDIA .. "PalletRibbon", snow = MEDIA .. "PalletSnow", shadow = MEDIA .. "Shadow",
	icon = MEDIA .. "PalletIcon",
}
P3.TEX = TEX

local function Part(x0, y0, x1, y1, w, h)
	return { (x0 + 0.5) / w, (y0 + 0.5) / h, (x1 - 0.5) / w, (y1 - 0.5) / h }
end
local UV = {
	front = Part(0, 0, 1024, 352, 1024, 512),
	lidFront = Part(0, 360, 1024, 488, 1024, 512),
	side = Part(0, 0, 512, 304, 512, 1024),
	lidSide = Part(0, 312, 512, 422, 512, 1024),
	top = Part(0, 0, 1024, 596, 1024, 1024),
	deck = Part(0, 0, 1024, 256, 1024, 512),
	long = Part(0, 256, 1024, 384, 1024, 512),
	short = Part(0, 384, 1024, 512, 1024, 512),
	all = { 0, 0, 1, 1 },
}
local ROLE = { front = "Front", side = "Side", top = "Top" }

local function Smooth(a, b, x)
	local t = math.max(0, math.min(1, (x - a) / (b - a)))
	return t * t * (3 - 2 * t)
end

-- (units to widths of the frame, the pallet set on its middle)
local function V3(x, y, z)
	return { x * K, (y - MID) * K, z * K }
end
local function D3(x, y, z)
	return { x * K, y * K, z * K }
end

-------------------------------------------------------------------------------
-- Faces and their layers
-------------------------------------------------------------------------------
local function NewFace(f, group, key, o, u, v, case)
	local face = { key = key, group = group, layers = {}, o0 = o, u0 = u, v0 = v, o = { 0, 0, 0 }, u = u, v = v, on = true, case = case }
	f.faces[CuratorOctoFull.Length(f.faces) + 1] = face
	return face
end

local function LayerUV(Ly)
	local uv = Ly.uv
	local du, dv = uv[3] - uv[1], uv[4] - uv[2]
	local n = 0
	for j = 1, Ly.rows do
		for i = 1, Ly.cols do
			n = n + 1
			Ly.cells[n]:SetTexCoord(uv[1] + du * (i - 1) / Ly.cols, uv[1] + du * i / Ly.cols, uv[2] + dv * (j - 1) / Ly.rows,
				uv[2] + dv * j / Ly.rows)
		end
	end
end

-- A layer: its texture, the part of the face it covers (rect), its part of the texture, how it is coloured ("light",
-- "shadow", "snow", "ribbon"), its cells.
local function NewLayer(f, face, spec)
	local cols, rows = spec.cols or 1, spec.rows or 1
	if f.q == "low" then
		cols, rows = 1, 1
	end
	local Ly = {
		tex = spec.tex, rect = spec.rect or { 0, 0, 1, 1 }, uv = spec.uv or UV.all, cols = cols, rows = rows,
		color = spec.color or "light", alpha = spec.alpha or 1, cells = {}, px = {}, py = {}, rest = {}, shown = false, role = spec.role,
	}
	for _ = 1, rows * cols do
		local t = face.group:CreateTexture(nil, spec.layer or "ARTWORK", nil, spec.sub or 0)
		if spec.tex then
			t:SetTexture(spec.tex)
		end
		if spec.blend then
			t:SetBlendMode(spec.blend)
		end
		if t.SetSnapToPixelGrid then
			t:SetSnapToPixelGrid(false)
			t:SetTexelSnappingBias(0)
		end
		t:Hide()
		Ly.cells[CuratorOctoFull.Length(Ly.cells) + 1] = t
	end
	LayerUV(Ly)
	face.layers[CuratorOctoFull.Length(face.layers) + 1] = Ly
	return Ly
end

local function ShowLayer(Ly, on)
	if Ly.shown == on then
		return
	end
	Ly.shown = on
	for _, t in ipairs(Ly.cells) do
		CuratorOctoFull.SetShown(t, on)
	end
end

-------------------------------------------------------------------------------
-- The paint
-------------------------------------------------------------------------------
local function Matrix(f)
	local cy, sy = math.cos(f.yaw), math.sin(f.yaw)
	local cp, sp = math.cos(f.pitch), math.sin(f.pitch)
	local m = f.m
	m[1], m[2], m[3] = cy, 0, sy
	m[4], m[5], m[6] = sp * sy, cp, -sp * cy
	m[7], m[8], m[9] = -cp * sy, sp, cp * cy
	return m
end

local function LayerColor(f, face, Ly, lit)
	local c = Ly.color
	if c == "shadow" then
		return 1, 1, 1, Ly.alpha * f.shadowK
	elseif c == "snow" then
		local q = 0.55 + 0.5 * lit
		return math.min(1, q), math.min(1, q), math.min(1, q * 1.04), Ly.alpha * f.snowK
	elseif c == "ribbon" then
		return math.min(1, lit * 1.05), math.min(1, lit * 1.05), math.min(1, lit * 1.05), Ly.alpha * f.ribbonK
	end
	local d = f.dim or 1
	return math.min(1, lit * d), math.min(1, lit * d), math.min(1, lit * d), Ly.alpha
end

-- (a cell rests where its corners were when it was last set: moved far from there, it is set again)
local DRIFT = 28

local function PaintFace(f, face, m)
	local W, X0, Y0 = f.W, f.X0, f.Y0
	local o0, u, v = face.o0, face.u, face.v
	local lift = face.case and face.case.lift or 0
	local ox0, oy0, oz0 = o0[1], o0[2] + lift, o0[3]
	local ox, oy, oz = m[1] * ox0 + m[2] * oy0 + m[3] * oz0, m[4] * ox0 + m[5] * oy0 + m[6] * oz0, m[7] * ox0 + m[8] * oy0 + m[9] * oz0
	local ux, uy, uz = m[1] * u[1] + m[2] * u[2] + m[3] * u[3], m[4] * u[1] + m[5] * u[2] + m[6] * u[3], m[7] * u[1] + m[8] * u[2] + m[9] * u[3]
	local vx, vy, vz = m[1] * v[1] + m[2] * v[2] + m[3] * v[3], m[4] * v[1] + m[5] * v[2] + m[6] * v[3], m[7] * v[1] + m[8] * v[2] + m[9] * v[3]
	local nx, ny, nz = vy * uz - vz * uy, vz * ux - vx * uz, vx * uy - vy * ux
	local nl = math.sqrt(nx * nx + ny * ny + nz * nz)
	if nl < 1e-9 then
		nl = 1e-9
	end
	nx, ny, nz = nx / nl, ny / nl, nz / nl
	local cx, cy, cz = ox + (ux + vx) / 2, oy + (uy + vy) / 2, oz + (uz + vz) / 2
	local tx, ty, tz = -cx, -cy, EYE - cz
	local facing = (nx * tx + ny * ty + nz * tz) / math.sqrt(tx * tx + ty * ty + tz * tz)
	local seen = face.on and facing > 0.004
	if not seen then
		for _, Ly in ipairs(face.layers) do
			ShowLayer(Ly, false)
		end
		return
	end
	local lit = (AMB + DIF * math.max(0, nx * LX + ny * LY + nz * LZ)) * LIFT
	for _, Ly in ipairs(face.layers) do
		local r, g, b, a = LayerColor(f, face, Ly, lit)
		if a <= 0.003 then
			ShowLayer(Ly, false)
		else
			local rc = Ly.rect
			local fx0, fy0, fx1, fy1 = rc[1], rc[2], rc[3], rc[4]
			local cols, rows = Ly.cols, Ly.rows
			local px, py = Ly.px, Ly.py
			local n = 0
			for j = 0, rows do
				local fy = fy0 + (fy1 - fy0) * j / rows
				local bx, by, bz = ox + vx * fy, oy + vy * fy, oz + vz * fy
				for i = 0, cols do
					local fx = fx0 + (fx1 - fx0) * i / cols
					local z = bz + uz * fx
					local kk = EYE / (EYE - z)
					n = n + 1
					px[n] = (bx + ux * fx) * kk * W + X0
					py[n] = (by + uy * fx) * kk * W + Y0
				end
			end
			local w1 = cols + 1
			local cells, R = Ly.cells, Ly.rest
			for j = 1, rows do
				for i = 1, cols do
					local c = (j - 1) * cols + i
					local ul = (j - 1) * w1 + i
					local ll = ul + w1
					local t = cells[c]
					local x1, y1, x2, y2, x3, y3, x4, y4 = px[ul], py[ul], px[ll], py[ll], px[ul + 1], py[ul + 1], px[ll + 1], py[ll + 1]
					local l = math.min(x1, x2, x3, x4)
					local rr = math.max(x1, x2, x3, x4, l + 1)
					local tp = math.max(y1, y2, y3, y4)
					local bt = math.min(y1, y2, y3, y4, tp - 1)
					local q = R[c]
					if not q or math.abs(q[1] - l) > DRIFT or math.abs(q[2] - tp) > DRIFT or math.abs(q[3] - rr) > DRIFT or math.abs(q[4] - bt) > DRIFT then
						if not q then
							q = {}
							R[c] = q
						end
						q[1], q[2], q[3], q[4] = l, tp, rr, bt
						t:ClearAllPoints()
						t:SetPoint("TOPLEFT", f, "CENTER", l, tp)
						CuratorOctoFull.SetSize(t, rr - l, tp - bt)
					end
					t:SetVertexOffset(1, x1 - q[1], y1 - q[2])
					t:SetVertexOffset(2, x2 - q[1], y2 - q[4])
					t:SetVertexOffset(3, x3 - q[3], y3 - q[2])
					t:SetVertexOffset(4, x4 - q[3], y4 - q[4])
					t:SetVertexColor(r, g, b)
					t:SetAlpha(a)
				end
			end
			ShowLayer(Ly, true)
		end
	end
end

-- Where a point of the model (in widths of the frame) is seen: x, y from the middle of the frame, and how much nearer.
local function Project(f, x, y, z)
	local m = f.m
	local rx, ry, rz = m[1] * x + m[2] * y + m[3] * z, m[4] * x + m[5] * y + m[6] * z, m[7] * x + m[8] * y + m[9] * z
	local k = EYE / (EYE - rz)
	return rx * k * f.W + f.X0, ry * k * f.W + f.Y0, k, rz
end

-- (the faces of a case: seen when nothing of the stack stands against them)
local function Here(f, col, row, lay)
	if col < 0 or col > 1 or row < 0 or row > 1 or lay < 0 or lay > 3 then
		return false
	end
	return f.cases[1 + col + 2 * row + 4 * lay].state == "on"
end

local function Expose(f)
	for _, c in ipairs(f.cases) do
		local gone = c.state == "gone"
		local free = c.state ~= "on"
		local fa = c.faces
		fa.front.on = not gone and (free or not Here(f, c.col, c.row - 1, c.lay))
		fa.back.on = not gone and (free or not Here(f, c.col, c.row + 1, c.lay))
		fa.left.on = not gone and (free or not Here(f, c.col - 1, c.row, c.lay))
		fa.right.on = not gone and (free or not Here(f, c.col + 1, c.row, c.lay))
		fa.top.on = not gone and (free or not Here(f, c.col, c.row, c.lay + 1))
	end
	f.exposed = true
end

-- (each case after those behind it)
local function Order(f, m)
	for _, c in ipairs(f.cases) do
		local x, y, z = c.mid[1], c.mid[2] + c.lift, c.mid[3]
		c.depth = m[7] * x + m[8] * y + m[9] * z
	end
	table.sort(f.order, function(a, b)
		return f.cases[a].depth < f.cases[b].depth
	end)
	local base = f:GetFrameLevel()
	f.under:SetFrameLevel(base + 1)
	f.base:SetFrameLevel(base + 2)
	for k, i in ipairs(f.order) do
		local g = f.cases[i].group
		if g.lv ~= base + 2 + k then
			g.lv = base + 2 + k
			g:SetFrameLevel(g.lv)
		end
	end
	f.snowG:SetFrameLevel(base + 20)
	f.ribbonG:SetFrameLevel(base + 21)
end

local function Paint(f)
	if f.flat then
		return
	end
	local m = Matrix(f)
	if not f.exposed then
		Expose(f)
	end
	Order(f, m)
	for _, face in ipairs(f.faces) do
		PaintFace(f, face, m)
	end
end
P3.Paint = Paint

-------------------------------------------------------------------------------
-- A pallet
-------------------------------------------------------------------------------
-- P3.New(parent, width, quality): a frame width x 0.86 width, the pallet in it (quality: "high", "mid", "low": the cells
-- of its faces). f:SetEdition(ed), f:SetView(yaw, pitch), f:SetIdle(on), f:SetDraggable(on), f:Reset(),
-- f:SetRibbon(k), f:SetSnow(k), f:SetCase(i, state, lift), f:CaseScreen(i), f:TopScreen().
function P3.New(parent, width, quality)
	local W = width
	local f = CreateFrame("Frame", nil, parent)
	CuratorOctoFull.SetSize(f, W, W * 0.86)
	f.W = W
	f.q = quality or (W >= 300 and "high" or (W >= 160 and "mid" or "low"))
	f.flat = not ns.Can3D()
	f.X0, f.Y0 = 0, -W * 0.02
	f.yaw, f.pitch = P3.YAW, P3.PITCH
	f.m = {}
	f.faces, f.cases, f.order = {}, {}, {}
	f.ribbonK, f.snowK, f.shadowK = 1, 1, 1
	for k, fn in pairs(P3.methods) do
		f[k] = fn
	end
	if f.flat then
		f.pic = f:CreateTexture(nil, "ARTWORK")
		f.pic:SetTexture(TEX.icon)
		CuratorOctoFull.SetSize(f.pic, W, W)
		f.pic:SetPoint("CENTER")
		return f
	end
	local hi = f.q == "high"
	local function C(n)
		return hi and n or math.max(1, math.floor(n / 2 + 0.5))
	end
	local function Group()
		local g = CreateFrame("Frame", nil, f)
		g:SetAllPoints()
		return g
	end
	f.under, f.base = Group(), Group()
	-- its shadow on the ground
	local sh = NewFace(f, f.under, "shadow", V3(-PW * 0.66, -2, -PD * 0.84), D3(PW * 1.32, 0, 0), D3(0, 0, PD * 1.68))
	NewLayer(f, sh, { tex = TEX.shadow, color = "shadow", alpha = 0.95, layer = "BACKGROUND", cols = C(2), rows = 1 })
	-- the pallet: its deck, its four sides
	local deck = NewFace(f, f.base, "deck", V3(-PW / 2, PH, -PD / 2), D3(PW, 0, 0), D3(0, 0, PD))
	NewLayer(f, deck, { tex = TEX.wood, uv = UV.deck, cols = C(4), rows = C(2) })
	local pf = NewFace(f, f.base, "pf", V3(-PW / 2, PH, PD / 2), D3(PW, 0, 0), D3(0, -PH, 0))
	NewLayer(f, pf, { tex = TEX.wood, uv = UV.long, cols = C(4), rows = 1 })
	local pb = NewFace(f, f.base, "pb", V3(PW / 2, PH, -PD / 2), D3(-PW, 0, 0), D3(0, -PH, 0))
	NewLayer(f, pb, { tex = TEX.wood, uv = UV.long, cols = C(4), rows = 1 })
	local pl = NewFace(f, f.base, "pl", V3(-PW / 2, PH, -PD / 2), D3(0, 0, PD), D3(0, -PH, 0))
	NewLayer(f, pl, { tex = TEX.wood, uv = UV.short, cols = C(3), rows = 1 })
	local pr = NewFace(f, f.base, "pr", V3(PW / 2, PH, PD / 2), D3(0, 0, -PD), D3(0, -PH, 0))
	NewLayer(f, pr, { tex = TEX.wood, uv = UV.short, cols = C(3), rows = 1 })
	-- its cases
	local lid = LIDH / CH
	for lay = 0, 3 do
		for row = 0, 1 do
			for col = 0, 1 do
				local i = 1 + col + 2 * row + 4 * lay
				local x0 = -SW / 2 + col * (CW + GAP)
				local x1 = x0 + CW
				local zf = SD / 2 - row * (CD + GAP)
				local zb = zf - CD
				local y0 = PH + lay * CH
				local y1 = y0 + CH
				local g = Group()
				local c = { i = i, col = col, row = row, lay = lay, group = g, state = "on", lift = 0, faces = {}, layers = {} }
				c.mid = V3((x0 + x1) / 2, (y0 + y1) / 2, (zf + zb) / 2)
				c.x0, c.x1, c.zf, c.zb, c.y0, c.y1 = x0, x1, zf, zb, y0, y1
				f.cases[i] = c
				f.order[CuratorOctoFull.Length(f.order) + 1] = i
				local fr = NewFace(f, g, "front", V3(x0, y1, zf), D3(CW, 0, 0), D3(0, -CH, 0), c)
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, fr, { role = "front", uv = UV.lidFront, rect = { 0, 0, 1, lid }, cols = C(2), rows = 1 })
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, fr, { role = "front", uv = UV.front, rect = { 0, lid, 1, 1 }, cols = C(2), rows = C(2) })
				local bk = NewFace(f, g, "back", V3(x1, y1, zb), D3(-CW, 0, 0), D3(0, -CH, 0), c)
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, bk, { role = "front", uv = UV.lidFront, rect = { 0, 0, 1, lid }, cols = C(2), rows = 1 })
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, bk, { role = "front", uv = UV.front, rect = { 0, lid, 1, 1 }, cols = C(2), rows = C(2) })
				local le = NewFace(f, g, "left", V3(x0, y1, zb), D3(0, 0, CD), D3(0, -CH, 0), c)
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, le, { role = "side", uv = UV.lidSide, rect = { 0, 0, 1, lid }, cols = 1, rows = 1 })
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, le, { role = "side", uv = UV.side, rect = { 0, lid, 1, 1 }, cols = C(2), rows = C(2) })
				local ri = NewFace(f, g, "right", V3(x1, y1, zf), D3(0, 0, -CD), D3(0, -CH, 0), c)
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, ri, { role = "side", uv = UV.lidSide, rect = { 0, 0, 1, lid }, cols = 1, rows = 1 })
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, ri, { role = "side", uv = UV.side, rect = { 0, lid, 1, 1 }, cols = C(2), rows = C(2) })
				local tp = NewFace(f, g, "top", V3(x0, y1, zb), D3(CW, 0, 0), D3(0, 0, CD), c)
				c.layers[CuratorOctoFull.Length(c.layers) + 1] = NewLayer(f, tp, { role = "top", uv = UV.top, cols = C(2), rows = C(2) })
				c.faces = { front = fr, back = bk, left = le, right = ri, top = tp }
			end
		end
	end
	-- the snow on their top
	f.snowG = Group()
	local sn = NewFace(f, f.snowG, "snow", V3(-SW / 2, TOPY + 3, -SD / 2), D3(SW, 0, 0), D3(0, 0, SD))
	NewLayer(f, sn, { tex = TEX.snow, color = "snow", cols = C(2), rows = C(2) })
	-- its ribbon, once round its width, once round its depth (its top, its sides)
	f.ribbonG = Group()
	local r, e1, e2 = RW / 2, 6, 10
	local function Band(key, o, u, v)
		local b = NewFace(f, f.ribbonG, key, o, u, v)
		NewLayer(f, b, { tex = TEX.ribbon, color = "ribbon", cols = C(3), rows = 1 })
	end
	Band("rxt", V3(-SW / 2, TOPY + e1, -r), D3(SW, 0, 0), D3(0, 0, RW))
	Band("rxr", V3(SW / 2 + e1, TOPY, -r), D3(0, -SH, 0), D3(0, 0, RW))
	Band("rxl", V3(-SW / 2 - e1, TOPY, r), D3(0, -SH, 0), D3(0, 0, -RW))
	Band("rzt", V3(r, TOPY + e2, -SD / 2), D3(0, 0, SD), D3(-RW, 0, 0))
	Band("rzf", V3(r, TOPY, SD / 2 + e1), D3(0, -SH, 0), D3(-RW, 0, 0))
	Band("rzb", V3(-r, TOPY, -SD / 2 - e1), D3(0, -SH, 0), D3(RW, 0, 0))
	f.ribbonFaces = {}
	for _, face in ipairs(f.faces) do
		if face.group == f.ribbonG then
			f.ribbonFaces[CuratorOctoFull.Length(f.ribbonFaces) + 1] = face
		end
	end
	f:SetEdition("veil1")
	Paint(f)
	return f
end

-------------------------------------------------------------------------------
-- What a pallet does
-------------------------------------------------------------------------------
local M = {}
P3.methods = M

function M:Paint()
	Paint(self)
end

-- The cases on it: those of an edition (their textures, Pallets.lua: PL.EDITIONS[ed].art).
function M:SetEdition(ed)
	local def = ns.Pallets and ns.Pallets.EDITIONS[ed or ""]
	local art = (def and def.art) or "CrateVeil1"
	if self.art == art or self.flat then
		return
	end
	self.art = art
	for _, c in ipairs(self.cases) do
		for _, Ly in ipairs(c.layers) do
			local tex = MEDIA .. ns.CaseTexture(art .. ROLE[Ly.role])
			Ly.tex = tex
			for _, t in ipairs(Ly.cells) do
				t:SetTexture(tex)
			end
		end
	end
	Paint(self)
end

function M:SetView(yaw, pitch)
	if self.flat then
		return
	end
	self.yaw, self.pitch = yaw or P3.YAW, math.max(0.02, pitch or P3.PITCH)
	Paint(self)
end

function M:GetView()
	return self.yaw, self.pitch
end

-- All of it as it came: its cases on it, its ribbon tied, its snow.
function M:Reset()
	for _, c in ipairs(self.cases) do
		c.state, c.lift = "on", 0
	end
	self.exposed = false
	self.ribbonK, self.snowK = 1, 1
	for _, face in ipairs(self.ribbonFaces or {}) do
		face.on = true
	end
	Paint(self)
end

-- Its ribbon (k: 0 gone, 1 tied), its snow.
function M:SetRibbon(k)
	self.ribbonK = math.max(0, math.min(1, k or 0))
	for _, face in ipairs(self.ribbonFaces or {}) do
		face.on = self.ribbonK > 0
	end
end

function M:SetSnow(k)
	self.snowK = math.max(0, math.min(1, k or 0))
end

-- A case of it (i: 1 to 16): "on" the stack, "rise" (lifted off it: lift, in widths of the frame), "gone".
function M:SetCase(i, state, lift)
	local c = self.cases[i]
	if not c then
		return
	end
	if c.state ~= state then
		c.state = state
		self.exposed = false
	end
	c.lift = lift or 0
end

function M:CaseState(i)
	local c = self.cases[i]
	return c and c.state
end

-- Where the eye sees a case: the middle of its front, x and y from the middle of the frame, its width there, and the
-- turn it is seen at.
function M:CaseScreen(i)
	local c = self.cases[i]
	if not c or self.flat then
		return 0, 0, self.W * 0.28
	end
	Matrix(self)
	local x, y, k = Project(self, c.mid[1], c.mid[2] + c.lift, c.mid[3])
	return x, y, CW * K * k * self.W
end

-- Where the eye sees the middle of its top (where its ribbon crosses).
function M:TopScreen()
	if self.flat then
		return 0, self.W * 0.3
	end
	Matrix(self)
	local x, y = Project(self, 0, (TOPY - MID) * K, 0)
	return x, y
end

-- Darker (k: its light, 1 as it is).
function M:SetDim(k)
	self.dim = k
	Paint(self)
end

-- It turns slowly by itself, a drag turns it all the way round and leans it.
local function Idle(self, elapsed)
	self.t = (self.t or 0) + elapsed
	local t = self.t
	local yaw = (self.baseYaw or P3.YAW) + math.sin(t * 0.38) * (self.sway or P3.SWAY)
	local pitch = (self.basePitch or P3.PITCH) + math.sin(t * 0.27) * 0.02
	if self.dragging then
		local x, y = GetCursorPosition()
		local s = CuratorOctoFull.GetEffectiveScale(self)
		self.dragOff = self.dragYaw0 + (x / s - self.dragX0) * 0.011
		if y and self.dragY0 then
			self.tiltOff = math.max(TILT_LO, math.min(TILT_HI, (self.dragTilt0 or 0) - (y / s - self.dragY0) * 0.005))
		end
	elseif not self.keepTurn then
		-- (let go: it comes back to its turn by itself, the nearest way)
		local v = self.dragOff
		if v and v ~= 0 then
			local tau = 2 * math.pi
			v = (CuratorOctoFull.Mod((v + math.pi) , tau)) - math.pi
			v = v * math.max(0, 1 - elapsed * 1.6)
			self.dragOff = math.abs(v) < 0.002 and 0 or v
		end
		local w = self.tiltOff
		if w and w ~= 0 then
			w = w * math.max(0, 1 - elapsed * 2.0)
			self.tiltOff = math.abs(w) < 0.002 and 0 or w
		end
	end
	self.yaw = yaw + (self.dragOff or 0)
	self.pitch = math.max(0.02, pitch + (self.tiltOff or 0))
	self.since = (self.since or 0) + elapsed
	if self.dragging or self.since >= 0.033 then
		self.since = 0
		Paint(self)
	end
end

function M:SetIdle(on)
	if self.flat then
		return
	end
	self.idle = on and true or false
	CuratorOctoFull.SetScript(self, "OnUpdate", on and Idle or nil)
end

function M:SetDraggable(on)
	if self.flat then
		return
	end
	self:EnableMouse(on and true or false)
	if not on then
		self.dragging = false
		CuratorOctoFull.SetScript(self, "OnMouseDown", nil)
		CuratorOctoFull.SetScript(self, "OnMouseUp", nil)
		return
	end
	CuratorOctoFull.SetScript(self, "OnMouseDown", function(b)
		local x, y = GetCursorPosition()
		local s = CuratorOctoFull.GetEffectiveScale(b)
		b.dragging = true
		b.dragX0, b.dragY0 = x / s, y and y / s or nil
		b.dragYaw0, b.dragTilt0 = b.dragOff or 0, b.tiltOff or 0
	end)
	CuratorOctoFull.SetScript(self, "OnMouseUp", function(b)
		b.dragging = false
	end)
end

-------------------------------------------------------------------------------
-- Its sounds (the game's only: his word)
-------------------------------------------------------------------------------
-- (a gift unwrapped, paper torn; the cloth of a parcel; the snow of the weather; the bells of the Winter Veil; the
-- cases flying, landing: as the boosters of a display)
PU.SND = {
	land = { 1201 },
	untie = { 2580, 1161 },
	cloth = { { file = 567565 }, 1161 },
	snow = { { file = 538989 }, { file = 538984 } },
	bell = { 6595, 6594 },
	whoosh = { 7080 },
	tick = { 1221 },
	done = { 888 },
}

local function Sound(list)
	local CR = ns.CrateUI
	if CR and CR.PlayAny then
		return CR.PlayAny(list)
	end
	return ns.Play(list)
end
PU.Sound = Sound

-------------------------------------------------------------------------------
-- The scene: inspected, unpacked
-------------------------------------------------------------------------------
local SCENE = {}
local GOLD = S.GOLD
local GREEN = { 0.35, 0.92, 0.55 }
local SNOWC = { 0.92, 0.96, 1 }
local PAL_W, PAL_Y = 540, 46       -- the pallet, from the middle of the screen
local PILE_Y, PILE_W = -236, 120   -- the cases to open, under it
-- the moments (seconds): it comes down, it settles; its ribbon, its snow; its cases rise (one every STEP), fly down to
-- the cases to open; the last one landed, the end
local INTRO, SETTLE = 0.85, 0.45
local RIBBON_T, SNOW_T = 0.40, 0.45
local STEP, RISE, FLY, OUTRO = 0.17, 0.24, 0.62, 1.6
local DROP = 190
local YAW1 = -0.30
local ZOOM_MIN, ZOOM_MAX, ZOOM_STEP = 0.8, 1.35, 0.09
local BACK = 0.45
local RISE_UP = 0.05 -- (how far a case rises off the stack before it flies: in widths of the frame)
local SPRITES = 6

local function Name(ed)
	local PL = ns.Pallets
	return PL and PL:Name(ed) or "?"
end

local function CaseName(ed)
	local def = ns.Crates and ns.Crates[ed]
	return L[(def and def.title) or "Test case"]
end

local function Count(ed)
	local CS = ns.Cases
	return CS and CS:Count(ed) or 0
end

-- The pallet where it is, from the middle of the screen.
local function Place(cer, y)
	cer.palY = y
	local p = cer.f.pallet
	p:ClearAllPoints()
	p:SetPoint("CENTER", cer.f, "CENTER", 0, y / (p:GetScale() or 1))
end

function PU:Scene()
	if self.scene then
		return self.scene
	end
	local f = CreateFrame("Button", "CuratorPalletScene", UIParent)
	f:SetAllPoints()
	f:SetFrameStrata("FULLSCREEN_DIALOG")
	f:SetFrameLevel(200)
	f:EnableMouse(true)
	f:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	CuratorOctoFull.SetScript(f, "OnClick", function()
		-- (inspected: only Back puts it back; unpacked, a click goes to its end)
		local cer = PU.cer
		if cer and cer.inspect then
			return
		end
		PU:Skip()
	end)
	CuratorOctoFull.SetScript(f, "OnMouseWheel", function(_, delta)
		PU:Zoom(delta)
	end)
	CuratorOctoFull.SetScript(f, "OnHide", function()
		if PU.cer then
			PU:Close(true)
		end
	end)
	if UISpecialFrames then
		CuratorOctoFull.Insert(UISpecialFrames, "CuratorPalletScene")
	end
	f:Hide()
	f.dim = f:CreateTexture(nil, "BACKGROUND")
	f.dim:SetAllPoints()
	CuratorOctoFull.ColorTexture(f.dim, 0.01, 0.015, 0.03, 0.88)
	f.vig = f:CreateTexture(nil, "BACKGROUND", nil, 1)
	f.vig:SetAllPoints()
	f.vig:SetTexture(MEDIA .. "Vignette")
	f.rays = f:CreateTexture(nil, "BORDER")
	f.rays:SetTexture(MEDIA .. "Rays")
	f.rays:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(f.rays, 900, 900)
	f.rays:SetPoint("CENTER", 0, PAL_Y + 60)
	f.rays:SetVertexColor(0.55, 0.85, 1)
	f.rays:SetAlpha(0)
	f.spot = f:CreateTexture(nil, "BORDER", nil, 1)
	f.spot:SetTexture(MEDIA .. "Spotlight")
	f.spot:SetBlendMode("ADD")
	f.spot:SetWidth(700)
	f.spot:SetPoint("TOP", f, "TOP", 0, 80)
	f.spot:SetPoint("BOTTOM", f, "CENTER", 0, PAL_Y - 190)
	f.spot:SetVertexColor(0.85, 0.93, 1)
	f.spot:SetAlpha(0.3)
	f.title = S.Text(f, "GameFontNormalHuge")
	f.title:SetPoint("CENTER", 0, PAL_Y + 318)
	f.title:SetTextColor(GOLD[1], GOLD[2], GOLD[3])
	f.sub = S.Text(f, "GameFontHighlight")
	f.sub:SetPoint("TOP", f.title, "BOTTOM", 0, -8)
	f.sub:SetTextColor(0.88, 0.9, 0.94)
	f.have = S.Text(f, "GameFontHighlight")
	f.have:SetPoint("TOP", f.sub, "BOTTOM", 0, -6)
	f.have:SetTextColor(1, 0.92, 0.75)
	f.have:Hide()
	f.pallet = P3.New(f, PAL_W, "high")
	f.pallet:SetPoint("CENTER", 0, PAL_Y)
	-- where its cases fly to: the cases to open, counted
	local pile = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(pile, PILE_W * 1.4, PILE_W)
	pile:SetPoint("CENTER", 0, PILE_Y)
	f.pile = pile
	f.dest = ns.CrateBox.New(pile, PILE_W)
	f.dest:SetPoint("CENTER", pile, "CENTER", 0, 0)
	f.dest:SetFrameLevel(pile:GetFrameLevel() + 2)
	f.destCount = Hud.Text(pile, 26, "OUTLINE", "OVERLAY", 3)
	f.destCount:SetPoint("LEFT", f.dest, "RIGHT", 6, 0)
	f.destCount:SetTextColor(1, 0.86, 0.45)
	f.destLabel = S.Text(f, "GameFontHighlightSmall")
	f.destLabel:SetPoint("TOP", pile, "BOTTOM", 0, 4)
	f.destLabel:SetTextColor(0.66, 0.66, 0.7)
	f.hint = S.Text(f, "GameFontDisableSmall")
	f.hint:SetPoint("BOTTOM", 0, 50)
	f.hint:SetText(L["Click to skip"])
	-- inspected: Unpack the pallet, Back
	local ctl = CreateFrame("Frame", nil, f)
	CuratorOctoFull.SetSize(ctl, 400, 40)
	ctl:SetPoint("CENTER", f, "CENTER", 0, PILE_Y + 10)
	ctl:SetFrameLevel(f:GetFrameLevel() + 30)
	ctl:Hide()
	f.ctl = ctl
	ctl.open = Hud.ClaimButton(ctl, 250, 34, L["Unpack the pallet"])
	ctl.open:SetPoint("LEFT", ctl, "LEFT", 0, 0)
	CuratorOctoFull.SetScript(ctl.open, "OnClick", function()
		PU:InspectOpen()
	end)
	ctl.open.tip = function(self)
		local cer = PU.cer
		if not cer then
			return
		end
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Unpack the pallet"], 1, 1, 1)
		GameTooltip:AddLine(L["Its 16 cases go among your cases to open."], GOLD[1], GOLD[2], GOLD[3], true)
		local _, why = ns.Pallets:CanOpen(cer.ed)
		local DU = ns.DisplaysUI
		if why and DU and DU.WHY[why] then
			GameTooltip:AddLine(L[DU.WHY[why]], 1, 0.45, 0.4, true)
		end
		GameTooltip:Show()
	end
	ctl.back = S.Button(ctl, L["Back"], 130, 26)
	ctl.back:SetPoint("RIGHT", ctl, "RIGHT", 0, 0)
	CuratorOctoFull.SetScript(ctl.back, "OnClick", function()
		ns.Play(ns.SND.close)
		PU:Close()
	end)
	local fx = CreateFrame("Frame", nil, f)
	fx:SetAllPoints()
	fx:SetFrameLevel(f:GetFrameLevel() + 40)
	f.fx = fx
	f.sparks = ns.Particles:New(fx, 180)
	f.flakes = ns.Particles:New(fx, 90, "Twinkle")
	f.flash = fx:CreateTexture(nil, "OVERLAY")
	f.flash:SetTexture(MEDIA .. "Glow")
	f.flash:SetBlendMode("ADD")
	CuratorOctoFull.SetSize(f.flash, PAL_W * 1.1, PAL_W * 0.7)
	f.flash:SetAlpha(0)
	-- (the cases on their way, above it all)
	f.sprites = {}
	for i = 1, SPRITES do
		local sp = ns.CrateBox.New(fx, 150)
		sp:Hide()
		f.sprites[i] = sp
	end
	f.t = 0
	CuratorOctoFull.SetScript(f, "OnUpdate", function(self, elapsed)
		self.t = self.t + elapsed
		CuratorOctoFull.SetRotation(self.rays, self.t * 0.1)
	end)
	self.scene = f
	return f
end

local function PaintDest(f, n)
	f.destCount:SetText("x" .. n)
end

local function FreeSprite(f)
	for _, sp in ipairs(f.sprites) do
		if not sp.busy then
			return sp
		end
	end
	return nil
end

local function HideSprites(f)
	for _, sp in ipairs(f.sprites) do
		sp.busy = nil
		sp:Hide()
	end
end

-- The pallet, the room: made ready, it comes down turning to face you and settles. inspect: it stays there, turning
-- slowly, to be looked at, until it is unpacked (PU:InspectOpen) or put back; else it is unpacked at once (PU:Play).
function PU:Present(ed, inspect)
	local f = self:Scene()
	ns.CancelOwner(SCENE)
	HideSprites(f)
	f.sparks:Clear()
	f.flakes:Clear()
	local cer = { ed = ed, f = f, landed = 0, palY = PAL_Y, inspect = inspect and true or false }
	self.cer = cer
	if ns.Toast and ns.Toast.Hold then
		ns.Toast:Hold()
	end
	GameTooltip:Hide()
	f.title:SetText(Name(ed))
	-- (1.15.3: the pallets of the Christmas Market, of another edition, tied with the ribbon of the Winter Veil too)
	f.sub:SetText(ed == "veil1" and L["16 cases of the Winter Veil, tied with its ribbon"] or L["16 cases, tied with the ribbon of the Winter Veil"])
	local p = f.pallet
	p:SetIdle(false)
	p:SetDraggable(false)
	p.dragging, p.dragOff, p.tiltOff = false, 0, 0
	p:SetScale(1)
	p:SetAlpha(0)
	p:SetEdition(ed)
	p:Reset()
	p:SetView(-1.2, 0.12)
	Place(cer, PAL_Y + DROP)
	local art = ns.Pallets.EDITIONS[ed] and ns.Pallets.EDITIONS[ed].art
	f.dest:SetArt(art)
	f.dest:SetView(ns.CrateBox.YAW, ns.CrateBox.PITCH)
	-- (the case of the cases to open turns slowly by itself, jolted as each one lands)
	f.dest.t = 0
	f.dest:SetIdle(true)
	for _, sp in ipairs(f.sprites) do
		sp:SetArt(art)
	end
	f.pile:SetAlpha(0)
	f.destLabel:SetText(L["Cases to open"])
	f.destLabel:SetAlpha(cer.inspect and 0 or 1)
	cer.after = Count(ed)
	cer.before = cer.inspect and cer.after or math.max(0, cer.after - P3.SIZE)
	PaintDest(f, cer.before)
	local n = ns.Pallets:Count(ed)
	f.have:SetText(n == 1 and L["1 pallet to unpack"] or string.format(L["%d pallets to unpack"], n))
	f.have:SetAlpha(1)
	CuratorOctoFull.SetShown(f.have, cer.inspect)
	f.ctl:SetAlpha(0)
	CuratorOctoFull.SetShown(f.ctl, cer.inspect)
	f.hint:SetText(cer.inspect and L["Drag it to turn it · Mouse wheel to bring it closer"] or L["Click to skip"])
	f:EnableMouseWheel(cer.inspect)
	f.rays:SetAlpha(0)
	f.flash:SetAlpha(0)
	f:SetAlpha(0)
	f:Show()
	f:Raise()
	ns.Play(ns.SND.open)
	ns.Tween(0.3, function(e)
		f:SetAlpha(e)
	end, nil, Ease.outQuad, SCENE)
	local yaw1, pitch1 = YAW1, P3.PITCH
	ns.Tween(INTRO, function(e, raw)
		Place(cer, PAL_Y + DROP * (1 - Ease.outBack(raw)))
		p:SetAlpha(math.min(1, raw * 2.5))
		p:SetView(-1.2 + (yaw1 + 1.2) * e, 0.12 + (pitch1 - 0.12) * e)
		if not cer.inspect then
			f.pile:SetAlpha(raw)
		end
		f.rays:SetAlpha(0.2 * raw)
	end, function()
		Place(cer, PAL_Y)
		Sound(PU.SND.land)
		-- (the snow it shakes off where it lands)
		f.flakes:Burst(0, PAL_Y - PAL_W * 0.3, SNOWC, 22, 150, 0.8, 9, 0.5)
	end, Ease.outCubic, SCENE)
	ns.Delay(INTRO, function()
		ns.Tween(SETTLE, function(e)
			p:SetView(yaw1 + 0.06 * e, pitch1)
			f.spot:SetAlpha(0.3 + 0.2 * e)
		end, function()
			if PU.cer == cer and cer.inspect then
				p.baseYaw, p.basePitch, p.t = yaw1 + 0.06, pitch1, 0
				p:SetIdle(true)
				p:SetDraggable(true)
				ns.Tween(0.3, function(e)
					f.ctl:SetAlpha(e)
				end, nil, Ease.outQuad, SCENE)
			end
		end, Ease.inOutQuad, SCENE)
	end, SCENE)
	return cer
end

-- One case landed among those to open.
function PU:Land(cer)
	if self.cer ~= cer then
		return
	end
	local f = cer.f
	cer.landed = cer.landed + 1
	PaintDest(f, math.min(cer.after, cer.before + cer.landed))
	if CuratorOctoFull.Mod(cer.landed , 2) == 1 then
		ns.Play(ns.SND.tick)
	end
	f.dest:Kick(0.35)
	f.sparks:Burst(0, PILE_Y + 6, GOLD, 6, 90, 0.45, 11)
	if cer.landed >= P3.SIZE then
		self:Last(cer)
	end
end

-- A case off the stack: it flies on, turning, down to the cases to open, smaller as it goes.
local function Fly(cer, i)
	local f = cer.f
	local p = f.pallet
	local sp = FreeSprite(f)
	local x0, y0, w0 = p:CaseScreen(i)
	local sc = p:GetScale() or 1
	x0, y0, w0 = x0 * sc, y0 * sc + cer.palY, w0 * sc
	p:SetCase(i, "gone")
	p:Paint()
	if not sp then
		PU:Land(cer)
		return
	end
	sp.busy = true
	local yaw0, pitch0 = p:GetView()
	local x1, y1 = 0, PILE_Y
	local s0, s1 = w0 / (150 * 0.62), PILE_W / 150
	local side = (x0 >= 0) and 1 or -1
	local cx, cy = x0 * 1.35 + side * 110, math.max(y0, y1) + 90
	local yaw1, pitch1 = ns.CrateBox.YAW, ns.CrateBox.PITCH
	sp:SetScale(s0)
	sp:SetView(yaw0, pitch0)
	sp:ClearAllPoints()
	sp:SetPoint("CENTER", f.fx, "CENTER", x0 / s0, y0 / s0)
	sp:SetAlpha(1)
	sp:Show()
	local last = 0
	ns.Tween(FLY, function(e, raw)
		local x = (1 - e) ^ 2 * x0 + 2 * (1 - e) * e * cx + e * e * x1
		local y = (1 - e) ^ 2 * y0 + 2 * (1 - e) * e * cy + e * e * y1
		local s = (s0 + (s1 - s0) * e) * (1 + 0.15 * math.sin(math.pi * raw))
		sp:SetScale(s)
		sp:ClearAllPoints()
		sp:SetPoint("CENTER", f.fx, "CENTER", x / s, y / s)
		sp:SetView(yaw0 + (yaw1 - yaw0) * e + side * 0.9 * math.sin(math.pi * raw), pitch0 + (pitch1 - pitch0) * e)
		if raw - last > 0.08 then
			last = raw
			f.flakes:Burst(x, y, SNOWC, 1, 26, 0.5, 7)
		end
	end, function()
		sp:Hide()
		sp.busy = nil
		PU:Land(cer)
	end, Ease.inOutQuad, SCENE)
end

-- A case rises off the stack (lifted), then flies.
local function Rise(cer, i)
	local p = cer.f.pallet
	if CuratorOctoFull.Mod(cer.risen , 4) == 0 then
		ns.Play(ns.SND.whoosh)
	end
	cer.risen = cer.risen + 1
	p:SetCase(i, "rise", 0)
	ns.Tween(RISE, function(e)
		p:SetCase(i, "rise", RISE_UP * e)
		p:Paint()
	end, function()
		if PU.cer == cer then
			Fly(cer, i)
		end
	end, Ease.outQuad, SCENE)
end

-- Unpacked: its ribbon slips off, its snow is blown away; its cases rise and fly, one by one.
function PU:Unpack(cer)
	local f = cer.f
	local p = f.pallet
	cer.opened, cer.risen = true, 0
	local t = 0
	-- its ribbon slips off (a light where it crosses on its top: untied there)
	ns.Delay(t, function()
		Sound(PU.SND.untie)
		Sound(PU.SND.cloth)
		local tx, ty = p:TopScreen()
		local sc = p:GetScale() or 1
		tx, ty = tx * sc, ty * sc + cer.palY
		f.sparks:Burst(tx, ty, GOLD, 22, 170, 0.6, 12)
		f.sparks:Burst(tx, ty, GREEN, 18, 150, 0.6, 12)
		f.flash:ClearAllPoints()
		f.flash:SetPoint("CENTER", f, "CENTER", tx, ty)
		f.flash:SetVertexColor(0.7, 1, 0.8)
		f.flash:SetAlpha(0.6)
		ns.Tween(RIBBON_T, function(_, raw)
			p:SetRibbon(1 - raw)
			f.flash:SetAlpha(0.6 * (1 - raw))
			p:Paint()
		end, function()
			p:SetRibbon(0)
			f.flash:SetAlpha(0)
			p:Paint()
		end, Ease.linear, SCENE)
		for k = 1, 4 do
			local x, y = p:CaseScreen(P3.ORDER[k])
			local sc = p:GetScale() or 1
			f.sparks:Burst(x * sc, y * sc + cer.palY, GREEN, 6, 120, 0.5, 9)
		end
	end, SCENE)
	t = t + RIBBON_T
	-- its snow, blown away
	ns.Delay(t, function()
		Sound(PU.SND.snow)
		local tx, ty = p:TopScreen()
		local sc = p:GetScale() or 1
		f.flakes:Burst(tx * sc, ty * sc + cer.palY, SNOWC, 40, 230, 1.1, 10, 0.6)
		ns.Tween(SNOW_T, function(_, raw)
			p:SetSnow(1 - raw)
			p:Paint()
		end, nil, Ease.outQuad, SCENE)
		f.rays:SetAlpha(0.35)
	end, SCENE)
	t = t + SNOW_T * 0.7
	-- its cases, one by one
	for k, i in ipairs(P3.ORDER) do
		local k, i = k, i; ns.Delay(t + (k - 1) * STEP, function()
			if PU.cer == cer then
				Rise(cer, i)
			end
		end, SCENE)
	end
end

-- A pallet unpacked at once (its cases among those to open already).
function PU:Play(ed)
	local cer = self:Present(ed, false)
	ns.Delay(INTRO + SETTLE, function()
		if PU.cer == cer then
			PU:Unpack(cer)
		end
	end, SCENE)
	return cer
end

function PU:Zoom(delta)
	local cer = self.cer
	if not (cer and cer.inspect) then
		return
	end
	local p = cer.f.pallet
	local z0 = p:GetScale() or 1
	local z1 = math.max(ZOOM_MIN, math.min(ZOOM_MAX, (cer.zoomTo or z0) + ((delta or 0) > 0 and ZOOM_STEP or -ZOOM_STEP)))
	cer.zoomTo = z1
	if cer.zoomTw then
		ns.CancelTween(cer.zoomTw)
	end
	cer.zoomTw = ns.Tween(0.18, function(e)
		p:SetScale(z0 + (z1 - z0) * e)
		Place(cer, PAL_Y)
	end, function()
		cer.zoomTw = nil
	end, Ease.outQuad, SCENE)
end

-- Unpack the pallet, while it is inspected: its cases among those to open (PL:Open), it turns back to face you, the
-- cases to open come under it, then it is unpacked. True, or false and why.
function PU:InspectOpen()
	local cer = self.cer
	if not (cer and cer.inspect) then
		return false
	end
	local f = cer.f
	local ok, why = ns.Pallets:Open(cer.ed)
	if not ok then
		ns.Play(ns.SND.close)
		local DU = ns.DisplaysUI
		if why and DU and DU.WHY[why] then
			ns.Print(L[DU.WHY[why]])
		end
		return false, why
	end
	cer.inspect, cer.opened = false, true
	cer.after = Count(cer.ed)
	cer.before = math.max(0, cer.after - P3.SIZE)
	PaintDest(f, cer.before)
	local p = f.pallet
	p:SetIdle(false)
	p:SetDraggable(false)
	p.dragging = false
	if cer.zoomTw then
		ns.CancelTween(cer.zoomTw)
		cer.zoomTw = nil
	end
	f:EnableMouseWheel(false)
	f.hint:SetText(L["Click to skip"])
	GameTooltip:Hide()
	ns.Play(ns.SND.click)
	local yaw0, pitch0 = p:GetView()
	-- (the nearest way back to its turn)
	local tau = 2 * math.pi
	local yaw1, pitch1 = YAW1 + 0.06, P3.PITCH
	yaw0 = yaw1 + (CuratorOctoFull.Mod((yaw0 - yaw1 + math.pi) , tau)) - math.pi
	local z0 = p:GetScale() or 1
	local a0 = f.ctl:GetAlpha()
	ns.Tween(BACK, function(e)
		p:SetView(yaw0 + (yaw1 - yaw0) * e, pitch0 + (pitch1 - pitch0) * e)
		p:SetScale(z0 + (1 - z0) * e)
		Place(cer, PAL_Y)
		f.ctl:SetAlpha(a0 * (1 - e))
		f.have:SetAlpha(1 - e)
		f.pile:SetAlpha(e)
		f.destLabel:SetAlpha(e)
	end, function()
		p:SetScale(1)
		Place(cer, PAL_Y)
		f.ctl:Hide()
		f.have:Hide()
		f.have:SetAlpha(1)
		if PU.cer == cer then
			PU:Unpack(cer)
		end
	end, Ease.inOutQuad, SCENE)
	return true
end

-- The last one landed: the bells, the words of the end; the empty pallet goes.
function PU:Last(cer)
	local f = cer.f
	Sound(PU.SND.bell)
	Sound(PU.SND.done)
	f.sparks:Burst(0, PILE_Y + 10, GOLD, 30, 220, 0.85, 16)
	f.flakes:Burst(0, PILE_Y + 10, SNOWC, 24, 190, 1, 12)
	PaintDest(f, cer.after or 0)
	f.sub:SetText(L["Its 16 cases are among your cases, to open with their keys."])
	local p = f.pallet
	ns.Tween(0.6, function(e)
		p:SetAlpha(1 - e)
	end, nil, Ease.inQuad, SCENE, 0.6)
	ns.Delay(OUTRO, function()
		PU:Close()
	end, SCENE)
end

-- A click: at once to its end (the cases were among those to open already).
function PU:Skip()
	local cer = self.cer
	if not cer or cer.inspect then
		return
	end
	ns.CancelOwner(SCENE)
	HideSprites(cer.f)
	cer.landed = P3.SIZE
	PaintDest(cer.f, cer.after or 0)
	ns.Play(ns.SND.stamp)
	self:Close(true)
end

function PU:Close(quick)
	local cer = self.cer
	local f = self.scene
	self.cer = nil
	if not f then
		return
	end
	ns.CancelOwner(SCENE)
	if cer and cer.opened then
		ns.Fire("PALLET_SCENE_DONE", cer.ed)
	end
	local p = f.pallet
	p:SetIdle(false)
	p:SetDraggable(false)
	p.dragging = false
	f:EnableMouseWheel(false)
	local function Gone()
		f:Hide()
		HideSprites(f)
		f.dest:SetIdle(false)
		p:Reset()
		p:SetAlpha(1)
		p:SetScale(1)
		f.ctl:Hide()
		f.have:Hide()
		f.destLabel:SetAlpha(1)
		f.hint:SetText(L["Click to skip"])
		f.sparks:Clear()
		f.flakes:Clear()
		if ns.Toast and ns.Toast.Resume then
			ns.Toast:Resume()
		end
	end
	if quick then
		Gone()
		return
	end
	ns.Tween(0.35, function(e)
		f:SetAlpha(1 - e)
	end, Gone, Ease.outQuad, SCENE)
end

function PU:Playing()
	return self.cer ~= nil
end

-- A pallet unpacked with its ceremony: true; false and why (Pallets.lua: PL:CanOpen; "busy": another one on the screen).
function PU:OpenPallet(ed)
	if self.cer or (ns.DisplaysUI and ns.DisplaysUI.Playing and ns.DisplaysUI:Playing()) then
		return false, "busy"
	end
	if ns.Beta and ns.Beta:Blocked() then
		return false, "closed"
	end
	local ok, why = ns.Pallets:Open(ed)
	if not ok then
		ns.Play(ns.SND.close)
		return false, why
	end
	local cer = self:Play(ed)
	cer.opened = true
	return true
end

-- A pallet inspected before it is unpacked (the inventory; at the reseller, his: look). True; false and why. look: only
-- looked at (the reseller's: Back alone, nothing to unpack).
function PU:Inspect(ed, look)
	if self.cer or (ns.DisplaysUI and ns.DisplaysUI.Playing and ns.DisplaysUI:Playing()) then
		return false, "busy"
	end
	if ns.Beta and ns.Beta:Blocked() then
		return false, "closed"
	end
	if not look then
		local ok, why = ns.Pallets:CanOpen(ed)
		if not ok then
			ns.Play(ns.SND.close)
			return false, why
		end
	end
	local cer = self:Present(ed, true)
	cer.look = look and true or false
	local f = cer.f
	CuratorOctoFull.SetShown(f.ctl.open, not look)
	if look then
		local PL = ns.Pallets
		f.have:SetText(string.format(L["Price: %s"], ns.Rubies.Text(PL:Price(ed), 13)))
	end
	return true
end

-------------------------------------------------------------------------------
-- The pallet in the tooltip of its good at the reseller (UI/Merchant.lua): over the tooltip, turning
-------------------------------------------------------------------------------
local PREVIEW_W = 230

function PU:Preview(ed, tooltip)
	tooltip = tooltip or GameTooltip
	local v = self.preview
	if not v then
		v = CreateFrame("Frame", nil, UIParent, CuratorOctoFull.BackdropTemplate())
		CuratorOctoFull.SetSize(v, PREVIEW_W + 16, PREVIEW_W * 0.86 + 30)
		v:SetFrameStrata("TOOLTIP")
		if v.SetBackdrop then
			v:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
				tile = true, tileSize = 16, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
			v:SetBackdropColor(0.03, 0.05, 0.09, 0.94)
			v:SetBackdropBorderColor(0.55, 0.75, 0.95, 1)
		end
		v.pallet = P3.New(v, PREVIEW_W, "mid")
		v.pallet:SetPoint("CENTER", v, "CENTER", 0, 8)
		v.word = S.Text(v, "GameFontDisableSmall")
		v.word:SetPoint("BOTTOM", v, "BOTTOM", 0, 8)
		v.word:SetText(L["Ctrl-click: look at it closely"])
		v:Hide()
		self.preview = v
		-- (gone with the tooltip)
		if CuratorOctoFull.HookScript then
			CuratorOctoFull.HookScript(tooltip, "OnHide", function()
				if PU.preview then
					PU.preview:Hide()
					PU.preview.pallet:SetIdle(false)
				end
			end)
		end
	end
	v.pallet:SetEdition(ed)
	v.pallet:Reset()
	v.pallet.baseYaw, v.pallet.basePitch, v.pallet.t = P3.YAW, P3.PITCH, 0
	v.pallet:SetIdle(true)
	-- (beside the tooltip, on its right; never out of the screen)
	v:ClearAllPoints()
	v:SetPoint("TOPLEFT", tooltip, "TOPRIGHT", 2, 0)
	if v.SetClampedToScreen then
		CuratorOctoFull.SetClampedToScreen(v, true)
	end
	v:Show()
	return v
end

function PU:HidePreview()
	if self.preview then
		self.preview:Hide()
		self.preview.pallet:SetIdle(false)
	end
end
