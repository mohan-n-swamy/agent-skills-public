# Agent Skills & Engineering Doctrines Library

A cross-provider library of 31 production `SKILL.md` workflows and 9 engineering/product doctrines for Claude Code, OpenAI Codex, Cursor, Grok, and Antigravity — covering product-walk discovery, zero-decision manufacturing specs, 5-step process cutting, multi-advisor councils, plain-English writing canons, and zero-leak open-source publishing.

![Agent Skills & Engineering Doctrines Library Overview](docs/screens/overview.png)

![Workflow & Execution Surface](docs/screens/workflow.png)

## Why This Exists

Out-of-the-box AI coding assistants jump straight from a vague prompt to code, inventing schemas, hand-rolling inconsistent UI, repeating failed patches, and claiming 'done' without running verification commands. Stuffing all rules into one giant `CLAUDE.md` bloats every turn. Progressive-disclosure `SKILL.md` modules solve both problems by loading deep operational procedures and deterministic gate scripts only when triggered.

## Key Capabilities

- 31 modular `SKILL.md` directories compatible with `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, and `~/.cursor/skills`.
- Complete Manufacturing Pipeline (`product-walk` -> `manuf-product-design` -> `manuf-design-qa` -> `manufacture` -> `manuf-qa` -> `ship-verify`).
- 9 Golden Rules Doctrines (`doctrines/`) covering Product, Engineering (`xxyy` integer states, append-only history), UI/UX, Testing, Deploy, Handover, AI Caching/Routing, Integrations, and Evidence.
- Bundled `/oss-publish` skill with portable `leak-gate.py`, `repo-contract-gate.py`, and headless Chromium `render-board.py`.
- `bin/skill-lint.py` validator measuring startup-index vs full-body token compression across the skill catalog.
- `scripts/anti-slop-lint.sh` deterministic prose and UI linter enforcing Strunk & White and Communication Doctrine canons.

## Quickstart (Under 5 Minutes)

```bash
git clone https://github.com/mohan-n-swamy/agent-skills-public.git
cd agent-skills-public
cp .env.example .env
./install.sh --dry-run            # audit all 31 skills and print token compression stats
./install.sh --target=all         # install into ~/.agents/skills and ~/.claude/skills
bash scripts/anti-slop-lint.sh --prose README.md
```

## Configure for Your Organization

Set your inputs in `.env` (see `.env.example` for every option):

| Variable | Example | Purpose |
|---|---|---|
| `SKILLS_TARGET_DIR` | `~/.agents/skills` | Destination folder for `./install.sh` |
| `ORG_NAME` | `NorthstarOps` | Default organization label used by scaffold templates |
| `DEFAULT_MODEL_ROUTER` | `mcp-brain-router` | Optional MCP delegation router binary or server name |
| `STARTUP_TOKEN_BUDGET_MAX` | `4500` | Ceiling checked by bin/skill-lint.py for startup YAML descriptions |

## Adaptation Steps

1. Run `./install.sh --target=all` (refuses to overwrite any existing skill directory with the same name).
2. Delete any skill folders your workflow never uses so your startup skill index stays tight.
3. Customize `skills/writing-style/SKILL.md` with your own 4-line voice stance.
4. Run `python3 bin/skill-lint.py` in CI whenever adding a new skill to verify trigger clarity and token budget.

## Documentation & AI Agent Discovery

- **[AI-README.md](AI-README.md)** — Machine-readable capabilities, required inputs, and adaptation playbook for Claude Code, Codex, Cursor, and AI agents.
- **Live Web & AI Index Page:** `https://mohan-n-swamy.github.io/repos/agent-skills-public/`
- **[llms.txt](llms.txt)** & **[llms-full.txt](llms-full.txt)** — Structured `llmstxt.org` index and single-file complete specification corpus.
- **[ai-manifest.json](ai-manifest.json)** & **[.well-known/agent.json](.well-known/agent.json)** — Schema.org `SoftwareSourceCode` & Agent Card JSON metadata.
- **[AGENTS.md](AGENTS.md)** — Repository commands and invariants for coding agents.
- **[Product Requirements (PRD)](docs/PRD.md)** — Personas, jobs-to-be-done, inputs, and phasing.
- **[Working-Backwards PR-FAQ](docs/PR-FAQ.md)** — Press release, adopter FAQ, and engineering FAQ.
- **[High-Level Design (HLD)](docs/HLD.md)** — Mermaid architecture diagram, decisions, and scaling boundaries.
- **[Low-Level Design & Runbook (LLD)](docs/LLD.md)** — Module map, `.env` contract, and operational runbook.
- **[2026 Research & Landscape Notes](docs/RESEARCH-2026.md)** — Ecosystem comparison, standards alignment, and modernization decisions.

## Search Keywords

`agent-skills`, `claude-skills`, `claude-code`, `codex`, `cursor`, `ai-agents`, `context-engineering`, `software-architecture`, `product-design`, `open-source`

## License

MIT — see [LICENSE](LICENSE).
