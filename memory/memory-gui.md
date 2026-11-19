---
topic: memory-gui
path: /var/home/peter/.config/opencode/memory/memory-gui.md
host: peter@bazzite
session: ses_e0ef67046ffeoO6qgfXymF6eeK
created: 2026-11-19
updated: 2026-11-19
facts: 4
journal: "[[journal/2026-11]]"
deep:
  - "[[memory/deep/memory-gui/api]]"
globs: ["**/memory-gui/**"]
generated: 2026-11-19
---

## Summary

Desktop GTK4 plus WebKit GUI over this memory store, switchable between English and Chinese.
Source: /var/home/peter/.local/share/memory-gui (git repo). Launch with memory-gui.
POST /api/topic creates topics and sets globs; screenshots via MEM_GUI_SNAPSHOT.

<!-- mem:facts -->
## Facts

- 2026-11-19 — The memory GUI lives at /var/home/peter/.local/share/memory-gui (git repo, branch main) and launches from ~/.local/bin/memory-gui as a GTK4 plus WebKit 6.0 window over a stdlib JSON API; ~/Desktop/memory-gui is a mirror without .git. `t1`
- 2026-11-19 — The memory GUI exposes POST /api/topic to create a topic with its first fact and to set its globs; globs in memory/topics.json become ~/.omo/rules/memory-<topic>.md on mem sync. `t1`
- 2026-11-19 — The memory GUI UI is bilingual English and Chinese through the STRINGS table in web/app.js; the choice persists in localStorage and a lang URL parameter overrides it. CJK renders with Noto Sans CJK SC. `t1`
- 2026-11-19 — Screenshots of the memory GUI are captured by WebKit itself through MEM_GUI_SNAPSHOT; Chrome flatpak headless writes PNGs inside its sandbox and they never reach the host home. `t1`

## Deep

- [[memory/deep/memory-gui/api]]

<!-- /mem:facts -->
