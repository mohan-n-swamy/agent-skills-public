---
name: resume
description: Resume parked work when the user says "/resume", "resume", "pick up where we left off", or mentions running out of tokens/context. Local-first intelligent pick — .session/<slug> by name/time/context; global pointer is thin fallback only. Ladder-aware — reads the stamp's kind (park=mid-flight · save=milestone, wrap-up owed · wrap=closed), worktree, artifacts, and claude_session id (offers `claude --resume <id>` for the exact conversation point).
metadata:
  short-description: Intelligent local session resume (ladder-aware)
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /resume - bridge

Canonical: `~/.claude/commands/resume.md`  
Helper: `bash ~/.claude/scripts/session-state.sh`

## Workflow (local-first, proceed without asking)

1. Parse query: `/resume`, `/resume <slug|job words>`, `/resume --list`, `/resume --global`.
2. Local first:
   ```bash
   bash ~/.claude/scripts/session-state.sh list
   bash ~/.claude/scripts/session-state.sh show . "<query-or-empty>"
   ```
   - Bare `/resume` → pick the freshest non-wrapped session, name runners-up in one line. No menu, no AskUserQuestion. Ask only if none is open, the global registry has several candidates, or the query is ambiguous.
   - Score-match slug/name/objective when query given; ambiguous → ask.
   - Stale >24h → flag; corroborate with git.
3. Global pointer only if no local `.session/` — and only if `project:` matches cwd; else surface mismatch.
4. Cheap context: `git branch`, `log -5`, `status --short`, STATUS.md if present.
5. Brief ≤15 lines (objective / where / next / blocker / source). No OB crawl by default (`--with-ob` optional).
6. State objective and next step, then do the next step in the same turn. No "say continue". Stop and ask once only if the step is a one-way door (Mohan's edict, `~/.agents/AGENTS.md`) or git contradicts the stamp.

## Do not

- Treat legacy multi-SECTION global dumps as canonical
- Query OB park-checkpoints every resume
- End with a menu, "say continue" or "confirm" when the next step is a two-way door


---
<!-- Detailed command workflow -->
---
description: "Load the right parked session by name, time, context and ladder rung (park, save, wrap-up). Use when returning to earlier work or starting after a /park."
pillar: effectiveness
---

# /resume — intelligent, local-first, session-name + time + context + ladder aware

Load the right parked session. **Not** "always open the global dump."

Helper: `~/.claude/scripts/session-state.sh`

## Ladder awareness (what kind of stamp am I reading?)

Stamps come from the session ladder (`/park` = stamp only · `/save` = milestone pointer · `/wrap-up` = new state — canonical table in `/park`). The `kind` in meta.env changes how to interpret the stamp:

| last kind | means | resume posture |
|---|---|---|
| `park` | mid-flight, possibly uncommitted — exact-point switch | expect dirty tree; trust Next literally; docs/wiki/OB say NOTHING about this work yet |
| `save` | milestone landed; surfaces hold pointers, not state | job still open; wiki/docs have pointer bullets awaiting a wrap-up fold |
| `wrap` | job closed; surfaces describe current truth | resuming means NEW work — expect a fresh slug, don't continue a wrapped session by default |

Stamps also carry (since 2026-08-01): **worktree** path, **claude session id**, and **artifacts** list. Use all three:

- `claude_session` present → offer the exact-point reopen: `claude --resume <id>` (gets the full prior conversation, not just the notes). Mention it in the brief; use it when the stamp's Next needs context the resume.md can't hold.
- `worktree` ≠ cwd → loud mismatch, same as project mismatch.
- `## Artifacts` → these are the files/URLs the session produced; re-open the ones Next references before continuing.

## Decision tree (in order)

### 0. Parse invocation

| user says | action |
|---|---|
| `/resume` | pick the freshest open session and proceed (see below) |
| `/resume 007-keypool` | exact slug or score-match query against local sessions |
| `/resume the keypool design` | score-match on name/objective/body |
| `/resume --list` | list local sessions only, stop |
| `/resume --global` | show thin global pointer only (debug) |

### Bare `/resume` = pick the freshest open session, then proceed

No question back (A6). Pick the freshest non-wrapped (`kind` park or save) session in cwd. Name the runners-up in one line (`also here: slug · age · kind`). Do not use AskUserQuestion for this.

Ask only when: (a) no non-wrapped session exists (list closed ones, say resuming means new work), (b) the cwd has no `.session/` and the global registry has several candidates, or (c) the query is ambiguous across two sessions. Anything else, pick and go.

The brief (§4) states the Next action, the artifacts it needs, and the exact-point alternative (`claude --resume <session-id>`). Do not offer the choice as a question.

### 1. Local directory FIRST

```bash
bash ~/.claude/scripts/session-state.sh list          # what lives here
bash ~/.claude/scripts/session-state.sh pick . "<query-or-empty>"
# or show:
bash ~/.claude/scripts/session-state.sh show . "<query-or-slug>"
```

Bare `/resume`: the picker exits 2 (MULTI_FRESH) when several sessions are under 24h old, and it does not skip wrapped ones. So run `list`, choose the freshest non-wrapped slug yourself, then `show . <slug>` (a named slug bypasses the picker).

Rules inside `pick`:

1. **Query/slug given** → score name + slug + objective + resume body + recency. Ambiguous top-2 → list and **ask**, don't guess.
2. **No query** → auto-pick the freshest non-wrapped session (see above). List runners-up in one line.
3. **ACTIVE** only breaks a tie between equally fresh non-wrapped sessions; a wrapped session is never picked for being ACTIVE.
4. **Stale (>24h)** → still list but flag: corroborate with git before trusting "Where/Next".
5. **No local `.session/`** → use the global registry (`global-list 10`); one project-matching candidate is picked, several are listed and asked.

### 2. Global registry (cross-project — the "which session was that?" fix)

```bash
bash ~/.claude/scripts/session-state.sh global-list 10
```

Lists the 10 most-recent sessions ACROSS ALL projects (slug · age · project · next-action · exact resume command). Use when: no local `.session/` in cwd, OR the query matches nothing local, OR user asks "what can I resume" / "where was I". Every park/save/wrap/autosave upserts `~/.claude/state/sessions-index.json`, so this list is always current. Present the list. One candidate whose `project:` matches cwd is picked; otherwise let Mohan pick — never guess across projects.

Legacy thin pointer (single most-recent, still written):

```bash
bash ~/.claude/scripts/session-state.sh global-read
```

- Pointer's `project:` == cwd (or parent) → open that `local:` path.
- Pointer's project ≠ cwd → **surface mismatch**: "Global points at X; you are in Y. Local sessions: … / cd X?" Do not auto-load foreign project state as if it were this repo.
- Global is thin (path + slug + one-liner). Never treat multi-SECTION global dumps as canonical going forward; if you see old SECTION 0/1/2 format, prefer any local `.session/` and warn the dump is legacy.

### 3. Context sensitivity (this prompt + cwd)

Before briefing, fold in cheap signals (parallel):

```bash
git branch --show-current
git log --oneline -5
git status --short
# STATUS.md only if present (closest, not a vault copy)
```

- If resume **Next** says "assemble 007" but branch is unrelated → flag conflict.
- If user prompt names a job ("continue the design pack") and local slug matches → prefer that over ACTIVE.
- If GOAL-CONTRACT line in resume says UNMET → top of brief, loud.

### 4. Brief (≤15 lines) — then stop or continue

```
RESUME — <slug> · age <Nh> · last: <park|save|wrap>
project: <path>   worktree: <✓ match | MISMATCH: stamp says …>
branch:  <git>  (resume said: <branch@head>)
objective: …
where: …
next: …
blocker: …
artifacts: <n refs — list the ones Next needs>
exact-point: claude --resume <session-id>   (if stamped)
knowledge: <park: not published · save: pointers on docs/wiki/OB, wrap-up owed · wrap: surfaces current>
source: local .session/<slug>/resume.md
git: clean|dirty|…   STATUS: … (if any)
```

- Re-read **only** files named in Next/Where if continuing.
- Do **not** query OB park-checkpoints by default (token sink). Optional: `/resume --with-ob` for corroboration when local missing/stale.
- Do **not** smoke last-completed feature unless project has a completion ledger **and** user is about to build new work (`/resume --smoke`).

### 5. Proceed (no question back)

State objective and next step in the brief, then do the Next step in the same turn. Do not end with a menu, "say continue", or "confirm".

Stop and ask only if the Next step is a one-way door under Mohan's edict (`~/.agents/AGENTS.md`): prod data, deploy to users, force-push to a shared branch, deleting what you did not make, a message sent to another person. Then state the step and ask once. Also stop if git contradicts the stamp (branch or worktree mismatch) — say so and ask. `PRIMARY GOAL: UNMET` is normal for a parked task: report it and continue.

---

## What we killed

| old | why |
|---|---|
| Always read global multi-SECTION dump first | wrong project / wrong session |
| OB list_chunks park-checkpoint every resume | deferred; local is SoR |
| MCP memory search + auto-memory crawl | corroboration only when local empty |
| Full goal-contract re-run every time | only if UNMET or `--full` |

## V-gate for this command

- Bare `/resume` auto-picks the freshest non-wrapped session, briefs, and proceeds with Next. No menu, no "say continue".
- Next is a one-way door → states it and asks once.
- `/resume <job words>` hits the matching slug.
- Cwd with no `.session/` uses global pointer and says so.
- Brief ≤15 lines.
- Stamp with `claude_session` → brief shows the `claude --resume <id>` exact-point line.
- Last kind = `save` → brief says wrap-up is owed (pointers unfolded).
- Stamp worktree ≠ cwd → mismatch surfaced, not silently loaded.
