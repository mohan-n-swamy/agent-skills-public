# LLM cost-hygiene — Items 8–13 (API key / work only)

## Items 8–13 — work API key context only

> These require an Anthropic SDK + API key. Only apply when building **work projects** (NorthstarOps) where the ORG API key is the auth path. Do NOT apply to personal automation in the KnowledgeGarden vault — that path is subscription-only.

### 11. Extended thinking OFF by default; budget explicit + justified when ON

Thinking tokens bill as **output tokens** (the most expensive kind) and add latency. Default = no `thinking` param.

**Decision gate before enabling:**
- Eval evidence required: task measurably fails without thinking (multi-step reasoning, math, complex tool orchestration). "Might help" ≠ evidence.
- Bounded classification / extraction / summarisation → NEVER pair with thinking. Haiku + better prompt beats Sonnet+thinking on cost for those.
- Tier-shift check first: would the next model tier WITHOUT thinking solve it cheaper than current tier WITH thinking? Compare both.

**When enabled:**
```python
client.messages.create(
    model="claude-sonnet-4-6",
    max_tokens=8192,
    # Thinking ON: eval 2026-06-12 showed 18% accuracy lift on multi-step
    # package-combination reasoning; budget capped — see telemetry item 6.
    thinking={"type": "enabled", "budget_tokens": 2048},
    ...
)
```
- `budget_tokens` explicit, start small (1024–4096), never default-max.
- One-line comment in code: what eval justified it + date.
- Note: thinking forces `temperature=1` and disallows forced tool_choice — check compat before adding.

**V-gate:** log `usage.output_tokens` before/after enabling. Thinking must show measurable accuracy lift on the eval set, else remove it.

### 12. Tool schema maximization — enums over prompt rules

For ANY structured output: define a tool with `input_schema` constraining the shape EXACTLY. `enum` for closed value sets, `minimum`/`maximum` on integers, `maxLength` on strings, `required` to force fields.

- API rejects out-of-schema responses at parse time → no retries from drift; LLM emits less hedging → fewer output tokens; downstream code needs no defensive parsing.
- **Pattern:** a prompt rule like *"voc_subcategory MUST be verbatim from this allowlist"* belongs in `tool.input_schema.properties.voc_subcategory.enum`, not the prompt body. Schema enforcement > honor system.
- **Caveat:** cross-field constraints (subcategory must match picked category) — JSON Schema `oneOf`/`if-then-else` support is partial; keep a flat enum + post-processing validator (defense in depth).

### 13. Multi-item batching — amortize the system prompt

For backfills + bulk classification: pass MULTIPLE input items per call, get an array back. N/10 calls of `system + 10 items → 10 outputs` pays the system prompt once per batch, not once per item — ~10× cheaper on input. Stacks with items 8 + 9.

- Tool schema: `classify_batch(items: array)` returning `array<Classification>`; require `input_id` on each output (order-preserving).
- Cross-contamination mitigations: numbered `<item id=N>` structural tags; batch 5-10 for nuanced classification, 20-50 for simple themes.
- **Batch API cache is SEPARATE** from standard-endpoint cache — don't mix the two on one workload expecting cache sharing.

**EXCEPTION — descriptive output (free-form narrative):** case summaries, decision docs, drafts with tone, long-form synthesis → ONE item per call, skip item 13 (and item 9 if realtime). Cross-contamination blends voices; a bad summary is unrecoverable, a misclassified field is. STILL keep: prompt caching (item 8) on the instruction block + a tool-schema WRAPPER (item 12: `summary_text, confidence, citations`). Whitelist in code: `# DESCRIPTIVE — caching only, no batching`.

**Heuristic:** choosing among finite values → batch hard. Writing prose for a human → don't batch, pay for quality.

### 8. Prompt caching applied to the static prefix

Anthropic's prompt cache: 90% off cached input tokens. 5-minute TTL; refreshed on every read.

**Cache:** system prompt, tool definitions, few-shot examples, long static reference docs.
**Don't cache:** the variable user input.

```python
# SDK pattern
client.messages.create(
    model="claude-sonnet-4-6",
    system=[{
        "type": "text",
        "text": LONG_STATIC_SYSTEM_PROMPT,
        "cache_control": {"type": "ephemeral"},  # ← cache marker
    }],
    messages=[{"role": "user", "content": variable_input}],
)
```

**Eligibility:** ≥1024 tokens (Sonnet/Opus), ≥2048 (Haiku). Fable 5: test at 512 — may qualify at lower threshold.

**TTL options:** 5-min (default, resets on every hit) or 1-hour (high-reuse shared system prompts). Break-even: 5-min TTL, prefix read just twice already beats uncached.

**Target ratio:** cache read/write ≥5×. Below 5× = prompt structure invalidating cache.

**Silent cache killers — architecture discipline (critical for Fable 5 with 1M context at $10/MTok):**

| Anti-pattern | Why breaks | Fix |
|---|---|---|
| `datetime.now()` / UUID in prompt before `cache_control` | New value every call → new prefix hash | Move dynamic content AFTER the `cache_control` marker |
| Remaining-token countdowns ("X tokens left") | Changes every call | Remove entirely |
| Unsorted JSON / dict in prefix | Key order varies → different bytes | `json.dumps(d, sort_keys=True)` |
| f-string with session ID in system prompt | Unique per session | Extract to per-user section after cache marker |
| `random.choice()` in prefix construction | Non-deterministic | Fix seed or move after cache marker |
| Summarize / compact conversation history into the cached stem | Rewrites bytes already paid for; next turn is a cache miss billed at full input | Cap each tool output to a stable size; keep history; put new tokens last (A8) |
| 5-minute cache TTL on jobs with human pauses >5 min | Prefix expires; next turn re-writes at 1.25× | 1-hour TTL when gaps exceed five minutes (A5) |

**Rule:** stable content (system prompt, knowledge base, few-shots) **must sit at the top** before any dynamic content. Opposite of how many 4.x harnesses were structured.

### 9. Batch API for non-realtime workloads

50% off input AND output. 24h SLA (usually faster). Stacks with caching for ~85-95% net reduction.

**Use for:** backfill jobs, overnight enrichment, bulk classification.
**Don't use for:** live user-facing flows.

### 10. Cache hit rate verified, not assumed

After deploying a cacheable script, verify `cache_read_tokens` is non-zero on subsequent calls:

```python
print(resp.usage.cache_read_input_tokens)  # must be > 0 after warm-up
```

If always zero, the prefix isn't byte-identical across calls (whitespace matters) — debug.

---
