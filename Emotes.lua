-- Feld 1 = 12 Uhr, dann im Uhrzeigersinn.
-- Beschriftungen kommen aus Locale.lua (L.EMOTES[token]), sonst aus dem Slash-Befehl des Clients.
-- Eigene Belegungen (db.layout) überschreiben einzelne Felder der Standardbelegung.
local _, ns = ...

-- Innenring: 8 feste Felder à 45° (N, NO, O, SO, S, SW, W, NW).
-- Ruhehaltungen links (Knien, Sitzen, Schlafen), Tanzen gegenüber von Sitzen.
ns.DefaultInner = { "POINT", "BEG", "DANCE", "SPIT", "BOW", "KNEEL", "SIT", "SLEEP" }

-- Außenring: 12 Felder à 30° (Feld 4 = 3 Uhr, Feld 7 = 6 Uhr, Feld 10 = 9 Uhr), blättert per Spirale.
-- Gegenüberliegende Felder sind Gegensätze, wo es sich anbietet.
ns.DefaultPages = {
	{ -- Seite 1: Alltag
		"HELLO", "THANK", "CHEER", "YES", "LAUGH", "WAVE",
		"BYE", "APOLOGIZE", "CRY", "NO", "SIGH", "GREET",
	},
	{ -- Seite 2: Spaß
		"HUG", "FLEX", "ROAR", "APPLAUD", "KISS", "FLIRT",
		"CHICKEN", "JOKE", "ROFL", "SHRUG", "CONGRATULATE", "SALUTE",
	},
	{ -- Seite 3: Gruppe
		"CHARGE", "FOLLOW", "INCOMING", "OPENFIRE", "HEALME", "OOM",
		"WAIT", "HELPME", "FLEE", "TRAIN", "ATTACKMYTARGET", "GOODLUCK",
	},
	{ -- Seite 4: Ausdruck
		"QUESTION", "CURIOUS", "SMILE", "SHY", "SURPRISED", "PLEAD",
		"TALK", "BORED", "ANGRY", "THREATEN", "CONFUSED", "GASP",
	},
}

-- Emote-Liste des Clients: Token -> Index, Slash-Befehl (klein, ohne "/") -> Token.
-- Leer, wenn der Client keine EMOTEn_TOKEN-Globals hat.
local function ClientEmotes()
	local index, commands = {}, {}
	for i = 1, 1000 do
		local t = _G["EMOTE" .. i .. "_TOKEN"]
		if t then
			index[t] = i
			for j = 1, 9 do
				local c = _G["EMOTE" .. i .. "_CMD" .. j]
				if c then
					commands[c:lower():gsub("^/", "")] = t
				end
			end
		end
	end
	return index, commands
end

local function Label(token, index)
	local label = ns.L.EMOTES[token]
	if label then
		return label
	end
	local cmd = index[token] and _G["EMOTE" .. index[token] .. "_CMD1"]
	if cmd then
		cmd = cmd:gsub("^/", "")
		return cmd:sub(1, 1):upper() .. cmd:sub(2)
	end
	return token:sub(1, 1) .. token:sub(2):lower()
end

-- Eingabe wie "QUESTION", "question" oder "/question" (auch lokalisiert, z.B. "/frage") -> Token.
-- nil, wenn der Client das Emote nicht kennt und wir es auch nicht beschriften.
function ns.ResolveToken(input)
	local index, commands = ClientEmotes()
	local word = input:gsub("^/", "")
	local token = word:upper()
	if index[token] or ns.L.EMOTES[token] then
		return token
	end
	if commands[word:lower()] then
		return commands[word:lower()]
	end
	-- Ohne Emote-Liste im Client nicht prüfbar: vertrauen
	if not next(index) then
		return token
	end
end

local function Build(defaults, custom, index)
	local list = {}
	for i, token in ipairs(defaults) do
		token = custom and custom[i] or token
		list[i] = { token = token, label = Label(token, index) }
	end
	return list
end

-- Baut ns.Inner und ns.Pages aus Standard + db.layout = { inner = {[slot]=token}, pages = {[page]={[slot]=token}} }
function ns.BuildLayout(layout)
	layout = layout or {}
	local index = ClientEmotes()
	local pages = layout.pages or {}
	ns.Inner = Build(ns.DefaultInner, layout.inner, index)
	ns.Pages = {}
	for p, defaults in ipairs(ns.DefaultPages) do
		ns.Pages[p] = Build(defaults, pages[p], index)
	end
end

ns.BuildLayout()
