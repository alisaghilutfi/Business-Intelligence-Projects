# Business Intelligence Projects

A BI-layer monorepo of Power BI, Excel, and SQL portfolio projects. All Power BI projects are in PBIP format with clean semantic models, Lotusoftware design system, and AI-ready measure libraries.

## Agentic Workflow

Larger tasks use a **three-role workflow** built on Claude. It is a trial. Small tasks (a typo, a one-line fix) skip it and go straight to a branch and a PR.

```mermaid
flowchart TD
    PP["ProjectPlanner<br/>Claude Desktop"] -->|writes spec and<br/>acceptance criteria| TF[("Task file<br/>handoff/T-nnn")]
    O(["Repo owner"]) -->|approves spec| TF
    TF -->|status: approved| FE["FabricEngineer<br/>Claude Code in VS Code"]
    FE -->|branch, edits, PR<br/>fills Execution| TF
    FE --> PR[(Pull request)]
    TF -->|status: in-review| RV["project-reviewer<br/>restricted Claude Code session"]
    RV -->|checks each criterion<br/>fixes nothing| TF
    O -->|by: user checks,<br/>decision, merge| PR
```

| Role | Where it runs | What it does |
|---|---|---|
| **ProjectPlanner** | Claude Desktop | Writes the task spec and acceptance criteria. Its only writes are in `handoff/`. |
| **FabricEngineer** | Claude Code in VS Code | Executes an approved task on a branch, shows the diff before committing, pushes, opens a PR, and records the result in the task file. Never merges. |
| **project-reviewer** | Separate, restricted Claude Code session (`.claude/reviewer/start.ps1`) | Checks each acceptance criterion with its own evidence and fills the Review section. It fixes nothing; a guard hook limits it to read-only commands and edits inside `handoff/`. |

The repo owner approves the spec, does the checks marked `by: user`, decides, and merges the PR. Acceptance criteria are frozen once the spec is approved, and a task gets two review rounds at most before the owner decides.

**Handoff.** Each task is one file in `handoff/` (template: `handoff/_TEMPLATE.md`) carrying the spec, approval, execution notes, review and decision. Task files are local and gitignored because this repo is public; only the template is tracked.

**Subagents are helpers, not roles.** FabricEngineer and the owner call them during a session:

| Subagent | Purpose |
|---|---|
| `model-reviewer` | Audits a `.SemanticModel/` folder against star-schema, naming, DAX and hygiene standards. Run before model changes. |
| `pbir-reviewer` | Read-only review of PBIR JSON (BOM, `Entity` and `queryRef` consistency, theme reference). Run before committing report edits. |
| `project-state-reviewer` | Flags stale `state.md` and `decisions.md` files across projects. |
| `session-recap-writer` | Updates `state.md` at the end of a session and proposes a commit. |

Slash commands (`/new-project`, `/session-start`, `/end-session`, `/validate`, `/status`) and the Lotusoftware design system skill live under `.claude/`.

## Projects

| Project | Format | Domain | Tables |
|---|---|---|---|
| [Finance Analysis](projects/finance-analysis/) | PBIP ✓ | Personal finance / banking | `fact_Transactions`, `dim_Customer`, `dim_Date` |
| [Competitor Sales](projects/competitor-sales/) | PBIP ✓ | Retail sales / market share | `fact_Sales`, `dim_Product`, `dim_Geography`, `dim_Manufacturer`, `dim_Date` |
| [Ecommerce Analysis](projects/ecommerce-analysis/) | PBIP ✓ | E-commerce / customer LTV | `fact_Sales`, `fact_Invoice_Totals`, `fact_Market_Baskets`, `dim_Customer`, `dim_Product`, `dim_State_Mapping`, `dim_Date` |
| [Supply Chain](projects/supply-chain/) | PBIP ✓ | Make vs. buy / cost avoidance | `fact_Quotes`, `fact_Mfg_Estimates`, `dim_Product`, `dim_Yield_Rate` |
| [Healthcare Analysis](projects/healthcare-analysis/) | PBIP ✓ | Hospital discharges / LOS | `fact_Hospital_Discharges`, `dim_Surgical_Program` |
| [Retail Profitability](projects/retail-profitability/) | PBIP ✓ | Retail margin / discount analysis | `fct_OrderLines`, `dim_Customer`, `dim_Product`, `dim_Geography`, `dim_Date`, `dim_ShipMode` |
| [Customer Churn](projects/excel-customer-churn/) | Excel | Churn prediction | — |
| [Nashville Housing](projects/sql-nashville-housing/) | SQL | Data cleaning | — |
| [Segmentation & Cohorts](projects/sql-segmentation-cohorts/) | SQL | Customer analytics | — |

## Semantic Model Standards

All Power BI semantic models follow these standards:

- **Star schema** — `fact_` (plural) and `dim_` (singular) naming
- **Hidden columns** — all FK, ID, and operational columns hidden from report view
- **DAX** — `VAR`/`RETURN` on all compound measures, display folders, Copilot descriptions on every measure
- **Table descriptions** — grain, source, and key limitations on every table
- **Design system** — Lotusoftware Layout Trifecta, `#197278` teal palette, max 4 intentional colours

## Repo Structure

```
.claude/
  agents/                         ← model-reviewer, pbir-reviewer, project-state-reviewer,
                                    session-recap-writer, project-reviewer
  commands/                       ← /new-project, /session-start, /end-session, /validate, /status
  hooks/                          ← session-start and post-MCP-write hooks
  reviewer/                       ← start script, guard hook and settings for the restricted reviewer session
  skills/lotusoftware-dashboard-design/  ← design system (auto-loaded)
  settings.json                   ← tool permissions

handoff/
  _TEMPLATE.md                    ← task file template (task files are local, gitignored)

_template/                        ← scaffold templates for new projects
  CLAUDE.md                       ← project context template (includes Analyst Mindset checklist)
  state.md
  decisions.md
projects/_template/README.md      ← project README template

projects/<slug>/                  ← per-project folder (metadata + PBIP files co-located)
  CLAUDE.md                       ← goal, metrics, grain, stakeholders
  README.md                       ← project overview (human-readable, GitHub-friendly)
  state.md                        ← current status and blockers
  decisions.md                    ← dated design decision log
  <Name>.pbip                     ← PBIP project file
  <Name>.Report/                  ← PBIR report definition
  <Name>.SemanticModel/           ← TMDL semantic model definition

Analyst-Mindset-Framework.docx    ← project kickoff framework (Jon Christiansen, 27 episodes)
HARNESS.md                        ← hard-won PBIR/TMDL/MCP gotchas
```

## Key Learnings

Hard-won lessons from this repo are logged in [`HARNESS.md`](HARNESS.md). Highlights:

- PBIR JSON table renames require updates to both `"Entity"` values **and** `"queryRef"` dot-prefix strings
- filesystem MCP writes UTF-8 BOM on Windows — always strip with Python after any `.Report/` JSON edit
- TMDL partition names, `PBI_QueryOrder`, `diagramLayout.json` nodeIndex keys, and annotation embedded JSON all carry table names and must be updated after renames

## Tools & MCP Servers

| Tool | Purpose |
|---|---|
| `powerbi-modeling-mcp` (local, `plugin:powerbi-authoring`) | Semantic model read/write via XMLA |
| `filesystem` MCP | Lets ProjectPlanner (Claude Desktop) read the repo and write task files in `handoff/` |
| Power BI Desktop | PBIP authoring, visual verification |

---

*Ali Saghi · [Lotusoftware](https://lotusoftware.hashnode.dev) · [LinkedIn](https://linkedin.com/in/ali-saghi-fabric)*
