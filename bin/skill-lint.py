#!/usr/bin/env python3
"""skill-lint.py — Validates SKILL.md progressive-disclosure frontmatter, trigger clarity,
and Startup Index token budget across all skills in skills/.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]


def parse_frontmatter(text: str) -> dict[str, str]:
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        return {}
    out = {}
    cur_k = None
    buf = []
    for ln in m.group(1).splitlines():
        km = re.match(r"^([a-zA-Z0-9_-]+):\s*(.*)$", ln)
        if km:
            if cur_k:
                out[cur_k] = " ".join(buf).strip()
            cur_k = km.group(1)
            val = km.group(2).strip()
            buf = [] if val in ("|", ">", ">-") else [val.strip("'\"")]
        elif cur_k and ln.startswith("  "):
            buf.append(ln.strip())
    if cur_k:
        out[cur_k] = " ".join(buf).strip()
    return out


def audit_skills(skills_root: Path) -> tuple[list[dict], list[str]]:
    rows = []
    errs = []
    for sdir in sorted(skills_root.iterdir()):
        if not sdir.is_dir():
            continue
        md = sdir / "SKILL.md"
        if not md.is_file():
            errs.append(f"{sdir.name}: missing SKILL.md")
            continue
        txt = md.read_text(encoding="utf-8")
        fm = parse_frontmatter(txt)
        name = fm.get("name", "")
        desc = fm.get("description", "")
        if not name or not desc:
            errs.append(f"{sdir.name}: missing name or description in YAML frontmatter")
        if len(desc) < 35:
            errs.append(f"{sdir.name}: description too vague (<35 chars) for startup trigger matching")
        startup_tokens = max(1, (len(name) + len(desc)) // 4)
        body_tokens = max(1, len(txt) // 4)
        rows.append({
            "skill": sdir.name,
            "startup_tokens": startup_tokens,
            "full_body_tokens": body_tokens,
            "compression_ratio": round(body_tokens / startup_tokens, 1),
        })
    return rows, errs


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--skills-dir", default=str(REPO / "skills"))
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args()

    rows, errs = audit_skills(Path(args.skills_dir))
    total_startup = sum(r["startup_tokens"] for r in rows)
    total_body = sum(r["full_body_tokens"] for r in rows)
    if args.json:
        print(json.dumps({"count": len(rows), "startup_tokens": total_startup, "body_tokens": total_body, "skills": rows}, indent=2))
    else:
        print(f"Audited {len(rows)} skills | Startup index: ~{total_startup} tokens vs Full bodies: ~{total_body} tokens ({round((1 - total_startup/max(1,total_body))*100, 1)}% context saved)")
    if errs:
        for e in errs:
            print("ERROR:", e, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
