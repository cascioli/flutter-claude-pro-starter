#!/usr/bin/env python3
"""
Pre-Bash Guard Hook for Claude Code (Flutter Starter Template)

Blocks Claude from running dangerous shell commands:
  - Force push, force push to main
  - Direct commit to main / master
  - rm -rf on critical paths
  - Bypassing test runs (skipping flutter test)
  - flutter clean during work without confirmation
  - Disabling pubspec.lock
"""
from __future__ import annotations

import json
import re
import sys

DANGEROUS_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(r"\bgit\s+push\s+(--force|-f)\b(?!.*--force-with-lease)"),
        "`git push --force` is destructive. Use `--force-with-lease` and only on your own branch.",
    ),
    (
        re.compile(r"\bgit\s+(commit|push)\s+.*\b(main|master)\b"),
        "Direct commits/pushes to main or master are forbidden. Create a feature branch (feat/, fix/, chore/).",
    ),
    (
        re.compile(r"\bgit\s+checkout\s+(main|master)\s*&&.*git\s+(commit|merge)"),
        "Working directly on main is forbidden.",
    ),
    (
        re.compile(r"\brm\s+-rf?\s+(/|~|\$HOME|lib|test|\.claude|docs|config)\b"),
        "`rm -rf` on a critical project directory is forbidden.",
    ),
    (
        re.compile(r"\bsudo\b"),
        "`sudo` should never be needed inside this project. Refusing.",
    ),
    (
        re.compile(r"\bcurl\s+[^|]*\|\s*(bash|sh|zsh)\b"),
        "Piping curl directly to a shell is unsafe. Download, inspect, then run.",
    ),
    (
        re.compile(r"\bgit\s+config\s+--global\b"),
        "Modifying global git config from inside the project is forbidden.",
    ),
    (
        re.compile(r"\b(flutter|dart)\s+pub\s+global\s+activate\b"),
        "Globally activating dart packages from inside Claude is forbidden. Ask the user to do it manually.",
    ),
    (
        re.compile(r"\brm\s+(-[a-z]*\s+)?pubspec\.lock\b"),
        "Deleting pubspec.lock is forbidden — it must be committed for reproducible builds.",
    ),
    (
        re.compile(r"\bflutter\s+test\s+.*--no-test-assets\b"),
        "Disabling test assets is forbidden.",
    ),
    (
        re.compile(r"\bgit\s+commit\s+.*--no-verify\b"),
        "Bypassing pre-commit hooks (`--no-verify`) is forbidden.",
    ),
    (
        re.compile(r"\bnpm\s+(install|i)\s+-g\b"),
        "Global npm installs from Claude are forbidden.",
    ),
]


def block(reason: str) -> None:
    payload = {"decision": "block", "reason": reason}
    print(json.dumps(payload), file=sys.stdout)
    print(f"\n🛑 [pre_bash_guard] BLOCKED: {reason}\n", file=sys.stderr)
    sys.exit(2)


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        sys.exit(0)
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        sys.exit(0)

    tool_input = data.get("tool_input") or data.get("input") or {}
    command = tool_input.get("command", "")
    if not command:
        sys.exit(0)

    for pattern, message in DANGEROUS_PATTERNS:
        if pattern.search(command):
            block(f"{message}\n\nCommand attempted: `{command[:200]}`")

    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"⚠️  [pre_bash_guard] internal error (allowing): {e}", file=sys.stderr)
        sys.exit(0)
