#!/usr/bin/env python3
"""
Stop Hook for Claude Code (Flutter Starter Template)

When Claude thinks it has finished, this hook injects a final checklist
reminder so it can self-verify before handing back to the user.
Non-blocking; only adds context.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys


CHECKLIST = """
✅ Pre-handoff checklist (verify before declaring done):

1. Did I add/update tests for the new logic? (`/run-tests` to verify)
2. Are all strings shown to users translated via `slang` (no hardcoded strings)?
3. Are all colors/spacings from design tokens (no inline literals)?
4. Did I add a `///` dartdoc to every new public class/function?
5. If I added a feature: is it responsive (mobile/tablet/desktop)?
6. Did I update `docs/adr/` if I made an architectural decision?
7. Is my work on a feature branch (not main)?

If any of these is NO, fix it now.
"""


def main() -> None:
    raw = sys.stdin.read().strip()
    # We don't need the input; this is purely a reminder.

    # Detect git branch — warn loudly if on main/master
    branch_warning = ""
    try:
        result = subprocess.run(
            ["git", "rev-parse", "--abbrev-ref", "HEAD"],
            capture_output=True, text=True, timeout=3,
        )
        branch = result.stdout.strip()
        if branch in ("main", "master"):
            branch_warning = (
                f"\n\n🚨 You are on branch `{branch}`. "
                "All work must be on a feature branch. "
                "Run `git checkout -b feat/<short-desc>` and move your changes there."
            )
    except Exception:
        pass

    payload = {
        "hookSpecificOutput": {
            "hookEventName": "Stop",
            "additionalContext": CHECKLIST + branch_warning,
        }
    }
    print(json.dumps(payload))
    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"⚠️  [stop_summary] internal error: {e}", file=sys.stderr)
        sys.exit(0)
