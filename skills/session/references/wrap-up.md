---
name: wrap-up
description: Close a finished job when the user says "/wrap-up", "wrap up", "we're done here", or "close this out". Top rung of the session ladder (park=stamp · save=pointer · wrap-up=new state) — gathers state evidence (git + VPS probe of deployed HEAD), stamps the session with session-id + artifacts, then rebases docs (CLAUDE.md/STATUS.md), the wiki project page, and OB to reflect the CURRENT state, folding accumulated save-pointers into prose.
metadata:
  short-description: Job done — state rebase of docs · wiki · OB (top rung)
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /wrap-up - bridge

Canonical workflow: `~/.claude/commands/wrap-up.md`
Helper: `bash ~/.claude/scripts/session-state.sh`

## Workflow

1. **State evidence** — git (branch/log/status) AND VPS probe in parallel: `ssh knowledge_garden` deployed HEAD + container status, or the project's `ops/verify.sh`. VPS unreachable → deploy state is `unverified`, never "live".
2. **Session stamp** — `session-state.sh write --kind wrap` with `--session-id` (Claude session UUID) and `--artifacts` (all refs a resumer needs).
3. **State rebase (the point of wrap-up)** — each surface rewritten to current truth, scaled to the delta:
   - **Repo docs** — CLAUDE.md phase rows → done, stale sections corrected; STATUS.md current.
   - **Wiki** — `~/engineering hub/wiki/projects/<project>.md` (Linux: `~/work/engineering-hub/wiki/projects/<project>.md`) sections refreshed; save-pointer bullets folded into prose; index.md + log.md touched.
   - **OB** — one `capture_thought` wrap chunk with verified deploy state.
4. Confirm with deploy line: `deployed@<hash> | local ahead by N | unverified`.

## Optional (`--full` / `--daily`)

Daily note ≤15 lines · memory-distill · NotebookLM — flag only.

## Do not

- Claim "deployed/live" without the VPS probe from THIS session
- Leave save-pointers unfolded on the wiki page
- Skip the rebase — a wrap-up that only stamps is a park, not a wrap


---
<!-- Detailed command workflow -->
---
description: "Job done: rebase docs, wiki and OB to the verified new state (git and VPS) and close the session. Use when a job is finished, not at a milestone."
pillar: effectiveness
---

# /wrap-up — job done: rebase docs · wiki · OB to the new state

Rung 3 (top) of the session ladder (`/park` = stamp only · `/save` = milestone pointer · `/wrap-up` = new state — canonical table in `/park`). Wrap-up means **the job is done**: every knowledge surface is updated to describe the CURRENT state, not the journey. Pointers accumulate on saves; wrap-up reconciles them into truth.

Helper: `~/.claude/scripts/session-state.sh`

## Phase A — session close + state evidence

1. Derive slug from **main job** (kebab ≤40). Ask once if multi-session folder + ambiguous.
2. **State evidence — git AND VPS** (parallel; the rebase in Phase B must describe verified state, not assumed state):
   ```bash
   git branch --show-current && git log --oneline -3 && git status --short
   # VPS probe (project deploys to knowledge_garden.dev):
   ssh knowledge_garden 'cd <project-dir> && git log --oneline -1; docker compose ps --format "table {{.Name}}\t{{.Status}}"' 2>/dev/null
   # or the project's own smoke: bash ops/verify.sh where it exists
   ```
   - Compare deployed HEAD vs local HEAD → the state line is `deployed@<hash>` or `local ahead by N — NOT deployed`.
   - VPS unreachable → say so; Phase B writes `deploy state: unverified`, never "live".
3. Write local + thin global:
   ```bash
   bash ~/.claude/scripts/session-state.sh write \
     --slug "<slug>" --name "<name>" \
     --objective "<1 sentence>" --where "<done + branch@HEAD>" \
     --next "<exact next>" --blocker "<or none>" \
     --session-id "<scratchpad-path UUID, or omit; the helper prefers $CLAUDE_CODE_SESSION_ID; never newest transcript>" \
     --artifacts "<spec dirs; design files; PR urls; ...>" \
     --kind wrap
   ```

## Phase B — state rebase (DEFAULT on wrap-up, this is the point)

Bring each surface to the new state. Rewrite what the finished work made stale — this is the one rung where restructuring is allowed:

1. **Repo docs** — project `CLAUDE.md`: phase table rows → shipped/done, stale sections corrected, new commands/files/gotchas added. `STATUS.md`: current goal, HEAD, verified evidence, next action. Commit the doc changes (repo style) if the tree was otherwise clean; else bundle per repo convention.
2. **Wiki** — `$engineering_hub/wiki/projects/<project>.md` (run `source ~/.claude/scripts/platform.sh` first: it sets `engineering_hub`, `~/engineering hub` on macOS, `~/work/engineering-hub` on Linux; unset, the path is `/wiki/…`): refresh the affected sections (Status, Architecture, Gotchas, Last updated) so the page describes the project as it now is. Fold any accumulated save-pointer bullets into the prose. Update `wiki/index.md` line if the one-liner changed; append `wiki/log.md`. No page and the project deserves one → create per canonical project-page schema.
3. **OB** — `mcp__openbrain__capture_thought`: `wrap <slug> · done: <what is now true, 1-3 lines> · state: <branch@HEAD · deployed@<hash>|not deployed|unverified> · next: <1 line>`. Deploy state comes from the Phase A VPS probe, never assumed. This is the durable "new state" chunk; OB down → say so, list what didn't land.

Scale to the delta: a one-day job = a few line edits per surface; a multi-week module = real section rewrites. Never claim a surface updated without the edit landing this session.

## Phase C — optional (`--full` / `--daily`)

Daily note ≤15 lines · memory-distill · NotebookLM — only on flag. **No 4-subagent fleet** unless user asks for the old chained path.

## Confirm

```
Wrapped · <slug>
  local:  .session/<slug>/resume.md
  deploy: deployed@<hash> | local ahead by N | unverified (VPS unreachable)
  state:  docs <✓|no delta> · wiki <✓|created|no delta> · ob <✓|down>
  next:   <one line>
```

## Rules

- Local `.session/<slug>/` is SoR; global pointer is thin only
- Named sessions when two sessions share a folder
- No MEMORY.md session-resume pointers
- Wrap-up is the ONLY rung that rewrites knowledge surfaces; park stamps, save points
