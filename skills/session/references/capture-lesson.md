---
name: capture-lesson
description: Capture a reusable lesson when the user says "/capture-lesson", "remember this", "save this lesson", or after a bug fix, debugging session, incident, or non-obvious failure pattern.
metadata:
  short-description: Capture reusable lesson
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /capture-lesson - Codex bridge

Use the Claude command source as the canonical workflow: `~/.claude/commands/capture-lesson.md`.

Gather or infer: symptom, root cause, fix, reusable pattern, category. Append to `tasks/lessons.md` if the repo has that convention; otherwise ask before creating a project-local lessons file. Capture durable cross-session memory with Open Brain when the lesson is broadly useful.

When checking for recurrence, read existing lessons first and flag repeated categories or root causes.


---
<!-- Detailed command workflow -->
---
description: 'Capture a lesson after a bug fix, debug session or incident: what broke, root cause, prevention. Use when told "remember this" about a technical lesson.'
pillar: rigor
---

Capture an incremental learning after a bug fix, debugging session, or production incident.

## When to Use

- After fixing a bug (especially production bugs)
- After a debugging session that revealed something non-obvious
- After discovering a pattern that caused problems
- After a production incident or near-miss
- When user says "remember this" about a technical lesson

## Step 1: Gather the Lesson

Ask (or infer from conversation context):

1. **What happened?** — The symptom or failure (1 sentence)
2. **Root cause** — Why it happened (the real "why", not the surface fix)
3. **Fix** — What was done (commit hash if available)
4. **Pattern** — The generalizable lesson (applicable beyond this specific case)
5. **Category** — One of: `logic-bug`, `data-issue`, `config`, `deployment`, `prompt`, `architecture`, `performance`, `security`

## Step 2: Save to Project Lessons File

Append to `tasks/lessons.md` (create if it doesn't exist) in **GP-NN format** (stolen 2026-06-10 from raw-to-knowledge-playbook CONTRIBUTING.md — see wiki `raw-to-knowledge-playbook.md`):

```markdown
### GP-NN — [imperative rule, the generalizable lesson]. ([date], [category])
- **Why**: [the incident or measurement — symptom + root cause, 1–3 sentences. Evidence bar: it HAPPENED, not first principles.]
- **Apply**: [concrete steps / checks. Fix commit hash if available.]
```

Rules:
- **NN = max(existing GP numbers in this file) + 1.** Numbering is append-only: never renumber, never repurpose a GP-ID.
- Superseded lesson → mark *Superseded by GP-MM* in place; do not delete or renumber.
- Title is the **imperative rule** (what to do next time), not the symptom.

## Step 3: Save to MCP Memory

Call `mcp__plugin_claude-mem_mcp-search__save_memory` with:
- Title: "Lesson: [short title]"
- Text: the full lesson details
- Project: [current project name]

This makes the lesson searchable across sessions.

## Step 4: Check for Recurring Patterns

Read `tasks/lessons.md` and look for:
- Same category appearing 3+ times → flag as systemic issue
- Same root cause appearing twice → flag as unresolved pattern
- Lessons that contradict each other → flag for review

If patterns found, tell the user:
> "This is the Nth [category] issue. Previous: [list]. Consider a systemic fix."

## Step 5: Confirm

> **Lesson captured.**
> [one-line summary]
> Saved to: tasks/lessons.md + MCP memory
