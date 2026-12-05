---
name: next
description: "Surface the single next physical action when the user says \"/next\", \"what now?\", \"next action\", or asks what to do next. GTD discipline: one concrete action, not a backlog."
metadata:
  short-description: One next physical action
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /next - Codex bridge

Use the Claude command source as the canonical workflow: `~/.claude/commands/next.md`.

## Inputs

Read, in order when present:

1. `<cwd>/.claude/sessions/gtd_state.md`
2. `git status --short`
3. `git log -5 --oneline`
4. `<cwd>/CLAUDE.md`
5. Current task plan, if one exists
6. README/STATUS docs that identify the active project

## Output

Return one concrete physical action, doable in one sitting, with why this action is first, estimated time, blocker if any, and the state referenced. Do not list a backlog.


---
<!-- Detailed command workflow -->
---
description: Surface THE single next physical action for the active project. GTD discipline — one action, not a backlog.
pillar: effectiveness
---

# /next — surface the single next physical action

You are surfacing the next physical action for the current project / OKR / thread Mohan is working on. **GTD discipline**: David Allen's actual definition — ONE concrete, physical, doable-in-one-sitting action. Not a backlog. Not "work on X" (too vague). Not "finish feature Y" (too big).

## Inputs to read (in this order)

1. **`$(pwd)/.claude/sessions/gtd_state.md`** — last session handoff (if exists). Shows git state, modified files, prior next-action field. Pull most recent block.
2. **`git status --short`** — uncommitted changes in cwd
3. **`git log -5 --oneline`** — recent commits
4. **`$(pwd)/CLAUDE.md`** — if exists, shows project context + active OKRs/threads
5. **TaskList** — current in-flight tasks from TaskList tool
6. **If cwd is KnowledgeGarden vault**: read the user's currently-open daily note (`2.journal/1.daily/<today>.md`) for Top 3 + open items
7. **If cwd is a project repo**: read the project's `README.md` or `STATUS.md` for stated state

## Output shape — STRICT

```markdown
## Next Physical Action — <project name>

**Project**: <name as inferred from cwd / CLAUDE.md>
**Active thread**: <OKR or project slug from frontmatter / context>

### The single next physical action
> <Verb-first sentence. Doable in one sitting. Specific enough that you'd know when it's done.>

**Why this one**: <1 line — why this is the FIRST physical step, not just a pending item>
**Estimated time**: <15 min / 30 min / 1 hr / 2 hr — if > 2 hr, break it down further until single physical step>
**Blocker (if any)**: <none / specific dependency named>

### What this is NOT
- Not <looking-similar-pending-item-1> — that's later because <reason>
- Not <looking-similar-pending-item-2> — that's a different thread

### State referenced
- gtd_state.md last handoff: <ISO timestamp>
- Modified files in cwd: <count>
- Open tasks matching this thread: <count>
```

## Rules

1. **ONE action.** If you're tempted to list 2-3, you haven't decomposed enough. Pick one.
2. **Physical.** "Decide whether to do X" is not physical. "Open file Y and write the first paragraph" is physical.
3. **In one sitting.** If estimated > 2 hr, break down further. The action should be completeable today.
4. **Anchored to the current project**, not abstract. Use cwd + CLAUDE.md + git state to disambiguate which project.
5. **Surface, don't second-guess.** If gtd_state.md has a stated next action that still applies, USE IT. Only override if context (git/tasks) shows it's stale.
6. **No backlog dump.** If you find yourself listing pending items, stop — that's a different command.
7. **If cwd has no .claude/ marker AND no obvious project context**: ask which thread before answering.

## When this command runs

- Manually invoked when scattered: "what now?"
- At session start after SessionStart hook injects prior handoff
- Before opening a new chat — anchors the session to ONE thing

## Anti-patterns

- "Several things you could do: ..." → NO. One action.
- "Continue working on X" → NO. What specifically about X?
- "Review the architecture" → NO. Too abstract. Try "Open `arch.md` and read the §3 caveat marked TODO."
