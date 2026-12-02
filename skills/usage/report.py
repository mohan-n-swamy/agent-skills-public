#!/usr/bin/env python3
"""usage report: spend per provider from the router audit log, plus usage.db if it has rows.

    report.py [--days N] [--log PATH] [--db PATH]

Portable: dates are computed in Python (no GNU/BSD `date` flags). The router log
(~/.local/state/brain-router-delegations.jsonl) is the only source on hosts where nothing
fills usage.db (worker_node). Unknown cost or tokens print as "-", never as 0.
"""
import argparse, json, sqlite3
from collections import defaultdict
from datetime import datetime, timedelta, timezone
from pathlib import Path

ap = argparse.ArgumentParser()
ap.add_argument("--days", type=int, default=7)
ap.add_argument("--month", action="store_true", help="calendar month to date (overrides --days)")
ap.add_argument("--log", default=str(Path.home() / ".local/state/brain-router-delegations.jsonl"))
ap.add_argument("--db", default=str(Path.home() / ".claude/usage.db"))
a = ap.parse_args()
now = datetime.now(timezone.utc)
if a.month:
    a.days = now.day
since = now - timedelta(days=a.days - 1)
since = since.replace(hour=0, minute=0, second=0, microsecond=0)
print(f"WINDOW {since:%Y-%m-%d} to {now:%Y-%m-%d} UTC ({a.days}d)")


def n(v, part=False):
    return "-" if v is None else f"{v:,}" + ("+" if part else "")


rows = defaultdict(lambda: {"calls": 0, "tin": None, "tout": None, "cost": None, "miss": set(), "roles": defaultdict(int)})
try:
    lines = open(a.log).read().splitlines()
except OSError as e:
    lines = []
    print(f"ROUTER LOG unreadable: {e}")
for l in lines:
    try:
        r = json.loads(l)
        ts = datetime.fromisoformat(r["ts"])
        if ts.tzinfo is None:
            ts = ts.replace(tzinfo=timezone.utc)
    except (ValueError, KeyError, TypeError, AttributeError):
        continue
    if ts < since:
        continue
    d = rows[r.get("backend") or "?"]
    d["calls"] += 1
    d["roles"][r.get("role") or "-"] += 1
    for k, f in (("tin", "tokens_in"), ("tout", "tokens_out"), ("cost", "cost_usd")):
        if r.get(f) is not None:
            d[k] = (d[k] or 0) + r[f]
        else:
            d["miss"].add(k)
print("PER PROVIDER (router audit log; '-' = provider reported no figure, '+' = some calls reported none so the total is a lower bound)")
if not rows:
    print("  0 delegations logged in window")
print(f"  {'provider':<14}{'calls':>6}{'tok in':>10}{'tok out':>10}{'cost USD':>10}  roles")
for b, d in sorted(rows.items(), key=lambda x: -x[1]["calls"]):
    cost = "-" if d["cost"] is None else f"{d['cost']:.4f}" + ("+" if "cost" in d["miss"] else "")
    roles = " ".join(f"{k}={v}" for k, v in sorted(d["roles"].items()))
    print(f"  {b:<14}{d['calls']:>6}{n(d['tin'], 'tin' in d['miss']):>10}{n(d['tout'], 'tout' in d['miss']):>10}{cost:>10}  {roles}")

try:
    con = sqlite3.connect(f"file:{a.db}?mode=ro", uri=True)
    t = con.execute("SELECT model,SUM(input_tokens),SUM(output_tokens),SUM(cache_read_tokens),SUM(cache_creation_tokens)"
                    " FROM turns WHERE timestamp >= ? GROUP BY model", (since.strftime("%Y-%m-%d"),)).fetchall()
    print("CLAUDE (usage.db turns)")
    if not t:
        print("  0 turns logged this week - usage tracker may be down")
    for m, i, o, cr, cc in t:
        print(f"  {m}: in {n(i)} out {n(o)} cache_read {n(cr)} cache_create {n(cc)}")
except sqlite3.Error as e:
    print(f"CLAUDE (usage.db): no data ({e}); 0 turns logged this week - usage tracker may be down")
