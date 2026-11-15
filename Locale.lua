local _, ns = ...

-- enUS ist Standard, andere Sprachen überschreiben einzelne Einträge
local L = {
	BINDING_WHEEL = "Emote wheel (hold)",
	PAGE = "Page %d/%d",
	SIZE_SET = "Radius set to %d.",
	SIZE_RANGE = "Radius must be between 140 and 300.",
	RESET = "Settings reset.",
	CHECK_NOLIST = "No emote list found in the client, cannot check.",
	CHECK_OK = "All emotes are known to the client.",
	CHECK_UNKNOWN = "Page %d, slot %d: %s unknown (may still work).",
	HELP = {
		"Bind a key under Key Bindings → Mahonemotes.",
		"Hold, pick a direction, release. Tap: wheel stays open, click to choose.",
		"Inner ring: stances (sit, kneel, sleep …). Outer ring: emotes with pages.",
		"Rotate clockwise past 12 o'clock or use the mouse wheel: next page.",
		"/memote size <140-300>  radius",
		"/memote check  verify emote tokens",
		"/memote reset  reset settings",
	},
	EMOTES = {
		HELLO = "Hello", THANK = "Thanks", CHEER = "Cheer", YES = "Yes",
		LAUGH = "Laugh", WAVE = "Wave", BYE = "Bye", APOLOGIZE = "Sorry",
		CRY = "Cry", NO = "No", SIGH = "Sigh", GREET = "Greet",
		HUG = "Hug", FLEX = "Flex", ROAR = "Roar", APPLAUD = "Applaud",
		KISS = "Kiss", FLIRT = "Flirt", CHICKEN = "Chicken", JOKE = "Joke",
		ROFL = "ROFL", SHRUG = "Shrug", CONGRATULATE = "Congrats", SALUTE = "Salute",
		CHARGE = "Charge!", FOLLOW = "Follow me", INCOMING = "Incoming", OPENFIRE = "Open fire",
		HEALME = "Heal me!", OOM = "Out of mana", WAIT = "Wait", HELPME = "Help!",
		FLEE = "Flee!", TRAIN = "Train", ATTACKMYTARGET = "My target", GOODLUCK = "Good luck",
		BOW = "Bow", POINT = "Point", DANCE = "Dance", BEG = "Beg",
		SIT = "Sit", SLEEP = "Sleep", KNEEL = "Kneel", SPIT = "Spit",
	},
}

local locales = {
	deDE = {
		BINDING_WHEEL = "Emote-Rad (halten)",
		PAGE = "Seite %d/%d",
		SIZE_SET = "Radius auf %d gesetzt.",
		SIZE_RANGE = "Radius muss zwischen 140 und 300 liegen.",
		RESET = "Einstellungen zurückgesetzt.",
		CHECK_NOLIST = "Keine Emote-Liste im Client gefunden, Prüfung nicht möglich.",
		CHECK_OK = "Alle Emotes sind im Client bekannt.",
		CHECK_UNKNOWN = "Seite %d, Feld %d: %s unbekannt (kann trotzdem funktionieren).",
		HELP = {
			"Taste unter Tastenbelegung → Mahonemotes belegen.",
			"Halten, Richtung wählen, loslassen. Kurz tippen: Rad bleibt offen, Klick wählt.",
			"Innenring: Haltungen (Sitzen, Knien, Schlafen …). Außenring: Emotes mit Seiten.",
			"Im Uhrzeigersinn über 12 Uhr drehen oder Mausrad: nächste Seite.",
			"/memote size <140-300>  Radius",
			"/memote check  Emote-Namen prüfen",
			"/memote reset  Einstellungen zurücksetzen",
		},
		EMOTES = {
			HELLO = "Hallo", THANK = "Danke", CHEER = "Jubeln", YES = "Ja",
			LAUGH = "Lachen", WAVE = "Winken", BYE = "Tschüss", APOLOGIZE = "Sorry",
			CRY = "Weinen", NO = "Nein", SIGH = "Seufzen", GREET = "Grüßen",
			HUG = "Umarmen", FLEX = "Muskeln", ROAR = "Brüllen", APPLAUD = "Applaus",
			KISS = "Kuss", FLIRT = "Flirten", CHICKEN = "Huhn", JOKE = "Witz",
			ROFL = "ROFL", SHRUG = "Schulterzucken", CONGRATULATE = "Gratulieren", SALUTE = "Salutieren",
			CHARGE = "Angriff!", FOLLOW = "Folgt mir", INCOMING = "Achtung", OPENFIRE = "Feuer frei",
			HEALME = "Heilung!", OOM = "Kein Mana", WAIT = "Warten", HELPME = "Hilfe!",
			FLEE = "Rückzug", TRAIN = "Zug", ATTACKMYTARGET = "Mein Ziel", GOODLUCK = "Viel Glück",
			BOW = "Verbeugen", POINT = "Zeigen", DANCE = "Tanzen", BEG = "Betteln",
			SIT = "Sitzen", SLEEP = "Schlafen", KNEEL = "Knien", SPIT = "Spucken",
		},
	},
}

local override = locales[GetLocale()]
if override then
	for k, v in pairs(override) do
		L[k] = v
	end
end

BINDING_HEADER_MAHONEMOTES = "Mahonemotes"
BINDING_NAME_MAHONEMOTES_WHEEL = L.BINDING_WHEEL

ns.L = L
