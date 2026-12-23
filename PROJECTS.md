# Implementation Plan — Business-Intelligence-Projects

Tracks cross-repo wave deliverables. Repo-local items only; dev-environment items tracked in that repo's PROJECTS.md.

---

## Wave 3 — PBIP Git Hooks

| ID | Item | Status | Commit / PR |
|---|---|---|---|
| B5 | Deploy PBIP pre-commit hook to dev-environment | Complete | `9ffe10a` (dev-environment main) |
| E2 | Deploy PBIP pre-commit hook to Business-Intelligence-Projects | Complete | PR #9 → `d33d9a1` (chore/wave3-pbip-hook → main) |
| E2 fix | TMDL guard changed from block to warn; /validate aligned | Complete | PR #12 |

Wave 3 complete: 2026-11-10.

Hook guards: warns on modified `database.tmdl`/`model.tmdl` (added files pass), blocks `localSettings.json`/`unappliedChanges.json`, warns on BOM in Report JSON, blocks secrets (SP client secrets, SAS tokens, bearer tokens, plaintext passwords).

---

## Task handoff and guarded reviewer (trial)

| Item | Status | Commit / PR |
|---|---|---|
| `handoff/` task files, template and `project-reviewer` agent with guard hook | Complete | PR #21 |
| Tighter handoff check rules | Complete | PR #23 |
| First two trial tasks: README dashboard images; ecommerce model clean-up (measures to `_Measures`) | Complete | PR #22, PR #24 |

Trial in progress: small tasks skip the handoff. Task files stay local (gitignored); only the template is tracked.

---

## Repo housekeeping since Wave 3

| Item | Status | Commit / PR |
|---|---|---|
| retail-profitability scaffold, 4 report pages and 10 measures | Complete | PR #16, PR #17 |
| README scaffold added to all portfolio projects | Complete | PR #18 |
| Project paths fixed in docs; screenshots wired into READMEs | Complete | PR #19, #20 |

---

*Last updated: 2026-12-23*
