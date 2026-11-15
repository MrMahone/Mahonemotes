-- Feld 1 = 12 Uhr, dann im Uhrzeigersinn.
-- Beschriftungen kommen aus Locale.lua (L.EMOTES[token]).
local _, ns = ...

-- Innenring: 8 feste Felder à 45° (N, NO, O, SO, S, SW, W, NW).
-- Ruhehaltungen links (Knien, Sitzen, Schlafen), Tanzen gegenüber von Sitzen.
ns.Inner = { "POINT", "BEG", "DANCE", "SPIT", "BOW", "KNEEL", "SIT", "SLEEP" }

-- Außenring: 12 Felder à 30° (Feld 4 = 3 Uhr, Feld 7 = 6 Uhr, Feld 10 = 9 Uhr), blättert per Spirale.
-- Gegenüberliegende Felder sind Gegensätze, wo es sich anbietet.
ns.Pages = {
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
}

local function resolve(list)
	for i, token in ipairs(list) do
		list[i] = { token = token, label = ns.L.EMOTES[token] or token }
	end
end

resolve(ns.Inner)
for _, page in ipairs(ns.Pages) do
	resolve(page)
end
