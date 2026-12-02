# Low-Level Design (LLD) & Operations Runbook — Agent Skills & Engineering Doctrines Library

This document defines the module responsibilities, environment contract, and operational procedures for `agent-skills-public`.

## 1. Module and File Inventory

| Path | Responsibility |
|---|---|
| `skills/<name>/SKILL.md` | 31 standalone skill definitions with trigger frontmatter and step-by-step procedures |
| `skills/lenses/<domain>/GUIDE.md` | 8 book-distilled domain thinking lenses (engineering, product, strategy, operations, data-fluency, CX, systems, learning) |
| `skills/oss-publish/` | Zero-leak open-source twin publisher skill with bundled leak-gate and contract-gate scripts |
| `doctrines/` | 9 Golden Rules engineering/product doctrines plus the Communication Doctrine |
| `bin/skill-lint.py` | YAML frontmatter validator and startup token-budget calculator |
| `scripts/anti-slop-lint.sh` | Deterministic prose and UI AI-slop detector |
| `install.sh` | Non-destructive installer supporting `--target=agents|claude|codex|cursor|all` |

## 2. Environment Variable Contract

| Variable | Default / Example | Required | Description |
|---|---|---|---|
| `SKILLS_TARGET_DIR` | `~/.agents/skills` | Yes | Destination folder for `./install.sh` |
| `ORG_NAME` | `NorthstarOps` | Yes | Default organization label used by scaffold templates |
| `DEFAULT_MODEL_ROUTER` | `mcp-brain-router` | Yes | Optional MCP delegation router binary or server name |
| `STARTUP_TOKEN_BUDGET_MAX` | `4500` | Yes | Ceiling checked by bin/skill-lint.py for startup YAML descriptions |

## 3. Extension Recipe

1. Run `./install.sh --target=all` (refuses to overwrite any existing skill directory with the same name).
2. Delete any skill folders your workflow never uses so your startup skill index stays tight.
3. Customize `skills/writing-style/SKILL.md` with your own 4-line voice stance.
4. Run `python3 bin/skill-lint.py` in CI whenever adding a new skill to verify trigger clarity and token budget.

## 4. Operations Runbook

### 1. Validate all skill frontmatter and token budgets

```bash
python3 bin/skill-lint.py
```

### 2. Install skills for Claude Code and shared agent harnesses

```bash
./install.sh --target=all
```

### 3. Lint markdown prose for AI tells before committing

```bash
bash scripts/anti-slop-lint.sh --prose docs/PRD.md
```
