---
topic: memory-gui/api
path: /var/home/peter/.config/opencode/memory/deep/memory-gui/api.md
host: peter@bazzite
session: ses_e0ef67046ffeoO6qgfXymF6eeK
created: 2026-11-19
updated: 2026-11-19
facts: 2
parent: "[[memory/memory-gui]]"
journal: "[[journal/2026-11]]"
generated: 2026-11-19
---

## Summary

<!-- mem:facts -->
## Facts

- 2026-11-19 — memory-gui runtime: app.py imports server.py and runs it on a daemon thread, binds port 8766 or an ephemeral one, and mirrors document.title into the GTK header bar; Discard runs git restore then removes untracked memory files. `t2`
- 2026-11-19 — memory-gui API: server.py binds 127.0.0.1 and requires the per-run token in X-Mem-Token on every api route; a POST without it returns 403. Routes cover state, search, check, diff, history, commit-by-sha, add, sync, promote, prune, summary, topic and discard. `t2`

<!-- /mem:facts -->
