---
name: subscription-hygiene
pillar: efficiency
description: "Audit and optimise Claude subscription usage. Triggers on \"why am I hitting limits\", \"subscription hygiene\", \"how much budget left\", \"am I using the right model\", \"optimize my Claude usage\", \"Projects setup\", \"/subscription-hygiene\". Surfaces budget status, model selection, Projects gaps, launchd job costs. SKIP WHEN: optimizing cost inside LLM-calling code (use llm-cost-hygiene) · just viewing token/spend trends (use usage). This skill is account-level audit + decisions."
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /subscription-hygiene

Converts subscription knowledge into action. Not a reference — a checklist that produces decisions.

## When to use

- Statusline shows `wk:X` approaching limit (rough guide: >50% with >3 days until reset)
- Planning a heavy session (overnight build, bulk research, long meeting processing)
- Monthly usage audit (1st of month, with `/monthly-review`)
- "Why am I hitting limits?" debugging

## What this skill does

Runs 5 checks. Each check = one decision or action.

---

## Check 1 — Budget snapshot

**Plan: Max 20x** (~$200/mo, 20× Pro usage, renews Jun 19). Source: billing page 2026-06-12.

**Important:** `wk:Xm` in statusline = Claude Code internal token counter, NOT subscription credit %. Source of truth = claude.ai → Settings → Usage. Use credit % if Mohan has stated it recently; otherwise skip the budget rule.

There are TWO separate weekly buckets:
- **Opus/Fable 5.2** — separate, more constrained limit
- **All other models** (Sonnet, Haiku) — higher limit

Check which bucket is at 77% before deciding action — if it's the Fable 5.2 bucket only, switching to Sonnet immediately unlocks the other bucket.

**Decision rule (calibrated for Max 20x):**

| Credit % | Days to reset | Recommendation |
|---|---|---|
| <70% | Any | A2 default (not Fable). Fable only if the task is Fable-shaped |
| 70-85% | ≥4 days | Light conservation — Sonnet for bulk/routine tasks |
| 70-85% | <4 days | Sonnet default; Fable 5.2 for hard reasoning only |
| >85% | ≥4 days | Sonnet only; defer overnight builds |
| >85% | <4 days | Conserve — Sonnet floor for interactive sessions; Haiku for background and volume work only; defer overnight builds until reset |

Max 20x note: 77% used + 3 days left = light conservation zone only. Not urgent. The `claude-or-deepseek` wrapper already handles hard limits via DeepSeek fallback.

State the recommendation explicitly: *"Budget: X% used (Max 20x), N days to reset → [model guidance]."*

---

## Check 2 — Model selection audit

**The single biggest lever.** Fable 5.2 drains budget 3-5× faster than Sonnet. **A2:** Fable is not the interactive default even when the bucket is healthy. Volume work stays on Sonnet / Grok 4.6 / GLM / Terra; escalate only when the cheaper tier failed or the job is long-horizon gnarly multi-file.

For each task type Mohan has queued today, recommend:

| Task | Recommended model | Why |
|---|---|---|
| Research, web fetch, reading | `claude-sonnet-5-5` | Reading doesn't need frontier reasoning |
| Writing drafts, emails | `claude-sonnet-5-5` | Quality sufficient; Fable 5.2 adds marginal value |
| Code review, analysis | `claude-sonnet-5-5` | Strong at analysis; Fable 5.2 for architecture only |
| Hard design / strategy | `claude-fable-5` | Worth the cost |
| Routine distill / summarise (launchd) | `claude-haiku-4-5-20251001` | Automation jobs — Haiku sufficient, costs 1/10 |
| Complex multi-step agentic | `claude-fable-5` | Needs the capability |

Switch model in Claude Code: `/model claude-sonnet-5-5`

---

## Check 3 — Projects audit

**Projects content is FREE — cached, doesn't count against limits.**

For each domain Mohan works in repeatedly, ask: *"Is there a Project for this?"*

Checklist:
- [ ] NorthstarOps work → Project with: role context, org chart, key initiatives, glossary
- [ ] KnowledgeGarden vault work → Project with: vault rules, frontmatter schema, tag taxonomy (this CLAUDE.md)
- [ ] engineering hub → Project with: stack overview, active repos, coding standards
- [ ] Research/reading → Project per domain (leadership, ops, health)

**Rule:** anything you've explained to Claude >2 times in separate conversations → belongs in a Project knowledge base. Stop re-uploading. Stop re-pasting context.

For each missing Project: surface it as an action item.

---

## Check 4 — Conversation hygiene

Long conversations cost more per message when the prefix is *not* cached. Compacting a thread to "save tokens" can raise the bill if it rewrites a cached prefix (A8). Cap tool output; start a new conversation for a new task.

**Signals a conversation should end + fresh start:**
- >20 exchanges on a discrete task
- Topic has shifted significantly from how the conversation started
- The task is done and you're starting something new
- Context is old (decisions made 2h ago that no longer apply)

**Rule:** new task = new conversation. Use Projects for continuity (free), not long threads.

In Claude Code: `/park` to save state, `/clear` to reset context.

---

## Check 5 — Launchd job audit

Claude Code + claude.ai **share the same weekly pool** on Pro/Max. Background automation runs against your interactive budget.

Check which launchd jobs ran overnight:
```bash
# Check recent launchd job runs (last 12h)
log show --predicate 'process == "launchd"' --last 12h 2>/dev/null | grep -i "claude\|distill\|brief\|morning" | tail -20
```

For each Claude-calling job, verify it uses an appropriate model:
- `daily-brief.py` — should use Sonnet (not Fable 5.2)
- `transcript-distill.py` — should use Sonnet or Haiku
- `people-desk-sync.py` — should use Haiku
- `email-distill.py` — should use Haiku or Sonnet

If any automation job uses `claude-fable-5` or defaults to the expensive tier → flag as action item to update ANTHROPIC_MODEL in the plist.

---

## Output format

```markdown
## Subscription hygiene — YYYY-MM-DD

**Budget:** Xm used / weekly cap (~Ym) — N days to reset
**Recommendation:** [model guidance for today]

### Actions
- [ ] Switch to Sonnet for today's [task list] — saves ~Xm
- [ ] Create Project for [domain] — will cache Y documents you re-paste
- [ ] Update [job].plist: ANTHROPIC_MODEL → claude-haiku (currently using Fable 5.2)
- [ ] Start fresh conversation for [task] — current thread is N exchanges old

### No action needed
- Projects: [list domains already covered]
- Model selection: [if already optimal]
```

---

## Examples

**"Why am I hitting limits mid-week?"**
→ Check 1 (budget): `wk:680m, rst:2d` = 68% used with 2 days left → shift to Sonnet now.
→ Check 4 (conversation): found 3 open 40-message threads — start fresh for each.
→ Check 5 (launchd): transcript-distill.py using `claude-fable-5` — update to `claude-sonnet-5-5`, saves ~30% overnight burn.

**"Planning a big overnight build tomorrow"**
→ Check 1: 20% used, 5 days to reset → budget clear; A2 still applies (Fable only if the overnight job is Fable-shaped).
→ Check 3: no Project for the repo → create one with README + CLAUDE.md → all context calls free.
→ Output: "Budget clear. Create Project before the build — will cache context across the overnight loop."

**Monthly audit (1st of month)**
→ All 5 checks. Output: full action list filed into today's daily note as `#task` items.

---

## Common Issues

**"Limits hit but statusline shows wk only 40% used"**
— 5-hour SESSION limit is separate from weekly. You've hit the rolling 5h window, not the weekly cap. Wait for the session window to refresh (check `Current session` bar in Settings > Usage).

**"I created a Project but still being charged heavily"**
— Files in the knowledge base are cached; files you drag into individual conversations are NOT. Only knowledge-base uploads get the free-caching treatment.

**"Haiku output quality is too low for the task"**
— Haiku for automation/distill is correct. For interactive use, Sonnet is the floor. Never drop below Sonnet for interactive sessions.

**"launchd job model env var not taking effect"**
— Plist `EnvironmentVariables` dict requires the key `ANTHROPIC_MODEL`, not `CLAUDE_MODEL`. Verify with: `launchctl getenv ANTHROPIC_MODEL` after reload.

---

## Related

- Doctrine 7 **A2** — session default is cheapest capable; Fable/Sol are escalate-only
- `/morning` — includes a budget nudge when budget is notable
- `/jobs-status` — see which launchd jobs are running and their health
- `$engineering_hub/research/subscription-usage-guide.md` — reference note
- `$engineering_hub/research/token-optimisation-fable-prompting.md` — API-side optimization
- Settings > Usage in claude.ai — live budget bars (5h session + weekly)
