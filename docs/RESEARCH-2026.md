# 2026 Agent Skills Standard (`SKILL.md`) Research & Design Notes

`agent-skills-public` packages 31 modular operational and engineering skills using the open `SKILL.md` progressive-disclosure format supported across Claude Code, OpenAI Codex, Cursor, Windsurf, Grok, and Antigravity.

## 1. Alignment with the 2026 `SKILL.md` Progressive-Disclosure Standard

Modern coding harnesses load only YAML frontmatter (`name` and `description`) at session startup to preserve context-window budget, pulling the full `SKILL.md` body and `references/` only when a task matches a trigger description.

- **Trigger-Specific Descriptions:** Every skill frontmatter states both *what it does* and *exact trigger phrases / when to skip* (`SKIP WHEN`), preventing false activations.
- **Scripts Over Prose (`scripts/`):** Deterministic checks (`bin/skill-lint.py`, `scripts/anti-slop-lint.sh`, `skills/oss-publish/scripts/leak-gate.py`) execute as code rather than asking an LLM to simulate regexes or token math.
- **Measured Context Savings:** Running `python3 bin/skill-lint.py` verifies that startup indexing consumes ~12% of the tokens that always-loaded monolithic system prompts would burn.
