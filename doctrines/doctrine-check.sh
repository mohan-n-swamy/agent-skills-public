#!/usr/bin/env bash
# doctrine-check.sh — the mechanically checkable subset of the golden rules.
#
# Usage:  doctrine-check.sh [repo-path]   (defaults to cwd)
#         doctrine-check.sh --quiet       (findings only, exit 1 if any BLOCK)
#         doctrine-check.sh --staged      (STAGED CONTENT ONLY — the commit gate)
#
# This is a FLOOR, not the audit. It catches the rules a grep can catch.
# Judgment rules (deep modules, scan path, taxonomy quality) need a human.
#
# --staged implements the touched-surface compliance model (00-INDEX.md): it
# greps only the content you are about to commit, and skips the repo-level
# structural rules (README, runbook, env contract, vendored design/, baseline)
# because those describe pre-existing state, not the change. A repo with an
# unfixed backlog stays committable; the change itself must still be clean.
# The full picture is the weekly sweep's job, not the commit's.
#
# Exit: 0 = no blocking findings · 1 = at least one BLOCK.
# Doctrine: ~/.agents/golden-rules/

set -uo pipefail

STAGED=0
QUIET="${QUIET:-0}"
REPO=""
for a in "$@"; do
  case "$a" in
    --quiet)  QUIET=1 ;;
    --staged) STAGED=1; QUIET=1 ;;
    *)        REPO="$a" ;;
  esac
done
REPO="${REPO:-$PWD}"

BLOCKS=0
WARNS=0

# In staged mode, materialize the staged blobs into a temp tree and scan THAT.
# Same technique the gitleaks pre-commit uses: it handles partial stages and
# renames correctly, where scanning the working tree would not.
if [[ "$STAGED" == "1" ]]; then
  git rev-parse --git-dir >/dev/null 2>&1 || exit 0
  ADDED_TREE=$(mktemp -d)
  TREE=$(mktemp -d)
  INDEX_PATHS=$(mktemp); trap 'rm -rf "$TREE" "$ADDED_TREE"; rm -f "$INDEX_PATHS"' EXIT
  git diff --cached --find-renames --name-status -z --diff-filter=ACMR > "$INDEX_PATHS" || {
    echo "E16: cannot read staged paths; ~/.agents/golden-rules/2-engineering-and-code.md. Repair the index and retry." >&2; exit 2;
  }
  n=0
  while IFS= read -r -d '' status && IFS= read -r -d '' f; do
    old="$f"
    [[ "$status" == R* || "$status" == C* ]] && IFS= read -r -d '' f
    [[ -z "$f" ]] && continue
    entry=$(git ls-files --stage -- "$f") && [[ -n "$entry" ]] || {
      echo "E16: cannot read index entry $f; ~/.agents/golden-rules/2-engineering-and-code.md. Repair the index and retry." >&2; exit 2;
    }
    [[ "$entry" == 160000\ * ]] && continue   # gitlinks are not source blobs
    # Existing rules excluded renames; only E16 inspects their added lines.
    if [[ "$status" != R* ]]; then
      mkdir -p "$TREE/$(dirname -- "$f")" 2>/dev/null
      git show ":$f" > "$TREE/$f" 2>/dev/null || {
        echo "E16: cannot read staged blob $f; ~/.agents/golden-rules/2-engineering-and-code.md. Repair the index and retry." >&2; exit 2;
      }
    fi
    n=$((n+1))
    mkdir -p "$ADDED_TREE/$(dirname -- "$f")"
    diff=$(git diff --cached --no-ext-diff --no-textconv --find-renames -U0 -- "$old" "$f") || {
      echo "E16: cannot read staged diff; ~/.agents/golden-rules/2-engineering-and-code.md. Repair the index and retry." >&2; exit 2;
    }
    printf '%s\n' "$diff" | awk '/^@@/ {hunk=1; next} hunk && /^\+/ {print substr($0,2)}' > "$ADDED_TREE/$f"
  done < "$INDEX_PATHS"
  rm -f "$INDEX_PATHS"
  [[ "$n" -eq 0 ]] && exit 0        # nothing staged to inspect → allow
  REPO="$TREE"
fi

# Search only source we own.
SRC_EXCL=(--glob '!node_modules' --glob '!.git' --glob '!dist' --glob '!build'
          --glob '!*.lock' --glob '!package-lock.json' --glob '!.next'
          --glob '!vendor' --glob '!design/' --glob '!*.min.*')

have() { command -v "$1" >/dev/null 2>&1; }
have rg || { echo "doctrine-check: needs ripgrep (rg)"; exit 2; }

say()   { [[ "$QUIET" == "1" ]] || printf '%s\n' "$*"; }
block() { printf 'BLOCK  %-6s %s\n' "$1" "$2"; BLOCKS=$((BLOCKS+1)); }
warn()  { printf 'WARN   %-6s %s\n' "$1" "$2"; WARNS=$((WARNS+1)); }

# Paths print relative to the repo (or to the staged temp tree, which would
# otherwise leak a meaningless /tmp path into every finding).
# ripgrep exits 2 on an error (a bad flag, a bad pattern). That must never read as "no
# hits": until 2026-09-27 every rule written with grep's -iE was dead, because rg reads
# -E as --encoding, and the 2>/dev/null here hid it. Errors are recorded and end the run
# with exit 2, so the commit gate refuses rather than waves through.
SCAN_ERR=$(mktemp); trap 'rm -f "$SCAN_ERR"; [[ -n "${TREE:-}" ]] && rm -rf "$TREE" "$ADDED_TREE"' EXIT
scan() {
  local out rc
  out=$(rg -n --no-heading "${SRC_EXCL[@]}" "$@" "$REPO" 2>&1); rc=$?
  if [[ "$rc" -ge 2 ]]; then printf 'rg %s: %s\n' "$*" "${out:0:200}" >> "$SCAN_ERR"; return 2; fi
  [[ -n "$out" ]] && printf '%s\n' "$out" | sed "s|${REPO}/||g"
  return "$rc"
}
scan_failed() {
  [[ -s "$SCAN_ERR" ]] || return 0
  echo "doctrine-check: a rule could not run, so nothing it guards was checked:" >&2
  sed 's/^/  /' "$SCAN_ERR" >&2
  exit 2
}

say "doctrine-check · $REPO"
say "────────────────────────────────────────────────────────"

# ── E1 · states as integers, never words ────────────────────
# Migration/schema files declaring a text-typed status/category column.
hits=$(scan -g '*.sql' -g '*migration*' -i '\b(status|state|category|severity|type|grade)\b[a-z_]*\s+(varchar|text|char)\b' | head -20)
[[ -n "$hits" ]] && { block E1 "text-typed state column (states are numeric codes + alias table):"; printf '%s\n' "$hits" | sed 's/^/         /'; }

# ── E3 · money is never float ───────────────────────────────
hits=$(scan -g '*.sql' -g '*migration*' -i '\b(amount|price|cost|total|balance|salary|fee|charge)[a-z_]*\s+(float|double|real)\b' | head -20)
[[ -n "$hits" ]] && { block E3 "float-typed money column (use integer minor units or fixed-scale numeric):"; printf '%s\n' "$hits" | sed 's/^/         /'; }

# ── E4 · instants are timestamptz ───────────────────────────
hits=$(scan -g '*.sql' -g '*migration*' -i '\b(timestamp|datetime)\s*(\(\d\))?\s*(not null|default|,|$)' -g '!*timestamptz*' | rg -v 'timestamptz|with time zone' | head -20)
[[ -n "$hits" ]] && { warn E4 "naive timestamp column (prefer timestamptz):"; printf '%s\n' "$hits" | sed 's/^/         /'; }

# ── E16 · primary keys are ordered, not random ───────────────
# Only E16 uses added lines: touching an old schema must not demand a reindex.
saved_repo="$REPO"
[[ "$STAGED" == "1" ]] && REPO="$ADDED_TREE"
hits=$(scan -g '*.sql' -g '*migration*' -g '*.prisma' -g '*.ts' -g '!*.md' \
  -g '!*.test.*' -g '!*.spec.*' -g '!test' -g '!tests' -g '!__tests__' -g '!fixtures' -g '!__fixtures__' \
  -i '(primary\s+key[^,;]*(gen_random_uuid|uuid_generate_v4)\s*\(|(gen_random_uuid|uuid_generate_v4)\s*\(\s*\)[^,;]*primary\s+key|@id\s+@default\(uuid\(\)\)|\.primaryKey\(\)\.defaultRandom\(\)|defaultRandom\(\)\.primaryKey\(\))' | head -20)
REPO="$saved_repo"
[[ -n "$hits" ]] && { block E16 "random-UUID primary key; ~/.agents/golden-rules/2-engineering-and-code.md: use ordered/integer ids; Mohan may record an exception in DOCTRINE.md and commit --no-verify:"; printf '%s\n' "$hits" | sed 's/^/         /'; }

# ── E13 / I12 · no secrets in the repo ──────────────────────
hits=$(scan -i '(api[_-]?key|secret|token|password|bearer)\s*[:=]\s*["'"'"'][A-Za-z0-9_\-]{16,}' -g '!*.example' -g '!*.md' | head -20)
[[ -n "$hits" ]] && { block E13 "possible hardcoded credential:"; printf '%s\n' "$hits" | sed 's/^/         /'; }

# ── Structural rules · repo-level state, not the change ─────
# Skipped by --staged: a missing runbook is not something a commit introduces,
# and blocking every commit on it would make the gate something you bypass by
# reflex — which costs you the secret and innerHTML checks too.
if [[ "$STAGED" != "1" ]]; then

# ── H5 · env contract documented ────────────────────────────
if [[ -f "$REPO/.env" || -n "$(ls "$REPO"/.env.* 2>/dev/null | grep -v example)" ]]; then
  [[ -f "$REPO/.env.example" ]] || block H5 "no .env.example — the environment contract is undocumented"
fi
if [[ -f "$REPO/.env.example" ]]; then
  # Variables read in code but absent from .env.example.
  used=$(scan -o '(process\.env\.|os\.environ\[.|os\.getenv\(.|ENV\[.)[A-Z][A-Z0-9_]{2,}' \
        | grep -o '[A-Z][A-Z0-9_]{2,}' | sort -u)
  missing=""
  while read -r v; do
    [[ -z "$v" ]] && continue
    grep -q "^${v}=" "$REPO/.env.example" 2>/dev/null || missing+="$v "
  done <<< "$used"
  [[ -n "${missing// /}" ]] && warn H5 "read in code but missing from .env.example: ${missing}"
fi

fi   # end structural block (H5)

# ── E13 · escaping before innerHTML ─────────────────────────
hits=$(scan -g '*.ts' -g '*.tsx' -g '*.js' -g '*.jsx' -n 'innerHTML\s*=' | rg -v 'escapeHtml|DOMPurify|sanitiz' | head -10)
[[ -n "$hits" ]] && { block E13 "innerHTML without escaping/sanitizing:"; printf '%s\n' "$hits" | sed 's/^/         /'; }

# ── U1a · design projects named and dated ───────────────────
hits=$(scan -g '*.md' -g '*.json' -i 'auteur[- ](project|xyz|untitled)|"name":\s*"auteur ' | head -10)
[[ -n "$hits" ]] && { warn U1a "default-named design project (name must carry project + start date):"; printf '%s\n' "$hits" | sed 's/^/         /'; }

if [[ "$STAGED" != "1" ]]; then   # structural rules resume

# ── U1c · design pack vendored ──────────────────────────────
if scan -g '*.tsx' -g '*.jsx' -q 'className=' 2>/dev/null; then
  [[ -d "$REPO/design" ]] || warn U1c "UI present but no vendored design/ directory"
fi

# ── I5 · external writes carry idempotency ──────────────────
hits=$(scan -g '*.ts' -g '*.js' -g '*.py' -i '(fetch|axios|requests|httpx)\.?(post|put|patch)' | head -30)
if [[ -n "$hits" ]]; then
  scan -qi 'idempotency|idempotent' || warn I5 "outbound writes found, no idempotency key anywhere in the repo"
fi

# ── D6 · scheduled jobs are observable ──────────────────────
if scan -q -i 'cron|schedule|launchd|setInterval\(' 2>/dev/null; then
  scan -qi 'last_run|heartbeat|job_run|staleness|alert' || warn D6 "scheduled work found, no run-tracking or staleness signal"
fi

# ── H4/H6 · handover set present ────────────────────────────
[[ -f "$REPO/README.md" ]] || block H4 "no README — first contact for a new owner is missing"
if [[ -d "$REPO/.git" ]]; then
  ls "$REPO"/{RUNBOOK.md,docs/RUNBOOK.md,docs/runbook.md} >/dev/null 2>&1 \
    || warn H6 "no runbook (deploy · rollback · migrate · rotate · restart · restore)"
fi

# ── Baseline declaration ────────────────────────────────────
[[ -f "$REPO/DOCTRINE.md" ]] || warn "BASE" "no DOCTRINE.md baseline — run: doctrine-baseline.sh to create one"

fi   # end structural block

scan_failed

if [[ "$STAGED" == "1" ]]; then
  if [[ "$BLOCKS" -gt 0 ]]; then
    echo "" >&2
    echo "BLOCKED: the staged change breaks a golden rule (see above)." >&2
    echo "Doctrine: ~/.agents/golden-rules/ · full repo picture: doctrine-check.sh" >&2
    echo "Deliberate exception? Record it in DOCTRINE.md, then: git commit --no-verify" >&2
  fi
  exit $(( BLOCKS > 0 ? 1 : 0 ))
fi

say "────────────────────────────────────────────────────────"
say "$BLOCKS blocking · $WARNS warnings"
[[ "$BLOCKS" -gt 0 ]] && say "Fix blocks, or record a dated exception in DOCTRINE.md with a reason and an owner."
say "Judgment rules are not covered here — walk the checks in ~/.agents/golden-rules/ for the doctrines you touched."

exit $(( BLOCKS > 0 ? 1 : 0 ))
