#!/usr/bin/env bash
# anti-slop-lint.sh — deterministic G-guard for AI-slop tells in generated output.
# Backs the honor-system pre-flight checklists in `frontend-taste` (UI) and
# `human-proofing` (prose). A grep that runs IS a mechanism; "I'll be careful" is not.
#
# Stolen mechanism: the deterministic-linter idea from `Laith0003/ux-skill`
# (152 regex rules + CI exit code). Cut to the ~15 highest-signal, lowest-
# false-positive checks — mechanism kept, the 152-rule sprawl + 160 brand-spec
# DB dropped as content bloat. See KnowledgeGarden/wiki/claude/loops-elorm-catalog.md
# sibling-steal note and the frontend-taste / human-proofing skills.
#
# The gr*- rules in prose_scan detect selected Communication Doctrine tells; they do not enforce the whole doctrine.
# Doctrine: ~/.agents/communication-doctrine.md  (rules are stated ONCE there; this file only greps).
#
# Usage:
#   anti-slop-lint.sh <file|dir> [more...]      # scan paths
#   anti-slop-lint.sh --staged                  # scan git-staged files
#   anti-slop-lint.sh --prose <file>            # prose-only checks (skip UI/code)
# Exit: 0 = clean, 1 = slop found (CI/pre-commit safe). Deterministic, no LLM.
set -uo pipefail

MODE="all"          # all | prose
PATHS=()
for a in "$@"; do
  case "$a" in
    --prose) MODE="prose" ;;
    --staged) while IFS= read -r f; do [ -f "$f" ] && PATHS+=("$f"); done \
                < <(git diff --cached --name-only --diff-filter=ACM 2>/dev/null) ;;
    *) PATHS+=("$a") ;;
  esac
done
[ ${#PATHS[@]} -eq 0 ] && { echo "usage: anti-slop-lint.sh <file|dir|--staged> [--prose]"; exit 2; }

# Collect files (skip binaries, node_modules, .git, lockfiles)
FILES=()
for p in "${PATHS[@]}"; do
  if [ -d "$p" ]; then
    while IFS= read -r f; do FILES+=("$f"); done < <(
      find "$p" -type f \
        \( -name '*.tsx' -o -name '*.jsx' -o -name '*.ts' -o -name '*.js' \
           -o -name '*.css' -o -name '*.scss' -o -name '*.html' -o -name '*.vue' \
           -o -name '*.svelte' -o -name '*.md' -o -name '*.mdx' -o -name '*.txt' \) \
        -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/dist/*' \
        -not -path '*/.next/*' -not -name '*.lock' \
        -not -path '*/_archive/*' -not -path '*/raw-dumps/*' -not -path '*/raw/*' \
        -not -path '*/.processor/*' -not -path '*/0.capture/*' 2>/dev/null )
  elif [ -f "$p" ]; then FILES+=("$p"); fi
done
[ ${#FILES[@]} -eq 0 ] && { echo "no scannable files"; exit 0; }

# Rule-definition sources SPECIFY the banned patterns and must quote them to ban
# them (the doctrine, SKILL.md files, their references/). Scanning those flags the
# definition as a violation of itself. Exclude them, but ALWAYS say so — a skipped
# file must never look like a clean file.
SKIPPED=()
KEPT=()
for f in "${FILES[@]}"; do
  case "$f" in
    */communication-doctrine.md|*/SKILL.md|*/skills/*/references/*.md|*/golden-rules/*.md)
      SKIPPED+=("$f") ;;
    *) KEPT+=("$f") ;;
  esac
done
if [ "${#SKIPPED[@]}" -gt 0 ]; then
  FILES=("${KEPT[@]}")
  printf 'note: %d rule-definition file(s) not scanned (they define the patterns):\n' "${#SKIPPED[@]}"
  printf '      %s\n' "${SKIPPED[@]}"
fi
[ ${#FILES[@]} -eq 0 ] && { echo "no scannable prose files after rule-definition exclusion"; exit 0; }

# grep helper: emits "  [SEV] rule  file:line" lines. PCRE, case-insensitive.
scan() {
  local rule="$1" sev="$2" pat="$3"; shift 3
  grep -rIniE --color=never "$pat" "${FILES[@]}" 2>/dev/null | head -20 | \
  while IFS= read -r m; do
    local loc="${m%%:*}"; local rest="${m#*:}"; local ln="${rest%%:*}"
    printf '  [%s] %-22s %s:%s\n' "$sev" "$rule" "$loc" "$ln"
  done
}

# img-no-alt: BSD grep has no -P (no negative-lookahead). Invert instead:
# match <img ...> lines, then exclude any that carry alt= (grep -v). Portable.
img_no_alt_scan() {
  grep -rInE --color=never '<img[[:space:]]' "${FILES[@]}" 2>/dev/null \
    | grep -viE '\balt=' | head -20 | \
  while IFS= read -r m; do
    local loc="${m%%:*}"; local rest="${m#*:}"; local ln="${rest%%:*}"
    printf '  [%s] %-22s %s:%s\n' "HIGH" "img-no-alt" "$loc" "$ln"
  done
}

# Em dash, per Strunk & White (Elements of Style, Rule on the dash):
#   "Use a dash only when a more common mark of punctuation seems inadequate."
# That is a rule about OVERUSE, not existence. A single well-placed dash is
# correct English and GR6 (convention = authority) protects it. So:
#   emdash-overuse   - density above ~1 per 300 words (min 3) in one file
#   emdash-crowded   - 2+ dashes on one line; Strunk calls a doubled dash confused
# NOTE: "line" is a proxy for "sentence" - markdown paragraphs are single lines,
# so a paragraph with dashes in two different sentences can trip emdash-crowded.
# Deliberate: it is a MED nudge to re-read, never a blocking rule.
# density_scan <rule> <sev> <grep-pattern> <per-N-words> <floor>
# Strunk's rules of degree ("avoid qualifiers", "use a dash only when...") are
# about frequency, not existence. One is correct English; a habit is the defect.
density_scan() {
  local rule="$1" sev="$2" pat="$3" per="$4" floor="$5"
  for f in "${FILES[@]}"; do
    [ -f "$f" ] || continue
    local cnt words limit
    cnt=$(grep -oiE "$pat" "$f" 2>/dev/null | wc -l | tr -d ' ')
    [ "${cnt:-0}" -eq 0 ] && continue
    words=$(wc -w < "$f" 2>/dev/null | tr -d ' ')
    limit=$(( words / per )); [ "$limit" -lt "$floor" ] && limit="$floor"
    if [ "$cnt" -gt "$limit" ]; then
      printf '  [%s] %-22s %s  (%s hits, %s words, limit %s)\n' \
        "$sev" "$rule" "$f" "$cnt" "$words" "$limit"
    fi
  done
}

emdash_scan() {
  # Measured against Mohan's authored corpus 2026-08-25 (292 wiki pages):
  #   median 16 em-dashes per 1000 words, p90 31, max 101.
  #   Strunk's "1 per 300 words" = 3.3 per 1000.
  # His register is genuinely dash-heavy. A Strunk-strict rule flags the MEDIAN,
  # and a rule that fires on the median is a description, not a defect. Whether
  # to write with fewer dashes is an editorial decision about his voice and it is
  # HIS call (GR0), not something a grep should force.
  # So: reported as [INFO], which does NOT count toward the exit code. Threshold
  # is p90 of his own corpus - it surfaces genuine outliers against his baseline.
  # A matched PAIR of dashes is correct English (Strunk I.8 uses two), so
  # crowding means 3+ in one SENTENCE, never 2 on one line.
  local PER1K_LIMIT=31
  for f in "${FILES[@]}"; do
    [ -f "$f" ] || continue
    local cnt words per1k
    cnt=$(grep -o $'\u2014\|\u2013' "$f" 2>/dev/null | wc -l | tr -d ' ')
    [ "${cnt:-0}" -eq 0 ] && continue
    words=$(wc -w < "$f" 2>/dev/null | tr -d ' ')
    [ "${words:-0}" -lt 200 ] && continue
    per1k=$(( cnt * 1000 / words ))
    if [ "$per1k" -gt "$PER1K_LIMIT" ]; then
      printf '  [%s] %-22s %s  (%s per 1k words; your p90 is %s, Strunk %s)\n' \
        "INFO" "emdash-density" "$f" "$per1k" "$PER1K_LIMIT" "3"
    fi
    python3 - "$f" <<'PYX' 2>/dev/null
import re,sys
t=open(sys.argv[1],errors="replace").read()
n=sum(1 for s in re.split(r'(?<=[.!?])\s+',t) if len(re.findall(r'[\u2014\u2013]',s))>=3)
if n: print(f"  [INFO] {'emdash-crowded':<22} {sys.argv[1]}  ({n} sentence(s) with 3+ dashes)")
PYX
  done
}


prose_scan() {
  scan "ai-vocab"         HIGH '\b(delve into|dive into|unleash|game-changing|cutting-edge|seamlessly integrat|navigate the landscape|in today.s (world|landscape))\b'
  # business-jargon (steal: stop-slop hardikpandya jargon table) — AI reaches for these over plain verbs.
  scan "business-jargon"  MED  '\b(double down|circle back|lean into|on the same page|take a step back|move the needle|navigat(e|ing) (the |these )?(challenges|complexit)|unpack(ing)? (the|this) (analysis|nuance))\b'
  # false-agency (steal: stop-slop "False Agency") — inanimate subject + human verb dodges naming the actor.
  scan "false-agency"     HIGH '\bthe (data|numbers|market|culture|conversation|decision|complaint|narrative) (tells us|rewards|emerges|shifts|moves toward|becomes a)\b'
  scan "chatbot-artifact" CRIT '\b(I hope this helps|Great question|You.re absolutely right|let me know if)\b|\b(Certainly|Of course)[,!]'
  scan "knowledge-cutoff" HIGH '\b(as of my (last )?(training|knowledge)|up to my last (training|update))\b'
  scan "throat-clearing"  MED  "\bit.s important to (note|remember)\b|\bneedless to say\b|\bit should be noted\b"

  # ---- Communication Doctrine golden rules (GR0-GR6). Source: ~/.agents/communication-doctrine.md
  # Deterministic tells only. Judgment rules (showmanship, loading, boredom, exactness)
  # stay as checklists in writing-style / human-proofing and cannot be regexed.

  # GR5 - no mic-drop endings: a closing line built to land rather than to inform.
  scan "gr5-mic-drop"     HIGH '\b(let that sink in|read that again|think about that for a (second|moment|minute)|and that.s the (whole )?point|that.s the whole point|enough said|mic drop|full stop\.|end of story|say it louder|i.ll say it again)\b'

  # GR5 - deliberate obscurity / tease opens that withhold the subject (GR2 precedence: answer first).
  scan "gr2-tease-open"   HIGH '\b(here.s what nobody (tells|told) you|what if i told you|most people get this wrong|nobody talks about|the secret to|here.s the part (nobody|no one)|you.re doing it wrong|the truth about)\b'

  # GR6 - engagement bait: written for the algorithm, not the reader.
  # Split deliberately. The hard set is unambiguous in any register and is safe
  # for a blocking gate. "Agree?" / "Thoughts?" are ALSO ordinary professional
  # English ("Do you agree?" to a colleague), so they only fire as a bare
  # standalone line and stay warn-only - a gate that blocks innocent text gets
  # bypassed by habit, which kills the mechanism.
  scan "gr6-engagement"   CRIT '(^|[[:space:]])(who.s with me|drop a comment|sound off|change my mind|tag someone|repost if|like and subscribe)|→[[:space:]]*[AB]:'
  scan "gr6-engagement-soft" MED '^[[:space:]]*(agree\?|thoughts\?|am i wrong\?)[[:space:]]*$'

  # GR6 - social-media vocabulary that will not survive two years.
  scan "gr6-social-ese"   HIGH '\b(hot take|unpopular opinion|this hits different|no cap|it.s giving|main character energy|living rent.free|the ick|vibe check|touch grass|lowkey|highkey|glow.up|understood the assignment|ate that|rizz)\b'

  # GR6 - emoji used as punctuation / bullet in prose (leading emoji on a line).
  emoji_lead_scan

  # ---- Elements of Style (Strunk & White) - the named authority for GR6.
  # GR6 says authority comes from CONVENTION; Elements is the canonical statement
  # of those conventions. Only the mechanically checkable rules live here; the
  # judgment rules (design, paragraph unity, emphatic word last) are in
  # writing-style/references/elements-of-style.md.

  # Rule 17, Omit needless words - the named circumlocutions Strunk lists.
  scan "strunk-needless-words" MED '\b(the fact that|owing to the fact that|in spite of the fact that|call (your|his|her) attention to the fact that|the question as to whether|there is no doubt but that|used for [a-z]+ purposes|in a [a-z]+ manner|this is a [a-z]+ (which|that)|he is a man who)\b'

  # Rule V.4, Avoid the use of qualifiers - "rather, very, little, pretty" are
  # the leeches that infest the pond. Density-gated: one is fine, a habit is not.
  # (called from prose_scan via density_scan below)

  # Section IV, Words and Expressions Commonly Misused.
  scan "strunk-misused"     MED  '\b(irregardless|utilize[ds]?|comprised of|different than|the reason (is|was) because|try and [a-z]|center(s|ed)? around|impactful|firstly|secondly|thusly|orientate)\b'

  # Rule V.7/V.9, Do not overstate; do not affect a breezy manner.
  scan "strunk-overstate"   MED  '\b(literally (exploded|died|a million)|the (best|worst) .{0,20} (ever|of all time)|beyond (belief|words)|words cannot describe|to say the least)\b'

  # Rule 10, comma splice - DELIBERATELY NOT MECHANISED.
  # A splice needs the clause BEFORE the comma to be independent. Regex cannot
  # tell that from a subordinate clause: "If you want the rubric, it is in the
  # appendix" is correct English and tripped the naive pattern on the first
  # clean fixture it saw. A MED rule that cries wolf degrades every rule beside
  # it, so this one stays a judgment check in elements-of-style.md (I.5).
  # Tested 2026-08-25, removed same day. Do not re-add without a parser.
}

# Emoji-as-bullet: [:print:] matches emoji in a UTF-8 locale, so a character-class
# rule silently never fires. Match the UTF-8 lead bytes under LC_ALL=C instead.
# F0 9F = U+1F300-1F9FF (emoji planes); E2 9C/9D = check/cross marks.
emoji_lead_scan() {
  # Emoji used as a bullet/punctuation in PROSE. Three corrections after the
  # 2026-08-25 corpus run, which returned six hits and all six were wrong:
  #   - E2 9C / E2 9D cover the whole dingbat block, so the terminal prompt
  #     char (U+276F) and the spinner (U+273B) matched. Narrowed to the actual
  #     check/cross/warning marks.
  #   - HEADINGS are exempt. Mohan's Day.md canon has "## 📮 Grievance inbox";
  #     emoji in a heading is his house style, not a tell.
  #   - Pasted terminal output is captured content, not authored prose.
  LC_ALL=C grep -rIn --color=never -E $'^[ \t]*(\xf0\x9f|\xe2\x9c\x85|\xe2\x9c\x94|\xe2\x9c\x93|\xe2\x9d\x8c|\xe2\x9a\xa0)' "${FILES[@]}" 2>/dev/null \
    | grep -v -E ':[0-9]+:[ \t]*#' | head -20 | \
  while IFS= read -r m; do
    local loc="${m%%:*}"; local rest="${m#*:}"; local ln="${rest%%:*}"
    printf '  [%s] %-22s %s:%s\n' "MED" "gr6-emoji-bullet" "$loc" "$ln"
  done
}


ui_scan() {
  scan "ai-purple-gradient" HIGH 'from-(purple|violet|fuchsia|indigo)-(400|500|600)[^"]*to-(blue|sky|cyan|indigo)-(400|500|600)'
  scan "inter-as-default"   MED  '"Inter"|font-\[Inter\]|font-family:[^;]*\bInter\b'
  scan "fake-name"          MED  '\b(John|Jane) Doe\b|\bSarah Ch(en|an)\b|\bAcme (Inc|Corp)\b'
  scan "filler-marketing"   MED  '>\s*(Elevate|Unleash|Seamless|Revolutionize|Supercharge|Next-Gen)\b'
  scan "lorem-ipsum"        HIGH '\blorem ipsum\b'
  scan "console-log-leak"   HIGH '\bconsole\.(log|debug|info)\('
  scan "todo-fixme-leak"    MED  '//\s*(TODO|FIXME|XXX|HACK)\b'
  scan "any-type-leak"      MED  ':\s*any\b'
  scan "z-index-9999"       MED  'z-(index:\s*)?\[?9{3,}\]?'
  scan "scroll-cue"         LOW  '>\s*(Scroll|Scroll to explore)\s*<'
  # Hallmark deltas 2026-07-19 (Nutlope/hallmark fold into frontend-taste)
  scan "transition-all"     HIGH 'transition-all|transition:\s*all\b'
  scan "hover-scale-105"    MED  'hover:scale-105|scale-105|hover:scale-\[1\.0[5-9]'
  scan "fake-browser-chrome" MED  'traffic.?light|rounded-full.*(bg-red|bg-yellow|bg-green).*rounded-full'
  scan "invented-metric"    MED  '\b(10×|10x faster|99\.9%|50,?000\+ teams|\+47% conversion)\b'
  img_no_alt_scan
}

echo "anti-slop-lint · ${#FILES[@]} files · mode=$MODE"
echo "---"

# Strunk Rule V.4 - qualifiers, density-gated (~1 per 400 words, floor 4).
qualifier_scan() {
  density_scan "strunk-qualifiers" MED \
    '\b(very|rather|pretty much|quite|somewhat|fairly|really|actually|basically|literally)\b' 400 4
}

if [ "$MODE" = "prose" ]; then
  OUT="$( { emdash_scan; qualifier_scan; prose_scan; } )"
else
  OUT="$( { emdash_scan; qualifier_scan; prose_scan; ui_scan; } )"
fi
[ -n "$OUT" ] && printf '%s\n' "$OUT"

TOTAL=$(printf '%s\n' "$OUT" | grep -cE '^\s*\[(CRIT|HIGH|MED|LOW)\]')
echo "---"
if [ "${TOTAL:-0}" -gt 0 ]; then
  echo "✗ $TOTAL slop tell(s) found. Fix before shipping (or justify each in the brief)."
  exit 1
fi
INFOS=$(printf '%s\n' "$OUT" | grep -c '^\s*\[INFO\]')
if [ "${INFOS:-0}" -gt 0 ]; then
  echo "✓ no blocking tells · $INFOS informational note(s) above (not counted)"
else
  echo "✓ clean — no slop tells"
fi
exit 0
