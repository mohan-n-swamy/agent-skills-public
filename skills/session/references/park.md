---
name: park
description: Quick mid-flight park when the user says "/park", "park this", "save state and stop", "pause at next logical point", or asks to compact/resume later. Lightest rung of the ladder (park=stamp · save=pointer · wrap-up=new state) — writes local .session/<slug>/resume.md + thin global pointer only; NO docs/wiki/OB updates (those belong to /save and /wrap-up); OB/memory-distill deferred unless --full.
metadata:
  short-description: Park local named session (stamp only, lightest rung)
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /park - bridge

Canonical workflow: `~/.claude/commands/park.md`  
Helper: `bash ~/.claude/scripts/session-state.sh`

## Frugal path (default)

1. Short git preflight (`status --short`, unpushed head -5). No dead-code scan, no Codex.
2. Name the session by **main job** (kebab slug). If `.session/` already has ≥2 fresh sessions and slug unclear → ask once.
3. Write local + thin global:
   ```bash
   bash ~/.claude/scripts/session-state.sh write \
     --slug "<slug>" --name "<name>" \
     --objective "<1 sentence>" --where "<1-2 lines>" \
     --next "<exact next>" --blocker "<or none>" --kind park
   ```
4. Touch STATUS.md only if it exists (one-line Updated + next).
5. Report: `Parked · <slug> · .session/<slug>/resume.md` + resume hint.

## Deferred (not default)

OB park-checkpoint · memory-distill · daily/NotebookLM → only `/park --full` or `/park --with-ob`.

## Do not

- Append multi-project SECTION dumps to `~/.claude/state/resume-state.md`
- Add session pointers to MEMORY.md
- Fan out sub-agents for park


---
<!-- Detailed command workflow -->
---
description: "Quick mid-flight context switch: stamp the session so /resume works, no commit or knowledge pass. Use when switching jobs midway, even uncommitted."
pillar: rigor
---

# /park — quick mid-flight context switch (lightest rung)

Clean context-switch, usually **midway through a job — often before any commit**. Bare essentials only: stamp the session so `/resume` works. **No knowledge pass** — docs/wiki/OB are NOT park's job.

## Session ladder (canonical — park → save → wrap-up)

| rung | command | when | knowledge surfaces (docs · wiki · OB) |
|---|---|---|---|
| 1 | `/park` | switching context midway, possibly uncommitted | **none** — session stamp only |
| 2 | `/save` | milestone reached, commit made | **pointer** — one-line delta on each surface referencing the milestone |
| 3 | `/wrap-up` | job done | **new state** — docs, wiki, OB rewritten to reflect current truth |

Progressive means each rung does more; park deliberately does the least.

Shared helper: `~/.claude/scripts/session-state.sh`

## Layout (canonical)

```
<project>/.session/
  ACTIVE                 # last-touched slug
  index.md
  <slug>/
    resume.md            # ≤20 lines — THE resume artifact
    meta.env
~/.claude/state/resume-state.md   # THIN pointer only (project + slug + path)
```

**Never** dump multiple projects into the global file. Multi-session same folder = multiple `.session/<slug>/`.

## Session name (required when ambiguous)

Slug = kebab of the **main job** this session owns (not the repo name).

- Good: `007-keypool-learning`, `daily-template-fold`, `riya-shadow-pii`
- Bad: `session`, `work`, `hub-checker` (repo-level — collides)

If two sessions already live under `.session/` and no slug is obvious from the primary objective → **ask once**: "Session name for this park?" then slugify.

Override: `/park 007-keypool` or `/park --name "007 keypool design"`.

---

## Phase A — NOW (blocking, cheap)

Run in parallel where independent. Skip dead-code scans, Codex review, memory-distill, daily-note, NotebookLM.

### A1. Git preflight (short)

```bash
git status --short
git log @{upstream}..HEAD --oneline 2>/dev/null | head -5 || true
```

- Dirty tree → list files; ask commit/stash **only if** user might lose work. Do not block park on "please push" unless user wants clean.
- Unpushed → one-line note, not a full report card.

### A2. Derive session fields (from THIS conversation — no re-read marathon)

| field | rule |
|---|---|
| name/slug | main job, kebab ≤40 chars |
| objective | one sentence |
| where | 1–2 lines: done + branch@HEAD |
| next | **exact** cold-start action (file path / command) |
| blocker | one line or `(none)` |
| session-id | Claude Code session UUID — taken from the harness (`$CLAUDE_CODE_SESSION_ID`) by `session-state.sh write` itself; pass `--session-id` only as a UUID read from the scratchpad dir path, and omit it if unsure. NEVER the newest transcript file. No reliable id = `none` in resume.md. Enables `claude --resume <id>` back to the EXACT conversation point. |
| artifacts | `;`-separated refs to everything this session produced/touched that a resumer needs: spec dirs, design files, scripts, PR/issue URLs, scratchpad outputs |

### A3. Write local + thin global (all rungs pass session-id + artifacts)

```bash
bash ~/.claude/scripts/session-state.sh write \
  --slug "<slug>" \
  --name "<human name>" \
  --objective "<one sentence>" \
  --where "<1-2 lines>" \
  --next "<exact next action>" \
  --blocker "<or none>" \
  --session-id "<claude session uuid>" \
  --artifacts "<ref1>; <ref2>; ..." \
  --kind park
```

The helper preserves `claude_session` and `artifacts` across later writes that omit them — park's id survives a subsequent bare `/save`.

### A4. STATUS.md (only if it already exists — one-line touch)

```bash
# if STATUS.md present near root: set Updated: today + next action. No essay.
```

Skip if none. Do not create. Docs/wiki/OB updates belong to `/save` (pointer) and `/wrap-up` (new state) — never park.

### A5. Confirm (stop here — park is DONE)

```
Parked · <slug>
  local:  <project>/.session/<slug>/resume.md
  global: ~/.claude/state/resume-state.md  (pointer only)
  next:   <one line>
Resume: /resume <slug>   (or /resume from this cwd)
```

---

## Phase B — LATER (deferred / non-critical)

**Do not run on default `/park`.** Run only if user says `/park --full` or `/park --with-ob`, or after Phase A when they ask.

| item | when |
|---|---|
| OB `capture_thought` park-checkpoint | `--with-ob` / `--full` |
| `memory-distill.py --apply` | `--full` only |
| Dead-code / TODO scan | never on park (use investigate) |
| Codex uncommitted review | never on park (use /save or /review) |
| Docs / wiki / OB knowledge update | `/save` (pointer) · `/wrap-up` (new state) |
| Daily note / NotebookLM | `/wrap-up`, not park |

If deferred, one line is enough: `Deferred: OB checkpoint, memory-distill. Say /park --full to flush.`

---

## Rules

1. **Local file is canonical.** Global is a pointer. `/resume` reads local first.
2. **Named sessions** when ≥2 under `.session/` or when user names one.
3. **≤20 lines** in `resume.md`. Key-context inventories and multi-section dumps are banned.
4. **No MEMORY.md session pointers** (lean-index rule).
6. **Park never publishes knowledge.** Docs/wiki/OB updates are `/save` (pointer) and `/wrap-up` (new state). A park that edits the wiki or writes OB has jumped rungs.
5. Goal-contract: if `GOAL-CONTRACT.md` exists, one line in **Where** (`PRIMARY GOAL: MET|UNMET`) — no full gate ceremony unless `--full`.

## Anti-patterns (killed)

- Global `resume-state.md` with SECTION 0/1/2 for different repos
- 4-layer "belt and suspenders" every park
- Parallel sub-agents for park
- Re-reading the whole session to write a novel
