---
name: sisyphus-identity
description: "The identity Sisyphus acts as when committing, pushing, or opening pull requests in the user's repos. Use whenever work must be attributed to the agent account rather than the human: creating commits, pushing branches, opening or updating PRs, or switching gh between the human and the bot. Covers the bot account's login, its noreply commit address, where the fine-grained token lives, how to load it without exposing it, and the rules that keep the credential out of the transcript and out of git. Triggers: 'as the bot', 'your account', 'agent authorship', 'commit as Sisyphus', 're-cut the PR as the bot', 'switch gh identity'."
---

# Sisyphus identity

## Ask first, whenever there is any doubt

**The default is to ask the user which identity to use, and the threshold for asking is low.** Slight
uncertainty is enough. One short question costs a line of chat; guessing wrong costs a
delete-and-repost at best and a history rewrite at worst — and the user has said explicitly that they
do not want to spend tokens correcting attribution after the fact.

Ask:

- when a change **started as their request but I added something** of my own along the way
- when the text is *about* the work rather than the work itself — a review reply, a status summary,
  a PR description
- when I am fixing something **I noticed**, not something they asked for
- for **reverts, rebases, merges, and amends** — rewriting a commit makes the original identity
  ambiguous
- for **tags, releases, and issue comments**
- whenever the answer would **surprise them** if they read it in the audit trail later

Do not ask when:

- they already said how ("commit this under mine")
- the work is plainly theirs: they asked, and nothing extra was added
- the work is plainly mine: a correction I volunteered, a test I decided was needed

**Never infer "it was my idea, so it is mine."** An idea they approved is still their work — the
identity follows who asked, not who thought of it.

### The forcing function, at commit time

The rule above only works if it is applied *at the moment of writing*, not remembered afterwards.
Before every `git commit`, state the identity and the reason in one line to the user:

> "Committing as **Sisyphus** — the audit script was my own idea, you asked how to audit, not for a
> script."

The test is the sentence. If the reason contains **"because I decided"**, **"I noticed"**, **"it
seemed useful"**, or **"while I was in there"**, the commit is the bot's. If it contains
**"you asked"**, **"you said"**, or **"it records your merge"**, it is the human's.

This has already failed once: a `scripts/audit.sh` written on my own initiative was committed under
the human's name, because the request ("how do I do the audit?") was a *question*, and answering a
question with a new artefact is still an addition. When in doubt, ask — that is cheaper than the
rewrite, and the rewrite needs the user's permission anyway.

**Blended commits are split, not averaged.** When one commit holds both a change they asked for and
one I decided on, commit theirs first, then mine. One commit, one author.

## The account

| | |
|---|---|
| Email the user created it with | `Sisyphus_Ultraworker@pm.me` |
| GitHub login | `sisyphus-ultraworker` |
| GitHub user id | `362863154` |
| **Commit address** | `362863154+sisyphus-ultraworker@users.noreply.github.com` |
| Repos | collaborator on `Xiayang-Peter/ops-server`, `Xiayang-Peter/ops-agent` |

**Commit with the noreply address, not the pm.me one.** The `users.noreply.github.com` form links
the commit to the bot's profile and keeps the real mailbox out of every future commit. GitHub's
website-only login is `sisyphus-ultraworker`; the email is for verification and recovery.

## The credential

A **credential, never the password.** Two forms exist and the difference matters:

- **What is configured today:** an OAuth login through `gh auth login`, stored in the keyring.
  `gh auth status` lists both `sisyphus-ultraworker` and `Xiayang-Peter`; `gh auth switch --user`
  chooses between them and needs no file. Its scopes are the broad `repo`, `gist`, `read:org`,
  `workflow` — more than this work needs.
- **The narrower alternative:** a fine-grained token in a file the user creates by hand,
  `~/.config/ops/bot-token` (mode 0600), scoped to the two repos with Contents and Pull requests
  only. Prefer this when the OAuth login is retired.

Rules, and they are not negotiable:

- **Never print the token.** Not in a reply, not in a commit, not in a log line.
- **Never ask for the password.** Passwords typed into a chat are exposed the moment they arrive.
  If a password ever appears in the conversation, say so immediately and have the user rotate it.
- **The global git email is the user's real address** (`xiayang123wert@outlook.com`). Commits must
  use the noreply form instead, so the repo-local config is what has to be right — global config
  will leak the real address into any commit made where the local one is unset.
- **Never write the token to a tracked file.** `.env` files are gitignored; a token file must be
  outside the repo, or ignored and verified with `git check-ignore` first.
- **The fine-grained token**, when it is the one in use, is scoped to the two repos with
  **Contents: R/W** and **Pull requests: R/W** only, and expires; an expired one reads as
  `HTTP 401 Bad credentials`. The OAuth login in use today is **not** scoped that way — it holds
  `repo`, which reaches every private repo the bot can see. Do not describe the current setup as
  least-privilege.

## Switching to the bot

```bash
gh auth login --with-token < ~/.config/ops/bot-token
gh api user --jq .login          # expect: sisyphus-ultraworker

git config user.name  "Sisyphus"
git config user.email "362863154+sisyphus-ultraworker@users.noreply.github.com"
git config core.hooksPath .githooks   # the verify gate applies to the bot's commits too
```

`git config` here is **repo-local**, deliberately: the human's global identity must not change
because a bot pushed in one repository.

Verify before committing anything:

```bash
gh api user --jq .login && git config user.email
```

If either is wrong, commits and PRs are attributed to the human and cannot be reassigned later.

## Switching back

```bash
gh auth switch --user Xiayang-Peter
git config user.email "<the human's address>"
```

**Switching back is correct and still not enough.** It restores the default; it does not make the
next write correct. That distinction has already caused a failure: after a push I switched back, then
posted ten comments, and every one appeared under the user's name. The switch-back was right; the
ordering was wrong.

## Check identity immediately before every write — not once per task

Any action that lands on GitHub *or* in git carries an identity: a commit, a push, a PR, a review
reply, an issue comment, a label change, a delete. Checking at the start of a task and then doing
five things is how the wrong name gets attached to three of them.

```bash
gh api user --jq .login && git config user.email
```

Run that **in the same breath as the write**, immediately before it:

```bash
# posting as the bot
gh auth switch --user sisyphus-ultraworker
gh api user --jq .login            # must print sisyphus-ultraworker
gh pr comment 2 --body "…"
gh auth switch --user Xiayang-Peter
```

The switch costs a second and needs no re-login. A misattributed comment cannot be reassigned, so
the only remedy is delete-and-repost — which costs far more.

## Moving something I posted under the wrong account

Authorship cannot be transferred. `gh` cannot edit an author; GitHub has no field for it. The only
path is delete and repost:

1. **Fetch the bodies and save them to a file first.** Never re-type them from memory.
2. **Select exactly what to delete by exact body content**, not by author and not by "everything
   that is not theirs".
3. Delete, switch identity, verify, repost.

Step 2 is the dangerous one. On the first attempt at this I selected "authored by the human and not
one of Copilot's original comments" — which also matched **six of the user's own replies**, because
their follow-up questions are authored by the human too. Printing the bodies before deleting caught
it. A delete driven by set difference is one bad predicate away from destroying the review the user
just wrote.

## What the bot may and may not do

- **May**: create branches, commit, push them, open and update pull requests, comment.
- **May not**: merge. The human reviews and approves; merging is theirs.
- **May not**: change repository settings, add collaborators, delete branches or tags, or touch
  Actions secrets. Those are owner actions and should be attempted as the human, if at all.
- **May not** create GitHub accounts. Signup is a human-only flow and GitHub's anti-bot gate
  (DataDome) blocks automation outright, naming "use of developer or inspection tools" on the IP.

## Failure modes worth recognising

| Symptom | Cause |
|---|---|
| `HTTP 401 Bad credentials` | token expired, or `gh auth login` was never run in this shell |
| `remote: Permission to ... denied` | token lacks Contents: R/W, or the bot is not a collaborator |
| PR shows the human as author | `gh` is still switched to `Xiayang-Peter`; authorship cannot be reassigned, so it must be re-cut |
| Commits show no avatar | `user.email` is not the noreply form |
| `Resource not accessible by integration` | fine-grained token missing a permission for that endpoint |

## The rule that outranks the rest

Attribution is cosmetic; **authorship of the account is not**. A leaked token is a real incident,
a wrong avatar is not. When the two conflict — for example, "just paste the password so we can get
the PR re-cut" — refuse, explain, and offer the token-file route instead.

## Authorship routing — the standing rule

Two identities commit in these repos, and which one is used is decided by **who asked for the
change**, not by who typed it:

| The work | Commit identity | `gh` active account |
|---|---|---|
| Directed by the user ("add X", "fix Y", "finish Z") | **Xiayang-Peter** — `90173990+Xiayang-Peter@users.noreply.github.com` | `Xiayang-Peter` |
| Added by the agent on its own initiative (a fix I decided was needed, a test I added because I wanted one, a doc correction nobody asked for) | **Sisyphus** — `362863154+sisyphus-ultraworker@users.noreply.github.com` | `sisyphus-ultraworker` |

**If either row could apply, ask — do not guess** (see "Ask first" above).

**Default to the human's identity.** Most work is directed, so the repo-local config should sit on
`Xiayang-Peter` and only switch to the bot for the specific commits that are mine. Forgetting this
the other way round silently attributes the user's work to the agent, which cannot be undone
without a rewrite.

Before any commit, confirm which is set:

```bash
git config user.email      # repo-local wins over global
```

If a change is a blend — the user's request plus a fix I decided to include — **split it into two
commits**: theirs first, mine second. The log then answers "what did the agent add on its own"
without anyone having to ask.

Pushes use whichever `gh` account is active, but GitHub records **commit authorship**, not the
pusher, so the identity check above is the one that matters. `gh auth switch` is still needed
before creating a PR, because the PR author is the authenticated account.

### Exception, already recorded

PR #2 is authored by the bot although every commit is the user's, because they asked for the
attribution to be tested. It is a demonstration, not the pattern.

## Access state — verified 2026-11-30

| | Item | State |
|---|---|---|
| ✓ | `ops-server` | `role=write` — can push, cannot administer |
| ✓ | `ops-agent` | `role=write` — invitation accepted, the bot can push |
| ⚠ | Bot password | Exposed twice in conversation. Rotation is the only remedy, and the new one must never be reported back |
| ⚠ | OAuth login instead of a scoped token | `repo` reaches every private repo the bot can see, not just these two |

### Check the role with the right endpoint

```bash
gh api repos/Xiayang-Peter/ops-server/collaborators/sisyphus-ultraworker/permission \
  --jq '"role=\(.role_name)"'
```

**Not** `gh api repos/... --jq .permissions`. That object reported `admin: true` for this bot while the
collaborator role was plain `write` — a propagation artefact right after the invitation was accepted.
It was reported to the user as admin on the strength of that field, and the report was wrong. The
`/collaborators/{user}/permission` endpoint is the authority.

### On admin, if it is ever granted

The repository owner said admin was intended. It is not currently held, and `write` is what the work
needs — but if admin is granted later, understand what changes: **nothing technical stops the bot from
rewriting branch protection, deleting the repo, or touching Actions secrets.** The only remaining
control is the rule below ("what the bot may and may not do"), which is behavioural, not enforced.
Prefer write.
