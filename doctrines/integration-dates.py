#!/usr/bin/env python3
"""I21: once-per-sweep cadence warnings; no service probes or writes."""
import datetime as dt
from pathlib import Path
import re
import sys


def warnings(text, today):
    quick = re.search(r'^## Quick lookup\s*\n(.*?)(?=^## |\Z)', text, re.M | re.S | re.I)
    lines = [line for line in (quick.group(1) if quick else '').splitlines() if line.startswith('|')]
    cells = lambda line: [x.strip().strip('*').strip().lower() for x in re.split(r'(?<!\\)\|', line.strip().strip('|'))]
    if not lines or 'critical' not in cells(lines[0]):
        return ['precondition unmet: Quick lookup lacks Critical column; Mohan must label critical services']
    headers = cells(lines[0])
    rows = [dict(zip(headers, cells(line))) for line in lines[2:]]
    critical = [row for row in rows if row.get('critical') == 'yes']
    if not critical:
        return ['precondition unmet: no Critical=yes row; Mohan must label critical services']
    sections = dict((title.strip().lower(), body) for title, body in re.findall(r'^### ([^\n]+)\n(.*?)(?=^#{1,3} |\Z)', text, re.M | re.S))
    issues = []
    for row in critical:
        service = row.get('service', '(unnamed service)')
        body = sections.get(service, '').replace('**', '')
        for label, pattern in [('Last validated', r'(?:Last validated|Verified):\s*(\S+)'), ('Next check', r'Next check:\s*(\S+)')]:
            raw = row.get(label.lower(), '')
            if not raw or raw in ('-', '—'):
                found = re.search(pattern, body, re.I)
                raw = found.group(1).rstrip('.') if found else ''
            try:
                if not re.fullmatch(r'\d{4}-\d{2}-\d{2}', raw):
                    raise ValueError
                date = dt.date.fromisoformat(raw)
            except ValueError:
                issues.append(f'{service}: {label} missing or not ISO YYYY-MM-DD')
                continue
            if label == 'Next check' and date < today:
                issues.append(f'{service}: Next check overdue ({raw})')
    return issues


def main():
    try:
        issues = warnings(Path(sys.argv[1]).read_text(), dt.date.today())
    except (OSError, UnicodeError) as exc:
        issues = [f'lookup unreadable: {exc}']
    for issue in issues:
        print(f'WARN   I21    {issue}; ~/.agents/golden-rules/8-integrations.md. Mohan: label Critical and record revalidation dates in INTEGRATIONS-LOOKUP.md.')
    if not issues:
        print('I21: critical integration dates current.')


if __name__ == '__main__':
    main()
