---
name: careful
pillar: truth
description: Toggle Mohan's careful mode in Codex. Trigger on /careful, "careful mode", or requests to pause before irreversible operations.
---

# Careful Mode

Run exactly one command, then report the resulting state in one line:

```bash
bash ~/.claude/scripts/mode-toggle.sh careful toggle
```

If the user passed `on`, `off`, or `status`, use that action instead of `toggle`:

```bash
bash ~/.claude/scripts/mode-toggle.sh careful on
bash ~/.claude/scripts/mode-toggle.sh careful off
bash ~/.claude/scripts/mode-toggle.sh careful status
```

When on, Codex's Claude rig adapter routes Bash PreToolUse through `careful-gate.sh`, blocking irreversible operations until explicitly bypassed. Do no other work in the same response.


---
<!-- Detailed command workflow -->
---
description: "Toggle careful mode: confirm-gate on irreversible bash (rm -rf, force-push, reset --hard, DROP TABLE) until toggled off. Use before risky work."
pillar: truth
---

Toggle **careful mode** — a forcing pause on irreversible bash ops for the rest of this session (until toggled off).

When ON, the `careful-gate.sh` PreToolUse hook blocks (and asks you to confirm) any of: `rm -rf`, `git push --force`, `git reset --hard`, `git clean -fd`, `DROP TABLE/DATABASE`, `TRUNCATE`, `dd`, `mkfs`, `sudo rm`. Reversible edits and normal git are NOT affected (that's `/freeze`).

Run exactly this, then report the resulting state to the user (one line, caveman):

```bash
bash ~/.claude/scripts/mode-toggle.sh careful toggle
```

If the user passed an explicit arg (`on` / `off` / `status`), use it instead of `toggle`:
- `/careful on` → `mode-toggle.sh careful on`
- `/careful off` → `mode-toggle.sh careful off`
- `/careful status` → `mode-toggle.sh careful status`

Don't do any other work — just flip the flag and confirm.
