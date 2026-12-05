# LLM cost-hygiene — savings, examples, troubleshooting

## Subscription-only context: realistic savings expectations

Without caching/batching, the achievable input-cost reduction from items 1–7:

| Move | Saving |
|---|---|
| Tier-match (move what's possible to Haiku) | ~80% off the moved calls (Haiku is ~5× cheaper) |
| Cap tool-output / volatile tail (keep cached prefix) | Cuts *new* input; cache reads stay cheap |
| Request dedup | 100% on retries (already-synced meetings skipped) |
| Tool-use replace | 100% on calls that didn't need LLM |

Combined for shadow-sync: realistic ~30-40% reduction vs naive Sonnet-on-everything. Not the 95% Path A would give, but real money — especially when stacked with the weekly subscription budget.

---

## How to invoke

- Manual: `/llm-cost-hygiene` (Claude Code) or run the checklist mentally before any LLM-call code edit
- Auto-fire: `~/.claude/hooks/operating-principles-reminder.sh` already fires on Edit/Write of code files (once per day) — that hook surfaces the 5 Operating Principles; this skill is the deeper LLM-specific layer

## Examples

### Example 1 — personal automation, subscription path (items 1-7)

User asks: *"Add an LLM call to shadow-sync.py that summarises each meeting."*

Apply checklist:
- **Item 1**: meeting summary = high-leverage (decisions / owners may be inferred) → Sonnet
- **Item 2**: cap each tool output / transcript chunk to a stable size; do not summarize the already-cached stem. Target: fewer *new* tokens, same prefix bytes.
- **Item 4**: hash `(meeting_id, content_hash, model)` → skip if already summarised (re-sync idempotent)
- **Item 5**: confirm not regex-replaceable (it isn't — needs judgement)
- **Item 6**: log `{workflow: "shadow-sync", tool: "claude -p", prompt_path: "meeting-summary", retry: 0, tokens: len(prompt)//4}` into a daily state file. Not a bare token count.
- **Item 7**: comment in code `# Auth: Claude Code subscription via 'claude -p'. Items 8-10 N/A.`

Result: fewer new tokens per call vs naive full-dump; cached prefix stays a hit.

### Example 2 — work project, API key (items 1-11)

User asks: *"Build a worker that classifies 8K historical customer complaints into 12 themes."*

Apply checklist:
- **Item 1**: bounded-vocabulary classification → Haiku (NOT Sonnet — 12 classes is well-structured)
- **Item 5**: 12-class is borderline; confirm not a match-table by checking class definitions
- **Item 8**: wrap system prompt + tool definitions in `cache_control: ephemeral` (≥1024 tokens needed)
- **Item 9**: backfill is non-realtime → use `messages.batches.create` (50% off both directions)
- **Item 10**: after first 100 cases processed, assert `resp.usage.cache_read_input_tokens > 0`
- **Item 11**: 12-class bounded classification → thinking OFF (no eval evidence it helps)
- **Item 12**: 12 themes go in `tool.input_schema.properties.theme.enum`, not prompt prose
- **Item 13**: 10 complaints per call via `classify_batch(items)` with `input_id` per output

Result: ~85-95% input-cost reduction vs naive uncached SDK calls (levers stack: cache × multi-item × Batch API).

Result: ~85-95% input-cost reduction vs naive uncached SDK calls.

### Example 3 — auditing existing code

Run `grep -rn "messages.create\|claude -p" src/` then for each match, walk the 7/10 items as a self-review. Flag any item missing a `# Auth:` comment or `cache_control` block.

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `cache_read_input_tokens` always 0 | Static prefix isn't byte-identical across calls (whitespace, dynamic timestamp, summarize-history, etc.) | Print `repr(system_prompt[:200])` from two calls; diff. Cache key is content-hashed. Do not compact the stem. |
| Bill went up after adding "compact history" | Prefix rewritten → cache miss at full input price | Revert compaction; cap tool-output size instead (A8) |
| Cost is 2-3× expected | Tier-match (item 1) — likely using Sonnet where Haiku suffices | Move bounded-classification / extraction calls to Haiku; keep Sonnet for judgement-under-ambiguity only |
| Subscription rate-limited | No dedup (item 4) — re-running over already-processed data | Add hash-based cache + skip-if-seen marker. Pattern in `shadow-sync.py`. |
| Tokens drift up month-over-month | No telemetry (item 6) — silent prompt-size regression | Add a tagged log per call (`workflow`, `tool`, `prompt_path`, `retry`, tokens) + weekly retro that groups by those tags, not the invoice total |
| "Should I use Haiku?" — unsure | Tier-match unclear (item 1) | Apply Mohan's rule: *"Would I trust Haiku to read this if paying per-token from my own pocket?"* |
| Batch API not eligible | Realtime user-facing flow (item 9) | Use streaming endpoint with caching; batch is wrong tool here |
| Output tokens 2-5× expected | Thinking enabled without budget cap, or on a task that doesn't need it (item 11) | Remove `thinking` param or cap `budget_tokens`; re-run eval to confirm no accuracy loss |
