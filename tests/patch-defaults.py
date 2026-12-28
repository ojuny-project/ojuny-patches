#!/usr/bin/env python3
"""Reject patch modules that enable themselves by default.

Every patch must keep its top-level ``ojuny.patch.<id>.enable`` at ``false``.
Patching stays opt-in through the Patches page or the host configuration, so a
new patch cannot silently change a default install.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ASSIGNMENT = re.compile(
    r"^\s*(?:config\.)?ojuny\.patch\.([A-Za-z0-9_-]+)\.enable\s*=\s*([^;]+);"
)


def main(argv: list[str]) -> int:
    root = Path(argv[1]) if len(argv) > 1 else Path("modules/patches")
    if not root.is_dir():
        print(f"patch-defaults: not a directory: {root}", file=sys.stderr)
        return 2

    failures: list[str] = []
    checked = 0

    for path in sorted(root.glob("patch-*.nix")):
        assignment = None
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            match = ASSIGNMENT.match(line)
            if not match:
                continue
            value = match.group(2).strip()
            if value.startswith(("lib.mkEnableOption", "lib.mkOption")):
                continue
            assignment = (number, match.group(1), value)
            break

        if assignment is None:
            continue

        checked += 1
        number, name, value = assignment
        normalized = re.sub(r"^lib\.(?:mkDefault|mkForce)\s+", "", value).strip()
        if normalized != "false":
            failures.append(f"{path}:{number}: {name}.enable = {value}")

    if failures:
        for failure in failures:
            print(f"patch-defaults: {failure} is not false", file=sys.stderr)
        return 1

    print(f"patch-defaults: {checked} patch modules default to disabled")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
