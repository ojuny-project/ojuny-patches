#!/usr/bin/env python3
"""Exercise the repository checks that the coverage inventory marks compiler-builder."""

from __future__ import annotations

import contextlib
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TESTS = ROOT / "tests"
PATCHES = ROOT / "modules" / "patches"
FLAKE = (ROOT / "flake.nix").read_text(encoding="utf-8")


def run(path: Path, *arguments: object) -> subprocess.CompletedProcess:
    environment = dict(os.environ)
    environment.pop("PYTHONPATH", None)
    return subprocess.run(
        [sys.executable, str(path), *map(str, arguments)],
        cwd=ROOT,
        text=True,
        capture_output=True,
        env=environment,
    )


@contextlib.contextmanager
def writable_copy():
    with tempfile.TemporaryDirectory() as directory:
        work = Path(directory) / "work"
        shutil.copytree(
            ROOT,
            work,
            symlinks=True,
            ignore=shutil.ignore_patterns(".git", "result", "result-*", "__pycache__"),
        )
        for path in work.rglob("*"):
            path.chmod(0o755 if path.is_dir() else 0o644)
        yield work


class CompilerBuilderTests(unittest.TestCase):
    # INVENTORY: patch-ojuny-agent.1.28
    def test_embedded_cli_compiles_through_the_flake_check(self):
        result = run(TESTS / "embedded-python.py", PATCHES / "patch-ojuny-agent.nix")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("check-embedded-python", FLAKE)
        self.assertIn("tests/embedded-python.py", FLAKE)
        self.assertIn("patch-ojuny-agent.nix", FLAKE)

    # INVENTORY: flake.2.1
    def test_annotations_check_scans_the_patch_modules(self):
        result = run(TESTS / "annotations.py", PATCHES)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("check-patch-annotations", FLAKE)
        self.assertIn("tests/annotations.py", FLAKE)
        self.assertIn("modules/patches", FLAKE)

    # INVENTORY: flake.3.1
    def test_embedded_python_check_targets_the_agent_patch(self):
        result = run(TESTS / "embedded-python.py", PATCHES / "patch-ojuny-agent.nix")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("check-embedded-python", FLAKE)
        self.assertIn("patch-ojuny-agent.nix", FLAKE)

    # INVENTORY: flake.4.1
    def test_option_scan_check_targets_the_agent_patch(self):
        result = run(TESTS / "option-scan.py", PATCHES / "patch-ojuny-agent.nix")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("check-option-scan", FLAKE)
        self.assertIn("tests/option-scan.py", FLAKE)
        self.assertIn("patch-ojuny-agent.nix", FLAKE)

    # INVENTORY: flake.5.1
    def test_nixshell_aliases_check_targets_the_nixshell_patch(self):
        result = run(TESTS / "nixshell-aliases.py", PATCHES / "patch-nixshell.nix")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("check-nixshell-aliases", FLAKE)
        self.assertIn("tests/nixshell-aliases.py", FLAKE)
        self.assertIn("patch-nixshell.nix", FLAKE)

    # INVENTORY: flake.6.1
    def test_catalogue_check_regenerates_a_writable_copy_and_diffs(self):
        with writable_copy() as work:
            result = run(work / "scripts" / "gen-catalogue.py")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(
                (work / "CATALOGUE.md").read_text(encoding="utf-8"),
                (ROOT / "CATALOGUE.md").read_text(encoding="utf-8"),
            )
        self.assertIn("cp -r ${source} work", FLAKE)
        self.assertIn("chmod -R u+w work", FLAKE)
        self.assertIn("python3 scripts/gen-catalogue.py", FLAKE)
        self.assertIn("diff -u ${source}/CATALOGUE.md CATALOGUE.md", FLAKE)

    # INVENTORY: flake.6.4
    def test_catalogue_check_passes_on_the_checked_in_tree(self):
        with writable_copy() as work:
            result = run(work / "scripts" / "gen-catalogue.py")
            self.assertEqual(result.returncode, 0, result.stderr)
            regenerated = (work / "CATALOGUE.md").read_text(encoding="utf-8")
        self.assertEqual(
            regenerated, (ROOT / "CATALOGUE.md").read_text(encoding="utf-8")
        )
        self.assertIn("check-patch-catalogue", FLAKE)


if __name__ == "__main__":
    unittest.main()
