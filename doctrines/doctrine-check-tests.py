#!/usr/bin/env python3
"""Copy-only fixtures: python3 doctrine-check-tests.py [golden-rules directory]."""
import datetime as dt
import importlib.util
import os
from pathlib import Path
import shutil
import subprocess as sp
import sys
import tempfile

ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent
failed = 0
count = 0


def check(name, condition, detail=''):
    global failed, count
    count += 1
    failed += not condition
    print(('PASS ' if condition else 'FAIL ') + name + ((': ' + detail[:180]) if not condition else ''))


with tempfile.TemporaryDirectory(prefix='doctrine-tests-', dir=Path.cwd()) as tmp:
    tmp = Path(tmp)
    env = dict(os.environ, HOME=str(tmp), engineering_hub=str(tmp / 'engineering hub'), TMPDIR=str(tmp), GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL='/dev/null', PYTHONDONTWRITEBYTECODE='1')
    repo = tmp / 'repo'
    repo.mkdir()
    def git(*args):
        return sp.run(['git', '-c', 'core.hooksPath=/dev/null', *args], cwd=repo, env=env, text=True, capture_output=True, check=True)
    def write(name, text):
        path = repo / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
    def run(staged=True):
        result = sp.run(['bash', str(ROOT / 'doctrine-check.sh'), '--staged'] if staged else ['bash', str(ROOT / 'doctrine-check.sh'), str(repo), '--quiet'], cwd=repo, env=env, text=True, capture_output=True)
        return result.returncode, result.stdout + result.stderr
    def reset():
        git('reset', '--hard', 'HEAD')
        git('clean', '-fd')
    git('init', '-q')
    git('config', 'user.email', 'fixture@example.invalid')
    git('config', 'user.name', 'fixture')
    write('README.md', 'fixture\n')
    bad = 'id uuid primary key default gen_random_uuid()\n'
    write('legacy schema.sql', bad)
    git('add', '.')
    git('commit', '-qm', 'fixture baseline')
    write('legacy schema.sql', bad + '-- new harmless comment\n')
    git('add', '.')
    rc, out = run()
    check('E16 legacy UUID plus staged comment allowed', rc == 0 and 'BLOCK  E16' not in out, out)
    rc, out = run(False)
    check('E16 whole-file scan finds legacy UUID', rc == 1 and 'BLOCK  E16' in out, out)
    forms = [('sql-forward', 'new.sql', bad), ('sql-reverse', 'new.sql', 'id uuid default uuid_generate_v4() primary key\n'), ('prisma', 'new.prisma', 'id String @id @default(uuid())\n'), ('drizzle-forward', 'new.ts', 'uuid().primaryKey().defaultRandom()\n'), ('drizzle-reverse', 'new.ts', 'uuid().defaultRandom().primaryKey()\n')]
    for name, path, body in forms:
        reset(); write(path, body); git('add', '.')
        rc, out = run()
        check('E16 added ' + name + ' blocked', rc == 1 and 'BLOCK  E16' in out, out)
    reset(); write('new.sql', 'id bigserial primary key\nid uuid primary key default uuidv7()\n'); git('add', '.')
    rc, out = run(); check('E16 integer and UUIDv7 allowed', rc == 0, out)
    reset()
    for path in ['migration-guide.md', 'unit.test.ts', 'unit.spec.ts', 'tests/schema.sql', 'fixtures/schema.sql', '__fixtures__/schema.sql', 'node_modules/schema.sql']:
        write(path, bad)
    git('add', '.')
    rc, out = run(); check('E16 markdown tests fixtures dependencies excluded', rc == 0, out)
    # Full mode shares the exclusions; remove the baseline debt first.
    write('legacy schema.sql', 'id bigserial primary key\n')
    rc, out = run(False); check('E16 full-mode exclusions', 'BLOCK  E16' not in out, out)
    reset(); write('partial.sql', 'id bigserial primary key\n'); git('add', '.'); write('partial.sql', bad)
    rc, out = run(); check('E16 unstaged UUID ignored', rc == 0, out)
    git('add', '.'); write('partial.sql', 'id bigserial primary key\n')
    rc, out = run(); check('E16 staged UUID blocked despite clean working tree', rc == 1 and 'BLOCK  E16' in out, out)
    reset(); git('mv', 'legacy schema.sql', 'renamed schema.sql')
    rc, out = run(); check('E16 pure legacy rename allowed', rc == 0, out)
    write('renamed schema.sql', bad + 'other_id uuid primary key default gen_random_uuid()\n'); git('add', '.')
    rc, out = run(); check('E16 new UUID in renamed file blocked', rc == 1 and 'BLOCK  E16' in out, out)
    money_body = 'amount FLOAT\n' + '-- unchanged schema context\n' * 20
    reset(); write('legacy-money.sql', money_body); git('add', '.'); git('commit', '-qm', 'legacy money')
    git('mv', 'legacy-money.sql', 'renamed-money.sql')
    rc, out = run(); check('existing rules keep legacy float rename allowed', rc == 0, out)
    write('renamed-money.sql', money_body + bad); git('add', '.')
    rc, out = run(); check('renamed float file still blocks added E16 only', rc == 1 and 'BLOCK  E16' in out and 'BLOCK  E3' not in out, out)
    reset(); git('update-index', '--add', '--cacheinfo', '160000,' + '1' * 40 + ',submodule')
    rc, out = run(); check('added gitlink without local commit object allowed', rc == 0, out)
    reset(); write('new.sql', bad); git('add', '.')
    wrappers = tmp / 'bin'; wrappers.mkdir()
    real_git = shutil.which('git')
    wrapper = wrappers / 'git'
    wrapper.write_text('#!/bin/sh\ncase "$*" in *-U0*) exit 2;; esac\nexec "' + real_git + '" "$@"\n')
    wrapper.chmod(0o755)
    old_path = env['PATH']; env['PATH'] = str(wrappers) + os.pathsep + old_path
    rc, out = run(); check('E16 staged diff read failure blocks loudly', rc == 2 and 'E16: cannot read staged diff' in out, out)
    for trigger, label, message in [('--name-status', 'index paths', 'staged paths'), ('show', 'staged blob', 'staged blob'), ('ls-files', 'index mode', 'index entry')]:
        wrapper.write_text('#!/bin/sh\ncase "$*" in *' + trigger + '*) exit 2;; esac\nexec "' + real_git + '" "$@"\n')
        rc, out = run(); check('E16 ' + label + ' lookup failure blocks loudly', rc == 2 and 'E16: cannot read ' + message in out, out)
    env['PATH'] = old_path
    helper = ROOT / 'integration-dates.py'
    if not helper.exists():
        check('I21 helper present', False)
    else:
        spec = importlib.util.spec_from_file_location('dates', helper)
        module = importlib.util.module_from_spec(spec); sys.dont_write_bytecode = True; spec.loader.exec_module(module)
        today = dt.date(2026, 9, 28)
        table = '## Quick lookup\n\n| Service | Critical | Last validated | Next check |\n|---|---|---|---|\n'
        cases = [
            ('missing Critical', '## Quick lookup\n| Service |\n|---|\n| Jev |\n', 'precondition unmet'),
            ('no yes row', table + '| Jev | no | | |\n', 'precondition unmet'),
            ('missing dates', table + '| Jev | yes | | |\n', 'missing or not ISO'),
            ('overdue', table + '| Jev | yes | 2026-08-01 | 2026-09-27 |\n', 'overdue'),
            ('non-ISO', table + '| Jev | yes | 20260901 | 2026-10-01 |\n', 'missing or not ISO'),
            ('invalid calendar', table + '| Jev | yes | 2026-02-30 | 2026-10-01 |\n', 'missing or not ISO'),
            ('past validated current next', table + '| Jev | yes | 2026-01-01 | 2026-10-01 |\n', None),
            ('due today', table + '| Jev | yes | 2026-09-01 | 2026-09-28 |\n', None),
            ('per-service Verified', table + '| TypeSafe Jev | yes | | |\n\n### TypeSafe Jev\n- **Verified:** 2026-09-18. Next check: 2026-10-18 (model).\n', None),
            ('per-service overdue', table + '| TypeSafe Jev | yes | | |\n\n### TypeSafe Jev\n- **Verified:** 2026-09-18. Next check: 2026-09-27.\n', 'overdue'),
            ('unrelated service cannot supply dates', table + '| Jev | yes | | |\n\n### Other\n- Verified: 2026-09-18. Next check: 2026-10-18.\n', 'missing or not ISO'),
        ]
        for name, text, expected in cases:
            issues = module.warnings(text, today)
            check('I21 ' + name, (not issues if expected is None else any(expected in issue for issue in issues)), str(issues))
        result = sp.run([sys.executable, str(helper), str(tmp / 'absent.md')], env=env, text=True, capture_output=True)
        check('I21 unreadable lookup warns', 'WARN   I21' in result.stdout and 'unreadable' in result.stdout, result.stdout)
        golden = tmp / '.agents/golden-rules'; golden.mkdir(parents=True)
        for name in ['doctrine-sweep.sh', 'doctrine-check.sh', 'integration-dates.py']:
            shutil.copy2(ROOT / name, golden / name)
        (golden / 'INTEGRATIONS-LOOKUP.md').write_text(table + '| Jev | no | | |\n')
        for name in ['one', 'two']:
            project = tmp / 'engineering hub/claude projects/group' / name
            (project / '.git').mkdir(parents=True)
            (project / 'README.md').write_text('fixture')
        result = sp.run(['bash', str(golden / 'doctrine-sweep.sh')], env=env, text=True, capture_output=True)
        reports = list((tmp / 'engineering hub/wiki/claude/doctrine-reports').glob('*.md'))
        report = reports[0].read_text() if reports else ''
        check('I21 sweep emits one global warning for two repos', result.returncode == 0 and report.count('WARN   I21') == 1 and '2 projects' in report, report)
print(f'{count - failed}/{count} passed; {failed} failed')
sys.exit(bool(failed))
