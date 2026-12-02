# Fable 5 model-specific requirements

## Fable 5 — model-specific requirements (`claude-fable-5`)

> Reference section — check forbidden params yourself when targeting `claude-fable-5` (auto-blocking hook retired 2026-07-31).

### Forbidden params → HTTP 400 (removed in Fable 5)

| Param | Replacement |
|---|---|
| `temperature=` / `top_p=` / `top_k=` | None — Fable 5 samples optimally; remove entirely |
| `thinking={"type": "disabled"}` | Remove entirely — adaptive thinking is always-on |
| `budget_tokens=` | Use `effort=` instead |

### `effort` parameter (primary cost/depth handle)

| Value | Use case | Cost vs `high` |
|---|---|---|
| `low` | Summarise, reformat, extract fixed fields | ~0.3× |
| `medium` | Draft, classify, analyse | ~0.6× |
| `high` | Default; complex reasoning, code gen | 1× |
| `xhigh` | Novel hard problems, capability-sensitive | ~2-3× |

`low` on Fable 5 often outperforms `xhigh` on Opus 4.8. Start `high`; step down if quality holds.

### `max_tokens` floor

Set `max_tokens ≥ 64000`. This param now caps thinking blocks AND final response — low values silently truncate complex outputs.

### Refusal — new failure mode

```python
response = client.messages.create(model="claude-fable-5", ...)
if response.stop_reason == "refusal":
    handle_refusal(response)   # ← new branch; must exist
elif response.stop_reason == "end_turn":
    handle_success(response)
```

Production refusal rate: design for ~8% (not official <5%). Triggers: "show your reasoning", `CRITICAL:`, step-enumeration recipes.

### Prompt anti-patterns (quality + refusal triggers)

| Pattern | Effect | Replace with |
|---|---|---|
| "Step 1: X, Step 2: Y" recipes | Constrains reasoning path, degrades output | Goal + constraints + definition-of-done |
| `CRITICAL:` / `YOU MUST` / `IMPORTANT:` | Over-triggering, refusals | Plain imperative: "Do not X" |
| "Show your reasoning" / "think step by step" | `stop_reason: "refusal"` (reasoning_extraction) | Remove; thinking is adaptive |
| Remaining-token countdowns in prompt | Premature wrap-up + silently breaks cache | Remove entirely |

