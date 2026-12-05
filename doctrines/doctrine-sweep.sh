#!/usr/bin/env bash
# doctrine-sweep.sh — run doctrine-check across every active project, write a report.
#
# Fired weekly by launchd (in.operator.doctrine-sweep).
# Report: $engineering_hub/wiki/claude/doctrine-reports/YYYY-MM-DD.md
#
# This is the rig's compliance heartbeat: it does not fix anything, it makes
# drift visible on a cadence so it cannot accumulate silently.

set -uo pipefail

CHECK="$HOME/.agents/golden-rules/doctrine-check.sh"
# engineering_hub: ~/engineering hub on macOS, ~/work/engineering-hub on Linux (dotclaude scripts/platform.sh)
[ -r "$HOME/.claude/scripts/platform.sh" ] && . "$HOME/.claude/scripts/platform.sh"
: "${engineering_hub:?engineering_hub unset: source ~/.claude/scripts/platform.sh}"
# Project repos: "claude projects/<area>/<repo>" in the Mac vault; on Linux the clones sit directly under ~/work
if [ "$(uname -s)" = Linux ]; then WS="${DOCTRINE_WS:-$HOME/work}"; DEPTH=1
else WS="$engineering_hub/claude projects"; DEPTH=2; fi
# worker_node runs this unattended (rig-audit): new notes go only to the bot-inbox (AGENTS.md); macOS keeps the wiki path
if [ "$(uname -s)" = Linux ]; then OUTDIR="${DOCTRINE_OUTDIR:-$HOME/vaults/bot-inbox/engineering-hub/ea}"
else OUTDIR="$engineering_hub/wiki/claude/doctrine-reports"; fi
TODAY=$(date +%F)
OUT="$OUTDIR/$TODAY.md"
[ -e "$OUT" ] && OUT="$OUTDIR/$TODAY-$(date +%H%M%S).md"  # never overwrite: vault-inbox treats outbox notes as write-once

mkdir -p "$OUTDIR"

total=0; clean=0; blocked=0; errored=0
declare -a rows=()
declare -a details=()

while IFS= read -r repo; do
  [[ -d "$repo/.git" ]] || continue
  name=$(basename "$repo")
  case "$name" in .*|_archive) continue;; esac
  total=$((total+1))

  out=$(bash "$CHECK" "$repo" --quiet 2>&1); rc=$?
  b=$(grep -c '^BLOCK' <<< "$out" || true)
  w=$(grep -c '^WARN'  <<< "$out" || true)
  base="no"; [[ -f "$repo/DOCTRINE.md" ]] && base="yes"

  if [[ "$rc" -ge 2 ]]; then
    # the checker could not run a rule: this project was NOT checked, never "clean"
    errored=$((errored+1))
    rows+=("| $name | **ERROR** | $w | $base |")
    details+=("### $name (check did not run)"$'\n\n```\n'"$(tail -5 <<< "$out")"$'\n```\n')
  elif [[ "$b" -gt 0 ]]; then
    blocked=$((blocked+1))
    rows+=("| $name | **$b** | $w | $base |")
    details+=("### $name"$'\n\n```\n'"$(grep -E '^(BLOCK|WARN)' <<< "$out" | head -25)"$'\n```\n')
  else
    # "Clean" means no BLOCKING findings. It deliberately does NOT require zero
    # warnings: every repo carries at least the baseline + runbook warns until
    # those are stamped, so a zero-warn definition made "clean" unreachable and
    # the sweep permanently reported 0 — a number that teaches you to ignore it.
    clean=$((clean+1))
    rows+=("| $name | 0 | $w | $base |")
  fi
done < <(find "$WS" -mindepth "$DEPTH" -maxdepth "$DEPTH" -type d 2>/dev/null)

{
  echo "---"
  echo "type: reference"
  echo "date: $TODAY"
  echo "tags: [claude/doctrine, compliance]"
  echo "---"
  echo
  echo "# Doctrine sweep — $TODAY"
  echo
  echo "**$blocked of $total projects have blocking findings.** $clean have none.$([[ $errored -gt 0 ]] && echo " **$errored could not be checked (ERROR rows).**") Doctrine: \`~/.agents/golden-rules/\`."
  echo
  echo "Blocking findings are mechanical only — the greppable subset (secrets, float money, text states, unescaped innerHTML, missing env contract, missing README; naive timestamps only warn). Judgment rules need a human walk-through."
  echo
  echo "## Critical integration cadence"
  echo
  python3 "$HOME/.agents/golden-rules/integration-dates.py" "$HOME/.agents/golden-rules/INTEGRATIONS-LOOKUP.md" \
    || echo "WARN   I21 date checker failed; ~/.agents/golden-rules/8-integrations.md. Repair integration-dates.py and rerun."
  echo
  echo "## Projects"
  echo
  echo "| Project | Blocks | Warns | Baseline |"
  echo "|---|---|---|---|"
  printf '%s\n' "${rows[@]}" | sort -t'|' -k3 -rn
  echo
  if [[ ${#details[@]} -gt 0 ]]; then
    echo "## Detail — projects with blocking findings"
    echo
    printf '%s\n' "${details[@]}"
  fi
  echo "## Next"
  echo
  echo "- Fix blocks, or record a dated exception in that project's \`DOCTRINE.md\` with a reason and an owner."
  echo "- Projects without a baseline: run \`~/.agents/golden-rules/doctrine-baseline.sh <repo>\`."
  echo "- Re-run one project: \`~/.agents/golden-rules/doctrine-check.sh <repo>\`."
} > "$OUT"

echo "doctrine-sweep: $blocked/$total projects blocked · report → $OUT"
# a sweep that found no project checked nothing: fail, never report "0 of 0 blocked" as a pass
[ "$total" -gt 0 ] || { echo "doctrine-sweep: no project repos under $WS" >&2; exit 1; }
[ "$errored" -gt 0 ] && { echo "doctrine-sweep: $errored project(s) could not be checked" >&2; exit 2; }
exit 0
