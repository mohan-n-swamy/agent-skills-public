#!/usr/bin/env bash
# doctrine-baseline.sh — stamp a project's dated compliance baseline.
#
# Usage: doctrine-baseline.sh [repo-path]
#
# Per 00-INDEX.md, compliance is touched-surface based: an existing project
# records where it stands ONCE, then may not get worse, and improves where
# touched. This writes that record. Run it once per project; edit by hand after.

set -euo pipefail
REPO="${1:-$PWD}"
OUT="$REPO/DOCTRINE.md"
TODAY=$(date +%F)

[[ -f "$OUT" ]] && { echo "DOCTRINE.md already exists at $OUT — edit it, don't regenerate."; exit 1; }

NAME=$(basename "$REPO")

cat > "$OUT" <<EOF
# Doctrine baseline — $NAME

Compliance record for \`~/.agents/golden-rules/\`. Baseline set **$TODAY**.

Per the compliance model: new work complies from the first commit · this baseline
may not get worse · surfaces you touch come into compliance · the nine mandatory
gates apply regardless of what is written below.

## Baseline

Mark each: \`compliant\` · \`exception\` · \`unknown\`. An exception needs a reason,
an owner, and a date. \`unknown\` is honest and allowed; it is not a free pass.

| Doctrine | Status | Reason / owner / date |
|---|---|---|
| 1 · Product and PRD | unknown | |
| 2 · Engineering and code | unknown | |
| 3 · UI and UX | unknown | |
| 4 · Testing and iteration | unknown | |
| 5 · Deploy, scale, maintain | unknown | |
| 6 · Docs and handover | unknown | |
| 7 · AI usage and prompts | unknown | n/a if this project makes no model calls |
| 8 · Integrations | unknown | n/a if this project calls no external service |

## Mandatory gates — always, regardless of baseline

| Gate | Status | Note |
|---|---|---|
| Secrets handling | | |
| Destructive operations | | |
| Database migrations | | |
| Authorization | | |
| External writes | | |
| Production deploys | | |
| Money arithmetic | | n/a if this project handles no money |
| Personal data | | n/a if this project holds no personal data |
| What is sent to an LLM provider | | n/a if this project makes no model calls |

## Declared exceptions

| Rule ID | Why | Owner | Declared | Revisit |
|---|---|---|---|---|
| | | | | |

## Last mechanical check

Run \`~/.agents/golden-rules/doctrine-check.sh\` and record the result:

- **$TODAY** — not yet run
EOF

echo "Wrote $OUT — fill the baseline, then commit it."
