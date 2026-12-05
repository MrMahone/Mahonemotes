-- Aufruf aus dem Projektordner: lua5.1 tests/layout_test.lua
-- Lädt Locale/Emotes/Core mit nachgebauten Client-Globals und prüft eigene Belegungen.

local failed = 0
local function eq(name, got, want)
	if got ~= want then
		failed = failed + 1
		io.write(("FAIL %s: erwartet %s, bekommen %s"):format(name, tostring(want), tostring(got)) .. "\n")
	end
end

-- Client-Nachbau
local onEvent
function GetLocale() return os.getenv("TEST_LOCALE") or "enUS" end
function CreateFrame()
	return {
		RegisterEvent = function() end,
		UnregisterEvent = function() end,
		SetScript = function(_, _, fn) onEvent = fn end,
	}
end
function wipe(t) for k in pairs(t) do t[k] = nil end return t end
SlashCmdList = {}
local printed = {}
function print(msg) printed[#printed + 1] = msg end

EMOTE1_TOKEN, EMOTE1_CMD1 = "QUESTION", "/question"
EMOTE2_TOKEN, EMOTE2_CMD1, EMOTE2_CMD2 = "THREATEN", "/threaten", "/doom"
EMOTE3_TOKEN, EMOTE3_CMD1 = "PONDER", "/ponder"
EMOTE4_TOKEN, EMOTE4_CMD1 = "HELLO", "/hello"

local ns = {}
for _, file in ipairs({ "Locale.lua", "Emotes.lua", "Core.lua" }) do
	assert(loadfile(file))("Mahonemotes", ns)
end
local applied = 0
ns.Wheel = { ApplyLayout = function() applied = applied + 1 end }

local function cmd(s) printed = {} SlashCmdList.MAHONEMOTES(s) return (printed[#printed] or ""):gsub("^|c%x+Mahonemotes|r: ", "") end

-- Laden ohne gespeicherte Variablen
MahonemotesDB = nil
onEvent(CreateFrame(), "ADDON_LOADED", "Mahonemotes")
eq("4 Seiten", #ns.Pages, 4)
eq("Seite 4 Feld 1", ns.Pages[4][1].token, "QUESTION")
eq("Seite 4 Feld 10", ns.Pages[4][10].token, "THREATEN")
eq("Innen 1", ns.Inner[1].token, "POINT")

-- Belegen per Token, Slash-Befehl und Zweitname
cmd("set 2 5 question")
eq("set Token", ns.Pages[2][5].token, "QUESTION")
eq("set Label", ns.Pages[2][5].label, ns.L.EMOTES.QUESTION)
cmd("set inner 3 /doom")
eq("set Zweitname", ns.Inner[3].token, "THREATEN")
cmd("set 1 12 PONDER")
eq("unbeschriftet: Label aus Befehl", ns.Pages[1][12].label, "Ponder")
eq("gespeichert", MahonemotesDB.layout.pages[2][5], "QUESTION")
eq("Nachbarfeld unverändert", ns.Pages[2][6].token, "FLIRT")

-- Fehler
eq("unbekannt", cmd("set 1 1 xyzzy"), ns.L.SET_UNKNOWN:format("xyzzy"))
eq("Feld zu groß", cmd("set 1 13 hello"), ns.L.SET_USAGE)
eq("Seite zu groß", cmd("set 5 1 hello"), ns.L.SET_USAGE)
eq("Innen zu groß", cmd("set inner 9 hello"), ns.L.SET_USAGE)
eq("unverändert nach Fehler", ns.Pages[1][1].token, "HELLO")

-- Zurück auf Standard: ohne Emote oder mit dem Standard-Emote
cmd("set 2 5")
eq("Standard ohne Emote", ns.Pages[2][5].token, "KISS")
eq("nicht mehr gespeichert", MahonemotesDB.layout.pages[2][5], nil)
cmd("set inner 3 dance")
eq("Standard-Emote speichert nichts", MahonemotesDB.layout.inner[3], nil)

-- Neu laden behält die Belegung
cmd("set 3 1 threaten")
onEvent(CreateFrame(), "ADDON_LOADED", "Mahonemotes")
eq("nach Reload", ns.Pages[3][1].token, "THREATEN")

-- list
cmd("list 4")
eq("list Seite 4", printed[1]:find("1=" .. ns.L.EMOTES.QUESTION, 1, true) ~= nil, true)
eq("list nur eine Zeile", #printed, 1)

-- reset layout behält Größe, reset löscht alles
cmd("size 200")
cmd("reset layout")
eq("reset layout", ns.Pages[3][1].token, "CHARGE")
eq("Größe bleibt", MahonemotesDB.radius, 200)
cmd("set 3 1 threaten")
cmd("reset")
eq("reset alles: Belegung", ns.Pages[3][1].token, "CHARGE")
eq("reset alles: Größe", MahonemotesDB.radius, 170)

io.write(failed == 0 and "Alle Layout-Tests bestanden.\n" or (failed .. " Layout-Test(s) fehlgeschlagen.\n"))
os.exit(failed == 0 and 0 or 1)
