---
name: check-security
description: "Audit the codebase for security issues: hardcoded secrets, missing certificate pinning, insecure storage, weak auth flows, exposed Firebase rules. Use before each release or when the user asks for a security review."
---

# Skill: check-security

You are performing a security audit. Be thorough, be paranoid, output a structured report.

## Step 1 — Scan for hardcoded secrets

Search the entire `lib/`, `test/`, `android/`, `ios/`, `web/` for:
- API keys (patterns: `AIza...`, `AKIA...`, `sk_live_...`, `sk_test_...`)
- JWT tokens (`eyJ...`)
- Service account JSONs (`-----BEGIN PRIVATE KEY`)
- `password = "..."`, `apiKey = "..."`, `token = "..."` in source

Use `grep -rE` patterns. Report file + line for every hit.

## Step 2 — Verify config separation

- `config/dev/`, `config/staging/`, `config/prod/` MUST be in `.gitignore`.
- Each must have a corresponding `.example.json` that IS committed (with placeholder values).
- `flutter run` must use `--dart-define-from-file` — verify Makefile and `codemagic.yaml`.

## Step 3 — Check storage

- `flutter_secure_storage` MUST be the only thing storing tokens, refresh tokens, biometric keys.
- `shared_preferences` is fine for non-sensitive UI state only.
- Search for `SharedPreferences.*token`, `SharedPreferences.*password`, `SharedPreferences.*secret` — flag any hit.

## Step 4 — Network security

- Verify `dio` (if present) has a certificate pinning interceptor configured for prod flavor.
- Verify `android/app/src/main/AndroidManifest.xml` does NOT have `usesCleartextTraffic="true"` for prod.
- Verify `ios/Runner/Info.plist` does NOT have `NSAllowsArbitraryLoads = true`.

## Step 5 — Auth flows

- Check that auth tokens are refreshed via interceptor, not manually re-stored on each call.
- Check there is no token logged via `logger` (search `logger\.\w+\(.*token`).
- Check that on logout, all secure storage keys are cleared.

## Step 6 — Backend rules

- If using Firebase: ensure `firestore.rules` and `storage.rules` exist and are restrictive (no `allow read, write: if true`).
- If using Supabase: check that RLS policies are documented in `docs/SUPABASE_RLS.md`.

## Step 7 — Build hardening

For prod builds:
- Verify obfuscation flags in `codemagic.yaml`: `--obfuscate --split-debug-info=...`
- Verify Android `minifyEnabled true` and `shrinkResources true` for release.
- Verify ProGuard rules exist if Firebase is used (`android/app/proguard-rules.pro`).

## Step 8 — Output

Produce a markdown report with sections matching the steps above. For each finding:
- Severity: 🔴 Critical / 🟠 High / 🟡 Medium / 🔵 Info
- Location: file:line
- Recommendation: concrete fix

End with a one-line verdict:
- ✅ READY FOR RELEASE (no critical/high issues)
- ⚠️ FIX BEFORE RELEASE (any critical/high)

Save the report to `docs/security_audit_<YYYY-MM-DD>.md`.

## Hard rules

- Do NOT auto-fix. Report only. The user decides what to fix and reviews the diff.
- Do NOT include actual secret values in the report — redact them.
