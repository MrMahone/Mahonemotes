<!-- Projektbeschreibung für CurseForge (Markdown-Editor). Englisch zuerst. -->
# Mahonemotes – Emote Wheel

A radial emote menu inspired by console-style wheels. Hold a key, flick the mouse in a direction, release – done.

## How it works
- Bind a key under **Key Bindings → Mahonemotes** (e.g. `Z`).
- **Hold** the key: the wheel opens at your cursor.
- **Move** the mouse a little: the **inner ring** has 8 stances (point, beg, dance, spit, bow, kneel, sit, sleep).
- **Move** further out: the **outer ring** has 12 emotes of 30° each. Up = *Hello*, down = *Bye*, right = *Yes*, left = *No*.
- **Release** to perform the emote. Release in the center to cancel.
- **Tap** the key instead: the wheel stays open, left-click (or press the key again) to choose, right-click or Escape to close.

## Spiral pages (outer ring)
Keep rotating **clockwise past 12 o'clock** and the next page appears; rotate back to return. The mouse wheel also flips pages.

- Page 1 – everyday: hello, thanks, cheer, yes, laugh, wave, bye, sorry, cry, no, sigh, greet
- Page 2 – fun: hug, flex, roar, applaud, kiss, flirt, chicken, joke, rofl, shrug, congrats, salute
- Page 3 – group: charge, follow, incoming, open fire, heal me, oom, wait, help, flee, train, attack my target, good luck
- Page 4 – expressions: question, curious, smile, shy, surprised, plead, talk, bored, angry, threaten, confused, gasp

## Custom layout
Put any emote on any slot. Slots are numbered from the top, clockwise (outer ring 1–12, inner ring 1–8).
- `/memote set 2 5 question` – page 2, slot 5 becomes */question*
- `/memote set inner 3 threaten` – inner ring, slot 3
- `/memote set 2 5` – restore the default for that slot
- `/memote list [page|inner]` – show the current layout
- `/memote reset layout` – back to the default layout

## Commands
- `/memote` – help
- `/memote size <140-300>` – wheel radius
- `/memote check` – verify emote tokens against your client
- `/memote reset` – reset all settings (size and layout)

Works in combat (emotes are not protected actions). No dependencies, no libraries.

*Available in English and German (chosen automatically by your client language).*

---

## Deutsch
Emote-Radialmenü: Taste halten, Maus in eine Richtung ziehen, loslassen. Innenring mit 8 Haltungen (Sitzen, Knien, Schlafen …), Außenring mit 12 Feldern à 30° pro Seite, oben Hallo, unten Tschüss. Im Uhrzeigersinn über 12 Uhr weiterdrehen (oder Mausrad) blättert zur nächsten Seite. Kurz tippen lässt das Rad offen, Klick wählt.

Eigene Belegung: `/memote set <page|inner> <slot> <emote>`, z.B. `/memote set 2 5 question`. `/memote list` zeigt die Belegung, `/memote reset layout` stellt den Standard wieder her.

---

Enjoying Mahonemotes? [Buy me a coffee ☕](https://buymeacoffee.com/mcmahone)
