#!/usr/bin/env python3
"""
Post-Tool Format Hook for Claude Code (Flutter Starter Template)

After Claude edits a Dart file:
  1. Format it with `dart format`
  2. Run `dart analyze` on that single file
  3. Report issues back to Claude as additionalContext (so it sees and fixes them)

Non-blocking: even if analyze finds issues we don't reject the edit;
we surface the warnings so Claude self-corrects on the next turn.
"""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys


def emit(additional_context: str | None = None) -> None:
    if additional_context:
        payload = {
            "hookSpecificOutput": {
                "hookEventName": "PostToolUse",
                "additionalContext": additional_context,
            }
        }
        print(json.dumps(payload))
    sys.exit(0)


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        sys.exit(0)
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        sys.exit(0)

    tool_input = data.get("tool_input") or data.get("input") or {}
    file_path = (
        tool_input.get("file_path")
        or tool_input.get("path")
        or tool_input.get("filePath")
    )
    if not file_path or not file_path.endswith(".dart"):
        sys.exit(0)

    if not os.path.exists(file_path):
        sys.exit(0)

    # Skip generated files
    fname = os.path.basename(file_path)
    if fname.endswith(".g.dart") or fname.endswith(".freezed.dart") or fname.endswith(".gr.dart"):
        sys.exit(0)

    if not shutil.which("dart"):
        # Dart not installed in this environment, skip silently.
        sys.exit(0)

    messages: list[str] = []

    # 1. Format
    try:
        result = subprocess.run(
            ["dart", "format", file_path],
            capture_output=True, text=True, timeout=15,
        )
        if result.returncode != 0:
            messages.append(f"⚠️ dart format failed:\n{result.stderr.strip()}")
    except subprocess.TimeoutExpired:
        messages.append("⚠️ dart format timed out.")

    # 2. Analyze (just this file, fast)
    try:
        result = subprocess.run(
            ["dart", "analyze", file_path],
            capture_output=True, text=True, timeout=20,
        )
        if result.returncode != 0:
            output = (result.stdout + "\n" + result.stderr).strip()
            # Trim noise
            lines = [l for l in output.splitlines() if l.strip() and "Analyzing" not in l]
            messages.append(
                "⚠️ `dart analyze` reported issues in `" + file_path + "`:\n```\n"
                + "\n".join(lines[:30])
                + "\n```\nPlease fix these before continuing."
            )
    except subprocess.TimeoutExpired:
        pass  # analyzer is slow on first run, don't block

    if messages:
        emit("\n\n".join(messages))
    else:
        sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"⚠️  [post_tool_format] internal error (skipping): {e}", file=sys.stderr)
        sys.exit(0)
