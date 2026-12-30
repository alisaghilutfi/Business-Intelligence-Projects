# Power BI Desktop (PBIP) — Harness Reference

This document captures the workflow, tooling, and hard-won lessons for building Power BI reports with PBIP and the Desktop Bridge. Read it at the start of any session before making decisions about architecture or tooling.

---

## The Three-Role Workflow (trial)

```
ProjectPlanner              FabricEngineer                 project-reviewer
(Claude Desktop)            (Claude Code, VS Code)         (separate, restricted session)
─────────────────────       ─────────────────────────      ─────────────────────────────
Writes the task spec        Executes an approved task      Checks each acceptance criterion
and acceptance criteria     on a branch, opens a PR        with its own evidence
Writes only in handoff/     PBIR edits, TMDL writes,       Fixes nothing; read-only commands
Never executes              git; never merges              plus edits inside handoff/
```

The repo owner approves the spec, does the criteria marked `by: user`, decides, and merges. The handoff is one task file per task in `handoff/` (template `handoff/_TEMPLATE.md`; task files are local and gitignored). Acceptance criteria are frozen at approval and a task gets two review rounds at most. Small tasks skip the handoff: a branch and a PR are enough. The subagents in `.claude/agents/` (model-reviewer, pbir-reviewer, project-state-reviewer, session-recap-writer) are helpers that FabricEngineer or the owner call, not one of the three roles. The rules are in the root `CLAUDE.md` ("Task handoff").

**ProjectPlanner** is the design brain. It reads context files, reviews DAX, proposes PBIR architecture, and writes the task spec. Its only writes are task files in `handoff/`.

**FabricEngineer** is the execution arm. It implements the approved spec — editing PBIR JSON, writing TMDL via the Desktop Bridge, managing Git. It does not make architectural decisions without prior ProjectPlanner input, and it does not merge.

**project-reviewer** is launched with `.claude/reviewer/start.ps1` as its own session. A guard hook blocks everything except a short list of read-only commands and edits inside `handoff/`.

**Context files:** each project maintains its own `CLAUDE.md`, `state.md`, and `decisions.md` under `projects/<slug>/`. These are the ground truth for project status and design decisions.

**Desktop Bridge is the execution boundary.** Desktop renders what the Bridge writes. Any PBIR or TMDL change flows through the Bridge and is reflected on the next Desktop reload.

---

## Session Protocols

### Pre-session (ProjectPlanner)

```
1. Read HARNESS.md
2. Read projects/<slug>/state.md
3. State current status in one sentence
4. Confirm the next step before producing any plan
```

### Start-of-session (FabricEngineer)

For a handoff task, work from the task file: execute only a task with `Status: approved` or `changes`.

```
1. Read HARNESS.md
2. Read projects/<slug>/CLAUDE.md
3. Read projects/<slug>/state.md
4. State current status in one sentence
5. Confirm the next step before executing anything
```

`/session-start <slug>` runs this read-only checklist and reports status, blockers, and next step.

### End-of-session (FabricEngineer)

```
1. Update projects/<slug>/state.md
   - Current status
   - Blockers
   - Next step
2. git add + commit to feature branch
3. Open PR to main
```

`/end-session <slug>` triggers session-recap-writer to update state.md and propose the commit. Run `/validate <slug>` before committing.

For a handoff task, FabricEngineer also fills the Execution section of the task file, sets `Status: in-review`, and stops; the reviewer and the owner take it from there.

---

### /goal pattern (long sessions)

For sessions involving multi-step operations or a turn limit, declare the goal at the start:

```
/goal: <what we are trying to complete this session>
```

Then follow this discipline throughout the session:

- After each major step, state the remaining steps explicitly.
- If blocked mid-session, report:
  `BLOCKED: <reason> — options: <A | B>`
- At a natural break or approaching the turn limit, report:
  `CHECKPOINT: completed <X>, remaining <Y>, next session starts at <Z>`

This prevents silent drift in long sessions where the original goal gets lost across many turns.

---

## Git Branch Strategy

- Short-lived branches → PR → `main` (no dev/test chain)
- Branch naming: `feat/<slug>-<topic>`, `fix/<slug>-<topic>`, `docs/<topic>` or `chore/<topic>`, e.g. `fix/competitor-sales-geography-relationship`
- `protect-main` ruleset active: Restrict deletions, Block force pushes, Require PR (0 approvals, bypass: alisaghilutfi)
- Never push directly to `main`

---

## MCP & Plugins Configuration

| Plugin | Scope | Notes |
|---|---|---|
| `pbi-desktop@power-bi-agentic-development` | Project | Installed here; disabled in Fabric-Apps-Projects — enable here |
| `pbip@power-bi-agentic-development` | Project | Installed at project scope |
| `powerbi-modeling-mcp` | Both | npx auto-latest; read-write in both ProjectPlanner (Desktop) and FabricEngineer (plugin) |
| Desktop Bridge CLI | FabricEngineer | `@microsoft/powerbi-desktop-bridge-cli` — must open `.pbip` not `.pbix` |

`analyst-mindset` is a global skill (`~/.claude/skills/`, source dev-environment `claude/skills/`); AI-readiness guidance comes from the `fabric-skills` plugin.

`report-standards-tests` is a project skill (`.claude/skills/`), an unmodified copy from pugliabi/dicarlo-skill-pack pinned at commit `7d9d8e0ee50922dea0dcb453849f56ddc1b7bddd`; during the trial it only reports and never blocks.

- **Deny rules** (`.claude/settings.json`, `permissions.deny`): blocks edits to Desktop-managed auto-date TMDL tables (`LocalDateTable_*`, `DateTableTemplate_*`), `diagramLayout.json`, and `.pbix` binaries; blocks `git push origin main`, `git push --force`, and all `git push -f` variants. These rules govern Claude Code's built-in Edit/Write/Bash tools only — they do not apply to Bash subprocesses or your own terminal. Source: `dev-environment/templates/pbip/settings.fragment.json`.

---

## Report Design Workflow

### Phase 1: Open report via PBIP

Always open the `.pbip` file — never `.pbix` or `definition.pbir` directly.

```
File > Open > projects/<slug>/<Name>.pbip
```

### Phase 2: Verify Bridge connection

```bash
powerbi-desktop status
# reportDir must not be null
```

If `reportDir` is null, Desktop has a `.pbix` open or no file is open. Close and reopen the `.pbip`.

### Phase 3: Design brief first

Save brief to `projects/<slug>/docs/design-brief-<report>.md`. Wait for approval before implementing.

### Phase 4: Implement page by page

```
validate → reload → screenshot → adjust → next page
```

### Phase 5: Cleanup before commit

```bash
git diff -- "projects/<slug>/*.SemanticModel/definition/database.tmdl" "projects/<slug>/*.SemanticModel/definition/model.tmdl"
# Unintended Desktop change: discard it
git restore -- "projects/<slug>/*.SemanticModel/definition/model.tmdl"
```

Desktop can rewrite database.tmdl and model.tmdl on save. Both are required PBIP files. Review the diff: keep intended changes (a table was added, the compatibility level changed) and restore the rest. The pre-commit hook warns on modified copies and does not block; /validate reports the same.
Before committing, run the git diff line against one real project to confirm the pathspec resolves (no output is fine, an error is not).

---

## PBIR Rules

**BOM rule — never use PowerShell `Set-Content`/`Out-File` for PBIR JSON**

PowerShell 5.1 `Set-Content -Encoding UTF8` and `Out-File -Encoding UTF8` silently prepend a UTF-8 BOM (`\xef\xbb\xbf`). PBIR JSON files must be BOM-free; any BOM causes Desktop to reject the file.

Use Python (`pathlib.Path.write_text(..., encoding='utf-8')` — no BOM) or the dedicated Edit/Write tools. After any PBIR JSON edit via PowerShell or any Windows tool that writes UTF-8-with-BOM, run a BOM strip pass before committing:

```python
import pathlib

report_dir = pathlib.Path(r"<path>\<Project>.Report")
fixed = []
for f in report_dir.rglob("*.json"):
    content = f.read_bytes()
    if content.startswith(b'\xef\xbb\xbf'):
        f.write_bytes(content[3:])
        fixed.append(f.name)
print(f"Fixed {len(fixed)} files:", fixed)
```

---

**Table rename rule — replace BOTH `"Entity"` AND `"queryRef"` after any table rename**

PBIR visual JSON contains two separate table name references:
1. `"Entity"` — the table name inside `SourceRef` objects
2. `"queryRef"` — a dot-separated string of the form `"TableName.ColumnOrMeasureName"` used to bind query projection results back to visual fields

Desktop resolves `queryRef` at render time. A stale prefix (e.g. `"hospital_discharges.facility_name"`) fails to match the renamed model object even when the corresponding `"Entity"` is correct, causing a visual data error.

Any PBIR fix script must replace BOTH `"Entity"` AND `"queryRef"` prefixes in a single pass. Search for old table name strings without anchoring to `"Entity":` to catch all occurrences. Example Python snippet (combine with BOM strip):

```python
replacements = {
    '"hospital_discharges.': '"fact_Hospital_Discharges.',
    '"surgical_program_size_summary.': '"dim_Surgical_Program.',
}
for f in report_dir.rglob("*.json"):
    content = f.read_bytes().lstrip(b'\xef\xbb\xbf').decode('utf-8')
    for old, new in replacements.items():
        content = content.replace(old, new)
    f.write_bytes(content.encode('utf-8'))
```

---

## Known Gotchas

| Trigger | Consequence — what to do instead |
|---|---|
| `diagramLayout.json` edited manually | Desktop regenerates and overwrites it on next save — never hand-edit |
| `DateTableTemplate_*` or `LocalDateTable_*` TMDL edited | Desktop-managed auto date tables; edits are silently overwritten |
| `.pbix` open in Desktop -> Bridge `reportDir: null` | Must open `.pbip` file, not `.pbix` or `definition.pbir` |

---

## Naming Conventions

- **Monorepo structure:** `projects/<slug>/` contains `CLAUDE.md` + `state.md` + `decisions.md` + `docs/` + PBIP files
- **Table and column names:** Title Case — no `gold_` prefix, no `snake_case`
- **Report prefix:** `rpt_`; **semantic model prefix:** `sm_` (consistent with Fabric-Analytics-Projects)
- **Project slugs:** lowercase-hyphenated e.g. `competitor-sales`, `supply-chain`

---

## Implementation Log

### Wave 3 — PBIP Git Hooks (complete 2026-11-10)

Pre-commit hook deployed at `.githooks/pre-commit` via PR #9 (`d33d9a1`).

Guards active:
- Warns (non-blocking) on modified `database.tmdl` / `model.tmdl`; added files pass
- Blocks `localSettings.json` / `unappliedChanges.json` (machine-local state)
- Warns (non-blocking) on UTF-8 BOM in `.Report/*.json` files
- Blocks Azure SP client secrets, SAS tokens, bearer tokens, plaintext passwords

Changed 2026-11-11 (template 164bd2d, PR #12): the original hard block stopped a new project's first commit.

Hook uses `$SECRET_PAT` variable pattern (single-line grep) — avoids broken `\` continuation in POSIX sh.

### Task handoff and guarded reviewer (trial, 2026-12-23)

Task files in `handoff/` and the restricted `project-reviewer` session (`.claude/reviewer/`) added via PR #21; check rules tightened in PR #23. First trial tasks: PR #22 (README images) and PR #24 (ecommerce model clean-up).

---

*Last updated: 2026-12-23*
