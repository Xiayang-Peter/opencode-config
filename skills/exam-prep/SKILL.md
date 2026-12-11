---
name: exam-prep
description: Creates compact exam-prep cheatsheet summaries for Peter's university course vaults and runs interactive quiz rounds (via the question tool) to find weak spots, then emphasises them in the summary. Use when Peter says "exam prep", "cheatsheet", "make a W{n}Exam", "study for the test", "test prep", "quiz me", "ask me questions", "go through the keypoints", "help me prep for the test", or mentions a handwritten sheet, closed-book test, or Test N — for ANY course (COMPSCI 701/705/742/760 or any future vault), not just one. Pairs with the school-notes skill for vault navigation.
---

# Exam Prep Cheatsheet + Quiz

Two parts that feed each other:

1. **Cheatsheet file** — a compact, exam-ready block Peter handwrites onto his allowed sheet.
2. **Interactive quiz** — ask 4–6 questions first, find his weak spots, then give those areas extra space in the file.

If Peter asks to "go through keypoints" for a week, the expected deliverable is this combo: quiz + cheatsheet block.

## Companion skills

- **school-notes** — vault map + navigation. Load it FIRST to locate the course vault and its files.
- **lecture-note-format** — base note style (callouts, highlight budget, headings) that cheatsheets inherit.

## Discover the course's conventions (never assume)

1. Load **school-notes**, open the target course vault.
2. Scan for existing exam-prep artifacts (`*Exam*`, `*Cheat*`, `*Test*`, `*Study Guide*`) and read the newest one.
3. Match its format, folder placement, naming, density, and voice exactly — extend the established pattern, never invent a new one.
4. Find the test format (closed book? handwritten sheet? duration?) from course announcements in the notes, or ask Peter. It is the biggest constraint on the block.

Patterns observed so far (verify; extend this table when a new course is set up):

| Course | Pattern |
|---|---|
| COMPSCI 705 | per-week `Week {n}/W{n}Exam.md` |
| COMPSCI 701 | `Test {n} Cheat Sheet.md` + `Test {n} Study Guide.md` at vault root |

## Cheatsheet layout (the shared pattern)

- Title in the course's existing style (e.g. `# W6 Exam Cheatsheet`) → one-line arc of the period → `##` per lecture/reading cluster → `> [!success]` key takeaways → `## Related Notes` (wikilinks; only link files that exist).
- Tables beat prose. Use `→` chains and `·` separators. Bold key terms on first mention.
- `==highlights==` = must-memorize only, **≤ 6 pairs per file** (verify: `grep -o '==' file | wc -l` ≤ 12).
- Dense by design — every line must survive being handwritten. Match the existing files' scale (~90–130 lines per week block) and the allowed sheet's size.

## Workflow

1. **Locate + gather**: school-notes → course vault → the period's enriched lecture notes (`W{n}L*.md`), reading notes (`W{n}R*.md`), prior exam files. Lecture notes usually have captions/transcripts merged — do not re-read raw transcripts unless asked.
2. **Distill keypoints**: core frameworks (as tables), precise definitions, anything flagged as testable ("if this were a test question, this is the rubric"), confusable neighbours, mnemonics.
   - Honour explicit requests: e.g. "put X | Goal | practice example", "put the chart from the note", "emphasise Y".
3. **Quiz round** — use the `question` tool in ONE call with 4–6 questions. Non-negotiable rules:
   - **Vary the correct option's position.** Spread it across first / middle / last and never repeat a slot in back-to-back questions. Peter called out an "always first" pattern as intuitively guessable — re-scan the finished round and reshuffle before sending.
   - **Include 1–2 written "thinking" questions.** He wants to write his own thoughts, not only recognise: short prompts like "write your one-sentence definition / redesign / research question". The tool's auto "Type your own answer" field is his writing space — say so in the question text, and respond with feedback rather than a pass/fail score.
   - MCQs: 4 options, short neutral descriptions, same-family distractors, and at least one "feels right but isn't" trap per round.
   - Treat "you may ask me questions" / "ask me some questions" as a request to quiz him.
   - Grade after the round: score + one-line reasoning per miss; wrong answers are the point. Offer follow-up rounds focused on the misses.
   - Question types + worked example: `references/quiz-patterns.md`.
4. **Fold results into the file**:
   - Missed or requested topics get more space + a small practice example.
   - Add mnemonics that emerge (example from a 705 drill: goal-word cue — "test/measure → postpositivism · understand/describe → constructivism · change/amplify → advocacy · fix/ship/report → pragmatism").
   - If Peter pasted an image into a note that looks like exam material, read it (the `read` tool attaches PNGs; if unreadable, ask him) and render its content as a table.
5. **Verify**: line count consistent with the course's existing files, `==` pairs ≤ 6, headings sane, every `[[wikilink]]` resolves to an existing file.
6. **Report** concisely: file path + what was added/emphasised.

## Quality bar

- Every line earns its place on the allowed sheet — no filler, no transcript dumps.
- Source of truth = the vault's enriched notes; never invent facts.
- Keep the established style of that course's existing exam files.

## Bundled resources

- `references/quiz-patterns.md` — question-type taxonomy (including written/thinking prompts), format rules, worked example, grading style. Read it before running a quiz round.
