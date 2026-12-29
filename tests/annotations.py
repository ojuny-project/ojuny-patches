#!/usr/bin/env python3
"""Reject @option annotations that sit inside a list literal.

The nix-settings-gui scanner binds a comment to the next assignment in the
same attribute set. It does not descend into a list of attribute sets, so an
annotation inside ``[ ... ]`` (including a ``lib.mkMerge`` argument) is dropped.
An attribute set wrapped by ``lib.mkIf`` outside a list is supported.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

VALUE_WRAPPER_RE = re.compile(
    r"^[^=\n]+=\s*(lib\.mk(?:Default|Force|Override|If)\b|config\.|osConfig\.|inputs\.)"
)


def annotated_assignment(lines, index):
    cursor = index + 1
    while cursor < len(lines):
        stripped = lines[cursor].strip()
        if not stripped or stripped.startswith(("#", "/*", "*")):
            cursor += 1
            continue
        break
    chunk = []
    while cursor < len(lines):
        chunk.append(lines[cursor])
        cursor += 1
        if ";" in chunk[-1]:
            break
    return "\n".join(chunk)


def wrapper_violations(text: str):
    lines = text.splitlines()
    for index, line in enumerate(lines):
        if re.search(r"(#|/\*)\s*@option\b", line):
            assignment = annotated_assignment(lines, index)
            if VALUE_WRAPPER_RE.search(assignment):
                yield index + 1


OPEN = {"[": "]", "{": "}", "(": ")"}
CLOSE = {value: key for key, value in OPEN.items()}


def comment_lines(text: str):
    """Yield (line_number, text, bracket_stack, inside_mkif) for every comment."""
    index = 0
    line = 1
    length = len(text)
    stack: list[str] = []
    brace_conditionals: list[bool] = []
    pending_mkif = False

    while index < length:
        char = text[index]

        if char == "#":
            start_line = line
            start = index + 1
            index = text.find("\n", start)
            if index == -1:
                index = length
            body = text[start:index]
            yield start_line, body, tuple(stack), any(brace_conditionals)
            continue

        if text.startswith("/*", index):
            start_line = line
            start = index + 2
            depth = 1
            index = start
            while index < length and depth:
                if text.startswith("/*", index):
                    depth += 1
                    index += 2
                elif text.startswith("*/", index):
                    depth -= 1
                    index += 2
                else:
                    if text[index] == "\n":
                        line += 1
                    index += 1
            body = text[start : index - 2]
            yield start_line, body, tuple(stack), any(brace_conditionals)
            continue

        if text.startswith("''", index):
            index += 2
            while index < length:
                if text.startswith("'''", index) or text.startswith("''$", index):
                    index += 3
                    continue
                if text.startswith("''", index):
                    index += 2
                    break
                if text[index] == "\n":
                    line += 1
                index += 1
            continue

        if char == '"':
            index += 1
            while index < length:
                if text[index] == "\\":
                    index += 2
                    continue
                if text[index] == '"':
                    index += 1
                    break
                if text[index] == "\n":
                    line += 1
                index += 1
            continue

        if (
            text.startswith("lib.mkIf", index)
            and (index == 0 or not re.match(r"[A-Za-z0-9_]", text[index - 1]))
            and (
                index + len("lib.mkIf") >= length
                or not re.match(r"[A-Za-z0-9_']", text[index + len("lib.mkIf")])
            )
        ):
            pending_mkif = True
            index += len("lib.mkIf")
            continue

        if char in OPEN:
            if char == "{":
                brace_conditionals.append(pending_mkif)
                pending_mkif = False
            stack.append(char)
            index += 1
            continue

        if char in CLOSE:
            if char == "}" and brace_conditionals:
                brace_conditionals.pop()
                pending_mkif = False
            if stack and stack[-1] == CLOSE[char]:
                stack.pop()
            index += 1
            continue

        if char == ";":
            pending_mkif = False

        if char == "\n":
            line += 1
        index += 1


def annotations_in_lists(text: str):
    for line, body, stack, _inside_mkif in comment_lines(text):
        for raw in body.splitlines():
            stripped = raw.strip()
            if stripped.startswith("@option") and "[" in stack:
                yield line


def annotations_in_conditionals(text: str):
    for line, body, _stack, inside_mkif in comment_lines(text):
        if not inside_mkif:
            continue
        for raw in body.splitlines():
            if raw.strip().startswith("@option"):
                yield line


def config_merge_violations(text: str):
    lines = text.splitlines()
    start = None
    indent = ""
    has_option = False
    for index, line in enumerate(lines):
        if start is None:
            match = re.match(r"^(\s*)config\s*=\s*\{\s*$", line)
            if match:
                start = index + 1
                indent = match.group(1)
                has_option = False
            continue
        if "@option" in line:
            has_option = True
        if re.match(rf"^{re.escape(indent)}\}}\s*//", line):
            if has_option:
                yield start
            start = None
        elif re.match(rf"^{re.escape(indent)}\}}\s*;", line):
            start = None


def main(argv: list[str]) -> int:
    root = Path(argv[1]) if len(argv) > 1 else Path(__file__).resolve().parent.parent / "modules" / "patches"
    if not root.is_dir():
        print(f"annotations: not a directory: {root}", file=sys.stderr)
        return 2

    violations = 0
    files = sorted(root.glob("*.nix"))
    for path in files:
        text = path.read_text(encoding="utf-8")
        for line in annotations_in_lists(text):
            print(f"{path}:{line}: @option inside a list literal")
            violations += 1
        for line in annotations_in_conditionals(text):
            print(f"{path}:{line}: @option inside a lib.mkIf conditional body")
            violations += 1
        for line in config_merge_violations(text):
            print(f"{path}:{line}: @option inside a config set merged with //")
            violations += 1
        for line in wrapper_violations(text):
            print(f"{path}:{line}: annotated option value starts with a wrapper or expression; keep a bare attr")
            violations += 1

    if violations:
        print(f"annotations: {violations} violation(s) in {len(files)} file(s)")
        return 1

    print(f"annotations: 0 violations in {len(files)} file(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
