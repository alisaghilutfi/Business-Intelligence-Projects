# Business-Intelligence-Projects — repo rules

Global guardrails: ~/.claude/CLAUDE.md (source: private repo dev-environment).

## Project overview

BI portfolio monorepo. Power BI Desktop / PBIP reports across Finance, Ecommerce, Supply Chain, Healthcare, Competitor Sales, plus Excel and SQL projects.

### Repo structure

- HARNESS.md — workflow patterns, PBIP gotchas, session learnings. Read at session start.
- PROJECTS.md — repo-local implementation plan and completed waves.
- `.claude/agents/` — subagents (model-reviewer, pbir-reviewer, project-state-reviewer, session-recap-writer) and the project-reviewer role.
- `.claude/commands/` — project slash commands; `.claude/reviewer/` — launcher, guard hook and settings for the restricted reviewer session.
- `handoff/` — task files for the handoff trial (local, gitignored); only `_TEMPLATE.md` is tracked.
- `_template/` and `projects/_template/` — scaffolds used by `/new-project`.

### Projects

| Slug | Folder | Format | Status |
|---|---|---|---|
| `finance-analysis` | `projects/finance-analysis/` | PBIP ✓ | Registered |
| `competitor-sales` | `projects/competitor-sales/` | PBIP ✓ | Registered |
| `ecommerce-analysis` | `projects/ecommerce-analysis/` | PBIP ✓ | Registered |
| `healthcare-analysis` | `projects/healthcare-analysis/` | PBIP ✓ | Registered |
| `supply-chain` | `projects/supply-chain/` | PBIP ✓ | Registered |
| `excel-customer-churn` | `projects/excel-customer-churn/` | .xlsx | Registered |
| `sql-nashville-housing` | `projects/sql-nashville-housing/` | .sql | Registered |
| `sql-segmentation-cohorts` | `projects/sql-segmentation-cohorts/` | .sql | Registered |
| `retail-profitability` | `projects/retail-profitability/` | PBIP ✓ | In progress |

### Workflow

1. Before starting any project: read `projects/<name>/CLAUDE.md` and `state.md`
2. Run `model-reviewer` agent before any semantic model changes
3. Run `pbir-reviewer` agent before committing PBIR JSON edits (BOM, Entity+queryRef, theme)
4. Run `project-state-reviewer` to check state.md staleness across all active projects
5. Run `session-recap-writer` at end of session to update state.md and propose a commit
6. After any session: update `projects/<name>/state.md` with current status and blockers
7. Log design decisions in `projects/<name>/decisions.md` with date

### Project kickoff

Before starting any new project or major feature, work through the Analyst Mindset
Kickoff Checklist in `_template/CLAUDE.md`. It is pre-loaded into every project
scaffold created by `/new-project`.

Key discipline: answer "What decision does this analysis support?" in one sentence
before touching data, writing DAX, or building any visual.

Full framework: the global `analyst-mindset` skill (source: dev-environment
`claude/skills/analyst-mindset/`). `Analyst-Mindset-Framework.docx` in the repo root is
the original reference document.

### Git

- Branching: short-lived branches (`feat/<slug>-<topic>`, `fix/<slug>-<topic>`, `docs/…`, `chore/…`) → PR → `main`. No dev/test chain (no Fabric workspace sync). Never push directly to `main`.

### Task handoff (trial)

Applies only when the user points you to a task file in `handoff/`. Template: `handoff/_TEMPLATE.md`.

- ProjectPlanner (Claude Desktop) writes Spec; its only writes are in `handoff/`.
- FabricEngineer executes only a task with `Status: approved` or `changes`, and fills Execution.
- project-reviewer (`.claude/reviewer/start.ps1`) fills Review and never fixes anything.
- Only the user fills Approval and Decision, and merges the PR.
- Acceptance criteria are frozen at approval. Two review rounds at most, then the user decides.
- Work in this repo only. Do not read or change other repositories.

FabricEngineer: set `Status: executing`; branch from `main`; show the diff and wait for the
user before committing; stage named paths only; push the branch and open a PR, never merge it;
record branch and commit; set `Status: in-review`. Answer each finding with fixed or disputed.
Under "Deviations" and "Not done", write `none` rather than leaving them blank. Criteria marked
`by: user` are for the user to check.

---

## Tech stack

### MCP servers (Claude Code)

- `plugin:powerbi-authoring:powerbi-modeling-mcp` (local) — connects to the open Power BI Desktop instance; the write path for semantic model changes.
- The remote `plugin:fabric-skills` powerbi server is read-only and only for Fabric workspace models — not used in this repo.
- After MCP writes, save in Power BI Desktop (Ctrl+S) before reviewing git diff (the drift hook reminds you).

---

## Coding conventions

### Naming conventions

| Prefix | Artefact |
|---|---|
| `projects/<kebab-case>/` | Project folder — metadata (CLAUDE.md, state.md, decisions.md) and PBIP files (Desktop save path) co-located |

### DAX standards

- `VAR`/`RETURN` throughout — no single-expression measures over 2 tokens
- Copilot description on every measure
- Display folders: group by business domain
- Hide all raw/foreign-key columns from report view
- `_Measures` calculated table pattern for measure organisation

### Design system

Use the Lotusoftware design system skill at `.claude/skills/lotusoftware-dashboard-design/`.
Always load it before creating or editing any report page or visual.
Palette: `#197278` (teal primary), max 4 intentional colours.
Layout: powerbi.tips Layout Trifecta — left nav 200px, top header 56px, content zone.

### Known gotchas

- PBIP files and project metadata are co-located under `projects/<slug>/` — there is no separate `PowerBI_<Name>/` root.
- `.pbix` files are binary and cannot be diffed. Convert to PBIP before any model/report work.

---

## Common commands

`/new-project <slug>` -- scaffold projects/<slug>/ (CLAUDE.md, README.md, state.md, decisions.md, docs/validations/) from _template and add the project to the Projects table (project command).
`/session-start <slug>` -- read-only session-start report: current status, blockers, and next step for a project (project command).
`/end-session <slug>` -- trigger the session-recap-writer agent: updates state.md and decisions.md, then commits on a feature branch and pushes (project command).
`/validate <slug>` -- pre-commit checklist: Desktop-managed TMDL changes, BOM in staged PBIR JSON, powerbi-report-author validate (project command).
`/status` -- one-line summary per project from projects/<slug>/state.md: slug | status | blockers | next action (project command).

---

## Directories and files to avoid

- Do not commit `localSettings.json` or `unappliedChanges.json` — they are in `.gitignore`.
- `database.tmdl` and `model.tmdl` are required PBIP files: commit them when a project is added. Review modified ones before committing (the pre-commit hook warns, it does not block). Never hand-edit them.
