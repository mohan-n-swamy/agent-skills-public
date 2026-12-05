---
name: usage
description: "Token spend & provider cost trends (/usage), Claude/router subscription pacing audit (subscription-hygiene), and code-level LLM call cost discipline — prompt caching, Batch API, thinking budgets, tool-schema enums, tier routing (llm-cost-hygiene). Use BEFORE writing/editing LLM-calling code or when auditing token spend/quotas."
pillar: efficiency
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# usage — token spend + cost observability

Surface week/month token usage, top sessions, week-over-week trends, and dollar estimates from `~/.claude/usage.db`.

## Sub-Capabilities (Route by Ask)

| Need | Read |
|---|---|
| Weekly/monthly token & dollar spend report (`/usage`) | Continue below (`report.py` + `usage.db` + `wk:%`) |
| Account quota pacing, Projects setup, scheduled job model audit (`/subscription-hygiene`) | Read `references/subscription-hygiene.md` |
| Writing or reviewing code that calls an LLM API (`anthropic`, `openai`, `genai`, `deepseek`, `claude -p`) | **MANDATORY BEFORE EDITING:** Read `references/llm-cost-hygiene.md` (+ `references/llm-cost-api-key-items-8-13.md`) |

## Data sources (verified 2026-05-03)

- `~/.local/state/brain-router-delegations.jsonl` — router audit log, one line per `delegate()` call (`backend`, `role`, `tokens_in`, `tokens_out`, `cost_usd`; null when the provider reports none). **Source for spend per provider**; read it with `python3 -B ~/.claude/skills/usage/report.py [--days N]`. It is the only source on worker_node.
- `~/.claude/usage.db` — sqlite, Claude turns. **Nothing fills it on worker_node** (the file is 0 bytes, no tables; checked 2026-11-08). Fed on the Macs only if their tracker runs. Tables:
  - `sessions(session_id, project_name, first_timestamp, last_timestamp, git_branch, total_input_tokens, total_output_tokens, total_cache_read, total_cache_creation, model, turn_count)`
  - `turns(id, session_id, timestamp, model, input_tokens, output_tokens, cache_read_tokens, cache_creation_tokens, tool_name, cwd, message_id)` — indexed on `timestamp` and `session_id`
- Harness `.rate_limits.seven_day.used_percentage` — the seven-day subscription percentage shown by the statusbar as `wk:%`; source for the 75% warning. `weekly_tokens.log` is not the subscription meter.
- `~/.claude/monthly_tokens.log` — **DELETED 2026-05-03** (was stale since 2026-03-26, no live writer). usage.db is authoritative for monthly figures.
- `~/claude-usage/` — does not exist. No external CLI to delegate to.
- `~/.claude/statusline-command.sh` — renders the harness seven-day percentage as `wk:%` (reference only).

## Behavior

When invoked, first run `python3 -B ~/.claude/skills/usage/report.py` (add `--month` for calendar month to date): it prints spend per provider from the router log and the usage.db turns, and works with GNU and BSD `date` absent. Then run these queries and format output. Today = `$(date +%F)`. Week start = today minus 6 days (rolling 7d). Month start = first of current month.

### 1. Current week tokens + reset

```bash
WEEK_START=$(python3 -c 'import datetime as d;print(d.date.today()-d.timedelta(days=6))')  # not date -v: BSD only
sqlite3 ~/.claude/usage.db "
  SELECT model,
         SUM(input_tokens) AS in_t,
         SUM(output_tokens) AS out_t,
         SUM(cache_read_tokens) AS cr_t,
         SUM(cache_creation_tokens) AS cc_t
  FROM turns WHERE timestamp >= '${WEEK_START}'
  GROUP BY model;"
```

Reset: Anthropic weekly reset is Monday 00:00 UTC. Compute days-until-Monday in local time and display (`tmrw` if 1, else `Nd`). Statusline already does this in lines 150-157 — mirror that logic.

### 2. Current month tokens

Same query, replace `WEEK_START` with `MONTH_START=$(date +%Y-%m-01)`.

### 3. Top 5 sessions by cost (past week)

```bash
sqlite3 ~/.claude/usage.db "
  SELECT project_name, model, turn_count,
         total_input_tokens + total_output_tokens AS billable,
         total_cache_read, total_cache_creation,
         substr(last_timestamp,1,10) AS last
  FROM sessions
  WHERE last_timestamp >= '${WEEK_START}'
  ORDER BY (total_input_tokens*15 + total_output_tokens*75
          + total_cache_creation*18.75 + total_cache_read*1.5) DESC
  LIMIT 5;"
```

Project name and model come straight from columns; format as a small table.

### 4. Trends

- **This week vs last week**: total billable tokens `WEEK_START` to today, vs same window 7 days prior. Report % change.
- **This month vs last month**: month-to-date this month vs same day-of-month last month (or full last month if past today's day). Report % change.

### 5. Cost estimate (rough — pricing may be stale)

Per-million-token rates (USD, May 2026 estimates — flag as estimates):

- Opus 5.5: input $15, output $75, cache_creation $18.75 (1.25x input), cache_read $1.50 (0.10x input)
- Sonnet 5.5: input $3, output $15, cache_creation $3.75, cache_read $0.30
- Haiku 5.5: input $0.80, output $4, cache_creation $1.00, cache_read $0.08

Compute per model per period: `cost = (in_t*in_rate + out_t*out_rate + cc_t*cc_rate + cr_t*cr_rate) / 1e6`.

### 6. Recommendation

- Use the harness seven-day percentage, `.rate_limits.seven_day.used_percentage`, shown in the statusbar as `wk:%`. Do not derive it from usage.db token totals or an estimated token cap.
- If the harness percentage is unavailable, say so; do not invent a percentage or infer headroom.
- If the percentage is >= 75: warn explicitly. Suggest Sonnet for interactive search, simple edits and status checks; Haiku for background log parsing and counts only.
- If the percentage is < 50: note headroom, no action needed.

## Output format

Structured, scannable. Caveman-style headers, but keep numbers/tables readable.

```
WEEK (2026-04-27 to 2026-05-03, rst:Mon)
  opus     in 71M  out 5M   cache 833M  cost ~$2,180
  sonnet   in 0.3M out 0.3M cache 2M    cost ~$2.6
  TOTAL billable 76M  ~$2,183  ( harness wk:93% — APPROACHING CAP )

MONTH (May to-date)
  ...

TOP 5 SESSIONS (past 7d)
  1. engineering hub | opus | 616 turns | 624M billable | $1,400 | last 2026-05-02
  ...

TRENDS
  Week vs prev: +12% billable, -8% cache hits
  Month vs prev: -22% (May tracking lower than April)

REC
  93% of weekly cap. Switch to Sonnet for: doc reading, status checks, simple edits.
  Reserve Opus for: design, multi-file refactor, debugging.
```

## Invariants

- All claims cite a specific query result or the observed harness seven-day percentage. No hand-waved totals.
- Pricing labeled `~estimate` — note the date when checked.
- The weekly warning uses the observed harness seven-day percentage, not an estimated token cap.
- If usage.db query returns 0 rows, report explicitly ("0 turns logged this week — usage tracker may be down") rather than show empty zeros as success.
