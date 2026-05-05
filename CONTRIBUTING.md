# Contributing to ClauDart Pro 🚀

Thank you for your interest in ClauDart Pro! This template is heavily opinionated and designed to maintain the highest quality standards. To ensure the project remains robust, secure, and consistent, we ask that you follow these guidelines.

## ⚖️ The Developer Certificate of Origin (DCO)

To protect the project and all its users from legal and patent issues, we enforce the **Developer Certificate of Origin (DCO)**. Since this project is released under the MIT license, we need your explicit declaration that you have the right to contribute your code.

You do not need to sign any physical documents or PDFs. **You just need to add a single line to your commits.**

Use the `-s` or `--signoff` flag when making a commit:

```bash
git commit -s -m "feat: add new authentication provider"
```

This will automatically append the following line to your commit message:
`Signed-off-by: Firstname Lastname <your.email@example.com>`

> ⚠️ **Warning:** Pull Requests containing commits without the `Signed-off-by` line will be automatically blocked by our CI system. Ensure that the email used for the commit matches the one on your GitHub account.

---

## 🏗️ Philosophy and Golden Rules

1. **Read the ADRs (Architecture Decision Records):** Before proposing an architectural change (e.g., changing state management, routing, or folder structure), read the `docs/adr/` folder. If you disagree with a choice, open an Issue to discuss it *before* writing code.
2. **No Cargo Culting:** We use a Feature-first approach. Do not introduce unnecessary abstraction layers (like strict Clean Architecture) unless they solve a concrete problem.
3. **Use Claude Code:** This project is built to work in symbiosis with Claude. Leverage the custom skills like `/new-feature` and `/new-screen` to maintain architectural consistency.

## 🛠️ Development Workflow

1. Fork the repository and clone your fork locally.
2. Create a branch for your feature or fix: `git checkout -b feat/my-awesome-feature`.
3. Run the local setup:
   ```bash
   make bootstrap
   
```
4. Write your code. **Remember that Lefthook is active**: it will prevent direct commits to `main`, verify conventional commits, and block you from committing secrets.

## ✅ Pull Request (PR) Requirements

Before opening a PR, ensure your code passes our Quality Gate. We do not accept PRs that break the build or lower the test coverage.

Run this command locally and make sure everything is green:
```bash
make check
```

Your PR must meet the following criteria:
* **Conventional Commits:** Commit messages must follow the specification (e.g., `feat: ...`, `fix: ...`, `docs: ...`).
* **Test Coverage:** Business logic (non-UI) code must maintain or exceed the 80% coverage threshold (see ADR-0006). Add your unit tests in `test/unit/`.
* **Golden Tests:** If you are modifying or adding components to the `design_system`, you must update or add the corresponding Golden Tests in `test/golden/`. Inline (hardcoded) styles are strictly forbidden.
* **No Secrets:** Ensure that `make secrets-scan` detects no anomalies.

## 💬 Code Review

The maintainer (or Claude Code during pre-review) will analyze your PR. Be prepared to iterate on your code. If your PR modifies Claude's rules (`CLAUDE.md` or the hooks), be prepared to rigorously justify the change.

Thank you for helping us make Flutter development faster and safer!
