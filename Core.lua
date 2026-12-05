local addonName, ns = ...
local L = ns.L

local defaults = {
	radius = 170,
	deadzone = 40,
	hold = 0.2,
}

local function Print(msg)
	print("|cffffd100Mahonemotes|r: " .. msg)
end

-- Der Rückgabewert von PerformEmote ist auch bei Erfolg oft false, deshalb keine Meldung
function ns.PerformEmote(token)
	if C_ChatInfo and C_ChatInfo.PerformEmote then
		C_ChatInfo.PerformEmote(token)
	elseif DoEmote then
		DoEmote(token)
	end
end

-- Aufgerufen aus Bindings.xml, keystate ist "down" oder "up"
function Mahonemotes_OnKey(keystate)
	if not ns.db then
		return
	end
	if keystate == "down" then
		ns.Wheel:KeyDown()
	else
		ns.Wheel:KeyUp()
	end
end

local function ApplyDefaults(db)
	for k, v in pairs(defaults) do
		if db[k] == nil then
			db[k] = v
		end
	end
end

-- Vergleicht die Tokens mit den EMOTEn_TOKEN-Globals des Clients.
-- Reine DoEmote-Tokens (z.B. GOODLUCK) fehlen dort und erscheinen als unbekannt.
local function CheckTokens()
	local known, any = {}, false
	for i = 1, 1000 do
		local t = _G["EMOTE" .. i .. "_TOKEN"]
		if t then
			known[t], any = true, true
		end
	end
	if not any then
		Print(L.CHECK_NOLIST)
		return
	end
	local ok = true
	local function check(where, list)
		for s, e in ipairs(list) do
			if not known[e.token] then
				ok = false
				Print(L.CHECK_UNKNOWN:format(where, s, e.token))
			end
		end
	end
	check(L.INNER, ns.Inner)
	for p, page in ipairs(ns.Pages) do
		check(L.PAGE_N:format(p), page)
	end
	if ok then
		Print(L.CHECK_OK)
	end
end

-- "inner"/"i" oder Seitenzahl + Feld -> Liste der Standardbelegung, Feld; nil bei ungültiger Angabe
local function Target(where, slot)
	slot = tonumber(slot)
	local defaults
	if where == "inner" or where == "i" then
		defaults = ns.DefaultInner
	else
		defaults = ns.DefaultPages[tonumber(where) or 0]
	end
	if defaults and slot and defaults[slot] then
		return defaults, slot
	end
end

local function SetSlot(arg)
	local where, slot, emote = arg:lower():match("^(%S+)%s+(%S+)%s*(%S*)$")
	local defaults
	if where then
		defaults, slot = Target(where, slot)
	end
	if not defaults then
		Print(L.SET_USAGE)
		return
	end
	local token
	if emote ~= "" then
		token = ns.ResolveToken(emote)
		if not token then
			Print(L.SET_UNKNOWN:format(emote))
			return
		end
	end
	if token == defaults[slot] then
		token = nil
	end
	local layout = ns.db.layout or {}
	local list
	if defaults == ns.DefaultInner then
		layout.inner = layout.inner or {}
		list = layout.inner
	else
		local p = tonumber(where)
		layout.pages = layout.pages or {}
		layout.pages[p] = layout.pages[p] or {}
		list = layout.pages[p]
	end
	list[slot] = token
	ns.db.layout = layout
	ns.BuildLayout(layout)
	local e = (defaults == ns.DefaultInner and ns.Inner or ns.Pages[tonumber(where)])[slot]
	Print(L.SET_DONE:format(e.label, e.token))
end

local function ListLayout(arg)
	local function show(title, list)
		local parts = {}
		for s, e in ipairs(list) do
			parts[s] = s .. "=" .. e.label
		end
		Print(title .. ": " .. table.concat(parts, ", "))
	end
	arg = arg:lower()
	if arg == "" or arg == "inner" or arg == "i" then
		show(L.INNER, ns.Inner)
	end
	for p, page in ipairs(ns.Pages) do
		if arg == "" or tonumber(arg) == p then
			show(L.PAGE_N:format(p), page)
		end
	end
end

SLASH_MAHONEMOTES1 = "/memote"
SLASH_MAHONEMOTES2 = "/mahonemotes"
SlashCmdList.MAHONEMOTES = function(msg)
	local cmd, arg = msg:match("^(%S*)%s*(.-)$")
	cmd = cmd:lower()
	if cmd == "size" then
		local r = tonumber(arg)
		if r and r >= 140 and r <= 300 then
			ns.db.radius = math.floor(r)
			ns.Wheel:ApplyLayout()
			Print(L.SIZE_SET:format(ns.db.radius))
		else
			Print(L.SIZE_RANGE)
		end
	elseif cmd == "check" then
		CheckTokens()
	elseif cmd == "set" then
		SetSlot(arg)
	elseif cmd == "list" then
		ListLayout(arg)
	elseif cmd == "reset" and arg:lower() == "layout" then
		ns.db.layout = nil
		ns.BuildLayout()
		Print(L.RESET_LAYOUT)
	elseif cmd == "reset" then
		wipe(ns.db)
		ApplyDefaults(ns.db)
		ns.BuildLayout()
		ns.Wheel:ApplyLayout()
		Print(L.RESET)
	else
		for _, line in ipairs(L.HELP) do
			Print(line)
		end
	end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, name)
	if name ~= addonName then
		return
	end
	MahonemotesDB = MahonemotesDB or {}
	-- 0.3.0: alter Standardradius 130 ist für den Innenring zu klein
	if MahonemotesDB.radius == 130 then
		MahonemotesDB.radius = nil
	end
	ApplyDefaults(MahonemotesDB)
	ns.db = MahonemotesDB
	ns.BuildLayout(ns.db.layout)
	ns.Wheel:ApplyLayout()
	self:UnregisterEvent("ADDON_LOADED")
end)
