-- Curator (c) 2026 Clément Hudson. Tous droits réservés, all rights reserved (LICENSE.txt) : modification interdite, modification forbidden. Un bug ? Bug? https://www.curator-wow.com/account/support
local _, ns = "Curator", CuratorOctoFull
local L = setmetatable({}, { __index = function(_, k) return ns.L[k] end })

-------------------------------------------------------------------------------
-- (1.12.1 to 1.14.3) The chat channel of the collectors: one for each faction (curatoralli and curatorhord since
-- 1.14.3, CuratorAlliance and CuratorHorde before), joined at the login, the emblem of the rank and the collector level
-- of each player beside their name there.
-- (1.15.0, his word of November 10 at 18 h 57, after three tries of a lounge of its own in a window, all three refused
-- by the game: « Retire aussi le canal /5 tant pis ! C'est pas grave ! ») Curator has no chat channel any more. WoW
-- Forever lets an addon say nothing on a channel since its launch (no message of the addon, no line of the chat, not
-- even the macro of a secure button readied by the addon): nothing of Curator went through it but what the players
-- typed, and a player found it too much in his chat (« Perhaps also a way to turn off the chat channels its so
-- annoying »). At the first login with 1.15.0, a moment after it, the channels of Curator are left (those of before
-- too) and taken out of the chat windows, said once; after that Curator touches them no more (one who joins one by
-- hand, /join, stays on it). /curator chat says it. (The hidden channel of the presence, Presence.lua: another thing.)
-------------------------------------------------------------------------------
local CH = {
	NAMES = { Horde = "curatorhord", Alliance = "curatoralli" },
	-- (the names of before 1.14.3)
	OLD = { "CuratorHorde", "CuratorAlliance" },
	LEAVE_DELAY = 20, -- seconds after the login: the channels of the game and the hidden one of the presence first
}
ns.Channel = CH

local function Secret(v)
	return issecretvalue and issecretvalue(v) or false
end

local function Upper(s)
	return type(s) == "string" and not Secret(s) and string.upper(s) or nil
end

-- A name of a channel, as the chat gives it ("5. curatorhord" or "curatorhord"), in capitals and without its number
-- (nil: none).
local function Bare(name)
	local up = Upper(name)
	if not up or up == "" then
		return nil
	end
	return CuratorOctoFull.Match(up, "^%d+%.%s*(.+)$") or up
end

-- A channel of Curator, by its name ("5. curatorhord" or "curatorhord"). (Comm.lua: a level said there by a copy of
-- before 1.15.0, left unread.)
function CH:Ours(localID, name)
	local up = Bare(name)
	if not up then
		return false
	end
	for _, n in pairs(self.NAMES) do
		if up == string.upper(n) then
			return true
		end
	end
	return false
end

-- (Comm.lua gives what was said on a channel of Curator: nothing of it read any more.)
function CH:OnMessage()
end

-- "Curator [Horde]", as the chat showed it (the faction of the character).
function CH:Shown()
	local shown
	if UnitFactionGroup then
		local ok, faction, named = pcall(UnitFactionGroup, "player")
		if ok and not Secret(faction) and not Secret(named) then
			shown = (type(named) == "string" and named ~= "") and named or faction
		end
	end
	return string.format(("Curator [%s]"), shown or "?")
end

-- The channels of Curator (those of both factions, those of before) left, and taken out of the chat windows that
-- showed them. How many were left.
function CH:LeaveAll()
	local names = { self.NAMES.Alliance, self.NAMES.Horde }
	for _, n in ipairs(self.OLD) do
		names[CuratorOctoFull.Length(names) + 1] = n
	end
	local left = 0
	for _, name in ipairs(names) do
		local ok, id = false, nil
		if GetChannelName then
			ok, id = pcall(GetChannelName, name)
		end
		if ok and type(id) == "number" and not Secret(id) and id > 0 and LeaveChannelByName then
			pcall(LeaveChannelByName, name)
			left = left + 1
		end
		for i = 1, (NUM_CHAT_WINDOWS or 10) do
			local cf = _G["ChatFrame" .. i]
			if cf and type(cf.channelList) == "table" then
				for _, v in pairs(cf.channelList) do
					if Upper(v) == string.upper(name) then
						local remove = cf.RemoveChannel or ChatFrame_RemoveChannel
						if remove then
							pcall(remove, cf, name)
						end
						break
					end
				end
			end
		end
	end
	return left
end

-- /curator chat: there is none any more. (26 November: the lounge of Curator, below, CH:Open there.)

ns.On("LOGIN", function()
	local db = ns.db
	if not db or db.chatGone == 1 then
		return
	end
	ns.Delay(CH.LEAVE_DELAY, function()
		if not ns.db or ns.db.chatGone == 1 then
			return
		end
		ns.db.chatGone = 1
		if CH:LeaveAll() > 0 then
			ns.Print(L["Curator no longer has a chat channel: you left %s."], CH:Shown())
		end
	end, CH)
end)

-------------------------------------------------------------------------------
-- (1.15.1, his words of November 19, 21 h 53: « Je veux aussi que les joueurs me voit en Admin, idem dans le chat quand
-- j'écris. genre [Admin Curator] ») The author of Curator, known by every player who has Curator: [Admin Curator] after
-- the emblem of Curator, before his name in the chat, whatever its kind (said, yelled, an emote, the guild, a group, a
-- whisper, a channel of the game), where the game shows the flag of a GM or of an AFK (the sixth argument of a line of
-- the chat: the game shows _G["CHAT_FLAG_" .. that flag], ChatFrameUtil.GetPFlag); a line of its own in the tooltip of
-- his character (UI/Players.lua); the same beside his name on the window of his collection as another player sees it
-- (UI/Album.lua). (As the [ADMIN] of the chat channel of the collectors, 1.13.1 to 1.14.4.)
-- Known by the GUID of the character, which the game gives with each line of the chat and with each unit, and which no
-- other player can take: his characters here (his build keeps each one that logs in, db.authorChars, UI/Admin.lua; each
-- release adds the new ones here); one made since, by its proof: its GUID signed with the key of the gifts, once, by his
-- own build (Curator_Cle on), sent by his copy to whoever it talks with (a profile asked, a whisper, the guild, the group),
-- checked here as a gift code is (Front.lua: F:Check; its public half, ns.GIFT_KEY) and kept (db.admins). In a window
-- that knows a player by his name only: a name the chat, a tooltip or the game (GetPlayerInfoByGUID) gave with one of
-- these GUIDs this session, and that no other GUID showed (two players under one name: by it, neither).
--   a:1:<GUID>,<its signature, in base64url>      the proof of a character of the author (a message of Curator, Comm.lua;
--                                                 a small letter: every capital one is taken, M by the gifts of the
--                                                 discoveries, Discovery.lua)
-------------------------------------------------------------------------------
-- (his characters, as his build saw them log in)
CH.AUTHOR = {
	["Player-4620-00DFCE57"] = true,
	["Player-4620-01129DD8"] = true,
	["Player-4620-01756089"] = true,
	["Player-4620-0199BAD7"] = true,
	["Player-6841-0033F47E"] = true,
	["Player-6841-007B23B4"] = true,
	["Player-6841-0099FC19"] = true,
	["Player-6841-0127219A"] = true,
	["Player-6841-03016C05"] = true,
	["Player-6841-03AFE89C"] = true,
	["Player-6841-03D4F070"] = true,
	["Player-6841-03D4F1CE"] = true,
	["Player-6841-04D8BE83"] = true,
	["Player-6841-04D8BF1E"] = true,
	["Player-6841-065B3497"] = true,
	["Player-6842-03B11B5E"] = true,
	["Player-6952-02134E9E"] = true,
}
CH.TAG_COLOR = "ff8000"
-- (the flag the game reads: CHAT_FLAG_CURATORADMIN; with AFK or DND, the tag before them)
CH.FLAG = "CURATORADMIN"
-- (what a proof signs, the GUID after it: no gift code starts so, Gifts.lua)
CH.PROOF_HEAD = "curator-admin 1\ng "
CH.ADMINS_MAX = 32  -- characters of the author known by their proof, kept
CH.PROOF_WAIT = 30  -- seconds between two proofs checked from the same player
CH.NAMES_MAX = 64   -- names seen with his GUIDs, this session
CH.proven, CH.names, CH.tried, CH.contested = {}, {}, {}, {}

-- A GUID of a character of the author.
function CH:IsAdmin(guid)
	if type(guid) ~= "string" or Secret(guid) or guid == "" then
		return false
	end
	if self.AUTHOR[guid] or self.proven[guid] then
		return true
	end
	local kept = ns.db and type(ns.db.admins) == "table" and ns.db.admins[guid]
	return type(kept) == "number"
end

-- "Admin Curator", in the language of the game.
function CH:Word()
	return L["Curator Admin"]
end

-- The tag of the chat: the emblem of Curator, [Admin Curator] in orange, a space.
function CH:Tag()
	return string.format(("|T%sIcon:0|t |cff%s[%s]|r "), ns.MEDIA, self.TAG_COLOR, self:Word())
end

-- The same beside a name (a title).
function CH:Inline()
	return string.format(("|T%sIcon:0|t |cff%s[%s]|r"), ns.MEDIA, self.TAG_COLOR, self:Word())
end

-- The line of a tooltip (its colour: the line's).
function CH:Badge()
	return string.format(("|T%sIcon:16|t %s"), ns.MEDIA, self:Word())
end

-- The flags the game reads by their name: the tag, the tag before AFK, the tag before DND.
local FLAG_OF = { [""] = CH.FLAG, AFK = CH.FLAG .. "AFK", DND = CH.FLAG .. "DND" }
function CH:Flags()
	local tag = self:Tag()
	if self.flagsOf ~= tag then
		self.flagsOf = tag
		_G["CHAT_FLAG_" .. CH.FLAG] = tag
		_G["CHAT_FLAG_" .. CH.FLAG .. "AFK"] = tag .. (_G.CHAT_FLAG_AFK or "<AFK>")
		_G["CHAT_FLAG_" .. CH.FLAG .. "DND"] = tag .. (_G.CHAT_FLAG_DND or "<DND>")
	end
end

-- A name the game showed with a GUID of the author (the chat, a tooltip): his, this session.
local function NameKey(name)
	if type(name) ~= "string" or Secret(name) or name == "" or string.find(name, "|", 1, true) then
		return nil
	end
	local G = ns.Guild
	local full = G and G.Full and G:Full(name) or name
	return full and G and G.Fold and G.Fold(full) or nil
end

function CH:Learn(guid, name)
	local key = NameKey(name)
	if not key or self.contested[key] or not self:IsAdmin(guid) then
		return
	end
	if self.names[key] == nil then
		local n = 0
		for _ in pairs(self.names) do
			n = n + 1
		end
		if n >= self.NAMES_MAX then
			return
		end
	end
	self.names[key] = guid
end

-- The name of a character of the author (as Curator names players, "Name-Realm" or "First-Surname"). Not seen yet: the
-- names the game knows of his GUIDs (GetPlayerInfoByGUID: a member of the guild, a player met), once in CH.LOOK_EVERY
-- seconds.
CH.LOOK_EVERY = 10
function CH:AdminName(name)
	local key = NameKey(name)
	if not key or self.contested[key] then
		return false
	end
	if self.names[key] == nil then
		self:LookNames()
	end
	local guid = self.names[key]
	return guid ~= nil and self:IsAdmin(guid)
end

function CH:LookNames()
	local now = GetTime()
	if not GetPlayerInfoByGUID or (self.lookedAt and now - self.lookedAt < self.LOOK_EVERY) then
		return
	end
	self.lookedAt = now
	local function Look(guid)
		local ok, _, _, _, _, _, name, realm = pcall(GetPlayerInfoByGUID, guid)
		if ok and type(name) == "string" and name ~= "" and not Secret(name) and not Secret(realm) then
			-- (a whole name only: "First-Surname", "Name-Realm"; a first name alone could be another's)
			local full = ns.Guild:Full(name, realm)
			if full and string.find(full, "-", 1, true) then
				self:Learn(guid, full)
			end
		end
	end
	for guid in pairs(self.AUTHOR) do
		Look(guid)
	end
	for guid in pairs(self.proven) do
		Look(guid)
	end
	if ns.db and type(ns.db.admins) == "table" then
		for guid in pairs(ns.db.admins) do
			Look(guid)
		end
	end
end

-- A unit that is a character of the author (another faction too); its name then his.
function CH:UnitAdmin(unit)
	if not (unit and UnitGUID) or Secret(unit) then
		return false
	end
	local ok, guid = pcall(UnitGUID, unit)
	if not ok or not self:IsAdmin(guid) then
		return false
	end
	local P = ns.Players
	local name = P and P.UnitName and P:UnitName(unit)
	if name == "me" then
		name = ns.Guild:Me()
	end
	if name then
		self:Learn(guid, name)
	end
	return true
end

-- The lines of the chat: the tag before his name (the twelfth argument of a line: the GUID of who wrote it; the
-- sixth: its flag).
CH.CHAT_EVENTS = {
	"CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_EMOTE", "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
	"CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING",
	"CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
	"CHAT_MSG_AFK", "CHAT_MSG_DND", "CHAT_MSG_CHANNEL", "CHAT_MSG_COMMUNITIES_CHANNEL",
}

local function Tagged(_, _, ...)
	local n = CuratorOctoFull.Select("#", unpack(arg, 1, arg.n))
	local author, flag, guid = CuratorOctoFull.Select(2, unpack(arg, 1, arg.n)), CuratorOctoFull.Select(6, unpack(arg, 1, arg.n)), CuratorOctoFull.Select(12, unpack(arg, 1, arg.n))
	if Secret(guid) or Secret(flag) or Secret(author) then
		return false
	end
	if not CH:IsAdmin(guid) then
		-- (a name of his shown with another GUID: two players under one name, his by it no more this session)
		if next(CH.names) then
			local key = NameKey(author)
			if key and CH.names[key] and CH.names[key] ~= guid and type(guid) == "string" and guid ~= "" then
				CH.names[key] = nil
				CH.contested[key] = true
			end
		end
		return false
	end
	CH:Learn(guid, author)
	local args = { unpack(arg, 1, arg.n) }
	local new = FLAG_OF[type(flag) == "string" and flag or ""]
	if new then
		CH:Flags()
		args[6] = new
	elseif type(args[1]) == "string" then
		-- (another flag of the game stays: the tag goes before what he says)
		args[1] = CH:Tag() .. args[1]
	end
	return false, unpack(args, 1, math.max(n, 12))
end
CH.Tagged = Tagged

do
	CH:Flags()
	local add = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
	if add then
		for _, e in ipairs(CH.CHAT_EVENTS) do
			pcall(add, e, Tagged)
		end
	end
end

-- The bytes of a text in hexadecimal (a signature, for F:Check).
local function Hex(bytes)
	return (string.gsub(bytes, ".", function(c)
		return string.format(("%02x"), CuratorOctoFull.Byte(c))
	end))
end

-- A proof: the GUID signed with the key of the gifts (its signature in base64url).
function CH:Proven(guid, sig64)
	local G, F = ns.Gifts, ns.Front
	local key = (G and G.giftKey) or ns.GIFT_KEY
	if type(guid) ~= "string" or type(sig64) ~= "string" or not (G and G.Unbase64 and F and F.Check) or type(key) ~= "table"
		or type(key.n) ~= "string" then
		return false
	end
	local raw = G.Unbase64(sig64)
	if not raw or CuratorOctoFull.Length(raw) * 2 ~= CuratorOctoFull.Length(key.n) then
		return false
	end
	return F:Check(self.PROOF_HEAD .. guid, Hex(raw), key) == true
end

-- A proof come from a player (Comm.lua: a): kept when the key of the gifts signed it. Whether it is one.
function CH:OnProof(body, sender)
	if type(body) ~= "string" or CuratorOctoFull.Length(body) > 240 then
		return false
	end
	local guid, sig = CuratorOctoFull.Match(body, "^(Player%-%d+%-%x+),([%w%-_]+)$")
	if not guid or CuratorOctoFull.Length(guid) > 40 or CuratorOctoFull.Length(sig) > 200 then
		return false
	end
	if self:IsAdmin(guid) then
		return true
	end
	-- (a check costs: one from each player in CH.PROOF_WAIT seconds)
	local now = GetTime()
	local who = tostring(sender)
	if self.tried[who] and now - self.tried[who] < self.PROOF_WAIT then
		return false
	end
	self.tried[who] = now
	if not self:Proven(guid, sig) then
		return false
	end
	self.proven[guid] = true
	self:Keep(guid)
	ns.Fire("ADMIN_KNOWN", guid)
	return true
end

-- Kept in the save (the oldest go past CH.ADMINS_MAX).
function CH:Keep(guid)
	local db = ns.db
	if not db then
		return
	end
	if type(db.admins) ~= "table" then
		db.admins = {}
	end
	db.admins[guid] = CuratorOctoFull.ServerTime()
	local list = {}
	for g, t in pairs(db.admins) do
		if type(t) ~= "number" then
			db.admins[g] = nil
		else
			list[CuratorOctoFull.Length(list) + 1] = { g = g, t = t }
		end
	end
	if CuratorOctoFull.Length(list) > self.ADMINS_MAX then
		table.sort(list, function(a, b)
			return a.t > b.t
		end)
		for i = self.ADMINS_MAX + 1, CuratorOctoFull.Length(list) do
			db.admins[list[i].g] = nil
		end
	end
end

if ns.Guild and ns.Guild.Handle then
	ns.Guild:Handle("a", function(body, channel, sender)
		CH:OnProof(body, sender)
	end)
end

-------------------------------------------------------------------------------
-- (26 November, his word, after a card shown in his group of Battle.net stayed a text there, the game giving the addons
-- a code for its messages, never their words: « Je pense que la meilleur solution c'est de faire un cannal ingame sans
-- passer par le groupe bnet ») The lounge of Curator: a chat channel of the game, "Curator", one for each faction on each
-- realm (the game cuts them so), not imposed this time (what took the channel away in 1.15.0, above). Asked a little
-- after the login, in a small window (Join, Later), at each login until joined or turned off; then in the options
-- (Sharing) and with /curator chat (off: left). Joined: kept from a login to the next on every character of the account (ns.db.salon); in the gold of Curator
-- (once for its number of channel, ns.db.salonPaint: a colour the player gives it after stays); left by hand (/leave):
-- out, until joined again. The cards shown there are links, as in every channel (UI/Links.lua); Curator says nothing
-- there (WoW Forever lets an addon say nothing on a channel): only what the players type.
-------------------------------------------------------------------------------
CH.SALON = "Curator"
CH.SALON_COLOR = { 0.91, 0.76, 0.42 } -- the gold of the lines of Curator in the chat (ns.Print)
CH.ASK_DELAY = 30 -- seconds after the login (and its channels) before the window asks
CH.ASK_AGAIN = 20 -- seconds, in a fight or during the guided tour: asked after
CH.JOIN_WAIT = 6  -- seconds for the game to say the channel joined

-- The lounge, by its name in the chat ("6. Curator", "Curator").
function CH:IsSalon(name)
	local up = Bare(name)
	return up ~= nil and up == string.upper(self.SALON)
end

-- Its number in the chat (0: not in it).
function CH:SalonIndex()
	if not GetChannelName then
		return 0
	end
	local ok, id = pcall(GetChannelName, self.SALON)
	if ok and type(id) == "number" and not Secret(id) and id > 0 then
		return id
	end
	return 0
end

function CH:InSalon()
	return self:SalonIndex() > 0
end

-- In the gold of Curator, once for its number (a colour given to it since, kept).
function CH:Paint()
	local i, db = self:SalonIndex(), ns.db
	if i <= 0 or not db or db.salonPaint == i or not ChangeChatColor then
		return
	end
	local c = self.SALON_COLOR
	if pcall(ChangeChatColor, "CHANNEL" .. i, c[1], c[2], c[3]) then
		db.salonPaint = i
	end
end

-- In the main window of the chat, unless it is there already.
function CH:InWindow()
	local cf = DEFAULT_CHAT_FRAME
	if type(cf) ~= "table" then
		return
	end
	if type(cf.channelList) == "table" then
		for _, v in pairs(cf.channelList) do
			if Upper(v) == string.upper(self.SALON) then
				return
			end
		end
	end
	local add = cf.AddChannel or ChatFrame_AddChannel
	if add then
		pcall(add, cf, self.SALON)
	end
end

-- How to write there, said in the chat.
function CH:SayJoined()
	local i = self:SalonIndex()
	if i > 0 then
		ns.Print(L["You joined the lounge of Curator (channel %d). To write there: /%d and your message."], i, i)
	end
end

-- Joined (byHand: asked by the player, put in the main window of the chat and said there; else at the login, silently).
function CH:Join(byHand)
	if self:InSalon() then
		self:Paint()
		if byHand then
			self:InWindow()
			self:SayJoined()
		end
		return
	end
	self.joining = byHand and "hand" or "login"
	local cf = DEFAULT_CHAT_FRAME
	local frameID = (type(cf) == "table" and cf.GetID) and cf:GetID() or 1
	local join = JoinPermanentChannel or JoinChannelByName
	if join then
		pcall(join, self.SALON, nil, frameID)
	end
	-- (not joined after a while: a password of its owner, ten channels already; said when the player asked it)
	ns.Delay(self.JOIN_WAIT, function()
		if self.joining and not self:InSalon() then
			if self.joining == "hand" then
				ns.Print(L["The game did not let you join the lounge of Curator for now. Try again later: /curator chat."])
			end
			self.joining, self.openAfter = nil, nil
		end
	end, self)
end

function CH:Leave()
	if self:InSalon() and LeaveChannelByName then
		self.leaving = true
		pcall(LeaveChannelByName, self.SALON)
		ns.Delay(self.JOIN_WAIT, function()
			self.leaving = nil
		end, self)
	end
end

-- The lounge joined (on) or left, as the player asks it (the window, the options, /curator chat).
function CH:SetSalon(on)
	local db = ns.db
	if not db then
		return
	end
	if on then
		db.salon = true
		self:Join(true)
	else
		db.salon = false
		self:Leave()
		ns.Print(L["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."])
	end
	if self.askFrame then
		self.askFrame:Hide()
	end
	self:PlaceTab()
end

-- /curator chat: the lounge joined, or, joined already, the chat opened on it; /curator chat off: left.
CH.OFF = { off = true, quit = true, leave = true, quitter = true, quitte = true, aus = true, verlassen = true,
	salir = true, sair = true }
function CH:Open(arg)
	local word = type(arg) == "string" and CuratorOctoFull.Match(string.lower(arg), "^%s*(%S+)") or nil
	if word and self.OFF[word] then
		if self:InSalon() or (ns.db and ns.db.salon) then
			self:SetSalon(false)
		end
		return false
	end
	if not self:InSalon() then
		self:SetSalon(true)
		return true
	end
	if ns.db then
		ns.db.salon = true
	end
	self:Write()
	return true
end

-- What the game says of the channel (CHAT_MSG_CHANNEL_NOTICE): joined (in gold; in the main window and said, when the
-- player asked it), left by hand (out, until joined again).
function CH:OnNotice(text, name, base)
	if type(text) ~= "string" or Secret(text) or not (self:IsSalon(base) or self:IsSalon(name)) then
		return
	end
	if text == "YOU_JOINED" or text == "YOU_CHANGED" then
		local how = self.joining
		self.joining = nil
		self:Paint()
		if how == "hand" then
			self:InWindow()
			self:SayJoined()
			-- (asked by the tab: the chat opened on it)
			if self.openAfter then
				self.openAfter = nil
				self:Write()
			end
		end
	elseif text == "YOU_LEFT" then
		if self.leaving then
			self.leaving = nil
		elseif ns.db and ns.db.salon then
			ns.db.salon = false
			ns.Print(L["You left the lounge of Curator. To come back: /curator chat, or the options of Curator."])
			self:PlaceTab()
		end
	end
end

-- The window that asks, once.
function CH:AskWindow()
	if self.askFrame then
		return self.askFrame
	end
	local S, MEDIA = ns.Skin, ns.MEDIA
	local c = self.SALON_COLOR
	local f = S.Window("CuratorSalon", 470, 270)
	f:SetPoint("CENTER", 0, 140)
	f:SetFrameStrata("DIALOG")
	f:SetToplevel(true)
	f:EnableMouse(true)
	f:Hide()
	tinsert(UISpecialFrames, "CuratorSalon")
	if f.SetPortraitToAsset then
		f:SetPortraitToAsset(MEDIA .. "Icon")
	end
	f:SetTitle(L["The lounge of Curator"])
	f.drag = S.DragBar(f, 22)
	f.head = S.Text(f, "GameFontNormalLarge", "CENTER")
	f.head:SetPoint("TOPLEFT", 70, -46)
	f.head:SetPoint("TOPRIGHT", -24, -46)
	f.head:SetTextColor(c[1], c[2], c[3])
	f.head:SetText(L["Chat with the other collectors"])
	-- the bubble of the chat of the game beside it
	f.icon = f:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(f.icon, 32, 32)
	f.icon:SetPoint("TOPLEFT", 26, -80)
	f.icon:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-Chat-Up")
	f.body = S.Text(f, "GameFontHighlight", "LEFT")
	f.body:SetPoint("TOPLEFT", 70, -78)
	f.body:SetPoint("TOPRIGHT", -24, -78)
	f.body:SetSpacing(3)
	CuratorOctoFull.SetWordWrap(f.body, true)
	f.body:SetText(L["A chat channel of the game for the players of Curator of your faction on your realm: talk about cards, trades and pulls, and show your cards there (shift-click a card: everyone with Curator can open it)."])
	f.note = S.Text(f, "GameFontNormalSmall", "LEFT")
	f.note:SetPoint("BOTTOMLEFT", 70, 54)
	f.note:SetPoint("BOTTOMRIGHT", -24, 54)
	f.note:SetJustifyV("BOTTOM")
	f.note:SetSpacing(2)
	CuratorOctoFull.SetWordWrap(f.note, true)
	f.note:SetTextColor(0.75, 0.75, 0.8)
	f.note:SetText(L["Leave it or come back at any time: the options of Curator, or /curator chat."])
	f.join = S.Button(f, L["Join"], 150, 24)
	f.join:SetPoint("BOTTOMRIGHT", f, "BOTTOM", -6, 18)
	CuratorOctoFull.SetScript(f.join, "OnClick", function()
		ns.Play(ns.SND.click)
		CH:SetSalon(true)
	end)
	f.later = S.Button(f, L["Later"], 150, 24)
	f.later:SetPoint("BOTTOMLEFT", f, "BOTTOM", 6, 18)
	CuratorOctoFull.SetScript(f.later, "OnClick", function()
		ns.Play(ns.SND.click)
		f:Hide()
	end)
	-- closed without joining (Later, its cross, Escape): asked again at the next login (his words of 26 November: « Le
	-- canal soit demander a chaque connexion avec la fenetre »), how to come now and how to be asked no more said
	CuratorOctoFull.HookScript(f, "OnHide", function()
		local db = ns.db
		if db and db.salon == nil then
			ns.Print(L["The lounge of Curator: asked again at your next login. Join it now with /curator chat; to be asked no more, turn it off in the options of Curator."])
		end
	end)
	self.askFrame = f
	return f
end

-- (his build, /curator test salon, UI/Admin.lua) The lounge as never answered (out of its channel), its window at once:
-- as a player who never joined it sees it at each login.
function CH:TestAsk()
	if self.askFrame then
		self.askFrame:Hide()
	end
	self:Leave()
	if ns.db then
		ns.db.salon = nil
	end
	self:PlaceTab()
	self:Ask()
end

-- Asked at each login until the lounge is joined, or turned off by the player (the options, /curator chat off, left by
-- hand: ns.db.salon false); in a fight or during the guided tour, a little later; a Curator blocked, not.
function CH:Ask()
	local db = ns.db
	if not db or db.salon ~= nil or (ns.Beta and ns.Beta.Blocked and ns.Beta:Blocked()) then
		return
	end
	if (InCombatLockdown and InCombatLockdown()) or (ns.Tour and ns.Tour.active) then
		ns.Delay(self.ASK_AGAIN, function()
			CH:Ask()
		end, self)
		return
	end
	local f = self:AskWindow()
	if not f:IsShown() then
		ns.Play(ns.SND.open)
		f:Show()
		f:Raise()
	end
end

-------------------------------------------------------------------------------
-- (26 November, his word: « J'aimerai un bouton sur le chat a coté de "Journal de combat" un truc ou on clique dessus »)
-- The lounge on the row of the tabs of the chat: a tab of its own, "Curator", after the last tab of the window of the
-- chat (the art of the tabs of the game; a child of that tab, it fades with them). A click: the chat opened on the
-- lounge, its number before what the player types ("/6 ", as a card shown opens the chat, UI/Links.lua: the game reads
-- it when the player types); not in it yet: joined, then the chat opened on it. Shown unless the lounge was turned off.
-- (his word, the same evening: « Le logo curator a droite ca sera plus lisible. et je trouve qu'il ne colle pas trop à la
-- DA de blizzard ») As a tab of the game in all: its words in the font, the colour and the place of theirs, its width
-- as the game gives theirs (the text, and the sides), its light over it tinted as theirs
-- (DEFAULT_TAB_SELECTED_COLOR_TABLE); the emblem of Curator after its name, where the game puts the icon of a tab of a
-- whisper before it; hanging on the selected tab, as faint as one not selected.
-------------------------------------------------------------------------------
CH.TAB_LOGO = 16 -- the emblem of Curator after the name of the tab (the size of the icon of a tab of the game)
CH.TAB_GAP = 3
CH.TAB_SIDES = 20 -- the room the game leaves around the text of a tab (CHAT_TAB_SIDES_PADDING)

function CH:TabShown()
	return ns.db ~= nil and ns.db.salon ~= false
end

-- The chat opened on the lounge; not in it: joined first (CH:OnNotice opens the chat then).
function CH:Write()
	local i = self:SalonIndex()
	if i <= 0 then
		self.openAfter = true
		self:SetSalon(true)
		return
	end
	local open = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat
	if open then
		pcall(open, "/" .. i .. " ")
	end
end

function CH:Tab()
	if self.tab then
		return self.tab
	end
	local S = ns.Skin
	local b = S and S.Make and S.Make("Button", "CuratorSalonTab", UIParent, "ChatTabArtTemplate")
	if not b then
		-- (the art of a tab by hand, a client without the template: as the tabs of the game now)
		b = CreateFrame("Button", "CuratorSalonTab", UIParent)
		CuratorOctoFull.SetSize(b, 64, 32)
		local function Piece(file)
			local tex = b:CreateTexture(nil, "BACKGROUND")
			tex:SetTexture("Interface\\ChatFrame\\" .. file)
			CuratorOctoFull.SetSize(tex, 16, 32)
			return tex
		end
		b.Left = Piece("ChatFrameTab-BGLeft")
		b.Left:SetPoint("BOTTOMLEFT", -2, 0)
		b.Right = Piece("ChatFrameTab-BGRight")
		b.Right:SetPoint("BOTTOMRIGHT", 2, 0)
		b.Middle = Piece("ChatFrameTab-BGMid")
		b.Middle:SetPoint("LEFT", b.Left, "RIGHT")
		b.Middle:SetPoint("RIGHT", b.Right, "LEFT")
		b:SetHighlightTexture("Interface\\ChatFrame\\ChatFrameTab-HighlightMid", "ADD")
	end
	-- (never the selected tab: its pieces of selection hidden, ActiveLeft... now, leftSelectedTexture... in Classic)
	for _, k in ipairs({ "ActiveLeft", "ActiveMiddle", "ActiveRight", "leftSelectedTexture", "middleSelectedTexture",
		"rightSelectedTexture", "glow" }) do
		local tex = b[k]
		if type(tex) == "table" and tex.Hide then
			tex:Hide()
		end
	end
	-- (its light over it, tinted as the game tints the tabs of the chat, FCFTab_UpdateColors)
	local tint = DEFAULT_TAB_SELECTED_COLOR_TABLE
	local tr, tg, tb = 1, 0.5, 0.25
	if type(tint) == "table" and tonumber(tint.r) then
		tr, tg, tb = tint.r, tint.g, tint.b
	end
	local lit = false
	for _, k in ipairs({ "HighlightLeft", "HighlightMiddle", "HighlightRight", "leftHighlightTexture",
		"middleHighlightTexture", "rightHighlightTexture" }) do
		local tex = b[k]
		if type(tex) == "table" and tex.SetVertexColor then
			tex:SetVertexColor(tr, tg, tb)
			lit = true
		end
	end
	local hl = not lit and b.GetHighlightTexture and b:GetHighlightTexture()
	if type(hl) == "table" and hl.SetVertexColor then
		hl:SetVertexColor(tr, tg, tb)
	end
	b:SetAlpha(1)
	b:RegisterForClicks("LeftButtonUp")
	-- its name as the game writes the names of its tabs (GameFontNormalSmall, NORMAL_FONT_COLOR, 5 lower than the middle
	-- of the tab; in Classic, after its left side), the emblem after it: the two together in the middle of the tab
	b.label = b:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	if b.leftTexture and b.middleTexture then
		b.label:SetPoint("LEFT", b.leftTexture, "RIGHT", 0, -5)
	else
		b.label:SetPoint("CENTER", b, "CENTER", -math.floor((self.TAB_GAP + self.TAB_LOGO) / 2), -5)
	end
	local nr, ng, nb = 1, 0.82, 0
	local normal = NORMAL_FONT_COLOR
	if type(normal) == "table" and tonumber(normal.r) then
		nr, ng, nb = normal.r, normal.g, normal.b
	end
	b.label:SetTextColor(nr, ng, nb)
	b.label:SetText("Curator")
	b.logo = b:CreateTexture(nil, "ARTWORK")
	CuratorOctoFull.SetSize(b.logo, self.TAB_LOGO, self.TAB_LOGO)
	b.logo:SetPoint("LEFT", b.label, "RIGHT", self.TAB_GAP, 0)
	b.logo:SetTexture(ns.MEDIA .. "Icon")
	self:FitTab(b)
	CuratorOctoFull.HookScript(b, "OnShow", function(tab)
		CH:FitTab(tab)
	end)
	CuratorOctoFull.SetScript(b, "OnClick", function()
		ns.Play(ns.SND.click)
		CH:Write()
	end)
	-- (its tooltip as the one of the tabs of the game: its title in white, its words in the colour of the game)
	CuratorOctoFull.SetScript(b, "OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["The lounge of Curator"], 1, 1, 1)
		local i = CH:SalonIndex()
		if i > 0 then
			GameTooltip:AddLine(string.format(L["Click: write in the lounge (channel %d)."], i), nr, ng, nb, true)
		else
			GameTooltip:AddLine(L["Click: join the lounge."], nr, ng, nb, true)
		end
		GameTooltip:AddLine(L["To leave it: the options of Curator, or /curator chat off."], nr, ng, nb, true)
		GameTooltip:Show()
	end)
	CuratorOctoFull.SetScript(b, "OnLeave", function()
		GameTooltip:Hide()
	end)
	b:Hide()
	self.tab = b
	return b
end

-- Its width, as the game gives the width of its tabs: the text and 10 on each side (CHAT_TAB_SIDES_PADDING, the art
-- drawn on its whole width); here the emblem with the text. In Classic: two sides of 16 and the middle between, its
-- width given. Its name not measured yet (0, at the login: his « Ca dépasse! »), the width of a name of 50 meanwhile.
function CH:FitTab(b)
	b = b or self.tab
	if type(b) ~= "table" or not b.label then
		return
	end
	local measure = b.label.GetUnboundedStringWidth or b.label.GetStringWidth
	local ok, w = pcall(measure, b.label)
	w = ok and tonumber(w) or 0
	local content = (w > 0 and math.floor(w + 0.5) or 50) + self.TAB_GAP + self.TAB_LOGO
	if b.leftTexture and b.middleTexture then
		b.middleTexture:SetWidth(content + 2)
		b:SetWidth(content + 2 + 32)
	else
		b:SetWidth(content + self.TAB_SIDES)
	end
end

-- After the last tab of the window of the chat (the docked ones, as the game lays them, FCFDock_UpdateTabs), shown
-- unless the lounge was turned off.
function CH:PlaceTab()
	local b = self.tab
	if not b then
		return
	end
	local dock = GENERAL_CHAT_DOCK
	local last
	if type(dock) == "table" and type(dock.DOCKED_CHAT_FRAMES) == "table" then
		for _, cf in ipairs(dock.DOCKED_CHAT_FRAMES) do
			local tab = type(cf) == "table" and cf.GetName and _G[cf:GetName() .. "Tab"]
			if tab and tab.IsShown and tab:IsShown() then
				last = tab
			end
		end
	end
	last = last or _G.ChatFrame1Tab
	if not last or not self:TabShown() then
		b:Hide()
		return
	end
	if b:GetParent() ~= last then
		b:SetParent(last)
	end
	b:ClearAllPoints()
	b:SetPoint("LEFT", last, "RIGHT", 0, 0)
	if last.GetFrameLevel then
		b:SetFrameLevel(last:GetFrameLevel())
	end
	-- (hanging on the selected tab, brighter than the others: brought back to a tab not selected)
	local selected = type(dock) == "table" and FCFDock_GetSelectedWindow and FCFDock_GetSelectedWindow(dock)
	local selTab = type(selected) == "table" and selected.GetName and _G[selected:GetName() .. "Tab"]
	local normalAlpha = tonumber(CHAT_FRAME_TAB_NORMAL_MOUSEOVER_ALPHA) or 0.6
	local selectedAlpha = tonumber(CHAT_FRAME_TAB_SELECTED_MOUSEOVER_ALPHA) or 1
	if selTab == last and selectedAlpha > 0 then
		b:SetAlpha(math.min(1, normalAlpha / selectedAlpha))
	else
		b:SetAlpha(1)
	end
	b:Show()
	self:FitTab(b)
end

-- Made at the login, and placed again each time the game lays its tabs.
function CH:MakeTab()
	if self.tabHooked then
		self:PlaceTab()
		return
	end
	self.tabHooked = true
	self:Tab()
	if hooksecurefunc and type(FCFDock_UpdateTabs) == "function" then
		hooksecurefunc("FCFDock_UpdateTabs", function()
			CH:PlaceTab()
		end)
	end
	self:PlaceTab()
	-- (its name measured again once the game has drawn it)
	ns.Delay(2, function()
		CH:FitTab()
	end, self)
end

-------------------------------------------------------------------------------
-- (26 November, his words: « Le petit logo du canal ») The emblem of Curator in the name of the lounge, on each of its
-- lines in the chat ("[6. <emblem> Curator]", the emblem of the tag of the author, CH:Tag): the game writes that name
-- from the fourth argument of the line, changed here; the channel itself never (its number and its name, the eighth and
-- the ninth, by which the windows of the chat know it).
-------------------------------------------------------------------------------
function CH:Logo()
	return string.format(("|T%sIcon:0|t"), ns.MEDIA)
end

local function Emblem(_, _, ...)
	local n = CuratorOctoFull.Select("#", unpack(arg, 1, arg.n))
	local shown, base = CuratorOctoFull.Select(4, unpack(arg, 1, arg.n)), CuratorOctoFull.Select(9, unpack(arg, 1, arg.n))
	if type(shown) ~= "string" or Secret(shown) or Secret(base) or string.find(shown, "|T", 1, true) then
		return false
	end
	if not (CH:IsSalon(base) or CH:IsSalon(shown)) then
		return false
	end
	local args = { unpack(arg, 1, arg.n) }
	local number, name = CuratorOctoFull.Match(shown, "^(%d+%.%s*)(.+)$")
	args[4] = number and (number .. CH:Logo() .. " " .. name) or (CH:Logo() .. " " .. shown)
	return false, unpack(args, 1, math.max(n, 4))
end
CH.Emblem = Emblem

do
	local add = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
	if add then
		pcall(add, "CHAT_MSG_CHANNEL", Emblem)
	end
end

-------------------------------------------------------------------------------
-- (28 November, his words: « pour eviter les flood, possible de retirer tout ce qui est "machin a rejoint le canal"
-- "machin a quitter le canal" etc etc ? ») The comings and goings of the lounge out of the chat: who joined it, who
-- left it (CHAT_MSG_CHANNEL_JOIN, CHAT_MSG_CHANNEL_LEAVE), its owner or a moderator changed (CHAT_MSG_CHANNEL_NOTICE_USER,
-- those of CH.QUIET_NOTICES: the game passes the channel to another when its owner goes). Only those of the lounge, by
-- its name (the fourth argument and the ninth, never secret); the other channels as the game shows them. What the game
-- says to the player himself (joined, left: CHAT_MSG_CHANNEL_NOTICE, CH:OnNotice) stays, and what an owner does by hand
-- (a player put out or banned, a password, the announcements).
-------------------------------------------------------------------------------
CH.QUIET_EVENTS = { "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE", "CHAT_MSG_CHANNEL_NOTICE_USER" }
CH.QUIET_NOTICES = { OWNER_CHANGED = true, SET_MODERATOR = true, UNSET_MODERATOR = true }

local function Quiet(_, event, ...)
	local what, shown, base = CuratorOctoFull.Select(1, unpack(arg, 1, arg.n)), CuratorOctoFull.Select(4, unpack(arg, 1, arg.n)), CuratorOctoFull.Select(9, unpack(arg, 1, arg.n))
	if Secret(shown) or Secret(base) or not (CH:IsSalon(base) or CH:IsSalon(shown)) then
		return false
	end
	if event == "CHAT_MSG_CHANNEL_NOTICE_USER" then
		return type(what) == "string" and not Secret(what) and CH.QUIET_NOTICES[what] == true
	end
	return true
end
CH.Quiet = Quiet

do
	local add = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
	if add then
		for _, e in ipairs(CH.QUIET_EVENTS) do
			pcall(add, e, Quiet)
		end
	end
end

do
	local ev = CreateFrame("Frame")
	ev:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE")
	CuratorOctoFull.SetScript(ev, "OnEvent", function(_, _, text, _, _, name, _, _, _, _, base)
		CH:OnNotice(text, name, base)
	end)
end

-- At the login, once the channels of the game are joined: back in the lounge (on), or asked (not joined yet, not turned
-- off). Its tab on the chat at once.
ns.On("LOGIN", function()
	CH:MakeTab()
	ns.Delay(CH.LEAVE_DELAY + 2, function()
		local db = ns.db
		if not db then
			return
		end
		if db.salon == true then
			CH:Join(false)
		elseif db.salon == nil then
			ns.Delay(CH.ASK_DELAY, function()
				CH:Ask()
			end, CH)
		end
	end, CH)
end)
