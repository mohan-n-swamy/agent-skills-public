import subprocess
import sys
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]


class SkillPackTests(unittest.TestCase):
    def test_skill_lint_passes_all_skills(self):
        proc = subprocess.run([sys.executable, str(REPO / "bin" / "skill-lint.py")], capture_output=True, text=True, check=True)
        self.assertIn("Audited ", proc.stdout)

    def test_core_flagship_skills_exist(self):
        for req in ("product-walk", "manuf-product-design", "manufacture", "five-step", "ponytail", "oss-publish", "lenses"):
            self.assertTrue((REPO / "skills" / req / "SKILL.md").is_file(), req)
