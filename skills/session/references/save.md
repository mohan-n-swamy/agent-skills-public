---
name: save
description: "Milestone save for \"/save\", \"save this\", \"commit and push\", or \"checkpoint this\". Verifies the repo, stages only relevant files, commits, pushes, stamps local .session/<slug>/resume.md, then drops a ONE-LINE milestone pointer into docs (STATUS/CLAUDE.md), the wiki project page, and OB. Rung 2 of the ladder: park=stamp · save=pointer · wrap-up=new state."
metadata:
  short-description: Verify, commit, push, stamp + milestone pointer (docs·wiki·OB)
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /save - bridge

Canonical: `~/.claude/commands/save.md`  
Helper: `bash ~/.claude/scripts/session-state.sh`

## Workflow

1. `git status --short` + `git diff --stat` — clean → `Nothing to save.`
2. Smallest project verify; fail → stop, no commit.
3. Stage by name (never `git add -A`). Exclude secrets, `.session/`.
4. Commit (repo style) + push tracking remote.
5. Local session stamp (light):
   ```bash
   bash ~/.claude/scripts/session-state.sh write \
     --slug "<slug>" --name "<name>" \
     --objective "<this session>" \
     --where "Branch … @ hash · just saved: …" \
     --next "<exact next>" --kind save
   ```
6. STATUS.md only if exists — prefer bundle into the same commit.

Optional: `/save --review` for Codex. Default skip. No OB on /save.


---
<!-- Detailed command workflow -->
---
description: "Milestone checkpoint: verify, commit, push, stamp the session, add a one-line pointer to docs, wiki and OB. Use when a milestone landed as a commit."
pillar: rigor
---

# /save — milestone: verify, commit, push, stamp session, pointer into docs · wiki · OB

Rung 2 of the session ladder (`/park` = stamp only · `/save` = milestone pointer · `/wrap-up` = new state — canonical table in `/park`). A save means **a milestone landed as a commit**: after push, each knowledge surface gets a ONE-LINE pointer referencing it — not a rewrite (rewrites are `/wrap-up`'s job). No essays. No dead-code scans. No Codex unless `/save --review`.

Helper: `~/.claude/scripts/session-state.sh`

## Step 1 — State

```bash
git status --short
git diff --stat
```

- Clean tree → `Nothing to save.` Stop.
- Else continue.

## Step 2 — Smallest verify (project-appropriate)

- TS: `npx tsc --noEmit` (or repo script) — fail → STOP, no commit
- Skip if pure docs/markdown and user knows

Optional: `/save --review` runs Codex uncommitted. Default = skip.

## Step 3 — Stage + commit + push

- Stage **by name**. Never `git add -A` / `git add .`
- Exclude secrets, `.env`, `node_modules/`, `.session/`
- Commit message from actual diff; match repo style (`git log --oneline -5`)
- Push tracking remote only; report fail clearly

## Step 4 — Local session stamp (light)

Reuse **current session slug** if already set this conversation (or `.session/ACTIVE` if you own it). Else derive from main job (kebab ≤40).

```bash
bash ~/.claude/scripts/session-state.sh write \
  --slug "<slug>" \
  --name "<human name>" \
  --objective "<one sentence THIS session>" \
  --where "Branch: <b> @ <hash> · just saved: <1 line>" \
  --next "<exact next action>" \
  --session-id "<scratchpad-path UUID, or omit; the helper prefers $CLAUDE_CODE_SESSION_ID; never newest transcript>" \
  --artifacts "<spec dirs; design files; PR urls; ...>" \
  --kind save
```

Writes:
- `<project>/.session/<slug>/resume.md` (overwrite, light)
- thin global pointer `~/.claude/state/resume-state.md`

## Step 5 — Milestone pointer: docs · wiki · OB (one line each, never a rewrite)

The commit is the milestone; each surface gets a pointer to it. Run in parallel where possible:

1. **Docs** — `STATUS.md` if present: `Updated: today · <milestone, 1 line> (<hash>)` + next action. Project `CLAUDE.md`: touch only a phase/status row if this milestone actually moved one. **Stage by name and bundle into the Step 3 commit** when possible.
2. **Wiki** — `$engineering_hub/wiki/projects/<project>.md` (run `source ~/.claude/scripts/platform.sh` first: it sets `engineering_hub`, `~/engineering hub` on macOS, `~/work/engineering-hub` on Linux; unset, the path is `/wiki/…`): bump "Last updated", add ONE pointer bullet (`<date> — <milestone> (<hash>)`) in the relevant section. No page → report `wiki: no page`, move on. Do not create a page on save.
3. **OB** — one `mcp__openbrain__capture_thought`: `save <slug> · milestone: <1 line> · <hash> · next: <1 line>`. OB down → note it, never block the save.

Pointer discipline: one line per surface. Restructuring sections, rewriting summaries, or reconciling stale content = `/wrap-up`, not save.

## Confirm

```
Saved · <hash> <msg> → <remote>
Session · <slug> · .session/<slug>/resume.md
Pointer · docs <✓|none> · wiki <✓|no page> · ob <✓|down>
```

## Deferred (not /save)

Full state rebase of docs/wiki/OB · memory-distill · daily note · NotebookLM → `/wrap-up`.
