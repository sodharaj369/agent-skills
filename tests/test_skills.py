import csv
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
CATALOG = json.loads((ROOT / "skills-catalog.json").read_text(encoding="utf-8"))
QA = ROOT / "skills/qa-test-suite"


class PackageTests(unittest.TestCase):
    def test_version(self):
        version = (ROOT / "VERSION").read_text().strip()
        self.assertRegex(version, r"^\d+\.\d+\.\d+$")
        self.assertEqual(version, CATALOG["version"])
        self.assertIn("## " + version, (ROOT / "CHANGELOG.md").read_text(encoding="utf-8").splitlines())

    def test_catalog_and_links(self):
        expected = {p.parent.name for p in (ROOT / "skills").glob("*/SKILL.md")}
        self.assertEqual(sorted(expected), sorted(s["name"] for s in CATALOG["skills"]))
        for skill in CATALOG["skills"]:
            folder = ROOT / skill["path"]
            manifest = folder / "SKILL.md"
            content = manifest.read_text(encoding="utf-8")
            self.assertEqual(folder.name, skill["name"])
            self.assertIn("name: " + skill["name"], content.splitlines())
            self.assertTrue(skill["description"].strip())
            files = [p.relative_to(ROOT).as_posix() for p in folder.rglob("*")
                     if p.is_file() and "__pycache__" not in p.parts and p.suffix != ".pyc"]
            self.assertCountEqual(files, skill["files"])
            for link in re.findall(r"\]\(([^)]+)\)", content):
                if "://" not in link and not link.startswith("#"):
                    self.assertIn((Path(skill["path"]) / link.split("#")[0]).as_posix(), files)

    def test_csv(self):
        with (QA / "examples/payment-retry.csv").open(encoding="utf-8", newline="") as stream:
            header, *cases = csv.reader(stream)
        self.assertEqual(len(cases), 3)
        bad_priority = cases[0].copy()
        bad_priority[header.index("Priority")] = "P1"
        missing_title = cases[0].copy()
        missing_title[header.index("Title")] = ""
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "cases.csv"
            for rows, expected in [
                ([header, *cases], 0),
                ([header], 1),
                ([header[::-1], *cases], 1),
                ([header, cases[0][:-1]], 1),
                ([header, bad_priority], 1),
                ([header, missing_title], 1),
            ]:
                with path.open("w", encoding="utf-8-sig", newline="") as stream:
                    csv.writer(stream).writerows(rows)
                result = subprocess.run([sys.executable, QA / "scripts/validate_csv.py", path],
                                        capture_output=True, text=True)
                self.assertEqual(result.returncode, expected, result.stderr)


class InstallTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.project = Path(tmp.name) / "sample project"

    def install(self, root, tool="project", skill=QA.name):
        if os.name == "nt":
            cmd = ["pwsh", "-NoProfile", "-File", root / "install.ps1",
                   "-Skill", skill, "-Tool", tool, "-TargetDir", self.project]
        else:
            cmd = ["bash", root / "install.sh", "--skill", skill,
                   "--tool", tool, "--dir", self.project]
        return subprocess.run(cmd, capture_output=True, text=True, timeout=45)

    def test_standalone_qa_skills(self):
        for skill in CATALOG["skills"]:
            if skill["category"] != "QA & Testing":
                continue
            name = skill["name"]
            with self.subTest(skill=name):
                self.project = self.project.parent / name
                result = self.install(ROOT, skill=name)
                self.assertEqual(result.returncode, 0, result.stderr)
                for target in [".agents", ".claude", ".github"]:
                    base = self.project / target / "skills"
                    self.assertEqual(list(base.iterdir()), [base / name])
                    for item in skill["files"]:
                        relative = Path(item).relative_to(skill["path"])
                        installed = base / name / relative
                        self.assertEqual(installed.read_bytes(), (ROOT / item).read_bytes())

    def test_install_and_replace(self):
        for _ in range(2):
            result = self.install(ROOT)
            self.assertEqual(result.returncode, 0, result.stderr)
            for base in [".agents", ".claude", ".github"]:
                dest = self.project / base / "skills" / QA.name
                for source in QA.rglob("*"):
                    if source.is_file() and "__pycache__" not in source.parts:
                        self.assertEqual((dest / source.relative_to(QA)).read_bytes(), source.read_bytes())
                self.assertFalse((dest / "stale").exists())
                (dest / "stale").touch()

    def test_invalid_tool(self):
        self.assertNotEqual(self.install(ROOT, "typo").returncode, 0)
        self.assertFalse(self.project.exists())

    def test_failed_update_preserves_copy(self):
        root = self.project.parent / "source"
        folder = root / "skills" / QA.name
        folder.mkdir(parents=True)
        for name in ["install.sh", "install.ps1", "skills-catalog.json"]:
            shutil.copy(ROOT / name, root)
        (folder / "SKILL.md").touch()
        dest = self.project / ".agents" / "skills" / QA.name
        dest.mkdir(parents=True)
        (dest / "SKILL.md").write_text("previous")
        result = self.install(root)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Missing or empty SKILL.md", result.stderr)
        self.assertEqual((dest / "SKILL.md").read_text(), "previous")
        self.assertEqual(list(dest.parent.iterdir()), [dest])
