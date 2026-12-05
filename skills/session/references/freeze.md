---
name: freeze
pillar: truth
description: Toggle Mohan's freeze mode in Codex. Trigger on /freeze, "freeze mode", "read-only mode", or requests to investigate without touching files.
---

# Freeze Mode

Run exactly one command, then report the resulting state in one line:

```bash
bash ~/.claude/scripts/mode-toggle.sh freeze toggle
```

If the user passed `on`, `off`, or `status`, use that action instead of `toggle`:

```bash
bash ~/.claude/scripts/mode-toggle.sh freeze on
bash ~/.claude/scripts/mode-toggle.sh freeze off
bash ~/.claude/scripts/mode-toggle.sh freeze status
```

When on, Codex's Claude rig adapter routes PreToolUse through `freeze-gate.sh`, blocking edits and mutating Bash. Do no other work in the same response.


---
<!-- Detailed command workflow -->
---
description: "Toggle freeze mode: hard read-only, blocks edits and mutating bash until toggled off. Use to investigate or audit with zero mutation risk."
pillar: truth
---

Toggle **freeze mode** — hard read-only for the rest of this session (until toggled off). "Investigate without touching."

When ON, the `freeze-gate.sh` PreToolUse hook blocks ALL `Edit` / `Write` / `MultiEdit` / `NotebookEdit`, plus mutating Bash (write-redirects, `rm`/`mv`/`cp`/`mkdir`/`touch`/`tee`/`sed -i`, `git commit/push/reset/checkout/merge/rebase`, `dd`, `chmod`, `chown`). Read-only Bash (`ls`, `cat`, `grep`, `git status/log/diff`, `wc`…) still works.

Use this when you want to explore / audit a codebase or vault with zero risk of accidental mutation.

Run exactly this, then report the resulting state to the user (one line, caveman):

```bash
bash ~/.claude/scripts/mode-toggle.sh freeze toggle
```

If the user passed an explicit arg (`on` / `off` / `status`), use it instead of `toggle`:
- `/freeze on` → `mode-toggle.sh freeze on`
- `/freeze off` → `mode-toggle.sh freeze off`
- `/freeze status` → `mode-toggle.sh freeze status`

Don't do any other work — just flip the flag and confirm.
