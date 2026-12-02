---
name: llm-cost-hygiene
description: |
  Use BEFORE writing/editing code that calls an LLM. Cost-quality discipline — cache, batch, thinking budget, tool-schema enums, tier. SKIP: account-level budget/limits (subscription-hygiene); usage trends (usage). Triggers: "add an LLM call", "wire up Claude", "call the API", "classify with Haiku/Sonnet", "backfill with LLM", code w/ `anthropic`/`messages.create`/`claude -p`. 
pillar: efficiency
---

# LLM Cost-Hygiene Checklist

> **Why:** LLM cost compounds silently. Structural levers first (cache, batch, schema); model-tier downgrade last.  
> **Pricing:** NEVER hardcode prices — consult built-in `claude-api` skill for current numbers.  
> **Progressive load:** API-key items → [`llm-cost-api-key-items-8-13.md`](llm-cost-api-key-items-8-13.md) · Fable 5.2 → [`llm-cost-flagship-tier.md`](llm-cost-flagship-tier.md) · examples → [`llm-cost-examples-and-troubleshooting.md`](llm-cost-examples-and-troubleshooting.md).  
> *2026-08-02 steal-ladder: tiered loader (LifeOS progressive-disclosure pattern).*  
> *2026-08-25 steal-ladder: cap the tail, never rewrite a cached prefix (Bouchard 2026-08-18). Item 2 no longer means "summarize history."*  
> *2026-09-04 steal-ladder: telemetry is at the trace, not the invoice (Harrison Chase, https://x.com/hwchase17/status/2094459616033902909). Item 6 is tagged spend, not a token count.*

## Context-aware decision matrix (every call-site)

| Question | If YES | If NO |
|---|---|---|
| 1. Same system prompt / tools fire ≥2× within 5 min? | Cache prefix (item 8) | One-shot |
| 2. User waiting? | Stream (item 3) | Batch API (item 9) |
| 3. Closed-set / structured output? | Tool schema enums (12) + multi-item (13) | One item per call |
| 4. Measurably fails without multi-step reasoning? | Thinking ON + budget (11) | Thinking OFF |
| 5. Haiku fine if paying per-token from pocket? | Haiku | Sonnet after levers 1–4 |

**Contexts:** Personal automation (subscription `claude -p`) → items **1–7**. Work ORG API key → items **1–13**.

## When to invoke

About to write/edit code that imports LLM SDKs, calls `messages.create` / `claude -p`, or uses LangChain/LiteLLM. Editing existing LLM code → re-run checklist.

## Items 1–7 — ALWAYS (subscription + API key)

1. **Leverage → model:** high (decisions) → Sonnet; medium (extract/classify) → Haiku; low → no LLM, use code.  
2. **Cap the tail, never rewrite the prefix.** Shrink tool outputs and the volatile last message. Do not summarize conversation history that sits in a cached prefix. That invalidates the cache and can raise the bill. Log before/after on the *new* tokens only. (A8)  
3. **Stream + early-terminate** when partial output suffices.  
4. **Request-layer dedup** (hash prompt+model+params).  
5. **Tool-use only when deterministic logic can't.**  
6. **Telemetry at the trace, not the invoice.** Log estimated tokens every call, tagged with the workflow, tool, prompt path, and retry index that caused them. "How much did we spend?" is an invoice. "Which path drove that spend?" is the log. An untagged token count cannot be acted on.  
7. **Auth path comment** in code (`# Auth: subscription…` or `# Auth: API key…`).

## Items 8–13 + Fable 5.2

If **API key path:** **read** [`llm-cost-api-key-items-8-13.md`](llm-cost-api-key-items-8-13.md) (cache, batch, thinking, schema, multi-item).  
If **`claude-fable-5`:** **read** [`llm-cost-flagship-tier.md`](llm-cost-flagship-tier.md) (forbidden params, effort, refusal).

## Self-check (before ship)

**Always:** tier · cap-tail-not-prefix · stream · dedup · need-LLM · trace-tagged telemetry (workflow · tool · prompt · retry) · auth comment.  
**API key:** cache_control · static-before-dynamic · no cache killers · batch if non-realtime · cache hit verified · thinking budget · enums · multi-item or `# DESCRIPTIVE`.  
**Fable 5.2:** no temp/top_p · effort set · max_tokens ≥64000 · refusal branch · no step-recipes.  
Any "no" without a one-line code reason → **fix before shipping**.

## How to invoke

`/llm-cost-hygiene` or run checklist before any LLM-call edit. Examples/troubleshooting: [`llm-cost-examples-and-troubleshooting.md`](llm-cost-examples-and-troubleshooting.md).

## Related

- Built-in `claude-api` (pricing/models) · `subscription-hygiene` · `usage`  
- `ops/lint-llm-cost-engineering.sh` · `feedback_use_sonnet_for_high_leverage.md`
