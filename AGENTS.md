# AGENTS.md — Agent Skills & Engineering Doctrines Library

Read this file first before modifying `agent-skills-public`.

## Purpose

A cross-provider library of 31 production `SKILL.md` workflows and 9 engineering/product doctrines for Claude Code, OpenAI Codex, Cursor, Grok, and Antigravity — covering product-walk discovery, zero-decision manufacturing specs, 5-step process cutting, multi-advisor councils, plain-English writing canons, and zero-leak open-source publishing.

## Commands

```bash
./install.sh --dry-run            # audit all 31 skills and print token compression stats
./install.sh --target=all         # install into ~/.agents/skills and ~/.claude/skills
bash scripts/anti-slop-lint.sh --prose README.md
```

## Module Map

  - `skills/<name>/SKILL.md`: 31 standalone skill definitions with trigger frontmatter and step-by-step procedures
  - `skills/lenses/<domain>/GUIDE.md`: 8 book-distilled domain thinking lenses (engineering, product, strategy, operations, data-fluency, CX, systems, learning)
  - `skills/oss-publish/`: Zero-leak open-source twin publisher skill with bundled leak-gate and contract-gate scripts
  - `doctrines/`: 9 Golden Rules engineering/product doctrines plus the Communication Doctrine
  - `bin/skill-lint.py`: YAML frontmatter validator and startup token-budget calculator
  - `scripts/anti-slop-lint.sh`: Deterministic prose and UI AI-slop detector
  - `install.sh`: Non-destructive installer supporting `--target=agents|claude|codex|cursor|all`

## Invariants

1. Keep all organization names, credentials, domains, and thresholds in `.env` or external config files. Never hardcode company names, host IPs, or secrets in source files.
2. Deterministic business logic belongs in code and lookup tables, not inside LLM prompts.
3. Update `docs/HLD.md`, `docs/LLD.md`, and `.env.example` in the same commit whenever an interface or environment variable changes.
4. Run the repository smoke check and secret scan before opening a pull request.
