---
topic: opencode
path: /var/home/peter/.config/opencode/memory/opencode.md
host: peter@bazzite
session: ses_e0ef67046ffeoO6qgfXymF6eeK
created: 2026-11-19
updated: 2026-11-20
facts: 9
journal: "[[journal/2026-11]]"
generated: 2026-12-06
---

## Summary

Journal-first store: facts go in journal/YYYY-MM.md, bin/mem sync renders everything else.
Config lives in /var/home/peter/.config/opencode: AGENTS.md, memory/, journal/, bin/mem.
AGENTS.md is injected into every request, OMO subagents included.
OMO user rules: ~/.omo/rules preferred, ~/.claude/rules also scanned.

<!-- mem:facts -->
## Facts

- 2026-11-20 — ds asr turned a 31m48s 403MiB mp4 into a 10931-char timestamped transcript in 1m43s over 17 chunks, so transcribing long media through DeepSeek ASR is cheap and practical; it misreads proper nouns as homophones (玛米亚 became 妈咪, Links became 令使). `t1`
- 2026-11-20 — DeepSeek application APIs are wrapped by /var/home/peter/.config/opencode/bin/ds with subcommands models, search, fetch, ocr, asr, tts, documented by the deepseek-api skill; it reads the key from ~/.local/share/opencode/auth.json, is not on PATH, and ds asr auto-chunks media into 115-second pieces before calling /v1/tools/asr. `t1`
- 2026-11-19 — opencode 1.19.5 injects ~/.config/opencode/AGENTS.md into every agent request including OMO subagents; OMO's chat.system.transform only appends to the system array. `t1`
- 2026-11-19 — mem facts must be a single line and must not contain the pipe character, because the journal line format is date-pipe-topic-pipe-tier-pipe-fact-pipe-link-pipe-session-pipe-host. `t1`
- 2026-11-19 — git restore inside ~/.config/opencode discards uncommitted memory work from every concurrent session because the store is one shared repo; commit before restoring. `t1`
- 2026-11-19 — bin/mem infers the session id from the newest row in ~/.local/share/opencode/opencode.db, so a fact written by one session can be stamped with another session id when several run in the same directory; pass --session to be exact. `t1`
- 2026-11-19 — bin/mem commands: add <fact> --topic [--tier t0/t1/t2] appends a journal line and infers the session id from ~/.local/share/opencode/opencode.db, sync renders everything (--check reports drift without writing), promote <pattern> --to <tier> restates a fact higher, prune --apply moves duplicates and 180-day-stale facts to journal/.archive, list dumps evaluated memory. `t1`
- 2026-11-19 — The mem store is journal-first: journal/YYYY-MM.md under the opencode config dir is the only input, and memory/*.md, the AGENTS.md mem block and ~/.omo/rules/memory-*.md are all rendered by bin/mem sync, which also deletes generated files that no journal line backs. `t1`
- 2026-11-19 — Memory tiers render to: t0 as Always true lines in AGENTS.md (cap 60 lines / 4000 chars), t1 as memory/<topic>.md, t2 as memory/deep/<topic>.md; a topic summary loads by path glob when topics.json gives globs, which sync turns into ~/.omo/rules/memory-<topic>.md. `t1`

<!-- /mem:facts -->
