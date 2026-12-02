# Product Requirements Document — Agent Skills & Engineering Doctrines Library

A cross-provider library of 31 production `SKILL.md` workflows and 9 engineering/product doctrines for Claude Code, OpenAI Codex, Cursor, Grok, and Antigravity — covering product-walk discovery, zero-decision manufacturing specs, 5-step process cutting, multi-advisor councils, plain-English writing canons, and zero-leak open-source publishing.

## 1. Problem

Out-of-the-box AI coding assistants jump straight from a vague prompt to code, inventing schemas, hand-rolling inconsistent UI, repeating failed patches, and claiming 'done' without running verification commands. Stuffing all rules into one giant `CLAUDE.md` bloats every turn. Progressive-disclosure `SKILL.md` modules solve both problems by loading deep operational procedures and deterministic gate scripts only when triggered.

## 2. Users and Jobs-to-be-Done

| Persona | Job-to-be-Done |
|---|---|
| AI-Native Operator / Product Leader | Walk a PRD backward and forward (`/product-walk`), stress-test decisions (`/council`, `/stress-test`), and cut bloated processes (`/five-step`). |
| Staff / Principal Engineer | Enforce pre-work rigor (`/rigor`), zero-decision component packs (`/manuf-product-design`, `/manufacture`), YAGNI minimalism (`/ponytail`), and served-commit verification (`/ship-verify`). |
| Open-Source Maintainer | Turn internal tools into clean, generalized public repositories (`/oss-publish`) and keep documentation rebased to code truth (`/rebase-to-latest`). |

## 3. Core Capabilities

- 31 modular `SKILL.md` directories compatible with `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, and `~/.cursor/skills`.
- Complete Manufacturing Pipeline (`product-walk` -> `manuf-product-design` -> `manuf-design-qa` -> `manufacture` -> `manuf-qa` -> `ship-verify`).
- 9 Golden Rules Doctrines (`doctrines/`) covering Product, Engineering (`xxyy` integer states, append-only history), UI/UX, Testing, Deploy, Handover, AI Caching/Routing, Integrations, and Evidence.
- Bundled `/oss-publish` skill with portable `leak-gate.py`, `repo-contract-gate.py`, and headless Chromium `render-board.py`.
- `bin/skill-lint.py` validator measuring startup-index vs full-body token compression across the skill catalog.
- `scripts/anti-slop-lint.sh` deterministic prose and UI linter enforcing Strunk & White and Communication Doctrine canons.

## 4. Configurable Inputs

Adopters configure the system for their own organization without editing core application logic:

| Variable | Default / Example | Purpose |
|---|---|---|
| `SKILLS_TARGET_DIR` | `~/.agents/skills` | Destination folder for `./install.sh` |
| `ORG_NAME` | `NorthstarOps` | Default organization label used by scaffold templates |
| `DEFAULT_MODEL_ROUTER` | `mcp-brain-router` | Optional MCP delegation router binary or server name |
| `STARTUP_TOKEN_BUDGET_MAX` | `4500` | Ceiling checked by bin/skill-lint.py for startup YAML descriptions |

## 5. Phasing and Stability Exit Criteria

1. **Phase 1 (Local Synthetic Run):** Clone the repository, copy `.env.example` to `.env`, and run the quickstart commands against synthetic seed data. Exit criterion: smoke checks pass with zero external credentials.
2. **Phase 2 (Read-Only Shadow Wiring):** Connect read-only credentials or webhook listeners in shadow/dry-run mode. Exit criterion: 100 consecutive events or queries reconcile cleanly against source records.
3. **Phase 3 (Production Cutover):** Enable live writes, alerts, or routing behind bounded retry and idempotency guards.

## 6. Non-Goals

- Shipping organization-specific business rules hardcoded in application source.
- Storing credentials, personal customer records, or tenant URLs inside version control.
- Replacing deterministic validation or arithmetic with unconstrained model prompts.
