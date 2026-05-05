#!/usr/bin/env python3
"""
Pre-Tool Guard Hook for Claude Code (Flutter Starter Template)

Blocks Claude from:
  1. Writing secrets in plaintext (API keys, tokens, passwords)
  2. Modifying protected architectural files without explicit approval
  3. Deleting or commenting out existing tests
  4. Using `print()` or `setState` patterns we forbid
  5. Hardcoding colors / spacing instead of design tokens

Reads JSON from stdin (Claude Code hook protocol).
Exit code 0 = allow. Exit code 2 = block (Claude sees the message).
"""
from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

PROTECTED_FILES = {
    "lib/app/app.dart",
    "lib/core/router/app_router.dart",
    "lib/core/config/app_config.dart",
    "analysis_options.yaml",
    "pubspec.yaml",
    "codemagic.yaml",
}

PROTECTED_DIRS = {
    ".claude/",
    "config/",  # secrets live here
}

# Patterns that look like secrets in plaintext.
# We keep these strict but pragmatic.
SECRET_PATTERNS = [
    # Generic API keys assigned to a string
    re.compile(r'''(?i)(api[_-]?key|apikey|secret|token|password|passwd)\s*[:=]\s*['"][A-Za-z0-9_\-]{16,}['"]'''),
    # AWS Access Keys
    re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    # Google API Keys
    re.compile(r"\bAIza[0-9A-Za-z_\-]{35}\b"),
    # Firebase service account snippets
    re.compile(r'"private_key"\s*:\s*"-----BEGIN'),
    # Generic JWT
    re.compile(r"\beyJ[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\.[A-Za-z0-9_\-]{10,}\b"),
    # Slack tokens
    re.compile(r"\bxox[baprs]-[A-Za-z0-9-]{10,}\b"),
    # Stripe keys
    re.compile(r"\b(sk|pk)_(test|live)_[A-Za-z0-9]{16,}\b"),
]

# Anti-patterns we actively forbid in lib/ code.
DART_ANTI_PATTERNS = [
    (re.compile(r"^\s*print\("), "Use the logger from `lib/core/logger/` instead of print()."),
    (re.compile(r"\bsetState\("), "New code must use Riverpod notifiers, not setState()."),
    # Inline color literals in feature/presentation code
    (re.compile(r"Color\(0x[0-9A-Fa-f]{8}\)"), "Use AppColors from `lib/design_system/tokens/colors.dart` instead of inline Color() literals."),
    # Magic spacing
    (re.compile(r"EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\b\d{2,}\b"), "Use AppSpacing tokens instead of magic numbers in EdgeInsets."),
    # Direct hex strings used as styles
    (re.compile(r"// ignore: [a-z_]+"), "Linter ignores require explicit user approval. Remove this and fix the underlying issue."),
]

TEST_REMOVAL_PATTERNS = [
    re.compile(r"^\s*//\s*(test|testWidgets|group)\(", re.MULTILINE),
    re.compile(r"/\*\s*test\(", re.MULTILINE),
]


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def block(reason: str) -> None:
    """Emit a structured block decision and exit."""
    payload = {
        "decision": "block",
        "reason": reason,
    }
    print(json.dumps(payload), file=sys.stdout)
    # Also write to stderr so the user sees it in the terminal
    print(f"\n🛑 [pre_tool_guard] BLOCKED: {reason}\n", file=sys.stderr)
    sys.exit(2)


def allow() -> None:
    sys.exit(0)


def read_stdin_json() -> dict:
    raw = sys.stdin.read().strip()
    if not raw:
        return {}
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return {}


def normalize_path(p: str) -> str:
    """Return path relative to the project root, using forward slashes."""
    try:
        rel = os.path.relpath(p, start=os.getcwd())
    except ValueError:
        rel = p
    return rel.replace("\\", "/")


# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------

def check_protected_file(rel_path: str) -> str | None:
    if rel_path in PROTECTED_FILES:
        return (
            f"`{rel_path}` is a protected architectural file. "
            "Ask the user explicitly before modifying it. "
            "If approved, the user can run with `--dangerously-skip-permissions` for that file or you can re-attempt after their confirmation in chat."
        )
    for prot_dir in PROTECTED_DIRS:
        if rel_path.startswith(prot_dir):
            return (
                f"`{rel_path}` is inside protected directory `{prot_dir}`. "
                "These files contain configuration / secrets / Claude tooling and require explicit user approval to modify."
            )
    return None


def check_secrets(content: str) -> str | None:
    for pattern in SECRET_PATTERNS:
        m = pattern.search(content)
        if m:
            snippet = m.group(0)[:60]
            return (
                f"Detected what looks like a secret in the file content: `{snippet}...`\n"
                "Secrets must NEVER be committed. Move it to `config/<flavor>/app_config.json` "
                "(gitignored) and read it via AppConfig at runtime."
            )
    return None


def check_dart_anti_patterns(rel_path: str, content: str) -> str | None:
    # Only enforce on Dart files inside lib/ (not test/, not generated, not main_*.dart bootstrap)
    if not rel_path.endswith(".dart"):
        return None
    if not rel_path.startswith("lib/"):
        return None
    if rel_path.endswith(".g.dart") or rel_path.endswith(".freezed.dart") or rel_path.endswith(".gr.dart"):
        return None
    # main_<flavor>.dart is allowed to use print() during bootstrap if needed
    fname = os.path.basename(rel_path)
    is_main_bootstrap = fname.startswith("main_") or fname == "main.dart"

    for pattern, message in DART_ANTI_PATTERNS:
        if is_main_bootstrap and "print(" in pattern.pattern:
            continue
        if pattern.search(content):
            return f"Forbidden pattern in `{rel_path}`: {message}"
    return None


def check_test_removal(rel_path: str, content: str) -> str | None:
    if not rel_path.startswith("test/") and not rel_path.startswith("integration_test/"):
        return None
    for pattern in TEST_REMOVAL_PATTERNS:
        if pattern.search(content):
            return (
                f"You appear to be commenting out a test in `{rel_path}`. "
                "Tests must NEVER be silenced. Either fix the test or fix the underlying code."
            )
    return None


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main() -> None:
    data = read_stdin_json()
    tool_name = data.get("tool_name") or data.get("tool", "")
    tool_input = data.get("tool_input") or data.get("input") or {}

    file_path = (
        tool_input.get("file_path")
        or tool_input.get("path")
        or tool_input.get("filePath")
    )
    if not file_path:
        # Nothing to inspect — let it through.
        allow()

    rel_path = normalize_path(file_path)

    # 1. Protected file check (always applies, even before we look at content)
    reason = check_protected_file(rel_path)
    if reason:
        block(reason)

    # 2. Content-based checks
    content = (
        tool_input.get("content")
        or tool_input.get("new_str")
        or tool_input.get("file_text")
        or ""
    )
    # MultiEdit: edits is a list of {old_str, new_str}
    if not content and "edits" in tool_input and isinstance(tool_input["edits"], list):
        content = "\n".join(
            (e.get("new_string") or e.get("new_str") or "") for e in tool_input["edits"]
        )

    if content:
        for check in (check_secrets, lambda c: check_dart_anti_patterns(rel_path, c), lambda c: check_test_removal(rel_path, c)):
            reason = check(content)
            if reason:
                block(reason)

    allow()


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        # Fail-open with a warning rather than blocking Claude on hook bugs.
        print(f"⚠️  [pre_tool_guard] internal error (allowing): {e}", file=sys.stderr)
        sys.exit(0)
