# Mahonemotes 0.4.0

- **Custom layouts:** put any emote on any slot with `/memote set <page|inner> <slot> <emote>`, e.g. `/memote set 2 5 question`
  - Emote names, slash commands and localized commands all work (`question`, `/question`)
  - `/memote set 2 5` without an emote restores the default slot, `/memote reset layout` restores everything
  - `/memote list` shows the current layout (slot 1 = top, clockwise)
- **New page 4 – expressions:** question, curious, smile, shy, surprised, plead, talk, bored, angry, threaten, confused, gasp
- `/memote check` now also checks the inner ring
